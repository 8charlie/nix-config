-- home/hammerspoon.nix links PaperWM.spoon, pinned in flake.lock, into
-- ~/.local/share. Tell hs.loadSpoon to look there.
package.path = os.getenv("HOME") .. "/.local/share/hammerspoon/Spoons/?.spoon/init.lua;" .. package.path

PaperWM = hs.loadSpoon("PaperWM")

-- layout mirrors dots/niri/config.kdl
PaperWM.window_gap = 7
PaperWM.window_ratios = { 1 / 3, 1 / 2, 2 / 3 } -- widths that cycle_width steps through
hs.window.animationDuration = 0 -- place windows instantly, like `animations { off }`

hs.autoLaunch(true) -- register as a login item

-- Run InstantSpaceSwitcher and window moves in-process. Until the next
-- rebuild, or if Hammerspoon changes Lua versions, use the executables.
local helpers = os.getenv("HOME") .. "/.local/share/hammerspoon/"
local native
if _VERSION == "Lua 5.4" and package.loadlib then
	local loader = package.loadlib(helpers .. "spaces.so", "luaopen_spaces")
	if loader then
		local ok, module = pcall(loader)
		if ok then native = module end
	end
end
local isscli = helpers .. "ISSCli"
local mission_control = PaperWM.space.MissionControl
local mission_control_goto = mission_control.gotoSpace

local function swipe(index)
	if native and native.switch(index) then return true end
	if not hs.fs.attributes(isscli) then return false end
	local task = hs.task.new(isscli, nil, { "index", tostring(index) })
	return task and task:start()
end

function mission_control:gotoSpace(space_id)
	if self.moving then return false, "a window move is in progress" end
	local screen = hs.screen(hs.spaces.spaceDisplay(space_id))
	local index = screen and hs.fnutils.indexOf(hs.spaces.allSpaces()[screen:getUUID()], space_id)
	if index then
		-- the swipe changes Space on whichever display holds the cursor
		if hs.mouse.getCurrentScreen() ~= screen then hs.mouse.absolutePosition(screen:frame().center) end
		-- PaperWM focuses a window next. If it does that before the swipe
		-- finishes, macOS starts a slow switch of its own. Wait up to 0.5s.
		if swipe(index) then
			local deadline = hs.timer.absoluteTime() + 500e6
			repeat
				if hs.spaces.activeSpaceOnScreen(screen) == space_id then return true end
				hs.timer.usleep(2000)
			until hs.timer.absoluteTime() >= deadline
		end
	end
	return mission_control_goto(self, space_id)
end

-- Replace just PaperWM's Mission Control drag. Its caller still floats the
-- window during the move and puts it back into the layout on completion.
local move_window = helpers .. "move-window"
local drag_window = mission_control.moveWindowToSpace

function mission_control:moveWindowToSpace(window, space_id, callback, follow)
	if self.moving then return false, "another window move is in progress" end
	local function drag()
		return drag_window(self, window, space_id, callback, follow)
	end
	if not window then return drag() end
	local source = hs.spaces.windowSpaces(window) or {}
	if #source ~= 1 or hs.spaces.spaceType(source[1]) ~= "user" or hs.spaces.spaceType(space_id) ~= "user" then
		return drag()
	end

	local moving = {}
	local function finished()
		if self.moving ~= moving then return end
		-- Check the actual Space even on failure. Never start a second move
		-- if the first one landed just as the helper timed out.
		local actual = hs.spaces.windowSpaces(window) or {}
		local arrived = #actual == 1 and actual[1] == space_id
		if not arrived and moving.deadline and hs.timer.absoluteTime() < moving.deadline then
			moving.timer = hs.timer.doAfter(0.002, finished)
			return
		end
		self.moving = nil
		if arrived then
			-- PaperWM refocuses the window as it retiles. Switch first or
			-- that focus triggers the slow macOS transition.
			if follow then self:gotoSpace(space_id) end
			if callback then callback(true) end
		elseif #actual == 1 and actual[1] == source[1] then
			local started, err = drag()
			if not started and callback then callback(false, err) end
		elseif callback then
			callback(false, "window disappeared or changed Space during move")
		end
	end

	if native and native.move(window:id(), space_id) then
		self.moving = moving
		moving.deadline = hs.timer.absoluteTime() + 400e6
		finished()
		return true
	end
	if not hs.fs.attributes(move_window) then return drag() end
	moving.task = hs.task.new(move_window, finished, { tostring(window:id()), tostring(space_id) })
	if not moving.task or not moving.task:start() then return drag() end
	self.moving = moving
	return true
end

