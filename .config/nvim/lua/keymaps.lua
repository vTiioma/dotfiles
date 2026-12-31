local map = vim.keymap.set

map("n", "Q", "<nop>", { desc = "Do nothing on Shift-Q" })
map("n", "<C-i>", "<C-i>", { noremap = true, silent = true, desc = "Make sure CTRL+i is not confused with Tab in Vim" })

-- Move Lines
map("n", "<A-Down>", "<CMD>m .+1<CR>==", { silent = true, desc = "Move line down one" })
map("n", "<A-Up>", "<CMD>m .-2<CR>==", { silent = true, desc = "Move line up one" })
map("i", "<A-Down>", "<ESC><CMD>m .+1<CR>==gi", { silent = true, desc = "Move line down one" })
map("i", "<A-Up>", "<ESC><CMD>m .-2<CR>==gi", { silent = true, desc = "Move line up one" })
map("v", "<A-Down>", ":m '>+1<CR>gv=gv", { silent = true, desc = "Move selection down one" })
map("v", "<A-Up>", ":m '<-2<CR>gv=gv", { silent = true, desc = "Move selection up one" })

map("n", "<C-d>", "<C-d>zz", { desc = "Keep cursor in place when half page jumping down" })
map("n", "<C-u>", "<C-u>zz", { desc = "Keep cursor in place when half page jumping up" })

map("n", "n", "nzzzv", { desc = "Goto next entry in search" })
map("n", "N", "Nzzzv", { desc = "Goto previous entry in search" })

-- Navigate buffers
map("n", "<leader><Delete>", "<CMD>bdel<CR>", { desc = "Remove current buffer" })

-- Move to split using the <ctrl> hjkl keys
-- map("n", "<C-h>", "<C-w>h", { noremap = true, silent = true, desc = "Navigate left on split window view" })
-- map("n", "<C-j>", "<C-w>j", { noremap = true, silent = true, desc = "Navigate down on split window view" })
-- map("n", "<C-k>", "<C-w>k", { noremap = true, silent = true, desc = "Navigate up on split window view" })
-- map("n", "<C-l>", "<C-w>l", { noremap = true, silent = true, desc = "Navigate right on split window view" })

map({ "n", "o", "x" }, "H", "^", { noremap = true, silent = true, desc = "Jump to beginning of text on the line" })
map({ "n", "o", "x" }, "L", "g_", { noremap = true, silent = true, desc = "Jump to end of line" })

map("x", "p", [["_dP]], { desc = "Paste without overwritting current copy buffer" })
map("n", "x", [["_x]], { desc = "Remove character without overwritting current copy buffer" })
-- map({ "n", "v" }, "<leader>d", [["_d]], { desc = "Delete without overwritting current copy buffer" })

map({ "i", "v" }, "<C-c>", "<Esc>", { desc = "Escape to Normal Mode" })
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

map("v", "<Tab>", ">gv", { desc = "Indent selection" })
map("v", "<S-Tab>", "<gv", { desc = "Unindent selection" })

map("n", "<Tab>", ">>", { desc = "Indent line" })
map("n", "<S-Tab>", "<<", { desc = "Unindent line" })
map("i", "<S-Tab>", "<C-D>", { desc = "Unindent line" })

map("i", "<C-Space>", function() vim.lsp.completion.get() end)

-- Diagnostic keymaps
map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic [E]rror messages" })
map("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Open diagnostic [Q]uickfix list" })

