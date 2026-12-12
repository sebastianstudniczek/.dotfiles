-- -@diagnostic disable: missing-fields
return {
  {
    "GustavEikaas/easy-dotnet.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "folke/snacks.nvim" },
    config = function()
      local dotnet = require("easy-dotnet")

      ---@type easy-dotnet.Options
      local cfg = {
        lsp = {
          enabled = true,
          preload_roslyn = true,
          bulk_filewatcher_registrations = false,
          easy_dotnet_extension_enabled = true,
          enhanced_rename = true,
          create_type_from_usage = true,
          -- problematic with stacked branches and rebases
          restart_roslyn_on_branch_change = false,
          daemon_mode = true,
          razor = {
            enabled = false,
          },
        },
        --INFO: Snacks is somehow ignoring shellslash option and passing forward slash path
        --while using it as picker to choose dll to debug
        picker = "snacks",
        auto_bootstrap_namespace = {
          enabled = false,
          type = "file_scoped",
        },
        test_runner = {
          neotest_integration = true,
          viewmode = "vsplit",
          vsplit_width = 70,
          auto_start_testrunner = false,
        },
        debugger = {
          engine = "sharpdbg",
        },
        diagnostics = {
          default_severity = "warning",
          setqflist = true,
        },
        ---@type easy-dotnet.Notifications
        notifications = {
          handler = function(start_event)
            local is_project_loading = start_event.job.name:find("^Loading") ~= nil
            if is_project_loading then
              return nil
            end

            local title = is_project_loading and "Loading project..." or start_event.job.name
            local fidget_handler = require("fidget.progress").handle.create({
              title = title,
              message = title,
              lsp_client = {
                name = "easy-dotnet",
              },
            })

            ---@param finished_event easy-dotnet.Job.Event
            return function(finished_event)
              if finished_event.success then
                fidget_handler.message = is_project_loading and "Project loaded" or finished_event.job.on_success_text
              else
                fidget_handler.message = is_project_loading and "Project loading failed"
                  or finished_event.job.on_error_text
              end
              fidget_handler:finish()
            end
          end,
        },
      }

      dotnet.setup(cfg)

      vim.keymap.set("n", "<leader>cb", function()
        dotnet.build_solution_quickfix()
      end, {
        desc = "Build solution",
      })
    end,
  },
}
