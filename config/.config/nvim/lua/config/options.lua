-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.opt.fillchars = { eob = " " }

vim.filetype.add({ extension = { mdx = "mdx" } })
vim.treesitter.language.register("markdown", "mdx")

vim.opt.autowrite = false
vim.opt.clipboard = "unnamedplus"
vim.opt.number = false
vim.opt.relativenumber = false
vim.opt.signcolumn = "yes"

vim.opt.undofile = true
vim.opt.swapfile = true
vim.opt.updatetime = 1000
vim.opt.updatecount = 100

vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.splitkeep = "cursor"

vim.opt.cursorline = true

vim.diagnostic.config({
  virtual_text = true,
  virtual_lines = true,
  float = { source = "always" },
})
vim.lsp.inlay_hint.enable(true)
