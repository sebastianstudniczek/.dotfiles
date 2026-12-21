local leader = "ctrl+a>"
local terminal = "com.superlogical.terminal"
local sesh = "sesh"

--------------------------------------------------------------------------------
-- Key bindings
--------------------------------------------------------------------------------

-- Free these keys from Rex's defaults
for _, key in ipairs({ "alt+k" }) do
	rex.unbind(key)
end

-- Noop bind to ignore F24 which is used as super key
rex.bind("f24", function()
	return true
end)

-- Tabs
rex.bind(leader .. "c", "client.tab.new")
rex.bind(leader .. "shift+x", "client.tab.close")
for i = 1, 9 do
	rex.bind(leader .. i, "client.tab.goto", { index = i })
end

-- Panes
rex.bind(leader .. "x", "pane.close")
rex.bind(leader .. "shift+\\", "pane.split", { direction = "right" })
rex.bind(leader .. "p", "pane.new_floating")
rex.bind(leader .. "[", "pane.copy_mode.enter")

-- Misc
rex.bind("ctrl+[", "pane.send_key", { key = "escape" })
rex.bind(leader .. "shift+r", "client.config.reload")

-- Setup rex-navigator
-- TODO: Verify plugin manager usage
local nvim_data = nil

local is_windows = os.getenv("OS") == "Windows_NT"
if is_windows then
	nvim_data = os.getenv("LOCALAPPDATA") .. "/nvim-data"
else
	nvim_data = (os.getenv("XDG_DATA_HOME") or (os.getenv("HOME") .. "/.local/share")) .. "/nvim"
end

local plugin = nvim_data .. "/lazy/rex-navigator.nvim"

local ok, err = pcall(function()
	dofile(plugin .. "/rex/navigator.lua").setup({
		passthrough = { "fzf", "sesh", "lazygit" },
	})
end)
if not ok then
	rex.log("warn", "rex-navigator not loaded: " .. tostring(err))
end

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

-- The focused pane's directory: what its shell last reported, else its foreground process's.
local function focused_cwd(ctx)
	local reported = rex.block.call(terminal, "pwd", { block_id = ctx.block_id })
	if reported and reported.pwd then
		-- file://host/C:/Users/me%20x -> C:/Users/me x
		local path = reported.pwd:gsub("^file://[^/]*", "")
		path = path:gsub("%%(%x%x)", function(hex)
			return string.char(tonumber(hex, 16))
		end)
		return (path:gsub("^/(%a:)", "%1"))
	end
	local proc = rex.block.call(terminal, "process", { block_id = ctx.block_id })
	return proc and proc.foreground and proc.foreground.cwd
end

-- A terminal block. A command starts directly, skipping the shell and its profile;
-- without one, the default interactive shell starts.
local function terminal_block(command, cwd)
	return rex.layout.block({
		flavor = terminal .. ".shell",
		options = {
			command = command,
			cwd = cwd,
			shell = command and "none" or nil,
		},
	})
end

-- Opens a focused floating layer, raising its error if it fails.
local function open_layer(bounds, layout)
	local _, err = rex.session.new_layer({ bounds = bounds, layout = layout, focus = true })
	if err then
		error(err, 0)
	end
end

--------------------------------------------------------------------------------
-- Floating terminals
--------------------------------------------------------------------------------

local function float(spec)
	rex.action({
		name = spec.name,
		title = spec.title,
		keywords = spec.keywords,
		run = function(ctx)
			open_layer(spec.bounds or { 0.05, 0.05, 0.9, 0.9 }, terminal_block(spec.command, focused_cwd(ctx)))
		end,
	})
end

float({ name = "lazygit_float", title = "Lazygit", command = { "lazygit" } })

rex.bind(leader .. "g", "lazygit_float")

--------------------------------------------------------------------------------
-- sesh
--------------------------------------------------------------------------------

-- A new list: the items of prefix, then those of args.
local function argv(prefix, args)
	local list = {}
	for _, v in ipairs(prefix) do
		list[#list + 1] = v
	end
	for _, v in ipairs(args) do
		list[#list + 1] = v
	end
	return list
end

-- Runs sesh in the background and returns what it printed.
local function run_sesh(ctx, args)
	local r, err = rex.exec(argv({ sesh }, args), {
		env = { REX_BLOCK = ctx.block_id or "rex" },
		timeout = 10,
	})
	if not r then
		error(err or ("sesh " .. args[1] .. " failed"), 0)
	end
	if not r.ok then
		error(r.stderr ~= "" and r.stderr or ("sesh " .. args[1] .. " failed"), 0)
	end
	return r.stdout
end

-- Runs an interactive sesh command in a floating terminal. SESH_REX_CLIENT tells sesh
-- which client to act for. The terminal's env option is in the server's schema
-- (rex api call block_creator.list), though not yet in the Lua docs.
local function sesh_popup(ctx, args, bounds)
	open_layer(
		bounds,
		rex.layout.block({
			flavor = terminal .. ".shell",
			options = {
				command = argv({ sesh }, args),
				shell = "none",
				env = { SESH_REX_CLIENT = ctx.client_id or "" },
			},
		})
	)
end

rex.action({
	name = "sesh_pick",
	title = "Sesh Picker",
	category = "Sessions",
	run = function(ctx)
		sesh_popup(ctx, { "picker", "--icons" }, { 0.1, 0.1, 0.8, 0.8 })
	end,
})

rex.action({
	name = "sesh_url",
	title = "Sesh Open URLs",
	category = "Sessions",
	run = function(ctx)
		if run_sesh(ctx, { "url", "--list" }):match("^%s*$") then
			error("No URLs in this pane", 0)
		end
		sesh_popup(ctx, { "url" }, { 0.25, 0.1, 0.5, 0.8 })
	end,
})

rex.action({
	name = "sesh_last",
	title = "Sesh Last Session",
	category = "Sessions",
	run = function(ctx)
		run_sesh(ctx, { "last" })
	end,
})

rex.bind(leader .. "k", "sesh_pick")
