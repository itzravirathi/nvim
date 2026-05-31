-- lazy.nvim bootstrap
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.fn.isdirectory(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

vim.g.mapleader = " "
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.o.number = true
vim.o.relativenumber = false

-- theme & transparency
vim.o.termguicolors = true
vim.o.background = "dark"
vim.g.gruvbox_material_background = "medium"
vim.g.gruvbox_material_enable_italic = true
vim.o.guifont = "BlexMono Nerd Font Mono:h12"

-- LSP keymaps helper
local function lsp_keymaps(bufnr)
  local map = function(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
  end
  map("n", "K", vim.lsp.buf.hover, "Hover documentation")
  map("n", "[d", vim.diagnostic.goto_prev, "Previous diagnostic")
  map("n", "]d", vim.diagnostic.goto_next, "Next diagnostic")
  map("n", "<leader>cd", vim.lsp.buf.definition, "Go to definition")
  map("n", "<leader>ci", function() require("telescope.builtin").lsp_implementations() end, "Go to implementation")
  map("n", "<leader>cr", function() require("telescope.builtin").lsp_references() end, "Find references")
  map("n", "<leader>ct", vim.lsp.buf.type_definition, "Go to type definition")
  map("n", "<leader>cn", vim.lsp.buf.rename, "Rename symbol")
  map("n", "<leader>ca", vim.lsp.buf.code_action, "Code action")
  map("n", "<leader>cx", vim.lsp.codelens.run, "Run code lens")
end

require("lazy").setup({
  -- Colorscheme: dark theme with rich, warm colors
  {
    "sainnhe/gruvbox-material",
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("gruvbox-material")
    end,
  },
  -- Statusline: shows file info, mode, git status at bottom
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        theme = "gruvbox-material",
        component_separators = { left = "", right = "" },
        section_separators = { left = "", right = "" },
      },
    },
  },
  -- File explorer: sidebar tree view for files and directories
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<leader>e", "<cmd>NvimTreeToggle<CR>", desc = "Toggle file explorer" },
      { "<leader>b.", function()
        vim.cmd("NvimTreeFindFile")
        vim.cmd("normal! zz")
        vim.cmd("wincmd p")
      end, desc = "Find file in tree" },
      { "<leader>t<Right>", "<cmd>NvimTreeResize +5<CR>", desc = "Increase tree width" },
      { "<leader>t<Left>", "<cmd>NvimTreeResize -5<CR>", desc = "Decrease tree width" },
    },
    opts = {
      view = {
        width = 30,
        preserve_window_proportions = true,
      },
      renderer = { indent_markers = { enable = true } },
      actions = {
        open_file = {
          quit_on_open = false,
          resize_window = false,
        },
      },
    },
  },
  -- Fuzzy finder: search files, text, buffers, symbols
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      {
        "nvim-telescope/telescope-fzf-native.nvim",
        build = "make",
        cond = function()
          return vim.fn.executable("make") == 1
        end,
      },
    },
    cmd = "Telescope",
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Find files" },
      { "<leader>fg", "<cmd>Telescope live_grep<CR>", desc = "Live grep" },
      { "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "Find buffers" },
      { "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Find help" },
      { "<leader>fs", "<cmd>Telescope lsp_document_symbols<CR>", desc = "Document symbols" },
      { "<leader>fS", "<cmd>Telescope lsp_workspace_symbols<CR>", desc = "Workspace symbols" },
      { "<leader>f/", "<cmd>Telescope commands<CR>", desc = "All user commands" },
      { "<leader>f?", "<cmd>Telescope builtin<CR>", desc = "Telescope builtins" },
    },
    opts = {
      extensions = {
        fzf = {
          fuzzy = true,
          override_generic_solver = true,
          override_file_sorter = true,
          case_mode = "smart_case",
        },
      },
    },
    config = function(_, opts)
      require("telescope").setup(opts)
      pcall(require("telescope").load_extension, "fzf")
    end,
  },
  -- LSP installer: manage LSP servers, formatters, linters
  {
    "williamboman/mason.nvim",
    build = ":MasonUpdate",
    opts = {},
  },
  -- Auto-installs and configures LSP servers via Mason
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      ensure_installed = { "lua_ls", "lemminx", "yamlls", "jsonls", "jdtls" },
    },
  },
  -- LSP client config: enables IDE features (goto-def, hover, rename)
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
    },
    config = function()
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      capabilities = vim.tbl_deep_extend("force", capabilities,
        require("cmp_nvim_lsp").default_capabilities())
      local servers = { "lua_ls", "lemminx", "yamlls", "jsonls" }
      for _, server in ipairs(servers) do
        vim.lsp.config[server] = { capabilities = capabilities }
      end

      -- Attach LSP keymaps when any LSP attaches
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("lsp_keymaps", { clear = true }),
        callback = function(args)
          lsp_keymaps(args.buf)
        end,
      })

      vim.lsp.enable(servers)
    end,
  },
  -- Java LSP: enhanced JDTLS setup with Lombok support
  {
    "mfussenegger/nvim-jdtls",
    ft = "java",
    config = function()
      local jdtls = require("jdtls")
      local mason_path = vim.fn.stdpath("data") .. "/mason"
      local workspace_path = vim.fn.stdpath("data") .. "/site/java/workspace"
      vim.fn.mkdir(workspace_path, "p")

      local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t")
      local project_workspace = workspace_path .. "/" .. project_name
      vim.fn.mkdir(project_workspace, "p")

      local lombok_jar = mason_path .. "/packages/jdtls/lombok.jar"
      local config = {
        cmd = {
          "env", "JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64",
          mason_path .. "/bin/jdtls",
          "--jvm-arg=-javaagent:" .. lombok_jar,
        },
        root_dir = vim.fs.dirname(
          vim.fs.find({ "gradlew", "pom.xml", "mvnw", ".git",
            "build.gradle", "settings.gradle", ".project" },
          { upward = true })[1]
        ) or vim.fn.getcwd(),
        settings = {
          java = {
            home = "/usr/lib/jvm/java-21-openjdk-amd64",
          },
        },
        init_options = {
          bundles = {},
        },
      }

      jdtls.start_or_attach(config)
    end,
  },
  -- Autocompletion: shows suggestions as you type (LSP, snippets, buffer)
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")
      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<C-e>"] = cmp.mapping.abort(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            elseif luasnip.locally_jumpable(1) then
              luasnip.jump(1)
            else
              fallback()
            end
          end, { "i", "s" }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            elseif luasnip.locally_jumpable(-1) then
              luasnip.jump(-1)
            else
              fallback()
            end
          end, { "i", "s" }),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
        }, {
          { name = "buffer" },
          { name = "path" },
        }),
      })
    end,
  },
  -- Git signs: shows added/modified/deleted lines in the gutter
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      signs = {
        add = { text = "+" },
        change = { text = "~" },
        delete = { text = "_" },
        topdelete = { text = "‾" },
        changedelete = { text = "~" },
      },
      on_attach = function(bufnr)
        local gs = package.loaded.gitsigns
        local map = function(mode, lhs, rhs, opts)
          opts = vim.tbl_deep_extend("force", { buffer = bufnr }, opts or {})
          vim.keymap.set(mode, lhs, rhs, opts)
        end
        map("n", "<leader>hs", gs.stage_hunk, { desc = "Stage hunk" })
        map("n", "<leader>hr", gs.reset_hunk, { desc = "Reset hunk" })
        map("n", "<leader>hS", gs.stage_buffer, { desc = "Stage buffer" })
        map("n", "<leader>hu", gs.undo_stage_hunk, { desc = "Undo stage hunk" })
        map("n", "<leader>hp", gs.preview_hunk, { desc = "Preview hunk" })
        map("n", "<leader>hb", gs.blame_line, { desc = "Blame line" })
      end,
    },
  },
  -- Keymap popup: shows available keybindings after pressing leader
  {
    "folke/which-key.nvim",
    opts = {
      preset = "modern",
      icons = {
        rules = false,
      },
    },
  },
  -- Indent guides: vertical lines to visualize code structure
  {
    "lukas-reineke/indent-blankline.nvim",
    lazy = false,
    config = function()
      require("ibl").setup({
        indent = { char = "│" },
        scope = { enabled = true },
      })
    end,
  },
  -- Startup dashboard: welcome screen with quick actions
  {
    "glepnir/dashboard-nvim",
    lazy = false,
    init = function()
      vim.api.nvim_create_autocmd("UIEnter", {
        group = vim.api.nvim_create_augroup("dashboard_dir", { clear = true }),
        callback = function()
          if vim.g.read_from_stdin ~= nil then return end
          if vim.fn.argc() == 0 and vim.api.nvim_buf_get_name(0) == "" then return end
          local args = vim.fn.argv()
          if #args == 1 and vim.fn.isdirectory(args[1]) == 1 then
            require("dashboard"):instance()
          end
        end,
      })
    end,
    opts = {
      theme = "hyper",
      config = {
        header = {
          "                      ",
          "   ███  ███        ",
          "  ████████████      ",
          "  ███ █████       ",
          "  ████████████      ",
          "  ██████ ██████     ",
          "                      ",
        },
        center = {
          { icon = " ", desc = "New File", action = "enew" },
          { icon = "󰱼 ", desc = "Find File", action = "Telescope find_files" },
          { icon = "󰥨 ", desc = "Recent Files", action = "Telescope oldfiles" },
          { icon = "󰊄 ", desc = "Live Grep", action = "Telescope live_grep" },
          { icon = "󰅚 ", desc = "Quit", action = "qa" },
        },
        footer = {},
      },
    },
  },
  -- Tabline: shows open buffers as tabs at the top
  {
    "akinsho/bufferline.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    lazy = false,
    keys = {
      { "<leader>bn", "<cmd>BufferLineCycleNext<CR>", desc = "Next buffer" },
      { "<leader>bp", "<cmd>BufferLineCyclePrev<CR>", desc = "Previous buffer" },
      { "<leader>bd", function()
        local buf = vim.api.nvim_get_current_buf()
        local listed = vim.tbl_filter(function(b) return vim.bo[b].buflisted end, vim.api.nvim_list_bufs())
        if #listed <= 1 then
          vim.api.nvim_buf_delete(buf, { force = true })
          pcall(vim.cmd, "Dashboard")
        else
          vim.cmd("bprevious")
          vim.api.nvim_buf_delete(buf, { force = false })
        end
      end, desc = "Close buffer" },
    },
    opts = {
      options = {
        mode = "buffers",
        separator_style = "thin",
        show_buffer_close_icons = false,
        show_close_icon = false,
        right_mouse_command = function(bufnr)
          if vim.api.nvim_get_current_buf() == bufnr then
            local listed = vim.tbl_filter(function(b) return vim.bo[b].buflisted end, vim.api.nvim_list_bufs())
            if #listed <= 1 then
              vim.api.nvim_buf_delete(bufnr, { force = true })
              pcall(vim.cmd, "Dashboard")
            else
              vim.cmd("bprevious")
              vim.api.nvim_buf_delete(bufnr, { force = false })
            end
          else
            vim.api.nvim_buf_delete(bufnr, { force = false })
          end
        end,
        offsets = {
          {
            filetype = "NvimTree",
            text = "File Explorer",
            text_align = "left",
            separator = true,
          },
        },
      },
    },
  },
})

-- lazygit keymap (standalone, not a plugin)
vim.keymap.set("n", "<leader>gg", function()
  vim.cmd("tabnew | terminal lazygit")
  vim.cmd("startinsert")
  vim.bo.bufhidden = "wipe"
end, { desc = "Open lazygit" })




