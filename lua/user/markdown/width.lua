local M = {}
local last_kind

local function is_active() return _G.NoNeckPain ~= nil and _G.NoNeckPain.state ~= nil and _G.NoNeckPain.state.enabled end

-- Apply the default only when the focused file switches between markdown and other files.
-- A manual <Leader>z toggle then holds until the next switch, rather than being undone on every buffer change.
function M.update(buf)
  if not vim.api.nvim_buf_is_valid(buf) or buf ~= vim.api.nvim_get_current_buf() then return end
  local bo = vim.bo[buf]
  -- Dashboards, file trees, terminals and pickers are not files; leave the layout alone for them.
  if bo.buftype ~= "" or bo.filetype == "" then return end
  local kind = bo.filetype == "markdown" and "markdown" or "file"
  if kind == last_kind then return end
  last_kind = kind
  if kind == "markdown" then
    local plugin = require "no-neck-pain"
    if not is_active() then plugin.enable "markdown" end
  elseif is_active() then
    require("no-neck-pain").disable()
  end
end

function M.setup()
  vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
    group = vim.api.nvim_create_augroup("markdown_width", { clear = true }),
    -- Filetype is usually detected after BufEnter, so the first pass often sees no filetype.
    callback = function(args)
      vim.schedule(function() M.update(args.buf) end)
    end,
  })
end

return M
