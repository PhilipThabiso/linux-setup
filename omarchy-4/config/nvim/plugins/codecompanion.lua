local function trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function strip_quotes(s)
  if #s >= 2 and ((s:sub(1, 1) == '"' and s:sub(-1) == '"') or (s:sub(1, 1) == "'" and s:sub(-1) == "'")) then
    return s:sub(2, -2)
  end
  return s
end

local function estimate_tokens(text)
  return math.ceil(#text / 4)
end

local function read_file(path)
  if vim.fn.filereadable(path) ~= 1 then
    return nil
  end

  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok then
    return nil
  end

  return table.concat(lines, "\n")
end

local function escape_lua_pattern(s)
  return s:gsub("([%^%$%(%)%%%.%[%]%+%-%?])", "%%%1")
end

local function glob_to_lua_pattern(glob)
  glob = glob:gsub("\\", "/"):gsub("^%./", "")

  if glob:sub(-1) == "/" then
    glob = glob .. "**"
  end

  glob = escape_lua_pattern(glob)
  glob = glob:gsub("%*%*", "\001")
  glob = glob:gsub("%*", "[^/]*")
  glob = glob:gsub("%?", "[^/]")
  glob = glob:gsub("\001", ".*")

  return "^" .. glob .. "$"
end

local function parse_context_entries(yaml)
  local entries = {}
  local found_context = false
  local in_context = false
  local context_indent = 0

  for _, line in ipairs(vim.split(yaml or "", "\n", { plain = true })) do
    local stripped = trim(line)
    local indent = line:match("^(%s*)") or ""
    local indent_len = #indent

    if not in_context then
      if stripped == "context:" then
        found_context = true
        in_context = true
        context_indent = indent_len
      end
    else
      if indent_len <= context_indent and stripped:match("^%S.-:%s*$") and stripped ~= "context:" then
        break
      end

      local item = line:match("^%s*%-%s*(.+)$")
      if item then
        item = trim(item)
        item = item:gsub("%s+#.*$", "")
        item = trim(strip_quotes(item))
        if item ~= "" then
          entries[#entries + 1] = item
        end
      end
    end
  end

  return entries, found_context
end

local function matches_any(path, patterns)
  for _, pattern in ipairs(patterns) do
    if path:match(pattern) then
      return true
    end
  end
  return false
end

local function build_system_prompt(cwd)
  local state = {
    max_tokens = 50000,
    used_tokens = 0,
    truncated = false,
    truncated_file = nil,
    parts = {
      "You are a helpful coding assistant.",
    },
  }

  local function add_text(text)
    if state.truncated or not text or text == "" then
      return false
    end

    local estimated = estimate_tokens(text)
    if state.used_tokens + estimated > state.max_tokens then
      state.truncated = true
      return false
    end

    state.parts[#state.parts + 1] = text
    state.used_tokens = state.used_tokens + estimated
    return true
  end

  local yaml = read_file(cwd .. "/.codecompanion.yaml")
  if not yaml then
    return table.concat(state.parts, "\n")
  end

  local context_entries, found_context = parse_context_entries(yaml)
  if not found_context or #context_entries == 0 then
    return table.concat(state.parts, "\n")
  end

  local patterns = {}
  for _, entry in ipairs(context_entries) do
    patterns[#patterns + 1] = glob_to_lua_pattern(entry)
  end

  local files = vim.fn.systemlist({ "git", "-C", cwd, "ls-files", "-co", "--exclude-standard" })
  if vim.v.shell_error ~= 0 then
    return table.concat(state.parts, "\n")
  end

  for _, file in ipairs(files) do
    if matches_any(file, patterns) then
      local content = read_file(cwd .. "/" .. file)
      if content then
        local section = string.format("--- Path: %s ---\n%s\n", file, content)
        if not add_text(section) then
          state.truncated_file = file
          break
        end
      end
    end
  end

  if state.truncated then
    state.parts[#state.parts + 1] = "\n### Context Truncated ###\n"
    if state.truncated_file then
      state.parts[#state.parts + 1] = string.format(
        "Stopped before including %s because the estimated %d token limit was reached.\n",
        state.truncated_file,
        state.max_tokens
      )
    end
  end

  return table.concat(state.parts, "\n")
end

return {
  {
    "olimorris/codecompanion.nvim",
    version = "^19.0.0",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    keys = {
      { "<leader>aa", "<cmd>CodeCompanionChat Toggle<cr>", mode = { "n", "v" }, desc = "CodeCompanion: Toggle Chat" },
      { "<leader>ai", ":<C-u>'<,'>CodeCompanion<cr>",      mode = "v",          desc = "CodeCompanion: Inline" },
      { "<leader>ai", "<cmd>CodeCompanion<cr>",            mode = "n",          desc = "CodeCompanion: Inline" },
      { "<leader>ap", "<cmd>CodeCompanionActions<cr>",     mode = { "n", "v" }, desc = "CodeCompanion: Actions Menu" },
    },
    opts = {
      adapters = {
        openrouter = function()
          return require("codecompanion.adapters").extend("openai_compatible", {
            env = {
              url = "https://openrouter.ai/api",
              api_key = "OPENROUTER_API_KEY",
              chat_url = "/v1/chat/completions",
            },
            schema = {
              model = {
                default = "anthropic/claude-3.5-sonnet",
              },
            },
          })
        end,
      },
      strategies = {
        chat = {
          adapter = "openrouter",
          opts = {
            system_prompt = function()
              return build_system_prompt(vim.fn.getcwd())
            end,
          },
        },
        inline = {
          adapter = "openrouter",
        },
        agent = {
          adapter = "openrouter",
          tools = {
            files = {
              opts = {
                require_approval = true,
              },
            },
            cmd_runner = {
              opts = {
                require_approval = true,
              },
            },
          },
        },
      },
    },
  },
}
