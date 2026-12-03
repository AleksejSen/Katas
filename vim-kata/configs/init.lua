-- Basic Neovim config
-- Install: mkdir -p ~/.config/nvim && cp init.lua ~/.config/nvim/init.lua

local opt = vim.opt

-- Line numbers
opt.number = true          -- show line numbers
opt.relativenumber = true  -- show distance from the cursor line (great for 5j, 3dd ...)

-- Tabs and indentation
opt.tabstop = 4            -- a <Tab> character looks 4 columns wide
opt.shiftwidth = 4         -- >>, << and auto-indent move by 4 columns
opt.softtabstop = 4        -- <Tab>/<BS> in insert mode act on 4 columns
opt.expandtab = true       -- insert spaces instead of tab characters
opt.smartindent = true     -- indent new lines sensibly for code

-- Search
opt.ignorecase = true      -- case-insensitive search ...
opt.smartcase = true       -- ... unless the pattern has a capital letter
-- (hlsearch and incsearch are already on by default in Neovim)

-- Look and feel
opt.cursorline = true      -- highlight the current line
opt.scrolloff = 8          -- keep 8 lines visible above/below the cursor
opt.termguicolors = true   -- full colour support
opt.signcolumn = "yes"     -- stop text jumping when signs appear

-- Quality of life
opt.mouse = ""             -- keyboard only - that's the point of this course
opt.clipboard = "unnamedplus" -- y/p use the system clipboard (needs xclip/wl-clipboard)
opt.undofile = true        -- keep undo history after closing a file

-- Mappings
vim.g.mapleader = " "      -- <Space> is the leader key
-- <Space>h clears search highlighting
vim.keymap.set("n", "<leader>h", "<cmd>nohlsearch<CR>")
-- jj in insert mode goes back to normal mode (same as <Esc>)
vim.keymap.set("i", "jj", "<Esc>")
