return {
  {
    "nvim-mini/mini.keymap",
    event = "VeryLazy",
    opts = {},
  },
  {
    "folke/lazydev.nvim",
    dependencies = {
      "jocades/rex-types",
    },
    opts = {
      library = {
        { path = "rex-types/types", words = { "rex" } },
        { path = "easy-dotnet.nvim", words = { "easy%-dotnet" } },
      },
    },
  },
  {
    "nmac427/guess-indent.nvim",
    config = function()
      require("guess-indent").setup({})
    end,
  },
  {
    "folke/flash.nvim",
    opts = {
      modes = {
        search = {
          enabled = false,
        },
      },
    },
  },
  {
    "stevearc/quicker.nvim",
    ft = "qf",
    ---@module "quicker"
    ---@type quicker.SetupOptions
    opts = {
      edit = {
        enabled = false,
      },
    },
  },
  {
    "rmagatti/goto-preview",
    dependencies = { "rmagatti/logger.nvim" },
    event = "BufEnter",
    config = function()
      require("goto-preview").setup({
        default_mappings = true,
      })
    end,
  },
}
