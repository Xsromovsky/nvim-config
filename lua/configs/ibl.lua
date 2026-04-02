require("ibl").setup({
  indent = {
    char = "│",
    tab_char = "│",
  },
  scope = { show_start = false, show_end = false },
  -- Rainbow colors
  highlight = {
    groups = {
      "IblIndent1", "IblIndent2", "IblIndent3", "IblIndent4",
      "IblIndent5", "IblIndent6"
    }
  }
})
