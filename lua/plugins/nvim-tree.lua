return {
  -- Override nvim-tree config
  {
    "nvim-tree/nvim-tree.lua",
    opts = {
      filters = {
        dotfiles = false,
        git_ignored = false, -- This makes files in .gitignore visible
        custom = { "^\\.git$" } -- Optionally, you can still hide the .git directory
      },
      git = {
        enable = true,
        ignore = false, -- Important for showing gitignored files
      },
    },
  },
}
