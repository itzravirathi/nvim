# nvim config

## Prerequisites

- **Neovim** 0.12+
- **Git** — required by lazy.nvim and lazygit
- **Make** — for building telescope-fzf-native
- **Nerd Font** — config uses `BlexMono Nerd Font Mono` for icons
- **Lazygit** — optional, for `<space>gg`
- **Java 17+** — for JDTLS Java LSP (Java 21 path configured)
- **Node.js** — for LSP servers (jsonls, yamlls, etc.) via Mason
- **Python 3** — for some LSP tools

> LSP servers (`lua_ls`, `lemminx`, `yamlls`, `jsonls`, `jdtls`) are auto-installed via [Mason](https://github.com/williamboman/mason.nvim). Ensure the required runtimes (Java, Node.js, Python) are available on your `PATH`.

## Plugins & Features

- **Colorscheme**: gruvbox-material
- **Statusline**: lualine.nvim
- **File Explorer**: nvim-tree.lua (`<leader>e` toggle, `<leader>b.` find file, `<leader>t<Right>`/`<leader>t<Left>` resize)
- **Fuzzy Finder**: Telescope.nvim (`<leader>f` group)
- **LSP**: mason + lspconfig + cmp (autocompletion)
- **Git**: gitsigns.nvim (`<leader>h` group for stage/reset/blame)
- **Tabline**: bufferline.nvim (tabs at top, `always_show_bufferline`, nvim-tree offset)
- **Dashboard**: dashboard-nvim (shows for `nvim` and `nvim .`)
- **Indent Guides**: indent-blankline.nvim
- **Keymap Popup**: which-key.nvim
- **Snippets**: LuaSnip

## Keymaps

### Leader (`<space>`)

| Key | Action |
|-----|--------|
| `<space>e` | Toggle nvim-tree |
| `<space>b.` | Find current file in tree & center |
| `<space>b-` | (removed — use `<space>b.`) |
| `<space>t<Right>` | Increase tree width |
| `<space>t<Left>` | Decrease tree width |
| `<space>c` | (code group) |
| `<space>cd` | Go to definition |
| `<space>ci` | Go to implementation (Telescope) |
| `<space>cr` | Find references (Telescope) |
| `<space>ct` | Go to type definition |
| `<space>cn` | Rename symbol |
| `<space>ca` | Code action |
| `<space>cx` | Run code lens |
| `<space>f` | (find group) |
| `<space>ff` | Find files |
| `<space>fg` | Live grep |
| `<space>fb` | Find buffers |
| `<space>fh` | Help tags |
| `<space>fs` | Document symbols |
| `<space>fS` | Workspace symbols |
| `<space>f/` | All user commands |
| `<space>f?` | Telescope builtins |
| `<space>h` | (git group) |
| `<space>hs` | Stage hunk |
| `<space>hr` | Reset hunk |
| `<space>hS` | Stage buffer |
| `<space>hu` | Undo stage hunk |
| `<space>hp` | Preview hunk |
| `<space>hb` | Blame line |
| `<space>gg` | Open lazygit (in terminal tab) |
| `<space>bn` | Next buffer |
| `<space>bp` | Previous buffer |
| `<space>bd` | Close buffer (switch to prev, dashboard on last) |

### Other

| Key | Action |
|-----|--------|
| `K` | Hover documentation |
| `[d` | Previous diagnostic |
| `]d` | Next diagnostic |
| Right-click buffer tab | Close buffer (smart switch) |

## Setup Notes

- netrw disabled (`loaded_netrw = 1`) — use nvim-tree instead
- bufferline loads on startup (`lazy = false`)
- dashboard-nvim shows for both `nvim` and `nvim .`
- nvim-tree stays open when opening files (`quit_on_open = false`)
- Terminal buffers auto-wipe on hide
