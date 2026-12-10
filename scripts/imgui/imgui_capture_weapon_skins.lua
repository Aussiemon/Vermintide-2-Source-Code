-- chunkname: @scripts/imgui/imgui_capture_weapon_skins.lua

ImguiCaptureWeaponSkins = class(ImguiCaptureWeaponSkins)

local DEFAULT_OUTPUT_DIR = ".gui_source_textures/1080p/items/weapons/"
local OUTPUT_NAME_PREFIX = "icon_"
local FRAMES_BETWEEN_SPAWN_AND_CAPTURE = 5
local EMISSIVE_MASK_SUFFIX = "_emissive"
local TEMPORAL_FRAME_SUFFIX_FORMAT = "_avgframe%03d"
local OVERLAY_LEFT_SUFFIX = "_overlay_left"
local OVERLAY_RIGHT_SUFFIX = "_overlay_right"
local OVERLAY_MANIFEST_FILE = "overlay_groups.json"
local POST_PROCESS_BOOTSTRAP_SCRIPT = "scripts/imgui/run_weapon_icon_postprocess.ps1"
local CAMERA_FOV = 15
local CAMERA_POSITION = {
	0,
	-0.75,
	0,
}
local CAMERA_LOOKAT = {
	0,
	0,
	0,
}
local SPAWN_POSITION = {
	0,
	0,
	0,
}
local SPAWN_ROTATION = {
	0,
	0,
	0,
}
local CAPTURE_RESOLUTION = {
	256,
	256,
}
local WEAPON_LEVEL = "levels/icon_capture/world"
local WEAPON_ENVIRONMENT = "environment/weapon_icon_capture"
local DOWNSCALE_ALGORITHM_NAMES = {
	"Nearest",
	"Box",
	"Bilinear",
	"Bicubic",
	"Bicubic Sharper",
	"Lanczos",
}
local DOWNSCALE_ALGORITHM_VALUES = table.select_array(DOWNSCALE_ALGORITHM_NAMES, function (_, name)
	return name:lower():gsub(" ", "_")
end)
local SETTINGS_FILE_PATH = "scripts/imgui/imgui_capture_weapon_skins_settings.json"
local PERSISTENT_SETTINGS = {
	"_rel_output_dir",
	"_name_filter",
	"_show_settings",
	"_run_post_process_enabled",
	"_save_before_after",
	"_keep_emissive_capture",
	"_temporal_average_enabled",
	"_temporal_average_duration",
	"_outline_enabled",
	"_outline_width",
	"_outline_color",
	"_shadow_enabled",
	"_shadow_blur",
	"_shadow_spread",
	"_shadow_offset_x",
	"_shadow_offset_y",
	"_shadow_opacity",
	"_shadow_color",
	"_glow_enabled",
	"_glow_blur",
	"_glow_intensity",
	"_glow_cloud_blur",
	"_glow_cloud_spread",
	"_glow_cloud_intensity",
	"_downscale_enabled",
	"_downscale_width",
	"_downscale_height",
	"_downscale_algorithm_index",
	"_sharpen_radius",
	"_sharpen_amount",
	"_sharpen_threshold",
	"_skip_item_update",
	"_spawn_particles",
}
local INTERNAL_ITEM_LIST = {
	"bw_1h_crowbill_skin_01",
	"bw_1h_crowbill_skin_01_magic_01",
	"bw_1h_crowbill_skin_01_magic_02",
	"bw_1h_crowbill_skin_02",
	"bw_1h_crowbill_skin_02_runed_01",
	"bw_1h_flail_flaming_skin_01",
	"bw_1h_flail_flaming_skin_01_runed_01",
	"bw_1h_flail_flaming_skin_01_runed_05",
	"bw_1h_flail_flaming_skin_02",
	"bw_1h_flail_flaming_skin_02_magic_01",
	"bw_1h_flail_flaming_skin_02_magic_02",
	"bw_1h_mace_skin_01",
	"bw_1h_mace_skin_01_runed_01",
	"bw_1h_mace_skin_02",
	"bw_1h_mace_skin_02_magic_01",
	"bw_1h_mace_skin_02_magic_02",
	"bw_1h_mace_skin_03",
	"bw_1h_mace_skin_04",
	"bw_1h_mace_skin_05",
	"bw_1h_mace_skin_05_runed_01",
	"bw_1h_mace_skin_05_runed_02",
	"bw_1h_mace_skin_05_runed_06",
	"bw_dagger_skin_01",
	"bw_dagger_skin_02",
	"bw_dagger_skin_02_magic_01",
	"bw_dagger_skin_02_magic_02",
	"bw_dagger_skin_03",
	"bw_dagger_skin_03_runed_01",
	"bw_dagger_skin_03_runed_06",
	"bw_dagger_skin_04",
	"bw_dagger_skin_04_runed_01",
	"bw_dagger_skin_04_runed_03",
	"bw_dagger_skin_05",
	"bw_dagger_skin_05_runed_01",
	"bw_dagger_skin_05_runed_02",
	"bw_dagger_skin_05_runed_04",
	"bw_deus_01_skin_01",
	"bw_deus_01_skin_01_runed",
	"bw_deus_01_skin_02",
	"bw_deus_01_skin_02_runed",
	"bw_deus_01_skin_02_runed_05",
	"bw_deus_01_skin_03",
	"bw_deus_01_skin_03_runed",
	"bw_deus_01_skin_magic",
	"bw_deus_02_skin_magic",
	"bw_deus_skin_02_magic_02",
	"bw_1h_flaming_sword_skin_01",
	"bw_1h_flaming_sword_skin_01_runed_01",
	"bw_1h_flaming_sword_skin_01_runed_03",
	"bw_1h_flaming_sword_skin_01_runed_05",
	"bw_1h_flaming_sword_skin_01_runed_06",
	"bw_1h_flaming_sword_skin_02",
	"bw_1h_flaming_sword_skin_02_runed_01",
	"bw_1h_flaming_sword_skin_02_runed_02",
	"bw_1h_flaming_sword_skin_03",
	"bw_1h_flaming_sword_skin_04",
	"bw_1h_flaming_sword_skin_05",
	"bw_1h_flaming_sword_skin_06",
	"bw_1h_flaming_sword_skin_06_magic_01",
	"bw_1h_flaming_sword_skin_06_magic_02",
	"bw_1h_flaming_sword_skin_07",
	"bw_1h_flaming_sword_skin_08",
	"bw_ghost_scythe_skin_01",
	"bw_ghost_scythe_skin_01_runed_01",
	"bw_ghost_scythe_skin_01_runed_02",
	"bw_ghost_scythe_skin_02",
	"bw_ghost_scythe_skin_02_magic_01",
	"bw_ghost_scythe_skin_02_magic_02",
	"bw_ghost_scythe_skin_02_runed_01",
	"bw_ghost_scythe_skin_02_runed_02",
	"bw_ghost_scythe_skin_02_runed_05",
	"bw_necromancy_staff_skin_01",
	"bw_necromancy_staff_skin_01_runed_01",
	"bw_necromancy_staff_skin_01_runed_02",
	"bw_necromancy_staff_skin_02",
	"bw_necromancy_staff_skin_02_magic_01",
	"bw_necromancy_staff_skin_02_magic_02",
	"bw_necromancy_staff_skin_02_runed_01",
	"bw_necromancy_staff_skin_02_runed_02",
	"bw_necromancy_staff_skin_02_runed_05",
	"bw_beam_staff_skin_01",
	"bw_beam_staff_skin_02",
	"bw_beam_staff_skin_02_magic_01",
	"bw_beam_staff_skin_02_magic_02",
	"bw_beam_staff_skin_03",
	"bw_beam_staff_skin_04",
	"bw_beam_staff_skin_04_runed_01",
	"bw_beam_staff_skin_04_runed_05",
	"bw_beam_staff_skin_04_runed_06",
	"bw_beam_staff_skin_05",
	"bw_beam_staff_skin_05_runed_01",
	"bw_beam_staff_skin_05_runed_02",
	"bw_beam_staff_skin_05_runed_04",
	"bw_fireball_staff_skin_01",
	"bw_fireball_staff_skin_01_runed_01",
	"bw_fireball_staff_skin_01_runed_02",
	"bw_fireball_staff_skin_01_runed_03",
	"bw_fireball_staff_skin_01_runed_04",
	"bw_fireball_staff_skin_01_runed_06",
	"bw_fireball_staff_skin_02",
	"bw_fireball_staff_skin_02_magic_01",
	"bw_fireball_staff_skin_02_magic_02",
	"bw_flamethrower_staff_skin_01",
	"bw_flamethrower_staff_skin_02",
	"bw_flamethrower_staff_skin_02_runed_01",
	"bw_flamethrower_staff_skin_02_runed_04",
	"bw_flamethrower_staff_skin_03",
	"bw_flamethrower_staff_skin_04",
	"bw_flamethrower_staff_skin_04_magic_01",
	"bw_flamethrower_staff_skin_04_magic_02",
	"bw_flamethrower_staff_skin_05",
	"bw_flamethrower_staff_skin_05_runed_01",
	"bw_flamethrower_staff_skin_05_runed_02",
	"bw_flamethrower_staff_skin_05_runed_06",
	"bw_conflagration_staff_skin_01",
	"bw_conflagration_staff_skin_01_magic_01",
	"bw_conflagration_staff_skin_01_magic_02",
	"bw_conflagration_staff_skin_02",
	"bw_conflagration_staff_skin_02_runed_01",
	"bw_conflagration_staff_skin_02_runed_02",
	"bw_conflagration_staff_skin_02_runed_03",
	"bw_conflagration_staff_skin_02_runed_06",
	"bw_spear_staff_skin_01",
	"bw_spear_staff_skin_02",
	"bw_spear_staff_skin_02_runed_01",
	"bw_spear_staff_skin_02_runed_05",
	"bw_spear_staff_skin_03",
	"bw_spear_staff_skin_04",
	"bw_spear_staff_skin_04_runed_01",
	"bw_spear_staff_skin_04_runed_02",
	"bw_spear_staff_skin_04_runed_03",
	"bw_spear_staff_skin_04_runed_06",
	"bw_spear_staff_skin_05",
	"bw_spear_staff_skin_05_magic_01",
	"bw_spear_staff_skin_05_magic_02",
	"bw_1h_sword_skin_01",
	"bw_1h_sword_skin_01_runed_01",
	"bw_1h_sword_skin_01_runed_05",
	"bw_1h_sword_skin_02",
	"bw_1h_sword_skin_02_runed_01",
	"bw_1h_sword_skin_02_runed_02",
	"bw_1h_sword_skin_02_runed_03",
	"bw_1h_sword_skin_02_runed_06",
	"bw_1h_sword_skin_03",
	"bw_1h_sword_skin_04",
	"bw_1h_sword_skin_05",
	"bw_1h_sword_skin_06",
	"bw_1h_sword_skin_06_magic_01",
	"bw_1h_sword_skin_06_magic_02",
	"bw_1h_sword_skin_07",
	"bw_1h_sword_skin_08",
	"dw_1h_axe_skin_01",
	"dw_1h_axe_skin_02",
	"dw_1h_axe_skin_03",
	"dw_1h_axe_skin_04",
	"dw_1h_axe_skin_04_magic_01",
	"dw_1h_axe_skin_04_magic_02",
	"dw_1h_axe_skin_05",
	"dw_1h_axe_skin_06",
	"dw_1h_axe_skin_06_runed_01",
	"dw_1h_axe_skin_06_runed_02",
	"dw_1h_axe_skin_07",
	"dw_1h_axe_skin_07_runed_01",
	"dw_1h_axe_skin_07_runed_06",
	"dw_1h_hammer_skin_01",
	"dw_1h_hammer_skin_02",
	"dw_1h_hammer_skin_02_runed_01",
	"dw_1h_hammer_skin_02_runed_06",
	"dw_1h_hammer_skin_03",
	"dw_1h_hammer_skin_03_magic_01",
	"dw_1h_hammer_skin_03_magic_02",
	"dw_1h_hammer_skin_04",
	"dw_1h_hammer_skin_04_runed_01",
	"dw_1h_hammer_skin_04_runed_02",
	"dw_1h_hammer_skin_05",
	"dw_1h_hammer_skin_06",
	"dr_1h_throwing_axes_skin_01",
	"dr_1h_throwing_axes_skin_01_runed_01",
	"dr_1h_throwing_axes_skin_01_runed_05",
	"dr_1h_throwing_axes_skin_02",
	"dr_1h_throwing_axes_skin_02_magic_01",
	"dr_1h_throwing_axes_skin_02_magic_02",
	"dw_2h_axe_skin_01",
	"dw_2h_axe_skin_02",
	"dw_2h_axe_skin_02_magic_01",
	"dw_2h_axe_skin_02_magic_02",
	"dw_2h_axe_skin_03",
	"dw_2h_axe_skin_04",
	"dw_2h_axe_skin_05",
	"dw_2h_axe_skin_05_runed_01",
	"dw_2h_axe_skin_05_runed_03",
	"dw_2h_axe_skin_06",
	"dw_2h_axe_skin_06_runed_01",
	"dw_2h_axe_skin_06_runed_02",
	"dw_2h_axe_skin_06_runed_05",
	"dw_2h_axe_skin_06_runed_06",
	"dr_2h_cog_hammer_skin_01",
	"dr_2h_cog_hammer_skin_01_runed_01",
	"dr_2h_cog_hammer_skin_01_runed_02",
	"dr_2h_cog_hammer_skin_02",
	"dr_2h_cog_hammer_skin_02_magic_01",
	"dr_2h_cog_hammer_skin_02_magic_02",
	"dr_2h_cog_hammer_skin_02_runed_01",
	"dr_2h_cog_hammer_skin_02_runed_02",
	"dr_2h_cog_hammer_skin_02_runed_05",
	"dw_2h_hammer_skin_01",
	"dw_2h_hammer_skin_01_runed_01",
	"dw_2h_hammer_skin_01_runed_05",
	"dw_2h_hammer_skin_02",
	"dw_2h_hammer_skin_03",
	"dw_2h_hammer_skin_03_magic_01",
	"dw_2h_hammer_skin_03_magic_02",
	"dw_2h_hammer_skin_04",
	"dw_2h_hammer_skin_04_runed_01",
	"dw_2h_hammer_skin_04_runed_02",
	"dw_2h_hammer_skin_04_runed_06",
	"dw_2h_hammer_skin_05",
	"dw_2h_hammer_skin_06",
	"dw_2h_pick_skin_01",
	"dw_2h_pick_skin_02",
	"dw_2h_pick_skin_02_magic_01",
	"dw_2h_pick_skin_02_magic_02",
	"dw_2h_pick_skin_03",
	"dw_2h_pick_skin_03_runed_01",
	"dw_2h_pick_skin_03_runed_06",
	"dw_2h_pick_skin_04",
	"dw_2h_pick_skin_04_runed_01",
	"dw_2h_pick_skin_04_runed_02",
	"dw_2h_pick_skin_04_runed_03",
	"dw_crossbow_skin_01",
	"dw_crossbow_skin_02",
	"dw_crossbow_skin_02_runed_01",
	"dw_crossbow_skin_02_runed_04",
	"dw_crossbow_skin_02_runed_06",
	"dw_crossbow_skin_03",
	"dw_crossbow_skin_03_magic_01",
	"dw_crossbow_skin_03_magic_02",
	"dw_crossbow_skin_04",
	"dw_crossbow_skin_04_runed_01",
	"dw_crossbow_skin_04_runed_02",
	"dw_crossbow_skin_05",
	"dr_deus_01_skin_01",
	"dr_deus_01_skin_01_runed",
	"dr_deus_01_skin_02",
	"dr_deus_01_skin_02_runed",
	"dr_deus_01_skin_03",
	"dr_deus_01_skin_03_runed",
	"dr_deus_01_skin_03_runed_05",
	"dr_deus_01_skin_magic",
	"dr_deus_02_skin_magic",
	"dr_deus_skin_02_magic_02",
	"dw_drake_pistol_skin_01",
	"dw_drake_pistol_skin_01_magic_01",
	"dw_drake_pistol_skin_01_magic_02",
	"dw_drake_pistol_skin_02",
	"dw_drake_pistol_skin_03",
	"dw_drake_pistol_skin_03_runed_01",
	"dw_drake_pistol_skin_03_runed_06",
	"dw_drake_pistol_skin_04",
	"dw_drake_pistol_skin_04_runed_01",
	"dw_drake_pistol_skin_04_runed_02",
	"dw_drake_pistol_skin_04_runed_03",
	"dw_drakegun_skin_01",
	"dw_drakegun_skin_01_runed_01",
	"dw_drakegun_skin_01_runed_06",
	"dw_drakegun_skin_02",
	"dw_drakegun_skin_02_magic_01",
	"dw_drakegun_skin_02_magic_02",
	"dw_drakegun_skin_03",
	"dw_drakegun_skin_03_runed_01",
	"dw_drakegun_skin_03_runed_02",
	"dw_drakegun_skin_03_runed_05",
	"dw_dual_axe_skin_01",
	"dw_dual_axe_skin_02",
	"dw_dual_axe_skin_03",
	"dw_dual_axe_skin_04",
	"dw_dual_axe_skin_04_magic_01",
	"dw_dual_axe_skin_04_magic_02",
	"dw_dual_axe_skin_05",
	"dw_dual_axe_skin_06",
	"dw_dual_axe_skin_06_runed_01",
	"dw_dual_axe_skin_06_runed_02",
	"dw_dual_axe_skin_06_runed_04",
	"dw_dual_axe_skin_07",
	"dw_dual_axe_skin_07_runed_01",
	"dw_dual_axe_skin_07_runed_06",
	"dr_dual_wield_hammers_skin_01",
	"dr_dual_wield_hammers_skin_01_magic_01",
	"dr_dual_wield_hammers_skin_01_magic_02",
	"dr_dual_wield_hammers_skin_02",
	"dr_dual_wield_hammers_skin_02_runed_01",
	"dw_handgun_skin_01",
	"dw_handgun_skin_02",
	"dw_handgun_skin_02_runed_01",
	"dw_handgun_skin_02_runed_03",
	"dw_handgun_skin_02_runed_04",
	"dw_handgun_skin_02_runed_06",
	"dw_handgun_skin_03",
	"dw_handgun_skin_03_magic_01",
	"dw_handgun_skin_03_magic_02",
	"dw_handgun_skin_04",
	"dw_handgun_skin_05",
	"dw_handgun_skin_05_runed_01",
	"dw_handgun_skin_05_runed_02",
	"dw_grudge_raker_skin_01",
	"dw_grudge_raker_skin_01_runed_01",
	"dw_grudge_raker_skin_01_runed_03",
	"dw_grudge_raker_skin_01_runed_06",
	"dw_grudge_raker_skin_02",
	"dw_grudge_raker_skin_02_runed_01",
	"dw_grudge_raker_skin_02_runed_02",
	"dw_grudge_raker_skin_02_runed_04",
	"dw_grudge_raker_skin_03",
	"dw_grudge_raker_skin_03_magic_01",
	"dw_grudge_raker_skin_03_magic_02",
	"dw_1h_axe_shield_skin_01",
	"dw_1h_axe_shield_skin_02",
	"dw_1h_axe_shield_skin_02_runed_01",
	"dw_1h_axe_shield_skin_02_runed_06",
	"dw_1h_axe_shield_skin_03",
	"dw_1h_axe_shield_skin_04",
	"dw_1h_axe_shield_skin_04_magic_01",
	"dw_1h_axe_shield_skin_04_magic_02",
	"dw_1h_axe_shield_skin_05",
	"dw_1h_axe_shield_skin_05_runed_01",
	"dw_1h_axe_shield_skin_05_runed_02",
	"dw_1h_axe_shield_skin_05_runed_03",
	"dw_1h_hammer_shield_skin_01",
	"dw_1h_hammer_shield_skin_02",
	"dw_1h_hammer_shield_skin_02_runed_01",
	"dw_1h_hammer_shield_skin_02_runed_06",
	"dw_1h_hammer_shield_skin_03",
	"dw_1h_hammer_shield_skin_04",
	"dw_1h_hammer_shield_skin_04_magic_01",
	"dw_1h_hammer_shield_skin_04_magic_02",
	"dw_1h_hammer_shield_skin_04_runed_01",
	"dw_1h_hammer_shield_skin_04_runed_02",
	"dw_1h_hammer_shield_skin_04_runed_05",
	"dw_1h_hammer_shield_skin_05",
	"dr_steam_pistol_01_t2_magic_01",
	"dr_steam_pistol_skin_01",
	"dr_steam_pistol_skin_01_runed_01",
	"dr_steam_pistol_skin_01_runed_02",
	"dr_steam_pistol_skin_02",
	"dr_steam_pistol_skin_02_magic_02",
	"dr_steam_pistol_skin_02_runed_01",
	"dr_steam_pistol_skin_02_runed_02",
	"dr_steam_pistol_skin_02_runed_05",
	"es_1h_flail_skin_01",
	"es_1h_flail_skin_02",
	"es_1h_flail_skin_02_runed_01",
	"es_1h_flail_skin_02_runed_03",
	"es_1h_flail_skin_03",
	"es_1h_flail_skin_04",
	"es_1h_flail_skin_04_magic_01",
	"es_1h_flail_skin_04_magic_02",
	"es_1h_flail_skin_05",
	"es_1h_flail_skin_05_runed_01",
	"es_1h_flail_skin_05_runed_02",
	"es_1h_flail_skin_05_runed_04",
	"es_1h_flail_skin_05_runed_06",
	"es_1h_mace_skin_01",
	"es_1h_mace_skin_02",
	"es_1h_mace_skin_02_runed_01",
	"es_1h_mace_skin_02_runed_02",
	"es_1h_mace_skin_02_runed_06",
	"es_1h_mace_skin_03",
	"es_1h_mace_skin_04",
	"es_1h_mace_skin_05",
	"es_1h_mace_skin_05_magic_01",
	"es_1h_mace_skin_05_magic_02",
	"es_1h_sword_skin_01",
	"es_1h_sword_skin_01_runed_01",
	"es_1h_sword_skin_01_runed_02",
	"es_1h_sword_skin_01_runed_06",
	"es_1h_sword_skin_02",
	"es_1h_sword_skin_02_runed_01",
	"es_1h_sword_skin_02_runed_03",
	"es_1h_sword_skin_03",
	"es_1h_sword_skin_04",
	"es_1h_sword_skin_04_magic_01",
	"es_1h_sword_skin_04_magic_02",
	"es_2h_hammer_skin_01",
	"es_2h_hammer_skin_02",
	"es_2h_hammer_skin_02_magic_01",
	"es_2h_hammer_skin_02_magic_02",
	"es_2h_hammer_skin_03",
	"es_2h_hammer_skin_04",
	"es_2h_hammer_skin_04_runed_01",
	"es_2h_hammer_skin_04_runed_02",
	"es_2h_hammer_skin_04_runed_04",
	"es_2h_hammer_skin_05",
	"es_2h_hammer_skin_06",
	"es_2h_hammer_skin_06_runed_01",
	"es_2h_hammer_skin_06_runed_06",
	"es_2h_hammer_tutorial",
	"es_2h_heavy_spear_skin_01",
	"es_2h_heavy_spear_skin_01_runed_01",
	"es_2h_heavy_spear_skin_02",
	"es_2h_heavy_spear_skin_02_magic_01",
	"es_2h_heavy_spear_skin_02_magic_02",
	"es_2h_sword_skin_01",
	"es_2h_sword_skin_02",
	"es_2h_sword_skin_02_runed_01",
	"es_2h_sword_skin_02_runed_03",
	"es_2h_sword_skin_03",
	"es_2h_sword_skin_03_magic_01",
	"es_2h_sword_skin_03_magic_02",
	"es_2h_sword_skin_04",
	"es_2h_sword_skin_04_runed_01",
	"es_2h_sword_skin_04_runed_02",
	"es_2h_sword_skin_04_runed_06",
	"es_2h_sword_skin_05",
	"es_2h_sword_skin_06",
	"es_2h_sword_exe_skin_01",
	"es_2h_sword_exe_skin_02",
	"es_2h_sword_exe_skin_03",
	"es_2h_sword_exe_skin_03_magic_01",
	"es_2h_sword_exe_skin_03_magic_02",
	"es_2h_sword_exe_skin_04",
	"es_2h_sword_exe_skin_04_runed_01",
	"es_2h_sword_exe_skin_04_runed_06",
	"es_2h_sword_exe_skin_05",
	"es_2h_sword_exe_skin_05_runed_01",
	"es_2h_sword_exe_skin_05_runed_02",
	"es_2h_sword_exe_skin_05_runed_04",
	"es_bastard_sword_skin_01",
	"es_bastard_sword_skin_02",
	"es_bastard_sword_skin_03",
	"es_bastard_sword_skin_03_runed_01",
	"es_bastard_sword_skin_03_runed_02",
	"es_bastard_sword_skin_03_runed_05",
	"es_bastard_sword_skin_04",
	"es_bastard_sword_skin_04_magic_01",
	"es_bastard_sword_skin_04_magic_02",
	"es_bastard_sword_preview",
	"es_blunderbuss_skin_01",
	"es_blunderbuss_skin_01_magic_01",
	"es_blunderbuss_skin_01_magic_02",
	"es_blunderbuss_skin_02",
	"es_blunderbuss_skin_02_runed_01",
	"es_blunderbuss_skin_02_runed_02",
	"es_blunderbuss_skin_02_runed_05",
	"es_blunderbuss_skin_03",
	"es_blunderbuss_skin_04",
	"es_blunderbuss_skin_04_runed_01",
	"es_blunderbuss_skin_04_runed_04",
	"es_blunderbuss_skin_04_runed_06",
	"es_blunderbuss_skin_05",
	"es_deus_01_skin_01",
	"es_deus_01_skin_01_runed",
	"es_deus_01_skin_01_runed_05",
	"es_deus_01_skin_02",
	"es_deus_01_skin_02_runed",
	"es_deus_01_skin_03",
	"es_deus_01_skin_03_runed",
	"es_deus_01_skin_magic",
	"es_deus_02_skin_magic",
	"es_deus_skin_02_magic_02",
	"es_dual_wield_hammer_sword_skin_01",
	"es_dual_wield_hammer_sword_skin_02",
	"es_dual_wield_hammer_sword_skin_02_magic_01",
	"es_dual_wield_hammer_sword_skin_02_magic_02",
	"es_dual_wield_hammer_sword_skin_02_runed_01",
	"es_dual_wield_hammer_sword_skin_02_runed_05",
	"es_halberd_skin_01",
	"es_halberd_skin_02",
	"es_halberd_skin_03",
	"es_halberd_skin_03_magic_01",
	"es_halberd_skin_03_magic_02",
	"es_halberd_skin_04",
	"es_halberd_skin_04_runed_01",
	"es_halberd_skin_04_runed_02",
	"es_halberd_skin_04_runed_04",
	"es_halberd_skin_04_runed_06",
	"es_handgun_skin_01",
	"es_handgun_skin_01_runed_01",
	"es_handgun_skin_01_runed_06",
	"es_handgun_skin_02",
	"es_handgun_skin_02_magic_01",
	"es_handgun_skin_02_magic_02",
	"es_handgun_skin_02_runed_01",
	"es_handgun_skin_02_runed_02",
	"es_handgun_skin_02_runed_03",
	"es_handgun_skin_02_runed_05",
	"es_handgun_skin_03",
	"es_handgun_skin_04",
	"es_handgun_skin_05",
	"es_longbow_skin_01",
	"es_longbow_skin_02",
	"es_longbow_skin_03",
	"es_longbow_skin_04",
	"es_longbow_skin_04_magic_01",
	"es_longbow_skin_04_magic_02",
	"es_longbow_skin_04_runed_01",
	"es_longbow_skin_04_runed_05",
	"es_longbow_skin_05",
	"es_longbow_skin_05_runed_01",
	"es_longbow_skin_05_runed_02",
	"es_longbow_skin_05_runed_03",
	"es_longbow_skin_05_runed_06",
	"es_longbow_tutorial",
	"es_1h_mace_shield_skin_01",
	"es_1h_mace_shield_skin_02",
	"es_1h_mace_shield_skin_02_runed_01",
	"es_1h_mace_shield_skin_02_runed_06",
	"es_1h_mace_shield_skin_03",
	"es_1h_mace_shield_skin_03_runed_01",
	"es_1h_mace_shield_skin_03_runed_02",
	"es_1h_mace_shield_skin_03_runed_05",
	"es_1h_mace_shield_skin_04",
	"es_1h_mace_shield_skin_04_magic_01",
	"es_1h_mace_shield_skin_04_magic_02",
	"es_1h_mace_shield_skin_05",
	"es_repeating_handgun_skin_01",
	"es_repeating_handgun_skin_01_magic_01",
	"es_repeating_handgun_skin_01_magic_02",
	"es_repeating_handgun_skin_02",
	"es_repeating_handgun_skin_02_runed_01",
	"es_repeating_handgun_skin_02_runed_03",
	"es_repeating_handgun_skin_02_runed_06",
	"es_repeating_handgun_skin_03",
	"es_repeating_handgun_skin_03_runed_01",
	"es_repeating_handgun_skin_03_runed_02",
	"es_1h_sword_shield_skin_01",
	"es_1h_sword_shield_skin_02",
	"es_1h_sword_shield_skin_02_runed_01",
	"es_1h_sword_shield_skin_02_runed_06",
	"es_1h_sword_shield_skin_03",
	"es_1h_sword_shield_skin_03_runed_01",
	"es_1h_sword_shield_skin_03_runed_02",
	"es_1h_sword_shield_skin_03_runed_03",
	"es_1h_sword_shield_skin_04",
	"es_1h_sword_shield_skin_04_magic_01",
	"es_1h_sword_shield_skin_04_magic_02",
	"es_1h_sword_shield_skin_05",
	"es_sword_shield_breton_skin_01",
	"es_sword_shield_breton_skin_02",
	"es_sword_shield_breton_skin_03",
	"es_sword_shield_breton_skin_03_runed_01",
	"es_sword_shield_breton_skin_03_runed_02",
	"es_sword_shield_breton_skin_03_runed_05",
	"es_sword_shield_breton_skin_04",
	"es_sword_shield_breton_skin_04_magic_01_magic_01",
	"es_sword_shield_breton_skin_04_magic_02",
	"es_sword_shield_breton_skin_05",
	"we_1h_axe_skin_01",
	"we_1h_axe_skin_02",
	"we_1h_axe_skin_02_magic_01",
	"we_1h_axe_skin_02_magic_02",
	"we_1h_axe_skin_02_runed_01",
	"we_1h_spears_shield_skin_01",
	"we_1h_spears_shield_skin_01_runed_01",
	"we_1h_spears_shield_skin_01_runed_05",
	"we_1h_spears_shield_skin_02",
	"we_1h_spears_shield_skin_02_magic_01",
	"we_1h_spears_shield_skin_02_magic_02",
	"we_sword_skin_01",
	"we_sword_skin_02",
	"we_sword_skin_02_runed_01",
	"we_sword_skin_03",
	"we_sword_skin_04",
	"we_sword_skin_04_runed_01",
	"we_sword_skin_04_runed_06",
	"we_sword_skin_05",
	"we_sword_skin_05_runed_01",
	"we_sword_skin_05_runed_02",
	"we_sword_skin_05_runed_05",
	"we_sword_skin_06",
	"we_sword_skin_06_magic_01",
	"we_sword_skin_06_magic_02",
	"we_sword_skin_07",
	"we_2h_axe_skin_01",
	"we_2h_axe_skin_02",
	"we_2h_axe_skin_03",
	"we_2h_axe_skin_03_magic_01",
	"we_2h_axe_skin_03_magic_02",
	"we_2h_axe_skin_04",
	"we_2h_axe_skin_05",
	"we_2h_axe_skin_05_runed_01",
	"we_2h_axe_skin_05_runed_02",
	"we_2h_axe_skin_05_runed_06",
	"we_2h_axe_skin_06",
	"we_2h_axe_skin_07",
	"we_2h_axe_skin_07_runed_01",
	"we_2h_axe_skin_07_runed_03",
	"we_2h_axe_skin_08",
	"we_2h_sword_skin_01",
	"we_2h_sword_skin_02",
	"we_2h_sword_skin_03",
	"we_2h_sword_skin_04",
	"we_2h_sword_skin_05",
	"we_2h_sword_skin_05_runed_01",
	"we_2h_sword_skin_05_runed_06",
	"we_2h_sword_skin_06",
	"we_2h_sword_skin_06_runed_01",
	"we_2h_sword_skin_06_runed_02",
	"we_2h_sword_skin_06_runed_03",
	"we_2h_sword_skin_07",
	"we_2h_sword_skin_08",
	"we_2h_sword_skin_08_magic_01",
	"we_2h_sword_skin_08_magic_02",
	"we_2h_sword_skin_09",
	"we_2h_sword_skin_10",
	"we_crossbow_skin_01",
	"we_crossbow_skin_01_magic_01",
	"we_crossbow_skin_01_magic_02",
	"we_crossbow_skin_02",
	"we_crossbow_skin_02_runed_01",
	"we_crossbow_skin_02_runed_03",
	"we_crossbow_skin_03",
	"we_crossbow_skin_03_runed_01",
	"we_crossbow_skin_03_runed_02",
	"we_crossbow_skin_03_runed_06",
	"we_deus_01_skin_01",
	"we_deus_01_skin_01_runed",
	"we_deus_01_skin_02",
	"we_deus_01_skin_02_runed",
	"we_deus_01_skin_02_runed_05",
	"we_deus_01_skin_03",
	"we_deus_01_skin_03_runed",
	"we_deus_01_skin_magic",
	"we_deus_02_skin_magic",
	"we_deus_skin_01_magic_02",
	"we_dual_dagger_skin_01",
	"we_dual_dagger_skin_01_runed_01",
	"we_dual_dagger_skin_01_runed_04",
	"we_dual_dagger_skin_02",
	"we_dual_dagger_skin_02_runed_01",
	"we_dual_dagger_skin_02_runed_02",
	"we_dual_dagger_skin_02_runed_05",
	"we_dual_dagger_skin_02_runed_06",
	"we_dual_dagger_skin_03",
	"we_dual_dagger_skin_04",
	"we_dual_dagger_skin_05",
	"we_dual_dagger_skin_06",
	"we_dual_dagger_skin_07",
	"we_dual_dagger_skin_07_magic_01",
	"we_dual_dagger_skin_07_magic_02",
	"we_dual_sword_dagger_skin_01",
	"we_dual_sword_dagger_skin_01_runed_01",
	"we_dual_sword_dagger_skin_01_runed_02",
	"we_dual_sword_dagger_skin_02",
	"we_dual_sword_dagger_skin_02_runed_01",
	"we_dual_sword_dagger_skin_02_runed_03",
	"we_dual_sword_dagger_skin_02_runed_06",
	"we_dual_sword_dagger_skin_04",
	"we_dual_sword_dagger_skin_04_runed_01",
	"we_dual_sword_dagger_skin_05",
	"we_dual_sword_dagger_skin_05_runed_01",
	"we_dual_sword_dagger_skin_06",
	"we_dual_sword_dagger_skin_07",
	"we_dual_sword_dagger_skin_07_magic_01",
	"we_dual_sword_dagger_skin_07_magic_02",
	"we_dual_sword_skin_01",
	"we_dual_sword_skin_02",
	"we_dual_sword_skin_02_runed_01",
	"we_dual_sword_skin_02_runed_05",
	"we_dual_sword_skin_03",
	"we_dual_sword_skin_04",
	"we_dual_sword_skin_04_runed_01",
	"we_dual_sword_skin_04_runed_06",
	"we_dual_sword_skin_05",
	"we_dual_sword_skin_05_runed_01",
	"we_dual_sword_skin_05_runed_02",
	"we_dual_sword_skin_05_runed_03",
	"we_dual_sword_skin_06",
	"we_dual_sword_skin_06_magic_01",
	"we_dual_sword_skin_06_magic_02",
	"we_dual_sword_skin_07",
	"we_javelin_skin_01",
	"we_javelin_skin_01_runed_01",
	"we_javelin_skin_01_runed_02",
	"we_javelin_skin_02",
	"we_javelin_skin_02_magic_01",
	"we_javelin_skin_02_magic_02",
	"we_javelin_skin_02_runed_01",
	"we_javelin_skin_02_runed_02",
	"we_javelin_skin_02_runed_05",
	"we_life_staff_skin_01",
	"we_life_staff_skin_01_runed_01",
	"we_life_staff_skin_01_runed_02",
	"we_life_staff_skin_02",
	"we_life_staff_skin_02_magic_01",
	"we_life_staff_skin_02_magic_02",
	"we_life_staff_skin_02_runed_01",
	"we_life_staff_skin_02_runed_02",
	"we_life_staff_skin_02_runed_05",
	"we_longbow_skin_01",
	"we_longbow_skin_02",
	"we_longbow_skin_02_magic_01",
	"we_longbow_skin_02_magic_02",
	"we_longbow_skin_03",
	"we_longbow_skin_04",
	"we_longbow_skin_05",
	"we_longbow_skin_05_runed_04",
	"we_longbow_skin_06",
	"we_longbow_skin_06_runed_01",
	"we_longbow_skin_06_runed_02",
	"we_longbow_skin_06_runed_03",
	"we_longbow_skin_06_runed_06",
	"we_longbow_skin_07",
	"we_longbow_skin_08",
	"we_longbow_skin_09",
	"we_shortbow_skin_01",
	"we_shortbow_skin_01_runed_01",
	"we_shortbow_skin_01_runed_06",
	"we_shortbow_skin_02",
	"we_shortbow_skin_02_magic_01",
	"we_shortbow_skin_02_magic_02",
	"we_shortbow_skin_03",
	"we_shortbow_skin_04",
	"we_shortbow_skin_04_runed_01",
	"we_shortbow_skin_04_runed_02",
	"we_shortbow_skin_04_runed_04",
	"we_shortbow_skin_05",
	"we_hagbane_skin_01",
	"we_hagbane_skin_01_runed_01",
	"we_hagbane_skin_01_runed_02",
	"we_hagbane_skin_02",
	"we_hagbane_skin_03",
	"we_hagbane_skin_04",
	"we_hagbane_skin_04_runed_01",
	"we_hagbane_skin_04_runed_02",
	"we_hagbane_skin_04_runed_05",
	"we_hagbane_skin_04_runed_06",
	"we_hagbane_skin_05",
	"we_shortbow_hagbane_skin_02_magic_01",
	"we_shortbow_hagbane_skin_02_magic_02",
	"we_spear_skin_01",
	"we_spear_skin_02",
	"we_spear_skin_02_magic_01",
	"we_spear_skin_02_magic_02",
	"we_spear_skin_03",
	"we_spear_skin_03_runed_01",
	"we_spear_skin_03_runed_02",
	"we_spear_skin_03_runed_04",
	"we_spear_skin_04",
	"we_spear_skin_04_runed_01",
	"we_spear_skin_04_runed_06",
	"we_spear_skin_05",
	"wh_1h_axe_skin_01",
	"wh_1h_axe_skin_02",
	"wh_1h_axe_skin_02_runed_01",
	"wh_1h_axe_skin_02_runed_06",
	"wh_1h_axe_skin_03",
	"wh_1h_axe_skin_04",
	"wh_1h_axe_skin_04_runed_01",
	"wh_1h_axe_skin_04_runed_02",
	"wh_1h_axe_skin_04_runed_03",
	"wh_1h_axe_skin_05",
	"wh_1h_axe_skin_06",
	"wh_1h_axe_skin_06_magic_01",
	"wh_1h_axe_skin_06_magic_02",
	"wh_1h_falchion_skin_01",
	"wh_1h_falchion_skin_01_runed_01",
	"wh_1h_falchion_skin_01_runed_06",
	"wh_1h_falchion_skin_02",
	"wh_1h_falchion_skin_02_runed_01",
	"wh_1h_falchion_skin_02_runed_02",
	"wh_1h_falchion_skin_02_runed_04",
	"wh_1h_falchion_skin_03",
	"wh_1h_falchion_skin_04",
	"wh_1h_falchion_skin_04_magic_01",
	"wh_1h_falchion_skin_04_magic_02",
	"wh_1h_hammer_skin_01",
	"wh_1h_hammer_skin_01_runed_01",
	"wh_1h_hammer_skin_01_runed_02",
	"wh_1h_hammer_skin_02",
	"wh_1h_hammer_skin_02_magic_01",
	"wh_1h_hammer_skin_02_magic_02",
	"wh_1h_hammer_skin_02_runed_01",
	"wh_1h_hammer_skin_02_runed_02",
	"wh_2h_billhook_skin_01",
	"wh_2h_billhook_skin_01_runed_01",
	"wh_2h_billhook_skin_02",
	"wh_2h_billhook_skin_02_magic_01",
	"wh_2h_billhook_skin_02_magic_02",
	"wh_2h_hammer_skin_01",
	"wh_2h_hammer_skin_01_runed_01",
	"wh_2h_hammer_skin_01_runed_02",
	"wh_2h_hammer_skin_02",
	"wh_2h_hammer_skin_02_magic_01",
	"wh_2h_hammer_skin_02_magic_02",
	"wh_2h_hammer_skin_02_runed_01",
	"wh_2h_hammer_skin_02_runed_02",
	"wh_2h_hammer_skin_02_runed_05",
	"wh_2h_sword_skin_01",
	"wh_2h_sword_skin_02",
	"wh_2h_sword_skin_02_runed_01",
	"wh_2h_sword_skin_02_runed_06",
	"wh_2h_sword_skin_03",
	"wh_2h_sword_skin_04",
	"wh_2h_sword_skin_04_magic_01",
	"wh_2h_sword_skin_04_magic_02",
	"wh_2h_sword_skin_05",
	"wh_2h_sword_skin_05_runed_01",
	"wh_2h_sword_skin_05_runed_02",
	"wh_2h_sword_skin_05_runed_05",
	"wh_brace_of_pistols_skin_01",
	"wh_brace_of_pistols_skin_02",
	"wh_brace_of_pistols_skin_03",
	"wh_brace_of_pistols_skin_03_runed_01",
	"wh_brace_of_pistols_skin_03_runed_02",
	"wh_brace_of_pistols_skin_03_runed_05",
	"wh_brace_of_pistols_skin_04",
	"wh_brace_of_pistols_skin_05",
	"wh_brace_of_pistols_skin_05_magic_01",
	"wh_brace_of_pistols_skin_05_magic_02",
	"wh_brace_of_pistols_skin_05_runed_01",
	"wh_brace_of_pistols_skin_05_runed_03",
	"wh_brace_of_pistols_skin_05_runed_04",
	"wh_brace_of_pistols_skin_05_runed_06",
	"wh_crossbow_skin_01",
	"wh_crossbow_skin_02",
	"wh_crossbow_skin_02_runed_01",
	"wh_crossbow_skin_02_runed_05",
	"wh_crossbow_skin_02_runed_06",
	"wh_crossbow_skin_03",
	"wh_crossbow_skin_04",
	"wh_crossbow_skin_04_runed_01",
	"wh_crossbow_skin_04_runed_02",
	"wh_crossbow_skin_04_runed_03",
	"wh_crossbow_skin_05",
	"wh_crossbow_skin_06",
	"wh_crossbow_skin_06_magic_01",
	"wh_crossbow_skin_06_magic_02",
	"wh_crossbow_skin_07",
	"wh_repeating_crossbow_skin_01",
	"wh_repeating_crossbow_skin_02",
	"wh_repeating_crossbow_skin_02_magic_01",
	"wh_repeating_crossbow_skin_02_magic_02",
	"wh_repeating_crossbow_skin_03",
	"wh_repeating_crossbow_skin_03_runed_01",
	"wh_repeating_crossbow_skin_03_runed_02",
	"wh_repeating_crossbow_skin_03_runed_04",
	"wh_repeating_crossbow_skin_03_runed_05",
	"wh_repeating_crossbow_skin_03_runed_06",
	"wh_deus_01_skin_01",
	"wh_deus_01_skin_01_runed",
	"wh_deus_01_skin_02",
	"wh_deus_01_skin_02_runed",
	"wh_deus_01_skin_03",
	"wh_deus_01_skin_03_runed",
	"wh_deus_01_skin_03_runed_05",
	"wh_deus_01_skin_magic",
	"wh_deus_02_skin_magic",
	"wh_deus_skin_02_magic_02",
	"wh_dual_hammer_skin_01",
	"wh_dual_hammer_skin_01_runed_01",
	"wh_dual_hammer_skin_01_runed_02",
	"wh_dual_hammer_skin_02",
	"wh_dual_hammer_skin_02_magic_01",
	"wh_dual_hammer_skin_02_magic_02",
	"wh_dual_hammer_skin_02_runed_01",
	"wh_dual_hammer_skin_02_runed_02",
	"wh_dual_wield_axe_falchion_skin_01",
	"wh_dual_wield_axe_falchion_skin_01_magic_01",
	"wh_dual_wield_axe_falchion_skin_01_magic_02",
	"wh_dual_wield_axe_falchion_skin_02",
	"wh_dual_wield_axe_falchion_skin_02_runed_01",
	"wh_fencing_sword_skin_01",
	"wh_fencing_sword_skin_01_runed_01",
	"wh_fencing_sword_skin_01_runed_02",
	"wh_fencing_sword_skin_01_runed_03",
	"wh_fencing_sword_skin_01_runed_06",
	"wh_fencing_sword_skin_02",
	"wh_fencing_sword_skin_03",
	"wh_fencing_sword_skin_04",
	"wh_fencing_sword_skin_05",
	"wh_fencing_sword_skin_06",
	"wh_fencing_sword_skin_07",
	"wh_fencing_sword_skin_07_magic_01",
	"wh_fencing_sword_skin_07_magic_02",
	"wh_fencing_sword_skin_08",
	"wh_flail_shield_skin_01",
	"wh_flail_shield_skin_01_runed_01",
	"wh_flail_shield_skin_01_runed_02",
	"wh_flail_shield_skin_02",
	"wh_flail_shield_skin_02_magic_01",
	"wh_flail_shield_skin_02_magic_02",
	"wh_flail_shield_skin_02_runed_01",
	"wh_flail_shield_skin_02_runed_02",
	"wh_flail_shield_skin_02_runed_05",
	"wh_hammer_book_skin_01",
	"wh_hammer_book_skin_01_runed_01",
	"wh_hammer_book_skin_01_runed_02",
	"wh_hammer_book_skin_02",
	"wh_hammer_book_skin_02_magic_01",
	"wh_hammer_book_skin_02_magic_02",
	"wh_hammer_book_skin_02_runed_01",
	"wh_hammer_book_skin_02_runed_02",
	"wh_hammer_book_skin_02_runed_05",
	"wh_hammer_shield_skin_01",
	"wh_hammer_shield_skin_01_runed_01",
	"wh_hammer_shield_skin_01_runed_02",
	"wh_hammer_shield_skin_02",
	"wh_hammer_shield_skin_02_magic_01",
	"wh_hammer_shield_skin_02_magic_02",
	"wh_hammer_shield_skin_02_runed_01",
	"wh_hammer_shield_skin_02_runed_02",
	"wh_repeating_pistol_skin_01",
	"wh_repeating_pistol_skin_02",
	"wh_repeating_pistol_skin_02_runed_01",
	"wh_repeating_pistol_skin_02_runed_02",
	"wh_repeating_pistol_skin_02_runed_03",
	"wh_repeating_pistol_skin_03",
	"wh_repeating_pistol_skin_04",
	"wh_repeating_pistol_skin_04_runed_01",
	"wh_repeating_pistol_skin_04_runed_06",
	"wh_repeating_pistol_skin_05",
	"wh_repeating_pistol_skin_05_magic_01",
	"wh_repeating_pistol_skin_05_magic_02",
}

