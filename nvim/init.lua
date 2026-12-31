require("vim._core.ui2").enable({})

require("options")
require("keymaps")
require("autocmds")
require("plugins")

vim.cmd[[colorscheme tokyonight]]
vim.cmd.hi "WinSeparator guifg=orange"
