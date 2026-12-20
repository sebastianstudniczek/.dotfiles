return {
  {
    "jay-babu/mason-nvim-dap.nvim",
    opts = {
      handlers = {
        coreclr = function() end, -- Don't setup netcoredbg adapter, use easy-dotnet.nvim instead
      },
    },
  },
  {
    "mfussenegger/nvim-dap",
    dependencies = { "igorlfs/nvim-dap-view" },
  },
}
