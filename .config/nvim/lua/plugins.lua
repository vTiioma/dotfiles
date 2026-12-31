vim.pack.add({
  "https://github.com/folke/tokyonight.nvim",
  "https://github.com/nvim-tree/nvim-web-devicons",
  "https://github.com/nvim-lua/plenary.nvim",
  {
    src = "https://github.com/nvim-treesitter/nvim-treesitter",
    version = "master",
  },
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/mason-org/mason.nvim",
  "https://github.com/mason-org/mason-lspconfig.nvim",
  "https://github.com/theprimeagen/harpoon",
  "https://github.com/nvim-lualine/lualine.nvim",
  "https://github.com/stevearc/oil.nvim",
  "https://github.com/folke/snacks.nvim",
  "https://github.com/folke/trouble.nvim",
  "https://github.com/folke/which-key.nvim",
})

local map = vim.keymap.set

require("tokyonight").setup({
  transparent = true,
  style = "moon",
  styles = {
    sidebars = "transparent",
    floats = "transparent",
  },
})

require("nvim-treesitter").setup({
  highlight = {
    enable = true,
    -- Setting this to true will run `:h syntax` and tree-sitter at the same time.
    -- Set this to `true` if you depend on 'syntax' being enabled (like for indentation).
    -- Using this option may slow down your editor, and you may see some duplicate highlights.
    -- Instead of true it can also be a list of languages
    additional_vim_regex_highlighting = false,
  },
  indent = { enable = true },
  -- Automatically install missing parsers when entering buffer
  -- Recommendation: set to false if you don't have `tree-sitter` CLI installed locally
  auto_install = false,
  auto_tag = { enable = true },
  ensure_installed = {},
  incremental_selection = {
    enable = true,
    keymaps = {
      init_selection = "<C-space>",
      node_incremental = "<C-space>",
      scope_incremental = false,
      node_decremental = "<bs>",
    },
  },
  textobjects = {
    move = {
      enable = true,
      goto_next_start = { ["]f"] = "@function.outer", ["]c"] = "@class.outer", ["]a"] = "@parameter.inner" },
      goto_next_end = { ["]F"] = "@function.outer", ["]C"] = "@class.outer", ["]A"] = "@parameter.inner" },
      goto_previous_start = { ["[f"] = "@function.outer", ["[c"] = "@class.outer", ["[a"] = "@parameter.inner" },
      goto_previous_end = { ["[F"] = "@function.outer", ["[C"] = "@class.outer", ["[A"] = "@parameter.inner" },
    },
  },
})

require("mason").setup()
require("mason-lspconfig").setup()

require("oil").setup({
  default_file_explorer = true,
  keymaps = { ["<leader><BS>"] = "actions.parent" },
  columns = { "icon" },
  view_options = { show_hidden = true },
})

map("n", "-", "<CMD>Oil<CR>", { noremap = true, silent = true, desc = "Go to file explorer" })

local mark = require("harpoon.mark")
local ui = require("harpoon.ui")

map("n", "<leader>ha", mark.add_file, { noremap = true, silent = true, desc = "Toggle [HA]rpoon" })
map("n", "<leader>hm", ui.toggle_quick_menu, { noremap = true, silent = true, desc = "Toggle [H]arpoon [M]enu" })

for i = 1, 5 do
  map(
    "n",
    "<leader>" .. i,
    function()
      ui.nav_file(i)
    end,
    { noremap = true, silent = true, desc = "Toggle harpoon [" .. i .. "]" }
  )
end

local mode_map = {
  ["NORMAL"] = "N",
  ["O-PENDING"] = "N?",
  ["INSERT"] = "I",
  ["VISUAL"] = "V",
  ["V-BLOCK"] = "VB",
  ["V-LINE"] = "VL",
  ["V-REPLACE"] = "VR",
  ["REPLACE"] = "R",
  ["COMMAND"] = "!",
  ["SHELL"] = "SH",
  ["TERMINAL"] = "T",
  ["EX"] = "X",
  ["S-BLOCK"] = "SB",
  ["S-LINE"] = "SL",
  ["SELECT"] = "S",
  ["CONFIRM"] = "Y?",
  ["MORE"] = "M",
}

