-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set
local unmap = vim.keymap.del

map("n", "<leader>o", 'o<ESC>0"_D', { desc = "Newline beneath" })
map("n", "<leader>O", 'O<ESC>0"_D', { desc = "Newline above" })

map("n", "<leader>:", "q:", { desc = "Open advanced command line" })

-- Better paste
map("v", "p", "p:let @+=@0<CR>", { silent = true })
-- In select mode make p insert letter p instead of pasting.
map("s", "p", "p")

map("n", "<c-p>", "<c-i>")
map("n", "<tab>", ">>")
map("n", "<s-tab>", "<<")
map("v", "<tab>", ">gv")
map("v", "<s-tab>", "<gv")

map("i", ";;", "<ESC>A;<ESC>")

map("n", "<leader>Th", function()
  local result = vim.treesitter.get_captures_at_cursor(0)
  vim.notify(vim.inspect(result))
end, { desc = "Show capture groups at cursor" })

local yank_path_line = function(expand_str)
  local path = vim.fn.expand(expand_str)
  local s, e = vim.fn.line("v"), vim.fn.line(".")
  if s > e then
    s, e = e, s
  end
  local lines = s == e and tostring(s) or (s .. "-" .. e)
  local result = path .. ":" .. lines
  vim.fn.setreg("+", result)
  if vim.bo.modified then
    vim.notify(
      ('Yanked "%s"\nBuffer has unsaved changes, line numbers may not match the file on disk'):format(result),
      vim.log.levels.WARN
    )
  else
    vim.notify(('Yanked "%s"'):format(result), vim.log.levels.INFO)
  end
  vim.cmd("normal! " .. vim.keycode("<Esc>"))
end

-- Copy path with line number to clipboard
map(
  { "n", "x" },
  "<leader>yp",
  function() yank_path_line("%:.") end,
  { desc = "Copy `<relative path>:<line[-line]>` to clipboard" }
)
map(
  { "n", "x" },
  "<leader>Yp",
  function() yank_path_line("%:p") end,
  { desc = "Copy `<absolute path>:<line[-line]>` to clipboard" }
)

-- Window resizing

map("n", "<c-.>", [[<cmd>vertical resize +5<cr>]], { desc = "Increase window width" })
map("n", "<c-,>", [[<cmd>vertical resize -5<cr>]], { desc = "Decrease window width" })
map("n", "<c-s-.>", [[<cmd>horizontal resize +2<cr>]], { desc = "Increase window height" })
map("n", "<c-s-,>", [[<cmd>horizontal resize -2<cr>]], { desc = "Increase window height" })

-- From: /home/franco/.local/share/nvim/lazy/LazyVim/lua/lazyvim/config/keymaps.lua:25
-- Move Lines
map("n", "<Plug>(my-move-down)", "<cmd>execute 'move .+' . v:count1<cr>==")
map("i", "<Plug>(my-move-down)", "<esc><cmd>m .+1<cr>==gi")
map("v", "<Plug>(my-move-down)", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv")
map("n", "<Plug>(my-move-up)", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==")
map("i", "<Plug>(my-move-up)", "<esc><cmd>m .-2<cr>==gi")
map("v", "<Plug>(my-move-up)", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv")

-- Persistence

map("n", "<leader>qw", function() require("persistence").save() end, { desc = "Save current session" })

map("n", "<leader>qD", function()
  vim.fn.delete(require("persistence").current())
  require("persistence").stop()
  vim.notify(
    "Session cleared and persistence stopped.\n"
      .. 'Save manually, restart with `require("persistence").start()` or reset neovim to keep track of session again',
    vim.log.levels.WARN
  )
end, { desc = "Delete current session" })

-- Scroll LSP docs, otherwise move lines
map({ "n", "i", "v", "s" }, "<A-j>", function()
  if require("noice.lsp").scroll(4) then return "" end
  return "<Plug>(my-move-down)"
end, {
  expr = true,
  remap = true,
  silent = true,
  desc = "Scroll docs / Move Down",
})

map({ "n", "i", "v", "s" }, "<A-k>", function()
  if require("noice.lsp").scroll(-4) then return "" end
  return "<Plug>(my-move-up)"
end, {
  expr = true,
  remap = true,
  silent = true,
  desc = "Scroll docs / Move Up",
})

-- Add undo break-points
map("i", ",", ",<c-g>u")
map("i", ".", ".<c-g>u")
map("i", ";", ";<c-g>u")
map("i", "(", "(<c-g>u")
map("i", "[", "[<c-g>u")
map("i", "=", "=<c-g>u")
map("i", '"', '"<c-g>u')
map("i", "<space>", "<space><c-g>u")
map("i", "<CR>", "<CR><c-g>u")

---- Disable ----

-- Disable tabline toggle
unmap("n", "<leader>uA")
-- Disable tabs
unmap("n", "<leader><tab>l")
unmap("n", "<leader><tab>o")
unmap("n", "<leader><tab>f")
unmap("n", "<leader><tab><tab>")
unmap("n", "<leader><tab>]")
unmap("n", "<leader><tab>d")
unmap("n", "<leader><tab>[")