local function attach_player_item(parent_unit, child_unit_name, node_link_template, node_link_type, link_lods)
	local index_offset = Script.index_offset()

	if node_link_type == "unwielded" then
		node_link_template = node_link_template.unwielded or node_link_template
	elseif node_link_type == "display" then
		node_link_template = node_link_template.display or node_link_template
	else
		node_link_template = node_link_template.wielded or node_link_template
	end

	local y_offset = 0
	local item_position, item_rotation

	for id_table, node_table in pairs(node_link_template) do
		local source_node = node_table.source
		local target_node = node_table.target

		if target_node == 0 then
			local source_node_index = type(source_node) == "string" and Unit.node(parent_unit, source_node) or source_node + index_offset

			item_position = Unit.world_position(parent_unit, source_node_index)
			item_rotation = Unit.world_rotation(parent_unit, source_node_index)
			y_offset = item_position[2]

			break
		end
	end

	local world = Unit.world(parent_unit)
	local child_unit = World.spawn_unit(world, child_unit_name, item_position, item_rotation)

	for _, link_data in ipairs(node_link_template) do
		local parent_node = link_data.source
		local child_node = link_data.target
		local parent_node_index = type(parent_node) == "string" and Unit.node(parent_unit, parent_node) or parent_node + index_offset
		local child_node_index = type(child_node) == "string" and Unit.node(child_unit, child_node) or child_node + index_offset

		World.link_unit(world, child_unit, child_node_index, parent_unit, parent_node_index)
	end

	if link_lods and Unit.num_lod_objects(parent_unit) ~= 0 and Unit.num_lod_objects(child_unit) ~= 0 then
		local parent_lod_object = Unit.lod_object(parent_unit, index_offset)
		local child_lod_object = Unit.lod_object(child_unit, index_offset)

		LODObject.set_bounding_volume(child_lod_object, LODObject.bounding_volume(parent_lod_object))
		World.link_unit(world, child_unit, LODObject.node(child_lod_object), parent_unit, LODObject.node(parent_lod_object))
	end

	return child_unit, y_offset