-- stolen/amended from https://github.com/leonasdev/.dotfiles/blob/master/.config/nvim/lua/util/statusline.lua
local function getScrollPos()
  local progressIcons = {
    "󰋙 ",
    "󰫃 ",
    "󰫄 ",
    "󰫅 ",
    "󰫆 ",
    "󰫇 ",
    "󰫈 ",
  }
  local current = vim.api.nvim_win_get_cursor(0)[1]
  local lines = vim.api.nvim_buf_line_count(0)
  local i = math.floor((current - 1) / lines * #progressIcons) + 1
  local sbar = string.format(progressIcons[i])

  local colPre = "c"
  local col = "%c "

  return string.format("%s%s%s", colPre, col, sbar)
end

local function createDiffString()
  local diffparts = vim.b.gitsigns_status_dict
  local head = diffparts.head or "unknown"
  local head_and_icon = "󰘬 " .. head
  local added = diffparts.added or 0
  local removed = diffparts.removed or 0
  local changed = diffparts.changed or 0

  -- Start constructing the output string (thanks to fpohtmeh on Reddit for helping with this:https://www.reddit.com/r/neovim/comments/1h866d1/comment/m0sujbd/?context=3)
  local output = string.format("%%#lualine_b_normal#%s", head_and_icon)
  local hasChanges = false

  if added > 0 or removed > 0 or changed > 0 then
    output = output .. string.format("%%#lualine_b_normal#%s", "(")
    hasChanges = true
  end

  if added > 0 then
    output = output .. string.format("%%#lualine_b_diff_added_normal#+%d", added)
  end

  if removed > 0 then
    output = output .. string.format("%%#lualine_b_diff_removed_normal#-%d", removed)
  end

  if changed > 0 then
    output = output .. string.format("%%#lualine_b_diff_modified_normal#~%d", changed)
  end

  -- Close the parentheses if any changes were added
  if hasChanges then
    output = output .. string.format("%%#lualine_b_normal#%s", ")")
  end

  -- Return the final output
  return output
end

-- Make a global table
wordCount = {}
-- Now add a function to it for the job needed
function wordCount.getWords()
  if vim.bo.filetype == "md" or vim.bo.filetype == "txt" or vim.bo.filetype == "markdown" then
    if vim.fn.wordcount().visual_words == 1 then
      return tostring(vim.fn.wordcount().visual_words) .. " word"
    elseif not (vim.fn.wordcount().visual_words == nil) then
      return tostring(vim.fn.wordcount().visual_words) .. " words"
    else
      return tostring(vim.fn.wordcount().words) .. " words"
    end
  else
    return "Not a text file"
  end
end

--- @param trunc_width number trunctates component when screen width is less then trunc_width
--- @param trunc_len number truncates component to trunc_len number of chars
--- @param hide_width number hides component when window width is smaller then hide_width
--- @param no_ellipsis boolean whether to disable adding '...' at end after truncation
--- return function that can format the component accordingly
local function trunc(trunc_width, trunc_len, hide_width, no_ellipsis)
  return function(str)
    local win_width = vim.fn.winwidth(0)
    if hide_width and win_width < hide_width then
      return ""
    elseif trunc_width and trunc_len and win_width < trunc_width and #str > trunc_len then
      return str:sub(1, trunc_len) .. (no_ellipsis and "" or "...")
    end
    return str
  end
end

local function diff_source()
  local gitsigns = vim.b.gitsigns_status_dict
  if gitsigns then
    return {
      added = gitsigns.added,
      modified = gitsigns.changed,
      removed = gitsigns.removed,
    }
  end
end

local function window()
  return vim.api.nvim_win_get_number(0)
end

-- adapted from https://www.reddit.com/r/neovim/comments/xy0tu1/cmdheight0_recording_macros_message/
local function show_macro_recording()
  local recording_register = vim.fn.reg_recording()
  if recording_register == "" then
    return ""
  else
    return "󰑋  " .. recording_register
  end
end


local function harpoon_component()
  local harpoon = require("harpoon.mark")
  local total_marks = harpoon.get_length()

  if total_marks == 0 then
    return ""
  end

  local current_mark = "-"
  local mark_index = harpoon.get_current_index()

  if mark_index ~= nil then
    current_mark = tostring(mark_index)
  end

  return string.format("󱡅 %s/%d", current_mark, total_marks)
end

local lualine = require("lualine")

lualine.setup({
  options = {
    icons_enabled = true,
    theme = "auto",
    component_separators = { " ", " " },
    section_separators = { left = "", right = "" },
    disabled_filetypes = {},
  },
  sections = {
    lualine_a = {
      {
        "mode",
        fmt = function(s)
          return mode_map[s] or s
        end,
      },
    },
    lualine_b = {
      {
        harpoon_component,
        createDiffString,
        color = nil,
      },
    },
    lualine_c = {
      { "diagnostics", sources = { "nvim_diagnostic" }, draw_empty = false },
      function()
        return "%="
      end,
      {
        "filename",
        file_status = true,
        path = 0,
        shorting_target = 40,
        symbols = {
          modified = "󰐖 ", -- Text to show when the file is modified.
          readonly = " ", -- Text to show when the file is non-modifiable or readonly.
          unnamed = "[No Name]", -- Text to show for unnamed buffers.
          newfile = "[New]", -- Text to show for new created file before first writting
        },
      },
      {
        wordCount.getWords,
        color = { fg = "#333333", bg = "#eeeeee" },
        separator = { left = "", right = "" },
        cond = function()
          return wordCount.getWords() ~= "Not a text file"
        end,
      },
      {
        "searchcount",
      },
      {
        "selectioncount",
      },
      {
        show_macro_recording,
        color = { fg = "#333333", bg = "#ff6666" },
        separator = { left = "", right = "" },
      },
    },
    lualine_y = {
      nil,
    },
    lualine_x = {
      { getScrollPos, width = 100, padding = { left = 10, right = 1 } },
    },
    lualine_z = { nil },
  },
  inactive_sections = {
    lualine_a = { { window, color = { fg = "#26ffbb", bg = "#282828" } } },
    lualine_b = {
      {
        "diff",
        source = diff_source,
        color_added = "#a7c080",
        color_modified = "#ffdf1b",
        color_removed = "#ff6666",
      },
    },
    lualine_c = {
      function()
        return "%="
      end,
      {
        "filename",
        path = 1,
        shorting_target = 40,
        symbols = {
          modified = "󰐖 ", -- Text to show when the file is modified.
          readonly = " ", -- Text to show when the file is non-modifiable or readonly.
          unnamed = "[No Name]", -- Text to show for unnamed buffers.
          newfile = "[New]", -- Text to show for new created file before first writting
        },
      },
    },
    lualine_x = {
      { place, padding = { left = 1, right = 1 } },
    },
    lualine_y = {},
    lualine_z = {},
  },
  tabline = {},
  extensions = {
    "quickfix",
    "oil",
    "fzf",
  },
})

vim.api.nvim_create_autocmd("RecordingEnter", {
  callback = function()
    lualine.refresh()
  end,
})

vim.api.nvim_create_autocmd("RecordingLeave", {
  callback = function()
    -- This is going to seem really weird!
    -- Instead of just calling refresh we need to wait a moment because of the nature of
    -- `vim.fn.reg_recording`. If we tell lualine to refresh right now it actually will
    -- still show a recording occuring because `vim.fn.reg_recording` hasn't emptied yet.
    -- So what we need to do is wait a tiny amount of time (in this instance 50 ms) to
    -- ensure `vim.fn.reg_recording` is purged before asking lualine to refresh.
    local timer = vim.loop.new_timer()
    timer:start(
      50,
      0,
      vim.schedule_wrap(function()
        lualine.refresh()
      end)
    )
  end,
})

require("snacks").setup({
  indent = {},
  picker = {},
  -- scroll = {},
})

-- Top Pickers
map("n", "<leader><space>", function() Snacks.picker.smart() end, { noremap = true, silent = true, desc = "Smart Find Files" })
map("n", "<leader>,", function() Snacks.picker.buffers() end, { noremap = true, silent = true, desc = "Buffers" })
map("n", "<leader>/", function() Snacks.picker.grep() end, { noremap = true, silent = true, desc = "Grep" })
map("n", "<leader>:", function() Snacks.picker.command_history() end, { noremap = true, silent = true, desc = "Command History" })
map("n", "<leader>n", function() Snacks.picker.notifications() end, { noremap = true, silent = true, desc = "Notification History" })
-- find
map("n", "<leader>fb", function() Snacks.picker.buffers() end, { noremap = true, silent = true, desc = "Buffers" })
map("n", "<leader>fc", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, { noremap = true, silent = true, desc = "Find Config File" })
map("n", "<leader>ff", function() Snacks.picker.files() end, { noremap = true, silent = true, desc = "Find Files" })
map("n", "<leader>fg", function() Snacks.picker.git_files() end, { noremap = true, silent = true, desc = "Find Git Files" })
map("n", "<leader>fp", function() Snacks.picker.projects() end, { noremap = true, silent = true, desc = "Projects" })
map("n", "<leader>fr", function() Snacks.picker.resume() end, { noremap = true, silent = true, desc = "Resume" })
map("n", "<leader>fR", function() Snacks.picker.recent() end, { noremap = true, silent = true, desc = "Recent" })
-- git
map("n", "<leader>gb", function() Snacks.picker.git_branches() end, { noremap = true, silent = true, desc = "Git Branches" })
map("n", "<leader>gl", function() Snacks.picker.git_log() end, { noremap = true, silent = true, desc = "Git Log" })
map("n", "<leader>gL", function() Snacks.picker.git_log_line() end, { noremap = true, silent = true, desc = "Git Log Line" })
map("n", "<leader>gs", function() Snacks.picker.git_status() end, { noremap = true, silent = true, desc = "Git Status" })
map("n", "<leader>gS", function() Snacks.picker.git_stash() end, { noremap = true, silent = true, desc = "Git Stash" })
map("n", "<leader>gd", function() Snacks.picker.git_diff() end, { noremap = true, silent = true, desc = "Git Diff (Hunks)" })
map("n", "<leader>gf", function() Snacks.picker.git_log_file() end, { noremap = true, silent = true, desc = "Git Log File" })
-- gh
map("n", "<leader>gi", function() Snacks.picker.gh_issue() end, { noremap = true, silent = true, desc = "GitHub Issues (open)" })
map("n", "<leader>gI", function() Snacks.picker.gh_issue({ state = "all" }) end, { noremap = true, silent = true, desc = "GitHub Issues (all)" })
map("n", "<leader>gp", function() Snacks.picker.gh_pr() end, { noremap = true, silent = true, desc = "GitHub Pull Requests (open)" })
map("n", "<leader>gP", function() Snacks.picker.gh_pr({ state = "all" }) end, { noremap = true, silent = true, desc = "GitHub Pull Requests (all)" })
-- Grep
map("n", "<leader>sb", function() Snacks.picker.lines() end, { noremap = true, silent = true, desc = "Buffer Lines" })
map("n", "<leader>sB", function() Snacks.picker.grep_buffers() end, { noremap = true, silent = true, desc = "Grep Open Buffers" })
map("n", "<leader>sg", function() Snacks.picker.grep() end, { noremap = true, silent = true, desc = "Grep" })
map({ "n", "x" }, "<leader>sw", function() Snacks.picker.grep_word() end, { noremap = true, silent = true, desc = "Visual selection or word" })
-- search
map("n", '<leader>s"', function() Snacks.picker.registers() end, { noremap = true, silent = true, desc = "Registers" })
map("n", '<leader>s/', function() Snacks.picker.search_history() end, { noremap = true, silent = true, desc = "Search History" })
map("n", "<leader>sa", function() Snacks.picker.autocmds() end, { noremap = true, silent = true, desc = "Autocmds" })
map("n", "<leader>sb", function() Snacks.picker.lines() end, { noremap = true, silent = true, desc = "Buffer Lines" })
map("n", "<leader>sc", function() Snacks.picker.command_history() end, { noremap = true, silent = true, desc = "Command History" })
map("n", "<leader>sC", function() Snacks.picker.commands() end, { noremap = true, silent = true, desc = "Commands" })
map("n", "<leader>sd", function() Snacks.picker.diagnostics() end, { noremap = true, silent = true, desc = "Diagnostics" })
map("n", "<leader>sD", function() Snacks.picker.diagnostics_buffer() end, { noremap = true, silent = true, desc = "Buffer Diagnostics" })
map("n", "<leader>sh", function() Snacks.picker.help() end, { noremap = true, silent = true, desc = "Help Pages" })
map("n", "<leader>sH", function() Snacks.picker.highlights() end, { noremap = true, silent = true, desc = "Highlights" })
map("n", "<leader>si", function() Snacks.picker.icons() end, { noremap = true, silent = true, desc = "Icons" })
map("n", "<leader>sj", function() Snacks.picker.jumps() end, { noremap = true, silent = true, desc = "Jumps" })
map("n", "<leader>sk", function() Snacks.picker.keymaps() end, { noremap = true, silent = true, desc = "Keymaps" })
map("n", "<leader>sl", function() Snacks.picker.loclist() end, { noremap = true, silent = true, desc = "Location List" })
map("n", "<leader>sm", function() Snacks.picker.marks() end, { noremap = true, silent = true, desc = "Marks" })
map("n", "<leader>sM", function() Snacks.picker.man() end, { noremap = true, silent = true, desc = "Man Pages" })
map("n", "<leader>sp", function() Snacks.picker.lazy() end, { noremap = true, silent = true, desc = "Search for Plugin Spec" })
map("n", "<leader>sq", function() Snacks.picker.qflist() end, { noremap = true, silent = true, desc = "Quickfix List" })
map("n", "<leader>sR", function() Snacks.picker.resume() end, { noremap = true, silent = true, desc = "Resume" })
map("n", "<leader>su", function() Snacks.picker.undo() end, { noremap = true, silent = true, desc = "Undo History" })
map("n", "<leader>uC", function() Snacks.picker.colorschemes() end, { noremap = true, silent = true, desc = "Colorschemes" })
-- LSP
map("n", "gd", function() Snacks.picker.lsp_definitions() end, { noremap = true, silent = true, desc = "Goto Definition" })
map("n", "gD", function() Snacks.picker.lsp_declarations() end, { noremap = true, silent = true, desc = "Goto Declaration" })
map("n", "gr", function() Snacks.picker.lsp_references() end, { noremap = true, silent = true, desc = "References", nowait = true })
map("n", "gI", function() Snacks.picker.lsp_implementations() end, { noremap = true, silent = true, desc = "Goto Implementation" })
map("n", "gy", function() Snacks.picker.lsp_type_definitions() end, { noremap = true, silent = true, desc = "Goto T[y]pe Definition" })
map("n", "gai", function() Snacks.picker.lsp_incoming_calls() end, { noremap = true, silent = true, desc = "C[a]lls Incoming" })
map("n", "gao", function() Snacks.picker.lsp_outgoing_calls() end, { noremap = true, silent = true, desc = "C[a]lls Outgoing" })
map("n", "<leader>ss", function() Snacks.picker.lsp_symbols() end, { noremap = true, silent = true, desc = "LSP Symbols" })
map("n", "<leader>sS", function() Snacks.picker.lsp_workspace_symbols() end, { noremap = true, silent = true, desc = "LSP Workspace Symbols" })

require("trouble").setup()

map(
  "n",
  "<leader>xx",
  "<cmd>Trouble diagnostics toggle<cr>",
  { noremap = true, silent = true, desc = "Diagnostics (Trouble)" }
)
map(
  "n",
  "<leader>xX",
  "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
  { noremap = true, silent = true, desc = "Buffer Diagnostics (Trouble)" }
)
map(
  "n",
  "<leader>cs",
  "<cmd>Trouble symbols toggle focus=false<cr>",
  { noremap = true, silent = true, desc = "Symbols (Trouble)" }
)
map(
  "n",
  "<leader>cl",
  "<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
  { noremap = true, silent = true, desc = "LSP Definitions / references / ... (Trouble)" }
)
map(
  "n",
  "<leader>xL",
  "<cmd>Trouble loclist toggle<cr>",
  { noremap = true, silent = true, desc = "Location List (Trouble)" }
)
map(
  "n",
  "<leader>xQ",
  "<cmd>Trouble qflist toggle<cr>",
  { noremap = true, silent = true, desc = "Quickfix List (Trouble)" }
)

vim.o.timeout = true
vim.o.timeoutlen = 300

require("which-key").setup({ preset = "helix" })
