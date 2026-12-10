-- chunkname: @scripts/settings/dlcs/cog/weapon_skins_cog.lua

local skins = {
	{
		name = "dr_2h_cog_hammer_skin_01",
		data = {
			description = "dr_cog_hammer_skin_01_description",
			display_name = "dr_cog_hammer_skin_01_name",
			display_unit = "units/weapons/weapon_display/display_2h_hammers",
			hud_icon = "weapon_generic_icon_staff_3",
			inventory_icon = "icon_dr_2h_cog_hammer_skin_01",
			rarity = "common",
			right_hand_unit = "units/weapons/player/wpn_dw_coghammer_01_t1/wpn_dw_coghammer_01_t1",
			template = "two_handed_cog_hammers_template_1",
		},
	},
	{
		name = "dr_2h_cog_hammer_skin_02",
		data = {
			description = "dr_cog_hammer_skin_02_description",
			display_name = "dr_cog_hammer_skin_02_name",
			display_unit = "units/weapons/weapon_display/display_2h_hammers",
			hud_icon = "weapon_generic_icon_staff_3",
			inventory_icon = "icon_dr_2h_cog_hammer_skin_02",
			rarity = "rare",
			right_hand_unit = "units/weapons/player/wpn_dw_coghammer_01_t2/wpn_dw_coghammer_01_t2",
			template = "two_handed_cog_hammers_template_1",
			action_anim_overrides = {
				animation_variation_id = 1,
			},
		},
	},
	{
		name = "dr_2h_cog_hammer_skin_02_magic_01",
		data = {
			description = "dr_cog_hammer_skin_02_magic_01_description",
			display_name = "dr_cog_hammer_skin_02_magic_01_name",
			display_unit = "units/weapons/weapon_display/display_2h_hammers",
			hud_icon = "weapon_generic_icon_staff_3",
			inventory_icon = "icon_dr_2h_cog_hammer_skin_02_magic_01",
			material_settings_name = "weaves",
			rarity = "magic",
			right_hand_unit = "units/weapons/player/wpn_dw_coghammer_01_t2/wpn_dw_coghammer_01_t2_magic",
			template = "two_handed_cog_hammers_template_1",
			action_anim_overrides = {
				animation_variation_id = 1,
			},
		},
	},
	{
		name = "dr_2h_cog_hammer_skin_01_runed_01",
		data = {
			description = "dr_cog_hammer_skin_01_runed_01_description",
			display_name = "dr_cog_hammer_skin_01_runed_01_name",
			display_unit = "units/weapons/weapon_display/display_2h_hammers",
			hud_icon = "weapon_generic_icon_staff_3",
			inventory_icon = "icon_dr_2h_cog_hammer_skin_01_runed_01",
			material_settings_name = "blue_glow",
			rarity = "unique",
			right_hand_unit = "units/weapons/player/wpn_dw_coghammer_01_t1/wpn_dw_coghammer_01_t1_runed",
			template = "two_handed_cog_hammers_template_1",
		},
	},
	{
		name = "dr_2h_cog_hammer_skin_01_runed_02",
		data = {
			description = "dr_cog_hammer_skin_01_runed_02_description",
			display_name = "dr_cog_hammer_skin_01_runed_02_name",
			display_unit = "units/weapons/weapon_display/display_2h_hammers",
			hud_icon = "weapon_generic_icon_staff_3",
			inventory_icon = "icon_dr_2h_cog_hammer_skin_01_runed_02",
			material_settings_name = "purple_glow",
			rarity = "unique",
			right_hand_unit = "units/weapons/player/wpn_dw_coghammer_01_t1/wpn_dw_coghammer_01_t1_runed",
			template = "two_handed_cog_hammers_template_1",
		},
	},
	{
		name = "dr_2h_cog_hammer_skin_02_runed_01",
		data = {
			description = "dr_cog_hammer_skin_02_runed_01_description",
			display_name = "dr_cog_hammer_skin_02_runed_01_name",
			display_unit = "units/weapons/weapon_display/display_2h_hammers",
			hud_icon = "weapon_generic_icon_staff_3",
			inventory_icon = "icon_dr_2h_cog_hammer_skin_02_runed_01",
			material_settings_name = "blue_glow",
			rarity = "unique",
			right_hand_unit = "units/weapons/player/wpn_dw_coghammer_01_t2/wpn_dw_coghammer_01_t2_runed",
			template = "two_handed_cog_hammers_template_1",
			action_anim_overrides = {
				animation_variation_id = 1,
			},
		},
	},
	{
		name = "dr_2h_cog_hammer_skin_02_runed_02",
		data = {
			description = "dr_cog_hammer_skin_02_runed_02_description",
			display_name = "dr_cog_hammer_skin_02_runed_02_name",
			display_unit = "units/weapons/weapon_display/display_2h_hammers",
			hud_icon = "weapon_generic_icon_staff_3",
			inventory_icon = "icon_dr_2h_cog_hammer_skin_02_runed_02",
			material_settings_name = "purple_glow",
			rarity = "unique",
			right_hand_unit = "units/weapons/player/wpn_dw_coghammer_01_t2/wpn_dw_coghammer_01_t2_runed",
			template = "two_handed_cog_hammers_template_1",
			action_anim_overrides = {
				animation_variation_id = 1,
			},
		},
	},
	{
		name = "dr_steam_pistol_skin_01",
		data = {
			description = "dr_steam_pistol_skin_01_description",
			display_name = "dr_steam_pistol_skin_01_name",
			display_unit = "units/weapons/weapon_display/display_drakefire_pistols",
			hud_icon = "weapon_generic_icon_staff_3",
			inventory_icon = "icon_dr_steam_pistol_skin_01",
			rarity = "common",
			right_hand_unit = "units/weapons/player/wpn_dw_steam_pistol_01_t1/wpn_dw_steam_pistol_01_t1",
			template = "heavy_steam_pistol_template_1",
		},
	},
	{
		name = "dr_steam_pistol_skin_02",
		data = {
			description = "dr_steam_pistol_skin_02_description",
			display_name = "dr_steam_pistol_skin_02_name",
			display_unit = "units/weapons/weapon_display/display_drakefire_pistols",
			hud_icon = "weapon_generic_icon_staff_3",
			inventory_icon = "icon_dr_steam_pistol_skin_02",
			rarity = "rare",
			right_hand_unit = "units/weapons/player/wpn_dw_steam_pistol_01_t2/wpn_dw_steam_pistol_01_t2",
			template = "heavy_steam_pistol_template_1",
			action_anim_overrides = {
				animation_variation_id = 1,
			},
		},
	},
	{
		name = "dr_steam_pistol_01_t2_magic_01",
		data = {
			description = "dr_steam_pistol_skin_02_magic_01_description",
			display_name = "dr_steam_pistol_skin_02_magic_01_name",
			display_unit = "units/weapons/weapon_display/display_drakefire_pistols",
			hud_icon = "weapon_generic_icon_staff_3",
			inventory_icon = "icon_dr_steam_pistol_01_t2_magic_01",
			material_settings_name = "weaves",
			rarity = "magic",
			right_hand_unit = "units/weapons/player/wpn_dw_steam_pistol_01_t2/wpn_dw_steam_pistol_01_t2_magic_01",
			template = "heavy_steam_pistol_template_1",
			action_anim_overrides = {
				animation_variation_id = 1,
			},
		},
	},
	{
		name = "dr_steam_pistol_skin_01_runed_01",
		data = {
			description = "dr_steam_pistol_skin_01_runed_01_description",
			display_name = "dr_steam_pistol_skin_01_runed_01_name",
			display_unit = "units/weapons/weapon_display/display_drakefire_pistols",
			hud_icon = "weapon_generic_icon_staff_3",
			inventory_icon = "icon_dr_steam_pistol_skin_01_runed_01",
			material_settings_name = "blue_glow",
			rarity = "unique",
			right_hand_unit = "units/weapons/player/wpn_dw_steam_pistol_01_t1/wpn_dw_steam_pistol_01_t1_runed_01",
			template = "heavy_steam_pistol_template_1",
		},
	},
	{
		name = "dr_steam_pistol_skin_01_runed_02",
		data = {
			description = "dr_steam_pistol_skin_01_runed_02_description",
			display_name = "dr_steam_pistol_skin_01_runed_02_name",
			display_unit = "units/weapons/weapon_display/display_drakefire_pistols",
			hud_icon = "weapon_generic_icon_staff_3",
			inventory_icon = "icon_dr_steam_pistol_skin_01_runed_02",
			material_settings_name = "purple_glow",
			rarity = "unique",
			right_hand_unit = "units/weapons/player/wpn_dw_steam_pistol_01_t1/wpn_dw_steam_pistol_01_t1_runed_01",
			template = "heavy_steam_pistol_template_1",
		},
	},
	{
		name = "dr_steam_pistol_skin_02_runed_01",
		data = {
			description = "dr_steam_pistol_skin_02_runed_01_description",
			display_name = "dr_steam_pistol_skin_02_runed_01_name",
			display_unit = "units/weapons/weapon_display/display_drakefire_pistols",
			hud_icon = "weapon_generic_icon_staff_3",
			inventory_icon = "icon_dr_steam_pistol_skin_02_runed_01",
			material_settings_name = "blue_glow",
			rarity = "unique",
			right_hand_unit = "units/weapons/player/wpn_dw_steam_pistol_01_t2/wpn_dw_steam_pistol_01_t2_runed_01",
			template = "heavy_steam_pistol_template_1",
			action_anim_overrides = {
				animation_variation_id = 1,
			},
		},
	},
	{
		name = "dr_steam_pistol_skin_02_runed_02",
		data = {
			description = "dr_steam_pistol_skin_02_runed_02_description",
			display_name = "dr_steam_pistol_skin_02_runed_02_name",
			display_unit = "units/weapons/weapon_display/display_drakefire_pistols",
			hud_icon = "weapon_generic_icon_staff_3",
			inventory_icon = "icon_dr_steam_pistol_skin_02_runed_02",
			material_settings_name = "purple_glow",
			rarity = "unique",
			right_hand_unit = "units/weapons/player/wpn_dw_steam_pistol_01_t2/wpn_dw_steam_pistol_01_t2_runed_01",
			template = "heavy_steam_pistol_template_1",
			action_anim_overrides = {
				animation_variation_id = 1,
			},
		},
	},
}
local skin_combinations = {
	dr_2h_cog_hammer_skins = {
		common = {
			"dr_2h_cog_hammer_skin_01",
		},
		rare = {
			"dr_2h_cog_hammer_skin_02",
		},
		exotic = {},
		unique = {
			"dr_2h_cog_hammer_skin_01_runed_01",
			"dr_2h_cog_hammer_skin_01_runed_02",
			"dr_2h_cog_hammer_skin_02_runed_01",
			"dr_2h_cog_hammer_skin_02_runed_02",
		},
		magic = {
			"dr_2h_cog_hammer_skin_02_magic_01",
		},
	},
	dr_steam_pistol_skins = {
		common = {
			"dr_steam_pistol_skin_01",
		},
		rare = {
			"dr_steam_pistol_skin_02",
		},
		exotic = {},
		unique = {
			"dr_steam_pistol_skin_01_runed_01",
			"dr_steam_pistol_skin_01_runed_02",
			"dr_steam_pistol_skin_02_runed_01",
			"dr_steam_pistol_skin_02_runed_02",
		},
		magic = {
			"dr_steam_pistol_01_t2_magic_01",
		},
	},
}
local default_skins = {
	dr_2h_cog_hammer = "dr_2h_cog_hammer_skin_01",
	dr_steam_pistol = "dr_steam_pistol_skin_01",
}

for _, skin in ipairs(skins) do
	WeaponSkins.skins[skin.name] = skin.data
end

for weapon_name, skin_data in pairs(skin_combinations) do
	if not WeaponSkins.skin_combinations[weapon_name] then
		WeaponSkins.skin_combinations[weapon_name] = {}
	end

	for weapon_rarity, skin_names in pairs(skin_data) do
		if not WeaponSkins.skin_combinations[weapon_name][weapon_rarity] then
			WeaponSkins.skin_combinations[weapon_name][weapon_rarity] = {}
		end

		for _, skin_name in ipairs(skin_names) do
			WeaponSkins.skin_combinations[weapon_name][weapon_rarity][#WeaponSkins.skin_combinations[weapon_name][weapon_rarity] + 1] = skin_name
		end
	end
end

for name, data in pairs(default_skins) do
	WeaponSkins.default_skins[name] = data
end