end

local function is_glow_material_variable(variable_name)
	return string.find(variable_name, "emissive", 1, true) ~= nil or string.find(variable_name, "glow", 1, true) ~= nil
end

local function apply_material_settings(unit, material_settings_name, emissive_scale)
	local material_settings = MaterialSettingsTemplates[material_settings_name]

	if not material_settings then
		return
	end

	emissive_scale = emissive_scale or 1

	for variable_name, data in pairs(material_settings) do
		local scale = emissive_scale ~= 1 and is_glow_material_variable(variable_name) and emissive_scale or 1

		if data.type == "color" then
			if data.apply_to_children then
				Unit.set_color_for_materials_in_unit_and_childs(unit, variable_name, Quaternion(data.alpha, data.r * scale, data.g * scale, data.b * scale))
			else
				Unit.set_color_for_materials(unit, variable_name, Quaternion(data.alpha, data.r * scale, data.g * scale, data.b * scale))
			end
		elseif data.type == "matrix4x4" then
			local matrix = Matrix4x4(data.xx, data.xy, data.xz, data.yx, data.yy, data.yz, data.zx, data.zy, data.zz, data.tx, data.ty, data.tz)

			if data.apply_to_children then
				Unit.set_matrix4x4_for_materials_in_unit_and_childs(unit, variable_name, matrix)
			else
				Unit.set_matrix4x4_for_materials(unit, variable_name, matrix)
			end
		elseif data.type == "scalar" then
			if data.apply_to_children then
				Unit.set_scalar_for_materials_in_unit_and_childs(unit, variable_name, data.value * scale)
			else
				Unit.set_scalar_for_materials(unit, variable_name, data.value * scale)
			end
		elseif data.type == "vector2" then
			if data.apply_to_children then
				Unit.set_vector2_for_materials_in_unit_and_childs(unit, variable_name, Vector3(data.x, data.y, 0))
			else
				Unit.set_vector2_for_materials(unit, variable_name, Vector3(data.x, data.y, 0))
			end
		elseif data.type == "vector3" then
			if data.apply_to_children then
				Unit.set_vector3_for_materials_in_unit_and_childs(unit, variable_name, Vector3(data.x * scale, data.y * scale, data.z * scale))
			else
				Unit.set_vector3_for_materials(unit, variable_name, Vector3(data.x * scale, data.y * scale, data.z * scale))
			end
		elseif data.type == "vector4" then
			if data.apply_to_children then
				Unit.set_vector4_for_materials_in_unit_and_childs(unit, variable_name, Quaternion(data.x * scale, data.y * scale, data.z * scale, data.w))
			else
				Unit.set_vector4_for_materials(unit, variable_name, Quaternion(data.x * scale, data.y * scale, data.z * scale, data.w))
			end
		elseif data.type == "texture" and Application.can_get("texture", data.texture) then
			Unit.set_texture_for_materials(unit, variable_name, data.texture)
		end
	end
