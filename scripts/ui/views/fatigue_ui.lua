-- chunkname: @scripts/ui/views/fatigue_ui.lua

local definitions = local_require("scripts/ui/views/fatigue_ui_definitions")

FatigueUI = class(FatigueUI)

FatigueUI.init = function (self, parent, ingame_ui_context)
	self._parent = parent
	self.ui_renderer = ingame_ui_context.ui_renderer
	self.ingame_ui = ingame_ui_context.ingame_ui
	self.input_manager = ingame_ui_context.input_manager
	self.local_player = ingame_ui_context.player_manager:local_player()

	self:create_ui_elements()
end

FatigueUI.create_ui_elements = function (self)
	self.ui_scenegraph = UISceneGraph.init_scenegraph(definitions.scenegraph_definition)

	local shields = {}

	for i = 1, UISettings.max_fatigue_shields do
		local shield = UIWidget.init(definitions.shield_definition)

		shields[i] = shield
	end

	self.active_shields = 0
	self.shields = shields
end

FatigueUI.destroy = function (self)
	return
end

FatigueUI.shield_state = function (self, shield_number, living_shields)
	local leftover = living_shields - shield_number

	if leftover >= 0 then
		return "state_1"
	elseif leftover == -0.5 then
		return "state_2"
	else
		return "state_3"
	end
end

FatigueUI.setup_hud = function (self, status_extension)
	local fatigue_points, max_fatigue_points = status_extension:current_fatigue_points()

	fatigue_points = math.clamp(fatigue_points, 0, UISettings.max_fatigue_shields * 2)
	max_fatigue_points = math.clamp(max_fatigue_points, 0, UISettings.max_fatigue_shields * 2)

	local active_shields = math.floor(max_fatigue_points / 2 + 0.5)
	local offset = 30
	local total_width = offset * (active_shields - 1)
	local half_width = total_width / 2
	local living_shields = max_fatigue_points * 0.5 - fatigue_points * 0.5
	local shields = self.shields

	for i = 1, active_shields do
		local shield = shields[i]
		local style = shield.style
		local width_offet = half_width - offset * (i - 1)

		style.offset[1] = width_offet
		style.texture_glow_id.offset[1] = width_offet
		shield.state = self:shield_state(i, living_shields)
		shield.content.texture_id = style.state_textures[shield.state]

		if self.active then
			style.color[1] = 255
			style.texture_glow_id.color[1] = 255
		end
	end

	self.active_shields = active_shields
	self.current_fatigue = fatigue_points
	self.max_fatigue_points = max_fatigue_points
end

FatigueUI.start_fade_in = function (self)
	local active_shields = self.active_shields
	local shields = self.shields

	for i = 1, active_shields do
		local shield = shields[i]
		local style = shield.style
		local from = 0
		local to = 255

		UIWidget.stop_animations(shield)
		UIWidget.animate(shield, UIAnimation.init(UIAnimation.function_by_time, style.color, 1, from, to, 0.2, math.easeInCubic))
		UIWidget.animate(shield, UIAnimation.init(UIAnimation.function_by_time, style.texture_glow_id.color, 1, from, to, 0.2, math.easeInCubic))
	end
end

FatigueUI.start_fade_out = function (self)
	local active_shields = self.active_shields
	local shields = self.shields

	for i = 1, active_shields do
		local shield = shields[i]
		local style = shield.style
		local from = style.color[1]
		local from_glow = style.texture_glow_id.color[1]
		local to = 0

		UIWidget.stop_animations(shield)
		UIWidget.animate(shield, UIAnimation.init(UIAnimation.function_by_time, style.color, 1, from, to, 0.2, math.easeInCubic))
		UIWidget.animate(shield, UIAnimation.init(UIAnimation.function_by_time, style.texture_glow_id.color, 1, from_glow, to, 0.2, math.easeInCubic))
	end
end

local customizer_data = {
	drag_scenegraph_id = "background_dragger",
	label = "Stamina",
	registry_key = "fatigue",
	root_scenegraph_id = "background",
}

