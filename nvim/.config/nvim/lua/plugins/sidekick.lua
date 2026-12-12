return {
  "folke/sidekick.nvim",
  dependencies = {
    "willian/sidekick-rex.nvim",
  },
  config = function(_, opts)
    require("sidekick-rex").setup()
    require("sidekick").setup(opts)
  end,
  opts = {
    cli = {
      mux = {
        enabled = true,
        backend = vim.env.REX_BLOCK and not vim.env.TMUX and "rex" or "tmux",
        create = "window",
        split = { size = 0.4 },
      },
    },
    nes = {
      enabled = false,
    },
    copilot = {
      status = {
        enabled = false,
      },
    },
  },
  keys = {
    {
      "<leader>ao",
      function()
        require("sidekick.cli").toggle({ name = "opencode", focus = true })
      end,
      desc = "Sidekick OpenCode",
    },
    {
      "<leader>ac",
      function()
        require("sidekick.cli").toggle({ name = "claude", focus = true })
      end,
      desc = "Sidekick Claude Code",
    },
  },
}
