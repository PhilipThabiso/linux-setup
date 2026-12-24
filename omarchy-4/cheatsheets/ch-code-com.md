# CodeCompanion Cheatsheet

## Keymaps
### Toggle Chat
<leader>aa

### Inline Prompt (Normal Mode)
<leader>ai

### Inline Prompt (Visual Selection)
<leader>ai

### Actions Menu
<leader>ad

---

## Inline Diff Actions
### Accept Change
ga

### Reject Change
gr

---

## Chat Context Variables (type in chat)
### Current Buffer Context
#buffer

### Pick Files to Inject
#files

### Visible Editor Window Context
#editor

### Terminal Output
#terminal

### Git Status
#git_status

---

## Chat Slash Commands (type in chat)
### Insert Specific Buffer
/buffer

### Fetch Webpage
/fetch

### Clear Chat Session
/clear

### Run Shell Command
/cmd <command>

---

## Commands
### Open New Chat
:CodeCompanionChat

### Add Selection to Chat (Visual Mode)
:'<,'>CodeCompanionChat Add

### Run Inline Command
:CodeCompanion <prompt>

### Open Actions Picker
:CodeCompanionActions

### Health Check
:checkhealth codecompanion
