-- chunkname: @scripts/ui/views/start_game_view/windows/start_game_window_geheimnisnacht_event_map_list.lua

local definitions = local_require("scripts/ui/views/start_game_view/windows/definitions/start_game_window_geheimnisnacht_event_map_list_definitions")
local GeheimnisnachtUtils = require("scripts/settings/dlcs/geheimnisnacht_2025/geheimnisnacht_utils")

StartGameWindowGeheimnisnachtEventMapList = class(StartGameWindowGeheimnisnachtEventMapList)
StartGameWindowGeheimnisnachtEventMapList.NAME = "StartGameWindowGeheimnisnachtEventMapList"

StartGameWindowGeheimnisnachtEventMapList.on_enter = function (self, params, offset, parent_window_name)
	print("[StartGameWindow] Enter Substate StartGameWindowGeheimnisnachtEventMapList")

	self.parent = params.parent

	local ingame_ui_context = params.ingame_ui_context

	self.ui_renderer = ingame_ui_context.ui_renderer
	self._ui_top_renderer = ingame_ui_context.ui_top_renderer
	self.render_settings = {
		snap_pixel_positions = true,
	}
	self._mechanism_name = params
	self._params = params
	self._parent_window_name = parent_window_name
	self._animations = {}

	local live_events_interface = Managers.backend:get_interface("live_events")
	local live_events = live_events_interface and live_events_interface:get_active_events()

	self._is_geheimnisnacht = false

	if live_events then
		for i = 1, #live_events do
			local live_event = live_events[i]

			if live_event == "geheimnisnacht" then
				self._is_geheimnisnacht = true

				break
			end
		end
	end

	self:create_ui_elements(definitions, params, offset)

	self._is_focused = false
end

StartGameWindowGeheimnisnachtEventMapList._start_transition_animation = function (self, animation_name)
	local params = {
		render_settings = self.render_settings,
	}
	local widgets = {}
	local anim_id = self.ui_animator:start_animation(animation_name, widgets, self._scenegraph_definition, params)

	self._animations[animation_name] = anim_id
end

StartGameWindowGeheimnisnachtEventMapList.create_ui_elements = function (self, definitions, params, offset)
	self._widget_definitions = definitions.widgets
	self._scenegraph_definition = definitions.scenegraph_definition
	self._animation_definitions = definitions.animation_definitions

	local ui_scenegraph = UISceneGraph.init_scenegraph(self._scenegraph_definition)

	self.ui_scenegraph = ui_scenegraph
	self._widgets, self._widgets_by_name = UIUtils.create_widgets(self._widget_definitions)

	UIRenderer.clear_scenegraph_queue(self.ui_renderer)

	self.ui_animator = UIAnimator:new(ui_scenegraph, self._animation_definitions)

	if offset then
		local window_position = ui_scenegraph.window.local_position

		window_position[1] = window_position[1] + offset[1]
		window_position[2] = window_position[2] + offset[2]
		window_position[3] = window_position[3] + offset[3]
	end

	local year = os.date("%Y")
	local maps = table.mirror_array(GeheimnisnachtUtils.maps_by_year(year, true))

	self._widgets_by_name.level_1.content.text = Localize("level_name_" .. maps[1])
	self._widgets_by_name.level_2.content.text = Localize("level_name_" .. maps[2])
	self._widgets_by_name.level_3.content.text = Localize("level_name_" .. maps[3])
	self._widgets_by_name.level_4.content.text = Localize("level_name_" .. maps[4])
	self._widgets_by_name.level_5.content.text = Localize("level_name_" .. maps[5])
end

StartGameWindowGeheimnisnachtEventMapList.on_exit = function (self, params)
	print("[StartGameWindow] Exit Substate StartGameWindowGeheimnisnachtEventMapList")

	self.ui_animator = nil
end

StartGameWindowGeheimnisnachtEventMapList.update = function (self, dt, t)
	if self._mechanism_name == "versus" and Managers.matchmaking:is_matchmaking_versus() then
		return
	end

	if self._is_geheimnisnacht then
		self:draw(dt)
	end
end

StartGameWindowGeheimnisnachtEventMapList.post_update = function (self, dt, t)
	return
end

StartGameWindowGeheimnisnachtEventMapList._update_animations = function (self, dt)
	local ui_animator = self.ui_animator

	ui_animator:update(dt)

	local animations = self._animations

	for animation_name, animation_id in pairs(animations) do
		if ui_animator:is_animation_completed(animation_id) then
			ui_animator:stop_animation(animation_id)

			animations[animation_name] = nil
		end
	end
end

StartGameWindowGeheimnisnachtEventMapList.draw = function (self, dt)
	local ui_top_renderer = self._ui_top_renderer
	local ui_scenegraph = self.ui_scenegraph
	local input_service = self.parent:window_input_service()

	UIRenderer.begin_pass(ui_top_renderer, ui_scenegraph, input_service, dt, nil, self.render_settings)

	local widgets = self._widgets

	for i = 1, #widgets do
		local widget = widgets[i]

		UIRenderer.draw_widget(ui_top_renderer, widget)
	end

	UIRenderer.end_pass(ui_top_renderer)
end
