-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
vim.keymap.set({ "n", "v" }, "<leader>fy", function()
  local path = vim.fn.expand("%:.") -- relative path (use "%:p" for full path)
  local line1 = vim.fn.line("v")
  local line2 = vim.fn.line(".")
  if line1 > line2 then
    line1, line2 = line2, line1
  end

  local result = line1 == line2 and (path .. ":" .. line1) or (path .. ":" .. line1 .. "-" .. line2)
  vim.fn.setreg("+", result)
  vim.notify("Copied: " .. result)
end, { desc = "Copy file path and line(s)" })