-- binds mirror niri, with alt standing in for Mod
local mod = { "alt" }
local mod_shift = { "alt", "shift" }

local hotkeys = {
	focus_left = { mod, "h" },
	focus_down = { mod, "j" },
	focus_up = { mod, "k" },
	focus_right = { mod, "l" },

	-- left/right move the whole column, up/down reorder within it
	swap_left = { mod_shift, "h" },
	swap_down = { mod_shift, "j" },
	swap_up = { mod_shift, "k" },
	swap_right = { mod_shift, "l" },

	full_width = { mod, "f" },
	cycle_width = { mod, "r" },
	decrease_width = { mod, "-" },
	increase_width = { mod, "=" },
	center_window = { { "alt", "ctrl" }, "c" },

	-- These have no niri bind to copy. slurp_in moves the focused window to the
	-- bottom of the column on its left. barf_out moves it to its own column.
	slurp_in = { mod, "i" },
	barf_out = { mod, "o" },
	toggle_stack = { mod, "w" }, -- closest to niri's tabbed columns

	toggle_floating = { mod_shift, "t" },
	refresh_windows = { mod_shift, "r" }, -- find and retile windows PaperWM has lost
}

-- Workspaces are Mission Control desktops, counted left to right.
for i = 1, 9 do
	hotkeys["switch_space_" .. i] = { mod, tostring(i) }
	hotkeys["move_window_" .. i] = { mod_shift, tostring(i) }
end

PaperWM:bindHotkeys(hotkeys)

-- PaperWM has no action for niri's `set-column-width "50%"`. Two windows of this
-- width and the gap between them fill the screen, like cycle_width's 1/2.
hs.hotkey.bind(mod, "s", function()
	local window = hs.window.focusedWindow()
	if not window then return end
	local canvas = PaperWM.windows.getCanvas(window:screen())
	local gap = (PaperWM.windows.getGap("left") + PaperWM.windows.getGap("right")) / 2
	local frame = window:frame()
	frame.w = (canvas.w - gap) / 2
	PaperWM.windows.moveWindow(window, frame)
	PaperWM:tileSpace(hs.spaces.windowSpaces(window)[1])
end)

-- Cmd+Ctrl is also the drag gesture macOS uses for NSWindowShouldDragOnGesture.
-- PaperWM handles it for tiled windows, to pan or lift them. On a floating
-- window, the handler below leaves the click to macOS. Otherwise PaperWM would
-- grab the tiled window behind it.
local drag_mod = { "cmd", "ctrl" }
local lift_mod = { "cmd", "ctrl", "shift" }
PaperWM.drag_window = drag_mod
PaperWM.lift_window = lift_mod

do
	local mouse_handler = PaperWM.events.mouseHandler
	PaperWM.events.mouseHandler = function(wm)
		local handler = mouse_handler(wm)
		return function(event)
			local flags = event:getFlags()
			local drag_click = event:getType() == hs.eventtap.event.types.leftMouseDown
				and (flags:containExactly(drag_mod) or flags:containExactly(lift_mod))
			if not drag_click then return handler(event) end

			local cursor = hs.geometry.new(event:location())
			for _, window in ipairs(hs.window.orderedWindows()) do
				if cursor:inside(window:frame()) then
					if not wm.state.windowIndex(window) then return false end
					break
				end
			end
			return handler(event)
		end
	end
end