FatigueUI.update = function (self, dt)
	local player = self.local_player
	local player_unit = player.player_unit

	if not Unit.alive(player_unit) then
		return
	end

	HudCustomizer.run(self.ui_renderer, self.ui_scenegraph, customizer_data)

	local status_extension = ScriptUnit.extension(player_unit, "status_system")
	local should_be_active = self:check_active(status_extension)

	if not self.active and should_be_active then
		self.active = true

		self:setup_hud(status_extension)
		self:start_fade_in()
	elseif self.active then
		local fatigue_points, max_fatigue_points = status_extension:current_fatigue_points()

		if fatigue_points / max_fatigue_points < 0.6 and not should_be_active then
			self.active = false

			self:start_fade_out()
		end
	end

	if self.active then
		self:update_shields(status_extension, dt)
	end

	local active_shields = self.active_shields
	local shields = self.shields

	for i = 1, active_shields do
		local shield = shields[i]
		local style = shield.style
		local timed_block_hud_color = Application.user_setting("timed_block_hud_style")
		local glow_color = {
			255,
			255,
			196,
			0,
		}

		if timed_block_hud_color == "silver" then
			glow_color = {
				255,
				255,
				255,
				255,
			}
		end

		if timed_block_hud_color == "blue" then
			glow_color = {
				255,
				97,
				205,
				255,
			}
		end

		local buff_extension = ScriptUnit.extension(player_unit, "buff_system")
		local timed_block_hud_preference = Application.user_setting("timed_block_hud_preference")

		if timed_block_hud_preference == "has" then
			local has_on_timed_block = buff_extension:has_proc_listeners("on_timed_block")

			FatigueUI:timed_block_color(status_extension, has_on_timed_block, shield, glow_color)
		elseif timed_block_hud_preference == "always" then
			FatigueUI:timed_block_color(status_extension, true, shield, glow_color)
		else
			FatigueUI:timed_block_color(status_extension, false, shield, glow_color)
		end
	end

	self:draw(dt)
end

FatigueUI.timed_block_color = function (self, status_extension, has_on_timed_block, shield, glow_color)
	local style = shield.style

	if status_extension:is_blocking() and status_extension:is_timed_block() and has_on_timed_block and FatigueUI:check_active(status_extension) then
		Debug.text("timedblock_ui")

		style.texture_glow_id.color[1] = 255
		style.texture_glow_id.color[2] = glow_color[2]
		style.texture_glow_id.color[3] = glow_color[3]
		style.texture_glow_id.color[4] = glow_color[4]
		shield.content.show_glow = true
	elseif style.texture_glow_id.color[1] > 0 then
		style.texture_glow_id.color[1] = math.max(style.texture_glow_id.color[1] - 15, 0)
	elseif style.texture_glow_id.color[1] == 0 then
		shield.content.show_glow = false
	end
end

FatigueUI.check_active = function (self, status_extension)
	local active = status_extension:is_blocking() or status_extension.show_fatigue_gui

	return active
end

FatigueUI.update_shields = function (self, status_extension, dt)
	local current_fatigue = self.current_fatigue
	local fatigue_points, max_fatigue_points = status_extension:current_fatigue_points()

	if max_fatigue_points ~= self.max_fatigue_points then
		self:setup_hud(status_extension)
	end

	if fatigue_points == current_fatigue then
		return
	end

	local living_shields = max_fatigue_points * 0.5 - fatigue_points * 0.5
	local active_shields = self.active_shields
	local shields = self.shields

	for i = 1, active_shields do
		local shield = shields[i]
		local style = shield.style
		local current_state = shield.state
		local new_state = self:shield_state(i, living_shields)

		if current_state ~= new_state then
			local state_animations = style.state_animations[current_state]

			if state_animations and state_animations[new_state] then
				local animation_data = state_animations[new_state]

				UIWidget.animate(shield, UIAnimation.init(UIAnimation.picture_sequence, shield.content, "texture_id", animation_data.pictures, animation_data.time))
			else
				shield.content.texture_id = style.state_textures[new_state]
			end
		end

		shield.state = new_state
	end

	self.current_fatigue = fatigue_points
end

FatigueUI.draw = function (self, dt)
	local ui_renderer = self.ui_renderer
	local ui_scenegraph = self.ui_scenegraph
	local input_service = self.input_manager:get_service("ingame_menu")

	UIRenderer.begin_pass(ui_renderer, ui_scenegraph, input_service, dt)

	local shields = self.shields
	local active_shields = self.active_shields

	for i = 1, active_shields do
		local shield = shields[i]

		UIRenderer.draw_widget(ui_renderer, shield)
	end

	UIRenderer.end_pass(ui_renderer)
end
