-- chunkname: @scripts/settings/offline_backend_playfab/title_internal_data/sign_in_rewards.lua

OfflineBackendTitleInternalData.sign_in_rewards = {
	steam = {
		{
			custom_function = "steam_check_vt2_collectors_edition_ownership",
			id = "vt2_collectors_edition",
			rewarded_from = "pre_order",
			items = {
				{
					item_type = "frame",
					name = "frame_collectors_edition",
				},
				{
					item_type = "skin",
					name = "skin_dr_ranger_helmgart",
				},
				{
					item_type = "skin",
					name = "skin_es_mercenary_helmgart",
				},
				{
					item_type = "skin",
					name = "skin_ww_waywatcher_helmgart",
				},
				{
					item_type = "skin",
					name = "skin_wh_captain_helmgart",
				},
				{
					item_type = "skin",
					name = "skin_bw_adept_helmgart",
				},
				{
					item_type = "deed",
					name = "collectors_deed_0001",
					custom_data = {
						difficulty = "normal",
						level_key = "farmlands",
					},
				},
				{
					item_type = "deed",
					name = "collectors_deed_0002",
					custom_data = {
						difficulty = "normal",
						level_key = "elven_ruins",
					},
				},
				{
					item_type = "deed",
					name = "collectors_deed_0003",
					custom_data = {
						difficulty = "normal",
						level_key = "military",
					},
				},
			},
		},
		{
			custom_function = "user_is_created_before_steam_celebrate_2019",
			id = "celebrate_2019",
			rewarded_from = "base_game",
			items = {
				{
					item_type = "frame",
					name = "frame_celebration_03",
				},
			},
		},
		{
			custom_function = "user_is_created_before_stay_home_event",
			id = "stay_home_event",
			rewarded_from = "base_game",
			items = {
				{
					item_type = "frame",
					name = "frame_0096",
				},
			},
		},
		{
			custom_function = "skulls_for_skull_throne_2021_new",
			end_time = 1623657600000,
			id = "event_skulls_for_the_skull_throne_2021_new",
			rewarded_from = "base_game",
			start_time = 1622739600000,
			items = {
				{
					item_type = "frame",
					name = "frame_skulls_2021",
				},
			},
		},
		{
			custom_function = "skulls_for_the_skull_throne_2023",
			end_time = 1685952000000,
			id = "event_skulls_for_the_skull_throne_2023",
			rewarded_from = "base_game",
			start_time = 1685001600000,
			items = {
				{
					item_type = "weapon_skin",
					name = "bw_fireball_staff_skin_01_runed_04",
				},
				{
					item_type = "weapon_skin",
					name = "dw_handgun_skin_02_runed_04",
				},
				{
					item_type = "weapon_skin",
					name = "es_2h_sword_exe_skin_05_runed_04",
				},
				{
					item_type = "weapon_skin",
					name = "we_dual_dagger_skin_01_runed_04",
				},
				{
					item_type = "weapon_skin",
					name = "wh_brace_of_pistols_skin_05_runed_04",
				},
			},
		},
	},
	xboxlive = {
		{
			custom_function = "user_is_developer",
			id = "dev_frame",
			rewarded_from = "base_game",
			items = {
				{
					item_type = "frame",
					name = "frame_dev",
				},
			},
		},
		{
			custom_function = "skulls_for_skull_throne_2021_new",
			end_time = 1623657600000,
			id = "event_skulls_for_the_skull_throne_2021_new",
			rewarded_from = "base_game",
			start_time = 1622739600000,
			items = {
				{
					item_type = "frame",
					name = "frame_skulls_2021",
				},
			},
		},
	},
	psn = {
		{
			custom_function = "user_is_developer",
			id = "dev_frame",
			rewarded_from = "base_game",
			items = {
				{
					item_type = "frame",
					name = "frame_dev",
				},
			},
		},
		{
			custom_function = "user_is_created_before_psn_celebrate_2021",
			id = "celebrate_psn_2021",
			rewarded_from = "base_game",
			items = {
				{
					item_type = "frame",
					name = "frame_celebration_03",
				},
			},
		},
	},
}
