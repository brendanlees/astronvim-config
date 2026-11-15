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
  spec("snacks", "folke/snacks.nvim"),
}, {
  root = vim.env.NVIM_TEST_PLUGINS,
  lockfile = vim.env.NVIM_TEST_TMP .. "/lazy-lock.json",
  install = { missing = false },
  checker = { enabled = false },
  change_detection = { enabled = false },
})
local snacks = require "snacks"
local function feed(keys) vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), "xt", false) end
local opts = snacks.config
assert(opts.scroll.enabled == false, "Snacks smooth scrolling must stay disabled")
assert(not snacks.scroll.enabled, "Snacks smooth scrolling must not start")
assert(
  opts.image.enabled and opts.image.doc.enabled and opts.image.doc.float and not opts.image.doc.inline,
  "Document images should use cursor-line floats, not inline rendering"
)
assert(not opts.image.math.enabled, "Image support should not add automatic math rendering")
assert(opts.dashboard.enabled and opts.lazygit.win.position == "float")

local project = vim.env.NVIM_TEST_TMP .. "/project"
vim.fn.mkdir(project, "p")
vim.fn.system { "git", "init", "--quiet", project }
assert(vim.v.shell_error == 0, "Could not create a test repository")
vim.fn.system { "magick", "-size", "8x8", "xc:red", project .. "/preview.jpg" }
assert(vim.v.shell_error == 0, "ImageMagick could not create the image fixture")
local converted = snacks.image.convert.convert { src = project .. "/preview.jpg" }
converted:run()
assert(vim.wait(5000, function() return converted:done() end, 10), "Image conversion timed out")
assert(converted:ready(), converted:error())
assert(vim.fn.filereadable(converted.file) == 1 and converted.file:match "%.png$", "Snacks did not convert JPEG to PNG")
assert(
  converted.meta.info.size.width == 8 and converted.meta.info.size.height == 8,
  "Image metadata was not read correctly"
)

vim.cmd.enew()
local markdown = vim.api.nvim_get_current_buf()
vim.api.nvim_buf_set_name(markdown, project .. "/example.md")
vim.api.nvim_buf_set_lines(markdown, 0, -1, false, { "![Example](preview.jpg)", "", "Plain text" })
vim.bo.filetype = "markdown"
vim.treesitter.start(markdown, "markdown")
vim.treesitter.get_parser(markdown):parse(true)
vim.api.nvim_win_set_cursor(0, { 1, 0 })
local resolved
snacks.image.doc.at_cursor(function(src) resolved = src end)
assert(vim.wait(2000, function() return resolved ~= nil end, 10), "Image link under the cursor was not detected")
assert(
  resolved == vim.uv.fs_realpath(project .. "/preview.jpg"),
  "Relative image link was not resolved: " .. tostring(resolved)
)
-- Verify automatic hover events without sending graphics to the headless terminal.
local hover, hovers = snacks.image.doc.hover, 0
snacks.image.doc.hover = function() hovers = hovers + 1 end
snacks.image.doc._attach(markdown)
assert(vim.wait(1000, function() return hovers > 0 end, 10), "Image hover did not attach")
local before = hovers
vim.api.nvim_win_set_cursor(0, { 3, 0 })
vim.api.nvim_exec_autocmds("CursorMoved", { buffer = markdown })
assert(vim.wait(1000, function() return hovers > before end, 10), "Cursor movement did not update image hover")
snacks.image.doc.hover = hover
vim.bo.modified = false
vim.cmd.enew()

local dashboard = snacks.dashboard()
local rendered = table.concat(vim.api.nvim_buf_get_lines(dashboard.buf, 0, -1, false), "\n")
for _, line in ipairs(vim.split(require("user.dashboard").options().preset.header, "\n")) do
  assert(rendered:find(line, 1, true), "Dashboard did not render the static logo")
end
for _, label in ipairs { "Find files", "Buffers", "Keymaps", "LazyGit", "Plugins" } do
  assert(rendered:find(label, 1, true), "Dashboard is missing " .. label)
end
assert(not rendered:find("Session", 1, true), "Dashboard should not advertise disabled session management")
for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  assert(vim.bo[buf].buftype ~= "terminal", "Dashboard must not launch a terminal")
end
feed "b"
assert(vim.wait(2000, function() return #snacks.picker.get() > 0 end, 10), "Dashboard buffer action did not work")
local picker = snacks.picker.get()[1]
assert(picker.opts.source == "buffers")
picker:close()
if dashboard.win and vim.api.nvim_win_is_valid(dashboard.win) then vim.api.nvim_win_close(dashboard.win, true) end
vim.cmd.cd(project)
feed " gg"
local terminal = snacks.terminal.list()[1]
assert(terminal and terminal:valid(), "LazyGit shortcut did not open a terminal")
assert(vim.api.nvim_win_get_config(terminal.win).relative == "editor", "LazyGit must open in a float")
local job = vim.b[terminal.buf].terminal_job_id
assert(job and vim.fn.jobwait({ job }, 100)[1] == -1, "LazyGit exited instead of opening")
vim.api.nvim_chan_send(job, "q")
assert(vim.wait(3000, function() return vim.fn.jobwait({ job }, 0)[1] ~= -1 end, 10), "LazyGit did not quit")
print "PASS: smooth scrolling disabled, static dashboard logo and keys, buffers, images, and LazyGit"
