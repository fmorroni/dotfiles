return {
  {
    -- dir = "~/repos/snacks.nvim/",
    "fmorroni/snacks.nvim",
    ---@type snacks.Config
    opts = {
      -- https://github.com/folke/snacks.nvim/blob/main/docs/picker.md#%EF%B8%8F-config
      picker = require("plugins.snacks.pickers"),

      -- Sub-plugin specific configs
      explorer = {
        -- your explorer configuration comes here
        -- or leave it empty to use the default settings
        -- refer to the configuration section below
      },
      lazygit = {
        win = {
          -- style = "float",
          style = {
            height = 0.95,
            width = 0.95,
          },
        },
      },
      notifier = {
        width = { max = 0.9 },
      },
      dashboard = {
        preset = {
          keys = {},
        },
      },
    },
    keys = {
      -- Disable --
      { "<leader>:", false },
      -------------
      {
        "<leader>ghg",
        function() Snacks.picker.git_grep_hunks() end,
        desc = "Git grep hunks",
      },
      {
        "<leader>gD",
        function() require("plugins.snacks.pickers.sources.git_diff_origin.base").resume() end,
        desc = "Git Diff (review base)",
      },
      {
        "<leader>gB",
        function() require("plugins.snacks.pickers.sources.git_diff_origin.base").pick() end,
        mode = { "n", "x" },
        desc = "Git Diff (pick review base)",
      },
      {
        "<leader>go",
        function() Snacks.gitbrowse() end,
        mode = { "n", "x" },
        desc = "Git Browse (open)",
      },
      {
        "<leader>gX",
        function() require("plugins.snacks.pickers.sources.git_diff_origin.base").reset() end,
        desc = "Git Diff (reset review base to origin)",
      },
      {
        "<leader>gd",
        function() Snacks.picker.resume({ source = "git_diff_latest_commit" }) end,
        desc = "Git Diff (HEAD~1)",
      },
      {
        "<leader>gi",
        function() Snacks.picker.resume({ source = "git_diff_index" }) end,
        desc = "Git Diff (index)",
      },
    },
  },
}
