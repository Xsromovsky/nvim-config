return {
  -- regex first: if treesitter returns no refs, regex still runs on retry via provider order
  providers = { "regex", "treesitter" },

  delay = 100,

  filetypes_denylist = {
    "dirbuf",
    "dirvish",
    "fugitive",
  },

  -- Python: regex word match is reliable on large test files; treesitter locals often empty
  filetype_overrides = {
    python = {
      providers = { "regex" },
    },
  },

  under_cursor = true,
  min_count_to_highlight = 1,

  disable_keymaps = true,
}