end

ImguiCaptureWeaponSkins.init = function (self)
	self._persistent = false
	self._rel_output_dir = DEFAULT_OUTPUT_DIR
	self._name_filter = ""
	self._show_settings = false
	self._run_post_process_enabled = true
	self._save_before_after = false
	self._keep_emissive_capture = false
	self._temporal_average_enabled = true
	self._temporal_average_duration = 1
	self._outline_enabled = true
	self._outline_width = 1
	self._outline_color = {
		0,
		0,
		0,
	}
	self._shadow_enabled = true
	self._shadow_blur = 6
	self._shadow_spread = 3
	self._shadow_offset_x = 0
	self._shadow_offset_y = 0
	self._shadow_opacity = 0.9
	self._shadow_color = {
		0,
		0,
		0,
	}
	self._glow_enabled = true
	self._glow_blur = 0.2
	self._glow_intensity = 10
	self._glow_cloud_blur = 2
	self._glow_cloud_spread = 2
	self._glow_cloud_intensity = 0.5
	self._downscale_enabled = true
	self._downscale_width = 80
	self._downscale_height = 80
	self._downscale_algorithm_index = table.index_of(DOWNSCALE_ALGORITHM_VALUES, "bicubic_sharper")
	self._sharpen_radius = 1
	self._sharpen_amount = 80
	self._sharpen_threshold = 3
	self._state = "idle"
	self._jobs = {}
	self._next_job_index = 0
	self._captured = 0
	self._slots = {}
	self._world = nil
	self._level = nil
	self._target_slots = 0
	self._status_text = "Idle"
	self._captured_names = {}
	self._skip_item_update = false
	self._use_iternal_item_list = false
	self._spawn_particles = false

	self:_load_settings()
