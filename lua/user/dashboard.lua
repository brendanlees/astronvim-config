local dashboard_banner = [[
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣀⣀⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠿⠿⠇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⢠⡀⢀⣠⣤⣤⣀⠀⠀⠀⠀⢀⣠⣤⣤⣀⠀⠀⠀⠀⢀⣠⣤⣤⣄⡀⠀⢲⣶⣦⠀⠀⠀⠀⢠⣶⣶⠂⣤⣤⡄⠀⣤⣤⢀⣤⣶⣶⣄⠀⣠⣴⣶⣦⣄⠀
⢸⡷⠋⠀⠀⠀⠙⣧⠀⠀⣴⠋⠀⠀⠀⠈⢳⡄⠀⣴⠏⠁⠀⠀⠈⠹⣦⠈⢿⣿⣇⠀⠀⠀⣾⣿⠇⠀⣿⣿⡇⠀⣿⣿⡟⠋⠉⢻⣿⣾⡟⠉⠙⢻⣿⣧
⢸⡇⠀⠀⠀⠀⠀⣿⠀⢸⣧⣤⣤⣤⣤⣤⣤⡇⢰⡏⠀⠀⠀⠀⠀⠀⢹⡇⠘⣿⣿⡄⠀⣼⣿⡟⠀⠀⣿⣿⡇⠀⣿⣿⡇⠀⠀⢸⣿⣿⠀⠀⠀⢸⣿⣿
⢸⡇⠀⠀⠀⠀⠀⣿⠀⢸⡇⠀⠀⠀⠀⠀⠀⠀⢸⡇⠀⠀⠀⠀⠀⠀⢸⡇⠀⠸⣿⣷⢰⣿⡿⠀⠀⠀⣿⣿⡇⠀⣿⣿⡇⠀⠀⢸⣿⣿⠀⠀⠀⢸⣿⣿
⢸⡇⠀⠀⠀⠀⠀⣿⠀⠈⢷⡀⠀⠀⠀⠀⢀⡀⠀⢿⡀⠀⠀⠀⠀⢠⡿⠁⠀⠀⢻⣿⣿⣿⠃⠀⠀⠀⣿⣿⡇⠀⣿⣿⡇⠀⠀⢸⣿⣿⠀⠀⠀⢸⣿⣿
⠸⠇⠀⠀⠀⠀⠀⠿⠀⠀⠀⠙⠳⠶⠶⠞⠋⠁⠀⠀⠙⠲⠶⠶⠞⠋⠀⠀⠀⠀⠀⠛⠛⠃⠀⠀⠀⠀⠛⠛⠃⠀⠛⠛⠃⠀⠀⠘⠛⠛⠀⠀⠀⠘⠛⠛]]
local dashboard_lines = vim.split(dashboard_banner, "\n")
local dashboard_width = math.max(unpack(vim.tbl_map(vim.fn.strdisplaywidth, dashboard_lines)))

local M = {}

function M.options()
  return {
    enabled = true,
    width = dashboard_width,
    preset = {
      header = dashboard_banner,
      keys = {
        { key = "f", action = "<Leader>ff", desc = "Find files" },
        { key = "w", action = "<Leader>fw", desc = "Search text" },
        { key = "b", action = "gb", desc = "Buffers" },
        { key = "r", action = "<Leader>fo", desc = "Recent files" },
        { key = "k", action = "<Leader>fk", desc = "Keymaps" },
        { key = "g", action = "<Leader>gg", desc = "LazyGit" },
        { key = "n", action = "<Leader>n", desc = "New file" },
        { key = "c", action = "<Leader>fa", desc = "Configuration" },
        { key = "L", action = ":Lazy", desc = "Plugins" },
        { key = "q", action = ":qa", desc = "Quit" },
      },
    },
    sections = {
      { section = "header", padding = 1 },
      { section = "keys", padding = 1 },
      { section = "startup" },
    },
  }
end

return M
