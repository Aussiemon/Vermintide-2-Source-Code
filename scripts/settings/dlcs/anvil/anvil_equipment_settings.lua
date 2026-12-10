-- chunkname: @scripts/settings/dlcs/anvil/anvil_equipment_settings.lua

local settings = DLCSettings.anvil

settings.item_master_list_file_names = {
	"scripts/settings/equipment/item_master_list_anvil",
}
settings.weapon_skins_file_names = {
	"scripts/settings/equipment/weapon_skins_anvil",
}
settings.weapon_template_file_names = {
	"scripts/settings/equipment/weapon_templates/1h_flails_flaming",
	"scripts/settings/equipment/weapon_templates/1h_spears_shield",
	"scripts/settings/equipment/weapon_templates/1h_throwing_axes",
	"scripts/settings/equipment/weapon_templates/2h_billhooks",
	"scripts/settings/equipment/weapon_templates/2h_heavy_spears",
}
settings.default_items = {
	bw_1h_flail_flaming = {
		description = "description_default_witch_hunter_wh_1h_falchions",
		display_name = "bw_1h_flail_flaming_blacksmith_name",
		inventory_icon = "icon_bw_1h_flail_flaming_skin_01",
	},
	dr_1h_throwing_axes = {
		description = "description_default_witch_hunter_wh_1h_falchions",
		display_name = "dr_1h_throwing_axes_blacksmith_name",
		inventory_icon = "icon_dr_1h_throwing_axes_skin_01",
	},
	es_2h_heavy_spear = {
		description = "description_default_witch_hunter_wh_1h_falchions",
		display_name = "es_2h_heavy_spear_blacksmith_name",
		inventory_icon = "icon_es_2h_heavy_spear_skin_01",
	},
	we_1h_spears_shield = {
		description = "description_default_witch_hunter_wh_1h_falchions",
		display_name = "we_1h_spears_shield_blacksmith_name",
		inventory_icon = "icon_we_1h_spears_shield_skin_01",
	},
	wh_2h_billhook = {
		description = "description_default_witch_hunter_wh_1h_falchions",
		display_name = "wh_2h_billhook_blacksmith_name",
		inventory_icon = "icon_wh_2h_billhook_skin_01",
	},
}
settings.inventory_package_list = {
	"units/weapons/player/wpn_brw_flaming_flail_01/wpn_brw_flaming_flail_01",
	"units/weapons/player/wpn_brw_flaming_flail_01/wpn_brw_flaming_flail_01_3p",
	"units/weapons/player/wpn_brw_flaming_flail_01/wpn_brw_flaming_flail_01_runed_01",
	"units/weapons/player/wpn_brw_flaming_flail_01/wpn_brw_flaming_flail_01_runed_01_3p",
	"units/weapons/player/wpn_brw_flaming_flail_02/wpn_brw_flaming_flail_02",
	"units/weapons/player/wpn_brw_flaming_flail_02/wpn_brw_flaming_flail_02_3p",
	"units/weapons/player/wpn_emp_boar_spear_01/wpn_emp_boar_spear_01",
	"units/weapons/player/wpn_emp_boar_spear_01/wpn_emp_boar_spear_01_3p",
	"units/weapons/player/wpn_emp_boar_spear_01/wpn_emp_boar_spear_01_runed_01",
	"units/weapons/player/wpn_emp_boar_spear_01/wpn_emp_boar_spear_01_runed_01_3p",
	"units/weapons/player/wpn_emp_boar_spear_02/wpn_emp_boar_spear_02",
	"units/weapons/player/wpn_emp_boar_spear_02/wpn_emp_boar_spear_02_3p",
	"units/weapons/player/wpn_dw_thrown_axe_01_t1/wpn_dw_thrown_axe_01_t1",
	"units/weapons/player/wpn_dw_thrown_axe_01_t1/wpn_dw_thrown_axe_01_t1_3p",
	"units/weapons/player/wpn_dw_thrown_axe_01_t1/prj_dw_thrown_axe_01_t1_3ps",
	"units/weapons/player/wpn_dw_thrown_axe_01_t1/pup_dw_thrown_axe_01_t1",
	"units/weapons/player/wpn_dw_thrown_axe_01_t1/wpn_dw_thrown_axe_01_t1_runed_01",
	"units/weapons/player/wpn_dw_thrown_axe_01_t1/wpn_dw_thrown_axe_01_t1_runed_01_3p",
	"units/weapons/player/wpn_dw_thrown_axe_01_t1/prj_dw_thrown_axe_01_t1_runed_01_3ps",
	"units/weapons/player/wpn_dw_thrown_axe_01_t1/pup_dw_thrown_axe_01_t1_runed_01",
	"units/weapons/player/wpn_dw_thrown_axe_01_t2/wpn_dw_thrown_axe_01_t2",
	"units/weapons/player/wpn_dw_thrown_axe_01_t2/wpn_dw_thrown_axe_01_t2_3p",
	"units/weapons/player/wpn_dw_thrown_axe_01_t2/prj_dw_thrown_axe_01_t2_3ps",
	"units/weapons/player/wpn_dw_thrown_axe_01_t2/pup_dw_thrown_axe_01_t2",
	"units/weapons/player/wpn_we_shield_01/wpn_we_shield_01",
	"units/weapons/player/wpn_we_shield_01/wpn_we_shield_01_3p",
	"units/weapons/player/wpn_we_shield_01/wpn_we_shield_01_runed_01",
	"units/weapons/player/wpn_we_shield_01/wpn_we_shield_01_runed_01_3p",
	"units/weapons/player/wpn_we_shield_02/wpn_we_shield_02",
	"units/weapons/player/wpn_we_shield_02/wpn_we_shield_02_3p",
	"units/weapons/player/wpn_wh_billhook_01/wpn_wh_billhook_01",
	"units/weapons/player/wpn_wh_billhook_01/wpn_wh_billhook_01_3p",
	"units/weapons/player/wpn_wh_billhook_01/wpn_wh_billhook_01_runed_01",
	"units/weapons/player/wpn_wh_billhook_01/wpn_wh_billhook_01_runed_01_3p",
	"units/weapons/player/wpn_wh_billhook_02/wpn_wh_billhook_02",
	"units/weapons/player/wpn_wh_billhook_02/wpn_wh_billhook_02_3p",
}
settings.damage_profile_template_files_names = {
	"scripts/settings/equipment/damage_profile_templates_dlc_anvil",
}
settings.power_level_template_files_names = {
	"scripts/settings/equipment/power_level_templates_dlc_anvil",
}
settings.attack_template_files_names = {
	"scripts/settings/equipment/attack_templates_dlc_anvil",
}
settings.action_template_file_names = {
	"scripts/unit_extensions/weapons/actions/action_thrown_projectile",
	"scripts/unit_extensions/weapons/actions/action_catch",
}
settings.action_classes_lookup = {
	catch = "ActionCatch",
	thrown_projectile = "ActionThrownProjectile",
}
settings.projectile_gravity_settings = {
	throwing_axes = -9.82,
}
settings.projectile_units = {
	throwing_axe_01_t1 = {
		dummy_linker_unit_name = "units/weapons/player/wpn_dw_thrown_axe_01_t1/prj_dw_thrown_axe_01_t1_3ps",
		projectile_unit_name = "units/weapons/player/wpn_dw_thrown_axe_01_t1/prj_dw_thrown_axe_01_t1_3ps",
	},
	throwing_axe_01_t1_runed_01 = {
		dummy_linker_unit_name = "units/weapons/player/wpn_dw_thrown_axe_01_t1/prj_dw_thrown_axe_01_t1_runed_01_3ps",
		projectile_unit_name = "units/weapons/player/wpn_dw_thrown_axe_01_t1/prj_dw_thrown_axe_01_t1_runed_01_3ps",
	},
	throwing_axe_01_t2 = {
		dummy_linker_unit_name = "units/weapons/player/wpn_dw_thrown_axe_01_t2/prj_dw_thrown_axe_01_t2_3ps",
		projectile_unit_name = "units/weapons/player/wpn_dw_thrown_axe_01_t2/prj_dw_thrown_axe_01_t2_3ps",
	},
}
settings.projectiles = {
	throwing_axe = {
		gravity_settings = "throwing_axes",
		impact_type = "sphere_sweep",
		indexed = true,
		linear_dampening = 0.691,
		projectile_unit_template_name = "player_projectile_unit",
		projectile_units_template = "throwing_axe_01_t1",
		radius = 0.075,
		rotation_speed = 50,
		static_impact_type = "raycast",
		trajectory_template_name = "throw_trajectory",
		use_weapon_skin = true,
		bounce_angular_velocity = {
			3,
			-10,
			6,
		},
	},
}
settings.spread_templates = {
	throwing_axe = {
		continuous = {
			still = {
				max_pitch = 0.25,
				max_yaw = 0.25,
			},
			moving = {
				max_pitch = 0.25,
				max_yaw = 0.25,
			},
			crouch_still = {
				max_pitch = 0.25,
				max_yaw = 0.25,
			},
			crouch_moving = {
				max_pitch = 0.25,
				max_yaw = 0.25,
			},
			zoomed_still = {
				max_pitch = 0.25,
				max_yaw = 0.25,
			},
			zoomed_moving = {
				max_pitch = 0.25,
				max_yaw = 0.25,
			},
			zoomed_crouch_still = {
				max_pitch = 0.25,
				max_yaw = 0.25,
			},
			zoomed_crouch_moving = {
				max_pitch = 0.25,
				max_yaw = 0.25,
			},
		},
		immediate = {
			being_hit = {
				immediate_pitch = 1.4,
				immediate_yaw = 1.4,
			},
			shooting = {
				immediate_pitch = 0.5,
				immediate_yaw = 0.5,
			},
		},
	},
}
