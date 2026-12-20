return {
  {
    "baggiponte/rex-navigator.nvim",
    main = "rex-navigator",
    enabled = vim.env.REX_BLOCK ~= nil and vim.env.REX_BLOCK ~= "",
    lazy = false,
    opts = {},
    keys = {
      { "<c-h>", "<Plug>(RexNavigateLeft)" },
      { "<c-j>", "<Plug>(RexNavigateDown)" },
      { "<c-k>", "<Plug>(RexNavigateUp)" },
      { "<c-l>", "<Plug>(RexNavigateRight)" },
    },
  },
}
