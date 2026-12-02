return {
  {
    "nvim-mini/mini.surround",
    version = "*",
    build = false,
    keys = {
      { "gsa", mode = { "n", "x" }, desc = "Add surrounding" },
      { "gsd", desc = "Delete surrounding" },
      { "gsr", desc = "Replace surrounding" },
      { "gsf", desc = "Find surrounding to the right" },
      { "gsF", desc = "Find surrounding to the left" },
      { "gsh", desc = "Highlight surrounding" },
    },
    opts = {
      -- Keep s available for Flash jumps.
      mappings = {
        add = "gsa",
        delete = "gsd",
        replace = "gsr",
        find = "gsf",
        find_left = "gsF",
        highlight = "gsh",
      },
    },
  },
}
