return {
  -- LazyVim dap.core pulls this in; nvim-dap-view replaces it
  { "rcarriga/nvim-dap-ui", enabled = false },
  {
    "igorlfs/nvim-dap-view",
    lazy = true, -- loaded as a dependency of nvim-dap
    version = "1.*",
    opts = {
      auto_toggle = true,
      virtual_text = {
        -- Use nvim-dap-virtual-text plugin for now since this one lacks some features
        -- evaluate later
        enabled = false,
      },
    },
  },
}
