local M = {}

function M.setup()
  -- Fall back to OSC 52 clipboard for the + and * registers when no functional
  -- native clipboard tool is found. Requires Neovim 0.10+ and a terminal that
  -- supports OSC 52 (WezTerm, iTerm2, Kitty, Ghostty, etc.).
  -- We check not only whether clipboard tools are installed, but also whether
  -- their display server is available ($DISPLAY for X11, $WAYLAND_DISPLAY for
  -- Wayland). This ensures that tools like xclip or wl-copy on a headless server
  -- or in an SSH session without display forwarding correctly fall through to
  -- OSC 52. Fixes clipboard issues when running Neovim on a remote server from a
  -- local tmux session.
  local has_osc52, osc52 = pcall(require, "vim.ui.clipboard.osc52")
  local has_native_clipboard = (vim.fn.executable "pbcopy" == 1)
    or (vim.fn.executable "xclip" == 1 and vim.env.DISPLAY)
    or (vim.fn.executable "xsel" == 1 and vim.env.DISPLAY)
    or (vim.fn.executable "wl-copy" == 1 and vim.env.WAYLAND_DISPLAY)
  if not has_osc52 or has_native_clipboard then return end

  -- Reads are never sent to the terminal: Herdr and tmux don't answer them, and
  -- Herdr's environment doesn't survive SSH, so with unnamedplus every put would
  -- stall for up to 10 seconds. Puts reuse Neovim's last copy; paste text copied
  -- elsewhere with the terminal's paste key.
  local copied = {}
  local function copy(reg)
    local send = osc52.copy(reg)
    return function(lines, regtype)
      copied[reg] = { lines, regtype }
      send(lines)
    end
  end
  local function paste(reg)
    return function() return copied[reg] or { {}, "v" } end
  end
  vim.g.clipboard = {
    name = "OSC 52",
    copy = { ["+"] = copy "+", ["*"] = copy "*" },
    paste = { ["+"] = paste "+", ["*"] = paste "*" },
  }
end

return M
