-- Adapted from vim-herdr-navigation at the commit pinned in .chezmoidata/herdr.yml.
-- Loaded after plugins so these mappings override vim-tmux-navigator.
local function navigate(wincmd, dir)
  local previous = vim.api.nvim_get_current_win()
  vim.cmd("wincmd " .. wincmd)
  if vim.api.nvim_get_current_win() ~= previous then return end

  if vim.env.HERDR_PANE_ID and vim.env.HERDR_PANE_ID ~= "" then
    local herdr = vim.env.HERDR_BIN_PATH
    if not herdr or herdr == "" then herdr = "herdr" end
    -- Target this pane explicitly: `--current` resolves to the server's
    -- globally focused pane, which is not necessarily the one we are in.
    vim.fn.system { herdr, "pane", "focus", "--direction", dir, "--pane", vim.env.HERDR_PANE_ID }
  elseif vim.env.TMUX and vim.env.TMUX ~= "" then
    local tmux_direction = { left = "Left", down = "Down", up = "Up", right = "Right" }
    pcall(vim.cmd, "TmuxNavigate" .. tmux_direction[dir])
  elseif vim.env.REX_BLOCK and vim.env.REX_BLOCK ~= "" then
    -- Checked last: Rex is the outermost multiplexer when Herdr or tmux runs
    -- inside it. The CLI defaults to the session holding REX_BLOCK.
    vim.fn.system { "rex", "focus", dir }
  end
end

local function map(lhs, wincmd, dir)
  vim.keymap.set("n", lhs, function() navigate(wincmd, dir) end, {
    silent = true,
    noremap = true,
    desc = "Navigate " .. dir .. " (vim/herdr/tmux/rex)",
  })
end

local M = {}

function M.setup()
  map("<C-h>", "h", "left")
  map("<C-j>", "j", "down")
  map("<C-k>", "k", "up")
  map("<C-l>", "l", "right")
end

return M
