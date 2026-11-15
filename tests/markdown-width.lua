vim.opt.rtp:prepend(vim.env.NVIM_TEST_ROOT)
vim.go.loadplugins = true
vim.opt.rtp:prepend(vim.env.NVIM_TEST_PLUGINS .. "/lazy.nvim")
vim.opt.rtp:append(vim.env.NVIM_TEST_SITE)
vim.g.mapleader = " "
vim.o.swapfile = false
vim.o.hidden = true
vim.o.columns = 160
vim.o.lines = 50
local function spec(file, name)
  local plugin = dofile(vim.env.NVIM_TEST_ROOT .. "/lua/plugins/" .. file .. ".lua")
  assert(plugin[1] == name, "Missing plugin: " .. name)
  return plugin
end
require("lazy").setup({
  spec("no-neck-pain", "shortcuts/no-neck-pain.nvim"),
}, {
  root = vim.env.NVIM_TEST_PLUGINS,
  lockfile = vim.env.NVIM_TEST_TMP .. "/lazy-lock.json",
  install = { missing = false },
  checker = { enabled = false },
  change_detection = { enabled = false },
})

local project = vim.env.NVIM_TEST_TMP .. "/notes"
vim.fn.mkdir(project, "p")
local long_line = ("word "):rep(40)
vim.fn.writefile({ "# Note", "", long_line }, project .. "/note.md")
vim.fn.writefile({ "# Other", "" }, project .. "/other.md")
vim.fn.writefile({ "local answer = 42" }, project .. "/code.lua")

local function plugin_active()
  return _G.NoNeckPain ~= nil and _G.NoNeckPain.state ~= nil and _G.NoNeckPain.state.enabled
end
local function width_is(expected)
  return function() return vim.api.nvim_win_get_width(0) == expected end
end
-- The plugin's width includes the two separators beside the centred window, so the text window is 88 here.
local function narrow()
  local width = vim.api.nvim_win_get_width(0)
  return width >= 86 and width <= 90
end

assert(not plugin_active(), "No Neck Pain should not load before a markdown file opens")
vim.cmd.edit(vim.fn.fnameescape(project .. "/note.md"))
assert(vim.wait(2000, narrow, 10), "Markdown did not get a centred column of about 90 columns")
assert(_G.NoNeckPain.config.width == 90, "Configured width should be 90")
assert(vim.bo.textwidth == 0, "Markdown must not hard-wrap with textwidth")
assert(vim.api.nvim_buf_get_lines(0, 2, 3, false)[1] == long_line, "Markdown source was rewrapped")

vim.cmd.edit(vim.fn.fnameescape(project .. "/code.lua"))
assert(vim.wait(2000, function() return not plugin_active() end, 10), "Code should turn the centred column off")
assert(vim.wait(2000, width_is(160), 10), "Code window was left squeezed")
assert(#vim.api.nvim_tabpage_list_wins(0) == 1, "Code should not keep side windows")

vim.cmd.edit(vim.fn.fnameescape(project .. "/note.md"))
assert(vim.wait(2000, narrow, 10), "Returning to markdown did not restore the column")

-- Manual toggles should hold until the next switch between markdown and other files.
vim.cmd "NoNeckPain"
assert(vim.wait(2000, width_is(160), 10), "Manual toggle did not turn the column off")
vim.cmd.edit(vim.fn.fnameescape(project .. "/other.md"))
vim.wait(200, function() return false end, 10)
assert(width_is(160)(), "Another markdown file re-enabled the column after a manual toggle off")
vim.cmd "NoNeckPain"
assert(vim.wait(2000, narrow, 10), "Manual toggle on did not restore the column")

-- Scratch and special buffers keep whatever layout they were given.
vim.cmd.enew()
vim.bo.buftype = "nofile"
vim.bo.filetype = "scratch"
vim.wait(200, function() return false end, 10)
assert(narrow(), "A scratch buffer should not change the column")

print "PASS: markdown gets a 90-column centred text column, code and manual toggles are respected, and buffers stay unwrapped"
