-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Disable ai completions in autosuggestions popup
vim.g.ai_cmp = false
vim.g.snacks_animate = true

-- Rex doesn't answer OSC 52 read queries, so only copy over OSC 52; paste from Neovim's own register
local function paste()
  return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
end
vim.g.clipboard = {
  name = "OSC 52",
  copy = {
    ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
    ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
  },
  paste = { ["+"] = paste, ["*"] = paste },
}
-- LazyVim turns this off over SSH to avoid the OSC 52 read timeout; our paste never queries the terminal
vim.opt.clipboard = "unnamedplus"

vim.o.spell = true
vim.o.spelllang = "en_us"

vim.o.winborder = "rounded"

vim.cmd("packadd nvim.undotree")
vim.keymap.set("n", "<leader>cu", require("undotree").open)

-- Setup pwsh for command line actions
if vim.fn.has("win32") == 1 then
  vim.opt.shell = "pwsh"
  vim.opt.shellcmdflag = "-NoLogo -NonInteractive -NoProfile -ExecutionPolicy RemoteSigned -Command "
  vim.opt.shellpipe = '2>&1 | ForEach-Object { "$_" } | Out-File -Encoding UTF8 -FilePath %s; exit $LastExitCode'
  vim.opt.shellredir = '2>&1 | ForEach-Object { "$_" } | Tee-Object -FilePath %s; exit $LastExitCode'
  vim.opt.shellquote = ""
  vim.opt.shellxquote = ""
end