-- macOS makes every native tab (Ghostty's, for one) a window of its own, and
-- PaperWM tiles background tabs too, as invisible windows. Give each group of
-- tabs one slot instead, and put whichever tab is showing in it. Drop this if
-- PaperWM supports tabs: https://github.com/mogenson/PaperWM.spoon/issues/39
do
	local state, floating = PaperWM.state, PaperWM.floating
	-- Tab changes only involve one app. Avoid asking every window on
	-- every Space for its owner twice on each focus change.
	local seen = {} -- pid -> window id -> window
	local owners = {} -- window id -> pid, even after the window closes
	local tabbed = {} -- whether that window was one of several tabs, by id
	local watchers = {} -- by pid
	local timers = {} -- referenced here so they aren't garbage collected

	local function is_managed(window) return state.isTiled(window:id()) or floating.isFloating(window) end
	local function is_showing(window) return #(hs.spaces.windowSpaces(window) or {}) > 0 end
	local function is_closed(window) return window:size().w == 0 end
	-- isVisible is also true for background tabs; it only rules out minimized and
	-- hidden windows
	local function is_background_tab(window)
		return not is_showing(window) and not is_closed(window) and window:isVisible()
	end

	local function siblings(window, windows, wanted)
		local found = {}
		for _, other in pairs(windows) do
			if other ~= window and wanted(other) then table.insert(found, other) end
		end
		return found
	end

	local function forget(id)
		local pid = owners[id]
		if not pid then return end
		seen[pid][id] = nil
		if not next(seen[pid]) then seen[pid] = nil end
		owners[id], tabbed[id] = nil, nil
	end

	local function remember(window, app)
		if not app then return end
		local id, pid = window:id(), app:pid()
		if owners[id] ~= pid then forget(id) end
		seen[pid] = seen[pid] or {}
		seen[pid][id], owners[id] = window, pid
		tabbed[id] = window:tabCount() > 1
	end

	-- macOS announces a tab up to 30ms before it swaps the windows
	local function soon(fn)
		local timer
		timer = hs.timer.doAfter(0.1, function()
			timers[timer] = nil
			fn()
		end)
		timers[timer] = true
	end

	local function drop(window)
		if floating.isFloating(window) then
			floating.removeFloating(window)
		else
			PaperWM.windows.removeWindow(window, true)
		end
	end

	local function hand_over(gone, tab)
		if floating.isFloating(gone) then
			remember(tab, tab:application())
			state.is_floating[tab:id()] = true
			floating.removeFloating(gone)
		else
			local index = state.windowIndex(gone, true)
			local x_positions = state.xPositions(index.space)
			x_positions[tab:id()] = x_positions[gone:id()]
			x_positions[gone:id()] = nil
			state.uiWatcherDelete(gone:id())
			state.windowList(index.space, index.col)[index.row] = tab
			state.uiWatcherCreate(tab)
		end
		-- The filter can miss a tab opened before Hammerspoon started. Make it
		-- look again, or it won't report when that tab closes.
		if not hs.fnutils.contains(PaperWM.window_filter:getWindows(), tab) then
			hs.window.filter.switchedToSpace(-1)
		end
	end

	local function tile(window)
		if hs.window.focusedWindow() == window then state.prev_focused_window = window end
		if state.isTiled(window:id()) then PaperWM:tileSpace(hs.spaces.windowSpaces(window)[1], window) end
	end

	-- When a tab is opened, switched to or merged in, give it the slot of the tab
	-- it covers. Give a new slot to any tab that was pulled out into a window.
	local function sync(window)
		if not is_showing(window) then return end
		local pid = owners[window:id()]
		if not pid then
			local app = window:application()
			pid = app and app:pid()
		end
		local windows = seen[pid]
		if not windows then return end
		local had_slot = is_managed(window)
		local covered = siblings(window, windows, function(other)
			-- a window without a slot may also be replacing a tab that closed
			return is_managed(other) and (is_background_tab(other) or not had_slot and is_closed(other))
		end)
		for i, gone in ipairs(covered) do
			if i > 1 then
				drop(gone)
			else
				if had_slot then drop(window) end
				hand_over(gone, window)
			end
		end
		local pulled_out = siblings(window, windows, function(other)
			return not is_managed(other) and is_showing(other) and other:isVisible() and not other:isFullScreen()
		end)
		hs.fnutils.each(pulled_out, PaperWM.windows.addWindow)
		if #covered + #pulled_out > 0 then tile(window) end
	end

	-- When you switch tabs, macOS reports a new main window for the app but not a
	-- new focused window. hs.window.filter only listens for the focused window.
	local create_watcher = state.uiWatcherCreate
	function state.uiWatcherCreate(window)
		create_watcher(window)
		local app = window:application()
		remember(window, app)
		if not app or watchers[app:pid()] then return end
		for pid in pairs(watchers) do
			if not hs.application.applicationForPID(pid) then watchers[pid] = nil end
		end
		watchers[app:pid()] = app:newWatcher(function(main)
			if main.id and main:id() then soon(function() sync(main) end) end
		end):start({ hs.uielement.watcher.mainWindowChanged })
	end

	local handle_event = PaperWM.events.windowEventHandler
	local function handle_tabs(window, event, wm, settled)
		local function once_settled()
			soon(function() handle_tabs(window, event, wm, true) end)
		end
		if event == "windowFocused" and is_background_tab(window) then
			-- the filter missed a tab switch, so use the tab that is showing now
			window = window:application():focusedWindow() or window
		end
		if event == "windowFocused" or event == "windowVisible" then
			sync(window)
			if event == "windowVisible" and is_managed(window) then
				if state.pending_window == window then state.pending_window = nil end
				return
			end
			if not settled and not is_managed(window) and window:tabCount() > 1 then return once_settled() end
		elseif event == "windowNotVisible" then
			if not is_managed(window) then return end
			if not settled and tabbed[window:id()] then return once_settled() end
			-- If this was a tab, the next tab shows without an event. PaperWM
			-- would then move focus to a neighbouring window.
			local app = not is_showing(window) and window:application()
			local next_tab = app and siblings(window, app:allWindows(), function(other)
				return is_showing(other) and not is_managed(other) and other:isStandard() and other:isMaximizable()
			end)[1]
			if next_tab then
				hand_over(window, next_tab)
				return tile(next_tab)
			end
		elseif event == "windowDestroyed" then
			if not settled and tabbed[window:id()] then return once_settled() end
			forget(window:id())
		end
		return handle_event(window, event, wm)
	end
	function PaperWM.events.windowEventHandler(window, event, wm) return handle_tabs(window, event, wm) end
end

-- keep floating windows on the same Space raised above newly focused tiled ones
PaperWM.window_filter:subscribe(
	{ hs.window.filter.windowFocused, hs.window.filter.windowVisible },
	function(window)
		local index = PaperWM.state.windowIndex(window)
		if not index then return end
		for id in pairs(PaperWM.state.is_floating) do
			local floating = hs.window.get(id)
			if floating and hs.fnutils.contains(hs.spaces.windowSpaces(floating) or {}, index.space) then
				floating:raise()
			end
		end
	end
)

PaperWM:start()

-- A menu bar strip that shows the current Space's windows, like a workspace
-- widget in a niri bar. The Space number comes first, in an accent-coloured
-- pill, then an app icon per window. Columns go left to right, with less space
-- between windows in the same column, and floating windows come last. The focused
-- window is underlined and the rest are dimmed. Hover for names, or click to
-- pick a window.
local icon_size = 20 -- points; app icons carry about 2pt of clear margin
local icon_step = 18 -- distance between icons; less than icon_size, so margins overlap
local column_gap = 4 -- extra space between columns
local dim = 0.55 -- opacity of the windows that aren't focused
local max_menu = 70 -- characters of a window title the menu shows
local accent = { list = "System", name = "controlAccentColor" }

local function shorten(text, limit)
	if (utf8.len(text) or #text) <= limit then return text end
	return text:sub(1, (utf8.offset(text, limit) or limit + 1) - 1) .. "…"
end

local function app_name(window)
	local app = window:application()
	return app and app:name() or "?"
end

-- the focused Space's windows: tiled ones column by column, then floating ones
local function space_windows()
	local space = hs.spaces.focusedSpace()
	local columns, floating = {}, {}
	for _, rows in ipairs(PaperWM.state.windowList(space)) do
		local column = {}
		for _, window in ipairs(rows) do table.insert(column, window) end
		table.insert(columns, column)
	end
	for id in pairs(PaperWM.state.is_floating) do
		local window = hs.window.get(id)
		if window and window:isVisible() and hs.fnutils.contains(hs.spaces.windowSpaces(window) or {}, space) then
			table.insert(floating, window)
		end
	end
	return space, columns, floating
end

local function is_focused(window)
	local focused = hs.window.focusedWindow()
	return focused ~= nil and focused:id() == window:id()
end

-- Mission Control's number for a Space, as alt+<n> counts them
local function space_number(space)
	for _, spaces in pairs(hs.spaces.allSpaces() or {}) do
		local index = hs.fnutils.indexOf(spaces, space)
		if index then return index end
	end
end

-- the icon macOS shows for the app, in the current style (tinted, dark, ...)
local icons = {} -- by bundle id, looked up once each
local generic_icon = hs.image.iconForFileType("com.apple.application-bundle")
local function app_icon(window)
	local app = window:application()
	local id = app and app:bundleID()
	if id and icons[id] == nil then icons[id] = hs.image.imageFromAppBundle(id) or false end
	return id and icons[id] or generic_icon
end

-- the strip as text, for its tooltip, e.g. "Ghostty · [Firefox] · Emacs/Code"
local function strip_text(columns, floating)
	local function label(window)
		local name = app_name(window)
		return is_focused(window) and "[" .. name .. "]" or name
	end
	local parts = {}
	for _, column in ipairs(columns) do
		table.insert(parts, table.concat(hs.fnutils.imap(column, label), "/"))
	end
	for _, window in ipairs(floating) do table.insert(parts, "(" .. label(window) .. ")") end
	return #parts > 0 and table.concat(parts, " · ") or "no windows"
end

local function strip_image(number, columns, floating)
	local elements, x = {}, 0
	if number then
		local width = number < 10 and 16 or 22
		table.insert(elements, {
			type = "rectangle", action = "fill", fillColor = accent,
			roundedRectRadii = { xRadius = 5, yRadius = 5 },
			frame = { x = 0, y = 2, w = width, h = 16 },
		})
		table.insert(elements, {
			type = "text", text = tostring(number), textFont = ".AppleSystemUIFontBold", textSize = 11,
			textColor = { white = 1 }, textAlignment = "center",
			frame = { x = 0, y = 3.5, w = width, h = 14 },
		})
		x = width + 4
	end

	local function draw(window)
		local focused = is_focused(window)
		table.insert(elements, {
			type = "image", image = app_icon(window), imageAlpha = focused and 1 or dim,
			imageScaling = "scaleProportionally",
			frame = { x = x - (icon_size - icon_step) / 2, y = 0, w = icon_size, h = icon_size },
		})
		if focused then
			table.insert(elements, {
				type = "rectangle", action = "fill", fillColor = accent,
				roundedRectRadii = { xRadius = 1, yRadius = 1 },
				frame = { x = x + 3, y = icon_size, w = icon_step - 6, h = 2 },
			})
		end
		x = x + icon_step
	end
	for i, column in ipairs(columns) do
		if i > 1 then x = x + column_gap end
		hs.fnutils.each(column, draw)
	end
	if #floating > 0 and #columns > 0 then x = x + column_gap * 2 end
	hs.fnutils.each(floating, draw)

	local canvas = hs.canvas.new({ x = 0, y = 0, w = math.max(x, 1), h = icon_size + 2 })
	canvas:appendElements(elements)
	local image = canvas:imageFromCanvas()
	canvas:delete()
	return image
end

local function strip_menu()
	local _, columns, floating = space_windows()
	local items = {}
	local function add(window, indent)
		local title = window:title()
		table.insert(items, {
			title = app_name(window) .. (title ~= "" and " — " .. shorten(title, max_menu) or ""),
			image = app_icon(window):setSize({ w = 16, h = 16 }),
			checked = is_focused(window),
			indent = indent,
			fn = function() window:focus() end, -- PaperWM scrolls it into view
		})
	end
	for _, column in ipairs(columns) do
		for row, window in ipairs(column) do add(window, row > 1 and 1 or 0) end
	end
	if #floating > 0 and #items > 0 then table.insert(items, { title = "-" }) end
	for _, window in ipairs(floating) do add(window, 0) end
	if #items == 0 then items = { { title = "no windows", disabled = true } } end
	return items
end

-- globals, so the menu bar item and watchers aren't garbage collected
WindowStrip = { menubar = hs.menubar.new(true, "paperwm-window-strip") }
WindowStrip.menubar:setMenu(strip_menu)
WindowStrip.update = hs.timer.delayed.new(0.05, function()
	local space, columns, floating = space_windows()
	WindowStrip.menubar:setIcon(strip_image(space_number(space), columns, floating), false)
	WindowStrip.menubar:setTooltip(strip_text(columns, floating))
end)

-- PaperWM normally moves one column, then queries the next app for its
-- frame. A display refresh between those calls can show the wrong window.
-- Gather horizontal moves during layout and send them back-to-back.
do
	local windows, state = PaperWM.windows, PaperWM.state
	local move, tile = windows.moveWindow, PaperWM.tiling.tileSpace
	local batch

	function windows.moveWindow(window, frame)
		if not batch then return move(window, frame) end
		local id, current = window:id(), window:frame()
		-- A column's last window can get a second, corrected frame.
		batch[id] = nil
		if current == frame then return end
		if current.y ~= frame.y or current.w ~= frame.w or current.h ~= frame.h then
			return move(window, frame)
		end
		batch[id] = { window = window, x = math.floor(frame.x), y = current.y }
	end

	function PaperWM.tiling.tileSpace(...)
		if batch then return tile(...) end
		local moves = {}
		batch = moves
		local ok, err = pcall(tile, ...)
		batch = nil
		if not ok then error(err, 0) end

		if next(moves) then
			for id in pairs(moves) do state.uiWatcherStop(id) end
			-- Use PaperWM's own 20 ms grace period for delayed move events.
			hs.timer.doAfter(0.02, function()
				for id in pairs(moves) do state.uiWatcherStart(id) end
			end)
			for _, item in pairs(moves) do item.window:setTopLeft(item.x, item.y) end
		end
		WindowStrip.update:start()
	end
end

-- Focus and Space changes can happen without a retile.
PaperWM.window_filter:subscribe(
	{ hs.window.filter.windowFocused, hs.window.filter.windowDestroyed },
	function() WindowStrip.update:start() end
)
WindowStrip.space_watcher = hs.spaces.watcher.new(function() WindowStrip.update:start() end):start()
WindowStrip.update:start()
