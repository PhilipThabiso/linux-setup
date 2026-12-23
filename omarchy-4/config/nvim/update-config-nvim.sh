#!/bin/bash

set -e

OVERIDE_NVIM_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

. "$OVERIDE_NVIM_DIR/config/update-config-options.sh"
. "$OVERIDE_NVIM_DIR/config/update-config-lazy.sh"
. "$OVERIDE_NVIM_DIR/plugins/update-plugin-lsp.sh"
. "$OVERIDE_NVIM_DIR/plugins/update-plugin-completions.sh"
. "$OVERIDE_NVIM_DIR/plugins/update-plugin-codecompanion.sh"
. "$OVERIDE_NVIM_DIR/plugins/update-plugin-colors.sh"
. "$OVERIDE_NVIM_DIR/plugins/update-plugin-sql_viewer.sh"
. "$OVERIDE_NVIM_DIR/plugins/update-plugin-render-makdown.sh"
. "$OVERIDE_NVIM_DIR/snippets/update-snippets-go.sh"
. "$OVERIDE_NVIM_DIR/snippets/update-snippets-go.sh"
