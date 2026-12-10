-- chunkname: @scripts/ui/views/start_game_view/windows/definitions/start_game_window_geheimnisnacht_event_map_list_definitions.lua

local window_default_settings = UISettings.game_start_windows
local window_size = window_default_settings.size
local box_size = {
	window_size[1] - 20,
	30,
}
local animation_definitions = {
	on_enter = {
		{
			end_progress = 0.2,
			name = "fade_in",
			start_progress = 0,
			init = function (ui_scenegraph, scenegraph_definition, widgets, params)
				params.render_settings.alpha_multiplier = 0
			end,
			update = function (ui_scenegraph, scenegraph_definition, widgets, progress, params)
				local anim_progress = math.easeOutCubic(progress)

				params.render_settings.alpha_multiplier = anim_progress
			end,
			on_complete = function (ui_scenegraph, scenegraph_definition, widgets, params)
				return
			end,
		},
	},
	on_exit = {
		{
			end_progress = 0.3,
			name = "fade_out",
			start_progress = 0,
			init = function (ui_scenegraph, scenegraph_definition, widgets, params)
				params.render_settings.alpha_multiplier = 1
			end,
			update = function (ui_scenegraph, scenegraph_definition, widgets, progress, params)
				local anim_progress = math.easeOutCubic(progress)

				params.render_settings.alpha_multiplier = 1 - anim_progress
			end,
			on_complete = function (ui_scenegraph, scenegraph_definition, widgets, params)
				return
			end,
		},
	},
}
local scenegraph_definition = {
	root = {
		is_root = true,
		size = {
			1920,
			1080,
		},
		position = {
			0,
			0,
			UILayer.default,
		},
	},
	root_fit = {
		scale = "fit",
		size = {
			1920,
			1080,
		},
		position = {
			0,
			0,
			UILayer.default,
		},
	},
	menu_root = {
		horizontal_alignment = "center",
		parent = "root",
		vertical_alignment = "center",
		size = {
			1920,
			1080,
		},
		position = {
			0,
			0,
			0,
		},
	},
	window = {
		horizontal_alignment = "left",
		parent = "menu_root",
		vertical_alignment = "center",
		size = window_size,
		position = {
			860,
			-290,
			1,
		},
	},
	geheimnisnacht_event_map_list = {
		horizontal_alignment = "center",
		parent = "window",
		vertical_alignment = "top",
		size = {
			box_size[1],
			235,
		},
		position = {
			0,
			0,
			0,
		},
	},
	title_text = {
		horizontal_alignment = "left",
		parent = "geheimnisnacht_event_map_list",
		vertical_alignment = "top",
		size = {
			box_size[1],
			50,
		},
		position = {
			0,
			0,
			1,
		},
	},
	title_divider = {
		horizontal_alignment = "left",
		parent = "title_text",
		vertical_alignment = "bottom",
		size = {
			box_size[1],
			5,
		},
		position = {
			10,
			2,
			0,
		},
	},
	level_1 = {
		horizontal_alignment = "center",
		parent = "title_divider",
		vertical_alignment = "top",
		size = {
			box_size[1] - 20,
			box_size[2],
		},
		position = {
			0,
			-10,
			10,
		},
	},
	level_2 = {
		horizontal_alignment = "center",
		parent = "level_1",
		vertical_alignment = "top",
		size = {
			box_size[1] - 20,
			box_size[2],
		},
		position = {
			0,
			-(box_size[2] + 5),
			10,
		},
	},
	level_3 = {
		horizontal_alignment = "center",
		parent = "level_2",
		vertical_alignment = "top",
		size = {
			box_size[1] - 20,
			box_size[2],
		},
		position = {
			0,
			-(box_size[2] + 5),
			10,
		},
	},
	level_4 = {
		horizontal_alignment = "center",
		parent = "level_3",
		vertical_alignment = "top",
		size = {
			box_size[1] - 20,
			box_size[2],
		},
		position = {
			0,
			-(box_size[2] + 5),
			10,
		},
	},
	level_5 = {
		horizontal_alignment = "center",
		parent = "level_4",
		vertical_alignment = "top",
		size = {
			box_size[1] - 20,
			box_size[2],
		},
		position = {
			0,
			-(box_size[2] + 5),
			10,
		},
	},
}
local title_text_style = {
	font_size = 32,
	font_type = "hell_shark_header",
	horizontal_alignment = "left",
	localize = false,
	upper_case = true,
	use_shadow = true,
	vertical_alignment = "center",
	word_wrap = true,
	text_color = Colors.get_color_table_with_alpha("font_title", 255),
	default_text_color = Colors.get_color_table_with_alpha("font_title", 255),
	offset = {
		10,
		0,
		0,
	},
}
local level_text_style = {
	font_size = 28,
	font_type = "hell_shark_header",
	horizontal_alignment = "center",
	localize = false,
	upper_case = false,
	use_shadow = true,
	vertical_alignment = "top",
	word_wrap = true,
	text_color = Colors.get_color_table_with_alpha("font_default", 255),
	offset = {
		0,
		0,
		2,
	},
}
local widgets = {
	background = UIWidgets.create_rect_with_outer_frame("geheimnisnacht_event_map_list", scenegraph_definition.geheimnisnacht_event_map_list.size, "frame_outer_fade_02", nil, UISettings.console_start_game_menu_rect_color),
	title_text = UIWidgets.create_simple_text(Localize("chaos_artifact"), "title_text", 28, nil, title_text_style),
	title_divider = UIWidgets.create_simple_texture("infoslate_frame_02_horizontal", "title_divider"),
	level_1 = UIWidgets.create_simple_text("TEST level_1", "level_1", 28, nil, level_text_style),
	level_2 = UIWidgets.create_simple_text("TEST level_2", "level_2", 28, nil, level_text_style),
	level_3 = UIWidgets.create_simple_text("TEST level_3", "level_3", 28, nil, level_text_style),
	level_4 = UIWidgets.create_simple_text("TEST level_4", "level_4", 28, nil, level_text_style),
	level_5 = UIWidgets.create_simple_text("TEST level_5", "level_5", 28, nil, level_text_style),
}

return {
	widgets = widgets,
	scenegraph_definition = scenegraph_definition,
	animation_definitions = animation_definitions,
}
