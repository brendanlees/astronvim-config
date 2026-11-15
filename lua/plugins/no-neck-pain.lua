---@type LazySpec
return {
  "shortcuts/no-neck-pain.nvim",
  version = "*",
  cmd = { "NoNeckPain", "NoNeckPainToggleLeftSide", "NoNeckPainToggleRightSide" },
  keys = {
    { "<Leader>z", "<cmd>NoNeckPain<cr>", desc = "Toggle No Neck Pain" },
  },
  -- Width of the centred text column. Markdown turns it on automatically; see lua/user/markdown/width.lua.
  opts = { width = 90 },
  init = function() require("user.markdown.width").setup() end,
}