end

ImguiCaptureWeaponSkins.is_persistent = function (self)
	return self._persistent
end

ImguiCaptureWeaponSkins._settings_file_path = function (self)
	local source_dir = Application.source_directory()

	if not source_dir then
		return nil
	end

	return source_dir .. "/" .. SETTINGS_FILE_PATH
end

local function encode_pretty_json(value, indent)
	if type(value) ~= "table" then
		return cjson.encode(value)
	end

	local is_array = true
	local count = 0

	for k in pairs(value) do
		count = count + 1

		if type(k) ~= "number" then
			is_array = false
		end
	end

	if count == 0 then
		return "{}"
	end

	local pad = string.rep("\t", indent)
	local pad_inner = string.rep("\t", indent + 1)
	local parts = {}

	if is_array and count == #value then
		for i = 1, #value do
			parts[i] = pad_inner .. encode_pretty_json(value[i], indent + 1)
		end

		return "[\n" .. table.concat(parts, ",\n") .. "\n" .. pad .. "]"
	end

	local keys = {}

	for k in pairs(value) do
		keys[#keys + 1] = k
	end

	table.sort(keys, function (a, b)
		return tostring(a) < tostring(b)
	end)

	for i = 1, #keys do
		local key = keys[i]

		parts[i] = pad_inner .. cjson.encode(tostring(key)) .. ": " .. encode_pretty_json(value[key], indent + 1)
	end

	return "{\n" .. table.concat(parts, ",\n") .. "\n" .. pad .. "}"
end

ImguiCaptureWeaponSkins._serialize_settings = function (self)
	local data = {}

	for i = 1, #PERSISTENT_SETTINGS do
		local key = PERSISTENT_SETTINGS[i]

		data[key] = self[key]
	end

	return encode_pretty_json(data, 0)
end

ImguiCaptureWeaponSkins._load_settings = function (self)
	local path = self:_settings_file_path()

	if path then
		local file = io.open(path, "r")

		if file then
			local text = file:read("*all")

			file:close()

			local ok, data = pcall(cjson.decode, text)

			if ok and type(data) == "table" then
				for i = 1, #PERSISTENT_SETTINGS do
					local key = PERSISTENT_SETTINGS[i]

					if data[key] ~= nil then
						self[key] = data[key]
					end
				end
			else
				print("[ImguiCaptureWeaponSkins] Could not parse settings file: " .. path)
			end
		end
	end

	self._saved_settings_json = self:_serialize_settings()
end

ImguiCaptureWeaponSkins._save_settings = function (self, json)
	local path = self:_settings_file_path()

	if not path then
		return
	end

	local file = io.open(path, "w")

	if not file then
		print("[ImguiCaptureWeaponSkins] Could not open settings file for writing: " .. path)

		return
	end

	file:write(json or self:_serialize_settings())
	file:close()
end

local function parse_name_filters(filter_text)
	local filters = {}

	for part in (filter_text or ""):gmatch("[^,]+") do
		local trimmed = part:match("^%s*(.-)%s*$")

		if trimmed ~= "" then
			filters[#filters + 1] = trimmed:lower()
		end
	end

	return filters
end

local function name_matches_filters(name, filters)
	if #filters == 0 then
		return false
	end

	local lower_name = name:lower()

	for i = 1, #filters do
		if lower_name == filters[i] then
			return true
		end
	end

	return false
end

local function patch_inventory_icon(content, anchor_pattern, boundary_pattern, new_icon)
	local anchor_start, anchor_end = content:find(anchor_pattern, 1, true)

	if not anchor_start then
		return nil, "anchor not found"
	end

	local boundary_start = content:find(boundary_pattern, anchor_end + 1, true)
	local chunk_end = boundary_start and boundary_start - 1 or #content
	local chunk = content:sub(anchor_end + 1, chunk_end)
	local icon_start, icon_end, old_icon = chunk:find("inventory_icon%s*=%s*\"([^\"]*)\"")

	if not icon_start then
		return nil, "inventory_icon field not found"
	end

	if old_icon == new_icon then
		return content
	end

	local new_chunk = chunk:sub(1, icon_start - 1) .. "inventory_icon = \"" .. new_icon .. "\"" .. chunk:sub(icon_end + 1)

	return content:sub(1, anchor_end) .. new_chunk .. content:sub(chunk_end + 1)
end

ImguiCaptureWeaponSkins._collect_jobs = function (self)
	local jobs = {}
	local seen = {}
	local filters = {}

	if self._use_iternal_item_list then
		filters = INTERNAL_ITEM_LIST
	else
		filters = parse_name_filters(self._name_filter)
	end

	local function add(name, data)
		if not name_matches_filters(name, filters) then
			return
		end

		if seen[name] then
			return
		end

		local template = Weapons[data.template]

		if not template then
			print("Missing template for weapon:", name)

			return
		end

		if not template.icon_unit then
			print("Missing icon_unit for weapon template:", data.template)

			return
		end

		seen[name] = true

		local is_dual_wield = data.left_hand_unit and data.right_hand_unit and template.left_hand_attachment_node_linking and template.right_hand_attachment_node_linking

		if is_dual_wield then
			local left_data = table.shallow_copy(data)

			left_data.right_hand_unit = nil

			local right_data = table.shallow_copy(data)

			right_data.left_hand_unit = nil
			jobs[#jobs + 1] = {
				overlay_hand = "left",
				name = name .. OVERLAY_LEFT_SUFFIX,
				data = left_data,
				overlay_group = name,
				overlay_unit_name = data.left_hand_unit,
			}
			jobs[#jobs + 1] = {
				overlay_hand = "right",
				name = name .. OVERLAY_RIGHT_SUFFIX,
				data = right_data,
				overlay_group = name,
				overlay_unit_name = data.right_hand_unit,
			}
		else
			jobs[#jobs + 1] = {
				name = name,
				data = data,
			}
		end
	end

	for skin_name, skin_data in pairs(WeaponSkins.skins) do
		add(skin_name, skin_data)
	end

	for item_name, item in pairs(ItemMasterList) do
		local slot_type = item.slot_type

		if slot_type == "melee" or slot_type == "ranged" then
			add(item_name, item)
		end
	end

	return jobs
end

ImguiCaptureWeaponSkins._capture_grid = function (self)
	local res_w, res_h = Application.resolution()
	local columns = math.max(1, math.floor(res_w / CAPTURE_RESOLUTION[1]))
	local rows = math.max(1, math.floor(res_h / CAPTURE_RESOLUTION[2]))

	return columns, rows
end

ImguiCaptureWeaponSkins._tile_rect = function (self, tile_index)
	local res_w, res_h = Application.resolution()
	local rect_w = math.min(CAPTURE_RESOLUTION[1] / res_w, 1)
	local rect_h = math.min(CAPTURE_RESOLUTION[2] / res_h, 1)
	local columns = self:_capture_grid()
	local column = (tile_index - 1) % columns
	local row = math.floor((tile_index - 1) / columns)

	return {
		column * rect_w,
		row * rect_h,
		rect_w,
		rect_h,
	}
end

ImguiCaptureWeaponSkins._create_slot = function (self, index)
	local rect = self:_tile_rect((index - 1) * 2 + 1)
	local emissive_rect = self:_tile_rect((index - 1) * 2 + 2)
	local spawn_position = Vector3(SPAWN_POSITION[1], SPAWN_POSITION[2], SPAWN_POSITION[3])
	local spawn_rotation = Quaternion.from_euler_angles_xyz(SPAWN_ROTATION[1], SPAWN_ROTATION[2], SPAWN_ROTATION[3])

	return {
		frame_counter = 0,
		state = "idle",
		temporal_elapsed = 0,
		temporal_frame_index = 0,
		index = index,
		rect = rect,
		emissive_rect = emissive_rect,
		spawn_position = Vector3Box(spawn_position),
		spawn_rotation = QuaternionBox(spawn_rotation),
	}
end

local function capture_shading_callback(world, shading_env, viewport)
	ShadingEnvironment.set_scalar(shading_env, "reset_luminance_adaption", 1)
end

local function emissive_isolation_shading_callback(world, shading_env, viewport)
	ShadingEnvironment.set_vector3(shading_env, "sun_color", Vector3(0, 0, 0))
	ShadingEnvironment.set_scalar(shading_env, "skydome_intensity", 0)
	ShadingEnvironment.set_scalar(shading_env, "ibl_intensity", 0)
	ShadingEnvironment.set_scalar(shading_env, "ao_intensity", 0)
end

ImguiCaptureWeaponSkins._open_slot_world = function (self, slot)
	local index = slot.index
	local world = Managers.world:create_world("weapon_skin_capture_world_" .. index, WEAPON_ENVIRONMENT, capture_shading_callback, 1000000 + index, Application.DISABLE_PHYSICS, Application.DISABLE_APEX_CLOTH)
	local level = ScriptWorld.spawn_level(world, WEAPON_LEVEL, nil, nil, nil, nil, nil, false)

	Level.spawn_background(level)
	Level.trigger_level_loaded(level)

	local viewport_name = "weapon_skin_capture_viewport_" .. index
	local viewport = ScriptWorld.create_viewport(world, viewport_name, "default_offscreen_forward", 1000000 + index, nil, nil, false, false, slot.rect)
	local spawn_position = slot.spawn_position:unbox()
	local camera = ScriptViewport.camera(viewport)

	Camera.set_vertical_fov(camera, math.pi * CAMERA_FOV / 180)
	Camera.set_far_range(camera, 5000)

	local position = spawn_position + Vector3(CAMERA_POSITION[1], CAMERA_POSITION[2], CAMERA_POSITION[3])
	local lookat = spawn_position + Vector3(CAMERA_LOOKAT[1], CAMERA_LOOKAT[2], CAMERA_LOOKAT[3])

	ScriptCamera.set_local_position(camera, position)
	ScriptCamera.set_local_rotation(camera, Quaternion.look(lookat - position, Vector3.up()))

	slot.world = world
	slot.viewport = viewport
	slot.viewport_name = viewport_name
	slot.camera = camera

	local emissive_world = Managers.world:create_world("weapon_skin_capture_emissive_world_" .. index, GameSettingsDevelopment.default_environment, emissive_isolation_shading_callback, 2000000 + index, Application.DISABLE_PHYSICS, Application.DISABLE_APEX_CLOTH)
	local emissive_viewport_name = "weapon_skin_capture_emissive_viewport_" .. index
	local emissive_viewport = ScriptWorld.create_viewport(emissive_world, emissive_viewport_name, "default_offscreen_forward", 2000000 + index, nil, nil, false, false, slot.emissive_rect)
	local emissive_camera = ScriptViewport.camera(emissive_viewport)

	Camera.set_vertical_fov(emissive_camera, math.pi * CAMERA_FOV / 180)
	Camera.set_far_range(emissive_camera, 5000)
	ScriptCamera.set_local_position(emissive_camera, position)
	ScriptCamera.set_local_rotation(emissive_camera, Quaternion.look(lookat - position, Vector3.up()))

	slot.emissive_world = emissive_world
	slot.emissive_viewport = emissive_viewport
	slot.emissive_viewport_name = emissive_viewport_name
	slot.emissive_camera = emissive_camera
end

ImguiCaptureWeaponSkins._close_slot_world = function (self, slot)
	if slot.world then
		ScriptWorld.destroy_viewport(slot.world, slot.viewport_name)
		Managers.world:destroy_world(slot.world)

		slot.world = nil
		slot.viewport = nil
		slot.viewport_name = nil
		slot.camera = nil
	end

	if slot.emissive_world then
		ScriptWorld.destroy_viewport(slot.emissive_world, slot.emissive_viewport_name)
		Managers.world:destroy_world(slot.emissive_world)

		slot.emissive_world = nil
		slot.emissive_viewport = nil
		slot.emissive_viewport_name = nil
		slot.emissive_camera = nil
	end

	self:_destroy_spawned(slot)
end

ImguiCaptureWeaponSkins._destroy_slot = function (self, slot)
	self:_close_slot_world(slot)
end

ImguiCaptureWeaponSkins._destroy_spawned = function (self, slot)
	local function destroy_units(world, units)
		if world and units then
			for i = #units, 1, -1 do
				local unit = units[i]

				if Unit.alive(unit) then
					World.destroy_unit(world, unit)
				end
			end
		end
	end

	destroy_units(slot.world, slot.spawned_units)
	destroy_units(slot.emissive_world, slot.emissive_spawned_units)

	slot.spawned_units = nil
	slot.emissive_spawned_units = nil
end

local function spawn_job_units(world, spawn_position, spawn_rotation, data, spawn_particles, emissive_scale)
	local units = {}
	local y_offsets = {}
	local weapon_template = Weapons[data.template]
	local capture_unit_name = weapon_template.icon_unit

	print("Using icon unit " .. tostring(capture_unit_name))

	local icon_unit = World.spawn_unit(world, capture_unit_name, spawn_position, spawn_rotation)

	units[#units + 1] = icon_unit
	y_offsets[#y_offsets + 1] = 0

	if weapon_template then
		if data.right_hand_unit and weapon_template.right_hand_attachment_node_linking then
			local right, y_offset = attach_player_item(icon_unit, data.right_hand_unit, weapon_template.right_hand_attachment_node_linking.third_person, "display", false)

			if spawn_particles then
				Unit.flow_event(right, "lua_wield")
			end

			if data.material_settings_name then
				apply_material_settings(right, data.material_settings_name, emissive_scale)
			end

			Unit.flow_event(right, "lua_icon_display")

			units[#units + 1] = right
			y_offsets[#y_offsets + 1] = y_offset
		end

		if data.left_hand_unit and weapon_template.left_hand_attachment_node_linking then
			local left, y_offset = attach_player_item(icon_unit, data.left_hand_unit, weapon_template.left_hand_attachment_node_linking.third_person, "display", false)

			if spawn_particles then
				Unit.flow_event(left, "lua_wield")
			end

			if data.material_settings_name then
				apply_material_settings(left, data.material_settings_name, emissive_scale)
			end

			Unit.flow_event(left, "lua_icon_display")

			units[#units + 1] = left
			y_offsets[#y_offsets + 1] = y_offset
		end

		if data.ammo_unit and weapon_template.ammo_data.ammo_unit_attachment_node_linking then
			local ammo, y_offset = attach_player_item(icon_unit, data.ammo_unit, weapon_template.ammo_data.ammo_unit_attachment_node_linking.third_person, "display", false)

			if data.material_settings_name then
				apply_material_settings(ammo, data.material_settings_name, emissive_scale)
			end

			Unit.flow_event(ammo, "lua_icon_display")

			units[#units + 1] = ammo
			y_offsets[#y_offsets + 1] = y_offset
		end
	end

	return units, y_offsets
end

ImguiCaptureWeaponSkins._spawn_job = function (self, slot, data)
	local position = slot.spawn_position:unbox()
	local rotation = slot.spawn_rotation:unbox()
	local emissive_scale = self._glow_enabled and self._glow_intensity or 1
	local y_offsets = {}
	local emissive_y_offsets = {}

	slot.spawned_units, y_offsets = spawn_job_units(slot.world, position, rotation, data, self._spawn_particles, 1)
	slot.emissive_spawned_units, emissive_y_offsets = spawn_job_units(slot.emissive_world, position, rotation, data, self._spawn_particles, emissive_scale)

	if slot.job and slot.job.overlay_group and #slot.spawned_units > 1 then
		slot.job.overlay_volume = y_offsets[#slot.spawned_units]
	end
end

ImguiCaptureWeaponSkins._ensure_output_dir = function (self)
	local source_dir = Application.source_directory()

	if not source_dir then
		return false
	end

	local fs = FileSystem(source_dir)

	if not fs then
		return false
	end

	if not FileSystem.exists(fs, self._rel_output_dir) then
		print("Creating output directory: " .. self._output_dir)

		local ok, result = pcall(FileSystem.make_directory, fs, self._rel_output_dir)

		if not ok then
			print("Error creating output directory: " .. tostring(result))
		end
	end

	return true
end

ImguiCaptureWeaponSkins._capture = function (self, slot, name, suffix, rect)
	rect = rect or slot.rect

	local filename = OUTPUT_NAME_PREFIX .. name .. (suffix or "")

	Application.save_render_target("offscreen_target", self._output_dir .. "/" .. filename .. ".dds", rect[1], rect[2], rect[3], rect[4])
	print("[Frame " .. self._frame .. "] Screen shot captured to " .. self._output_dir .. filename .. ".dds")
end

ImguiCaptureWeaponSkins._overlay_top = function (self, left_job, right_job)
	local left_volume = left_job.overlay_volume
	local right_volume = right_job.overlay_volume

	if left_volume and right_volume then
		if left_volume < right_volume then
			return left_job
		elseif right_volume < left_volume then
			return right_job
		end
	end

	return left_job
end

ImguiCaptureWeaponSkins._write_overlay_manifest = function (self)
	local groups = {}

	for i = 1, #self._jobs do
		local job = self._jobs[i]

		if job.overlay_group then
			local group = groups[job.overlay_group] or {}

			group[job.overlay_hand] = job
			groups[job.overlay_group] = group
		end
	end

	local manifest = {}

	for group_name, group in pairs(groups) do
		local key = OUTPUT_NAME_PREFIX .. group_name
		local left_job, right_job = group.left, group.right

		if left_job and right_job then
			local top_job = self:_overlay_top(left_job, right_job)
			local bottom_job = top_job == left_job and right_job or left_job

			manifest[key] = {
				OUTPUT_NAME_PREFIX .. bottom_job.name,
				OUTPUT_NAME_PREFIX .. top_job.name,
			}
		else
			local only_job = left_job or right_job

			manifest[key] = {
				OUTPUT_NAME_PREFIX .. only_job.name,
			}
		end
	end

	local path = self._output_dir .. "/" .. OVERLAY_MANIFEST_FILE

	if not next(manifest) then
		os.remove(path)

		return
	end

	local file = io.open(path, "w")

	if not file then
		print("[ImguiCaptureWeaponSkins] Could not open overlay manifest for writing: " .. path)

		return
	end

	file:write(cjson.encode(manifest))
	file:close()
end

ImguiCaptureWeaponSkins._run_post_process = function (self)
	self:_write_overlay_manifest()

	local script = Application.source_directory() .. "/" .. POST_PROCESS_BOOTSTRAP_SCRIPT
	local source_dir_arg = " -SourceDir \"" .. Application.source_directory() .. "\""
	local before_after_arg = self._save_before_after and " -BeforeAfter" or ""
	local keep_emissive_arg = self._keep_emissive_capture and " -KeepEmissive" or ""
	local skip_item_update_arg = self._skip_item_update and " -SkipItemUpdate" or ""
	local do_effects = self._run_post_process_enabled
	local enabled_args = (do_effects and self._outline_enabled and "" or " -DisableOutline") .. (do_effects and self._shadow_enabled and "" or " -DisableShadow") .. (do_effects and self._glow_enabled and "" or " -DisableGlow") .. (do_effects and self._downscale_enabled and "" or " -DisableDownscale")
	local tuning_args = string.format(" -OutlineWidth %d -OutlineColor \"%d,%d,%d\" -ShadowBlur %s -ShadowSpread %d -ShadowOffsetX %d -ShadowOffsetY %d -ShadowOpacity %s -ShadowColor \"%d,%d,%d\" -GlowBlur %s -GlowCloudBlur %s -GlowCloudSpread %d -GlowCloudIntensity %s -DownscaleWidth %d -DownscaleHeight %d -DownscaleAlgorithm \"%s\" -SharpenRadius %s -SharpenAmount %d -SharpenThreshold %d", self._outline_width, self._outline_color[1], self._outline_color[2], self._outline_color[3], tostring(self._shadow_blur), self._shadow_spread, self._shadow_offset_x, self._shadow_offset_y, tostring(self._shadow_opacity), self._shadow_color[1], self._shadow_color[2], self._shadow_color[3], tostring(self._glow_blur), tostring(self._glow_cloud_blur), self._glow_cloud_spread, tostring(self._glow_cloud_intensity), self._downscale_width, self._downscale_height, DOWNSCALE_ALGORITHM_VALUES[self._downscale_algorithm_index], tostring(self._sharpen_radius), self._sharpen_amount, self._sharpen_threshold)
	local log_path = self._output_dir .. "/postprocess_log.txt"
	local command = string.format("powershell -NoProfile -ExecutionPolicy Bypass -File \"%s\" -CaptureDir \"%s\"%s%s%s%s%s%s > \"%s\" 2>&1", script, self._output_dir, source_dir_arg, before_after_arg, skip_item_update_arg, keep_emissive_arg, enabled_args, tuning_args, log_path)

	print("Running weapon icon post-process: " .. command)
	Deadlock.pause()

	local ok, exit_code = pcall(os.execute, command)

	Deadlock.unpause()
	self:_print_post_process_log(log_path)

	if not ok or exit_code ~= 0 then
		print("Weapon icon post-process failed (exit code " .. tostring(exit_code) .. "). See log above/" .. log_path)

		return false
	end

	print("Weapon icon post-process completed successfully.")

	return true
end

ImguiCaptureWeaponSkins._print_post_process_log = function (self, log_path)
	local file = io.open(log_path, "r")

	if not file then
		print("Weapon icon post-process: no log file found at " .. log_path)

		return
	end

	print("---- weapon icon post-process log (" .. log_path .. ") ----")

	for line in file:lines() do
		print("[postprocess] " .. line)
	end

	print("---- end of post-process log ----")
	file:close()

	local removed, remove_error = os.remove(log_path)

	if not removed then
		print("Weapon icon post-process: failed to remove log file " .. log_path .. ": " .. tostring(remove_error))
	end
end

ImguiCaptureWeaponSkins._next_job = function (self)
	self._next_job_index = self._next_job_index + 1

	return self._jobs[self._next_job_index]
end

ImguiCaptureWeaponSkins._finish_job = function (self, slot)
	local emissive_ok, emissive_result = pcall(function ()
		self:_capture(slot, slot.job.name, EMISSIVE_MASK_SUFFIX, slot.emissive_rect)
	end)

	if not emissive_ok then
		print("Error capturing weapon skin emissive mask: " .. tostring(emissive_result))
	end

	self:_destroy_spawned(slot)

	slot.state = "idle"
	self._captured = self._captured + 1

	local record_name = slot.job.overlay_group or slot.job.name
	local already_recorded = false

	for i = 1, #self._captured_names do
		if self._captured_names[i] == record_name then
			already_recorded = true

			break
		end
	end

	if not already_recorded then
		self._captured_names[#self._captured_names + 1] = record_name
	end
end

ImguiCaptureWeaponSkins._list_icon_source_files = function (self)
	local source_dir = Application.source_directory()
	local command = string.format("dir /s /b \"%s\\scripts\\settings\\equipment\\*.lua\" \"%s\\scripts\\settings\\dlcs\\*.lua\"", source_dir, source_dir)
	local handle = io.popen(command)

	if not handle then
		return {}
	end

	local files = {}

	for line in handle:lines() do
		line = line:match("^%s*(.-)%s*$")

		if line ~= "" then
			files[#files + 1] = line
		end
	end

	handle:close()

	return files
end

ImguiCaptureWeaponSkins._patch_first_matching_file = function (self, files, anchor_pattern, boundary_pattern, new_icon)
	for _, path in ipairs(files) do
		local file = io.open(path, "r")

		if file then
			local content = file:read("*a")

			file:close()

			if content:find(anchor_pattern, 1, true) then
				local new_content, error_message = patch_inventory_icon(content, anchor_pattern, boundary_pattern, new_icon)

				if not new_content then
					print("Skipping icon update (" .. anchor_pattern .. ") in " .. path .. ": " .. tostring(error_message))
				elseif new_content ~= content then
					local out = io.open(path, "w")

					if out then
						out:write(new_content)
						out:close()
						print("Updated inventory_icon (" .. anchor_pattern .. ") in " .. path)
					else
						print("Could not open " .. path .. " for writing icon update")
					end
				end

				return true
			end
		end
	end

	return false
end

ImguiCaptureWeaponSkins._update_item_icon = function (self, files, name)
	local new_icon = OUTPUT_NAME_PREFIX .. name

	self:_patch_first_matching_file(files, "name = \"" .. name .. "\",", "\n\tname = \"", new_icon)
	self:_patch_first_matching_file(files, "ItemMasterList." .. name .. " = {", "\nItemMasterList.", new_icon)
end

ImguiCaptureWeaponSkins._update_all_item_icons = function (self)
	if #self._captured_names == 0 then
		return
	end

	local files = self:_list_icon_source_files()

	if #files == 0 then
		print("No weapon_skins/item_master_list source files found for icon update")

		return
	end

	for _, name in ipairs(self._captured_names) do
		local ok, result = pcall(function ()
			self:_update_item_icon(files, name)
		end)

		if not ok then
			print("Error updating icon reference for " .. name .. ": " .. tostring(result))
		end
	end
end

ImguiCaptureWeaponSkins._update_slot = function (self, slot, dt)
	if slot.state == "idle" then
		local job = self:_next_job()

		if not job then
			slot.state = "done"

			return
		end

		slot.job = job

		if not slot.world then
			self:_open_slot_world(slot)
		end

		local ok, result = pcall(function ()
			self:_spawn_job(slot, slot.job.data)
		end)

		if not ok then
			print("Error spawning job: " .. tostring(result))
			self:_destroy_spawned(slot)

			slot.state = "idle"

			return
		end

		slot.frame_counter = 0
		slot.state = "wait"
	elseif slot.state == "wait" then
		slot.frame_counter = slot.frame_counter + 1

		if slot.frame_counter >= FRAMES_BETWEEN_SPAWN_AND_CAPTURE then
			if self._temporal_average_enabled then
				slot.temporal_frame_index = 0
				slot.temporal_elapsed = 0
				slot.state = "temporal_capture"
			else
				local ok, result = pcall(function ()
					self:_capture(slot, slot.job.name)
				end)

				if not ok then
					print("Error capturing weapon skin: " .. tostring(result))
				end

				self:_finish_job(slot)
			end
		end
	elseif slot.state == "temporal_capture" then
		local suffix = string.format(TEMPORAL_FRAME_SUFFIX_FORMAT, slot.temporal_frame_index)
		local ok, result = pcall(function ()
			self:_capture(slot, slot.job.name, suffix)
		end)

		if not ok then
			print("Error capturing weapon skin temporal frame: " .. tostring(result))
		end

		slot.temporal_frame_index = slot.temporal_frame_index + 1
		slot.temporal_elapsed = slot.temporal_elapsed + dt

		if slot.temporal_elapsed >= self._temporal_average_duration then
			print("done ", slot.temporal_elapsed, " ", dt)
			self:_finish_job(slot)
		end
	end
end

ImguiCaptureWeaponSkins.start = function (self)
	if self._state ~= "idle" then
		return
	end

	if #parse_name_filters(self._name_filter) == 0 and not self._use_iternal_item_list then
		self._status_text = "Enter exact names before capturing (comma-separated)"

		return
	end

	self._frame = 0

	Application.set_autoload_enabled(true)

	self._jobs = self:_collect_jobs()

	if #self._jobs == 0 then
		self._status_text = "No weapons/skins with display units found"

		return
	end

	if not self:_ensure_output_dir() then
		self._status_text = "Application.source_directory() is nil. Not running from Toolcenter?"

		return
	end

	self._next_job_index = 0
	self._captured = 0
	self._captured_names = {}
	self._slots = {}

	local columns, rows = self:_capture_grid()
	local fit_on_screen = math.floor(columns * rows / 2)

	self._target_slots = math.min(#self._jobs, fit_on_screen)
	self._state = "running"
	self._clear_world = Managers.world:create_world("weapon_skin_capture_world", GameSettingsDevelopment.default_environment, nil, 5, Application.DISABLE_PHYSICS, Application.DISABLE_APEX_CLOTH)

	local viewport_name = "weapon_skin_capture_viewport"

	ScriptWorld.create_viewport(self._clear_world, viewport_name, "offscreen_clear", 1, nil, nil, false, false, {
		0,
		0,
		1,
		1,
	})
end

ImguiCaptureWeaponSkins.stop = function (self)
	for i = 1, #self._slots do
		self:_destroy_slot(self._slots[i])
	end

	self._slots = {}
	self._state = "idle"
	self._jobs = {}
	self._next_job_index = 0
	self._status_text = "Stopped"

	Managers.world:destroy_world(self._clear_world)
end

ImguiCaptureWeaponSkins.update = function (self, t, dt)
	if self._state ~= "running" then
		return
	end

	self._frame = self._frame + 1

	if #self._slots < self._target_slots then
		local new_slot = self:_create_slot(#self._slots + 1)

		self._slots[#self._slots + 1] = new_slot

		return
	end

	local all_done = true

	for i = 1, #self._slots do
		local slot = self._slots[i]

		if slot.state ~= "done" then
			all_done = false

			self:_update_slot(slot, dt)
		end
	end

	if all_done then
		for i = 1, #self._slots do
			self:_destroy_slot(self._slots[i])
		end

		self._slots = {}
		self._state = "idle"

		Managers.world:destroy_world(self._clear_world)

		self._status_text = self._run_post_process_enabled and string.format("Captured %d items. Running post-process...", self._captured) or string.format("Captured %d items. Converting to PNG...", self._captured)

		local post_process_ok = self:_run_post_process()

		if post_process_ok and not self._skip_item_update then
			self:_update_all_item_icons()
		end

		self._status_text = post_process_ok and string.format("Done. Captured %d items.", self._captured) or string.format("Captured %d items, but post-process failed. See log.", self._captured)
	else
		self._status_text = string.format("Captured %d/%d across %d viewports", self._captured, #self._jobs, #self._slots)
	end
end

ImguiCaptureWeaponSkins.draw = function (self)
	local do_close = Imgui.begin_window("Capture Weapon Skins")

	Imgui.set_window_size(600, 700)
	Imgui.text("Output directory (relative to source_dir):")

	local confirmed

	self._rel_output_dir, confirmed = Imgui.input_text("", self._rel_output_dir)

	if confirmed or not self._output_dir then
		self._output_dir = Application.source_directory() .. "/" .. self._rel_output_dir
	end

	local running = self._state ~= "idle"

	if not running then
		self._name_filter = Imgui.input_text("Exact names (comma-separated)", self._name_filter)

		if Imgui.button("Capture all weapons & skins") then
			self:start()
		end
	elseif Imgui.button("Stop") then
		self:stop()
	end

	Imgui.text(self._status_text)
	Imgui.separator()

	self._show_settings = Imgui.checkbox("Show advanced settings", self._show_settings)

	if self._show_settings then
		Imgui.indent()

		self._use_iternal_item_list = Imgui.checkbox("[Debug] Use internal item list instead of names in UI", self._use_iternal_item_list)
		self._skip_item_update = Imgui.checkbox("[Debug] Skip item update", self._skip_item_update)
		self._spawn_particles = Imgui.checkbox("[Debug] Spawn particles when generating icon", self._spawn_particles)

		Imgui.text("Post-process (drop shadow, outline, rune glow):")

		self._save_before_after = Imgui.checkbox("[Debug] Also save <name>_before.png (raw capture)", self._save_before_after)
		self._keep_emissive_capture = Imgui.checkbox("[Debug] Keep emissive capture", self._keep_emissive_capture)
		self._run_post_process_enabled = Imgui.checkbox("Run post-process after capture", self._run_post_process_enabled)

		if self._run_post_process_enabled then
			Imgui.indent()
			Imgui.text("Temporal averaging (smooths moving effects, e.g. spinning runes):")

			self._temporal_average_enabled = Imgui.checkbox("Average color over multiple frames", self._temporal_average_enabled)

			if self._temporal_average_enabled then
				self._temporal_average_duration = Imgui.slider_float("Duration (seconds)", self._temporal_average_duration, 0.1, 5)
			end

			Imgui.separator()
			Imgui.text("Downscale (runs first, everything else applies after):")

			self._downscale_enabled = Imgui.checkbox("Resize output", self._downscale_enabled)

			if self._downscale_enabled then
				self._downscale_width = math.floor(Imgui.slider_int("Output width (px)", self._downscale_width, 8, CAPTURE_RESOLUTION[1]))
				self._downscale_height = math.floor(Imgui.slider_int("Output height (px)", self._downscale_height, 8, CAPTURE_RESOLUTION[2]))
				self._downscale_algorithm_index = Imgui.combo("Algorithm", self._downscale_algorithm_index, DOWNSCALE_ALGORITHM_NAMES)

				if DOWNSCALE_ALGORITHM_VALUES[self._downscale_algorithm_index] == "bicubic_sharper" then
					self._sharpen_radius = Imgui.slider_float("Sharpen radius (px)", self._sharpen_radius, 0.1, 5)
					self._sharpen_amount = math.floor(Imgui.slider_int("Sharpen amount (%)", self._sharpen_amount, 0, 500))
					self._sharpen_threshold = math.floor(Imgui.slider_int("Sharpen threshold", self._sharpen_threshold, 0, 255))
				end
			end

			Imgui.separator()
			Imgui.text("Outline:")

			self._outline_enabled = Imgui.checkbox("Enable outline", self._outline_enabled)

			if self._outline_enabled then
				self._outline_width = math.floor(Imgui.slider_int("Outline width (px)", self._outline_width, 0, 10))

				local r, g, b = Imgui.color_edit_4("Outline color", self._outline_color[1] / 255, self._outline_color[2] / 255, self._outline_color[3] / 255, 1)

				self._outline_color = {
					math.floor(r * 255 + 0.5),
					math.floor(g * 255 + 0.5),
					math.floor(b * 255 + 0.5),
				}
			end

			Imgui.separator()
			Imgui.text("Drop shadow:")

			self._shadow_enabled = Imgui.checkbox("Enable drop shadow", self._shadow_enabled)

			if self._shadow_enabled then
				self._shadow_blur = Imgui.slider_int("Shadow blur (px)", self._shadow_blur, 0, 20)
				self._shadow_spread = math.floor(Imgui.slider_int("Shadow spread (px)", self._shadow_spread, 0, 20))
				self._shadow_offset_x = math.floor(Imgui.slider_int("Shadow offset X (px)", self._shadow_offset_x, -20, 20))
				self._shadow_offset_y = math.floor(Imgui.slider_int("Shadow offset Y (px)", self._shadow_offset_y, -20, 20))
				self._shadow_opacity = Imgui.slider_float("Shadow opacity", self._shadow_opacity, 0, 1)

				local r, g, b = Imgui.color_edit_4("Shadow color", self._shadow_color[1] / 255, self._shadow_color[2] / 255, self._shadow_color[3] / 255, 1)

				self._shadow_color = {
					math.floor(r * 255 + 0.5),
					math.floor(g * 255 + 0.5),
					math.floor(b * 255 + 0.5),
				}
			end

			Imgui.separator()
			Imgui.text("Rune glow:")

			self._glow_enabled = Imgui.checkbox("Enable rune glow", self._glow_enabled)

			if self._glow_enabled then
				Imgui.text("  Sharp (the runes themselves):")

				self._glow_blur = Imgui.slider_float("Glow blur (px)", self._glow_blur, 0, 1)
				self._glow_intensity = Imgui.slider_float("Glow intensity", self._glow_intensity, 0, 20)

				Imgui.text("  Cloud (soft halo on top):")

				self._glow_cloud_blur = Imgui.slider_float("Glow cloud blur (px)", self._glow_cloud_blur, 0, 5)
				self._glow_cloud_spread = math.floor(Imgui.slider_int("Glow cloud spread (px)", self._glow_cloud_spread, 0, 10))
				self._glow_cloud_intensity = Imgui.slider_float("Glow cloud intensity", self._glow_cloud_intensity, 0, 2)
			end

			Imgui.unindent()
		end

		Imgui.unindent()
	end

	Imgui.separator()
	Imgui.text("HOW TO USE:")
	Imgui.text("1. Enter weapon skins you wish to generate icons for in the \"Name filter\" as\n   a list of comma separated strings.")
	Imgui.text("2. Press \"Capture all weapons & skins\" (This will take time and freeze the game\n   for a short duration)")
	Imgui.text("3. Remember to regenerate the atlas in the Texture Atlas Creator in Toolcenter!")
	Imgui.end_window()

	local settings_json = self:_serialize_settings()

	if settings_json ~= self._saved_settings_json then
		self:_save_settings(settings_json)

		self._saved_settings_json = settings_json
	end

	return do_close
end
