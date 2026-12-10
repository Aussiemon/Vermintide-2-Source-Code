-- chunkname: @scripts/settings/offline_backend_playfab/cloud_script/cloud_scripts.lua

require("foundation/scripts/util/misc_util")
require("foundation/scripts/util/table")
require("foundation/scripts/util/math")
require("foundation/scripts/util/string")

local TYPES_LOOKUP, parseUserData, parseTitleData, parse_data_value = unpack(require("scripts/settings/offline_backend_playfab/cloud_script/utils/data_parser"))
local allowed = IS_CONSOLE or GameSettingsDevelopment.use_offline_backend

assert(allowed, "Offline backend is not compatible")

local server
local handlers = {}
local currentPlayerId = ""
local Date = {
	now = function ()
		return os.time() * 1000
	end,
}
local JSON = {
	parse = cjson.decode,
	stringify = cjson.encode,
}
local stringformat = string.format
local log = {
	error = function (message, ...)
		printf("[OfflineBackend] [ERROR] %s", stringformat(message, ...))
	end,
}
local platform

if IS_XB1 then
	platform = "xboxlive"
elseif IS_PS4 then
	platform = "psn"
elseif IS_WINDOWS then
	platform = "steam"
else
	error("unknown platform!")
end

local UNLOCKED_COSMETICS_LOOKUP = {
	frame = true,
	hat = true,
	skin = true,
}
local EVENT_NAMES = {
	CAREER_MAGIC_LEVEL_UPGRADED = "career_magic_level_upgraded",
	COLLECT_ANALYTICS = "collect_analytics",
	COLLECT_ANALYTICS_ACHIEVEMENTS = "collect_analytics_achievements",
	CORRUPT_CHARACTERS_DATA = "corrupt_characters_data",
	CRAFTING_DOWNGRADE_DUST = "crafting_downgrade_results",
	CRAFTING_SALVAGE_RESULTS = "crafting_salvage_results",
	CRAFT_ITEM_OF_RANDOM_TYPE_RESULTS = "craft_item_of_random_type_results",
	CRAFT_SPECIFIC_ITEM_RESULTS = "craft_specific_item_results",
	CRAFT_UPGRADE_RARITY_RESULTS = "craft_upgrade_rarity_results",
	DELETE_MARKED_DEEDS = "delete_marked_deeds",
	DEUS_PLAYER_SETUP_CREATED = "deus_player_setup_created",
	DEUS_RUN_STARTED = "deus_run_started",
	DLC_LOGIC_EXECUTED = "dlc_logic_executed",
	DLC_OWNERSHIP_UPDATED = "dlc_ownership_updated",
	EAC_VALIDATION_FAILED = "eac_validation_failed",
	EVENT_BODY_TOO_LARGE = "event_body_too_large",
	EXPECTED_COSMETIC_REWARD = "expected_cosmetic_reward",
	EXTERNAL_REQUEST_ERROR = "external_request_error",
	FIX_CAREER_DATA = "fix_career_data",
	FIX_XP_POOL_ISSUE = "fix_xp_pool_issue",
	GENERATE_ACHIEVEMENT_REWARDS_RESULTS = "generate_achievement_rewards_results",
	GENERATE_CONSOLE_DLC_REWARDS = "generate_console_dlc_rewards",
	GENERATE_CONSOLE_DLC_REWARDS_ERROR = "generate_console_dlc_rewards_error",
	GENERATE_END_OF_LEVEL_LOOT = "generate_end_of_level_loot",
	GENERATE_LOOT_CHEST_REWARDS_RESULTS = "generate_loot_chest_rewards_results",
	GENERATE_QUEST_REWARDS_RESULTS = "generate_quest_rewards_results",
	GET_OWNED_STEAM_APPS_FAILED = "get_owned_steam_apps_failed",
	INITIAL_ACCOUNT_SETUP = "initial_account_setup",
	INITIAL_INVENTORY_SETUP = "initial_inventory_setup",
	LEADERBOARD_BLACKLISTED = "leaderboard_blacklisted",
	LIVE_EVENTS_UPDATED = "live_events_updated",
	MAGIC_ITEM_BOUGHT = "magic_item_bought",
	MAGIC_ITEM_LEVEL_UPGRADED = "magic_item_level_upgraded",
	MIGRATE_CHARACTERS = "migrate_characters",
	MIGRATE_COSMETICS = "migrate_cosmetics",
	NEGATIVE_CURRENCY_REPORT = "negative_currency_report",
	PLAYER_CHEATED = "player_cheated",
	PLAYER_COSMETIC_ITEMS_ADDED = "player_cosmetic_items_added",
	PLAYER_COSMETIC_ITEMS_REMOVED = "player_cosmetic_items_removed",
	PLAYER_DATA_STATISTICS_CHANGED = "player_data_statistics_changed",
	PLAYER_EXIT_GAME = "player_exit_game",
	PLAYER_INVENTORY_DATA_FIXED = "player_inventory_data_fixed",
	PLAYER_START_GAME = "player_start_game",
	PLAYER_WEAPON_POSES_ITEMS_ADDED = "player_weapon_poses_items_added",
	PLAYER_WEAPON_SKIN_ITEMS_ADDED = "player_weapon_skin_items_added",
	PLAYER_WEAPON_SKIN_ITEMS_REMOVED = "player_weapon_skin_items_removed",
	PLAYFAB_ERROR = "playfab_error",
	POTENTIAL_CHEAT = "potential_cheat",
	REMOVE_DUPLICATE_COSMETICS = "remove_duplicate_cosmetics",
	REPORT_TIMER = "report_timer",
	RETRIABLE_ERROR = "retriable_error",
	SIGN_IN_REWARDS = "sign_in_rewards",
	SUBMIT_TRACKER_STATISTIC = "submit_tracker_statistic",
	SWALLOWED_ERROR = "swallowed_error",
	TWITCH_ACCESS_TOKEN_FAILED = "twitch_access_token_failed",
	UNSUPPORTED_VERSION_NUMBER = "unsupported_version_number",
	VERIFY_ACCOUNT_DATA = "verify_account_data",
	VERIFY_DEFAULT_LOADOUTS = "verify_default_loadouts",
	WEAVES_ESSENCE_COLLECTED_CALCULATED = "weaves_essence_collected_calculated",
	WEAVES_PLAYER_SETUP_CREATED = "weaves_player_setup_created",
	WEAVES_PLAYER_SETUP_FAILED = "weaves_player_setup_failed",
	WEAVE_FORGE_UPGRADED = "weave_forge_upgraded",
	XP_POOLS_CREATED = "xp_pools_created",
}
local HERO_NAMES = {
	"dwarf_ranger",
	"wood_elf",
	"empire_soldier",
	"bright_wizard",
	"witch_hunter",
}
local CAREER_NAMES = {
	"dr_ironbreaker",
	"dr_slayer",
	"dr_ranger",
	"dr_engineer",
	"we_waywatcher",
	"we_shade",
	"we_maidenguard",
	"we_thornsister",
	"es_mercenary",
	"es_huntsman",
	"es_knight",
	"es_questingknight",
	"bw_adept",
	"bw_scholar",
	"bw_unchained",
	"bw_necromancer",
	"wh_bountyhunter",
	"wh_zealot",
	"wh_captain",
	"wh_priest",
}
local CAREER_NAMES_BY_HERO = {
	dwarf_ranger = {
		"dr_ironbreaker",
		"dr_slayer",
		"dr_ranger",
		"dr_engineer",
	},
	wood_elf = {
		"we_waywatcher",
		"we_shade",
		"we_maidenguard",
		"we_thornsister",
	},
	empire_soldier = {
		"es_mercenary",
		"es_huntsman",
		"es_knight",
		"es_questingknight",
	},
	bright_wizard = {
		"bw_adept",
		"bw_scholar",
		"bw_unchained",
		"bw_necromancer",
	},
	witch_hunter = {
		"wh_bountyhunter",
		"wh_zealot",
		"wh_captain",
		"wh_priest",
	},
}
local NUM_BASE_EXPERIENCE_LEVELS = 35
local LEVEL_USED_FOR_POOL_LEVELS = 30
local DAY_LENGTH = 86400000
local VERSUS_CURRENCY_CAP = 999
local NUM_STAT_BUCKETS = 10
local STAT_BUCKETS = {}

for i = 1, NUM_STAT_BUCKETS do
	STAT_BUCKETS[i] = "stats_bucket_" .. i - 1
end

function get_platform()
	return platform
end

function set_union(setA, setB)
	local _union = table.clone(setA)

	for elem, _ in pairs(setB) do
		_union[elem] = true
	end

	return _union
end

function set_intersection(setA, setB)
	local _intersection = {}

	for elem, _ in pairs(setB) do
		if setA[elem] then
			_intersection[elem] = true
		end
	end

	return _intersection
end

function set_difference(setA, setB)
	local _difference = {}

	for elem, _ in pairs(setB) do
		if not setA[elem] then
			_difference[elem] = true
		end
	end

	return _difference
end

handlers.initialAccountSetUp = function (args)
	local request_data = {
		Keys = {
			"character_starting_data",
			"player_starting_data",
		},
	}
	local title_data_response = server.GetTitleInternalData(request_data)
	local player_starting_data = title_data_response.Data.player_starting_data
	local character_starting_data = title_data_response.Data.character_starting_data
	local internal_data = player_starting_data.internal

	for key, value in pairs(internal_data) do
		if type(value) == "table" then
			internal_data[key] = JSON.stringify(value)
		end
	end

	server.UpdateUserInternalData({
		PlayFabId = currentPlayerId,
		Data = internal_data,
	})

	local read_only_data = player_starting_data.read_only

	for key, value in pairs(read_only_data) do
		if type(value) == "table" then
			read_only_data[key] = JSON.stringify(value)
		end
	end

	read_only_data.characters_data = JSON.stringify(character_starting_data)

	server.UpdateUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Data = read_only_data,
	})
	write_player_event(currentPlayerId, EVENT_NAMES.INITIAL_ACCOUNT_SETUP, {
		success = true,
	})

	return {
		success = true,
		read_only_data = read_only_data,
		character_starting_data = character_starting_data,
	}
end

handlers.initialInventorySetup = function (args, context)
	local title_data_response = server.GetTitleInternalData({
		Keys = {
			"starting_inventory_items",
		},
	})
	local start_items = title_data_response.Data.starting_inventory_items
	local existing_items = get_inventory_items(currentPlayerId)
	local items_to_grant = {}
	local num_items_to_grant = 0

	for _, item_data in ipairs(start_items) do
		local item_name = item_data.name or item_data.itemId
		local exists = false

		for _, item in pairs(existing_items) do
			if item.ItemId == item_name then
				exists = true

				break
			end
		end

		if not exists then
			local item_to_grant = {
				PlayFabId = currentPlayerId,
				ItemId = item_name,
			}

			if item_data.custom_data then
				item_to_grant.Data = item_data.custom_data
			end

			items_to_grant[#items_to_grant + 1] = item_to_grant
			num_items_to_grant = num_items_to_grant + 1
		end
	end

	local num_items_granted = 0

	if #items_to_grant > 0 then
		local result = server.GrantItemsToUsers({
			ItemGrants = items_to_grant,
		})

		num_items_granted = #result.ItemGrantResults
	end

	local setup_done = num_items_granted == #items_to_grant

	if setup_done then
		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = {
				initial_inventory_setup = true,
			},
		})
	end

	return {
		new_start_index = 0,
		done = setup_done,
	}
end

handlers.additionalAccountDataSetUp = function (args)
	return {
		new_user_read_only_data = {},
	}
end

handlers.verifyAccountData = function (args)
	local title_data_response = server.GetTitleInternalData({
		Keys = {
			"character_starting_data",
			"player_starting_data",
		},
	})
	local title_data = title_data_response.Data
	local character_starting_data = parse_data_value(title_data, "character_starting_data", TYPES_LOOKUP.JSON)
	local player_starting_data = parse_data_value(title_data, "player_starting_data", TYPES_LOOKUP.JSON)
	local player_read_only_starting_data = player_starting_data.read_only
	local experience_keys = {
		"dwarf_ranger_experience",
		"wood_elf_experience",
		"empire_soldier_experience",
		"bright_wizard_experience",
		"witch_hunter_experience",
	}
	local experience_pool_keys = {
		"dwarf_ranger_experience_pool",
		"wood_elf_experience_pool",
		"empire_soldier_experience_pool",
		"bright_wizard_experience_pool",
		"witch_hunter_experience_pool",
	}
	local user_read_only_data_keys = {
		"characters_data",
	}

	table.append(user_read_only_data_keys, experience_keys)
	table.append(user_read_only_data_keys, experience_pool_keys)

	local user_read_only_data_response = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = user_read_only_data_keys,
	})
	local user_read_only_data = user_read_only_data_response.Data
	local characters_data = parse_data_value(user_read_only_data, "characters_data", TYPES_LOOKUP.JSON)
	local check_characters_data = true

	if not characters_data then
		local charactersResponse = server.GetAllUsersCharacters({
			PlayFabId = currentPlayerId,
		})
		local characters = charactersResponse.Characters

		if not characters or #characters == 0 then
			characters_data = {}
		else
			check_characters_data = false
		end
	end

	local new_user_read_only_data = {}

	if check_characters_data then
		local fixed = false

		for profile_name, starting_profile_data in pairs(character_starting_data) do
			local existing_profile_data = characters_data[profile_name]

			if not existing_profile_data then
				characters_data[profile_name] = starting_profile_data
				fixed = true
			else
				local careers_starting_data = starting_profile_data.careers
				local existing_careers = existing_profile_data.careers or {}
				local careers_by_hero = CAREER_NAMES_BY_HERO[profile_name]

				for i = 1, #careers_by_hero do
					local career_name = careers_by_hero[i]

					if not existing_careers[career_name] then
						local base_career_starting_data = careers_starting_data[career_name]

						if base_career_starting_data then
							existing_careers[career_name] = base_career_starting_data
							fixed = true
						end
					end
				end

				existing_profile_data.careers = existing_careers

				if existing_profile_data.career == nil then
					existing_profile_data.career = starting_profile_data.career
					fixed = true
				end
			end
		end

		if fixed then
			new_user_read_only_data.characters_data = JSON.stringify(characters_data)
		end
	end

	for i = 1, #experience_keys do
		local experience_key = experience_keys[i]
		local existing_experience_field = parse_data_value(user_read_only_data, experience_key, TYPES_LOOKUP.NUMBER)

		if existing_experience_field == nil then
			new_user_read_only_data[experience_key] = player_read_only_starting_data[experience_key]
		end
	end

	for i = 1, #experience_pool_keys do
		local experience_pool_key = experience_pool_keys[i]
		local existing_experience_pool_field = parse_data_value(user_read_only_data, experience_pool_key, TYPES_LOOKUP.NUMBER)

		if existing_experience_pool_field == nil then
			new_user_read_only_data[experience_pool_key] = 0
		end
	end

	if not table.is_empty(new_user_read_only_data) then
		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = new_user_read_only_data,
		})
		write_player_event(currentPlayerId, EVENT_NAMES.VERIFY_ACCOUNT_DATA, {
			success = true,
			new_user_read_only_data = new_user_read_only_data,
			old_user_read_only_data = user_read_only_data,
		})
	end

	return {
		success = true,
	}
end

handlers.getReadOnlyData = function (args)
	local title_data_result = server.GetTitleInternalData({
		Keys = {
			"achievement_reward_data",
			"weaves_progression_settings",
			"power_level_data",
			"rarity_tables",
		},
	})
	local achievement_reward_data = JSON.stringify(title_data_result.Data.achievement_reward_data)
	local weaves_progression_settings = JSON.stringify(title_data_result.Data.weaves_progression_settings)
	local power_level_data = JSON.stringify(title_data_result.Data.power_level_data)
	local rarity_tables = JSON.stringify(title_data_result.Data.rarity_tables)

	return {
		achievement_rewards = achievement_reward_data,
		weaves_progression_settings = weaves_progression_settings,
		power_level_data = power_level_data,
		rarity_tables = rarity_tables,
	}
end

handlers.getLiveEvents = function (args)
	return {}
end

handlers.getTwitchAccessToken = function (args)
	return {}
end

handlers.migrateCosmetics = function (args)
	local inventory_items = get_inventory_items(currentPlayerId)
	local catalog_items_lookup = server.GetCatalogItemsLookup()
	local info = {}
	local print_exception = false
	local user_read_only_data_response = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = {
			"characters_data",
			"unlocked_cosmetics",
			"claimed_console_dlc_rewards",
		},
	})
	local characters_data = parse_data_value(user_read_only_data_response.Data, "characters_data", TYPES_LOOKUP.JSON)
	local unlocked_cosmetics = parse_data_value(user_read_only_data_response.Data, "unlocked_cosmetics", TYPES_LOOKUP.JSON) or {
		hat = {},
		frame = {},
		skin = {},
	}

	if not characters_data then
		info[#info + 1] = "Missing characters_data"
		print_exception = true
	end

	local claimed_console_dlc_rewards = parse_data_value(user_read_only_data_response.Data, "claimed_console_dlc_rewards", TYPES_LOOKUP.JSON)
	local items_to_revoke = {}

	for i = 1, #inventory_items do
		local inventory_item = inventory_items[i]
		local item_id = inventory_item.ItemId
		local catalog_item = catalog_items_lookup[item_id]

		if catalog_item then
			local custom_data = catalog_item.CustomData
			local slot_type = custom_data.slot_type

			if UNLOCKED_COSMETICS_LOOKUP[slot_type] then
				if not table.contains(unlocked_cosmetics[slot_type], item_id) then
					unlocked_cosmetics[slot_type][#unlocked_cosmetics[slot_type] + 1] = item_id
				end

				items_to_revoke[#items_to_revoke + 1] = {
					ItemInstanceId = inventory_item.ItemInstanceId,
					PlayFabId = currentPlayerId,
				}
			end
		else
			info[#info + 1] = string.format("Failed to find catalog data for item %q", item_id)
			print_exception = true
		end
	end

	if characters_data then
		local cosmetic_slots = {
			"slot_hat",
			"slot_skin",
			"slot_frame",
		}

		for _, character_data in pairs(characters_data) do
			for _, career_data in pairs(character_data.careers) do
				for i = 1, #cosmetic_slots do
					local slot = cosmetic_slots[i]
					local backend_id = career_data[slot]
					local _, item = table.find_by_key(inventory_items, "ItemInstanceId", backend_id)

					if item then
						career_data[slot] = item.ItemId
					end
				end
			end
		end
	end

	local claimed_console_rewards_changed = false

	if claimed_console_dlc_rewards then
		for dlc, backend_ids in pairs(claimed_console_dlc_rewards) do
			for i = 1, #backend_ids do
				local id = backend_ids[i]
				local _, item = table.find_by_key(inventory_items, "ItemInstanceId", id)

				if item then
					local catalog_item = catalog_items_lookup[item.ItemId]

					if UNLOCKED_COSMETICS_LOOKUP[catalog_item.CustomData.item_type] then
						claimed_console_dlc_rewards[dlc][i] = item.ItemId
						claimed_console_rewards_changed = true
					end
				end
			end
		end
	end

	local stringified_unlocked_cosmetics = JSON.stringify(unlocked_cosmetics)
	local stringified_characters_data = characters_data and JSON.stringify(characters_data)

	if #items_to_revoke > 0 or claimed_console_rewards_changed then
		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = {
				unlocked_cosmetics = stringified_unlocked_cosmetics,
				characters_data = stringified_characters_data,
				claimed_console_dlc_rewards = claimed_console_dlc_rewards and JSON.stringify(claimed_console_dlc_rewards),
			},
		})

		info[#info + 1] = stringified_characters_data
		info[#info + 1] = unlocked_cosmetics and JSON.stringify(unlocked_cosmetics)

		server.RevokeInventoryItems({
			Items = items_to_revoke,
		})
	end

	write_player_event(currentPlayerId, EVENT_NAMES.MIGRATE_COSMETICS, {
		success = true,
		info = info,
	})

	if print_exception then
		Crashify.print_exception("OfflineBackend", "Issues found when migratingCosmetics")
	end

	return {
		success = true,
		unlocked_cosmetics = stringified_unlocked_cosmetics,
		characters_data = stringified_characters_data,
	}
end

handlers.updateDLCOwnership = function (args)
	local title_data_result = server.GetTitleInternalData({
		Keys = {
			"dlc_data",
		},
	})
	local title_data_result_data = title_data_result.Data
	local platform = get_platform()
	local dlc_data = parse_data_value(title_data_result_data, "dlc_data", TYPES_LOOKUP.JSON)
	local platform_dlc_data = dlc_data[platform]
	local installed_dlcs = JSON.parse(args.installed_dlcs or args.unlocked_dlcs)
	local request = {
		PlayFabId = currentPlayerId,
		Keys = {
			"owned_dlcs",
			"unlocked_keep_decorations",
			"unlocked_weapon_skins",
			"unlocked_cosmetics",
		},
	}
	local user_read_only_result = server.GetUserReadOnlyData(request)
	local user_read_only_result_data = user_read_only_result.Data
	local currently_owned_dlcs = parse_data_value(user_read_only_result_data, "owned_dlcs", TYPES_LOOKUP.JSON) or {}
	local owned_dlcs = {}
	local new_dlcs = {}

	for _, dlc_name in pairs(installed_dlcs) do
		owned_dlcs[#owned_dlcs + 1] = dlc_name
	end

	local currently_owned_dlcs_set = table.set(currently_owned_dlcs)
	local owned_dlcs_set = table.set(owned_dlcs)
	local removed_dlcs_set = set_difference(owned_dlcs_set, currently_owned_dlcs_set)
	local removed_dlcs = table.keys(removed_dlcs_set)
	local unlocked_keep_decorations = parse_data_value(user_read_only_result_data, "unlocked_keep_decorations", TYPES_LOOKUP.JSON) or {}
	local unlocked_weapon_skins, unlocked_cosmetics

	if #removed_dlcs > 0 then
		local currency_changes = {}
		local item_consumes = {}
		local item_lists = get_inventory_and_catalog_items(currentPlayerId)
		local inventory_items = item_lists[1]
		local catalog_items = item_lists[2]

		unlocked_weapon_skins = parse_data_value(user_read_only_result_data, "unlocked_weapon_skins", TYPES_LOOKUP.JSON) or {}
		unlocked_cosmetics = parse_data_value(user_read_only_result_data, "unlocked_cosmetics", TYPES_LOOKUP.JSON) or {
			hat = {},
			frame = {},
			skin = {},
		}

		for i = 1, #removed_dlcs do
			local dlc_name = removed_dlcs[i]
			local dlc_data_for_platform = platform_dlc_data[dlc_name]
			local dlc_item_grants = dlc_data_for_platform and dlc_data_for_platform.item_grants
			local skip_check = false

			if platform ~= "steam" and dlc_name == "vt2" then
				skip_check = true
			end

			if dlc_item_grants ~= nil and not skip_check then
				for j = 1, #dlc_item_grants do
					local item_grant = dlc_item_grants[j]
					local item_id = item_grant.ItemId
					local item_type = item_grant.ItemType

					if item_type == "keep_decoration_painting" then
						table.array_remove_if(unlocked_keep_decorations, function (value)
							return value == item_id
						end)
					elseif UNLOCKED_COSMETICS_LOOKUP[item_type] then
						local index = table.index_of(unlocked_cosmetics[item_type], item_id)

						if index then
							table.swap_delete(unlocked_cosmetics[item_type], index)
						end
					elseif item_type == "weapon_skin" then
						local index = table.index_of(unlocked_weapon_skins, item_id)

						if index then
							table.swap_delete(unlocked_weapon_skins, index)
						end
					elseif has_inventory_item(inventory_items, item_id) then
						local item = get_inventory_item_from_item_id(inventory_items, item_id)
						local instance_id = item.ItemInstanceId
						local amount = item.RemainingUses

						server.ConsumeItem({
							PlayFabId = currentPlayerId,
							ItemInstanceId = instance_id,
							ConsumeCount = amount,
						})

						item_consumes[#item_consumes + 1] = instance_id

						local catalog_data = get_item_catalog_data(item_id, catalog_items) or {}
						local bundle_data = catalog_data.bundle

						if bundle_data ~= nil and bundle_data.BundledVirtualCurrencies then
							local bundled_currencies = bundle_data.BundledVirtualCurrencies

							for currency_name, value in pairs(bundled_currencies) do
								local change = value * -1

								currency_changes[currency_name] = currency_changes[currency_name] and currency_changes[currency_name] + change or change
							end
						end
					end
				end
			end
		end

		for currency_name, currency_change in pairs(currency_changes) do
			local amount = currency_change

			if amount > 0 then
				server.AddUserVirtualCurrency({
					PlayFabId = currentPlayerId,
					VirtualCurrency = currency_name,
					Amount = amount,
				})
			elseif amount < 0 then
				amount = amount * -1

				server.SubtractUserVirtualCurrency({
					PlayFabId = currentPlayerId,
					VirtualCurrency = currency_name,
					Amount = amount,
				})
			end
		end

		local event_name = EVENT_NAMES.DLC_OWNERSHIP_UPDATED
		local event_body = {
			currently_owned_dlcs = currently_owned_dlcs,
			owned_dlcs = owned_dlcs,
			currency_changes = currency_changes,
			item_consumes = item_consumes,
		}

		write_player_event(currentPlayerId, event_name, event_body)
	elseif #owned_dlcs > #currently_owned_dlcs then
		new_dlcs = table.filter_to_array(owned_dlcs, function (value)
			return not table.contains(currently_owned_dlcs, value)
		end)

		local event_name = EVENT_NAMES.DLC_OWNERSHIP_UPDATED
		local event_body = {
			currently_owned_dlcs = currently_owned_dlcs,
			owned_dlcs = owned_dlcs,
		}

		write_player_event(currentPlayerId, event_name, event_body)
	end

	local stringified_dlcs = JSON.stringify(owned_dlcs)
	local stringified_keep_decorations = unlocked_keep_decorations and JSON.stringify(unlocked_keep_decorations)
	local platform_dlc_data_keys = table.keys(platform_dlc_data)
	local removed_dlcs_keys = table.keys(removed_dlcs)
	local stringified_weapon_skins = unlocked_weapon_skins and JSON.stringify(unlocked_weapon_skins)
	local stringified_cosmetics = unlocked_cosmetics and JSON.stringify(unlocked_cosmetics)

	server.UpdateUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Data = {
			owned_dlcs = stringified_dlcs,
			active_dlcs = stringified_dlcs,
			unlocked_keep_decorations = stringified_keep_decorations,
			unlocked_cosmetics = stringified_cosmetics,
			unlocked_weapon_skins = stringified_weapon_skins,
		},
	})

	return {
		owned_dlcs = owned_dlcs,
		platform_dlcs = platform_dlc_data_keys,
		new_dlcs = new_dlcs,
		unlocked_keep_decorations = stringified_keep_decorations,
		excluded_dlcs = {},
		revoked_dlcs = removed_dlcs_keys,
		unlocked_cosmetics = stringified_cosmetics,
		unlocked_weapon_skins = stringified_weapon_skins,
	}
end

handlers.executeDLCLogic = function (args)
	local title_data_result = server.GetTitleInternalData({
		Keys = {
			"dlc_data",
		},
	})
	local title_data_result_data = title_data_result.Data
	local platform = get_platform()
	local dlc_data = parse_data_value(title_data_result_data, "dlc_data", TYPES_LOOKUP.JSON)
	local platform_dlc_data = dlc_data[platform]
	local user_read_only_data_result = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = {
			"active_dlcs",
			"unlocked_weapon_skins",
			"unlocked_keep_decorations",
			"unlocked_cosmetics",
		},
	})
	local user_read_only_data_result_data = user_read_only_data_result.Data
	local active_dlcs = parse_data_value(user_read_only_data_result_data, "active_dlcs", TYPES_LOOKUP.JSON) or {}
	local unlocked_weapon_skins = parse_data_value(user_read_only_data_result_data, "unlocked_weapon_skins", TYPES_LOOKUP.JSON) or {}
	local unlocked_keep_decorations = parse_data_value(user_read_only_data_result_data, "unlocked_keep_decorations", TYPES_LOOKUP.JSON) or {}
	local unlocked_cosmetics = parse_data_value(user_read_only_data_result_data, "unlocked_cosmetics", TYPES_LOOKUP.JSON) or {
		hat = {},
		frame = {},
		skin = {},
	}
	local item_grants = {}
	local item_grant_results = {}
	local item_lists = get_inventory_and_catalog_items(currentPlayerId)
	local inventory_items = item_lists[1]
	local new_cosmetics = {}
	local new_keep_decorations = {}

	for _, dlc_name in ipairs(active_dlcs) do
		local data = platform_dlc_data[dlc_name]

		if data then
			local dlc_item_grants = data.item_grants

			if dlc_item_grants then
				for j = 1, #dlc_item_grants do
					local item_grant = dlc_item_grants[j]
					local item_type = item_grant.ItemType
					local item_id = item_grant.ItemId

					if item_type == "keep_decoration_painting" then
						if not table.find(unlocked_keep_decorations, item_id) then
							unlocked_keep_decorations[#unlocked_keep_decorations + 1] = item_id
							item_grant_results[#item_grant_results + 1] = item_grant
							new_keep_decorations[#new_keep_decorations + 1] = item_id
						end
					elseif UNLOCKED_COSMETICS_LOOKUP[item_type] then
						if not table.contains(unlocked_cosmetics[item_type], item_id) then
							unlocked_cosmetics[item_type][#unlocked_cosmetics[item_type] + 1] = item_id
							new_cosmetics[#new_cosmetics + 1] = item_id
							item_grant_results[#item_grant_results + 1] = item_grant
						end
					else
						local required_custom_data = table.clone(item_grant.Data)

						required_custom_data.rewarded_from = nil

						if not has_inventory_item(inventory_items, item_id, required_custom_data) and not table.find(unlocked_weapon_skins, item_id) then
							item_grant.PlayFabId = currentPlayerId
							item_grants[#item_grants + 1] = item_grant
						end
					end
				end
			end
		end
	end

	if #item_grants > 0 then
		local request = {
			ItemGrants = item_grants,
		}
		local grant_items_result = server.GrantItemsToUsers(request)

		table.append(item_grant_results, grant_items_result.ItemGrantResults)
	end

	if #new_keep_decorations > 0 or #new_cosmetics > 0 then
		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = {
				unlocked_keep_decorations = JSON.stringify(unlocked_keep_decorations),
				unlocked_cosmetics = JSON.stringify(unlocked_cosmetics),
			},
		})
	end

	return {
		item_grant_results = item_grant_results,
		new_cosmetics = new_cosmetics,
		new_keep_decorations = new_keep_decorations,
	}
end

handlers.updateCharacterData = function (args)
	local mechanism = args.mechanism or ""
	local keys_to_remove = args.keys_to_remove
	local characters_data_key = "characters_data"

	if mechanism == "versus" then
		characters_data_key = "vs_characters_data"
	end

	local data = {}

	data[characters_data_key] = args.data

	local request = {
		PlayFabId = currentPlayerId,
		Data = data,
		KeysToRemove = keys_to_remove,
	}

	server.UpdateUserReadOnlyData(request)

	return {
		CommitId = args.commit_id,
		characters_data = args.data,
	}
end

function write_player_event(player_id, event_name, body)
	local request = {
		PlayFabId = player_id,
		EventName = event_name,
		Body = body,
	}

	server.WritePlayerEvent(request)
end

handlers.getPlayerData = function (args)
	assert(false, "Not implemented in offline mode")
end

handlers.get_all_users_characters = function (args)
	assert(false, "Not implemented in offline mode")
end

handlers.getUserInventory = function (args)
	assert(false, "Not implemented in offline mode")
end

handlers.get_character_readonly_data = function (args)
	assert(false, "Not implemented in offline mode")
end

local LootChestRewardsGenerator

LootChestRewardsGenerator = class()

LootChestRewardsGenerator.init = function (self)
	self.changes = {
		newCosmetics = {
			frame = {},
			hat = {},
			skin = {},
		},
		newWeaponSkins = {},
	}

	self:_fetchTitleData()
	self:_fetchUserReadOnlyData()
	self:_fetchUserInternalData()
	self:_fetchUserInventory()
end

LootChestRewardsGenerator._fetchTitleData = function (self)
	if self.titleData then
		return self.titleData
	end

	local titleInternalDataResponse = server.GetTitleInternalData({
		Keys = {
			"rarity_tables",
			"chest_contents",
			"power_level_data",
			"loot_tables",
			"weapon_skin_data",
			"property_tables",
			"trait_tables",
			"deed_data",
		},
	})
	local titleInternalData = titleInternalDataResponse.Data
	local rarityTables = parseTitleData(titleInternalData, "rarity_tables", TYPES_LOOKUP.JSON)
	local chestContents = parseTitleData(titleInternalData, "chest_contents", TYPES_LOOKUP.JSON)
	local powerLevelData = parseTitleData(titleInternalData, "power_level_data", TYPES_LOOKUP.JSON)
	local lootTables = parseTitleData(titleInternalData, "loot_tables", TYPES_LOOKUP.JSON)
	local weaponSkinData = parseTitleData(titleInternalData, "weapon_skin_data", TYPES_LOOKUP.JSON)
	local propertyTables = parseTitleData(titleInternalData, "property_tables", TYPES_LOOKUP.JSON)
	local traitTables = parseTitleData(titleInternalData, "trait_tables", TYPES_LOOKUP.JSON)
	local deedData = parseTitleData(titleInternalData, "deed_data", TYPES_LOOKUP.JSON)

	self.titleData = {
		rarityTables = rarityTables,
		chestContents = chestContents,
		powerLevelData = powerLevelData,
		lootTables = lootTables,
		weaponSkinData = weaponSkinData,
		propertyTables = propertyTables,
		traitTables = traitTables,
		deedData = deedData,
	}
end

LootChestRewardsGenerator._fetchUserReadOnlyData = function (self)
	if self.userReadOnlyData then
		return
	end

	local response = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = {
			"chest_inventory",
			"unlocked_cosmetics",
			"unlocked_weapon_skins",
			"active_dlcs",
			"reward_hero_level",
		},
	})
	local chestInventory = parseUserData(response.Data, "chest_inventory", TYPES_LOOKUP.JSON)
	local unlockedCosmetics = parseUserData(response.Data, "unlocked_cosmetics", TYPES_LOOKUP.JSON)
	local unlockedWeaponSkins = parseUserData(response.Data, "unlocked_weapon_skins", TYPES_LOOKUP.JSON)
	local activeDlcs = parseUserData(response.Data, "active_dlcs", TYPES_LOOKUP.JSON)
	local rewardHeroLevel = parseUserData(response.Data, "reward_hero_level", TYPES_LOOKUP.JSON)

	self.userReadOnlyData = {
		chestInventory = chestInventory,
		unlockedCosmetics = unlockedCosmetics,
		unlockedWeaponSkins = unlockedWeaponSkins,
		activeDlcs = activeDlcs,
		rewardHeroLevel = rewardHeroLevel,
	}
end

LootChestRewardsGenerator._fetchUserInternalData = function (self)
	if self.userInternalData then
		return
	end

	local response = server.GetUserInternalData({
		PlayFabId = currentPlayerId,
		Keys = {
			"best_melee_pl",
			"best_necklace_pl",
			"best_ranged_pl",
			"best_ring_pl",
			"best_trinket_pl",
		},
	})

	self.userInternalData = {
		bestPowerLevel = {
			melee = parseUserData(response.Data, "best_melee_pl", TYPES_LOOKUP.NUMBER),
			ranged = parseUserData(response.Data, "best_ranged_pl", TYPES_LOOKUP.NUMBER),
			ring = parseUserData(response.Data, "best_ring_pl", TYPES_LOOKUP.NUMBER),
			necklace = parseUserData(response.Data, "best_necklace_pl", TYPES_LOOKUP.NUMBER),
			trinket = parseUserData(response.Data, "best_trinket_pl", TYPES_LOOKUP.NUMBER),
		},
	}
end

LootChestRewardsGenerator._fetchUserInventory = function (self)
	if self.inventory then
		return
	end

	self.inventory = get_inventory_items()

	local inventoryLookup = {}

	for i = 1, #self.inventory do
		local item = self.inventory[i]

		inventoryLookup[item.ItemId] = true
	end

	self.inventoryLookup = inventoryLookup
end

LootChestRewardsGenerator._getNonDuplicateItem = function (self, itemWeights, itemGrants)
	local filteredItemWeights = {}

	for key, value in pairs(itemWeights) do
		if not has_inventory_item(self.inventory, key) and not table.find(itemGrants, function (x)
			return x.ItemId == key
		end) then
			filteredItemWeights[key] = value
		end
	end

	local cosmetics = {}

	for _, unlockedCosmetics in pairs(self.userReadOnlyData.unlockedCosmetics) do
		for i = 1, #unlockedCosmetics do
			cosmetics[#cosmetics + 1] = unlockedCosmetics[i]
		end
	end

	for key in pairs(filteredItemWeights) do
		if table.contains(cosmetics, key) then
			filteredItemWeights[key] = nil
		end
	end

	if next(filteredItemWeights) == nil then
		return
	end

	return get_weighted_result(filteredItemWeights)
end

do
	local _getHighestChestLevelScratch = {}

	LootChestRewardsGenerator._getHighestChestLevel = function (self, chestData)
		local highest_level = 0

		for key, amount in pairs(chestData) do
			if amount > 0 then
				local level = tonumber(string.split(key, "_", _getHighestChestLevelScratch)[2])

				if level and highest_level < level then
					highest_level = level
				end
			end
		end

		if highest_level > 0 then
			return highest_level, true
		end

		return self.userReadOnlyData.rewardHeroLevel, false
	end

	LootChestRewardsGenerator._calculatePowerLevel = function (self, chestLevel, rarity)
		local chestId = self.catalogItem.ItemId
		local chestTier = self.catalogItem.CustomData.chest_tier or 1
		local powerLevelData = self.titleData.powerLevelData
		local pivotDataName = powerLevelData.power_level_tables[chestId]

		fassert(pivotDataName, "Failed to get pivot name from '%s'", chestId)

		local pivotData = powerLevelData.pivots[pivotDataName]

		fassert(pivotData, "Failed to get pivot data from '%s'", pivotDataName)

		local min, max, absoluteMax = calculatePowerLevelRange(chestLevel, powerLevelData, pivotData)

		if rarity == "unique" then
			return math.round(math.min(max, absoluteMax))
		end

		min = math.min(min + (chestTier - 1) * powerLevelData.bonus_min_power_level_per_tier, max)

		return math.floor(math.min(absoluteMax, math.random() * (max - min + 1) + min))
	end

	LootChestRewardsGenerator._checkItemAvailability = function (self, itemName)
		local catalogItem = self.catalogItemsLookup[itemName]
		local customData = catalogItem.CustomData
		local slotType = customData.slot_type

		if slotType ~= "melee" and slotType ~= "ranged" then
			return true, false
		end

		local isDlcItem = customData.required_dlc ~= nil

		if isDlcItem and not table.contains(self.userReadOnlyData.activeDlcs, customData.required_dlc) then
			return false, isDlcItem
		end

		return self.inventoryLookup[itemName], isDlcItem
	end

	LootChestRewardsGenerator._generateEquipment = function (self, slotType, heroLootTable, chestLevel)
		local itemWeights = heroLootTable[slotType]
		local itemName, isDLCItem

		repeat
			local newItem = get_weighted_result(itemWeights)

			fassert("Failed to get itemName from weights for slot '%s'", slotType)

			local itemIsAvailable, dLCItem = self:_checkItemAvailability(newItem)

			if itemIsAvailable then
				itemName = newItem
				isDLCItem = dLCItem
			else
				heroLootTable[slotType][newItem] = nil
			end
		until itemName

		local catalogItem = self.catalogItemsLookup[itemName]
		local rarityTable = self.titleData.rarityTables[self.catalogItem.ItemId]
		local rarity = get_weighted_result(rarityTable)
		local powerLevel = self:_calculatePowerLevel(chestLevel, rarity)
		local customData = {
			rarity = rarity,
			power_level = powerLevel,
		}
		local properties = get_item_properties(catalogItem.CustomData, rarity, self.titleData.propertyTables, nil, false)

		if properties then
			customData.properties = properties
		end

		local traits = get_item_traits(catalogItem.CustomData, rarity, self.titleData.traitTables)

		if traits then
			customData.traits = traits
		end

		local weaponSkinData = self.titleData.weaponSkinData
		local skin

		if not isDLCItem then
			skin = get_item_skin(catalogItem.CustomData, rarity, weaponSkinData, self.userReadOnlyData.unlockedWeaponSkins)
		end

		if skin == nil and weaponSkinData.default_skins then
			skin = weaponSkinData.default_skins[itemName]
		end

		if skin then
			customData.skin = skin

			if not table.contains(self.userReadOnlyData.unlockedWeaponSkins, skin) then
				self.userReadOnlyData.unlockedWeaponSkins[#self.userReadOnlyData.unlockedWeaponSkins + 1] = skin
				self.changes.newWeaponSkins[#self.changes.newWeaponSkins + 1] = {
					reward = false,
					id = itemName,
				}
			end
		end

		return {
			PlayFabId = currentPlayerId,
			ItemId = itemName,
			Data = customData,
		}
	end

	LootChestRewardsGenerator._generateDeed = function (self)
		local deedKey = self.catalogItem.CustomData.deed_key

		fassert(deedKey, "Failed to get deed key from chest '%s'", self.catalogItem.ItemId)

		local deedWeights = self.titleData.deedData.deed_tables[deedKey]

		fassert(deedWeights, "Failed to get item weights for reward type 'deed' in chest '%s'", self.catalogItem.ItemId)

		local itemName = get_weighted_result(deedWeights)
		local catalogItem = self.catalogItemsLookup[itemName]
		local defaultLevels = self.titleData.deedData.default_levels
		local levelIndex = math.random(#defaultLevels)
		local difficulties = catalogItem.CustomData.difficulties
		local difficultyIndex = math.random(#difficulties)
		local customData = {
			rarity = "plentiful",
			difficulty = difficulties[difficultyIndex],
			level_key = defaultLevels[levelIndex],
		}

		return {
			PlayFabId = currentPlayerId,
			ItemId = itemName,
			Data = customData,
		}
	end

	LootChestRewardsGenerator._generateCraftingMaterial = function (self, slotType, heroLootTable)
		local itemWeights = heroLootTable[slotType]

		fassert(slotType, "Failed to get item weights for reward type 'deed' in chest '%s'", self.catalogItem.ItemId)

		local itemName = get_weighted_result(itemWeights)

		return {
			PlayFabId = currentPlayerId,
			ItemId = itemName,
			Data = {},
		}
	end

	LootChestRewardsGenerator._generateCosmetic = function (self, rewardType, heroLootTable, itemGrants, chestLevel)
		local itemWeights = heroLootTable[rewardType]

		fassert(itemWeights, "Failed to get item weights for reward type '${rewardType}' in chest '%s'", self.catalogItem.ItemId)

		local itemName = self:_getNonDuplicateItem(itemWeights, itemGrants)

		if not itemName then
			local newRewardType = get_weighted_result({
				melee = 1,
				necklace = 1,
				ranged = 1,
				ring = 1,
				trinket = 1,
			})

			return self:_generateEquipment(newRewardType, heroLootTable, chestLevel)
		end

		local catalogItem = self.catalogItemsLookup[itemName]
		local slotType = catalogItem.CustomData.slot_type

		self.userReadOnlyData.unlockedCosmetics[slotType][#self.userReadOnlyData.unlockedCosmetics[slotType] + 1] = itemName
		self.changes.newCosmetics[slotType][#self.changes.newCosmetics[slotType] + 1] = itemName
	end

	LootChestRewardsGenerator._generateBogenhafenLoot = function (self, heroLootTable, itemGrants, chestLevel)
		local lootTables = self.titleData.lootTables
		local itemWeights = {}

		for key, _ in pairs(lootTables) do
			local loot = lootTables[key].all_bogenhafen

			for k, v in pairs(loot) do
				if not table.contains(self.userReadOnlyData.unlockedWeaponSkins, v) then
					itemWeights[k] = v
				end
			end
		end

		local itemName = self:_getNonDuplicateItem(itemWeights, itemGrants)

		if not itemName then
			local slotType = get_weighted_result({
				melee = 1,
				necklace = 1,
				ranged = 1,
				ring = 1,
				trinket = 1,
			})

			return self:_generateEquipment(slotType, heroLootTable, chestLevel)
		end

		local catalogItem = self.catalogItemsLookup[itemName]

		fassert(catalogItem, "Failed to generate bögenhafen loot for %s", itemName)

		local slotType = catalogItem.CustomData.slot_type

		if slotType == "weapon_skin" then
			self.changes.newWeaponSkins[#self.changes.newWeaponSkins + 1] = {
				reward = true,
				id = itemName,
			}
			self.userReadOnlyData.unlockedWeaponSkins[#self.userReadOnlyData.unlockedWeaponSkins + 1] = itemName
		elseif UNLOCKED_COSMETICS_LOOKUP[slotType] then
			self.changes.newCosmetics[slotType][#self.changes.newCosmetics[slotType] + 1] = itemName
			self.userReadOnlyData.unlockedCosmetics[slotType][#self.userReadOnlyData.unlockedCosmetics[slotType] + 1] = itemName
		else
			fassert(false, "Invalid item type from bögenhafen chest '%s'", itemName)
		end
	end

	LootChestRewardsGenerator._calculateNewBestPowerLevels = function (self, itemGrants)
		local newPowerLevelData = {}

		for i = 1, #itemGrants do
			local item = itemGrants[i]

			if item.Data and item.Data.power_level then
				local itemId = item.ItemId
				local catalogItem = self.catalogItemsLookup[itemId]
				local slotType = catalogItem.CustomData.slot_type
				local currentBestPowerLevel = self.userInternalData.bestPowerLevel[slotType]

				fassert(currentBestPowerLevel, "Tried to update best power level for slot '%s' from item '%s'", slotType, itemId)

				local powerLevel = item.Data.power_level

				if currentBestPowerLevel < powerLevel then
					newPowerLevelData["best_" .. slotType .. "_pl"] = powerLevel
					self.userInternalData.bestPowerLevel[slotType] = powerLevel
				end
			end
		end

		return newPowerLevelData
	end

	LootChestRewardsGenerator._collectBogenhavenStatistics = function (self)
		local remaining_rewards = remaining_bogenhafen_rewards()
		local collected_cosmetics = remaining_rewards.available_cosmetics - remaining_rewards.unclaimed_cosmetics

		server.UpdatePlayerStatistics({
			PlayFabId = currentPlayerId,
			Statistics = {
				{
					StatisticName = "collected_bogenhafen_cosmetics",
					Value = collected_cosmetics,
				},
			},
		})

		return collected_cosmetics
	end

	LootChestRewardsGenerator.generateChestRewards = function (self, chestId, heroName, amount, finalRetry)
		local _, chest = table.find_by_key(self.inventory, "ItemInstanceId", chestId)

		fassert(chest, "Failed to find chest '%s' in player's inventory", chestId)

		local chestName = chest.ItemId

		self.catalogItemsLookup = server.GetCatalogItemsLookup()

		local chestCatalogItem = self.catalogItemsLookup[chestName]

		fassert(chestCatalogItem and chestCatalogItem.CustomData.slot_type == "loot_chest", "Tried to open non-chest item '%s'", chestName)

		self.catalogItem = chestCatalogItem

		local rarityTable = self.titleData.rarityTables[chestName]

		fassert(rarityTable, "Failed to find rarity_table for '%s'", chestName)

		local chestData = self.userReadOnlyData.chestInventory[chestName]

		fassert(chestData, "Failed to find chest_inventory data for '%s'", chestName)

		local heroLootTable = self.titleData.lootTables[heroName]

		fassert(heroLootTable, "Failed to find loot_table data for '%s'", heroName)

		local awardedBogenhafenCosmetic = false

		amount = math.min(100, amount or 1, chest.RemainingUses)

		local chestCustomData = chestCatalogItem.CustomData
		local chestContent = self.titleData.chestContents[chestCustomData.content_key]
		local numChestContent = #chestContent
		local newItems = {}
		local itemGrants = {}
		local equipmentSlotType = {
			melee = true,
			necklace = true,
			ranged = true,
			ring = true,
			trinket = true,
		}

		for i = 1, amount do
			local chestLevel = self:_getHighestChestLevel(chestData)

			fassert(chestLevel, "Failed to open chests '%s'. No more chest_level data found", chestName)

			for j = 1, numChestContent do
				local contentWeights = chestContent[j]
				local rewardType = get_weighted_result(contentWeights)

				if equipmentSlotType[rewardType] then
					itemGrants[#itemGrants + 1] = self:_generateEquipment(rewardType, heroLootTable, chestLevel)
				elseif rewardType == "deed" then
					itemGrants[#itemGrants + 1] = self:_generateDeed()
				elseif rewardType == "crafting_material" then
					itemGrants[#itemGrants + 1] = self:_generateCraftingMaterial(rewardType, heroLootTable)
				elseif UNLOCKED_COSMETICS_LOOKUP[rewardType] or rewardType == "hat_deeds_1" or rewardType == "skin_deeds_1" then
					local fallbackItem = self:_generateCosmetic(rewardType, heroLootTable, itemGrants, chestLevel)

					if fallbackItem then
						itemGrants[#itemGrants + 1] = fallbackItem
					end
				elseif rewardType == "all_bogenhafen" then
					local fallbackItem = self:_generateBogenhafenLoot(heroLootTable, itemGrants, chestLevel)

					if fallbackItem then
						itemGrants[#itemGrants + 1] = fallbackItem
					else
						awardedBogenhafenCosmetic = true
					end
				else
					fassert(false, "Unsupported rewardType '%s' from chest '%s'", rewardType, chestName)
				end
			end

			chestData["level_" .. chestLevel] = chestData["level_" .. chestLevel] - 1
		end

		self.userReadOnlyData.chestInventory[chestName] = chestData

		local newUserReadOnlyData = {
			chest_inventory = JSON.stringify(self.userReadOnlyData.chestInventory),
		}
		local newUserInternalData = self:_calculateNewBestPowerLevels(itemGrants)
		local newWeaponSkins = self.changes.newWeaponSkins

		if #newWeaponSkins > 0 then
			newUserReadOnlyData.unlocked_weapon_skins = JSON.stringify(self.userReadOnlyData.unlockedWeaponSkins)
		end

		local unlockedWeaponSkins = {}
		local newWeaponSkinRewards = {}

		for i = 1, #self.changes.newWeaponSkins do
			local data = self.changes.newWeaponSkins[i]

			if data.reward then
				newWeaponSkinRewards[#newWeaponSkinRewards + 1] = data.id
			end

			unlockedWeaponSkins[#unlockedWeaponSkins + 1] = data.id
		end

		local newCosmetics = self.changes.newCosmetics

		if #table.flat(newCosmetics) > 0 then
			newUserReadOnlyData.unlocked_cosmetics = JSON.stringify(self.userReadOnlyData.unlockedCosmetics)
		end

		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = newUserReadOnlyData,
		})

		if newUserReadOnlyData.unlocked_cosmetics then
			write_player_event(currentPlayerId, EVENT_NAMES.PLAYER_COSMETIC_ITEMS_ADDED, {
				origin = "generateLootChestRewards",
				items = newCosmetics,
			})
		end

		if newUserReadOnlyData.unlocked_weapon_skins then
			write_player_event(currentPlayerId, EVENT_NAMES.PLAYER_WEAPON_SKIN_ITEMS_ADDED, {
				origin = "generateLootChestRewards",
				items = unlockedWeaponSkins,
			})
		end

		local result = server.GrantItemsToUsers({
			ItemGrants = itemGrants,
		})

		for i = 1, #result.ItemGrantResults do
			newItems[#newItems + 1] = result.ItemGrantResults[i]
		end

		if not table.is_empty(newUserInternalData) then
			server.UpdateUserInternalData({
				PlayFabId = currentPlayerId,
				Data = newUserInternalData,
			})
		end

		local updatedStatistics = {}
		local consumeItemResult = server.ConsumeItem({
			PlayFabId = currentPlayerId,
			ItemInstanceId = chestId,
			ConsumeCount = amount,
		})

		if awardedBogenhafenCosmetic then
			updatedStatistics.collected_bogenhafen_cosmetics = self:_collectBogenhavenStatistics()
		end

		write_player_event(currentPlayerId, EVENT_NAMES.GENERATE_LOOT_CHEST_REWARDS_RESULTS, {
			ItemGrantResults = newItems,
			ConsumeItemResults = consumeItemResult,
			unlocked_weapon_skins = unlockedWeaponSkins,
			unlocked_cosmetics = self.changes.newCosmetics,
			updated_statistics = updatedStatistics,
		})

		return {
			items = newItems,
			consumed_chest = consumeItemResult,
			unlocked_weapon_skins = unlockedWeaponSkins,
			new_weapon_skin_rewards = newWeaponSkinRewards,
			new_cosmetics = table.flat(table.values(self.changes.newCosmetics)),
			updated_statistics = updatedStatistics,
			chest_inventory = newUserReadOnlyData.chest_inventory,
		}
	end
end

handlers.generateEndOfLevelLoot = function (args)
	local title_data_result = server.GetTitleInternalData({
		Keys = {
			"chest_score_data",
			"level_up_reward_data",
			"weaves_reward_data",
			"win_tracks_data",
			"earn_chests_on_defeat_data",
			"deus_roll_over_settings",
			"vs_profile_experience_levels",
			"vs_level_up_rewards",
			"weaves_progression_settings",
			"experience_levels",
		},
	})
	local title_data = title_data_result.Data
	local hero_name = args.hero_name
	local hero_experience_key = hero_name .. "_experience"
	local hero_experience_pool_key = hero_name .. "_experience_pool"
	local hero_prestige_key = hero_name .. "_prestige"
	local keys = {
		"recent_quickplay_games",
		"active_dlcs",
		"weaves_collected_essence",
		"win_tracks_progress",
		"client_version",
		"vs_profile_data",
		"unlocked_cosmetics",
		"unlocked_weapon_skins",
		"unlocked_keep_decorations",
		"chest_inventory",
		"reward_hero_level",
		hero_prestige_key,
	}
	local heroKeys, poolKeys = getExperienceKeys()

	table.append(keys, heroKeys)
	table.append(keys, poolKeys)

	local user_data_result = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = keys,
	})
	local user_data = user_data_result.Data
	local client_version = parse_data_value(user_data, "client_version", TYPES_LOOKUP.STRING)
	local user_inventory = server.GetUserInventory({
		PlayFabId = currentPlayerId,
	})
	local inventory_items = user_inventory.Inventory
	local currencies = user_inventory.VirtualCurrency
	local item_rewards = {}
	local currency_rewards = {}
	local weaponSkinRewards = {}
	local keepDecorationRewards = {}
	local items_to_consume = {}
	local new_user_read_only_data = {}
	local experienceRewards = {}
	local cosmetic_rewards = {
		hat = {},
		frame = {},
		skin = {},
	}
	local newWeaponSkinRewards = {}
	local newKeepDecorationRewards = {}
	local new_cosmetics = {}
	local item_grant_results = {}
	local item_revoke_results = {}
	local currency_grant_results = {}
	local currency_grant_result = {}
	local total_essence = parse_data_value(user_data, "weaves_collected_essence", TYPES_LOOKUP.NUMBER) or 0

	handle_end_of_level_deeds(args, title_data, user_data, client_version, hero_name, inventory_items, item_rewards, currency_rewards, cosmetic_rewards, new_user_read_only_data, items_to_consume)
	handle_end_of_level_level_up(args, title_data, user_data, client_version, hero_name, inventory_items, item_rewards, currency_rewards, cosmetic_rewards, new_user_read_only_data, items_to_consume)

	local scoreBreakdown = handle_end_of_level_chests(args, title_data, user_data, client_version, hero_name, inventory_items, item_rewards, currency_rewards, cosmetic_rewards, new_user_read_only_data, items_to_consume)

	handle_end_of_level_weaves(args, title_data, user_data, client_version, hero_name, inventory_items, item_rewards, currency_rewards, cosmetic_rewards, new_user_read_only_data, items_to_consume)
	handle_end_of_level_deus(args, title_data, user_data, client_version, hero_name, inventory_items, item_rewards, currency_rewards, cosmetic_rewards, new_user_read_only_data, items_to_consume)

	local versus_progression = handle_end_of_level_versus(args, title_data, user_data, client_version, hero_name, inventory_items, item_rewards, currency_rewards, cosmetic_rewards, new_user_read_only_data, items_to_consume, weaponSkinRewards)
	local new_vs_experience = versus_progression.new_vs_experience

	handle_end_of_level_event(args, title_data, user_data, client_version, hero_name, inventory_items, item_rewards, currency_rewards, cosmetic_rewards, new_user_read_only_data, items_to_consume)

	local win_track_progress = handle_end_of_level_win_track(args, title_data, user_data, client_version, hero_name, inventory_items, item_rewards, currency_rewards, cosmetic_rewards, new_user_read_only_data, items_to_consume)

	if args.quick_play_bonus then
		local recent_quick_play_games = parse_data_value(user_data, "recent_quickplay_games", TYPES_LOOKUP.JSON) or {}

		add_to_recent_quickplay_games(recent_quick_play_games, args.won, args.level_name, args.difficulty)

		new_user_read_only_data.recent_quickplay_games = JSON.stringify(recent_quick_play_games)
	end

	local unlocked_cosmetics = parse_data_value(user_data, "unlocked_cosmetics", TYPES_LOOKUP.JSON) or {
		hat = {},
		frame = {},
		skin = {},
	}

	for cosmetic_type, cosmetics in pairs(cosmetic_rewards) do
		local existing_cosmetics_per_type = unlocked_cosmetics[cosmetic_type]

		for id, item_name in pairs(cosmetics) do
			if not table.contains(existing_cosmetics_per_type, item_name) then
				unlocked_cosmetics[cosmetic_type][#unlocked_cosmetics[cosmetic_type] + 1] = item_name
				new_cosmetics[id] = item_name
			end
		end
	end

	if table.size(new_cosmetics) > 0 then
		new_user_read_only_data.unlocked_cosmetics = JSON.stringify(unlocked_cosmetics)
	end

	local unlockedWeaponSkins = parseUserData(user_data, "unlocked_weapon_skins", TYPES_LOOKUP.JSON) or {}

	for id, skin in pairs(weaponSkinRewards) do
		if not table.contains(unlockedWeaponSkins, skin) then
			unlockedWeaponSkins[#unlockedWeaponSkins + 1] = skin
			newWeaponSkinRewards[id] = skin
		end
	end

	if not table.is_empty(newWeaponSkinRewards) then
		new_user_read_only_data.unlocked_weapon_skins = JSON.stringify(unlockedWeaponSkins)
	end

	local unlockedKeepDecorations = parseUserData(user_data, "unlocked_keep_decorations", TYPES_LOOKUP.JSON) or {}

	for id, decoration in pairs(keepDecorationRewards) do
		if not table.contains(unlockedKeepDecorations, decoration) then
			unlockedKeepDecorations[#unlockedKeepDecorations + 1] = decoration
			newKeepDecorationRewards[id] = decoration
		end
	end

	if not table.is_empty(newKeepDecorationRewards) then
		new_user_read_only_data.unlocked_keep_decorations = JSON.stringify(unlockedKeepDecorations)
	end

	for key, currency_reward in pairs(currency_rewards) do
		local amount = 0

		for i = 1, #currency_reward do
			amount = amount + currency_reward[i].amount
			currency_grant_result[currency_reward[i].reason] = {
				awarded = currency_reward[i].amount,
				currency = key,
			}
		end

		if key == "VS" and currencies.VS + amount > VERSUS_CURRENCY_CAP then
			amount = VERSUS_CURRENCY_CAP - currencies.VS
			currency_reward[1].reason = "cap"
		end

		if amount > 0 then
			local result = server.AddUserVirtualCurrency({
				PlayFabId = currentPlayerId,
				VirtualCurrency = key,
				Amount = amount,
			})

			currency_grant_results[key] = {
				new_total = result.Balance,
				awarded = amount,
				reason = currency_reward[1].reason,
			}
		end
	end

	local essence_currency = currency_grant_results.ES

	if essence_currency then
		total_essence = total_essence + essence_currency.awarded
		new_user_read_only_data.weaves_collected_essence = total_essence
	end

	if not table.is_empty(item_rewards) then
		local catalogLookUp = server.GetCatalogItemsLookup()
		local chestAdded = false
		local chestInventory = parseUserData(user_data, "chest_inventory", TYPES_LOOKUP.JSON)
		local item_grants = {}
		local rewardHeroLevel = new_user_read_only_data.reward_hero_level or user_data.reward_hero_level.Value

		for rewardId, item_grant in pairs(item_rewards) do
			local catalogItem = catalogLookUp[item_grant.ItemId]

			if catalogItem.CustomData.slot_type == "loot_chest" then
				local isLevelUpChest = string.match(rewardId, "level_up_reward;([0-9]+);[0-9]+")
				local chest, updatedChestInventory = generateChest(item_grant.ItemId, chestInventory, isLevelUpChest or rewardHeroLevel)

				item_grants[#item_grants + 1] = chest
				chestInventory = updatedChestInventory
				chestAdded = true
			else
				item_grants[#item_grants + 1] = item_grant
			end
		end

		local result = server.GrantItemsToUsers({
			ItemGrants = item_grants,
		})

		item_grant_results = result.ItemGrantResults

		if chestAdded then
			new_user_read_only_data.chest_inventory = JSON.stringify(chestInventory)
		end
	end

	server.UpdateUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Data = new_user_read_only_data,
	})

	local items_to_revoke = {}

	for key, _ in pairs(items_to_consume) do
		items_to_revoke[#items_to_revoke + 1] = {
			PlayFabId = currentPlayerId,
			ItemInstanceId = key,
		}
	end

	if not table.is_empty(items_to_revoke) then
		server.RevokeInventoryItems({
			Items = items_to_revoke,
		})

		item_revoke_results = items_to_revoke

		for key, _ in pairs(items_to_consume) do
			local amount = items_to_consume[key] - 1

			if amount > 0 then
				server.ModifyItemUses({
					PlayFabId = currentPlayerId,
					ItemInstanceId = key,
					UsesToAdd = -amount,
				})
			end
		end
	end

	return {
		ItemRewards = item_rewards,
		currencyRewards = currency_grant_result,
		Experience = new_user_read_only_data[hero_experience_key],
		ExperiencePool = new_user_read_only_data[hero_experience_pool_key],
		Id = args.id,
		RecentQuickplayGames = new_user_read_only_data.recent_quickplay_games,
		total_essence = total_essence,
		win_tracks_progress = win_track_progress,
		deus_rolled_over_soft_currency = new_user_read_only_data.deus_rolled_over_soft_currency,
		ScoreBreakdown = scoreBreakdown,
		vs_profile_data = args.game_mode_key == "versus" and new_user_read_only_data.vs_profile_data,
		vs_previous_experience = args.vs_start_experience,
		vs_current_experience = new_vs_experience,
		ItemsGranted = item_grant_results,
		ItemsRevoked = item_revoke_results,
		CurrencyGranted = currency_grant_results,
		cosmetic_rewards = new_cosmetics,
		weapon_skin_rewards = newWeaponSkinRewards,
		keep_decoration_rewards = newKeepDecorationRewards,
		experience_rewards = experienceRewards,
		chest_inventory = new_user_read_only_data.chest_inventory,
	}
end

function add_chests(chest_score_data, difficulty, game_mode_key, end_of_level_rewards_arguments, rewards)
	local loot_chest_calculations = {
		default = function ()
			local chest_upgrade_data = end_of_level_rewards_arguments.chest_upgrade_data
			local score_config = chest_score_data.scores.default
			local random_score = math.ceil(math.random() * score_config.max_random_score)
			local game_won_score = (chest_upgrade_data.game_won and 1 or 0) * score_config.game_won
			local quickplay_score = (chest_upgrade_data.quickplay and 1 or 0) * score_config.quickplay
			local tome_score = chest_upgrade_data.tome * score_config.tome
			local grimoire_score = chest_upgrade_data.grimoire * score_config.grimoire
			local loot_dice_score = chest_upgrade_data.loot_dice * score_config.loot_dice
			local score_breakdown = {
				game_won = {
					score = math.floor(game_won_score),
				},
				quickplay = {
					score = math.floor(quickplay_score),
				},
				tome = {
					score = math.floor(tome_score),
					amount = chest_upgrade_data.tome,
				},
				grimoire = {
					score = math.floor(grimoire_score),
					amount = chest_upgrade_data.grimoire,
				},
				loot_dice = {
					score = math.floor(loot_dice_score),
					amount = chest_upgrade_data.loot_dice,
				},
				max_random_score = {
					score = math.floor(random_score),
				},
			}

			return score_breakdown
		end,
		deus = function ()
			if not end_of_level_rewards_arguments.deus_completed_level_count or end_of_level_rewards_arguments.deus_completed_level_count <= 0 then
				return
			end

			local chest_upgrade_data = end_of_level_rewards_arguments.chest_upgrade_data
			local score_config = chest_score_data.scores.deus
			local run_progress = chest_upgrade_data.run_progress
			local random_score = math.ceil(math.random() * score_config.max_random_score * run_progress)
			local game_won_score = (chest_upgrade_data.game_won and 1 or 0) * score_config.game_won
			local quickplay_score = (chest_upgrade_data.quickplay and 1 or 0) * score_config.quickplay
			local cursed_chests_purified_score = chest_upgrade_data.cursed_chests_purified * score_config.cursed_chests_purified
			local cursed_levels_completed_score = chest_upgrade_data.cursed_levels_completed * score_config.cursed_levels_completed
			local coin_chests_collected_score = chest_upgrade_data.coin_chests_collected * score_config.coin_chests_collected
			local score_breakdown = {
				game_won = {
					score = math.floor(game_won_score),
				},
				quickplay = {
					score = math.floor(quickplay_score),
				},
				cursed_chests_purified = {
					score = math.floor(cursed_chests_purified_score),
					amount = chest_upgrade_data.cursed_chests_purified,
				},
				cursed_levels_completed = {
					score = math.floor(cursed_levels_completed_score),
					amount = chest_upgrade_data.cursed_levels_completed,
				},
				coin_chests_collected = {
					score = math.floor(coin_chests_collected_score),
					amount = chest_upgrade_data.coin_chests_collected,
				},
				max_random_score = {
					score = math.floor(random_score),
				},
			}

			return score_breakdown
		end,
	}
	local calculator = loot_chest_calculations[game_mode_key] or loot_chest_calculations.default
	local score_breakdown = calculator()

	if not score_breakdown then
		return nil
	end

	local score = 0

	for _, score_part in pairs(score_breakdown) do
		score = score + score_part.score
	end

	local chests = chest_score_data.chests[difficulty]
	local chest_name

	for i = #chests, 1, -1 do
		local chest_score_config = chests[i]
		local chest_score = chest_score_config.score

		if chest_score <= score then
			chest_name = chest_score_config.chest_name

			break
		end
	end

	rewards.chest = {
		PlayFabId = currentPlayerId,
		ItemId = chest_name,
	}

	return score_breakdown
end

function add_level_up_rewards(level_up_reward_data, hero_name, previous_level, new_level, prestige_level, experience_levels, rewards)
	local hero_level_up_rewards = level_up_reward_data[hero_name]
	local level_up_reward = level_up_reward_data.level_up_reward
	local level_up_reward_max_level = level_up_reward_data.level_up_reward_max_level

	if previous_level < new_level then
		local difference = new_level - previous_level

		for i = 1, difference do
			local level = previous_level + i
			local rewards_from_level = hero_level_up_rewards[level]
			local reward_index = 1

			if rewards_from_level then
				for j = 1, #rewards_from_level do
					local reward_data = rewards_from_level[j]
					local item_name = reward_data.item_name
					local custom_data = reward_data.custom_data
					local required_prestige = reward_data.required_prestige

					if not required_prestige or tonumber(required_prestige) == prestige_level then
						local key = "level_up_reward;" .. level .. ";" .. reward_index

						rewards[key] = {
							PlayFabId = currentPlayerId,
							ItemId = item_name,
							Data = custom_data,
						}
						reward_index = reward_index + 1
					end
				end
			end

			local key = "level_up_reward;" .. level .. ";" .. reward_index

			if new_level >= LEVEL_USED_FOR_POOL_LEVELS then
				rewards[key] = {
					PlayFabId = currentPlayerId,
					ItemId = level_up_reward_max_level,
				}
			else
				rewards[key] = {
					PlayFabId = currentPlayerId,
					ItemId = level_up_reward,
				}
			end
		end
	end
end

function add_pool_level_up_rewards(level_up_reward_data, experience_levels, current_xp_pool, new_xp_pool, rewards)
	local exp_required_pool_level = experience_levels[LEVEL_USED_FOR_POOL_LEVELS]
	local current_pool_level = math.floor(current_xp_pool / exp_required_pool_level)
	local new_pool_level = math.floor(new_xp_pool / exp_required_pool_level)

	if current_pool_level < new_pool_level then
		local level_up_reward_max_level = level_up_reward_data.level_up_reward_max_level
		local difference = new_pool_level - current_pool_level
		local num_levels = #experience_levels

		for i = 1, difference do
			local level = num_levels + current_pool_level + i
			local reward_index = 1
			local key = "level_up_reward;" .. level .. ";" .. reward_index

			rewards[key] = {
				PlayFabId = currentPlayerId,
				ItemId = level_up_reward_max_level,
			}
		end
	end
end

function add_deed_rewards(catalog_data, rewards)
	if catalog_data then
		local deed_rewards = catalog_data.rewards

		for i = 1, #deed_rewards do
			local key = "deed_reward;" .. tostring(i)

			rewards[key] = {
				PlayFabId = currentPlayerId,
				ItemId = deed_rewards[i],
			}
		end
	end
end

function add_deus_rewards(item_name, num_duplicates, rewards)
	for i = 1, num_duplicates do
		local key = "deus_reward" .. i

		rewards[key] = {
			PlayFabId = currentPlayerId,
			ItemId = item_name,
		}
	end
end

function add_to_recent_quickplay_games(recent_quickplay_games, game_won, level_name, difficulty)
	local current_time = Date.now()
	local entry = {
		game_won = game_won,
		level_name = level_name,
		difficulty = difficulty,
		timestamp = current_time,
	}

	table.insert(recent_quickplay_games, 1, entry)

	if #recent_quickplay_games > 20 then
		table.remove(recent_quickplay_games)
	end
end

function add_win_track_rewards(experience_gained, current_win_track_experience, current_win_track, rewards, cosmetic_rewards)
	return
end

function add_weave_rewards(active_dlcs, game_won, game_mode_key, game_time, current_weave_index, difficulty, weave_tier, weave_progress, weaves_reward_data, rewards, currency_rewards, quick_play_bonus, total_essence_collected, weaves_progression_settings)
	local essence_cap = weaves_progression_settings.maximum_essence
	local essence_diff = essence_cap - total_essence_collected

	if game_mode_key == "weave" then
		local reward_reason, essence_multiplier, weave_rewards

		if game_won then
			reward_reason = "weave_game_win"
			essence_multiplier = 1
		else
			reward_reason = "weave_game_loss"
			essence_multiplier = weave_progress / 100
		end

		if quick_play_bonus then
			local reward_table = weaves_reward_data.weave_quickplay

			weave_rewards = reward_table[difficulty]
		else
			local reward_table = weaves_reward_data.weave_game.first_win
			local max_reward_index = #reward_table
			local reward_index = weave_tier

			if max_reward_index < reward_index then
				reward_index = max_reward_index
			end

			weave_rewards = reward_table[reward_index]
		end

		local essence_reward = weave_rewards.essence
		local item_rewards = weave_rewards.items

		if essence_reward then
			essence_reward = math.round(essence_reward * essence_multiplier)
			essence_reward = math.min(essence_reward, essence_diff)

			if essence_reward > 0 then
				local essence_rewards = currency_rewards.ES or {}

				essence_rewards[#essence_rewards + 1] = {
					amount = essence_reward,
					reason = reward_reason,
				}
				currency_rewards.ES = essence_rewards
			end
		end

		if item_rewards then
			for i = 1, #item_rewards do
				local reward_data = item_rewards[i]
				local item_id = reward_data.item_id
				local custom_data = reward_data.custom_data
				local reward_key = "weave_reward;" .. tostring(i)

				rewards[reward_key] = {
					PlayFabId = currentPlayerId,
					ItemId = item_id,
					Data = custom_data,
				}
			end
		end
	elseif game_mode_key == "versus" then
		-- Nothing
	else
		if weaves_reward_data.base_game.require_scorpion_dlc and not array_contains(active_dlcs, "scorpion") then
			return
		end

		if not current_weave_index or current_weave_index <= 1 then
			return
		end

		local win_bonus = game_won and weaves_reward_data.base_game.win_bonus or 1
		local minutes_in_game = game_time / 60
		local minutes_in_game_bonus_cap = weaves_reward_data.base_game.minutes_in_game_bonus_cap
		local minutes_in_game_bonus = minutes_in_game_bonus_cap < minutes_in_game and minutes_in_game_bonus_cap or minutes_in_game
		local max_completed_weave = current_weave_index - 1
		local max_completed_weave_bonus_index = max_completed_weave
		local max_completed_weave_bonus_table = weaves_reward_data.base_game.max_completed_weave_bonus

		if max_completed_weave_bonus_index > #max_completed_weave_bonus_table then
			max_completed_weave_bonus_index = #max_completed_weave_bonus_table
		end

		local max_completed_weave_bonus = max_completed_weave_bonus_table[max_completed_weave_bonus_index]
		local essence_reward = math.round(win_bonus * minutes_in_game_bonus * max_completed_weave_bonus)
		local max_essence_reward = weaves_reward_data.base_game.max_essence_reward_by_difficulty[difficulty]

		if max_essence_reward < essence_reward then
			essence_reward = max_essence_reward
		end

		essence_reward = math.min(essence_reward, essence_diff)

		if essence_reward > 0 then
			local essence_rewards = currency_rewards.ES or {}

			essence_rewards[#essence_rewards + 1] = {
				reason = "base_game_played",
				amount = essence_reward,
			}
			currency_rewards.ES = essence_rewards
		end
	end
end

function add_event_rewards(rewards_to_give, event_rewards, claimed_event_rewards, current_time, platform, inventory_items, cosmetic_rewards, game_won, is_quick_play, level_key, difficulty, game_mode_key)
	if not event_rewards then
		return
	end

	local platform_events = event_rewards[platform]

	if not platform_events then
		return
	end

	for event_idx = 1, #platform_events do
		local event_data = platform_events[event_idx]

		if current_time < event_data.start_time or current_time >= event_data.end_time then
			-- Nothing
		elseif table.contains(claimed_event_rewards, event_data.id) then
			-- Nothing
		elseif event_data.win_only and not game_won then
			-- Nothing
		elseif event_data.quick_play_only and not is_quick_play then
			-- Nothing
		else
			local level_keys = event_data.level_keys

			if level_keys and #level_keys > 0 and table.contains(level_keys, level_key) then
				-- Nothing
			else
				local difficulties = event_data.difficulties

				if difficulties and #difficulties > 0 and table.contains(difficulties, difficulty) then
					-- Nothing
				else
					local game_modes = event_data.game_modes

					if game_modes and #game_modes > 0 and table.contains(game_modes, game_mode_key) then
						-- Nothing
					else
						claimed_event_rewards[#claimed_event_rewards + 1] = event_data.id

						local item_rewards = event_data.items

						if item_rewards then
							local reward_key_base = "event_reward;" .. event_data.id

							for item_reward_idx = 1, #item_rewards do
								local item = item_rewards[item_reward_idx]
								local item_name = item.name
								local reward_type = item.reward_type or item.item_type
								local reward_key = reward_key_base .. "_" .. item_reward_idx

								if UNLOCKED_COSMETICS_LOOKUP[reward_type] then
									cosmetic_rewards[reward_type][reward_key] = item_name
								elseif reward_type == "experience" then
									fassert(false, "Not implemented")
								elseif reward_type == "currency" then
									fassert(false, "Not implemented")
								elseif reward_type == "item" then
									local have_item

									for i = 1, #inventory_items do
										if inventory_items[i].ItemId == item_name then
											have_item = true

											break
										end
									end

									if not have_item then
										rewards_to_give[reward_key] = {
											PlayFabId = currentPlayerId,
											Itemid = item_name,
											Data = item.custom_data,
										}
									end
								elseif reward_type == "loot_chest" then
									rewards_to_give[reward_key] = {
										PlayFabId = currentPlayerId,
										Itemid = item_name,
										Data = item.custom_data,
									}
								elseif reward_type == "keep_decoration_painting" then
									fassert(false, "Not implemented")
								elseif reward_type == "weapon_skin" then
									fassert(false, "Not implemented")
								end
							end
						end
					end
				end
			end
		end
	end
end

function handle_end_of_level_level_up(args, title_data, user_data, client_version, hero_name, inventory_items, item_rewards, currency_rewards, cosmetic_rewards, new_user_read_only_data, items_to_consume)
	local new_exp_pool
	local end_experience = args.end_experience
	local start_experience = args.start_experience
	local hero_experience_key = hero_name .. "_experience"
	local hero_experience_pool_key = hero_name .. "_experience_pool"
	local hero_prestige_key = hero_name .. "_prestige"
	local level_up_reward_data = parse_data_value(title_data, "level_up_reward_data", TYPES_LOOKUP.JSON)
	local experience_levels = parse_data_value(title_data, "experience_levels", TYPES_LOOKUP.JSON)
	local hero_experience_pool = parse_data_value(user_data, hero_experience_pool_key, TYPES_LOOKUP.NUMBER)
	local hero_prestige = parse_data_value(user_data, hero_prestige_key, TYPES_LOOKUP.NUMBER)
	local max_exp = max_experience(experience_levels)

	if max_exp < end_experience then
		local excess_exp = end_experience - max_exp

		new_exp_pool = hero_experience_pool + excess_exp
		end_experience = max_exp
	end

	new_user_read_only_data[hero_experience_key] = end_experience
	new_user_read_only_data[hero_experience_pool_key] = new_exp_pool or hero_experience_pool

	local previous_hero_level = calculate_level_from_experience(start_experience, experience_levels)
	local new_hero_level = calculate_level_from_experience(end_experience, experience_levels)
	local heroKeys, poolKeys = getExperienceKeys()
	local updatedExperienceData = table.merge(table.shallow_copy(user_data), table.select_map(new_user_read_only_data, function (_, v)
		return {
			Value = v,
		}
	end))
	local heroData = {}

	for i = 1, #heroKeys do
		local herokey = heroKeys[i]
		local poolKey = poolKeys[i]

		heroData[herokey] = parseUserData(updatedExperienceData, herokey, TYPES_LOOKUP.NUMBER)
		heroData[poolKey] = parseUserData(updatedExperienceData, poolKey, TYPES_LOOKUP.NUMBER)
	end

	local newRewardHeroLevel = calculateRewardLevel(heroData, experience_levels, heroKeys, poolKeys)
	local rewardHeroLevel = parseUserData(user_data, "reward_hero_level", TYPES_LOOKUP.NUMBER)

	if rewardHeroLevel < newRewardHeroLevel then
		new_user_read_only_data.reward_hero_level = newRewardHeroLevel
	end

	add_level_up_rewards(level_up_reward_data, hero_name, previous_hero_level, new_hero_level, hero_prestige, experience_levels, item_rewards)

	if new_exp_pool and hero_experience_pool < new_exp_pool then
		add_pool_level_up_rewards(level_up_reward_data, experience_levels, hero_experience_pool, new_exp_pool, item_rewards)
	end
end

function handle_end_of_level_deeds(args, title_data, user_data, client_version, hero_name, inventory_items, item_rewards, currency_rewards, cosmetic_rewards, new_user_read_only_data, items_to_consume)
	if not args.won then
		return
	end

	local game_mode_key = args.game_mode_key

	if game_mode_key ~= "adventure" then
		return
	end

	local deed_item_name = args.deed_item_name

	if not deed_item_name then
		return
	end

	local catalog_look_up = server.GetCatalogItemsLookup()
	local catalog_data = catalog_look_up[deed_item_name]

	if not catalog_data then
		log.error("Deed '%s' not found in catalog", deed_item_name)

		return
	end

	local custom_data = catalog_data.CustomData

	add_deed_rewards(custom_data, item_rewards)

	local deed_backend_id = args.deed_backend_id

	if deed_backend_id then
		local key = table.find_by_key(inventory_items, "ItemInstanceId", deed_backend_id)
		local deed_item = inventory_items[key]

		if not deed_item then
			log.error("Deed with backend id '%s' was not found in the player's inventory", deed_backend_id)

			return
		end

		items_to_consume[deed_backend_id] = (items_to_consume[deed_backend_id] or 0) + 1
	end
end

function handle_end_of_level_chests(args, title_data, user_data, client_version, hero_name, inventory_items, item_rewards, currency_rewards, cosmetic_rewards, new_user_read_only_data, items_to_consume)
	local earn_chests_on_defeat_data = parse_data_value(title_data, "earn_chests_on_defeat_data", TYPES_LOOKUP.JSON) or {}
	local game_mode_key = args.game_mode_key
	local is_quick_play = args.quick_play_bonus
	local game_won = args.won
	local earn_chests_on_defeat = earn_chests_on_defeat_data[game_mode_key]

	if not game_won and not earn_chests_on_defeat then
		return
	end

	if game_mode_key == "versus" then
		return
	end

	if game_mode_key == "weave" and not is_quick_play then
		return
	end

	local difficulty = args.difficulty
	local chest_score_data = parse_data_value(title_data, "chest_score_data", TYPES_LOOKUP.JSON)
	local end_of_level_rewards = args.end_of_level_rewards_arguments
	local score_breakdown = add_chests(chest_score_data, difficulty, game_mode_key, end_of_level_rewards, item_rewards)

	return score_breakdown
end

function handle_end_of_level_weaves(args, title_data, user_data, client_version, hero_name, inventory_items, item_rewards, currency_rewards, cosmetic_rewards, new_user_read_only_data, items_to_consume)
	local game_mode_key = args.game_mode_key
	local game_won = args.won
	local game_time = args.game_time
	local end_of_level_rewards = args.end_of_level_rewards_arguments
	local is_quick_play = args.quick_play_bonus
	local difficulty = args.difficulty
	local weaves_reward_data = parse_data_value(title_data, "weaves_reward_data", TYPES_LOOKUP.JSON) or {}
	local weaves_progression_settings = parse_data_value(title_data, "weaves_progression_settings", TYPES_LOOKUP.JSON) or {}
	local active_dlcs = parse_data_value(user_data, "active_dlcs", TYPES_LOOKUP.JSON) or {}
	local total_essence_collected = parse_data_value(user_data, "weaves_collected_essence", TYPES_LOOKUP.NUMBER) or 0
	local weave_tier = end_of_level_rewards.weave_tier
	local weave_progress = end_of_level_rewards.weave_progress
	local current_weave_index = end_of_level_rewards.current_weave_index

	add_weave_rewards(active_dlcs, game_won, game_mode_key, game_time, current_weave_index, difficulty, weave_tier, weave_progress, weaves_reward_data, item_rewards, currency_rewards, is_quick_play, total_essence_collected, weaves_progression_settings)
end

function handle_end_of_level_deus(args, title_data, user_data, client_version, hero_name, inventory_items, item_rewards, currency_rewards, cosmetic_rewards, new_user_read_only_data, items_to_consume)
	local game_won = args.won
	local game_mode_key = args.game_mode_key

	if game_mode_key ~= "deus" then
		return
	end

	local end_of_level_rewards_arguments = args.end_of_level_rewards_arguments
	local deus_roll_over_settings = parse_data_value(title_data, "deus_roll_over_settings", TYPES_LOOKUP.JSON)
	local deus_soft_currency = end_of_level_rewards_arguments.deus_soft_currency

	if deus_roll_over_settings then
		local roll_over_coins = math.ceil(deus_soft_currency * deus_roll_over_settings.roll_over)
		local deus_rolled_over_soft_currency = math.min(math.max(0, roll_over_coins), deus_roll_over_settings.max)

		new_user_read_only_data.deus_rolled_over_soft_currency = deus_rolled_over_soft_currency
	end

	if not game_won then
		return
	end

	local deus_item_name = end_of_level_rewards_arguments.deus_item_name

	if not deus_item_name then
		return
	end

	local deus_num_duplicates = end_of_level_rewards_arguments.deus_num_duplicates

	add_deus_rewards(deus_item_name, deus_num_duplicates, item_rewards)
end

function add_level_versus_up_rewards(previous_profile_level, new_profile_level, experience_vs_levels, vs_level_up_reward_data, item_rewards, cosmetic_rewards, weapon_skin_rewards, currency_rewards)
	local rewards_from_level
	local level_up_reward = vs_level_up_reward_data.rewards
	local num_levels = #experience_vs_levels

	if previous_profile_level < new_profile_level then
		local difference = new_profile_level - previous_profile_level

		for i = 1, difference do
			local level = previous_profile_level + i

			if num_levels < level then
				level_up_reward = vs_level_up_reward_data.repeating_rewards

				local level_mod = level % #level_up_reward

				rewards_from_level = level_up_reward[level_mod]
			else
				rewards_from_level = level_up_reward[level]
			end

			local reward_index = 1

			if rewards_from_level then
				for j = 1, #rewards_from_level do
					local reward_data = rewards_from_level[j]
					local reward_type = reward_data.reward_type
					local key = stringformat("vs_level_up_reward;%d;%d", level, reward_index)

					if UNLOCKED_COSMETICS_LOOKUP[reward_type] then
						cosmetic_rewards[reward_type][key] = reward_data.item_id
					elseif reward_type == "currency" then
						local currency_code = reward_data.currency_code
						local new_currency_rewards = currency_rewards[currency_code] or {}

						new_currency_rewards[#new_currency_rewards + 1] = {
							amount = reward_data.amount,
							reason = key,
						}
						currency_rewards[currency_code] = new_currency_rewards
					elseif reward_type == "weapon_skin" then
						weapon_skin_rewards[key] = reward_data.item_id
					else
						item_rewards[key] = {
							PlayFabId = currentPlayerId,
							ItemId = reward_data.item_id,
						}
					end

					reward_index = reward_index + 1
				end
			end
		end
	end
end

function handle_end_of_level_versus(args, title_data, user_data, client_version, hero_name, inventory_items, item_rewards, currency_rewards, cosmetic_rewards, new_user_read_only_data, items_to_consume, weapon_skin_rewards)
	local game_mode_key = args.game_mode_key

	if game_mode_key ~= "versus" then
		return {
			first_win_of_the_day = false,
			new_vs_experience = args.vs_end_experience,
		}
	end

	local player_profile_data = parseUserData(user_data, "vs_profile_data", TYPES_LOOKUP.JSON)
	local experience_vs_levels = parseTitleData(title_data, "vs_profile_experience_levels", TYPES_LOOKUP.JSON)
	local previous_experience = args.vs_start_experience
	local new_experience = args.vs_end_experience
	local first_win_of_day_timestamp = player_profile_data.first_win_of_the_day_timestamp
	local first_win_of_the_day = false
	local match_played_vs_currency = 5

	if args.won then
		local VERSUS_FIRST_WIN_OF_THE_DAY_XP = 500
		local now = Date.now()

		player_profile_data.last_win_timestamp = now

		if not first_win_of_day_timestamp or now - first_win_of_day_timestamp > DAY_LENGTH then
			player_profile_data.first_win_of_the_day_timestamp = now
			new_experience = new_experience + VERSUS_FIRST_WIN_OF_THE_DAY_XP
			first_win_of_the_day = true
		end

		match_played_vs_currency = 10
	end

	currency_rewards.VS = {
		{
			reason = "match played",
			amount = match_played_vs_currency,
		},
	}

	local previous_profile_level = calculateLevelFromExperience(previous_experience, experience_vs_levels)
	local new_profile_level = calculateLevelFromExperience(new_experience, experience_vs_levels)

	player_profile_data.experience = new_experience
	new_user_read_only_data.vs_profile_data = JSON.stringify(player_profile_data)

	local vs_level_up_rewards_data = parseTitleData(title_data, "vs_level_up_rewards", TYPES_LOOKUP.JSON)

	add_level_versus_up_rewards(previous_profile_level, new_profile_level, experience_vs_levels, vs_level_up_rewards_data, item_rewards, cosmetic_rewards, weapon_skin_rewards, currency_rewards)

	return {
		new_vs_experience = new_experience,
		previous_vs_level = previous_profile_level,
		new_vs_level = new_profile_level,
		first_win_of_the_day = first_win_of_the_day,
	}
end

function handle_end_of_level_event(args, title_data, user_data, client_version, hero_name, inventory_items, item_rewards, currency_rewards, cosmetic_rewards, new_user_read_only_data, items_to_consume)
	local game_won = args.won
	local is_quick_play = args.quick_play_bonus
	local level_name = args.level_name
	local difficulty = args.difficulty
	local game_mode_key = args.game_mode_key
	local event_reward_data = parse_data_value(title_data, "event_reward_data", TYPES_LOOKUP.JSON) or {}
	local claimed_event_rewards = parse_data_value(user_data, "claimed_event_rewards", TYPES_LOOKUP.JSON) or {}
	local platform = get_platform()
	local current_time = Date.now()

	add_event_rewards(item_rewards, event_reward_data, claimed_event_rewards, current_time, platform, inventory_items, cosmetic_rewards, game_won, is_quick_play, level_name, difficulty, game_mode_key)

	new_user_read_only_data.claimed_event_rewards = JSON.stringify(claimed_event_rewards)
end

function handle_end_of_level_win_track(args, title_data, user_data, client_version, hero_name, inventory_items, item_rewards, currency_rewards, cosmetic_rewards, new_user_read_only_data, items_to_consume)
	return
end

handlers.getWeeklyEventRewards = function (args)
	return {}
end

handlers.generateLootChestRewards = function (args)
	local generator = LootChestRewardsGenerator:new()

	return generator:generateChestRewards(args.playfab_id, args.hero_name, args.amount, args.final_retry)
end

function get_non_duplicate_item(item_weights, item_grants, inventory_items, unlocked_cosmetics)
	local filtered_item_weights = {}

	for key, _ in pairs(item_weights) do
		if not has_inventory_item(inventory_items, key) and not table.find_by_key(item_grants, "ItemId", key) then
			filtered_item_weights[key] = item_weights[key]
		end
	end

	if unlocked_cosmetics then
		local cosmetics = table.flat(table.values(unlocked_cosmetics))

		for key, _ in pairs(filtered_item_weights) do
			if table.contains(cosmetics, key) then
				filtered_item_weights[key] = nil
			end
		end
	end

	if table.size(filtered_item_weights) == 0 then
		return nil
	else
		return get_weighted_result(filtered_item_weights)
	end
end

function get_non_duplicate_pose(item_weights, inventory_items, catalog_items_lookup, unlocked_weapon_poses, new_unlocked_weapon_poses)
	local filtered_item_weights = {}

	for key, _ in pairs(item_weights) do
		local item = catalog_items_lookup[key]
		local item_custom_data = item.CustomData
		local parent_item_key = item_custom_data.parent

		if has_inventory_item(inventory_items, parent_item_key) and not table.find(new_unlocked_weapon_poses, key) then
			filtered_item_weights[key] = item_weights[key]
		end
	end

	if unlocked_weapon_poses then
		for key, _ in pairs(filtered_item_weights) do
			local item = catalog_items_lookup[key]
			local custom_data = item.CustomData
			local pose_name = custom_data.name

			if table.contains(unlocked_weapon_poses, pose_name) then
				filtered_item_weights[key] = nil
			end
		end
	end

	if table.size(filtered_item_weights) == 0 then
		return nil
	else
		return get_weighted_result(filtered_item_weights)
	end
end

function get_rarity_weights_from_level(rarity_weights, hero_level)
	local rarity_weights_from_level = {}

	for i = 1, #rarity_weights do
		local weight = rarity_weights[i]
		local rarity = weight.name
		local weight_constraints = weight.weight_constraints
		local level_constraints = weight.level_constraints
		local min_weight = weight_constraints[1]
		local max_weight = weight_constraints[2]
		local min_level = level_constraints[1]
		local max_level = level_constraints[2]

		if hero_level < min_level then
			rarity_weights_from_level[rarity] = 0
		elseif max_level <= hero_level then
			rarity_weights_from_level[rarity] = max_weight
		elseif max_level == min_level then
			rarity_weights_from_level[rarity] = max_weight
		else
			local lerp_amount = (hero_level - min_level) / (max_level - min_level)
			local lerped_weight = math.lerp(min_weight, max_weight, lerp_amount)

			rarity_weights_from_level[rarity] = lerped_weight
		end
	end

	return rarity_weights_from_level
end

function calculate_current_power_level(data)
	local keys = {
		"best_melee_pl",
		"best_ranged_pl",
		"best_trinket_pl",
		"best_necklace_pl",
		"best_ring_pl",
	}

	if not data then
		local request = {
			PlayFabId = currentPlayerId,
			Keys = keys,
		}
		local user_data_result = server.GetUserInternalData(request)

		data = user_data_result.Data
	end

	local best_power_levels = {}
	local total_best_power_level = 0

	for key, _ in pairs(data) do
		local value = tonumber(data[key].Value)

		total_best_power_level = total_best_power_level + value
		best_power_levels[key] = value
	end

	local average = math.round(total_best_power_level / #keys)

	return {
		average,
		best_power_levels,
	}
end

function generate_equipment(item_name, item_catalog_data, rarity_weights, power_level_boundaries, current_power_level, property_tables, trait_tables, weapon_skin_data, existing_unlocked_weapon_skins)
	local data = {}
	local rarity = get_weighted_result(rarity_weights)
	local power_level = get_item_power_level(rarity, power_level_boundaries, current_power_level)

	data.rarity = rarity
	data.power_level = power_level

	if item_catalog_data then
		local properties = get_item_properties(item_catalog_data, rarity, property_tables)

		if properties then
			data.properties = properties
		end

		local traits = get_item_traits(item_catalog_data, rarity, trait_tables)

		if traits then
			data.traits = traits
		end

		local skin = get_item_skin(item_catalog_data, rarity, weapon_skin_data, existing_unlocked_weapon_skins)

		if not skin and weapon_skin_data.default_skins then
			skin = weapon_skin_data.default_skins[item_name]
		end

		if skin then
			data.skin = skin
		end
	end

	local item_grant = {
		PlayFabId = currentPlayerId,
		ItemId = item_name,
		Data = data,
	}

	return {
		item_grant,
		power_level,
		rarity,
	}
end

function generate_deed(item_name, item_catalog_data, deed_data)
	local data = {}
	local level_list = deed_data.default_levels

	if item_catalog_data.level_keys then
		level_list = item_catalog_data.level_keys
	end

	local level_idx = get_random_int(1, #level_list)
	local level_key = level_list[level_idx]

	data.level_key = level_key

	local difficulties = item_catalog_data.difficulties
	local diff_idx = get_random_int(1, #difficulties)
	local difficulty = difficulties[diff_idx]

	data.difficulty = difficulty

	local item_grant = {
		PlayFabId = currentPlayerId,
		ItemId = item_name,
		Data = data,
	}

	return item_grant
end

function pseudo_random_modify_weights(_table, pseudo_random_tables, pseudo_random_player_data)
	local return_table = {}

	for key, weight in pairs(_table) do
		for pdr_type, _ in pairs(pseudo_random_tables) do
			local pdr_slot_types = pseudo_random_tables[pdr_type].slot_types

			if table.index_of(pdr_slot_types, key) >= 0 then
				local weight_mod = pseudo_random_player_data[pdr_type]

				weight_mod = weight_mod or 0
				weight = weight + weight_mod
			end
		end

		return_table[key] = weight
	end

	return return_table
end

function get_weighted_result(table)
	local total_weight = 0

	for _, weight in pairs(table) do
		total_weight = total_weight + weight
	end

	local multiplier = 1 / total_weight
	local random_amount = math.random()
	local accumulated_weight = 0

	for key, weight in pairs(table) do
		accumulated_weight = accumulated_weight + weight * multiplier

		if random_amount < accumulated_weight then
			return key
		end
	end
end

function get_item_catalog_data(item_name, catalog_items)
	for i = 1, #catalog_items do
		local catalog_item = catalog_items[i]

		if catalog_item.ItemId == item_name then
			return catalog_item.CustomData
		end
	end
end

function get_item_properties(itemCatalogData, rarity, propertyTables, currentProperties, keepExistingProperties)
	local propertyTableName = itemCatalogData.property_table_name

	if not propertyTableName then
		return
	end

	local propertyConfigs = propertyTables[propertyTableName][rarity]

	if not propertyConfigs then
		return
	end

	local currentPropertiesParsed = currentProperties and cjson.decode(currentProperties) or {}
	local propertyNames

	if #propertyConfigs > 1 then
		local propertyPairs = {}

		for i = 1, #propertyConfigs do
			propertyPairs[#propertyPairs + 1] = string.split(propertyConfigs[i], ",")
		end

		if keepExistingProperties then
			local filtieredProperties = {}

			for i = 1, #propertyPairs do
				local propPair = propertyPairs[i]
				local everyMatch = true

				for key, _ in pairs(currentPropertiesParsed) do
					if not table.contains(propPair, key) then
						everyMatch = false

						break
					end
				end

				if everyMatch then
					filtieredProperties[#filtieredProperties + 1] = propPair
				end
			end

			table.shuffle(filtieredProperties)

			propertyNames = table.random(filtieredProperties)
		else
			propertyNames = table.random(propertyPairs)
		end
	else
		propertyNames = propertyConfigs[1].split(",")
	end

	local properties = {}

	for i = 1, #propertyNames do
		local name = propertyNames[i]

		if rarity == "unique" then
			properties[name] = 1
		else
			local value

			if keepExistingProperties then
				value = currentPropertiesParsed[name] or math.random(1, 10) / 10
			else
				value = math.random(1, 10) / 10
			end

			properties[name] = value
		end
	end

	return cjson.encode(properties)
end

function get_item_traits(item_catalog_data, rarity, trait_tables)
	local trait_table_name = item_catalog_data.trait_table_name

	if trait_table_name and (rarity == "exotic" or rarity == "unique") then
		local trait_configs = trait_tables[trait_table_name]

		if trait_configs then
			local index = get_random_int(1, #trait_configs)
			local config = trait_configs[index]
			local trait_names = string.split_deprecated(config, ",")
			local traits = {}

			for i = 1, #trait_names do
				local name = trait_names[i]

				traits[i] = name
			end

			return JSON.stringify(traits)
		end
	end
end

function get_item_skin(item_catalog_data, rarity, weapon_skin_data, unlocked_weapon_skins)
	local skin_combination_table_name = item_catalog_data.skin_combination_table

	if skin_combination_table_name then
		local skin_combinations = weapon_skin_data.skin_combinations
		local skin_weights = weapon_skin_data.skin_weights

		if skin_combinations then
			local skins_by_rarity = skin_combinations[skin_combination_table_name]

			if skins_by_rarity then
				local skins = skins_by_rarity[rarity]

				if skins then
					local chance = skin_weights[rarity]
					local random_value = get_random_int(1, 100)

					if random_value <= chance then
						if rarity == "unique" and unlocked_weapon_skins then
							local not_owned_weapon_skins = table.filter(skins, function (key, value)
								return not table.contains(unlocked_weapon_skins, key)
							end)

							if #not_owned_weapon_skins > 0 then
								local index = get_random_int(1, #not_owned_weapon_skins)

								return not_owned_weapon_skins[index]
							end
						end

						local index = get_random_int(1, #skins)

						return skins[index]
					end
				end
			end
		end
	end
end

function get_item_power_level(rarity, power_level_boundaries, current_power_level)
	local min_power_level_available = tonumber(power_level_boundaries[1])
	local max_power_level_available = tonumber(power_level_boundaries[2])
	local max_power_level = 300
	local max_power_level_upgrades = math.max(math.round((max_power_level - current_power_level) / 20), 5)
	local max_power_level_downgrades = 5
	local steps = max_power_level_upgrades + max_power_level_downgrades
	local power_level = current_power_level + (math.floor(get_random_int(0, steps)) - max_power_level_downgrades)

	if rarity == "unique" then
		power_level = max_power_level_available
	elseif power_level <= min_power_level_available then
		power_level = min_power_level_available
	elseif max_power_level_available <= power_level then
		power_level = max_power_level_available
	end

	return power_level
end

function get_random_int(min, max)
	min = math.ceil(min)
	max = math.floor(max)

	return math.floor(math.random() * (max - min + 1)) + min
end

function has_inventory_item(inventory_items, item_id, required_custom_data)
	for i = 1, #inventory_items do
		local item = inventory_items[i]
		local id = item.ItemId
		local custom_data = item.CustomData

		if item_id == id then
			if not required_custom_data then
				return item
			elseif custom_data then
				local same_data = true

				for key, required_value in pairs(required_custom_data) do
					local value = custom_data[key]

					if not value or tostring(value) ~= tostring(required_value) then
						same_data = false
					end
				end

				if same_data then
					return item
				end
			end
		end
	end
end

function get_inventory_item_from_item_id(inventory_items, item_id)
	for i = 1, #inventory_items do
		local item = inventory_items[i]
		local id = item.ItemId

		if item_id == id then
			return item
		end
	end
end

function get_inventory_items(player_id)
	local request = {
		PlayFabId = player_id,
	}
	local inventory_result = server.GetUserInventory(request)
	local inventory_items = inventory_result.Inventory

	return inventory_items
end

function get_virtual_currency(player_id)
	local request = {
		PlayFabId = player_id,
	}
	local inventory_result = server.GetUserInventory(request)
	local virtual_currency = inventory_result.VirtualCurrency

	return virtual_currency
end

function get_inventory_and_catalog_items(player_id)
	local inventory_request = {
		PlayFabId = player_id,
	}
	local inventory_result = server.GetUserInventory(inventory_request)
	local inventory_items = inventory_result.Inventory
	local virtual_currency = inventory_result.VirtualCurrency
	local catalog_request = {}
	local catalog_item_result = server.GetCatalogItems(catalog_request)
	local catalog_items = catalog_item_result.Catalog

	return {
		inventory_items,
		catalog_items,
		virtual_currency,
	}
end

function get_hero_and_prestige_level(hero_name, experience_levels, experience, prestige_level)
	if experience == nil and prestige_level == nil then
		local keys = {
			hero_name .. "_experience",
			hero_name .. "_prestige",
		}
		local user_data_result = server.GetUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Keys = keys,
		})

		experience = user_data_result.Data[keys[1]] and tonumber(user_data_result.Data[keys[1]].Value) or 0
		prestige_level = user_data_result.Data[keys[2]] and tonumber(user_data_result.Data[keys[2]].Value) or 0
	end

	local level = calculate_level_from_experience(experience, experience_levels)

	return {
		level,
		prestige_level,
	}
end

function calculate_level_from_experience(experience, experience_levels)
	local total_experience = 0
	local num_levels = #experience_levels
	local level

	for i = 1, #experience_levels do
		local required_experience = experience_levels[i]

		total_experience = total_experience + required_experience

		if experience < total_experience then
			level = i - 1

			break
		end
	end

	if not level then
		local excess_exp = experience - total_experience
		local excess_level_exp = experience_levels[LEVEL_USED_FOR_POOL_LEVELS]
		local bonus_levels = math.floor(excess_exp / excess_level_exp)

		level = num_levels + bonus_levels
	end

	return level
end

function max_experience(experience_levels)
	local xp_max = 0

	for i = 1, #experience_levels do
		xp_max = xp_max + experience_levels[i]
	end

	return xp_max
end

function getExperienceKeys()
	local experienceKeys = {}
	local experiencePoolKeys = {}

	for i = 1, #HERO_NAMES do
		experienceKeys[i] = HERO_NAMES[i] .. "_experience"
		experiencePoolKeys[i] = HERO_NAMES[i] .. "_experience_pool"
	end

	return experienceKeys, experiencePoolKeys, HERO_NAMES
end

function calculateLevelFromExperience(experience, experienceLevels)
	local totalExperience = 0
	local numLevels = #experienceLevels
	local level

	for i = 1, numLevels do
		local requiredExperience = experienceLevels[i]

		totalExperience = totalExperience + requiredExperience

		if experience < totalExperience then
			level = i - 1

			break
		end
	end

	if level == nil then
		local excessExp = experience - totalExperience
		local lastLevelExp = experienceLevels[LEVEL_USED_FOR_POOL_LEVELS]
		local bonusLevels = math.floor(excessExp / lastLevelExp)

		level = numLevels + bonusLevels
	end

	return level
end

function calculateRewardLevel(userData, experienceLevels, experienceKeys, poolKeys)
	local highestLevel = 0
	local spilloverLevels = 0

	for i = 1, #experienceKeys do
		local experienceKey = experienceKeys[i]
		local poolKey = poolKeys[i]
		local heroExperience = (userData[experienceKey] or 0) + (userData[poolKey] or 0)
		local heroLevel = calculateLevelFromExperience(heroExperience, experienceLevels)

		highestLevel = math.clamp(heroLevel, highestLevel, LEVEL_USED_FOR_POOL_LEVELS)
		spilloverLevels = spilloverLevels + math.max(0, heroLevel - LEVEL_USED_FOR_POOL_LEVELS)
	end

	return highestLevel + spilloverLevels
end

function calculatePowerLevelFromPivotData(data, level, easingFunc, invEasingFunc)
	local min = data.min
	local max = data.max
	local pivotPower = data.pivot_power
	local pivotLevel = data.pivot_level
	local easingPower = data.easing_power
	local raw_level = level

	level = math.min(level, LEVEL_USED_FOR_POOL_LEVELS)

	local powerPivotT = math.max(math.inv_lerp(min, max, pivotPower), 0)
	local eased_max = max

	if powerPivotT > 1 then
		eased_max = pivotPower
		powerPivotT = 1 / powerPivotT
	end

	local pivot_mult = invEasingFunc(powerPivotT)
	local levelPivotT = math.inv_lerp(1, pivotLevel, level)
	local levelAndPowerPivotT = math.max(levelPivotT * pivot_mult, 0)
	local eased = easingFunc(levelAndPowerPivotT)

	eased = math.lerp(0, eased_max - min, eased) + min

	if levelPivotT > 1 then
		if max < pivotPower then
			eased = max
		else
			eased = math.max(eased, pivotPower)
		end
	else
		local un_eased = math.lerp(0, math.min(max, pivotPower) - min, levelPivotT) + min

		eased = eased + (un_eased - eased) * (1 - easingPower)
	end

	eased = math.clamp(eased, min, max)

	local overflow_pl = data.raise_by_overflow_level

	if overflow_pl then
		eased = eased + math.max(0, overflow_pl * (raw_level - LEVEL_USED_FOR_POOL_LEVELS))
	end

	local absoluteMax = max

	return eased, absoluteMax
end

function calculatePowerLevelRange(level, powerLevelData, pivotData)
	local low = pivotData.low
	local hi = pivotData.hi
	local easingFuncName = powerLevelData.easing_function
	local invEasingFuncName = powerLevelData.inverse_easing_function
	local easingFunc = math[easingFuncName]

	fassert(easingFunc, "Invalid easing function name '%s'", easingFuncName)

	local invEasingFunc = math[invEasingFuncName]

	fassert(invEasingFunc, "Invalid inverse easing function name '%s'", invEasingFuncName)

	local maxValue, absoluteMax = calculatePowerLevelFromPivotData(hi, level, easingFunc, invEasingFunc)
	local minValue, _ = calculatePowerLevelFromPivotData(low, level, easingFunc, invEasingFunc)

	minValue = math.min(minValue, maxValue)

	return minValue, maxValue, absoluteMax
end

function generateChest(itemName, chestInventory, heroLevel, amount)
	fassert(heroLevel, "Missing heroLevel")
	fassert(chestInventory, "Missing chestInventory")

	amount = amount or 1

	local data = chestInventory[itemName] or {}

	data["level_" .. heroLevel] = (data["level_" .. heroLevel] or 0) + amount
	chestInventory[itemName] = data

	return {
		ItemId = itemName,
		PlayFabId = currentPlayerId,
	}, chestInventory
end

local Crafting

Crafting = class()

Crafting.init = function (self, args)
	self.changes = {
		newWeaponSkins = {},
	}

	self:_fetchTitleInternalData()
	self:_fetchUserReadOnlyData()
	self:_fetchUserInternalData()
	self:_fetchUserInventory()
	self:_fetchCatalogItemsLookup()
end

Crafting._fetchTitleInternalData = function (self)
	if self.titleData then
		return
	end

	local result = server.GetTitleInternalData({
		Keys = {
			"power_level_data",
			"rarity_tables",
			"loot_tables",
			"property_tables",
			"trait_tables",
			"weapon_skin_data",
			"item_craft_data",
			"experience_levels",
			"salvage_data",
		},
	})
	local data = result.Data
	local rarityTables = parseTitleData(result.Data, "rarity_tables", TYPES_LOOKUP.JSON)
	local powerLevelData = parseTitleData(data, "power_level_data", TYPES_LOOKUP.JSON)
	local lootTables = parseTitleData(data, "loot_tables", TYPES_LOOKUP.JSON)
	local propertyTables = parseTitleData(data, "property_tables", TYPES_LOOKUP.JSON)
	local traitTables = parseTitleData(data, "trait_tables", TYPES_LOOKUP.JSON)
	local weaponSkinData = parseTitleData(data, "weapon_skin_data", TYPES_LOOKUP.JSON)
	local experienceLevels = parseTitleData(data, "experience_levels", TYPES_LOOKUP.JSON)
	local salvageData = parseTitleData(data, "salvage_data", TYPES_LOOKUP.JSON)
	local itemCraftData = parseTitleData(data, "item_craft_data", TYPES_LOOKUP.JSON)

	self.titleData = {
		rarityTables = rarityTables,
		powerLevelData = powerLevelData,
		lootTables = lootTables,
		propertyTables = propertyTables,
		traitTables = traitTables,
		weaponSkinData = weaponSkinData,
		experienceLevels = experienceLevels,
		salvageData = salvageData,
		itemCraftData = itemCraftData,
	}
end

Crafting._fetchUserReadOnlyData = function (self)
	if self.userReadOnlyData then
		return
	end

	local keys = {
		"unlocked_weapon_skins",
		"active_dlcs",
		"reward_hero_level",
	}
	local result = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = keys,
	})
	local data = result.Data
	local unlockedWeaponSkins = parseUserData(data, "unlocked_weapon_skins", TYPES_LOOKUP.JSON)
	local activeDlcs = parseUserData(data, "active_dlcs", TYPES_LOOKUP.JSON)
	local rewardHeroLevel = parseUserData(data, "reward_hero_level", TYPES_LOOKUP.NUMBER)

	self.userReadOnlyData = {
		unlockedWeaponSkins = unlockedWeaponSkins,
		activeDlcs = activeDlcs,
		rewardHeroLevel = rewardHeroLevel,
	}
end

Crafting._fetchUserInternalData = function (self)
	if self.userInternalData then
		return
	end

	local response = server.GetUserInternalData({
		PlayFabId = currentPlayerId,
		Keys = {
			"best_melee_pl",
			"best_necklace_pl",
			"best_ranged_pl",
			"best_ring_pl",
			"best_trinket_pl",
		},
	})

	self.userInternalData = {
		bestPowerLevel = {
			melee = parseUserData(response.Data, "best_melee_pl", TYPES_LOOKUP.NUMBER),
			ranged = parseUserData(response.Data, "best_ranged_pl", TYPES_LOOKUP.NUMBER),
			ring = parseUserData(response.Data, "best_ring_pl", TYPES_LOOKUP.NUMBER),
			necklace = parseUserData(response.Data, "best_necklace_pl", TYPES_LOOKUP.NUMBER),
			trinket = parseUserData(response.Data, "best_trinket_pl", TYPES_LOOKUP.NUMBER),
		},
	}
end

Crafting._fetchUserInventory = function (self)
	if self.inventory then
		return
	end

	self.inventory = get_inventory_items()
end

Crafting._fetchCatalogItemsLookup = function (self)
	if self.catalogItemsLookup then
		return self.catalogItemsLookup
	end

	self.catalogItemsLookup = server.GetCatalogItemsLookup()
end

Crafting._calculateNewBestPowerLevels = function (self, itemGrants)
	local bestPowerLevel = self.userInternalData.bestPowerLevel
	local newPowerLevelData = {}

	for i = 1, #itemGrants do
		local x = itemGrants[i]
		local customData = x.CustomData

		if customData and customData.power_level then
			local itemId = x.ItemId
			local catalogItem = self.catalogItemsLookup[itemId]
			local slotType = catalogItem.CustomData.slot_type
			local currentBestPowerLevel = bestPowerLevel[slotType]

			fassert(currentBestPowerLevel ~= nil, "Tried to update best power level for slot '%s' from item '%s'", slotType, itemId)

			local powerLevel = customData.power_level

			if currentBestPowerLevel < powerLevel then
				newPowerLevelData["best_" .. slotType .. "_pl"] = powerLevel
				bestPowerLevel[slotType] = powerLevel
			end
		end
	end

	return newPowerLevelData
end

Crafting._findInventoryItem = function (self, itemInstanceId)
	local inventory = self.inventory

	for i = 1, #inventory do
		local inventoryItem = inventory[i]

		if inventoryItem.ItemInstanceId == itemInstanceId then
			return inventoryItem
		end
	end
end

Crafting._sortAndFilterCraftingItems = function (self, items)
	local equipmentSlots = {
		melee = true,
		necklace = true,
		ranged = true,
		ring = true,
		trinket = true,
	}
	local equipmentItems = {}
	local craftingMaterials = {}

	for i = 1, #items do
		local itemData = items[i]
		local item = self:_findInventoryItem(itemData.backend_id)

		fassert(item, "Failed to find item '%s' from inventory", itemData.backend_id)
		fassert(itemData.amount <= item.RemainingUses, "Tried to craft with insufficient '%s' materials. Has %s, Expected %s", item.ItemId, item.RemainingUses, itemData.amount)

		local itemName = item.ItemId

		fassert(not itemName:starts_with("vs_"), "Tried to craft versus item")

		local catalogItem = self.catalogItemsLookup[itemName]

		fassert(catalogItem, "Failed to find catalog item for item '%s'", itemName)

		local customData = catalogItem.CustomData

		if customData.mechanisms then
			fassert(not table.contains(customData.mechanisms, "versus"), "Tried to craft versus item")
		end

		local slotType = customData.slot_type

		if equipmentSlots[slotType] then
			equipmentItems[#equipmentItems + 1] = item
		elseif slotType == "crafting_material" then
			craftingMaterials[#craftingMaterials + 1] = {
				inventoryItem = item,
				amount = itemData.amount,
			}
		else
			fassert(false, "Unsupported slot_type '%s' for item '%s'", slotType, itemName)
		end
	end

	return equipmentItems, craftingMaterials
end

Crafting._checkItemAvailability = function (self, itemName)
	local catalogItem = self.catalogItemsLookup[itemName]
	local customData = catalogItem.CustomData
	local slotType = customData.slot_type

	if slotType ~= "melee" and slotType ~= "ranged" then
		return true
	end

	local isDlcItem = customData.required_dlc ~= nil

	if isDlcItem and not table.contains(self.userReadOnlyData.activeDlcs, customData.required_dlc) then
		return false
	end

	return table.find_by_key(self.inventory, "ItemId", itemName) ~= nil
end

Crafting._generateEquipment = function (self, itemName, rarityWeights, existingProperties, existingTraits)
	local powerLevelData = self.titleData.powerLevelData
	local propertyTables = self.titleData.propertyTables
	local traitTables = self.titleData.traitTables
	local weaponSkinData = self.titleData.weaponSkinData
	local rewardHeroLevel = self.userReadOnlyData.rewardHeroLevel
	local unlockedWeaponSkins = self.userReadOnlyData.unlockedWeaponSkins
	local catalogItem = self.catalogItemsLookup[itemName]
	local catalogCustomData = catalogItem.CustomData
	local rarity = get_weighted_result(rarityWeights)
	local pivotTableName = powerLevelData.power_level_tables.crafting
	local pivotTable = powerLevelData.pivots[pivotTableName]
	local min, max, absoluteMax = calculatePowerLevelRange(rewardHeroLevel, powerLevelData, pivotTable)
	local powerLevel = rarity == "unique" and math.round(math.min(max, absoluteMax)) or math.floor(math.min(absoluteMax, math.random() * (max - min + 1) + min))
	local customData = {
		rarity = rarity,
		power_level = powerLevel,
	}
	local properties = get_item_properties(catalogCustomData, rarity, propertyTables, existingProperties, true)

	if properties then
		customData.properties = properties
	end

	local traits = get_item_traits(catalogCustomData, rarity, traitTables)

	if traits then
		customData.traits = traits
	end

	local skin = get_item_skin(catalogItem.CustomData, rarity, weaponSkinData, unlockedWeaponSkins)

	if skin == nil and weaponSkinData.default_skins then
		skin = weaponSkinData.default_skins[itemName]
	end

	if skin then
		customData.skin = skin

		if not table.contains(unlockedWeaponSkins, skin) then
			self.userReadOnlyData.unlockedWeaponSkins[#self.userReadOnlyData.unlockedWeaponSkins + 1] = skin
			self.changes.newWeaponSkins[#self.changes.newWeaponSkins + 1] = skin
		end
	end

	return {
		PlayFabId = currentPlayerId,
		ItemId = itemName,
		Data = customData,
	}
end

Crafting._getItemNameFromSlotWeights = function (self, weights, heroName)
	local lootTables = self.titleData.lootTables
	local slot = get_weighted_result(weights)
	local heroLootTable = lootTables[heroName]

	fassert(heroLootTable, "Failed to get loot table for hero '%s'", heroName)

	local itemWeights = heroLootTable[slot]

	fassert(itemWeights, "Failed to get item weights for slot '%s' for hero '%s'", slot, heroName)

	local itemName

	repeat
		local newItem = get_weighted_result(itemWeights)

		fassert("Failed to get itemName from weights for slot '%s'", slot)

		local itemIsAvailable = self:_checkItemAvailability(newItem)

		if itemIsAvailable then
			itemName = newItem
		else
			heroLootTable[slot][newItem] = nil
		end
	until itemName

	return itemName
end

Crafting._reRollItemData = function (self, item, dataName)
	local itemCustomData = item.CustomData
	local catalogItem = self.catalogItemsLookup[item.ItemId]
	local catalogCustomData = catalogItem.CustomData
	local rarity = item.CustomData.rarity
	local newData

	if dataName == "property" then
		newData = get_item_properties(catalogCustomData, rarity, self.titleData.propertyTables, itemCustomData.properties, false)
	else
		newData = get_item_traits(catalogCustomData, rarity, self.titleData.traitTables)
	end

	fassert(newData, "Failed to reroll %s on '%s'", dataName, item.ItemId)

	itemCustomData[dataName == "property" and "properties" or "traits"] = newData
	item.CustomData = itemCustomData

	server.UpdateUserInventoryItemCustomData({
		PlayFabId = currentPlayerId,
		ItemInstanceId = item.ItemInstanceId,
		Data = item.CustomData,
	})

	return item
end

Crafting._grantItems = function (self, data, finalRetry)
	local items = {}
	local extraAmount = {}

	for i = 1, #data do
		local x = data[i]

		items[#items + 1] = x.item

		if x.amount and x.amount > 1 then
			extraAmount[x.item.ItemId] = x.amount - 1
		end
	end

	local newUserInternalData = self:_calculateNewBestPowerLevels(items)
	local grantedItems = {}
	local result = server.GrantItemsToUsers({
		ItemGrants = items,
	})

	for i = 1, #result.ItemGrantResults do
		local itemResult = result.ItemGrantResults[i]
		local amount = extraAmount[itemResult.ItemId]

		if amount then
			server.ModifyItemUses({
				PlayFabId = currentPlayerId,
				ItemInstanceId = itemResult.ItemInstanceId,
				UsesToAdd = amount,
			})

			itemResult.RemainingUses = itemResult.RemainingUses + amount
			itemResult.UsesIncrementedBy = itemResult.UsesIncrementedBy + amount
		end

		grantedItems[#grantedItems + 1] = itemResult
	end

	local newUserReadOnlyData = {}
	local newWeaponSkins = self.changes.newWeaponSkins

	if #newWeaponSkins > 0 then
		newUserReadOnlyData.unlocked_weapon_skins = cjson.encode(self.userReadOnlyData.unlockedWeaponSkins)
	end

	if not table.is_empty(newUserReadOnlyData) then
		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = newUserReadOnlyData,
		})
	end

	if not table.is_empty(newUserInternalData) then
		server.UpdateUserInternalData({
			PlayFabId = currentPlayerId,
			Data = newUserInternalData,
		})
	end

	return grantedItems
end

Crafting._findCraftingMaterial = function (self, craftingMaterials, itemId)
	for i = 1, #craftingMaterials do
		local craftingMaterial = craftingMaterials[i]

		if craftingMaterial.inventoryItem.ItemId == itemId then
			return craftingMaterial
		end
	end
end

Crafting._validateRecipe = function (self, recipe, craftingMaterials, equipments)
	local craftingMaterialsRecipe = recipe.crafting_materials

	if craftingMaterialsRecipe then
		for requiredItem, requiredAmount in pairs(craftingMaterialsRecipe) do
			local data = self:_findCraftingMaterial(craftingMaterials, requiredItem)

			fassert(data, "Failed to find required crafting material '%s' for crafting", requiredItem)
			fassert(data.amount == requiredAmount, "Tried to craft with invalid amount of '%s'. Sent '%s', required '%s'", requiredItem, data.amount, requiredAmount)
			fassert(data.inventoryItem.RemainingUses >= data.amount, "Tried to craft without having the required amount of materials of '%s'. Have '%s', required '%s'", requiredItem, data.amount, requiredAmount)
		end

		local first_equipment = equipments and equipments[1]

		for i = 1, #craftingMaterials do
			local x = craftingMaterials[i]

			fassert(x.inventoryItem.ItemId ~= "crafting_material_dust_4" or self.userReadOnlyData.rewardHeroLevel >= LEVEL_USED_FOR_POOL_LEVELS, "Tried to craft item %s that requires red dust while not level %s or above", first_equipment and first_equipment.ItemId, LEVEL_USED_FOR_POOL_LEVELS)
			fassert(craftingMaterialsRecipe[x.inventoryItem.ItemId], "Tried to craft while using the wrong item '%s' for the recipe", x.inventoryItem.ItemId)
		end
	end

	local equipmentRecipe = recipe.equipment

	if equipmentRecipe and not table.is_empty(equipmentRecipe) then
		for i = 1, #equipments do
			local equipment = equipments[i]

			fassert(equipment, "Tried to craft without providing a equipment item")
			fassert(equipmentRecipe.rarity == nil or table.contains(equipmentRecipe.rarity, equipment.CustomData.rarity), "Tried to craft using a equipment item with rarity '%s'. Expected '%s'", equipment.CustomData.rarity, cjson.encode(equipmentRecipe.rarity))

			local catalogItem = self.catalogItemsLookup[equipment.ItemId]

			fassert(equipmentRecipe.slot_type == nil or table.contains(equipmentRecipe.slot_type, catalogItem.CustomData.slot_type), "Tried to craft using a equipment item with slot_type '%s'. Expected '%s'", catalogItem.CustomData.slot_type, cjson.encode(equipmentRecipe.slot_type))
		end
	end
end

Crafting._consumeItems = function (self, items)
	local consumedItems = {}

	for i = 1, #items do
		local data = items[i]
		local consumeResult = server.ConsumeItem({
			PlayFabId = currentPlayerId,
			ItemInstanceId = data.inventoryItem.ItemInstanceId,
			ConsumeCount = data.amount,
		})

		consumedItems[#consumedItems + 1] = consumeResult
	end

	return consumedItems
end

Crafting.craftSpecificItem = function (self, args)
	local equipments, craftingMaterials = self:_sortAndFilterCraftingItems(args.item_backend_ids_and_amounts)
	local equipment = equipments[1]
	local catalogItem = self.catalogItemsLookup[equipment.ItemId]
	local slotType = catalogItem.CustomData.slot_type
	local recipe = (slotType == "melee" or slotType == "ranged") and "craft_weapon" or "craft_jewellery"

	self:_validateRecipe(self.titleData.itemCraftData.recipies[recipe], craftingMaterials, equipments)

	local rarityWeights = self.titleData.rarityTables.crafting
	local item = self:_generateEquipment(equipment.ItemId, rarityWeights)

	fassert(item, "Failed to craft new item")

	local grantedItems = self:_grantItems({
		{
			item = item,
		},
	}, args.final_retry)
	local consumedItems = self:_consumeItems(craftingMaterials)

	write_player_event(currentPlayerId, EVENT_NAMES.CRAFT_SPECIFIC_ITEM_RESULTS, {
		ItemGrantResults = grantedItems,
		ConsumedItems = consumedItems,
		unlocked_weapon_skins = self.changes.newWeaponSkins,
	})

	return {
		consumed_items = consumedItems,
		items = grantedItems,
	}
end

Crafting.craftRandomItem = function (self, args)
	local _, craftingMaterials = self:_sortAndFilterCraftingItems(args.item_backend_ids_and_amounts)

	self:_validateRecipe(self.titleData.itemCraftData.recipies.craft_random, craftingMaterials)

	local equipmentWeights = {
		melee = 1,
		necklace = 1,
		ranged = 1,
		ring = 1,
		trinket = 1,
	}
	local itemName = self:_getItemNameFromSlotWeights(equipmentWeights, args.hero_name)
	local rarityWeights = self.titleData.rarityTables.crafting
	local item = self:_generateEquipment(itemName, rarityWeights)

	fassert(item, "Failed to craft new item")

	local grantedItems = self:_grantItems({
		{
			item = item,
		},
	}, args.final_retry)
	local consumedItems = self:_consumeItems(craftingMaterials)

	write_player_event(currentPlayerId, EVENT_NAMES.CRAFT_ITEM_OF_RANDOM_TYPE_RESULTS, {
		ItemGrantResults = grantedItems,
		ConsumedItems = consumedItems,
		unlocked_weapon_skins = self.changes.newWeaponSkins,
	})

	return {
		consumed_items = consumedItems,
		items = grantedItems,
	}
end

Crafting.rerollProperties = function (self, args)
	local equipments, craftingMaterials = self:_sortAndFilterCraftingItems(args.item_backend_ids_and_amounts)

	self:_validateRecipe(self.titleData.itemCraftData.recipies.reroll_properties, craftingMaterials, equipments)

	local equipment = equipments[1]
	local modifiedItem = self:_reRollItemData(equipment, "property")
	local consumedItems = self:_consumeItems(craftingMaterials)

	return {
		consumed_items = consumedItems,
		modified_items = {
			modifiedItem,
		},
	}
end

Crafting.rerollTraits = function (self, args)
	local equipments, craftingMaterials = self:_sortAndFilterCraftingItems(args.item_backend_ids_and_amounts)

	self:_validateRecipe(self.titleData.itemCraftData.recipies.reroll_traits, craftingMaterials, equipments)

	local equipment = equipments[1]
	local modifiedItem = self:_reRollItemData(equipment, "trait")
	local consumedItems = self:_consumeItems(craftingMaterials)

	return {
		consumed_items = consumedItems,
		modified_items = {
			modifiedItem,
		},
	}
end

Crafting.salvageItems = function (self, args)
	local equipments = self:_sortAndFilterCraftingItems(args.item_backend_ids_and_amounts)

	self:_validateRecipe(self.titleData.itemCraftData.recipies.salvage, nil, equipments)

	local materialsToGrant = {}

	for i = 1, #equipments do
		local item = equipments[i]
		local customData = item.CustomData
		local catalogItem = self.catalogItemsLookup[item.ItemId]
		local slotType = catalogItem.CustomData.slot_type
		local materialsPerSlotType = self.titleData.salvageData.materials_from_slot_type[slotType]

		fassert(materialsPerSlotType, "Failed to find salvage materials for slot_type '%s' from item '%s'", slotType, item.ItemId)

		local rarity = customData.rarity
		local materialsPerRarity = self.titleData.salvageData.materials_from_rarity[rarity]

		if materialsPerRarity then
			add_salvage_materials(materialsPerRarity, materialsToGrant)
		end

		add_salvage_materials(materialsPerSlotType, materialsToGrant)
	end

	fassert(not table.is_empty(materialsToGrant), "Failed to add any salvage materials")

	local itemsToGrant = {}

	for i = 1, #materialsToGrant do
		local key = materialsToGrant[i]

		itemsToGrant[#itemsToGrant + 1] = {
			amount = 1,
			item = {
				PlayFabId = currentPlayerId,
				ItemId = key,
			},
		}
	end

	local grantedItems = self:_grantItems(itemsToGrant)
	local itemsToRevoke = {}

	for i = 1, #equipments do
		local equipment = equipments[i]

		itemsToRevoke[#itemsToRevoke + 1] = {
			PlayFabId = currentPlayerId,
			ItemInstanceId = equipment.ItemInstanceId,
		}
	end

	server.RevokeInventoryItems({
		Items = itemsToRevoke,
	})

	local consumedItems = {}

	for i = 1, #itemsToRevoke do
		consumedItems[#consumedItems + 1] = {
			RemainingUses = 0,
			ItemInstanceId = itemsToRevoke[i].ItemInstanceId,
		}
	end

	write_player_event(currentPlayerId, EVENT_NAMES.CRAFTING_SALVAGE_RESULTS, {
		ConsumedItems = consumedItems,
		ItemGrantResults = grantedItems,
	})

	return {
		items = grantedItems,
		consumed_items = consumedItems,
	}
end

Crafting.upgradeRarity = function (self, args)
	local equipments, craftingMaterials = self:_sortAndFilterCraftingItems(args.item_backend_ids_and_amounts)
	local equipment = equipments[1]
	local rarityUpgrades = self.titleData.itemCraftData.rarity_upgrades
	local newItemRarity = rarityUpgrades[equipment.CustomData.rarity]

	fassert(newItemRarity, "Failed to find next rarity tier for item '%s:%s'", equipment.ItemId, equipment.ItemInstanceId)
	self:_validateRecipe(self.titleData.itemCraftData.recipies.upgrade_item[newItemRarity], craftingMaterials, equipments)

	local rarityWeights = {
		[newItemRarity] = 1,
	}
	local item = self:_generateEquipment(equipment.ItemId, rarityWeights, equipment.CustomData.properties, equipment.CustomData.traits)

	if newItemRarity == "unique" then
		item.Data.traits = equipment.CustomData.traits
		item.Data.power_level = 300
	else
		item.Data.power_level = equipment.CustomData.power_level
	end

	item.Data.skin = equipment.CustomData.skin
	equipment.CustomData = item.Data

	server.UpdateUserInventoryItemCustomData({
		ItemInstanceId = equipment.ItemInstanceId,
		PlayFabId = currentPlayerId,
		Data = equipment.CustomData,
	})

	local consumedItems = self:_consumeItems(craftingMaterials)

	return {
		modified_items = {
			equipment,
		},
		consumed_items = consumedItems,
	}
end

Crafting.downgradeDust = function (self, args)
	local _, craftingMaterials = self:_sortAndFilterCraftingItems(args.item_backend_ids_and_amounts)
	local stackCount = 10
	local materialsToGrant = {}
	local materialsToConsume = {}

	for i = 1, #craftingMaterials do
		local material = craftingMaterials[i]
		local amount_needed = material.amount
		local inventoryItem = material.inventoryItem

		fassert(amount_needed <= inventoryItem.RemainingUses, "Tried to downgrade more dust then is available for '%s:%s'. Has %s, expected %s", inventoryItem.ItemId, inventoryItem.ItemInstanceId, inventoryItem.RemainingUses, amount_needed)

		local recipeData = self.titleData.itemCraftData.recipies.downgrade_material[inventoryItem.ItemId]

		fassert(recipeData, "Failed to find recipe data for '%s'", inventoryItem.ItemId)
		self:_validateRecipe(recipeData.recipe, craftingMaterials)

		local stacks = math.floor(amount_needed / stackCount)
		local dustConsumeAmount = stacks * stackCount

		for j = 1, #recipeData.result do
			local result = recipeData.result[j]
			local mats_to_grant = (materialsToGrant[result.name] or 0) + result.amount

			if result.extra then
				mats_to_grant = mats_to_grant + math.random(result.extra.min, result.extra.max)
			end

			materialsToGrant[result.name] = mats_to_grant
		end

		local consumeAmount = materialsToConsume[material.inventoryItem.ItemId] or 0

		materialsToConsume[material.inventoryItem.ItemId] = consumeAmount + dustConsumeAmount
	end

	local itemsToGrant = {}

	for key, amount in pairs(materialsToGrant) do
		itemsToGrant[#itemsToGrant + 1] = {
			item = {
				PlayFabId = currentPlayerId,
				ItemId = key,
			},
			amount = amount,
		}
	end

	local grantedItems = self:_grantItems(itemsToGrant)
	local itemsToConsume = {}

	for key, amount in pairs(materialsToConsume) do
		local inventoryItem = self:_findCraftingMaterial(craftingMaterials, key)

		itemsToConsume[#itemsToConsume + 1] = inventoryItem
	end

	local consumedItems = self:_consumeItems(itemsToConsume)

	write_player_event(currentPlayerId, EVENT_NAMES.CRAFTING_DOWNGRADE_DUST, {
		ItemGrantResults = grantedItems,
		ConsumedItems = consumedItems,
	})

	return {
		items = grantedItems,
		consumed_items = consumedItems,
	}
end

function add_salvage_materials(materials, item_names)
	for i = 1, #materials do
		local data = materials[i]
		local chance = data.chance or 1
		local max_amount = data.amount or 1
		local name = data.name

		for j = 1, max_amount do
			if chance > math.random() then
				item_names[#item_names + 1] = name
			end
		end
	end
end

function reroll_item_data(item_backend_ids_and_amounts, title_data_table_name, extraction_func, item_data_name)
	local item_lists = get_inventory_and_catalog_items(currentPlayerId)
	local inventory_items = item_lists[1]
	local catalog_items = item_lists[2]
	local get_request = {
		Keys = {
			title_data_table_name,
		},
	}
	local title_data_result = server.GetTitleInternalData(get_request)
	local data_tables = title_data_result.Data[title_data_table_name]
	local items = {}
	local consumed_items = {}
	local modified_items = {}

	for i = 1, #item_backend_ids_and_amounts do
		local instance_id_and_amount = item_backend_ids_and_amounts[i]
		local instance_id = instance_id_and_amount.backend_id
		local amount = instance_id_and_amount.amount
		local consume = true

		for j = 1, #inventory_items do
			local item = inventory_items[j]

			if item.ItemInstanceId == instance_id then
				local item_name = item.ItemId
				local item_catalog_data = get_item_catalog_data(item_name, catalog_items)

				if item_catalog_data and item_catalog_data.property_table_name then
					local rarity = item.CustomData.rarity
					local data = extraction_func(item_catalog_data, rarity, data_tables)

					if data then
						local item_data = {}

						item_data[item_data_name] = data

						local update_request = {
							PlayFabId = currentPlayerId,
							ItemInstanceId = instance_id,
							Data = item_data,
						}

						server.UpdateUserInventoryItemCustomData(update_request)

						item.CustomData[item_data_name] = data
						modified_items[#modified_items + 1] = item
					end

					consume = false
				end

				break
			end
		end

		if consume then
			local consume_request = {
				PlayFabId = currentPlayerId,
				ItemInstanceId = instance_id,
				ConsumeCount = amount,
			}
			local consume_result = server.ConsumeItem(consume_request)

			consumed_items[#consumed_items + 1] = consume_result
		end
	end

	return {
		items,
		consumed_items,
		modified_items,
	}
end

handlers.craftingSalvage = function (args)
	local crafting = Crafting:new(args)

	return crafting:salvageItems(args)
end

handlers.craftingRerollProperties = function (args)
	local crafting = Crafting:new(args)

	return crafting:rerollProperties(args)
end

handlers.craftingRerollTraits = function (args)
	local crafting = Crafting:new(args)

	return crafting:rerollTraits(args)
end

handlers.craftingRandomItem = function (args)
	local crafting = Crafting:new(args)

	return crafting:craftRandomItem(args)
end

handlers.craftingSpecificItem = function (args)
	local crafting = Crafting:new(args)

	return crafting:craftSpecificItem(args)
end

handlers.craftingUpgradeRarity = function (args)
	local crafting = Crafting:new(args)

	return crafting:upgradeRarity(args)
end

handlers.craftingDowngradeDust = function (args)
	local crafting = Crafting:new(args)

	return crafting:downgradeDust(args)
end

handlers.craftingExtractSkin = function (args)
	local item_backend_ids_and_amounts = args.item_backend_ids_and_amounts
	local item_lists = get_inventory_and_catalog_items(currentPlayerId)
	local inventory_items = item_lists[1]
	local catalog_items = item_lists[2]
	local consumed_items = {}
	local modified_items = {}
	local item_grants = {}

	for i = 1, #item_backend_ids_and_amounts do
		local instance_id_and_amount = item_backend_ids_and_amounts[i]
		local instance_id = instance_id_and_amount.backend_id
		local amount = instance_id_and_amount.amount
		local consume = true

		for j = 1, #inventory_items do
			local item = inventory_items[j]

			if item.ItemInstanceId == instance_id then
				local custom_data = item.CustomData

				if custom_data and custom_data.skin then
					local item_name = item.ItemId
					local skin_item_name = item_name .. "_skin"
					local skin_item_data = get_item_catalog_data(skin_item_name, catalog_items)

					if skin_item_data then
						local skin_name = custom_data.skin
						local data = {
							skin = skin_name,
						}

						if custom_data.rarity then
							data.rarity = custom_data.rarity
						end

						local item_grant = {
							PlayFabId = currentPlayerId,
							ItemId = skin_item_name,
							Data = data,
						}

						item_grants[#item_grants + 1] = item_grant

						local keys_to_remove = {
							"skin",
						}
						local request = {
							PlayFabId = currentPlayerId,
							ItemInstanceId = instance_id,
							KeysToRemove = keys_to_remove,
						}

						server.UpdateUserInventoryItemCustomData(request)

						item.CustomData.skin = nil
						modified_items[#modified_items + 1] = item
					end

					consume = false

					break
				end
			end
		end

		if consume then
			local request = {
				PlayFabId = currentPlayerId,
				ItemInstanceId = instance_id,
				ConsumeCount = amount,
			}
			local consume_result = server.ConsumeItem(request)

			consumed_items[#consumed_items + 1] = consume_result
		end
	end

	local request = {
		ItemGrants = item_grants,
	}
	local grant_items_result = server.GrantItemsToUsers(request)

	return {
		items = grant_items_result.ItemGrantResults,
		consumed_items = consumed_items,
		modified_items = modified_items,
	}
end

handlers.craftingApplySkin = function (args)
	local item_backend_ids_and_amounts = args.item_backend_ids_and_amounts
	local item_lists = get_inventory_and_catalog_items(currentPlayerId)
	local inventory_items = item_lists[1]
	local catalog_items = item_lists[2]
	local consumed_items = {}
	local modified_items = {}
	local skin_name

	for i = 1, #item_backend_ids_and_amounts do
		local instance_id_and_amount = item_backend_ids_and_amounts[i]
		local instance_id = instance_id_and_amount.backend_id

		for j = 1, #inventory_items do
			local item = inventory_items[j]
			local item_name = item.ItemId

			if item.ItemInstanceId == instance_id then
				local custom_data = item.CustomData
				local catalog_data = get_item_catalog_data(item_name, catalog_items)

				if custom_data.skin and catalog_data and catalog_data.slot_type == "weapon_skin" then
					skin_name = custom_data.skin

					break
				end
			end
		end
	end

	local slot_types = {
		melee = true,
		ranged = true,
	}

	for i = 1, #item_backend_ids_and_amounts do
		local instance_id_and_amount = item_backend_ids_and_amounts[i]
		local instance_id = instance_id_and_amount.backend_id
		local amount = instance_id_and_amount.amount
		local consume = true

		for j = 1, #inventory_items do
			local item = inventory_items[j]
			local item_name = item.ItemId

			if item.ItemInstanceId == instance_id then
				local catalog_data = get_item_catalog_data(item_name, catalog_items)
				local slot_type = catalog_data.slot_type

				if slot_types[slot_type] then
					local data = {
						skin = skin_name,
					}
					local request = {
						PlayFabId = currentPlayerId,
						ItemInstanceId = instance_id,
						Data = data,
					}

					server.UpdateUserInventoryItemCustomData(request)

					item.CustomData.skin = skin_name
					modified_items[#modified_items + 1] = item
					consume = false

					break
				end
			end
		end

		if consume then
			local request = {
				PlayFabId = currentPlayerId,
				ItemInstanceId = instance_id,
				ConsumeCount = amount,
			}
			local consume_result = server.ConsumeItem(request)

			consumed_items[#consumed_items + 1] = consume_result
		end
	end

	return {
		consumed_items = consumed_items,
		modified_items = modified_items,
	}
end

handlers.craftingApplySkin2 = function (args)
	local item_backend_ids_and_amounts = args.item_backend_ids_and_amounts
	local item_lists = get_inventory_and_catalog_items(currentPlayerId)
	local inventory_items = item_lists[1]
	local catalog_items = item_lists[2]
	local consumed_items = {}
	local modified_items = {}
	local skin_name

	for i = 1, #item_backend_ids_and_amounts do
		local instance_id_and_amount = item_backend_ids_and_amounts[i]

		if instance_id_and_amount.skin_name then
			skin_name = instance_id_and_amount.skin_name

			break
		end
	end

	if not skin_name then
		Application.error(string.format("Skin not found: %s", skin_name))

		return {
			error_message = "skin_not_unlocked",
		}
	end

	local slot_types = {
		melee = true,
		ranged = true,
	}

	for i = 1, #item_backend_ids_and_amounts do
		local instance_id_and_amount = item_backend_ids_and_amounts[i]

		if instance_id_and_amount.backend_id then
			local instance_id = instance_id_and_amount.backend_id
			local amount = instance_id_and_amount.amount
			local consume = true

			for j = 1, #inventory_items do
				local item = inventory_items[j]
				local item_name = item.ItemId

				if item.ItemInstanceId == instance_id then
					local catalog_data = get_item_catalog_data(item_name, catalog_items)
					local slot_type = catalog_data.slot_type

					if slot_types[slot_type] then
						local data = {
							skin = skin_name,
						}
						local request = {
							PlayFabId = currentPlayerId,
							ItemInstanceId = instance_id,
							Data = data,
						}

						server.UpdateUserInventoryItemCustomData(request)

						item.CustomData.skin = skin_name
						modified_items[#modified_items + 1] = item
						consume = false

						break
					end
				end
			end

			if consume then
				local request = {
					PlayFabId = currentPlayerId,
					ItemInstanceId = instance_id,
					ConsumeCount = amount,
				}
				local consume_result = server.ConsumeItem(request)

				consumed_items[#consumed_items + 1] = consume_result
			end
		elseif instance_id_and_amount.skin_name then
			skin_name = instance_id_and_amount.skin_name
		end
	end

	return {
		consumed_items = consumed_items,
		modified_items = modified_items,
	}
end

handlers.submitWeaveScore = function (args)
	return
end

handlers.generateAchievementRewards = function (args)
	local achievement_ids = {}
	local claimed_achievement_ids = {}
	local new_cosmetics = {}
	local achievements_table = args.achievement_ids
	local achievement_id = args.achievement_id
	local sent_single_achievement = false

	if achievements_table then
		achievement_ids = achievements_table
	elseif achievement_id then
		table.insert(achievement_ids, achievement_id)

		sent_single_achievement = true
	else
		return {
			error_message = "missing_reward_ids",
		}
	end

	if #achievement_ids == 0 then
		return {
			error_message = "missing_reward_ids",
		}
	end

	local get_request = {
		PlayFabId = currentPlayerId,
		Keys = {
			"claimed_achievements",
			"unlocked_keep_decorations",
			"unlocked_weapon_skins",
			"unlocked_cosmetics",
			"reward_hero_level",
			"chest_inventory",
			"achievement_reward_levels",
		},
	}
	local user_data_result = server.GetUserReadOnlyData(get_request)
	local user_read_only_data = user_data_result.Data
	local claimed_achievements_data = user_read_only_data.claimed_achievements
	local claimed_achievements_string = claimed_achievements_data and claimed_achievements_data.Value or ""
	local claimed_achievements = string.split_deprecated(claimed_achievements_string, ",")
	local new_user_read_only_data = {}

	for idx, claimed_achievement_id in ipairs(achievement_ids) do
		local id = sent_single_achievement and claimed_achievement_id or claimed_achievement_id.achievement_id

		if array_contains(claimed_achievements, id) then
			table.swap_delete(achievement_ids, idx)
			table.insert(claimed_achievement_ids, id)
		end
	end

	if #achievement_ids == 0 then
		return {
			error_message = "reward_claimed",
		}
	end

	local achievement_data_request = {
		Keys = {
			"achievement_reward_data",
		},
	}
	local title_data_result = server.GetTitleInternalData(achievement_data_request)
	local achievement_rewards = title_data_result.Data.achievement_reward_data
	local rewards = {}

	for _, claimed_achievement_id in ipairs(achievement_ids) do
		local id = sent_single_achievement and claimed_achievement_id or claimed_achievement_id.achievement_id
		local reward = achievement_rewards[id]

		reward = reward or {
			{
				item_name = "level_chest_lesser",
				reward_type = "loot_chest",
			},
		}
		reward.achievement_id = id

		table.insert(rewards, reward)
	end

	local rewardHeroLevel = parseUserData(user_read_only_data, "reward_hero_level", TYPES_LOOKUP.NUMBER)
	local chestInventory = parseUserData(user_read_only_data, "chest_inventory", TYPES_LOOKUP.JSON)
	local achievementRewardLevels = parseUserData(user_read_only_data, "achievement_reward_levels", TYPES_LOOKUP.JSON) or {}
	local unlocked_keep_decorations = parse_data_value(user_read_only_data, "unlocked_keep_decorations", TYPES_LOOKUP.JSON) or {}
	local unlocked_weapon_skins = parse_data_value(user_read_only_data, "unlocked_weapon_skins", TYPES_LOOKUP.JSON) or {}
	local unlocked_cosmetics = parse_data_value(user_read_only_data, "unlocked_cosmetics", TYPES_LOOKUP.JSON) or {
		hat = {},
		frame = {},
		skin = {},
	}
	local item_grants = {}
	local new_keep_decorations = {}
	local new_weapon_skins = {}
	local currency_added = {}

	for j = 1, #rewards do
		local reward_achievement_id = rewards[j].achievement_id

		for i = 1, #rewards[j] do
			local reward_data = rewards[j][i]
			local reward_type = reward_data.reward_type or "item"

			if reward_type == "item" then
				local item_name = reward_data.item_name
				local custom_data = reward_data.custom_data
				local item_grant = {
					PlayFabId = currentPlayerId,
					ItemId = item_name,
					Data = custom_data,
				}

				item_grants[#item_grants + 1] = item_grant
			elseif UNLOCKED_COSMETICS_LOOKUP[reward_type] then
				local item_name = reward_data.item_name

				if not table.contains(unlocked_cosmetics[reward_type], item_name) then
					unlocked_cosmetics[reward_type][#unlocked_cosmetics[reward_type] + 1] = item_name
					new_cosmetics[#new_cosmetics + 1] = item_name
				end
			elseif reward_type == "keep_decoration_painting" then
				local decoration_name = reward_data.decoration_name

				unlocked_keep_decorations[#unlocked_keep_decorations + 1] = decoration_name
				new_keep_decorations[#new_keep_decorations + 1] = decoration_name
			elseif reward_type == "weapon_skin" then
				local weapon_skin_name = reward_data.weapon_skin_name

				unlocked_weapon_skins[#unlocked_weapon_skins + 1] = weapon_skin_name
				new_weapon_skins[#new_weapon_skins + 1] = weapon_skin_name
			elseif reward_type == "currency" then
				currency_added[reward_data.currency_code] = (currency_added[reward_data.currency_code] or 0) + reward_data.amount
			elseif reward_type == "loot_chest" then
				local heroLevel = achievementRewardLevels[reward_achievement_id] or rewardHeroLevel
				local chest, updatedChestInventory = generateChest(reward_data.item_name, chestInventory, heroLevel)

				item_grants[#item_grants + 1] = chest
				chestInventory = updatedChestInventory
			end
		end
	end

	local item_grant_results

	if #item_grants > 0 then
		local grant_items_result = server.GrantItemsToUsers({
			ItemGrants = item_grants,
		})

		item_grant_results = grant_items_result.ItemGrantResults
	end

	for code, amount in pairs(currency_added) do
		server.AddUserVirtualCurrency({
			PlayFabId = currentPlayerId,
			Amount = amount,
			VirtualCurrency = code,
		})
	end

	local chips_result = handlers.getUserChips()
	local chips = chips_result.chips

	for _, claimed_achievement_id in ipairs(achievement_ids) do
		local id = sent_single_achievement and claimed_achievement_id or claimed_achievement_id.achievement_id

		table.insert(claimed_achievements, id)

		achievementRewardLevels[id] = nil
	end

	new_user_read_only_data.claimed_achievements = table.concat(claimed_achievements, ",")
	new_user_read_only_data.unlocked_keep_decorations = JSON.stringify(unlocked_keep_decorations)
	new_user_read_only_data.unlocked_weapon_skins = JSON.stringify(unlocked_weapon_skins)
	new_user_read_only_data.unlocked_cosmetics = JSON.stringify(unlocked_cosmetics)
	new_user_read_only_data.chest_inventory = JSON.stringify(chestInventory)
	new_user_read_only_data.achievement_reward_levels = JSON.stringify(achievementRewardLevels)

	local request = {
		PlayFabId = currentPlayerId,
		Data = new_user_read_only_data,
	}

	server.UpdateUserReadOnlyData(request)

	local event_name = EVENT_NAMES.GENERATE_ACHIEVEMENT_REWARDS_RESULTS
	local event_body = {
		ItemGrantResults = item_grant_results,
		unlocked_keep_decorations = new_keep_decorations,
		unlocked_weapon_skins = new_weapon_skins,
		achievement_id = achievement_id,
		new_cosmetics = new_cosmetics,
	}

	write_player_event(currentPlayerId, event_name, event_body)

	return {
		items = item_grant_results,
		currency_added = currency_added,
		new_keep_decorations = new_keep_decorations,
		new_weapon_skins = new_weapon_skins,
		new_cosmetics = new_cosmetics,
		achievement_id = sent_single_achievement and achievement_id or achievements_table,
		claimed_achievements = claimed_achievement_ids,
		chips = chips,
		chest_inventory = new_user_read_only_data.chest_inventory,
		achievement_reward_levels = new_user_read_only_data.achievement_reward_levels,
	}
end

handlers.generateConsoleDlcRewards = function (args)
	local reward_id = args.reward_id

	if not reward_id then
		return {
			error_message = "reward_not_found",
		}
	end

	local user_read_only_data_result = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = {
			"claimed_console_dlc_rewards",
			"unlocked_cosmetics",
		},
	})
	local user_read_only_data = user_read_only_data_result.Data
	local claimed_rewards = parse_data_value(user_read_only_data, "claimed_console_dlc_rewards", TYPES_LOOKUP.JSON) or {}

	if claimed_rewards[reward_id] then
		return {
			error_message = "reward_claimed",
		}
	end

	local title_internal_data_result = server.GetTitleInternalData({
		Keys = {
			"console_dlc_rewards",
		},
	})
	local title_internal_data = title_internal_data_result.Data
	local platform = get_platform()
	local dlc_rewards_all_platforms = parse_data_value(title_internal_data, "console_dlc_rewards", TYPES_LOOKUP.JSON)
	local dlc_rewards = dlc_rewards_all_platforms[platform]

	if not dlc_rewards then
		return {
			error_message = "platform_rewards_not_found",
		}
	end

	local reward = dlc_rewards[reward_id]

	if not reward then
		return {
			error_message = "reward_not_found",
		}
	end

	local reward_items = reward.items
	local item_grants = {}
	local unlocked_cosmetics = parse_data_value(user_read_only_data, "unlocked_cosmetics", TYPES_LOOKUP.JSON) or {
		hat = {},
		frame = {},
		skin = {},
	}
	local new_cosmetics = {}

	for i = 1, #reward_items do
		local item_data = reward_items[i]
		local item_type = item_data.item_type
		local item_name = item_data.name

		if item_type and UNLOCKED_COSMETICS_LOOKUP[item_type] then
			if not table.contains(unlocked_cosmetics[item_type], item_name) then
				unlocked_cosmetics[item_type][#unlocked_cosmetics[item_type] + 1] = item_name
				new_cosmetics[#new_cosmetics + 1] = item_name
			end
		else
			item_grants[#item_grants + 1] = {
				PlayFabId = currentPlayerId,
				ItemId = item_name,
				Data = item_data.custom_data,
			}
		end
	end

	local item_grant_results = {}

	if #item_grants > 0 then
		local result = server.GrantItemsToUsers({
			ItemGrants = item_grants,
		})

		item_grant_results = result.ItemGrantResults
	end

	local item_instance_ids = {}

	for i = 1, #item_grant_results do
		local grant_result = item_grant_results[i]
		local instance_id = grant_result.ItemInstanceId

		item_instance_ids[#item_instance_ids + 1] = instance_id
	end

	claimed_rewards[reward_id] = item_instance_ids

	table.append(claimed_rewards[reward_id], new_cosmetics)
	server.UpdateUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Data = {
			claimed_console_dlc_rewards = JSON.stringify(claimed_rewards),
			unlocked_cosmetics = JSON.stringify(unlocked_cosmetics),
		},
	})

	return {
		items = item_grant_results,
		reward_id = reward_id,
		presentation_text = reward.presentation_text,
		new_cosmetics = new_cosmetics,
	}
end

handlers.removeConsoleDlcRewards = function (args)
	local reward_id = args.reward_id
	local user_data_result = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = {
			"claimed_console_dlc_rewards",
			"unlocked_cosmetics",
		},
	})
	local user_read_only_data = user_data_result.Data
	local unlocked_cosmetics = parse_data_value(user_read_only_data, "unlocked_cosmetics", TYPES_LOOKUP.JSON) or {
		hat = {},
		frame = {},
		skin = {},
	}
	local claimed_console_dlc_rewards = parse_data_value(user_read_only_data, "claimed_console_dlc_rewards", TYPES_LOOKUP.JSON) or {}
	local claimed_reward = claimed_console_dlc_rewards[reward_id]

	if not claimed_reward then
		return {
			error_message = "reward_not_claimed",
		}
	end

	local catalog_items = server.GetCatalogItemsLookup()
	local inventory_items = get_inventory_items(currentPlayerId)
	local remaining_uses = {}
	local removed_cosmetics = {}

	for i = 1, #claimed_reward do
		local claimed_reward_id = claimed_reward[i]
		local _, inventory_item = table.find_by_key(inventory_items, "ItemInstanceId", claimed_reward_id)

		if inventory_item then
			if remaining_uses[claimed_reward_id] or inventory_item.RemainingUses > 0 then
				local consume_item_result = server.ConsumeItem({
					ConsumeCount = 1,
					PlayFabId = currentPlayerId,
					ItemInstanceId = claimed_reward_id,
				})

				remaining_uses[claimed_reward_id] = consume_item_result.RemainingUses
			end
		else
			local catalog_item = catalog_items[claimed_reward_id]

			if catalog_item then
				local item_type = catalog_item.CustomData.item_type
				local index = table.index_of(unlocked_cosmetics[item_type], claimed_reward_id)

				if index > 0 then
					table.swap_delete(unlocked_cosmetics[item_type], index)

					removed_cosmetics[#removed_cosmetics + 1] = claimed_reward_id
				end
			end
		end
	end

	claimed_console_dlc_rewards[reward_id] = nil

	server.UpdateUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Data = {
			unlocked_cosmetics = JSON.stringify(unlocked_cosmetics),
			claimed_console_dlc_rewards = JSON.stringify(claimed_console_dlc_rewards),
		},
	})

	return {
		remaining_uses = remaining_uses,
		reward_id = reward_id,
		removed_cosmetics = removed_cosmetics,
	}
end

handlers.fixQuestTimer = function (args)
	local keys = {
		"daily_quest_update_time",
	}
	local get_request = {
		PlayFabId = currentPlayerId,
		Keys = keys,
	}
	local user_data_result = server.GetUserReadOnlyData(get_request)
	local user_read_only_data = user_data_result.Data
	local daily_quest_update_time_data = user_read_only_data.daily_quest_update_time
	local daily_quest_update_time = daily_quest_update_time_data and tonumber(daily_quest_update_time_data.Value)

	if daily_quest_update_time then
		local offset = get_random_int(0, 1200000) - 600000
		local new_daily_quest_update_time = daily_quest_update_time + offset
		local update_request = {
			PlayFabId = currentPlayerId,
			Data = {
				daily_quest_update_time = new_daily_quest_update_time,
			},
		}

		server.UpdateUserReadOnlyData(update_request)
	end
end

local MAX_DAILY_QUESTS = 3
local MAX_WEEKLY_COMMON_QUESTS = 4
local MAX_EVENT_QUESTS = 10
local WEEKLY_QUEST_DLCS = {
	"bogenhafen",
	"scorpion",
	"holly",
}
local WEEK_LENGTH = 604800000
local NUM_WEEKLY_QUEST_CRITERIAS = 3
local NUM_DAILY_QUEST_CRITERIAS = 3
local NUM_EVENT_QUEST_CRITERIAS = 3

handlers.getQuests = function (args)
	local keys = {
		"daily_quest_update_time",
		"weekly_quest_update_time",
		"weekly_quest_offset",
		"current_daily_quests",
		"current_weekly_quests",
		"daily_quest_refresh_available",
		"current_event_quests",
		"claimed_event_quests",
		"owned_dlcs",
		"client_version",
	}

	table.append(keys, STAT_BUCKETS)

	local user_read_only_data_result = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = keys,
	})
	local user_read_only_data = user_read_only_data_result.Data
	local title_data_result = server.GetTitleInternalData({
		Keys = {
			"quest_data",
		},
	})
	local title_data = title_data_result.Data
	local new_user_read_only_data = {}
	local stats_to_reset = {}
	local quest_data = parse_data_value(title_data, "quest_data", TYPES_LOOKUP.JSON)
	local daily_quests_changed, current_daily_quests, daily_quest_update_time, daily_quest_refresh_available = generate_daily_quests(user_read_only_data, quest_data, stats_to_reset)

	if daily_quests_changed then
		new_user_read_only_data.current_daily_quests = JSON.stringify(current_daily_quests)
		new_user_read_only_data.daily_quest_update_time = daily_quest_update_time
		new_user_read_only_data.daily_quest_refresh_available = daily_quest_refresh_available
	end

	local weekly_quests_changed, current_weekly_quests, weekly_quest_update_time = generate_weekly_quests(user_read_only_data, quest_data, stats_to_reset, new_user_read_only_data)

	if weekly_quests_changed then
		new_user_read_only_data.current_weekly_quests = JSON.stringify(current_weekly_quests)
		new_user_read_only_data.weekly_quest_update_time = weekly_quest_update_time
	end

	local current_event_quests = {}

	reset_statistics(stats_to_reset, new_user_read_only_data, user_read_only_data)

	if not table.is_empty(new_user_read_only_data) then
		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = new_user_read_only_data,
		})
	end

	local current_time = Date.now()
	local daily_time_left = daily_quest_update_time - current_time
	local weekly_time_left = weekly_quest_update_time - current_time

	return {
		current_daily_quests = current_daily_quests,
		current_weekly_quests = current_weekly_quests,
		current_event_quests = current_event_quests,
		daily_quest_update_time = daily_time_left,
		daily_quest_refresh_available = daily_quest_refresh_available,
		weekly_quest_update_time = weekly_time_left,
	}
end

function generate_daily_quests(user_read_only_data, quest_data, stats_to_reset)
	local current_daily_quests = parse_data_value(user_read_only_data, "current_daily_quests", TYPES_LOOKUP.JSON) or {}
	local daily_quest_update_time = parse_data_value(user_read_only_data, "daily_quest_update_time", TYPES_LOOKUP.NUMBER)
	local daily_quest_refresh_available = parse_data_value(user_read_only_data, "daily_quest_refresh_available", TYPES_LOOKUP.BOOLEAN)
	local daily_quest_data = quest_data.daily_quests

	if not daily_quest_update_time then
		local offset = get_random_int(0, 1200000) - 600000

		daily_quest_update_time = daily_quest_data.original_start_time + offset
		current_daily_quests = {}
	end

	local num_new_quests = 0
	local daily_quests_changed = false
	local day_length = DAY_LENGTH
	local current_time = Date.now()

	while daily_quest_update_time < current_time do
		if num_new_quests < MAX_DAILY_QUESTS then
			num_new_quests = num_new_quests + 1
		end

		daily_quest_update_time = daily_quest_update_time + day_length

		if not daily_quests_changed then
			daily_quests_changed = true
		end
	end

	if num_new_quests > 0 then
		local num_current_quests = table.size(current_daily_quests)
		local num_quests_to_add = math.min(num_new_quests, MAX_DAILY_QUESTS - num_current_quests)
		local keys = {}

		for i = 1, MAX_DAILY_QUESTS do
			keys[i] = "daily_quest_" .. i
		end

		for i = 1, #keys do
			if num_quests_to_add == 0 then
				break
			end

			local key = keys[i]
			local data = current_daily_quests[key]

			if not data then
				current_daily_quests[key] = create_daily_quest(key, stats_to_reset, daily_quest_data, current_daily_quests)
				num_quests_to_add = num_quests_to_add - 1
			end
		end

		daily_quests_changed = true
		daily_quest_refresh_available = true
	end

	local quest_keys = table.keys(current_daily_quests)

	for i = 1, #quest_keys do
		local quest = current_daily_quests[quest_keys[i]]

		if not quest.reward then
			local quest_reward = quest_data.daily_quests.rewards[quest.name]

			quest.reward = quest_reward
			daily_quests_changed = true
		end
	end

	return daily_quests_changed, current_daily_quests, daily_quest_update_time, daily_quest_refresh_available
end

function generate_weekly_quests(user_read_only_data, quest_data, stats_to_reset, new_user_read_only_data)
	local current_time = Date.now()
	local owned_dlcs = parse_data_value(user_read_only_data, "owned_dlcs", TYPES_LOOKUP.JSON) or {}
	local current_weekly_quests = parse_data_value(user_read_only_data, "current_weekly_quests", TYPES_LOOKUP.JSON) or {}
	local weekly_quest_update_time = parse_data_value(user_read_only_data, "weekly_quest_update_time", TYPES_LOOKUP.NUMBER)

	if not weekly_quest_update_time then
		local offset = get_random_int(0, 1200000) - 600000
		local weekly_quest_data = quest_data.weekly_quests

		weekly_quest_update_time = weekly_quest_data.original_start_time + offset
		new_user_read_only_data.weekly_quest_offset = offset
	end

	if current_time <= weekly_quest_update_time then
		return false, current_weekly_quests, weekly_quest_update_time
	end

	current_weekly_quests = {}

	while weekly_quest_update_time < current_time do
		weekly_quest_update_time = weekly_quest_update_time + WEEK_LENGTH
	end

	local weekly_quests = quest_data.weekly_quests.quests
	local keys = {}

	for i = 1, MAX_WEEKLY_COMMON_QUESTS do
		keys[i] = "weekly_quest_" .. i
	end

	for i = 1, MAX_WEEKLY_COMMON_QUESTS do
		local key = keys[i]

		current_weekly_quests[key] = create_weekly_quest(key, stats_to_reset, weekly_quests)
	end

	for i = 1, #owned_dlcs do
		local dlc = owned_dlcs[i]

		if table.find(WEEKLY_QUEST_DLCS, dlc) then
			local current_weekly_quest_size = table.size(current_weekly_quests)
			local key = stringformat("weekly_quest_%d", current_weekly_quest_size + 1)
			local quest = create_weekly_quest(key, stats_to_reset, weekly_quests)

			quest.type = dlc
			current_weekly_quests[key] = quest
		end
	end

	local current_weekly_quest_keys = table.keys(current_weekly_quests)
	local third_count = math.ceil(#current_weekly_quest_keys / 3)

	table.shuffle(current_weekly_quest_keys)

	local difficulty_segments = chunk_array(current_weekly_quest_keys, third_count)

	for i = 1, #difficulty_segments do
		local difficulty_segment = difficulty_segments[i]

		for j = 1, #difficulty_segment do
			local key = difficulty_segment[j]

			current_weekly_quests[key].difficulty = i + 1
		end
	end

	for i = 1, #current_weekly_quest_keys do
		local key = current_weekly_quest_keys[i]
		local name = current_weekly_quests[key].name
		local difficulty = tostring(current_weekly_quests[key].difficulty)
		local rewards_by_difficulty = quest_data.weekly_quests.rewards[name]
		local reward = rewards_by_difficulty[difficulty]

		if reward then
			current_weekly_quests[key].reward = reward
		end
	end

	return true, current_weekly_quests, weekly_quest_update_time
end

function get_week_number()
	return tonumber(os.date("%V"))
end

handlers.refreshQuest = function (args)
	local quest_key = args.quest_key
	local keys = {
		"current_daily_quests",
		"daily_quest_refresh_available",
	}

	table.append(keys, STAT_BUCKETS)

	local user_read_only_data_result = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = keys,
	})
	local user_read_only_data = user_read_only_data_result.Data
	local current_daily_quests = parse_data_value(user_read_only_data, "current_daily_quests", TYPES_LOOKUP.JSON) or {}
	local daily_quest_refresh_available = parse_data_value(user_read_only_data, "daily_quest_refresh_available", TYPES_LOOKUP.BOOLEAN)

	if not daily_quest_refresh_available then
		return {
			reason = "refresh_unavailable",
		}
	end

	local title_data_result = server.GetTitleInternalData({
		Keys = {
			"quest_data",
		},
	})
	local title_data = title_data_result.Data
	local quest_data = parse_data_value(title_data, "quest_data", TYPES_LOOKUP.JSON)
	local daily_quest_data = quest_data.daily_quests
	local new_user_read_only_data = {}
	local stats_to_reset = {}

	current_daily_quests[quest_key] = create_daily_quest(quest_key, stats_to_reset, daily_quest_data, current_daily_quests)
	new_user_read_only_data.current_daily_quests = JSON.stringify(current_daily_quests)
	new_user_read_only_data.daily_quest_refresh_available = false

	reset_statistics(stats_to_reset, new_user_read_only_data, user_read_only_data)
	server.UpdateUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Data = new_user_read_only_data,
	})

	return {
		daily_quest_refresh_available = false,
		current_daily_quests = current_daily_quests,
	}
end

function create_daily_quest(key, stats_to_reset, quest_data, current_daily_quests)
	for i = 1, NUM_DAILY_QUEST_CRITERIAS do
		stats_to_reset[#stats_to_reset + 1] = stringformat("quest_statistics_%s_stat_%d", key, i)
	end

	local daily_quests = quest_data.quests

	for _, data in pairs(current_daily_quests) do
		local current_quest_name = data.name

		daily_quests[current_quest_name] = nil
	end

	local quest_name = get_weighted_result(daily_quests)
	local quest_reward = quest_data.rewards[quest_name]

	return {
		name = quest_name,
		reward = quest_reward,
	}
end

function create_weekly_quest(key, stats_to_reset, weekly_quests)
	for i = 1, NUM_WEEKLY_QUEST_CRITERIAS do
		local stat_name = stringformat("quest_statistics_%s_%d", key, i)

		stats_to_reset[#stats_to_reset + 1] = stat_name
	end

	local quest_name = get_weighted_result(weekly_quests)

	weekly_quests[quest_name] = nil

	return {
		type = "common",
		name = quest_name,
	}
end

handlers.generateQuestRewards = function (args)
	local quest_key = args.quest_key
	local quest_data = args.quest_data
	local quest_data_keys = {}
	local claimed_quest_data_keys = {}
	local sent_single_quest_key = false

	if quest_data then
		quest_data_keys = quest_data
	elseif quest_key then
		table.insert(quest_data_keys, quest_key)

		sent_single_quest_key = true
	else
		return
	end

	if table.is_empty(quest_data_keys) then
		return
	end

	local keys = {
		"current_daily_quests",
		"current_weekly_quests",
		"unlocked_keep_decorations",
		"unlocked_weapon_skins",
		"unlocked_cosmetics",
		"chest_inventory",
		"reward_hero_level",
	}

	table.append(keys, STAT_BUCKETS)

	local get_request = {
		PlayFabId = currentPlayerId,
		Keys = keys,
	}
	local user_data_result = server.GetUserReadOnlyData(get_request)
	local user_read_only_data = user_data_result.Data
	local current_daily_quests_data = user_read_only_data.current_daily_quests
	local current_daily_quests = current_daily_quests_data and JSON.parse(current_daily_quests_data.Value) or {}
	local current_weekly_quests_data = user_read_only_data.current_weekly_quests
	local current_weekly_quests = current_weekly_quests_data and JSON.parse(current_weekly_quests_data.Value) or {}
	local current_event_quests = {}
	local unlocked_keep_decorations_data = user_read_only_data.unlocked_keep_decorations
	local unlocked_keep_decorations = unlocked_keep_decorations_data and JSON.parse(unlocked_keep_decorations_data.Value) or {}
	local unlocked_weapon_skins_data = user_read_only_data.unlocked_weapon_skins
	local unlocked_weapon_skins = unlocked_weapon_skins_data and JSON.parse(unlocked_weapon_skins_data.Value) or {}
	local unlocked_cosmetics = parse_data_value(user_read_only_data, "unlocked_cosmetics", TYPES_LOOKUP.JSON) or {
		hat = {},
		frame = {},
		skin = {},
	}
	local chestInventory = parseUserData(user_read_only_data, "chest_inventory", TYPES_LOOKUP.JSON)
	local rewardHeroLevel = parseUserData(user_read_only_data, "reward_hero_level", TYPES_LOOKUP.JSON)
	local quest_request = {
		Keys = {
			"quest_data",
		},
	}
	local title_data_result = server.GetTitleInternalData(quest_request)
	local quest_data = title_data_result.Data.quest_data
	local daily_quest_data = quest_data.daily_quests
	local weekly_quest_data = quest_data.weekly_quests
	local new_keep_decorations = {}
	local new_weapon_skins = {}
	local new_user_read_only_data = {}
	local new_cosmetics = {}
	local quest_reward = {}
	local stats_to_reset = {}
	local currency_added = {}
	local chips, quest_name, quest_type
	local claimed_rewards = {}

	for i = 1, #quest_data_keys do
		local quest_key = sent_single_quest_key and quest_data_keys[i] or quest_data_keys[i].quest_key

		if current_daily_quests[quest_key] then
			local data = current_daily_quests[quest_key]

			quest_name = data.name
			quest_type = "daily"

			local rewards = daily_quest_data.rewards

			quest_reward = rewards[quest_name]

			if not quest_reward then
				claimed_rewards[#claimed_rewards + 1] = "loot_chest_03_06"
			end

			claimed_rewards[#claimed_rewards + 1] = quest_reward
			current_daily_quests[quest_key] = nil

			for i = 1, MAX_DAILY_QUESTS do
				local stat_name = "quest_statistics_" .. quest_key .. "_stat_" .. i

				stats_to_reset[#stats_to_reset + 1] = stat_name
			end

			claimed_quest_data_keys[#claimed_quest_data_keys + 1] = quest_name
		elseif current_weekly_quests[quest_key] then
			local data = current_weekly_quests[quest_key]

			quest_name = data.name
			quest_type = "weekly"
			claimed_rewards[#claimed_rewards + 1] = data.reward
			current_weekly_quests[quest_key] = nil

			for i = 1, MAX_WEEKLY_COMMON_QUESTS do
				local stat_name = "quest_statistics_" .. quest_key .. "_stat_" .. i

				stats_to_reset[#stats_to_reset + 1] = stat_name
			end

			claimed_quest_data_keys[#claimed_quest_data_keys + 1] = quest_name
		end
	end

	new_user_read_only_data.current_daily_quests = JSON.stringify(current_daily_quests)
	new_user_read_only_data.current_weekly_quests = JSON.stringify(current_weekly_quests)

	reset_statistics(stats_to_reset, new_user_read_only_data, user_read_only_data)

	local item_grants = {}

	for j = 1, #claimed_rewards do
		local quest_reward_is_string = type(quest_reward) == "string"
		local quest_reward = claimed_rewards[j]
		local reward_type = not quest_reward_is_string and quest_reward.reward_type or "item"

		if reward_type == "item" then
			local item_name, custom_data

			if quest_reward_is_string then
				item_name = quest_reward
				custom_data = {}
			else
				item_name = quest_reward.item_name or quest_reward.name
				custom_data = quest_reward.custom_data
			end

			local item_grant = {
				PlayFabId = currentPlayerId,
				ItemId = item_name,
				Data = custom_data,
			}

			item_grants[#item_grants + 1] = item_grant
		elseif UNLOCKED_COSMETICS_LOOKUP[reward_type] then
			local item_name = quest_reward.item_name

			if not table.contains(unlocked_cosmetics[reward_type], item_name) then
				unlocked_cosmetics[reward_type][#unlocked_cosmetics[reward_type] + 1] = item_name
				new_cosmetics[#new_cosmetics + 1] = item_name
			end
		elseif reward_type == "keep_decoration_painting" then
			local decoration_name = quest_reward.decoration_name

			unlocked_keep_decorations[#unlocked_keep_decorations + 1] = decoration_name
			new_keep_decorations[#new_keep_decorations + 1] = decoration_name
		elseif reward_type == "weapon_skin" then
			local weapon_skin_name = quest_reward.weapon_skin_name

			unlocked_weapon_skins[#unlocked_weapon_skins + 1] = weapon_skin_name
			new_weapon_skins[#new_weapon_skins + 1] = weapon_skin_name
		elseif reward_type == "currency" then
			local amount = quest_reward.amount
			local currency_code = quest_reward.currency_code

			currency_added[#currency_added + 1] = {
				code = currency_code,
				amount = amount,
			}

			local add_request = {
				PlayFabId = currentPlayerId,
				Amount = amount,
				VirtualCurrency = currency_code,
			}

			server.AddUserVirtualCurrency(add_request)
		elseif reward_type == "loot_chest" then
			local itemName = type(quest_reward) == "string" and quest_reward or quest_reward.item_name
			local chest, updatedChestInventory = generateChest(itemName, chestInventory, rewardHeroLevel)

			item_grants[#item_grants + 1] = chest
			chestInventory = updatedChestInventory
		end
	end

	local item_grant_results = {}

	if #item_grants > 0 then
		local grant_request = {
			ItemGrants = item_grants,
		}
		local grant_items_result = server.GrantItemsToUsers(grant_request)

		item_grant_results = grant_items_result.ItemGrantResults
	end

	local chips_result = handlers.getUserChips()
	local chips = chips_result.chips

	new_user_read_only_data.unlocked_keep_decorations = JSON.stringify(unlocked_keep_decorations)
	new_user_read_only_data.unlocked_weapon_skins = JSON.stringify(unlocked_weapon_skins)
	new_user_read_only_data.chest_inventory = JSON.stringify(chestInventory)

	if #new_cosmetics > 0 then
		new_user_read_only_data.unlocked_cosmetics = JSON.stringify(unlocked_cosmetics)
	end

	if table.size(new_user_read_only_data) > 0 then
		local update_user_read_only_data_request = {
			PlayFabId = currentPlayerId,
			Data = new_user_read_only_data,
		}

		server.UpdateUserReadOnlyData(update_user_read_only_data_request)
	end

	local chips_result = handlers.getUserChips()
	local event_name = EVENT_NAMES.GENERATE_QUEST_REWARDS_RESULTS
	local event_body = {
		ItemGrantResults = item_grant_results,
		unlocked_keep_decorations = new_keep_decorations,
		unlocked_weapon_skins = new_weapon_skins,
		chips = chips,
	}

	write_player_event(currentPlayerId, event_name, event_body)

	return {
		items = item_grant_results,
		currency_added = currency_added,
		new_keep_decorations = new_keep_decorations,
		new_weapon_skins = new_weapon_skins,
		new_cosmetics = new_cosmetics,
		current_daily_quests = current_daily_quests,
		current_weekly_quests = current_weekly_quests,
		current_event_quests = current_event_quests,
		chips = chips,
		quest_data_names = claimed_quest_data_keys,
		quest_name = quest_name,
		quest_type = quest_type,
		chest_inventory = JSON.stringify(chestInventory),
	}
end

handlers.prestigeHero = function (args)
	local hero_name = args.hero_name
	local request = {
		Keys = {
			"experience_levels",
			"prestige_rewards",
		},
	}
	local title_data_result = server.GetTitleInternalData(request)
	local experience_levels = title_data_result.Data.experience_levels
	local all_prestige_rewards = title_data_result.Data.prestige_rewards
	local prestige_rewards = all_prestige_rewards[hero_name]
	local return_data = get_hero_and_prestige_level(hero_name, experience_levels)
	local current_hero_level = return_data[1]
	local current_prestige_level = return_data[2]
	local next_prestige_level = current_prestige_level + 1
	local success = false
	local item_grant_results
	local character_data_changes = {}
	local platform = get_platform()

	if current_hero_level == #experience_levels and prestige_rewards[next_prestige_level] then
		local reward = prestige_rewards[next_prestige_level]
		local item_name = reward.item_name
		local request = {
			PlayFabId = currentPlayerId,
			ItemIds = {
				item_name,
			},
		}
		local grant_items_result = server.GrantItemsToUser(request)

		item_grant_results = grant_items_result.ItemGrantResults

		local experience_key = hero_name .. "_experience"
		local prestige_key = hero_name .. "_prestige"
		local data = {}

		data[experience_key] = 0
		data[prestige_key] = next_prestige_level

		local request = {
			PlayFabId = currentPlayerId,
			Data = data,
		}

		server.UpdateUserReadOnlyData(request)

		local request = {
			PlayFabId = currentPlayerId,
		}
		local get_characters_result = server.GetAllUsersCharacters(request)
		local characters = get_characters_result.Characters
		local character_types = CAREER_NAMES_BY_HERO[hero_name]

		for i = 1, #characters do
			local character_data = characters[i]
			local character_type = character_data.CharacterType

			if array_contains(character_types, character_type) then
				local character_id = character_data.CharacterId
				local data = {
					talents = "0,0,0,0,0",
				}
				local keys_to_remove = {}
				local request = {
					PlayFabId = currentPlayerId,
					CharacterId = character_id,
					Data = data,
					KeysToRemove = keys_to_remove,
				}

				server.UpdateCharacterReadOnlyData(request)

				character_data_changes[character_type] = data
			end
		end

		success = true
	end

	return {
		success = success,
		items = item_grant_results,
		new_prestige_level = next_prestige_level,
		character_data_changes = character_data_changes,
	}
end

function get_external_user_id(platform, playFabId)
	if platform == "xboxlive" then
		return Managers.account:xbox_user_id()
	elseif platform == "psn" then
		local account_id_hex = Managers.account:account_id()
		local account_id_dec = account_id_hex and Application.hex64_to_dec(account_id_hex)

		return account_id_dec
	end
end

local custom_reward_functions = {
	user_is_created_before_steam_celebrate_2019 = function (external_id, platform)
		return {
			nil,
			false,
			false,
		}
	end,
	user_is_developer = function (external_id, platform)
		local request = {
			Keys = {
				"developer_ids",
			},
		}
		local title_data_result = server.GetTitleInternalData(request)
		local developer_ids_all_platforms = title_data_result.Data.developer_ids
		local developer_ids = developer_ids_all_platforms[platform]

		for i = 1, #developer_ids do
			if developer_ids[i] == external_id then
				return {
					nil,
					true,
					false,
				}
			end
		end

		return {
			nil,
			false,
			false,
		}
	end,
	steam_check_vt1_ownership = function (steam_id, platform)
		return {
			nil,
			false,
			false,
		}
	end,
	steam_check_vt2_collectors_edition_ownership = function (steam_id, platform)
		return {
			nil,
			false,
			false,
		}
	end,
	steam_check_frame_0091_ownership = function (steam_id, platform)
		return {
			nil,
			false,
			false,
		}
	end,
	steam_check_wom_beta_ownership = function (steam_id, platform)
		return {
			nil,
			false,
			false,
		}
	end,
}

handlers.ensureInitialPaintings = function (args)
	local keys = {
		"unlocked_keep_decorations",
	}
	local request = {
		PlayFabId = currentPlayerId,
		Keys = keys,
	}
	local user_read_only_data_result = server.GetUserReadOnlyData(request)
	local unlocked_keep_decorations_data = user_read_only_data_result.Data.unlocked_keep_decorations
	local unlocked_keep_decorations = unlocked_keep_decorations_data and JSON.parse(unlocked_keep_decorations_data.Value) or {}
	local new_unlocked_keep_decorations = table.set(unlocked_keep_decorations)

	new_unlocked_keep_decorations.ver_hugeldal01 = true
	new_unlocked_keep_decorations.ver_nurgle04 = true
	new_unlocked_keep_decorations.ver_marauder = true

	local unlocked_decoration_keys = table.keys(new_unlocked_keep_decorations)
	local data = JSON.stringify(unlocked_decoration_keys)
	local request = {
		PlayFabId = currentPlayerId,
		Data = {
			unlocked_keep_decorations = data,
		},
	}

	server.UpdateUserReadOnlyData(request)
end

handlers.signInRewards = function (args)
	local platform = get_platform()
	local request = {
		Keys = {
			"sign_in_rewards",
		},
	}
	local title_data_result = server.GetTitleInternalData(request)
	local sign_in_rewards_all_platforms = title_data_result.Data.sign_in_rewards
	local sign_in_rewards = sign_in_rewards_all_platforms[platform]
	local keys = {
		"sign_in_reward_ids",
	}
	local request = {
		PlayFabId = currentPlayerId,
		Keys = keys,
	}
	local user_internal_data_result = server.GetUserInternalData(request)
	local sign_in_reward_ids_string = user_internal_data_result.Data.sign_in_reward_ids and user_internal_data_result.Data.sign_in_reward_ids.Value or "[]"
	local success, reward_ids_array = pcall(JSON.parse, sign_in_reward_ids_string)

	if not success then
		reward_ids_array = string.split_deprecated(sign_in_reward_ids_string, ",")
	end

	local reward_ids = table.set(reward_ids_array)

	reward_ids[""] = nil

	local new_sign_in_reward_ids = {}
	local current_time = Date.now()
	local external_user_id = get_external_user_id(platform, currentPlayerId)
	local rewards = {}
	local errors = {}

	keys = {
		"unlocked_keep_decorations",
		"unlocked_weapon_skins",
		"unlocked_cosmetics",
	}
	request = {
		PlayFabId = currentPlayerId,
		Keys = keys,
	}

	local user_read_only_data_result = server.GetUserReadOnlyData(request)
	local unlocked_keep_decorations_data = user_read_only_data_result.Data.unlocked_keep_decorations
	local unlocked_keep_decorations = unlocked_keep_decorations_data and JSON.parse(unlocked_keep_decorations_data.Value) or {}
	local unlocked_cosmetics = parse_data_value(user_read_only_data_result.Data, "unlocked_cosmetics", TYPES_LOOKUP.JSON) or {
		hat = {},
		frame = {},
		skin = {},
	}
	local unlocked_weapon_skins = parse_data_value(user_read_only_data_result.Data, "unlocked_weapon_skins", TYPES_LOOKUP.JSON) or {}
	local new_user_read_only_data = {}

	for i = 1, #sign_in_rewards do
		local reward_data = sign_in_rewards[i]
		local start_time = reward_data.start_time or 0
		local end_time = reward_data.end_time or 4102444800000
		local custom_function_name = reward_data.custom_function
		local custom_function = custom_function_name and custom_reward_functions[custom_function_name]
		local item_grants = {}
		local id = reward_data.id
		local skip_reward = false

		if start_time <= current_time and current_time <= end_time and not reward_ids[id] then
			local continue = true

			if custom_function then
				local return_array = custom_function(external_user_id, platform)
				local error_message = return_array[1]
				local result = return_array[2]

				skip_reward = return_array[3]

				if error_message then
					local error = "[signInRewards] Error in custom reward function \"" .. custom_function_name .. "\": " .. error_message

					errors[#errors + 1] = error
					continue = false
				elseif not result then
					continue = false
				end
			end

			if continue then
				local items = reward_data.items
				local new_cosmetics = {}
				local new_weapon_skins = {}

				if items then
					for j = 1, #items do
						local item_data = items[j]
						local item_name = item_data.name
						local item_type = item_data.item_type

						if item_type and UNLOCKED_COSMETICS_LOOKUP[item_type] then
							if not table.contains(unlocked_cosmetics[item_type], item_name) then
								unlocked_cosmetics[item_type][#unlocked_cosmetics[item_type] + 1] = item_name
								new_cosmetics[item_name] = item_type
							end
						elseif item_type and item_type == "weapon_skin" then
							if not table.contains(unlocked_weapon_skins, item_name) then
								unlocked_weapon_skins[#unlocked_weapon_skins + 1] = item_name
								new_weapon_skins[#new_weapon_skins + 1] = item_name
							end
						else
							local item_grant = {
								PlayFabId = currentPlayerId,
								ItemId = item_name,
								Data = item_data.custom_data,
							}

							item_grants[#item_grants + 1] = item_grant
						end
					end
				end

				local keep_decorations = reward_data.keep_decorations

				if keep_decorations then
					for j = 1, #keep_decorations do
						local keep_decoration_data = keep_decorations[j]
						local keep_decoration_name = keep_decoration_data.name

						unlocked_keep_decorations[#unlocked_keep_decorations + 1] = keep_decoration_name
					end

					local array_string = JSON.stringify(unlocked_keep_decorations)

					new_user_read_only_data.unlocked_keep_decorations = array_string

					local data = rewards[id] or {}

					data.unlocked_keep_decorations = unlocked_keep_decorations
					rewards[id] = data
				end

				if table.size(new_cosmetics) > 0 then
					local data = rewards[id] or {}

					data.unlocked_cosmetics = table.keys(new_cosmetics)
					rewards[id] = data
					new_user_read_only_data.unlocked_cosmetics = JSON.stringify(unlocked_cosmetics)
				end

				if #new_weapon_skins > 0 then
					local data = rewards[id] or {}

					data.unlocked_weapon_skins = new_weapon_skins
					rewards[id] = data
					new_user_read_only_data.unlocked_weapon_skins = JSON.stringify(unlocked_weapon_skins)
				end
			end

			if #item_grants > 0 and not skip_reward then
				local request = {
					ItemGrants = item_grants,
				}
				local grant_items_result = server.GrantItemsToUsers(request)
				local data = rewards[id] or {}

				data.ItemGrantResults = grant_items_result.ItemGrantResults
				rewards[id] = data
			end

			new_sign_in_reward_ids[id] = true
		end
	end

	local old_and_new_sign_in_rewards = set_union(reward_ids, new_sign_in_reward_ids)
	local reward_keys = table.keys(old_and_new_sign_in_rewards)
	local data = {
		sign_in_reward_ids = JSON.stringify(reward_keys),
	}
	local keys_to_remove = {}
	local request = {
		PlayFabId = currentPlayerId,
		Data = data,
		KeysToRemove = keys_to_remove,
	}

	server.UpdateUserInternalData(request)

	if table.size(new_user_read_only_data) > 0 then
		local request = {
			PlayFabId = currentPlayerId,
			Data = new_user_read_only_data,
		}
		local update_result = server.UpdateUserReadOnlyData(request)
	end

	if table.size(rewards) > 0 then
		local event_name = EVENT_NAMES.SIGN_IN_REWARDS
		local event_body = {
			rewards = rewards,
		}

		write_player_event(currentPlayerId, event_name, event_body)
	end

	return {
		rewards = rewards,
		errors = errors,
	}
end

function verifyXpPools(experience_levels, user_data, fixed_user_data)
	local hero_names = {
		"dwarf_ranger",
		"wood_elf",
		"empire_soldier",
		"bright_wizard",
		"witch_hunter",
	}
	local pools_to_create = {}

	for i = 1, #hero_names do
		local hero_name = hero_names[i]
		local xp_pool_key = hero_name .. "_experience_pool"

		if not user_data[xp_pool_key] then
			pools_to_create[#pools_to_create + 1] = hero_name
		end
	end

	if #pools_to_create == 0 then
		return
	end

	local xp_cap = 0

	for i = 1, NUM_BASE_EXPERIENCE_LEVELS do
		xp_cap = xp_cap + experience_levels[i]
	end

	for i = 1, #pools_to_create do
		local hero_name = pools_to_create[i]
		local xp_key = hero_name .. "_experience"
		local xp_value = tonumber(user_data[xp_key].Value)
		local xp_pool_key = hero_name .. "_experience_pool"

		if xp_cap < xp_value then
			fixed_user_data[xp_key] = xp_cap
			fixed_user_data[xp_pool_key] = xp_value - xp_cap
		else
			fixed_user_data[xp_pool_key] = 0
		end
	end
end

function recursiveObjectMerge(dest, source)
	for key, value in pairs(source) do
		if type(value) == "table" then
			local dest_value = dest[key]
			local is_array = #value > 0

			if is_array then
				if type(dest_value) == "table" then
					for i = 1, #value do
						if not table.contains(dest_value, value[i]) then
							dest_value[#dest_value + 1] = value[i]
						end
					end
				else
					dest[key] = value
				end
			elseif type(dest_value) == "table" then
				dest[key] = recursiveObjectMerge(dest_value, value)
			else
				dest[key] = value
			end
		else
			dest[key] = value
		end
	end

	return dest
end

function compareObjectKeys(a, b)
	for key, _ in pairs(a) do
		if b[key] == nil then
			return false
		end
	end

	for key, _ in pairs(b) do
		if a[key] == nil then
			return false
		end
	end

	return true
end

function handleInventoryItems(starting_inventory_items, owned_dlcs)
	return giveInventoryItems(starting_inventory_items)
end

function handleCharactersData(character_starting_data, characters_data)
	local new_characters_data = {}
	local has_new_characters = false

	for profile_name, starting_profile_data in pairs(character_starting_data) do
		if not characters_data[profile_name] then
			local profile_data = table.clone(starting_profile_data)

			profile_data.version_requirement = nil
			new_characters_data[profile_name] = profile_data
			has_new_characters = true
		end
	end

	if not has_new_characters then
		return nil
	end

	return table.merge(table.clone(characters_data), new_characters_data)
end

function handleReadOnlyData(player_starting_data, player_read_only_data, profile_starting_data, profile_data)
	local updated_read_only_data = recursiveObjectMerge(player_read_only_data, player_starting_data.read_only)
	local updated_profile_data

	if not compareObjectKeys(profile_starting_data, profile_data) then
		updated_profile_data = table.merge(table.clone(profile_starting_data), profile_data)
	end

	return updated_read_only_data, updated_profile_data
end

handlers.versusPlayerSetup = function (args)
	local character_starting_data_key = "vs_character_starting_data"
	local title_internal_data_result = server.GetTitleInternalData({
		Keys = {
			"vs_starting_inventory_items",
			character_starting_data_key,
			"vs_profile_starting_data",
			"vs_player_starting_data",
		},
	})
	local title_internal_data = title_internal_data_result.Data
	local starting_inventory_items = parseTitleData(title_internal_data, "vs_starting_inventory_items", TYPES_LOOKUP.JSON)
	local character_starting_data = parseTitleData(title_internal_data, character_starting_data_key, TYPES_LOOKUP.JSON)
	local profile_starting_data = parseTitleData(title_internal_data, "vs_profile_starting_data", TYPES_LOOKUP.JSON)
	local player_starting_data = parseTitleData(title_internal_data, "vs_player_starting_data", TYPES_LOOKUP.JSON)
	local read_only_keys = table.keys(player_starting_data.read_only)
	local user_read_only_data_keys = {
		"owned_dlcs",
		"vs_characters_data",
		"vs_profile_data",
	}

	table.append(user_read_only_data_keys, read_only_keys)

	local user_read_only_data_result = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = user_read_only_data_keys,
	})
	local user_read_only_data = user_read_only_data_result.Data
	local owned_dlcs = parseUserData(user_read_only_data, "owned_dlcs", TYPES_LOOKUP.JSON) or {}
	local characters_data = parseUserData(user_read_only_data, "vs_characters_data", TYPES_LOOKUP.JSON) or {}
	local profile_data = parseUserData(user_read_only_data, "vs_profile_data", TYPES_LOOKUP.JSON) or {}
	local parsed_read_only_data = {}

	for i = 1, #read_only_keys do
		local key = read_only_keys[i]

		parsed_read_only_data[key] = parseUserData(user_read_only_data, key, TYPES_LOOKUP.JSON)
	end

	local num_items_granted = handleInventoryItems(starting_inventory_items, owned_dlcs)
	local updated_characters_data = handleCharactersData(character_starting_data, characters_data)
	local updated_read_only_data, updated_profile_data = handleReadOnlyData(player_starting_data, parsed_read_only_data, profile_starting_data, profile_data)
	local new_user_read_only_data = {}

	for key, value in pairs(updated_read_only_data) do
		new_user_read_only_data[key] = JSON.stringify(value)
	end

	local vs_characters_data = updated_characters_data and JSON.stringify(updated_characters_data)
	local vs_profile_data = updated_profile_data and JSON.stringify(updated_profile_data)

	new_user_read_only_data.vs_characters_data = vs_characters_data
	new_user_read_only_data.vs_profile_data = vs_profile_data

	server.UpdateUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Data = new_user_read_only_data,
	})

	return {
		num_items_granted = num_items_granted,
		vs_characters_data = vs_characters_data or JSON.stringify(characters_data),
		vs_profile_data = vs_profile_data or JSON.stringify(profile_data),
		unlocked_cosmetics = new_user_read_only_data.unlocked_cosmetics,
		unlocked_weapon_skins = new_user_read_only_data.unlocked_weapon_skins,
	}
end

handlers.removeExcessBogenhafenChests = function (args)
	local fixDataIds = getFixIds()
	local alreadyDone = checkFixDataId("excess_bogenhafen_chests", table.set(fixDataIds))

	if alreadyDone then
		return {}
	end

	local inventory = get_inventory_items(currentPlayerId)
	local bogenhafen_chest

	for _, item in pairs(inventory) do
		if item.ItemID == "bogenhafen_chest" then
			bogenhafen_chest = item

			break
		end
	end

	if not bogenhafen_chest then
		updateFixDataIds({
			"excess_bogenhafen_chests",
		}, fixDataIds)

		return
	end

	local num_bogenhafen_chests = bogenhafen_chest.RemainingUses
	local bogenhafen_rewards = remaining_bogenhafen_rewards(args)
	local unclaimed_cosmetics = bogenhafen_rewards.unclaimed_cosmetics
	local num_chests_to_remove = num_bogenhafen_chests - unclaimed_cosmetics

	if num_chests_to_remove > 0 then
		local itemInstanceId = bogenhafen_chest.ItemInstanceId
		local request = {
			PlayFabId = currentPlayerId,
			ItemInstanceId = itemInstanceId,
			UsesToAdd = -num_chests_to_remove,
		}

		server.ModifyItemUses(request)
	end

	updateFixDataIds({
		"excess_bogenhafen_chests",
	}, fixDataIds)
end

handlers.removeDuplicateBogenhafenCosmetics = function (args)
	local fixDataIds = getFixIds()
	local alreadyDone = checkFixDataId("remove_duplicate_bogenhafen_cosmetics", table.set(fixDataIds))

	if alreadyDone then
		return {}
	end

	local bogenhafen_cosmetics = {}
	local owned_cosmetics = {}
	local duplicate_cosmetics = {}
	local request = {
		Keys = {
			"loot_tables",
		},
	}
	local title_data_result = server.GetTitleInternalData(request)
	local loot_tables = title_data_result.Data.loot_tables

	for hero, hero_table in pairs(loot_tables) do
		local all_bogenhafen = hero_table.all_bogenhafen

		for item, _ in pairs(all_bogenhafen) do
			bogenhafen_cosmetics[#bogenhafen_cosmetics + 1] = item
		end
	end

	local inventory = get_inventory_items(currentPlayerId)

	for _, item in pairs(inventory) do
		local itemId = item.ItemId

		if table.find(bogenhafen_cosmetics, itemId) then
			if owned_cosmetics[itemId] then
				duplicate_cosmetics[#duplicate_cosmetics + 1] = item.ItemInstanceId
			else
				owned_cosmetics[itemId] = true
			end
		end
	end

	local data = {}

	for idx, item_instance_id in ipairs(duplicate_cosmetics) do
		data[#data + 1] = {
			PlayFabId = currentPlayerId,
			ItemInstanceId = item_instance_id,
		}
	end

	request = {
		Items = data,
	}

	server.RevokeInventoryItems(request)
	updateFixDataIds({
		"remove_duplicate_bogenhafen_cosmetics",
	}, fixDataIds)

	return {}
end

handlers.reportNegativeShillings = function (args)
	local virtual_currency = get_virtual_currency(currentPlayerId)
	local current_silver_money = virtual_currency.SM

	if current_silver_money and current_silver_money < 0 then
		server.WritePlayerEvent({
			EventName = "negative_currency_report",
			PlayFabId = currentPlayerId,
			Body = {
				ShillingAmount = current_silver_money,
			},
		})
	end
end

handlers.restoreNegativeShillings = function (args)
	local virtual_currency = get_virtual_currency(currentPlayerId)
	local current_silver_money = virtual_currency.SM

	if current_silver_money and current_silver_money < 0 then
		local amount = current_silver_money * -1

		server.AddUserVirtualCurrency({
			VirtualCurrency = "SM",
			PlayFabId = currentPlayerId,
			Amount = amount,
		})
	end
end

function getFixIds()
	local userInternalDataResult = server.GetUserInternalData({
		PlayFabId = currentPlayerId,
		Keys = {
			"fix_data_ids",
		},
	})
	local fixDataIds = parse_data_value(userInternalDataResult.Data, "fix_data_ids", TYPES_LOOKUP.STRING) or ""

	return string.split_deprecated(fixDataIds, ",")
end

function checkFixDataId(id, existingIds)
	existingIds = existingIds or table.set(getFixIds())

	return existingIds[id]
end

function updateFixDataIds(ids, existingIds)
	if #ids == 0 then
		return
	end

	existingIds = existingIds or getFixIds()

	table.append(existingIds, ids)
	server.UpdateUserInternalData({
		PlayFabId = currentPlayerId,
		Data = {
			fix_data_ids = table.concat(existingIds, ","),
		},
	})
end

function giveInventoryItems(items_string, player_id)
	player_id = player_id or currentPlayerId

	local existing_items = get_inventory_items(player_id)
	local new_items

	if type(items_string) == "string" then
		new_items = JSON.parse(items_string)
	else
		new_items = items_string
	end

	local items_to_grant = {}

	for key, item_data in pairs(new_items) do
		local item_name = item_data.name or item_data.item_id
		local custom_data = item_data.custom_data
		local item_exists = false

		for _, data in pairs(existing_items) do
			local existing_custom_data = data.CustomData

			if data.ItemId == item_name then
				if not custom_data then
					item_exists = true

					break
				end

				local rarity = custom_data.rarity == nil or custom_data.rarity == existing_custom_data.rarity
				local power_level = custom_data.power_level == nil or custom_data.power_level == existing_custom_data.power_level

				if rarity and power_level then
					item_exists = true

					break
				end
			end
		end

		if not item_exists then
			local item_to_grant = {
				PlayFabId = player_id,
				ItemId = item_name,
			}

			if item_data.custom_data then
				item_to_grant.Data = item_data.custom_data
			end

			items_to_grant[#items_to_grant + 1] = item_to_grant
		end
	end

	if #items_to_grant > 0 then
		local grant_items_to_users_result = server.GrantItemsToUsers({
			ItemGrants = items_to_grant,
		})

		return table.size(grant_items_to_users_result.ItemGrantResults)
	end

	return 0
end

handlers.fixInventoryData1 = function (args)
	local item_revokes = {}
	local item_grants = {}
	local player_id = currentPlayerId
	local keys = {
		"sign_in_reward_ids",
		"fix_data_ids",
	}
	local request = {
		PlayFabId = player_id,
		Keys = keys,
	}
	local user_data_result = server.GetUserInternalData(request)
	local user_internal_data = user_data_result.Data
	local hero_names = {
		"dwarf_ranger",
		"wood_elf",
		"empire_soldier",
		"bright_wizard",
		"witch_hunter",
	}
	local experience_keys = {
		"dwarf_ranger_experience",
		"wood_elf_experience",
		"empire_soldier_experience",
		"bright_wizard_experience",
		"witch_hunter_experience",
	}
	local experience_pool_keys = {
		"dwarf_ranger_experience_pool",
		"wood_elf_experience_pool",
		"empire_soldier_experience_pool",
		"bright_wizard_experience_pool",
		"witch_hunter_experience_pool",
	}
	local extra_keys = {
		"unlocked_weapon_skins",
		"unlocked_cosmetics",
	}
	local user_read_only_data_keys = {}

	table.append(user_read_only_data_keys, experience_keys)
	table.append(user_read_only_data_keys, experience_pool_keys)
	table.append(user_read_only_data_keys, extra_keys)

	local request = {
		PlayFabId = currentPlayerId,
		Keys = user_read_only_data_keys,
	}
	local user_data_result = server.GetUserReadOnlyData(request)
	local user_read_only_data = user_data_result.Data
	local unlocked_weapon_skins = table.set(user_read_only_data.unlocked_weapon_skins and JSON.parse(user_read_only_data.unlocked_weapon_skins.Value) or {})
	local unlocked_cosmetics = parse_data_value(user_read_only_data, "unlocked_cosmetics", TYPES_LOOKUP.JSON) or {
		hat = {},
		frame = {},
		skin = {},
	}
	local changed_cosmetics = false
	local request = {
		Keys = {
			"level_up_reward_data",
			"experience_levels",
			"weapon_skin_data",
		},
	}
	local title_data_result = server.GetTitleInternalData(request)
	local weapon_skin_data = title_data_result.Data.weapon_skin_data
	local item_lists = get_inventory_and_catalog_items(player_id)
	local catalogItemsLookup = server.GetCatalogItemsLookup()
	local inventory_items = item_lists[1]
	local catalog_items = item_lists[2]
	local platform = get_platform()
	local sign_in_reward_ids = user_internal_data.sign_in_reward_ids and user_internal_data.sign_in_reward_ids.Value
	local new_sign_in_reward_ids = {}
	local success, reward_ids_array = pcall(JSON.parse, sign_in_reward_ids)

	if not success then
		reward_ids_array = string.split_deprecated(sign_in_reward_ids, ",")
	end

	local reward_ids = table.set(reward_ids_array)
	local fix_data_ids = user_internal_data.fix_data_ids and user_internal_data.fix_data_ids.Value
	local new_fix_data_ids = fix_data_ids or ""
	local has_vt2_ce = reward_ids.vt2_collectors_edition

	if has_vt2_ce and not table.contains(unlocked_cosmetics.frame, "frame_collectors_edition") then
		unlocked_cosmetics.frame[#unlocked_cosmetics.frame + 1] = "frame_collectors_edition"
		changed_cosmetics = true
	end

	local new_user_read_only_data = {}
	local level_up_reward_data = title_data_result.Data.level_up_reward_data
	local experience_levels = title_data_result.Data.experience_levels
	local updated_xp_data = {}

	verifyXpPools(experience_levels, user_read_only_data, updated_xp_data)

	if table.size(updated_xp_data) > 0 then
		table.merge(new_user_read_only_data, updated_xp_data)
	end

	for i = 1, #experience_keys do
		local key = experience_keys[i]
		local experience = updated_xp_data[key] or tonumber(user_read_only_data[key].Value)
		local level = calculate_level_from_experience(experience, experience_levels)
		local hero_name = hero_names[i]
		local level_up_rewards = level_up_reward_data[hero_name]

		for j = 1, level do
			local rewards = level_up_rewards[j]

			if rewards and #rewards > 0 then
				for k = 1, #rewards do
					local reward_data = rewards[k]
					local item_name = reward_data.item_name
					local custom_data = reward_data.custom_data
					local has_item = has_inventory_item(inventory_items, item_name, custom_data)

					if not has_item then
						local item_grant = {
							PlayFabId = player_id,
							ItemId = item_name,
							Data = custom_data,
						}

						item_grants[#item_grants + 1] = item_grant
					end
				end
			end
		end
	end

	local fix_ids = fix_data_ids and string.split_deprecated(fix_data_ids, ",") or {}
	local has_received_veteran_illusion_reimbursement = reward_ids.veteran_illusion_reimbursement2
	local grant_crossbow = 0
	local grant_halberd = 0
	local crossbow_skin_name = "wh_repeating_crossbow_skin_03_runed_01"
	local halberd_skin_name = "es_halberd_skin_04_runed_01"

	if not has_received_veteran_illusion_reimbursement then
		for i = 1, #inventory_items do
			local item = inventory_items[i]
			local item_name = item.ItemId
			local custom_data = item.CustomData

			if custom_data then
				if custom_data.skin and custom_data.skin == crossbow_skin_name then
					grant_crossbow = grant_crossbow - 1
				end

				if custom_data.skin and custom_data.skin == halberd_skin_name then
					grant_halberd = grant_halberd - 1
				end

				if item_name == "wh_crossbow_repeater" then
					local rarity = custom_data.rarity

					if rarity == "unique" then
						grant_crossbow = grant_crossbow + 1
					end
				elseif item_name == "es_halberd" then
					local rarity = custom_data.rarity

					if rarity == "unique" then
						grant_halberd = grant_halberd + 1
					end
				end
			end
		end

		if grant_crossbow > 0 then
			unlocked_weapon_skins[crossbow_skin_name] = true
		end

		if grant_halberd > 0 then
			unlocked_weapon_skins[halberd_skin_name] = true
		end

		new_sign_in_reward_ids.veteran_illusion_reimbursement2 = true
	end

	local results = cleanupWeaponSkins(inventory_items, catalog_items, catalogItemsLookup, weapon_skin_data.skin_combinations, weapon_skin_data.default_skins)

	for key, _ in pairs(results.unlocked) do
		unlocked_weapon_skins[key] = true
	end

	for i = 1, #results.revoke do
		local item = results.revoke[i]

		item_revokes[#item_revokes + 1] = {
			PlayFabId = player_id,
			ItemInstanceId = item.ItemInstanceId,
		}
	end

	unlocked_weapon_skins = table.keys(unlocked_weapon_skins)

	if #unlocked_weapon_skins > 0 then
		new_user_read_only_data.unlocked_weapon_skins = JSON.stringify(unlocked_weapon_skins)
	end

	local quickplay_stat_names = {
		"played_levels_quickplay_catacombs",
		"played_levels_quickplay_fort",
		"played_levels_quickplay_military",
		"played_levels_quickplay_warcamp",
		"played_levels_quickplay_skittergate",
		"played_levels_quickplay_prologue",
		"played_levels_quickplay_elven_ruins",
		"played_levels_quickplay_skaven_stronghold",
		"played_levels_quickplay_ground_zero",
		"played_levels_quickplay_bell",
		"played_levels_quickplay_ussingen",
		"played_levels_quickplay_nurgle",
		"played_levels_quickplay_mines",
		"played_levels_quickplay_farmlands",
	}
	local updated_statistics = {}
	local has_fixed_bogenhafen_quickplay_stats = reward_ids.bogenhafen_quickplay_reset

	if not has_fixed_bogenhafen_quickplay_stats then
		for i = 1, #quickplay_stat_names do
			local stat_name = quickplay_stat_names[i]

			updated_statistics[stat_name] = 3
		end

		new_sign_in_reward_ids.bogenhafen_quickplay_reset = true
	end

	local has_fixed_bell_quickplay_stat = array_contains(fix_ids, "bell_quickplay_fix")

	if not has_fixed_bell_quickplay_stat then
		local request = {
			PlayFabId = currentPlayerId,
			StatisticNames = quickplay_stat_names,
		}
		local quickplay_statistics_data = server.GetPlayerStatistics(request)
		local quickplay_statistics = quickplay_statistics_data.Statistics
		local most_plays = 0

		for i = 1, #quickplay_statistics do
			local stat = quickplay_statistics[i]
			local value = tonumber(stat.Value) or 0
			local name = stat.StatisticName

			if name ~= "played_levels_quickplay_bell" and most_plays < value then
				most_plays = value
			end
		end

		if not updated_statistics.played_levels_quickplay_bell then
			updated_statistics.played_levels_quickplay_bell = most_plays
		end

		new_fix_data_ids = new_fix_data_ids .. ",bell_quickplay_fix"
	end

	local has_fixed_collected_bogenhafen_cosmetics_stat = array_contains(fix_ids, "collected_bogenhafen_cosmetics_fix2")

	if not has_fixed_collected_bogenhafen_cosmetics_stat then
		local remaining_rewards = remaining_bogenhafen_rewards()
		local collected_cosmetics = remaining_rewards.available_cosmetics - remaining_rewards.unclaimed_cosmetics

		updated_statistics.collected_bogenhafen_cosmetics = collected_cosmetics
		new_fix_data_ids = new_fix_data_ids .. ",collected_bogenhafen_cosmetics_fix2"
	end

	local updated_statistic_keys = table.keys(updated_statistics)

	if #updated_statistic_keys > 0 then
		local request = {
			PlayFabId = currentPlayerId,
			Statistics = {},
		}

		for i = 1, #updated_statistic_keys do
			local stat_name = updated_statistic_keys[i]
			local value = updated_statistics[stat_name]

			request.Statistics[#request.Statistics + 1] = {
				StatisticName = stat_name,
				Value = value,
			}
		end

		server.UpdatePlayerStatistics(request)
	end

	local old_and_new_sign_in_rewards = set_union(reward_ids, new_sign_in_reward_ids)

	if table.size(old_and_new_sign_in_rewards) > table.size(reward_ids) or new_fix_data_ids ~= fix_data_ids then
		local data = {}

		if table.size(old_and_new_sign_in_rewards) > table.size(reward_ids) then
			local keys = table.keys(old_and_new_sign_in_rewards)

			data.sign_in_reward_ids = JSON.stringify(keys)
		end

		if new_fix_data_ids ~= fix_data_ids then
			data.fix_data_ids = new_fix_data_ids
		end

		local request = {
			PlayFabId = currentPlayerId,
			Data = data,
		}

		server.UpdateUserInternalData(request)
	end

	if not table.contains(unlocked_cosmetics.frame, "frame_0000") then
		unlocked_cosmetics.frame[#unlocked_cosmetics.frame + 1] = "frame_0000"
		changed_cosmetics = true
	end

	if changed_cosmetics then
		new_user_read_only_data.unlocked_cosmetics = JSON.stringify(unlocked_cosmetics)
	end

	if table.size(new_user_read_only_data) > 0 then
		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = new_user_read_only_data,
		})
	end

	if #item_revokes > 0 then
		local request = {
			Items = item_revokes,
		}
		local grant_items_result = server.RevokeInventoryItems(request)
		local event_name = EVENT_NAMES.PLAYER_INVENTORY_DATA_FIXED
		local event_body = {
			ItemRevokeResults = item_revokes,
		}

		write_player_event(player_id, event_name, event_body)
	end

	if #item_grants > 0 then
		local request = {
			ItemGrants = item_grants,
		}
		local grant_items_result = server.GrantItemsToUsers(request)
		local event_name = EVENT_NAMES.PLAYER_INVENTORY_DATA_FIXED
		local event_body = {
			ItemGrantResults = item_grants,
		}

		write_player_event(player_id, event_name, event_body)
	end

	if table.size(updated_xp_data) > 0 then
		local event_name = EVENT_NAMES.XP_POOLS_CREATED
		local event_body = {
			Data = JSON.stringify(updated_xp_data),
		}

		write_player_event(player_id, event_name, event_body)
	end

	return {
		updated_xp_data = updated_xp_data,
		new_read_only_data = new_user_read_only_data,
	}
end

handlers.fixInventoryData2 = function (args)
	local item_revokes = {}
	local player_id = currentPlayerId
	local user_internal_data_result = server.GetUserInternalData({
		PlayFabId = player_id,
		Keys = {
			"fix_data_ids",
		},
	})
	local user_internal_data = user_internal_data_result.Data
	local fix_data_ids = user_internal_data.fix_data_ids and user_internal_data.fix_data_ids.Value
	local new_fix_data_ids = fix_data_ids
	local fix_ids = fix_data_ids and string.split_deprecated(fix_data_ids, ",") or {}
	local user_data_result = server.GetUserReadOnlyData({
		PlayFabId = player_id,
		Keys = {
			"unlocked_cosmetics",
		},
	})
	local unlocked_cosmetics = parse_data_value(user_data_result.Data, "unlocked_cosmetics", TYPES_LOOKUP.JSON) or {
		hat = {},
		frame = {},
		skin = {},
	}
	local title_data_result = server.GetTitleInternalData({
		Keys = {
			"weapon_skin_data",
		},
	})
	local weapon_skin_data = title_data_result.Data.weapon_skin_data
	local inventory_items = get_inventory_items(player_id)
	local catalogItemsLookup = server.GetCatalogItemsLookup()

	for i = 1, #inventory_items do
		local item = inventory_items[i]
		local catalog_item = catalogItemsLookup[item.ItemId]

		if not catalog_item then
			item_revokes[#item_revokes + 1] = {
				PlayFabId = player_id,
				ItemInstanceId = item.ItemInstanceId,
				item_id = item.ItemId,
			}
		end
	end

	local cosmetics_removed = false

	for category, items in pairs(unlocked_cosmetics) do
		local new_data = table.filter_to_array(items, function (item)
			local catalog_item = catalogItemsLookup[item]

			if catalog_item then
				return true
			end

			cosmetics_removed = true

			return false
		end)

		if #new_data ~= #items then
			unlocked_cosmetics[category] = new_data
		end
	end

	if #item_revokes > 0 then
		local revoke_items_result = server.RevokeInventoryItems({
			Items = item_revokes,
		})

		write_player_event(player_id, EVENT_NAMES.PLAYER_INVENTORY_DATA_FIXED, {
			ItemRevokeResults = item_revokes,
		})
	end

	local new_user_read_only_data = {}

	if cosmetics_removed then
		new_user_read_only_data.unlocked_cosmetics = JSON.stringify(unlocked_cosmetics)
	end

	if not table.is_empty(new_user_read_only_data) then
		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = new_user_read_only_data,
		})
	end

	if new_fix_data_ids ~= fix_data_ids then
		local data = {}

		if new_fix_data_ids ~= fix_data_ids then
			data.fix_data_ids = new_fix_data_ids
		end

		local request = {
			PlayFabId = currentPlayerId,
			Data = data,
		}

		server.UpdateUserInternalData(request)
	end
end

function addAndVerifyDefaultLoadouts(default_loadouts, user_loadouts, slots_to_verify, unlocked_cosmetics, inventory_items, unlocked_weapon_poses)
	local default_slots = {
		slot_melee = true,
		slot_necklace = true,
		slot_pose = true,
		slot_ranged = true,
		slot_ring = true,
		slot_trinket_1 = true,
	}
	local cosmetic_slots = {
		slot_frame = "frame",
		slot_hat = "hat",
		slot_skin = "skin",
	}
	local updated = false
	local title_version = default_loadouts.version or 1
	local user_version = user_loadouts.version or 0

	for career_name, default_career_loadouts in pairs(default_loadouts) do
		if career_name ~= "version" then
			user_loadouts[career_name] = user_loadouts[career_name] or {}

			local existing_career_loadouts = user_loadouts[career_name]

			for i = 1, #default_career_loadouts do
				local default_career_loadout = default_career_loadouts[i]

				existing_career_loadouts[i] = existing_career_loadouts[i] or {}

				local existing_career_loadout = existing_career_loadouts[i]

				for j = 1, #slots_to_verify do
					local slot_name = slots_to_verify[j]

					if not existing_career_loadout[slot_name] or title_version ~= user_version then
						local item_name = default_career_loadout[slot_name]
						local cosmetic_type = cosmetic_slots[slot_name]

						if cosmetic_type then
							if table.contains(unlocked_cosmetics[cosmetic_type], item_name) then
								existing_career_loadout[slot_name] = item_name
							end
						elseif slot_name == "slot_pose" then
							if table.contains(unlocked_weapon_poses, item_name) then
								existing_career_loadout[slot_name] = item_name
							end
						elseif slot_name == "talents" then
							existing_career_loadout[slot_name] = default_career_loadout[slot_name]
						else
							for _, item in pairs(inventory_items) do
								local custom_item_data = item.CustomData
								local rarity = custom_item_data and custom_item_data.rarity

								if item.ItemId == item_name then
									if default_slots[slot_name] then
										if rarity == "default" then
											existing_career_loadout[slot_name] = item.ItemInstanceId

											break
										end
									else
										existing_career_loadout[slot_name] = item.ItemInstanceId

										break
									end
								end
							end
						end

						updated = true
					end
				end
			end
		end
	end

	if not updated then
		return nil
	end

	user_loadouts.version = title_version

	return user_loadouts
end

handlers.verifyDefaultLoadouts = function (args)
	local slots_to_verify = args.slots_to_verify
	local title_internal_data_result = server.GetTitleInternalData({
		PlayFabId = currentPlayerId,
		Keys = {
			"character_default_loadouts",
			"vs_character_default_loadouts",
		},
	})
	local title_internal_data = title_internal_data_result.Data
	local character_default_loadouts = parseTitleData(title_internal_data, "character_default_loadouts", TYPES_LOOKUP.JSON) or {}
	local vs_character_default_loadouts = parseTitleData(title_internal_data, "vs_character_default_loadouts", TYPES_LOOKUP.JSON) or {}
	local user_read_only_data_result = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = {
			"character_default_loadouts",
			"vs_character_default_loadouts",
			"unlocked_cosmetics",
			"unlocked_weapon_poses",
		},
	})
	local user_read_only_data = user_read_only_data_result.Data
	local existing_character_default_loadouts = parseUserData(user_read_only_data, "character_default_loadouts", TYPES_LOOKUP.JSON) or {}
	local existing_vs_character_default_loadouts = parseUserData(user_read_only_data, "vs_character_default_loadouts", TYPES_LOOKUP.JSON) or {}
	local unlocked_weapon_poses = parseUserData(user_read_only_data, "unlocked_weapon_poses", TYPES_LOOKUP.JSON) or {
		"default_weapon_pose_01",
	}
	local unlocked_cosmetics = parseUserData(user_read_only_data, "unlocked_cosmetics", TYPES_LOOKUP.JSON) or {
		hat = {},
		frame = {},
		skin = {},
	}
	local new_user_data = {}
	local inventory_items = get_inventory_items(currentPlayerId)
	local new_character_default_loadouts = addAndVerifyDefaultLoadouts(character_default_loadouts, existing_character_default_loadouts, slots_to_verify, unlocked_cosmetics, inventory_items, unlocked_weapon_poses)

	if new_character_default_loadouts then
		new_user_data.character_default_loadouts = JSON.stringify(new_character_default_loadouts)

		local old_character_default_loadouts = user_read_only_data.character_default_loadouts

		old_character_default_loadouts = old_character_default_loadouts and old_character_default_loadouts.Value or ""

		write_player_event(currentPlayerId, EVENT_NAMES.VERIFY_DEFAULT_LOADOUTS, {
			game_mode = "adventure",
			success = true,
			new_character_default_loadouts = new_user_data.character_default_loadouts,
			old_character_default_loadouts = old_character_default_loadouts,
		})
	end

	local new_vs_character_default_loadouts = addAndVerifyDefaultLoadouts(vs_character_default_loadouts, existing_vs_character_default_loadouts, slots_to_verify, unlocked_cosmetics, inventory_items, unlocked_weapon_poses)

	if new_vs_character_default_loadouts then
		new_user_data.vs_character_default_loadouts = JSON.stringify(new_vs_character_default_loadouts)

		local old_vs_character_default_loadouts = user_read_only_data.vs_character_default_loadouts

		old_vs_character_default_loadouts = old_vs_character_default_loadouts and old_vs_character_default_loadouts.Value or ""

		write_player_event(currentPlayerId, EVENT_NAMES.VERIFY_DEFAULT_LOADOUTS, {
			game_mode = "versus",
			success = true,
			new_character_default_loadouts = new_user_data.vs_character_default_loadouts,
			old_character_default_loadouts = old_vs_character_default_loadouts,
		})
	end

	if not table.is_empty(new_user_data) then
		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = new_user_data,
		})
	end

	return {
		character_default_loadouts = existing_character_default_loadouts,
		vs_character_default_loadouts = existing_vs_character_default_loadouts,
	}
end

handlers.fixCareerData = function (args)
	local mechanism = args.mechanism
	local userReadOnlyDataResult = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = {
			"owned_dlcs",
		},
	})
	local owned_dlcs = userReadOnlyDataResult.Data.owned_dlcs and JSON.parse(userReadOnlyDataResult.Data.owned_dlcs.Value) or {}

	if mechanism == "weaves" then
		return fixCareerDataWeaves(args, owned_dlcs)
	end

	local player_id = currentPlayerId
	local careers_data = args.broken_slots
	local starting_inventory_items_key = "starting_inventory_items"
	local starting_gear_key = "character_starting_gear"
	local characters_data_key = "characters_data"
	local player_starting_data_key = "player_starting_data"

	if mechanism == "versus" then
		starting_inventory_items_key = "vs_starting_inventory_items"
		starting_gear_key = "vs_character_starting_gear"
		characters_data_key = "vs_characters_data"
		player_starting_data_key = "vs_player_starting_data"
	end

	local title_data_response = server.GetTitleInternalData({
		PlayFabId = player_id,
		Keys = {
			starting_inventory_items_key,
			starting_gear_key,
			player_starting_data_key,
		},
	})
	local starting_inventory_items = parseTitleData(title_data_response.Data, starting_inventory_items_key, TYPES_LOOKUP.JSON)
	local player_starting_data = parseTitleData(title_data_response.Data, player_starting_data_key, TYPES_LOOKUP.JSON)
	local items = {}

	for i = 1, #starting_inventory_items do
		local item_data = starting_inventory_items[i]
		local required_dlcs = item_data.required_dlcs or {}
		local owns_required_dlcs = table.every(required_dlcs, function (key, value)
			return table.contains(owned_dlcs, value)
		end)

		if owns_required_dlcs then
			items[#items + 1] = item_data
		end
	end

	local userReadOnlyDataResult = server.GetUserReadOnlyData({
		PlayFabId = player_id,
		Keys = {
			characters_data_key,
			"unlocked_weapon_skins",
			"unlocked_cosmetics",
			"unlocked_weapon_poses",
		},
	})
	local unlockedCosmetics = parseUserData(userReadOnlyDataResult.Data, "unlocked_cosmetics", TYPES_LOOKUP.JSON) or {
		hat = {},
		frame = {},
		skin = {},
	}
	local unlockedWeaponSkins = parseUserData(userReadOnlyDataResult.Data, "unlocked_weapon_skins", TYPES_LOOKUP.JSON) or {}
	local unlockedWeaponPoses = parseUserData(userReadOnlyDataResult.Data, "unlocked_weapon_poses", TYPES_LOOKUP.JSON) or {
		"default_weapon_pose_01",
	}
	local newWeaponPoses = {}
	local newWeaponSkins = {}
	local inventoryItems = {}
	local newCosmetics = {
		skin = {},
		hat = {},
		frame = {},
	}
	local catalogItems = server.GetCatalogItemsLookup()

	for i = 1, #items do
		local item = items[i]
		local item_name = item.name
		local catalogItem = catalogItems[item_name]
		local slotType = catalogItem.CustomData.slot_type

		if UNLOCKED_COSMETICS_LOOKUP[slotType] then
			if not table.contains(unlockedCosmetics[slotType], item_name) then
				newCosmetics[slotType][#newCosmetics[slotType] + 1] = item_name
				unlockedCosmetics[slotType][#unlockedCosmetics[slotType] + 1] = item_name
			end
		elseif slotType == "weapon_pose" then
			if not table.contains(unlockedWeaponPoses, item_name) then
				newWeaponPoses[#newWeaponPoses + 1] = item_name
				unlockedWeaponPoses[#unlockedWeaponPoses + 1] = item_name
			end
		elseif slotType == "weapon_skin" then
			if not table.contains(unlockedWeaponSkins, item_name) then
				newWeaponSkins[#newWeaponSkins + 1] = item_name
				unlockedWeaponSkins[#unlockedWeaponSkins + 1] = item_name
			end
		else
			inventoryItems[#inventoryItems + 1] = item
		end
	end

	local startCosmetics = player_starting_data.read_only.unlocked_cosmetics or {}

	for slotType, cosmetic_items in pairs(startCosmetics) do
		for i = 1, #cosmetic_items do
			local item_name = cosmetic_items[i]

			if not table.contains(unlockedCosmetics[slotType], item_name) then
				newCosmetics[slotType][#newCosmetics[slotType] + 1] = item_name
				unlockedCosmetics[slotType][#unlockedCosmetics[slotType] + 1] = item_name
			end
		end
	end

	local numCosmeticsAdded = 0

	for _, cosmetic_items in pairs(newCosmetics) do
		numCosmeticsAdded = numCosmeticsAdded + #cosmetic_items
	end

	local num_items_granted = giveInventoryItems(inventoryItems)
	local character_starting_gear = title_data_response.Data[starting_gear_key]
	local fixed_gear = {}

	for career_name, data in pairs(careers_data) do
		fixed_gear[career_name] = {}
	end

	local existing_character_data = parseUserData(userReadOnlyDataResult.Data, characters_data_key, TYPES_LOOKUP.JSON) or {}

	fixBrokenSlots(careers_data, character_starting_gear, "default", fixed_gear, player_id, unlockedCosmetics, unlockedWeaponPoses)

	for character_name, data in pairs(existing_character_data) do
		local careers = data.careers

		for career_name, fixed_career_gear in pairs(fixed_gear) do
			if careers[career_name] then
				if table.is_empty(fixed_career_gear) then
					careers[career_name] = nil
				else
					recursiveObjectMerge(careers[career_name], fixed_career_gear)
				end

				fixed_gear[career_name] = nil
			end
		end
	end

	local stringifiedCosmetics = JSON.stringify(unlockedCosmetics)
	local stringifiedWeaponSkins = JSON.stringify(unlockedWeaponSkins)
	local stringifiedWeaponPoses = JSON.stringify(unlockedWeaponPoses)
	local old_character_data = userReadOnlyDataResult.Data[characters_data_key]

	old_character_data = old_character_data and old_character_data.Value or ""

	server.UpdateUserReadOnlyData({
		PlayFabId = player_id,
		Data = {
			[characters_data_key] = JSON.stringify(existing_character_data),
			unlocked_cosmetics = stringifiedCosmetics,
			unlocked_weapon_skins = stringifiedWeaponSkins,
			unlocked_weapon_poses = stringifiedWeaponPoses,
		},
	})
	write_player_event(currentPlayerId, EVENT_NAMES.FIX_CAREER_DATA, {
		success = true,
		broken_slots = args.broken_slots,
		new_character_data = JSON.stringify(existing_character_data),
		old_character_data = old_character_data,
		character_data_key = characters_data_key,
	})

	if numCosmeticsAdded > 0 then
		write_player_event(player_id, EVENT_NAMES.PLAYER_COSMETIC_ITEMS_ADDED, {
			origin = "fixCareerData",
			items = newCosmetics,
		})
	end

	if #newWeaponSkins > 0 then
		write_player_event(player_id, EVENT_NAMES.PLAYER_WEAPON_SKIN_ITEMS_ADDED, {
			origin = "fixCareerData",
			items = newWeaponSkins,
		})
	end

	if #newWeaponPoses > 0 then
		write_player_event(player_id, EVENT_NAMES.PLAYER_WEAPON_POSES_ITEMS_ADDED, {
			origin = "fixCareerData",
			items = newWeaponPoses,
		})
	end

	return {
		character_starting_gear = existing_character_data,
		num_items_granted = num_items_granted + numCosmeticsAdded,
		unlocked_cosmetics = stringifiedCosmetics,
		unlocked_weapon_skins = stringifiedWeaponSkins,
		unlocked_weapon_poses = stringifiedWeaponPoses,
	}
end

local FixDataHandlers = {
	all = {
		{
			name = "remove_duplicate_unseen_rewards",
			func = function ()
				local userDataResult = server.GetUserData({
					PlayFabId = currentPlayerId,
					Keys = {
						"unseen_rewards",
					},
				})
				local unseenRewardsArray = parse_data_value(userDataResult.Data, "unseen_rewards", TYPES_LOOKUP.JSON) or {}
				local duplicates = {}
				local filteredUnseenRewards = table.filter_to_array(unseenRewardsArray, function (reward)
					if UNLOCKED_COSMETICS_LOOKUP[reward.reward_type] or reward.reward_type == "weapon_skin" then
						if not duplicates[reward.item_id] then
							duplicates[reward.item_id] = true

							return true
						end

						return false
					end

					return true
				end)

				if #filteredUnseenRewards ~= #unseenRewardsArray then
					server.UpdateUserData({
						PlayFabId = currentPlayerId,
						Data = {
							unseen_rewards = JSON.stringify(filteredUnseenRewards),
						},
					})
				end

				return {
					mark_checked = true,
				}
			end,
		},
		{
			name = "total_collected_essence",
			func = function ()
				return {
					mark_checked = false,
				}
			end,
		},
		{
			name = "bell_quickplay_fix",
			bell_quickplay_fix = function ()
				return {
					mark_checked = false,
				}
			end,
		},
		{
			name = "remove_duplicate_bogenhafen_cosmetics",
			func = function ()
				return {
					mark_checked = false,
				}
			end,
		},
		{
			name = "excess_bogenhafen_chests",
			func = function ()
				return {
					mark_checked = false,
				}
			end,
		},
		{
			name = "add_missing_base_cosmetics",
			func = function ()
				local catalogItemsLookup = server.GetCatalogItemsLookup()
				local titleInternalDataResult = server.GetTitleInternalData({
					PlayFabId = currentPlayerId,
					Keys = {
						"character_starting_gear",
					},
				})
				local userReadOnlyDataResult = server.GetUserReadOnlyData({
					PlayFabId = currentPlayerId,
					Keys = {
						"unlocked_cosmetics",
					},
				})
				local characterStartingGear = parse_data_value(titleInternalDataResult.Data, "character_starting_gear", TYPES_LOOKUP.JSON)
				local unlockedCosmetics = parse_data_value(userReadOnlyDataResult.Data, "unlocked_cosmetics", TYPES_LOOKUP.JSON)
				local newCosmetics = {}

				if not unlockedCosmetics then
					return {
						mark_checked = false,
					}
				end

				for career, careerData in pairs(characterStartingGear) do
					for slot, itemId in pairs(careerData) do
						local catalogItem = catalogItemsLookup[itemId]
						local itemType = catalogItem.CustomData.item_type

						if UNLOCKED_COSMETICS_LOOKUP[itemType] and not table.contains(unlockedCosmetics[itemType], itemId) then
							newCosmetics[#newCosmetics + 1] = itemId
							unlockedCosmetics[itemType][#unlockedCosmetics[itemType] + 1] = itemId
						end
					end
				end

				if #newCosmetics > 0 then
					server.UpdateUserReadOnlyData({
						PlayFabId = currentPlayerId,
						Data = {
							unlocked_cosmetics = JSON.stringify(unlockedCosmetics),
						},
					})
				end

				return {
					mark_checked = true,
					data = {
						new_cosmetics = newCosmetics,
					},
				}
			end,
		},
		{
			name = "add_missing_challenge_cosmetics",
			func = function ()
				local titleInternalDataResult = server.GetTitleInternalData({
					PlayFabId = currentPlayerId,
					Keys = {
						"achievement_reward_data",
					},
				})
				local userReadOnlyDataResult = server.GetUserReadOnlyData({
					PlayFabId = currentPlayerId,
					Keys = {
						"unlocked_cosmetics",
						"claimed_achievements",
					},
				})
				local achievementRewardData = parse_data_value(titleInternalDataResult.Data, "achievement_reward_data", TYPES_LOOKUP.JSON)
				local unlockedCosmetics = parse_data_value(userReadOnlyDataResult.Data, "unlocked_cosmetics", TYPES_LOOKUP.JSON)
				local claimedAchievementsString = parse_data_value(userReadOnlyDataResult.Data, "claimed_achievements", TYPES_LOOKUP.STRING)
				local newCosmetics = {}

				if not unlockedCosmetics then
					return {
						mark_checked = false,
					}
				end

				if not claimedAchievementsString then
					return {
						mark_checked = true,
					}
				end

				local claimedAchievements = string.split_deprecated(claimedAchievementsString, ",")

				for i = 1, #claimedAchievements do
					local claimed_id = claimedAchievements[i]
					local rewards = achievementRewardData[claimed_id]

					if rewards then
						for j = 1, #rewards do
							local reward = rewards[j]
							local rewardType = reward.reward_type
							local itemName = reward.item_name

							if UNLOCKED_COSMETICS_LOOKUP[rewardType] and not table.contains(unlockedCosmetics[rewardType], itemName) then
								newCosmetics[#newCosmetics + 1] = itemName
								unlockedCosmetics[rewardType][#unlockedCosmetics[rewardType] + 1] = itemName
							end
						end
					end
				end

				if #newCosmetics > 0 then
					server.UpdateUserReadOnlyData({
						PlayFabId = currentPlayerId,
						Data = {
							unlocked_cosmetics = JSON.stringify(unlockedCosmetics),
						},
					})
				end

				return {
					mark_checked = true,
					data = {
						new_cosmetics = newCosmetics,
					},
				}
			end,
		},
		{
			name = "add_missing_weapon_pose_cosmetics",
			func = function ()
				local catalogItemsLookup = server.GetCatalogItemsLookup()
				local titleInternalDataResult = server.GetTitleInternalData({
					PlayFabId = currentPlayerId,
					Keys = {
						"character_starting_gear",
					},
				})
				local userReadOnlyDataResult = server.GetUserReadOnlyData({
					PlayFabId = currentPlayerId,
					Keys = {
						"unlocked_weapon_poses",
					},
				})
				local characterStartingGear = parse_data_value(titleInternalDataResult.Data, "character_starting_gear", TYPES_LOOKUP.JSON)
				local unlockedWeaponPoses = parse_data_value(userReadOnlyDataResult.Data, "unlocked_weapon_poses", TYPES_LOOKUP.JSON) or {}
				local newWeaponPoses = {}

				if not unlockedWeaponPoses then
					return {
						mark_checked = false,
					}
				end

				for career, careerData in pairs(characterStartingGear) do
					for slot, itemId in pairs(careerData) do
						local catalogItem = catalogItemsLookup[itemId]
						local customData = catalogItem.CustomData
						local itemType = customData.item_type

						if slot == "slot_pose" then
							local parent_name = customData.parent
							local pose_name = customData.name

							if not table.contains(unlockedWeaponPoses, pose_name) then
								newWeaponPoses[#newWeaponPoses + 1] = itemId
								unlockedWeaponPoses[#unlockedWeaponPoses + 1] = pose_name
							end
						end
					end
				end

				if #newWeaponPoses > 0 then
					server.UpdateUserReadOnlyData({
						PlayFabId = currentPlayerId,
						Data = {
							unlocked_weapon_poses = JSON.stringify(unlockedWeaponPoses),
						},
					})
				end

				return {
					mark_checked = true,
					data = {
						new_weapon_poses = newWeaponPoses,
					},
				}
			end,
		},
		{
			name = "add_missing_console_dlc_rewards",
			func = function ()
				local catalogItemsLookup = server.GetCatalogItemsLookup()
				local userReadOnlyDataResult = server.GetUserReadOnlyData({
					PlayFabId = currentPlayerId,
					Keys = {
						"unlocked_cosmetics",
						"claimed_console_dlc_rewards",
					},
				})
				local unlockedCosmetics = parse_data_value(userReadOnlyDataResult.Data, "unlocked_cosmetics", TYPES_LOOKUP.JSON)
				local claimedConsoleDlcRewards = parse_data_value(userReadOnlyDataResult.Data, "claimed_console_dlc_rewards", TYPES_LOOKUP.JSON)
				local newCosmetics = {}

				if not unlockedCosmetics then
					return {
						mark_checked = false,
					}
				end

				if not claimedConsoleDlcRewards then
					return {
						mark_checked = true,
					}
				end

				for dlc, rewards in pairs(claimedConsoleDlcRewards) do
					for i = 1, #rewards do
						local reward = rewards[i]
						local catalogItem = catalogItemsLookup[reward]

						if catalogItem then
							local itemType = catalogItem.CustomData.item_type

							if UNLOCKED_COSMETICS_LOOKUP[itemType] and not table.contains(unlockedCosmetics[itemType], reward) then
								newCosmetics[#newCosmetics + 1] = reward
								unlockedCosmetics[itemType][#unlockedCosmetics[itemType] + 1] = reward
							end
						end
					end
				end

				if #newCosmetics > 0 then
					server.UpdateUserReadOnlyData({
						PlayFabId = currentPlayerId,
						Data = {
							unlocked_cosmetics = JSON.stringify(unlockedCosmetics),
						},
					})
				end

				return {
					mark_checked = true,
					data = {
						new_cosmetics = newCosmetics,
					},
				}
			end,
			compensate_missing_cosmetics = function ()
				local userInventoryResponse = server.GetUserInventory({
					PlayFabId = currentPlayerId,
				})
				local currentAmountShillings = userInventoryResponse.VirtualCurrency.SM
				local titleInternalDataResult = server.GetTitleInternalData({
					PlayFabId = currentPlayerId,
					Keys = {
						"dlc_data",
						"achievement_reward_data",
					},
				})
				local titleInternalData = titleInternalDataResult.Data
				local dlcData = parse_data_value(titleInternalData, "dlc_data", TYPES_LOOKUP.JSON)
				local achievementRewardData = parse_data_value(titleInternalData, "achievement_reward_data", TYPES_LOOKUP.JSON)
				local lookup = {
					completed_daily_quests = string.format("stats_bucket_%d", hash_to_bucket("completed_daily_quests")),
					completed_weekly_quests = string.format("stats_bucket_%d", hash_to_bucket("completed_weekly_quests")),
				}
				local keys = {
					"active_dlcs",
					"claimed_achievements",
					"unlocked_cosmetics",
					"unlocked_weapon_skins",
					"unlocked_weapon_poses",
				}

				for k, v in pairs(lookup) do
					keys[#keys + 1] = v
				end

				local userReadOnlyDataResult = server.GetUserReadOnlyData({
					PlayFabId = currentPlayerId,
					Keys = keys,
				})
				local userReadOnlyData = userReadOnlyDataResult.Data
				local unlockedCosmetics = parse_data_value(userReadOnlyData, "unlocked_cosmetics", TYPES_LOOKUP.JSON)
				local unlockedWeaponSkins = parse_data_value(userReadOnlyData, "unlocked_weapon_skins", TYPES_LOOKUP.JSON)
				local unlockedWeaponPoses = parse_data_value(userReadOnlyData, "unlocked_weapon_poses", TYPES_LOOKUP.JSON)
				local activeDlcs = parse_data_value(userReadOnlyData, "active_dlcs", TYPES_LOOKUP.JSON)
				local claimedAchievementsString = parse_data_value(userReadOnlyData, "claimed_achievements", TYPES_LOOKUP.STRING)

				if not unlockedCosmetics or not unlockedWeaponSkins or not unlockedWeaponPoses or not activeDlcs or not claimedAchievementsString then
					return {
						mark_checked = false,
					}
				end

				local numTotalShillingsGained = 0
				local bucketData = {}

				for _, bucket_key in pairs(lookup) do
					if not bucketData[bucket_key] then
						bucketData[bucket_key] = parse_data_value(userReadOnlyData, bucket_key, TYPES_LOOKUP.JSON)
					end
				end

				local bucket = bucketData[lookup.completed_daily_quests]
				local numDailyQuestsCompleted = bucket and bucket.completed_daily_quests or 0

				bucket = bucketData[lookup.completed_weekly_quests]

				local numWeeklyQuestsCompleted = bucket and bucket.completed_weekly_quests or 0

				numTotalShillingsGained = numTotalShillingsGained + numDailyQuestsCompleted * 5
				numTotalShillingsGained = numTotalShillingsGained + numWeeklyQuestsCompleted * 50

				if claimedAchievementsString then
					local claimedAchievements = string.split_deprecated(claimedAchievementsString, ",")

					for i = 1, #claimedAchievements do
						local achievementId = claimedAchievements[i]
						local data = achievementRewardData[achievementId]

						if data then
							for j = 1, #data do
								local reward = data[j]

								if reward.reward_type == "currency" then
									numTotalShillingsGained = numTotalShillingsGained + reward.amount
								end
							end
						end
					end
				end

				local platformDlcData = dlcData[platform]

				for i = 1, #activeDlcs do
					local dlc = activeDlcs[i]
					local platformDlc = platformDlcData[dlc]
					local itemGrants = platformDlc and platformDlc.item_grants

					if itemGrants then
						for j = 1, #itemGrants do
							local itemGrant = itemGrants[j]

							if itemGrant.ItemType == "currency" then
								numTotalShillingsGained = numTotalShillingsGained + ItemMasterList[itemGrant.ItemId].bundle.BundledVirtualCurrencies.SM
							end
						end
					end
				end

				local costForInventory = 0
				local storeItems = server.GetStoreItems({
					StoreId = "Store",
				}).Store

				for _, slot_data in pairs(unlockedCosmetics) do
					for i = 1, #slot_data do
						local _, storeItem = table.find_by_key(storeItems, "ItemId", slot_data[i])

						if storeItem then
							costForInventory = costForInventory + storeItem.VirtualCurrencyPrices.SM
						end
					end
				end

				for i = 1, #unlockedWeaponSkins do
					local _, storeItem = table.find_by_key(storeItems, "ItemId", unlockedWeaponSkins[i])

					if storeItem then
						costForInventory = costForInventory - storeItem.VirtualCurrencyPrices.SM
					end
				end

				for i = 1, #unlockedWeaponPoses do
					local item_name = unlockedWeaponPoses[i]
					local _, storeItem = table.find_by_key(storeItems, "ItemId", item_name)

					if storeItem then
						costForInventory = costForInventory - storeItem.VirtualCurrencyPrices.SM
					end
				end

				local diff = numTotalShillingsGained - (currentAmountShillings + costForInventory)

				if diff > 0 then
					server.AddUserVirtualCurrency({
						VirtualCurrency = "SM",
						PlayFabId = currentPlayerId,
						Amount = diff + 2000,
					})
				end

				return {
					mark_checked = true,
				}
			end,
		},
		{
			name = "mainProgressionMigration2",
			func = function ()
				local inventoryItems = get_inventory_items()
				local catalogItemsLookup = server.GetCatalogItemsLookup()
				local experienceKeys, poolKeys = getExperienceKeys()
				local userReadOnlyData = server.GetUserReadOnlyData({
					PlayFabId = currentPlayerId,
					Keys = table.append(table.append({
						"chest_inventory",
						"reward_hero_level",
					}, experienceKeys), poolKeys),
				})
				local chestInventory = parseUserData(userReadOnlyData.Data, "chest_inventory", TYPES_LOOKUP.JSON)
				local rewardHeroLevel = parseUserData(userReadOnlyData.Data, "reward_hero_level", TYPES_LOOKUP.NUMBER)
				local readOnlyDataChanged = false

				if not rewardHeroLevel then
					local heroKeys, poolKeys = getExperienceKeys()
					local userDataKeys = table.append(table.shallow_copy(heroKeys), poolKeys)
					local titleInternalDataResult = server.GetTitleInternalData({
						Keys = {
							"experience_levels",
						},
					})
					local experienceLevels = parseTitleData(titleInternalDataResult.Data, "experience_levels", TYPES_LOOKUP.JSON)
					local heroData = {}

					for i = 1, #heroKeys do
						local herokey = heroKeys[i]
						local poolKey = poolKeys[i]

						heroData[herokey] = parseUserData(userReadOnlyData.Data, herokey, TYPES_LOOKUP.NUMBER)
						heroData[poolKey] = parseUserData(userReadOnlyData.Data, poolKey, TYPES_LOOKUP.NUMBER)
					end

					rewardHeroLevel = calculateRewardLevel(heroData, experienceLevels, heroKeys, poolKeys)
					readOnlyDataChanged = true
				end

				if not chestInventory then
					chestInventory = {
						level_chest_lesser = {
							level_1 = 0,
						},
					}
					readOnlyDataChanged = true
				end

				local chests = {}

				for i = 1, #inventoryItems do
					local item = inventoryItems[i]
					local catalogItem = catalogItemsLookup[item.ItemId]

					if catalogItem.CustomData.slot_type == "loot_chest" then
						chests[#chests + 1] = item
					end
				end

				if #chests < 1 or rewardHeroLevel == LEVEL_USED_FOR_POOL_LEVELS then
					if readOnlyDataChanged then
						server.UpdateUserReadOnlyData({
							PlayFabId = currentPlayerId,
							Data = {
								reward_hero_level = rewardHeroLevel,
								chest_inventory = JSON.stringify(chestInventory),
							},
						})
					end

					return {
						mark_checked = true,
						num_requests = 5,
						data = {
							new_user_read_only_data = {
								chest_inventory = chestInventory,
								reward_hero_level = rewardHeroLevel,
							},
						},
					}
				end

				local rewardLevelKey = "level_" .. rewardHeroLevel
				local bestLevelKey = "level_" .. LEVEL_USED_FOR_POOL_LEVELS

				for i = 1, #chests do
					local chest = chests[i]
					local data = chestInventory[chest.ItemId]

					if data then
						if data[bestLevelKey] then
							local value = (data[rewardLevelKey] or 0) + data[bestLevelKey]

							data[bestLevelKey] = 0
							data[rewardLevelKey] = value
							readOnlyDataChanged = true
						end
					else
						chestInventory[chest.ItemId] = {
							[rewardLevelKey] = chest.RemainingUses,
						}
						readOnlyDataChanged = true
					end
				end

				if readOnlyDataChanged then
					server.UpdateUserReadOnlyData({
						PlayFabId = currentPlayerId,
						Data = {
							chest_inventory = JSON.stringify(chestInventory),
							reward_hero_level = rewardHeroLevel,
						},
					})
				end

				return {
					mark_checked = true,
					num_requests = 5,
					data = {
						new_user_read_only_data = {
							chest_inventory = chestInventory,
							reward_hero_level = rewardHeroLevel,
						},
					},
				}
			end,
		},
		{
			name = "grantWeaveSkins2",
			func = function ()
				local inventory = get_inventory_items()
				local catalogLookup = server.GetCatalogItemsLookup()
				local magicWeapons = {}

				for i = 1, #inventory do
					local inventoryItem = inventory[i]
					local catalogItem = catalogLookup[inventoryItem.ItemId]

					if catalogItem.CustomData.rarity == "magic" and catalogItem.CustomData.item_type ~= "weapon_skin" then
						magicWeapons[#magicWeapons + 1] = inventoryItem
					end
				end

				if #magicWeapons == 0 then
					return {
						mark_checked = true,
						num_requests = 2,
					}
				end

				local userReadDataResult = server.GetUserReadOnlyData({
					PlayFabId = currentPlayerId,
					Keys = {
						"unlocked_weapon_skins",
					},
				})
				local unlockedWeaponSkins = parseUserData(userReadDataResult.Data, "unlocked_weapon_skins", TYPES_LOOKUP.JSON)

				if not unlockedWeaponSkins then
					return {
						mark_checked = false,
						num_requests = 3,
					}
				end

				local titleInternalDataResult = server.GetTitleInternalData({
					Keys = {
						"weapon_skin_data",
					},
				})
				local weaponSkinData = parseTitleData(titleInternalDataResult.Data, "weapon_skin_data", TYPES_LOOKUP.JSON)
				local magicWeaponSkinNames = {}

				for i = 1, #magicWeapons do
					local magicWeapon = magicWeapons[i]
					local magicCatalogItem = catalogLookup[magicWeapon.ItemId]
					local baseCatalogItem = catalogLookup[magicCatalogItem.CustomData.required_unlock_item]
					local skinCombinationTable = baseCatalogItem.CustomData.skin_combination_table

					if skinCombinationTable then
						local magicWeaponSkins = weaponSkinData.skin_combinations[skinCombinationTable].magic

						for j = 1, #magicWeaponSkins do
							magicWeaponSkinNames[#magicWeaponSkinNames + 1] = magicWeaponSkins[j]
						end
					end
				end

				local newWeaponSkins = {}

				for i = 1, #magicWeaponSkinNames do
					local skin = magicWeaponSkinNames[i]

					if not table.contains(unlockedWeaponSkins, skin) then
						unlockedWeaponSkins[#unlockedWeaponSkins + 1] = skin
						newWeaponSkins[#newWeaponSkins + 1] = skin
					end
				end

				if #newWeaponSkins > 0 then
					server.UpdateUserReadOnlyData({
						PlayFabId = currentPlayerId,
						Data = {
							unlocked_weapon_skins = JSON.stringify(unlockedWeaponSkins),
						},
					})
				end

				return {
					mark_checked = true,
					num_requests = 4,
					data = {
						new_weapon_skins = newWeaponSkins,
					},
				}
			end,
		},
		{
			name = "trollhammerTorpedoTraits5",
			func = function ()
				local inventoryItems = get_inventory_items()
				local torpedos = {}

				for i = 1, #inventoryItems do
					local item = inventoryItems[i]

					if item.ItemId == "dr_deus_01" and item.CustomData and item.CustomData.traits ~= nil then
						torpedos[#torpedos + 1] = item
					end
				end

				if #torpedos < 1 then
					return {
						mark_checked = true,
						num_requests = 1,
					}
				end

				local titleData = server.GetTitleInternalData({
					Keys = {
						"trait_tables",
					},
				})
				local traitTables = parseTitleData(titleData.Data, "trait_tables", TYPES_LOOKUP.JSON)
				local torpedoTraits = traitTables.trollhammer_torpedo
				local numRequests = 2
				local modifiedItems = {}

				for i = 1, #torpedos do
					local item = torpedos[i]
					local existingTraits = JSON.parse(item.CustomData.traits)
					local changed = false
					local newTraits = {}

					for j = 1, #existingTraits do
						local trait = existingTraits[j]

						if table.contains(torpedoTraits, trait) then
							newTraits[#newTraits + 1] = trait
						else
							newTraits[#newTraits + 1] = table.random(torpedoTraits)
							changed = true
						end
					end

					if changed then
						item.CustomData.traits = JSON.stringify(newTraits)

						server.UpdateUserInventoryItemCustomData({
							ItemInstanceId = item.ItemInstanceId,
							PlayFabId = currentPlayerId,
							Data = item.CustomData,
						})

						modifiedItems[#modifiedItems + 1] = item
						numRequests = numRequests + 1
					end
				end

				return {
					mark_checked = true,
					num_requests = numRequests,
					data = {
						modified_items = modifiedItems,
					},
				}
			end,
		},
	},
	steam = {},
	psn = {
		{
			name = "disable_bardin_handgun_skins",
			func = function ()
				local brokenSkins = {
					dw_handgun_skin_02_runed_04 = true,
					dw_handgun_skin_05_runed_01 = true,
					dw_handgun_skin_05_runed_02 = true,
				}
				local updatedItems = {}
				local inventory = get_inventory_items()

				for i = 1, #inventory do
					local item = inventory[i]
					local customData = item.CustomData
					local skin = customData and customData.skin

					if skin and brokenSkins[skin] then
						item.CustomData.skin = nil
						updatedItems[#updatedItems + 1] = item

						server.UpdateUserInventoryItemCustomData({
							ItemInstanceId = item.ItemInstanceId,
							PlayFabId = currentPlayerId,
							KeysToRemove = {
								"skin",
							},
						})
					end
				end

				if #updatedItems > 0 then
					return {
						mark_checked = false,
						num_requests = 0,
						data = {
							modified_items = updatedItems,
						},
					}
				end

				return {
					mark_checked = false,
					num_requests = 0,
				}
			end,
		},
	},
	xboxlive = {},
}

handlers.handleFixDataIds = function (args)
	local existingFixDataIds = getFixIds()
	local newFixDataIds = {}
	local fixDataIdsSet = table.set(existingFixDataIds)
	local returnData = {
		done = true,
		data = {},
	}

	for _, handler in ipairs(FixDataHandlers.all) do
		local name = handler.name

		if not fixDataIdsSet[name] then
			local result = handler.func()

			if result.mark_checked then
				newFixDataIds[#newFixDataIds + 1] = name
				fixDataIdsSet[name] = true
			end

			if result.data then
				for k, v in pairs(result.data) do
					local tbl = returnData.data[k] or {}

					if is_array(v) then
						table.append(tbl, v)
					else
						table.merge(tbl, v)
					end

					returnData.data[k] = tbl
				end
			end
		end
	end

	for _, handler in ipairs(FixDataHandlers[platform]) do
		local name = handler.name

		if not fixDataIdsSet[name] then
			local result = handler.func()

			if result.mark_checked then
				newFixDataIds[#newFixDataIds + 1] = name
				fixDataIdsSet[name] = true
			end

			if result.data then
				for k, v in pairs(result.data) do
					if is_array(v) then
						returnData.data[k] = table.append(returnData.data[k] or {}, v)
					else
						returnData.data[k] = table.merge(returnData.data[k] or {}, v)
					end
				end
			end
		end
	end

	updateFixDataIds(newFixDataIds, existingFixDataIds)

	return returnData
end

function fixCareerDataWeaves(args, owned_dlcs)
	local careers_data = args.broken_slots
	local catalogLookup = server.GetCatalogItemsLookup()
	local title_data_response = server.GetTitleInternalData({
		PlayFabId = currentPlayerId,
		Keys = {
			"weaves_player_setup",
			"weapon_skin_data",
		},
	})
	local weaves_player_setup = title_data_response.Data.weaves_player_setup
	local character_starting_gear = weaves_player_setup.loadouts
	local weaponSkinData = parseTitleData(title_data_response.Data, "weapon_skin_data", TYPES_LOOKUP.JSON)
	local new_careers_data = {}
	local new_character_starting_data = {}

	for career_name, _ in pairs(careers_data) do
		new_careers_data["weaves_loadout_" .. career_name] = careers_data[career_name]
		new_character_starting_data["weaves_loadout_" .. career_name] = character_starting_gear[career_name]
	end

	local keys = {
		"unlocked_cosmetics",
		"unlocked_weapon_skins",
	}

	table.append(keys, table.keys(new_careers_data))

	local user_read_only_response = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = keys,
	})
	local unlockedWeaponSkins = parseUserData(user_read_only_response.Data, "unlocked_weapon_skins", TYPES_LOOKUP.JSON)
	local fixed_gear = {}

	for key, _ in pairs(user_read_only_response.Data) do
		if new_careers_data[key] then
			fixed_gear[key] = JSON.parse(user_read_only_response.Data[key].Value)
		end
	end

	local inventory_items = {}
	local newWeaponSkins = {}

	for i = 1, #weaves_player_setup.inventory_items do
		local item_data = weaves_player_setup.inventory_items[i]
		local required_dlcs = item_data.required_dlcs or {}
		local owns_required_dlcs = table.every(required_dlcs, function (key, value)
			return table.contains(owned_dlcs, value)
		end)

		if owns_required_dlcs then
			inventory_items[#inventory_items + 1] = item_data

			local baseItem = catalogLookup[catalogLookup[item_data.item_id].CustomData.required_unlock_item]
			local skinCombinationTable = baseItem.CustomData.skin_combination_table
			local magicWeaponSkinNames = weaponSkinData.skin_combinations[skinCombinationTable].magic

			for j = 1, #magicWeaponSkinNames do
				local skin = magicWeaponSkinNames[j]

				if not table.contains(unlockedWeaponSkins, skin) then
					newWeaponSkins[#newWeaponSkins + 1] = skin
					unlockedWeaponSkins[#unlockedWeaponSkins + 1] = skin
				end
			end
		end
	end

	local num_items_granted = giveInventoryItems(inventory_items)
	local unlocked_cosmetics = parse_data_value(user_read_only_response.Data, "unlocked_cosmetics", TYPES_LOOKUP.JSON) or {
		hat = {},
		frame = {},
		skin = {},
	}
	local unlocked_weapon_poses = parse_data_value(user_read_only_response.Data, "unlocked_weapon_poses", TYPES_LOOKUP.JSON) or {}

	fixBrokenSlots(new_careers_data, new_character_starting_data, "magic", fixed_gear, currentPlayerId, unlocked_cosmetics, unlocked_weapon_poses)

	for career_name, data in pairs(fixed_gear) do
		fixed_gear[career_name] = JSON.stringify(fixed_gear[career_name])
	end

	if #newWeaponSkins > 0 then
		fixed_gear.unlocked_weapon_skins = JSON.stringify(unlockedWeaponSkins)
	end

	server.UpdateUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Data = fixed_gear,
	})

	return {
		character_starting_gear = fixed_gear,
		num_items_granted = num_items_granted,
	}
end

function fixBrokenSlots(careers_data, characters_starting_gear, wanted_rarity, fixed_gear, player_id, unlocked_cosmetics, unlocked_weapon_poses)
	player_id = player_id or currentPlayerId

	local inventory_items = get_inventory_items(player_id)
	local default_slots = {
		slot_melee = true,
		slot_necklace = true,
		slot_pose = true,
		slot_ranged = true,
		slot_ring = true,
		slot_trinket_1 = true,
	}
	local cosmetic_slots = {
		slot_frame = "frame",
		slot_hat = "hat",
		slot_skin = "skin",
	}
	local catalogItems = server.GetCatalogItemsLookup()

	if wanted_rarity ~= "magic" then
		for career_name, data in pairs(careers_data) do
			local fixed_career_gear = fixed_gear[career_name]

			for i, _ in pairs(data) do
				local fixed_loadout_gear = {}
				local broken_item_slots_keys = table.keys(data[i])
				local career_starting_gear = characters_starting_gear[career_name]

				for _, item_slot_name in pairs(broken_item_slots_keys) do
					local item_name = career_starting_gear[item_slot_name]

					if item_name then
						local cosmetic_type = cosmetic_slots[item_slot_name]

						if cosmetic_type then
							if table.contains(unlocked_cosmetics[cosmetic_type], item_name) then
								fixed_loadout_gear[item_slot_name] = item_name
							end
						elseif item_slot_name == "slot_pose" then
							local item = catalogItems[item_name]
							local parent_name = item.CustomData.parent
							local pose_name = item.CustomData.name

							if table.contains(unlocked_weapon_poses, pose_name) then
								fixed_loadout_gear[item_slot_name] = pose_name
							end
						else
							for _, item in pairs(inventory_items) do
								local custom_item_data = item.CustomData
								local rarity = custom_item_data and custom_item_data.rarity

								if item.ItemId == item_name then
									if default_slots[item_slot_name] then
										if rarity == wanted_rarity then
											fixed_loadout_gear[item_slot_name] = item.ItemInstanceId

											break
										end
									else
										fixed_loadout_gear[item_slot_name] = item.ItemInstanceId

										break
									end
								end
							end
						end
					end
				end

				fixed_career_gear[tonumber(i)] = fixed_loadout_gear
			end
		end
	else
		for career_name, data in pairs(careers_data) do
			local broken_item_slots_keys = table.keys(careers_data[career_name])
			local career_starting_gear = characters_starting_gear[career_name]

			for _, item_slot_name in pairs(broken_item_slots_keys) do
				local item_name = career_starting_gear[item_slot_name]

				if item_name then
					local cosmetic_type = cosmetic_slots[item_slot_name]

					if cosmetic_type then
						if table.contains(unlocked_cosmetics[cosmetic_type], item_name) then
							fixed_gear[career_name][item_slot_name] = item_name
						end
					elseif item_slot_name == "slot_pose" then
						local item = catalogItems[item_name]
						local parent_name = item.CustomData.parent
						local pose_name = item.CustomData.name

						if table.contains(unlocked_weapon_poses, pose_name) then
							fixed_gear[career_name][item_slot_name] = pose_name
						end
					else
						for _, item in pairs(inventory_items) do
							local custom_item_data = item.CustomData
							local rarity = custom_item_data and custom_item_data.rarity

							if item.ItemId == item_name then
								if default_slots[item_slot_name] then
									if rarity == wanted_rarity then
										fixed_gear[career_name][item_slot_name] = item.ItemInstanceId

										break
									end
								else
									fixed_gear[career_name][item_slot_name] = item.ItemInstanceId

									break
								end
							end
						end
					end
				end
			end
		end
	end
end

handlers.migrateCharacters = function (args, context)
	local existing_characters_response = server.GetAllUsersCharacters({
		PlayFabId = currentPlayerId,
	})
	local existing_characters = existing_characters_response.Characters

	if #existing_characters < 1 then
		local response = server.GetUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Keys = {
				"characters_data",
			},
		})
		local characters_data = response.Data.characters_data and response.Data.characters_data.Value

		write_player_event(currentPlayerId, EVENT_NAMES.MIGRATE_CHARACTERS, {
			num_characters_migrated = 0,
			success = true,
			characters_data = characters_data,
		})

		return {
			num_characters_migrated = 0,
			success = true,
			characters_data = characters_data,
		}
	end

	local title_data_response = server.GetTitleInternalData({
		Keys = {
			"character_starting_data",
		},
	})
	local character_starting_data = title_data_response.Data.character_starting_data

	for character_name, character in pairs(character_starting_data) do
		local careers = character.careers
		local careers_to_remove = {}

		for career, data in pairs(careers) do
			local career_exists = false

			for _, data in pairs(existing_characters) do
				if data.CharacterType == career then
					career_exists = true
				end
			end

			if not career_exists then
				careers_to_remove[career] = true
			end
		end

		for key, _ in pairs(careers_to_remove) do
			careers[key] = nil
		end
	end

	for _, existing_character in pairs(existing_characters) do
		local character_read_only_data_response = server.GetCharacterReadOnlyData({
			PlayFabId = currentPlayerId,
			CharacterId = existing_character.CharacterId,
		})
		local character_read_only_data = character_read_only_data_response.Data

		for start_character_name, start_character in pairs(character_starting_data) do
			local careers = start_character.careers
			local correct_character = false

			for career_name, career in pairs(careers) do
				if career_name == existing_character.CharacterType then
					correct_character = true

					break
				end
			end

			if correct_character then
				local career = start_character.careers[existing_character.CharacterType]

				for key, data in pairs(character_read_only_data) do
					career[key] = data.Value
				end
			end
		end
	end

	local attributes = {
		"career",
	}
	local keys = {}

	for _, attribute in pairs(attributes) do
		for character_name, data in pairs(character_starting_data) do
			keys[#keys + 1] = character_name .. "_" .. attribute
		end
	end

	local player_read_only_data_response = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = keys,
	})
	local player_read_only_data = player_read_only_data_response.Data

	if table.size(player_read_only_data) > 0 then
		for character_name, character_data in pairs(character_starting_data) do
			for _, attribute in pairs(attributes) do
				character_starting_data[character_name][attribute] = tonumber(player_read_only_data[character_name .. "_" .. attribute].Value)
			end
		end
	end

	local character_starting_data_string = JSON.stringify(character_starting_data)

	server.UpdateUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Data = {
			characters_data = character_starting_data_string,
		},
	})

	local num_characters_migrated = table.size(existing_characters)

	write_player_event(currentPlayerId, EVENT_NAMES.MIGRATE_CHARACTERS, {
		success = true,
		num_characters_migrated = num_characters_migrated,
		characters_data = character_starting_data_string,
	})

	return {
		success = true,
		num_characters_migrated = num_characters_migrated,
		characters_data = character_starting_data_string,
	}
end

handlers.deletePlayfabCharacters = function (args, context)
	local existing_characters_response = server.GetAllUsersCharacters({
		PlayFabId = currentPlayerId,
	})
	local existing_characters = existing_characters_response.Characters

	for _, existing_character in pairs(existing_characters) do
		server.DeleteCharacterFromUser({
			SaveCharacterInventory = false,
			PlayFabId = currentPlayerId,
			CharacterId = existing_character.CharacterId,
		})
	end
end

function addDlcCareer(game_mode, careers_to_add, user_data_response, title_data_response)
	local characterStartingGearKey, charactersDataKey

	if game_mode == "weaves" then
		local data = {}
		local weave_career_progress = JSON.parse(user_data_response.Data.weaves_career_progress.Value)
		local weaves_player_setup = title_data_response.Data.weaves_player_setup
		local current_magic_level = weave_career_progress[table.keys(weave_career_progress)[1]].magic_level

		for _, career_data in pairs(careers_to_add) do
			local name = career_data.name

			weave_career_progress[name] = weaves_player_setup.career_progress[name]
			weave_career_progress[name].magic_level = current_magic_level
			data["weaves_loadout_" .. name] = JSON.stringify(weaves_player_setup.loadouts[name])
		end

		data.weaves_career_progress = JSON.stringify(weave_career_progress)

		return data
	elseif game_mode == "versus" then
		characterStartingGearKey = "vs_character_starting_gear"
		charactersDataKey = "vs_characters_data"
	else
		characterStartingGearKey = "character_starting_gear"
		charactersDataKey = "characters_data"
		game_mode = "adventure"
	end

	local character_starting_gear = title_data_response.Data[characterStartingGearKey]

	if not user_data_response.Data[charactersDataKey] then
		return {}
	end

	local characters_data = JSON.parse(user_data_response.Data[charactersDataKey].Value)

	for _, career_data in pairs(careers_to_add) do
		local profile = career_data.profile
		local name = career_data.name
		local starting_data = career_data.starting_data[game_mode]

		characters_data[profile].careers[name] = {
			starting_data,
		}

		table.merge(characters_data[profile].careers[name][1], character_starting_gear[name])
	end

	local data = {}

	data[charactersDataKey] = JSON.stringify(characters_data)

	return data
end

handlers.verifyCareerLoadouts = function (args, context)
	local user_data_keys = {
		"characters_data",
		"vs_characters_data",
	}
	local user_data_request = {
		PlayFabId = currentPlayerId,
		Keys = user_data_keys,
	}
	local user_data_response = server.GetUserReadOnlyData(user_data_request)
	local characters_data = JSON.parse(user_data_response.Data.characters_data.Value)
	local vs_characters_data = user_data_response.Data.vs_characters_data and JSON.parse(user_data_response.Data.vs_characters_data.Value)
	local update_user_data = {}
	local loadouts_added

	for profile_name, data in pairs(characters_data) do
		local careers = data.careers
		local loadouts = data.loadouts or {}

		for i = 1, table.size(careers) do
			loadouts[i] = loadouts[i] or 1
		end

		if not data.loadouts then
			loadouts_added = true
		end

		data.loadouts = loadouts

		for career_name, career_data in pairs(careers) do
			if #career_data == 0 then
				local loadout_data = table.clone(career_data)

				table.clear(career_data)

				career_data[#career_data + 1] = loadout_data
				loadouts_added = true
			end
		end
	end

	if loadouts_added then
		update_user_data.characters_data = JSON.stringify(characters_data)
		loadouts_added = nil
	end

	if vs_characters_data then
		for profile_name, data in pairs(vs_characters_data) do
			local careers = data.careers
			local loadouts = data.loadouts or {}

			for i = 1, table.size(careers) do
				loadouts[i] = loadouts[i] or 1
			end

			data.loadouts = loadouts

			for career_name, career_data in pairs(careers) do
				if #career_data == 0 then
					local loadout_data = table.clone(career_data)

					table.clear(career_data)

					career_data[#career_data + 1] = loadout_data
					loadouts_added = true
				end
			end
		end

		if loadouts_added then
			update_user_data.vs_characters_data = JSON.stringify(vs_characters_data)
			loadouts_added = nil
		end
	end

	if table.size(update_user_data) > 0 then
		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = update_user_data,
		})
	end

	return update_user_data
end

handlers.verifyDlcCareers = function (args, context)
	local update_user_data = {}
	local title_data_keys = {
		"character_starting_data",
	}
	local title_data_response = server.GetTitleInternalData({
		Keys = title_data_keys,
	})
	local user_data_keys = {
		"characters_data",
	}
	local user_data_request = {
		PlayFabId = currentPlayerId,
		Keys = user_data_keys,
	}
	local user_data_response = server.GetUserReadOnlyData(user_data_request)
	local characters_data = JSON.parse(user_data_response.Data.characters_data.Value)
	local fixed_career = false
	local character_starting_data = title_data_response.Data.character_starting_data

	for profile_name, starting_profile_data in pairs(character_starting_data) do
		local profile_data = characters_data[profile_name]

		if profile_data then
			local careers_starting_data = starting_profile_data.careers
			local careers = profile_data.careers

			for career_name, career_data in pairs(careers) do
				local career_starting_data = careers_starting_data[career_name]

				if career_starting_data then
					for i = 1, #career_starting_data do
						local loadut_starting_data = career_starting_data[i]
						local career_loadout_data = career_data[i]

						for key, value in pairs(loadut_starting_data) do
							if not career_loadout_data[key] then
								career_loadout_data[key] = value

								print(string.format("[BROKEN CHARACTER DATA] Adding %q to %q in loadout %q", key, career_name, loadout_index))

								fixed_career = true
							end
						end
					end
				end
			end
		else
			printf("[verifyDlcCareers] WARNING: Missing saved profile %q", profile_name)
		end
	end

	if fixed_career then
		update_user_data.characters_data = JSON.stringify(characters_data)

		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = update_user_data,
		})
	end

	local title_data_keys = {
		"dlc_careers",
		"character_starting_gear",
		"vs_character_starting_gear",
		"weaves_player_setup",
	}
	local title_data_response = server.GetTitleInternalData({
		Keys = title_data_keys,
	})
	local dlc_careers = title_data_response.Data.dlc_careers
	local user_data_keys = {
		"owned_dlcs",
		"characters_data",
		"vs_characters_data",
		"weaves_career_progress",
	}
	local user_data_request = {
		PlayFabId = currentPlayerId,
		Keys = user_data_keys,
	}
	local user_data_response = server.GetUserReadOnlyData(user_data_request)
	local user_data = user_data_response.Data
	local owned_dlcs = parse_data_value(user_data, "owned_dlcs", TYPES_LOOKUP.JSON)
	local characters_data = parse_data_value(user_data, "characters_data", TYPES_LOOKUP.JSON)
	local versus_characters_data = parse_data_value(user_data, "vs_characters_data", TYPES_LOOKUP.JSON) or {}
	local weaves_career_progress = parse_data_value(user_data, "weaves_career_progress", TYPES_LOOKUP.JSON) or {}
	local careers_to_add = {}
	local versus_careers_to_add = {}
	local weaves_careers_to_add = {}

	for _, career_data in pairs(dlc_careers) do
		local owns_required_dlcs = true
		local required_dlcs = career_data.required_dlcs

		for _, required_dlc in ipairs(required_dlcs) do
			if not table.find(owned_dlcs, required_dlc) then
				owns_required_dlcs = false
			end
		end

		if owns_required_dlcs then
			local profile = career_data.profile
			local name = career_data.name
			local character = characters_data[profile]

			if not character.careers[name] then
				careers_to_add[#careers_to_add + 1] = career_data
			end

			if versus_characters_data[profile] and not versus_characters_data[profile].careers[name] then
				versus_careers_to_add[#versus_careers_to_add + 1] = career_data
			end

			if weaves_career_progress and not weaves_career_progress[name] then
				weaves_careers_to_add[#weaves_careers_to_add + 1] = career_data
			end
		end
	end

	if #careers_to_add > 0 then
		local data = addDlcCareer("adventure", careers_to_add, user_data_response, title_data_response)

		table.merge(update_user_data, data)
	end

	if #versus_careers_to_add > 0 then
		local data = addDlcCareer("versus", versus_careers_to_add, user_data_response, title_data_response)

		table.merge(update_user_data, data)
	end

	if #weaves_careers_to_add > 0 then
		local data = addDlcCareer("weaves", weaves_careers_to_add, user_data_response, title_data_response)

		table.merge(update_user_data, data)
	end

	local careers_added = #careers_to_add > 0 or #weaves_careers_to_add > 0 or #versus_careers_to_add > 0

	if careers_added then
		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = update_user_data,
		})
	end

	return {
		success = true,
		careers_added = careers_added or fixed_career,
		data = update_user_data,
	}
end

handlers.fixFaultyDefaultSkins = function (args)
	local request = {
		PlayFabId = currentPlayerId,
	}
	local inventory_result = server.GetUserInventory(request)
	local inventory_items = inventory_result.Inventory
	local modified_item_requests = {}

	for i = 1, #inventory_items do
		local item = inventory_items[i]

		if item.ItemId == "wh_crossbow_repeater" then
			local custom_data = item.CustomData

			if custom_data and custom_data.skin == "wh_crossbow_skin_01" then
				custom_data.skin = "wh_repeating_crossbow_skin_01"

				local request = {
					PlayFabId = currentPlayerId,
					ItemInstanceId = item.ItemInstanceId,
					Data = custom_data,
				}

				modified_item_requests[#modified_item_requests + 1] = request
			end
		end
	end

	local fixed_item_instance_ids = {}

	for i = 1, #modified_item_requests do
		local request = modified_item_requests[i]
		local result = server.UpdateUserInventoryItemCustomData(request)

		fixed_item_instance_ids[#fixed_item_instance_ids + 1] = request.ItemInstanceId
	end

	if #fixed_item_instance_ids > 0 then
		return {
			fixed_item_instance_ids = fixed_item_instance_ids,
		}
	end

	return {}
end

handlers.bestPowerLevels = function (args)
	local keys = {
		"best_melee_pl",
		"best_ranged_pl",
		"best_trinket_pl",
		"best_necklace_pl",
		"best_ring_pl",
	}
	local request = {
		PlayFabId = currentPlayerId,
		Keys = keys,
	}
	local user_data_result = server.GetUserInternalData(request)
	local data = user_data_result.Data
	local best_power_levels = {}

	for key, value in pairs(data) do
		best_power_levels[key] = tonumber(value.Value)
	end

	return {
		best_power_levels = best_power_levels,
	}
end

function cleanupWeaponSkins(inventory_items, catalog_items, catalog_items_lookup, skin_combinations, default_skins)
	local item_revokes = {}
	local item_grants = {}
	local rarities = {
		"bogenhafen",
		"default",
		"plentiful",
		"common",
		"rare",
		"exotic",
		"unique",
	}
	local skins = {}

	for key, _ in pairs(skin_combinations) do
		local combinations = skin_combinations[key]

		for rarity, _ in pairs(combinations) do
			local current_skins = combinations[rarity]

			for si = 1, #current_skins do
				local skin = current_skins[si]

				if skins[skin] then
					local lowest_rarity = skins[skin]

					if table.index_of(rarities, rarity) < table.index_of(rarities, lowest_rarity) then
						skins[skin] = rarity
					end
				else
					skins[skin] = rarity
				end
			end
		end
	end

	local weapon_skin_item_ids = {}

	for i = 1, #catalog_items do
		local catalog_item = catalog_items[i]
		local json_data = catalog_item.CustomData

		if json_data then
			local data = json_data

			if data.item_type == "weapon_skin" then
				weapon_skin_item_ids[catalog_item.ItemId] = data.matching_item_key
			end
		end
	end

	local unlocked_weapon_skins = {}
	local faulty_weapon_skins = {
		we_1h_spears_shield_01 = "we_1h_spears_shield_skin_01",
	}

	for i = 1, #inventory_items do
		local item = inventory_items[i]
		local custom_data = item.CustomData

		if custom_data and custom_data.skin then
			if custom_data.skin and skins[custom_data.skin] ~= nil then
				unlocked_weapon_skins[custom_data.skin] = true
			end

			if weapon_skin_item_ids[item.ItemId] ~= nil then
				item_revokes[#item_revokes + 1] = item
			elseif faulty_weapon_skins[custom_data.skin] then
				custom_data.skin = faulty_weapon_skins[custom_data.skin]
				item_grants[#item_grants + 1] = {
					PlayFabId = currentPlayerId,
					ItemId = item.ItemId,
					Data = custom_data,
				}
				item_revokes[#item_revokes + 1] = item
			end
		else
			local catalog_item = catalog_items_lookup[item.ItemId]

			if catalog_item then
				local catalog_item_custom_data = catalog_item.CustomData

				if catalog_item_custom_data then
					if catalog_item_custom_data.slot_type == "melee" or catalog_item_custom_data.slot_type == "ranged" then
						local default_skin = default_skins[item.ItemId]

						if default_skin then
							unlocked_weapon_skins[default_skin] = true
						end
					elseif catalog_item_custom_data.slot_type == "weapon_skin" then
						unlocked_weapon_skins[item.ItemId] = true
						item_revokes[#item_revokes + 1] = item
					end
				end
			end
		end
	end

	return {
		revoke = item_revokes,
		grant = item_grants,
		unlocked = unlocked_weapon_skins,
	}
end

function addUnlockedWeaponSkins(weapon_skins, unlocked_weapon_skins)
	if not unlocked_weapon_skins then
		local user_data_result = server.GetUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Keys = {
				"unlocked_weapon_skins",
			},
		})
		local unlocked_weapon_skins_string = "[]"

		if user_data_result and user_data_result.Data.unlocked_weapon_skins then
			unlocked_weapon_skins_string = user_data_result.Data.unlocked_weapon_skins.Value
		end

		unlocked_weapon_skins = table.set(JSON.parse(unlocked_weapon_skins_string))
	end

	local new_unlocked_weapon_skins = set_union(unlocked_weapon_skins, weapon_skins)
	local added_weapon_skins = set_difference(unlocked_weapon_skins, new_unlocked_weapon_skins)

	if table.size(added_weapon_skins) > 0 then
		local keys = table.keys(new_unlocked_weapon_skins)
		local data = JSON.stringify(keys)
		local request = {
			PlayFabId = currentPlayerId,
			Data = {
				unlocked_weapon_skins = data,
			},
		}

		server.UpdateUserReadOnlyData(request)
	end

	return added_weapon_skins
end

function addUnlockedWeaponPoses(weapon_poses, unlocked_weapon_poses)
	return nil
end

function itemForWeaponSkin(skin_name, weapon_skin_data, catalog_items)
	local found = false
	local combination, rarity
	local combinations = weapon_skin_data.skin_combinations

	for _combination, rarities in pairs(combinations) do
		if found then
			break
		end

		for _rarity, skin_names in pairs(rarities) do
			if found then
				break
			end

			for i = 1, #skin_names do
				local name = skin_names[i]

				if name == skin_name then
					found = true
					combination = _combination

					if _rarity == "bogenhafen" then
						rarity = "unique"

						break
					end

					rarity = _rarity

					break
				end
			end
		end
	end

	local item

	if found then
		local matching_item_key

		for i = 1, #catalog_items do
			local catalog_item = catalog_items[i]
			local json_data = catalog_item.CustomData
			local custom_data

			if json_data then
				custom_data = json_data

				if combination == custom_data.skin_combination_table then
					matching_item_key = catalog_item.ItemId

					break
				end
			end
		end

		for i = 1, #catalog_items do
			local catalog_item = catalog_items[i]
			local json_data = catalog_item.CustomData
			local custom_data

			if json_data then
				custom_data = json_data

				if custom_data.base_skin_item and matching_item_key == custom_data.matching_item_key then
					item = {
						ItemId = catalog_item.ItemId,
						Data = {
							skin = skin_name,
							rarity = rarity,
						},
					}

					break
				end
			end
		end
	end

	return item
end

function array_contains(array, value)
	for i = 1, #array do
		local array_value = array[i]

		if value == array_value then
			return true
		end
	end

	return false
end

handlers.updateHeroAttributes = function (args)
	local heroAttributes = args.hero_attributes
	local charactersKey = heroAttributes.characters_data and "characters_data" or "vs_characters_data"
	local keysToRemove = {
		"dwarf_ranger_experience",
		"wood_elf_experience",
		"empire_soldier_experience",
		"bright_wizard_experience",
		"witch_hunter_experience",
	}

	for i = 1, #keysToRemove do
		local key = keysToRemove[i]

		heroAttributes[key] = nil
	end

	local newCharactersData

	if heroAttributes[charactersKey] then
		local userReadOnlyDataResponse = server.GetUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Keys = {
				charactersKey,
			},
		})
		local charactersData = parseUserData(userReadOnlyDataResponse.Data, charactersKey, TYPES_LOOKUP.JSON)
		local characterAttributes = JSON.parse(heroAttributes[charactersKey])
		local updatedCharactersData = table.clone(charactersData)

		for heroName, data in pairs(characterAttributes) do
			if updatedCharactersData[heroName] then
				if data.selected_career then
					updatedCharactersData[heroName].career = data.selected_career
				end

				if data.selected_loadouts then
					updatedCharactersData[heroName].loadouts = data.selected_loadouts
				end

				for careerName, careerData in pairs(data.careers) do
					for loadoutIndex, loadout in pairs(careerData.loadouts) do
						updatedCharactersData[heroName].careers[careerName][tonumber(loadoutIndex)] = loadout
					end

					local careerLoadouts = updatedCharactersData[heroName].careers[careerName]

					for i = 1, #careerData.deleted_loadouts do
						local loadoutIndex = careerData.deleted_loadouts[i]

						careerLoadouts[loadoutIndex] = nil
					end
				end
			end
		end

		newCharactersData = updatedCharactersData
	end

	server.UpdateUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Data = {
			[charactersKey] = newCharactersData and JSON.stringify(newCharactersData),
			keep_decorations = heroAttributes.keep_decorations,
		},
	})

	return {
		hero_attributes = table.merge(heroAttributes, {
			[charactersKey] = newCharactersData and JSON.stringify(newCharactersData),
		}),
	}
end

function compareSemver(a, b)
	local function splitSemver(v)
		local parts = v.split_deprecated("-")
		local version_part = parts[1].split_deprecated(".")

		return version_part
	end

	local versions_a = splitSemver(a)
	local versions_b = splitSemver(b)
	local maxCount = math.max(#versions_a, #versions_b)

	for i = 1, maxCount do
		local va = i < #versions_a and tonumber(versions_a[i]) or 0
		local vb = i < #versions_b and tonumber(versions_b[i]) or 0

		if va < vb then
			return -1
		elseif vb < va then
			return 1
		end
	end

	return 0
end

handlers.validateVersion = function (args)
	return {
		valid_version = true,
	}
end

function remaining_bogenhafen_rewards(args)
	local all_available_rewards = {}
	local claimed_rewards = {}
	local num_bogenhafen_strongboxes = 0
	local request = {
		Keys = {
			"loot_tables",
		},
	}
	local title_data_result = server.GetTitleInternalData(request)
	local loot_tables = title_data_result.Data.loot_tables

	for hero, _table in pairs(loot_tables) do
		local all_bogenhafen = _table.all_bogenhafen

		for item, _ in pairs(all_bogenhafen) do
			all_available_rewards[item] = true
		end
	end

	local item_lists = get_inventory_and_catalog_items(currentPlayerId)
	local inventory_items = item_lists[1]

	for i = 1, #inventory_items do
		local item = inventory_items[i]

		if item.ItemId == "bogenhafen_chest" then
			num_bogenhafen_strongboxes = num_bogenhafen_strongboxes + item.RemainingUses
		end
	end

	local request = {
		PlayFabId = currentPlayerId,
		Keys = {
			"unlocked_weapon_skins",
			"unlocked_cosmetics",
		},
	}
	local user_data_result = server.GetUserReadOnlyData(request)
	local unlocked_weapon_skins_string = "[]"

	if user_data_result and user_data_result.Data.unlocked_weapon_skins then
		unlocked_weapon_skins_string = user_data_result.Data.unlocked_weapon_skins.Value
	end

	local unlocked_weapon_skins = JSON.parse(unlocked_weapon_skins_string)

	for i = 1, #unlocked_weapon_skins do
		local skin = unlocked_weapon_skins[i]

		if all_available_rewards[skin] then
			claimed_rewards[skin] = true
		end
	end

	local unlocked_cosmetics = parse_data_value(user_data_result.Data, "unlocked_cosmetics", TYPES_LOOKUP.JSON) or {
		hat = {},
		frame = {},
		skin = {},
	}

	for _, cosmetic_category in pairs(unlocked_cosmetics) do
		for i = 1, #cosmetic_category do
			local item = cosmetic_category[i]

			if all_available_rewards[item] then
				claimed_rewards[item] = true
			end
		end
	end

	local diff = table.size(set_difference(claimed_rewards, all_available_rewards))

	return {
		unclaimed_cosmetics = diff,
		remaining_cosmetics = math.max(diff - num_bogenhafen_strongboxes, 0),
		available_cosmetics = table.size(all_available_rewards),
		all_available_rewards = all_available_rewards,
	}
end

handlers.remaining_bogenhafen_rewards = remaining_bogenhafen_rewards

handlers.getResourceURL = function (args)
	return {}
end

handlers.getMOTD = function (args)
	return {
		current_motd_images = {},
	}
end

handlers.getUserChips = function (args)
	local request = {
		PlayFabId = currentPlayerId,
	}
	local inventory_result = server.GetUserInventory(request)
	local currency_balance = inventory_result.VirtualCurrency

	return {
		chips = currency_balance,
	}
end

handlers.storePurchaseMade = function (args, context)
	local purchased_items = args.items
	local bogenhafen_reward_data = remaining_bogenhafen_rewards(args)
	local catalog_items_lookup = server.GetCatalogItemsLookup()
	local all_available_bogenhafen_rewards = bogenhafen_reward_data.all_available_rewards
	local purchased_bogenhafen_cosmetics = 0
	local bought_new_cosmetics = false
	local bought_new_weapon_skins = false
	local bought_new_weapon_poses = false
	local updated_statistics = {}
	local new_user_read_only_data = {}
	local user_read_only_data_response = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = {
			"unlocked_weapon_skins",
			"unlocked_cosmetics",
			"unlocked_weapon_poses",
		},
	})
	local user_read_only_data_result_data = user_read_only_data_response.Data
	local unlocked_weapon_skins = parse_data_value(user_read_only_data_result_data, "unlocked_weapon_skins", TYPES_LOOKUP.JSON) or {}
	local unlocked_weapon_poses = parse_data_value(user_read_only_data_result_data, "unlocked_weapon_poses", TYPES_LOOKUP.JSON) or {}
	local unlocked_cosmetics = parse_data_value(user_read_only_data_result_data, "unlocked_cosmetics", TYPES_LOOKUP.JSON) or {
		hat = {},
		skin = {},
		frame = {},
	}
	local revoke_items = {}
	local new_weapon_skins = {}
	local new_weapon_poses = {}
	local new_cosmetics = {
		hat = {},
		skin = {},
		frame = {},
	}

	for i = 1, #purchased_items do
		local item = purchased_items[i]
		local item_id = item.ItemId

		if all_available_bogenhafen_rewards[item_id] then
			purchased_bogenhafen_cosmetics = purchased_bogenhafen_cosmetics + 1
		end

		local catalog_item = catalog_items_lookup[item_id]
		local item_type = catalog_item.CustomData.item_type

		if UNLOCKED_COSMETICS_LOOKUP[item_type] then
			local unlocked_cosmetics_sub = unlocked_cosmetics[item_type]

			if not table.contains(unlocked_cosmetics_sub, item_id) then
				unlocked_cosmetics_sub[#unlocked_cosmetics_sub + 1] = item_id
				new_cosmetics[item_type][#new_cosmetics[item_type] + 1] = item_id
				revoke_items[#revoke_items + 1] = {
					PlayFabId = currentPlayerId,
					ItemInstanceId = item.ItemInstanceId,
				}
				bought_new_cosmetics = true
			end
		elseif catalog_item and item_type == "weapon_skin" and not table.contains(unlocked_weapon_skins, item_id) then
			unlocked_weapon_skins[#unlocked_weapon_skins + 1] = item_id
			new_weapon_skins[#new_weapon_skins + 1] = item_id
			revoke_items[#revoke_items + 1] = {
				PlayFabId = currentPlayerId,
				ItemInstanceId = item.ItemInstanceId,
			}
			bought_new_weapon_skins = true
		elseif catalog_item and item_type == "weapon_pose" and not table.contains(unlocked_weapon_poses, item_id) then
			unlocked_weapon_poses[#unlocked_weapon_poses + 1] = item_id
			new_weapon_poses[#new_weapon_poses + 1] = item_id
			bought_new_weapon_poses = true
			revoke_items[#revoke_items + 1] = {
				PlayFabId = currentPlayerId,
				ItemInstanceId = item.ItemInstanceId,
			}
		end
	end

	if bought_new_cosmetics then
		new_user_read_only_data.unlocked_cosmetics = JSON.stringify(unlocked_cosmetics)
	end

	if bought_new_weapon_skins then
		new_user_read_only_data.unlocked_weapon_skins = JSON.stringify(unlocked_weapon_skins)
	end

	if bought_new_weapon_poses then
		new_user_read_only_data.unlocked_weapon_poses = JSON.stringify(unlocked_weapon_poses)
	end

	if #revoke_items > 0 then
		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = new_user_read_only_data,
		})
		server.RevokeInventoryItems({
			Items = revoke_items,
		})
	end

	if purchased_bogenhafen_cosmetics > 0 and bogenhafen_reward_data.unclaimed_cosmetics > 0 then
		local collected_cosmetics = bogenhafen_reward_data.available_cosmetics - bogenhafen_reward_data.unclaimed_cosmetics + purchased_bogenhafen_cosmetics

		server.UpdatePlayerStatistics({
			PlayFabId = currentPlayerId,
			Statistics = {
				{
					StatisticName = "collected_bogenhafen_cosmetics",
					Value = collected_cosmetics,
				},
			},
		})

		updated_statistics.collected_bogenhafen_cosmetics = collected_cosmetics
	end

	return {
		updated_statistics = updated_statistics,
		revoked_items = revoke_items,
		new_cosmetics = table.flat(table.values(new_cosmetics), 2),
		new_weapon_skins = new_weapon_skins,
		new_weapon_poses = new_weapon_poses,
	}
end

handlers.getPeddlerImages = function (args)
	return {
		images = {},
	}
end

handlers.getSteamAppPriceInfo = function (args)
	return {
		price_info = {},
	}
end

handlers.winTracksSetup = function (args)
	return {
		new_read_only_data = {
			win_tracks_progress = {
				current_win_track_id = "",
			},
		},
		win_tracks = {},
	}
end

handlers.updateCurrentWinTrack = function (args)
	return {
		new_read_only_data = {},
	}
end

handlers.weavesPlayerSetup = function (args)
	local title_data = server.GetTitleInternalData({
		Keys = {
			"weaves_player_setup",
			"weaves_progression_settings",
			"dlc_careers",
			"weapon_skin_data",
		},
	})
	local setup = title_data.Data.weaves_player_setup
	local setup_version = tonumber(setup.version)
	local setup_forge_level = setup.forge_level
	local setup_career_progress = setup.career_progress
	local setup_inventory_items = setup.inventory_items
	local setup_loadouts = setup.loadouts
	local setup_essence = setup.essence
	local weaves_progression_settings = title_data.Data.weaves_progression_settings
	local magic_levels = weaves_progression_settings.magic_levels
	local magic_items = weaves_progression_settings.items
	local forge_levels = weaves_progression_settings.forge_levels
	local maximum_essence = weaves_progression_settings.maximum_essence
	local user_data = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = {
			"weaves_player_setup_version",
			"weaves_collected_essence",
			"weaves_career_progress",
			"weaves_forge_level",
			"owned_dlcs",
			"unlocked_weapon_skins",
		},
	})
	local user_setup_version = user_data.Data.weaves_player_setup_version and tonumber(user_data.Data.weaves_player_setup_version.Value)
	local collected_essence = user_data.Data.weaves_collected_essence and tonumber(user_data.Data.weaves_collected_essence.Value)
	local owned_dlcs = user_data.Data.owned_dlcs and JSON.parse(user_data.Data.owned_dlcs.Value) or {}
	local virtual_currency = get_virtual_currency(currentPlayerId)
	local current_essence = virtual_currency.ES
	local item_lists = get_inventory_and_catalog_items(currentPlayerId)
	local inventory_items = item_lists[1]
	local catalog_items = item_lists[2]

	if user_setup_version and setup_version <= user_setup_version then
		if not collected_essence then
			collected_essence = current_essence

			local item_magic_level_essence = 0
			local item_unlock_essence = 0

			for _, item in pairs(inventory_items) do
				local item_id = item.ItemId
				local item_custom_data = item.CustomData

				if item_custom_data and item_custom_data.rarity == "magic" then
					local magic_level = item_custom_data.magic_level
					local num_levels = magic_level

					for i = 1, num_levels do
						local data = magic_levels[i]

						if data then
							local essence_cost = data.essence_cost

							item_magic_level_essence = item_magic_level_essence + essence_cost
						end
					end

					local data = magic_items[item_id]

					if data then
						local essence_cost = data.essence_cost

						if essence_cost then
							item_unlock_essence = item_unlock_essence + essence_cost
						end
					end
				end
			end

			collected_essence = collected_essence + item_magic_level_essence
			collected_essence = collected_essence + item_unlock_essence

			local weaves_career_progress = user_data.Data.weaves_career_progress and JSON.parse(user_data.Data.weaves_career_progress.Value)
			local num_levels = weaves_career_progress.bw_adept.magic_level
			local amulet_essence = 0

			for i = 1, num_levels do
				local data = magic_levels[i]

				if data then
					local essence_cost = data.essence_cost

					amulet_essence = amulet_essence + essence_cost
				end
			end

			collected_essence = collected_essence + amulet_essence

			local forge_level = tonumber(user_data.Data.weaves_forge_level.Value)
			local forge_essence = 0

			for i = 1, forge_level do
				local data = forge_levels[i]

				if data then
					local essence_cost = data.essence_cost

					forge_essence = forge_essence + essence_cost
				end
			end

			collected_essence = collected_essence + forge_essence

			server.UpdateUserReadOnlyData({
				PlayFabId = currentPlayerId,
				Data = {
					weaves_collected_essence = collected_essence,
				},
			})
			write_player_event(currentPlayerId, EVENT_NAMES.WEAVES_ESSENCE_COLLECTED_CALCULATED, {
				collected_essence = collected_essence,
				unspent_essence = current_essence,
				item_magic_level_essence = item_magic_level_essence,
				item_unlock_essence = item_unlock_essence,
				amulet_essence = amulet_essence,
				forge_essence = forge_essence,
			})
		end

		return {
			created = false,
			setup_version = setup_version,
			user_setup_version = user_setup_version,
			essence = current_essence,
			total_essence = collected_essence,
			maximum_essence = maximum_essence,
		}
	end

	local item_revokes = {}

	for i = 1, #inventory_items do
		local item = inventory_items[i]
		local item_id = item.ItemId
		local item_intance_id = item.ItemInstanceId
		local catalog_data = get_item_catalog_data(item_id, catalog_items)

		if catalog_data and catalog_data.rarity and catalog_data.rarity == "magic" and catalog_data.slot_type and (catalog_data.slot_type == "melee" or catalog_data.slot_type == "ranged" or catalog_data.slot_type == "essence") then
			item_revokes[#item_revokes + 1] = {
				PlayFabId = currentPlayerId,
				ItemInstanceId = item_intance_id,
			}
		end
	end

	if #item_revokes > 0 then
		server.RevokeInventoryItems({
			Items = item_revokes,
		})
	end

	local catalogLookup = server.GetCatalogItemsLookup()
	local weaponSkinData = parseTitleData(title_data.Data, "weapon_skin_data", TYPES_LOOKUP.JSON)
	local unlockedWeaponSkins = parseUserData(user_data.Data, "unlocked_weapon_skins", TYPES_LOOKUP.JSON)
	local item_grants = {}
	local item_uses_to_add = {}
	local newWeaponSkins = {}

	for i = 1, #setup_inventory_items do
		local item = setup_inventory_items[i]
		local required_dlcs = item.required_dlcs or {}
		local owns_required_dlcs = table.every(required_dlcs, function (key, value)
			return table.contains(owned_dlcs, value)
		end)

		if owns_required_dlcs then
			local item_id = item.item_id
			local custom_data = item.custom_data
			local amount = item.amount

			item_grants[#item_grants + 1] = {
				PlayFabId = currentPlayerId,
				ItemId = item_id,
				Data = custom_data,
			}

			local baseItem = catalogLookup[catalogLookup[item_id].CustomData.required_unlock_item]
			local skinCombinationTable = baseItem.CustomData.skin_combination_table
			local magicWeaponSkinNames = weaponSkinData.skin_combinations[skinCombinationTable].magic

			for j = 1, #magicWeaponSkinNames do
				local skin = magicWeaponSkinNames[j]

				if not table.contains(unlockedWeaponSkins, skin) then
					newWeaponSkins[#newWeaponSkins + 1] = skin
					unlockedWeaponSkins[#unlockedWeaponSkins + 1] = skin
				end
			end

			if amount and amount > 1 then
				item_uses_to_add[item_id] = amount - 1
			end
		end
	end

	local item_grant_results = {}
	local item_grant_instance_ids = {}

	if #item_grants > 0 then
		local request = {
			ItemGrants = item_grants,
		}
		local result = server.GrantItemsToUsers(request)

		item_grant_results = result.ItemGrantResults

		for i = 1, #item_grant_results do
			local grant_result = item_grant_results[i]
			local success = grant_result.Result
			local item_id = grant_result.ItemId
			local item_instance_id = grant_result.ItemInstanceId

			if success then
				item_grant_instance_ids[item_id] = item_instance_id

				local uses_to_add = item_uses_to_add[item_id]

				if uses_to_add then
					server.ModifyItemUses({
						PlayFabId = currentPlayerId,
						ItemInstanceId = item_instance_id,
						UsesToAdd = uses_to_add,
					})

					grant_result.RemainingUses = grant_result.RemainingUses + uses_to_add
				end
			else
				write_player_event(currentPlayerId, EVENT_NAMES.WEAVES_PLAYER_SETUP_FAILED, {
					setup_version = setup_version,
					user_setup_version = user_setup_version,
					item_grant_results = item_grant_results,
				})
				fassert(false, "Couldn't grant weave starting item %q", tostring(item_id))
			end
		end
	end

	if current_essence < setup_essence then
		local add_amount = setup_essence - current_essence
		local essence_result = server.AddUserVirtualCurrency({
			VirtualCurrency = "ES",
			PlayFabId = currentPlayerId,
			Amount = add_amount,
		})

		current_essence = essence_result.Balance
	elseif setup_essence < current_essence then
		local sub_amount = current_essence - setup_essence
		local essence_result = server.SubtractUserVirtualCurrency({
			VirtualCurrency = "ES",
			PlayFabId = currentPlayerId,
			Amount = sub_amount,
		})

		current_essence = essence_result.Balance
	end

	local career_progress = {}
	local dlc_careers = title_data.Data.dlc_careers and title_data.Data.dlc_careers or {}

	for career_name, _ in pairs(setup_career_progress) do
		local _, dlc_career = table.find_func(dlc_careers, function (key, value)
			return value.name == career_name
		end)
		local required_dlcs = dlc_career and dlc_career.required_dlcs or {}
		local owns_required_dlcs = table.every(required_dlcs, function (key, value)
			return table.contains(owned_dlcs, value)
		end)

		if owns_required_dlcs then
			career_progress[career_name] = setup_career_progress[career_name]
		end
	end

	local new_user_data = {
		weaves_forge_level = setup_forge_level,
		weaves_career_progress = JSON.stringify(career_progress),
		weaves_collected_essence = current_essence,
	}

	if #newWeaponSkins > 0 then
		new_user_data.unlocked_weapon_skins = JSON.stringify(unlockedWeaponSkins)
	end

	for career_name, new_loadout in pairs(setup_loadouts) do
		local _, dlc_career = table.find_func(dlc_careers, function (key, value)
			return value.name == career_name
		end)
		local required_dlcs = dlc_career and dlc_career.required_dlcs or {}
		local owns_required_dlcs = table.every(required_dlcs, function (key, value)
			return table.contains(owned_dlcs, value)
		end)

		if owns_required_dlcs then
			new_loadout.slot_melee = item_grant_instance_ids[new_loadout.slot_melee]
			new_loadout.slot_ranged = item_grant_instance_ids[new_loadout.slot_ranged]
			new_user_data["weaves_loadout_" .. career_name] = JSON.stringify(new_loadout)
		end
	end

	server.UpdateUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Data = new_user_data,
	})
	server.UpdateUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Data = {
			weaves_player_setup_version = setup_version,
		},
	})
	write_player_event(currentPlayerId, EVENT_NAMES.WEAVES_PLAYER_SETUP_CREATED, {
		setup_version = setup_version,
		user_setup_version = user_setup_version,
	})

	return {
		created = true,
		setup_version = setup_version,
		user_setup_version = user_setup_version,
		item_revokes = item_revokes,
		item_grant_results = item_grant_results,
		new_user_data = new_user_data,
		essence = current_essence,
		total_essence = current_essence,
		maximum_essence = maximum_essence,
	}
end

handlers.updateWeaveUserData = function (args)
	local loadouts = args.loadouts
	local new_read_only_data = {}

	if loadouts then
		for career_name, loadout in pairs(loadouts) do
			local loadout_json = JSON.stringify(loadout)
			local key = "weaves_loadout_" .. career_name

			new_read_only_data[key] = loadout_json
		end
	end

	if table.size(new_read_only_data) > 0 then
		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = new_read_only_data,
		})
	end

	return {
		new_read_only_data = new_read_only_data,
	}
end

handlers.updateEquippedWeaponPoseSkins = function (args)
	local new_equipped_weapon_pose_skins = args.equipped_weapon_pose_skin
	local request = {
		PlayFabId = currentPlayerId,
		Keys = {
			"equipped_weapon_pose_skins",
		},
	}
	local user_data_result = server.GetUserReadOnlyData(request)
	local equipped_weapon_pose_skins = parse_data_value(user_data_result.Data, "equipped_weapon_pose_skins", TYPES_LOOKUP.JSON) or {}
	local new_read_only_data = {}

	table.merge(equipped_weapon_pose_skins, new_equipped_weapon_pose_skins)

	new_read_only_data.equipped_weapon_pose_skins = JSON.stringify(equipped_weapon_pose_skins)

	server.UpdateUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Data = new_read_only_data,
	})

	return {
		equipped_weapon_pose_skins = equipped_weapon_pose_skins,
	}
end

function magic_level_upgrade_info(current_magic_level, new_magic_level)
	local title_data_result = server.GetTitleInternalData({
		Keys = {
			"weaves_progression_settings",
		},
	})
	local weaves_progression_settings = title_data_result.Data.weaves_progression_settings
	local essence_cost = 0

	for i = current_magic_level + 1, new_magic_level do
		local magic_level_settings = weaves_progression_settings.magic_levels[i]

		if not magic_level_settings then
			essence_cost = nil

			break
		end

		essence_cost = essence_cost + magic_level_settings.essence_cost
	end

	local user_data = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = {
			"weaves_forge_level",
		},
	})
	local current_forge_level = tonumber(user_data.Data.weaves_forge_level.Value)
	local forge_level_settings = weaves_progression_settings.forge_levels[current_forge_level]
	local magic_level_cap = forge_level_settings and forge_level_settings.magic_level_cap
	local virtual_currency = get_virtual_currency(currentPlayerId)
	local current_essence = virtual_currency.ES

	return essence_cost, current_essence, magic_level_cap
end

handlers.upgradeItemMagicLevel = function (args)
	local item_backend_id = args.item_backend_id
	local new_magic_level = args.new_magic_level
	local client_cost = args.cost
	local inventory_items = get_inventory_items(currentPlayerId)
	local item

	for i = 1, #inventory_items do
		local inventory_item = inventory_items[i]

		if inventory_item.ItemInstanceId == item_backend_id then
			item = inventory_item

			break
		end
	end

	local current_magic_level = item and item.CustomData and item.CustomData.magic_level and tonumber(item.CustomData.magic_level)

	if not current_magic_level then
		return {
			error_message = "Item has no magic level",
		}
	end

	local cost, current_essence, magic_level_cap = magic_level_upgrade_info(current_magic_level, new_magic_level)

	if not cost then
		return {
			error_message = "Cost not found",
		}
	end

	if cost ~= client_cost then
		return {
			error_message = "Client cost does not match backend cost",
		}
	end

	if current_essence < cost then
		return {
			error_message = "Not enough essence",
		}
	end

	if not item then
		return {
			error_message = "Item not found in inventory",
		}
	end

	if magic_level_cap < new_magic_level then
		return {
			error_message = "New magic level exceeds the forge cap",
		}
	end

	server.UpdateUserInventoryItemCustomData({
		PlayFabId = currentPlayerId,
		ItemInstanceId = item_backend_id,
		Data = {
			magic_level = new_magic_level,
		},
	})

	local essence_result = server.SubtractUserVirtualCurrency({
		VirtualCurrency = "ES",
		PlayFabId = currentPlayerId,
		Amount = cost,
	})
	local new_essence = essence_result.Balance

	item.CustomData.magic_level = new_magic_level

	write_player_event(currentPlayerId, EVENT_NAMES.MAGIC_ITEM_LEVEL_UPGRADED, {
		essence_spent = cost,
		essence_remaining = new_essence,
		item = item,
	})

	return {
		item_id = item.ItemId,
		essence_cost = cost,
		item_backend_id = item_backend_id,
		new_magic_level = new_magic_level,
		new_essence = new_essence,
	}
end

handlers.debugResetItemMagicLevel = function (args)
	assert(false, "debugResetItemMagicLevel not implemented in offline mode")
end

handlers.upgradeCareerMagicLevel = function (args)
	local career_name = args.career_name
	local new_magic_level = args.new_magic_level
	local client_cost = args.cost
	local user_data = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = {
			"weaves_career_progress",
		},
	})
	local weaves_career_progress = user_data.Data.weaves_career_progress and JSON.parse(user_data.Data.weaves_career_progress.Value)
	local current_magic_level = weaves_career_progress[career_name].magic_level
	local cost, current_essence, magic_level_cap = magic_level_upgrade_info(current_magic_level, new_magic_level)

	if not cost then
		return {
			error_message = "Cost not found",
		}
	end

	if cost ~= client_cost then
		return {
			error_message = "Client cost does not match backend cost",
		}
	end

	if current_essence < cost then
		return {
			error_message = "Not enough essence",
		}
	end

	if magic_level_cap < new_magic_level then
		return {
			error_message = "New magic level exceeds the forge cap",
		}
	end

	local upgrade_all_career_magic_levels = true

	if upgrade_all_career_magic_levels then
		for name, _ in pairs(weaves_career_progress) do
			weaves_career_progress[name].magic_level = new_magic_level
		end
	else
		weaves_career_progress[career_name].magic_level = new_magic_level
	end

	server.UpdateUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Data = {
			weaves_career_progress = JSON.stringify(weaves_career_progress),
		},
	})

	local essence_result = server.SubtractUserVirtualCurrency({
		VirtualCurrency = "ES",
		PlayFabId = currentPlayerId,
		Amount = cost,
	})
	local new_essence = essence_result.Balance

	write_player_event(currentPlayerId, EVENT_NAMES.CAREER_MAGIC_LEVEL_UPGRADED, {
		essence_spent = cost,
		essence_remaining = new_essence,
		career_name = career_name,
		new_magic_level = new_magic_level,
	})

	return {
		career_name = career_name,
		new_magic_level = new_magic_level,
		new_essence = new_essence,
		upgrade_all_career_magic_levels = upgrade_all_career_magic_levels,
	}
end

handlers.debugResetCareerMagicLevel = function (args)
	assert(false, "debugResetCareerMagicLevel not implemented in offline mode")
end

handlers.upgradeWeaveForge = function (args)
	local new_forge_level = args.new_forge_level
	local client_cost = args.cost
	local virtual_currency = get_virtual_currency(currentPlayerId)
	local current_essence = virtual_currency.ES
	local user_data = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = {
			"weaves_forge_level",
		},
	})
	local current_forge_level = tonumber(user_data.Data.weaves_forge_level.Value)
	local request = {
		Keys = {
			"weaves_progression_settings",
		},
	}
	local title_data_result = server.GetTitleInternalData(request)
	local weaves_progression_settings = title_data_result.Data.weaves_progression_settings
	local cost = 0

	for i = current_forge_level + 1, new_forge_level do
		local forge_level_settings = weaves_progression_settings.forge_levels[i]

		if not forge_level_settings then
			return {
				error_message = "Cost not found in weaves_progression_settings",
			}
		end

		cost = cost + forge_level_settings.essence_cost
	end

	if cost ~= client_cost then
		return {
			error_message = "Client cost does not match backend cost",
		}
	end

	if current_essence < cost then
		return {
			error_message = "Not enough essence",
		}
	end

	server.UpdateUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Data = {
			weaves_forge_level = new_forge_level,
		},
	})

	local essence_result = server.SubtractUserVirtualCurrency({
		VirtualCurrency = "ES",
		PlayFabId = currentPlayerId,
		Amount = cost,
	})
	local new_essence = essence_result.Balance

	write_player_event(currentPlayerId, EVENT_NAMES.WEAVE_FORGE_UPGRADED, {
		essence_spent = cost,
		essence_remaining = new_essence,
		new_forge_level = new_forge_level,
	})

	return {
		new_forge_level = new_forge_level,
		new_essence = new_essence,
	}
end

handlers.buyMagicItem = function (args)
	local item_id = args.item_id
	local client_cost = args.cost
	local virtual_currency = get_virtual_currency(currentPlayerId)
	local current_essence = virtual_currency.ES
	local request = {
		Keys = {
			"weaves_progression_settings",
		},
	}
	local title_data_result = server.GetTitleInternalData(request)
	local weaves_progression_settings = title_data_result.Data.weaves_progression_settings
	local item_settings = weaves_progression_settings.items[item_id]
	local cost = item_settings and item_settings.essence_cost

	if not cost then
		return {
			error_message = "Cost not found in weaves_progression_settings",
		}
	end

	if cost ~= client_cost then
		return {
			error_message = "Client cost does not match backend cost",
		}
	end

	if current_essence < cost then
		return {
			error_message = "Not enough essence",
		}
	end

	local result = server.GrantItemsToUsers({
		ItemGrants = {
			{
				PlayFabId = currentPlayerId,
				ItemId = item_id,
				Data = {
					magic_level = 1,
					rarity = "magic",
				},
			},
		},
	})
	local item_grant_results = result.ItemGrantResults
	local essence_result = server.SubtractUserVirtualCurrency({
		VirtualCurrency = "ES",
		PlayFabId = currentPlayerId,
		Amount = cost,
	})
	local new_essence = essence_result.Balance
	local titleInternalDataResult = server.GetTitleInternalData({
		Keys = {
			"weapon_skin_data",
		},
	})
	local weaponSkinData = parseTitleData(titleInternalDataResult.Data, "weapon_skin_data", TYPES_LOOKUP.JSON)
	local catalogLookup = server.GetCatalogItemsLookup()
	local userReadOnlyDataResult = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = {
			"unlocked_weapon_skins",
		},
	})
	local unlockedWeaponSkins = parseUserData(userReadOnlyDataResult.Data, "unlocked_weapon_skins", TYPES_LOOKUP.JSON)
	local magicWeaponCatalogItem = catalogLookup[item_id]
	local baseCatalogItem = catalogLookup[magicWeaponCatalogItem.CustomData.required_unlock_item]
	local skinCombinationTable = baseCatalogItem.CustomData.skin_combination_table
	local magicWeaponSkinNames = weaponSkinData.skin_combinations[skinCombinationTable].magic
	local newWeaponSkins = {}

	for i = 1, #magicWeaponSkinNames do
		local skin = magicWeaponSkinNames[i]

		if not table.contains(unlockedWeaponSkins, skin) then
			unlockedWeaponSkins[#unlockedWeaponSkins + 1] = skin
			newWeaponSkins[#newWeaponSkins + 1] = skin
		end
	end

	if #newWeaponSkins > 0 then
		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = {
				unlocked_weapon_skins = JSON.stringify(unlockedWeaponSkins),
			},
		})
	end

	write_player_event(currentPlayerId, EVENT_NAMES.MAGIC_ITEM_BOUGHT, {
		essence_spent = cost,
		essence_remaining = new_essence,
		item_grant_results = item_grant_results,
	})

	return {
		item_grant_results = item_grant_results,
		new_essence = new_essence,
		new_weapon_skins = newWeaponSkins,
	}
end

handlers.debugRemoveMagicItems = function (args)
	assert(false, "debugRemoveMagicItems not implemented in offline mode")
end

local BELAKOR_ORIGINAL_START_TIME = 1527206400000
local THREE_HOURS = 10800000
local ONE_MINUTE = 60000

local function generate_belakor_curse_data(user_read_only_data, new_user_read_only_data)
	local current_time = Date.now()
	local belakor_curse_update_time = parse_data_value(user_read_only_data, "belakor_curse_update_time", TYPES_LOOKUP.NUMBER)

	if not belakor_curse_update_time then
		local offset = get_random_int(0, 1200000) - 600000

		belakor_curse_update_time = BELAKOR_ORIGINAL_START_TIME + offset
	end

	if current_time <= belakor_curse_update_time then
		return false, belakor_curse_update_time
	end

	while belakor_curse_update_time < current_time do
		belakor_curse_update_time = belakor_curse_update_time + THREE_HOURS
	end

	return true, belakor_curse_update_time
end

handlers.deusSetBelakorCurse = function (args)
	local keys = {
		"belakor_curse_update_time",
	}
	local user_data = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = keys,
	})
	local new_user_data = {}
	local has_changed, new_belakor_curse_update_time = generate_belakor_curse_data(user_data.Data, new_user_data)

	printf("[deusSetBelakorCurse] Has Changed: %s, Update Time: %f", tostring(has_changed), new_belakor_curse_update_time)

	if has_changed then
		new_user_data.belakor_curse_update_time = new_belakor_curse_update_time
	end

	local request = {
		PlayFabId = currentPlayerId,
		Data = new_user_data,
	}

	server.UpdateUserReadOnlyData(request)

	local current_time = Date.now()
	local belakor_curse_time_left = new_belakor_curse_update_time - current_time
	local belakor_curse_time_span_ms = THREE_HOURS
	local belakor_curse_count = math.floor(current_time / belakor_curse_time_span_ms)
	local deus_belakor_curse_data = {
		span_ms = belakor_curse_time_span_ms,
		remaining_time_ms = belakor_curse_time_left,
		cycle_count = belakor_curse_count,
	}

	return {
		deus_belakor_curse_data = deus_belakor_curse_data,
	}
end

handlers.deusPlayerSetup = function (args)
	local request_data = {
		Keys = {
			"deus_player_setup",
		},
	}
	local title_data = server.GetTitleInternalData(request_data)
	local setup = title_data.Data.deus_player_setup
	local setup_version = tonumber(setup.version)
	local keys = {
		"deus_player_setup_version",
		"deus_rolled_over_soft_currency",
		"weekly_quest_update_time",
	}
	local user_data = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = keys,
	})
	local user_setup_version = user_data.Data.deus_player_setup_version and tonumber(user_data.Data.deus_player_setup_version.Value)
	local deus_rolled_over_soft_currency = user_data.Data.deus_rolled_over_soft_currency and tonumber(user_data.Data.deus_rolled_over_soft_currency.Value)
	local weekly_quest_update_time = user_data.Data.weekly_quest_update_time and tonumber(user_data.Data.weekly_quest_update_time.Value) or 0
	local current_time = Date.now()
	local week_ms = 604800000
	local deus_journey_cycle_remaining_time_ms = weekly_quest_update_time - current_time
	local deus_journey_cycle_count = math.floor(current_time / week_ms)
	local client_deus_journey_cycle_data = {
		span_ms = week_ms,
		remaining_time_ms = deus_journey_cycle_remaining_time_ms,
		cycle_count = deus_journey_cycle_count,
	}

	if user_setup_version and setup_version <= user_setup_version then
		return {
			deus_rolled_over_soft_currency = deus_rolled_over_soft_currency,
			deus_journey_cycle_data = client_deus_journey_cycle_data,
		}
	end

	deus_rolled_over_soft_currency = 0

	local new_user_data = {
		deus_rolled_over_soft_currency = deus_rolled_over_soft_currency,
		deus_player_setup_version = setup_version,
	}
	local request = {
		PlayFabId = currentPlayerId,
		Data = new_user_data,
	}

	server.UpdateUserReadOnlyData(request)
	write_player_event(currentPlayerId, EVENT_NAMES.DEUS_PLAYER_SETUP_CREATED, {
		deus_setup_version = setup_version,
		deus_rolled_over_soft_currency = deus_rolled_over_soft_currency,
		deus_journey_cycle_data = client_deus_journey_cycle_data,
	})

	return {
		deus_rolled_over_soft_currency = deus_rolled_over_soft_currency,
		deus_journey_cycle_data = client_deus_journey_cycle_data,
	}
end

handlers.deusRunStarted = function (args)
	local new_user_data = {
		deus_rolled_over_soft_currency = 0,
	}
	local request = {
		PlayFabId = currentPlayerId,
		Data = new_user_data,
	}

	server.UpdateUserReadOnlyData(request)

	return {
		deus_rolled_over_soft_currency = 0,
	}
end

handlers.reportTimer = function (args)
	return
end

function chunk_array(array, size)
	local chunks = {}

	for i = 1, #array, size do
		chunks[#chunks + 1] = table.slice(array, i, i - 1 + size)
	end

	return chunks
end

handlers.updateKeepDecorations = function (args)
	local request = {
		PlayFabId = currentPlayerId,
		Data = args.keep_decorations,
	}

	return server.UpdateUserReadOnlyData(request)
end

handlers.getKeepDecorationInventoryItems = function (args)
	local item_lists = get_inventory_and_catalog_items(currentPlayerId)
	local inventory_items = item_lists[1]
	local catalog_items = item_lists[2]
	local paintings = {}

	for i = 1, #inventory_items do
		local item = inventory_items[i]
		local item_name = item.ItemId
		local catalog_data = get_item_catalog_data(item_name, catalog_items)

		if catalog_data and catalog_data.item_type == "keep_decoration_painting" then
			paintings[#paintings + 1] = catalog_data
		end
	end

	return {
		paintings = paintings,
	}
end

handlers.loadPlayerStatistics = function (args)
	local stats = {}
	local player_stats = server.GetPlayerStatistics({
		PlayFabId = currentPlayerId,
	}).Statistics or {}

	for i = 1, #player_stats do
		local entry = player_stats[i]

		stats[entry.StatisticName] = entry.Value
	end

	local player_data = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = STAT_BUCKETS,
	}).Data or {}

	for key, _ in pairs(player_data) do
		local parsed_stats = JSON.parse(player_data[key].Value)

		table.merge(stats, parsed_stats)
	end

	return stats
end

function hash_to_bucket(str)
	local hash = 0

	if string.len(str) == 0 then
		return hash
	end

	for i = 1, string.len(str) do
		local char = string.byte(str, i)

		hash = bit.lshift(hash, 5) - hash + char
		hash = bit.band(hash, hash)
	end

	return (hash % NUM_STAT_BUCKETS + NUM_STAT_BUCKETS) % NUM_STAT_BUCKETS
end

handlers.savePlayerStatistics3 = function (args)
	local player_data_stats = {}

	if args.stats then
		local player_stats = {}

		for i = 1, #args.stats do
			local entry = args.stats[i]

			if not entry.source or entry.source == "player_stat" then
				player_stats[#player_stats + 1] = entry
			end
		end

		local request = {
			PlayFabId = currentPlayerId,
			Statistics = {},
		}

		for i = 1, #player_stats do
			local entry = player_stats[i]

			request.Statistics[#request.Statistics + 1] = {
				StatisticName = entry.database_name,
				Value = entry.persistent_value,
			}
		end

		server.UpdatePlayerStatistics(request)

		for i = 1, #args.stats do
			local entry = args.stats[i]

			if entry.source == "player_data" then
				player_data_stats[#player_data_stats + 1] = entry
			end
		end
	end

	local achievements = args.completed_achievements

	if table.is_empty(player_data_stats) and (not achievements or table.is_empty(achievements)) then
		return
	end

	local player_data = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = {
			"achievement_reward_levels",
			"reward_hero_level",
			unpack(STAT_BUCKETS),
		},
	}).Data or {}

	for key, value in pairs(player_data) do
		player_data[key] = parseUserData(player_data, key, TYPES_LOOKUP.JSON)
	end

	local returnData

	if achievements and not table.is_empty(achievements) then
		local rewardHeroLevel = player_data.reward_hero_level
		local achievement_reward_levels = player_data.achievement_reward_levels or {}

		for i = 1, #achievements do
			local achievement_id = achievements[i]

			if not achievement_reward_levels[achievement_id] then
				achievement_reward_levels[achievement_id] = rewardHeroLevel
			end
		end

		player_data.achievement_reward_levels = achievement_reward_levels
		returnData = {
			achievement_reward_levels = JSON.stringify(achievement_reward_levels),
		}
	end

	for i = 1, #player_data_stats do
		local entry = player_data_stats[i]
		local stat_name = entry.database_name
		local bucket_id = hash_to_bucket(stat_name)
		local stat_bucket_name = "stats_bucket_" .. bucket_id

		player_data[stat_bucket_name] = player_data[stat_bucket_name] or {}
		player_data[stat_bucket_name][stat_name] = entry.persistent_value
	end

	for key, value in pairs(player_data) do
		player_data[key] = JSON.stringify(value)
	end

	local request = {
		PlayFabId = currentPlayerId,
		Data = player_data,
	}

	server.UpdateUserReadOnlyData(request)

	return returnData
end

function reset_statistics(stats_to_reset, user_data_update_table, user_read_only_data, value)
	value = value or 0

	if not user_read_only_data then
		local user_read_only_data_result = server.GetUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Keys = STAT_BUCKETS,
		})

		user_read_only_data = user_read_only_data_result.Data
	end

	local stat_buckets = {}

	for i = 1, #STAT_BUCKETS do
		local key = STAT_BUCKETS[i]

		stat_buckets[key] = parse_data_value(user_read_only_data, key, TYPES_LOOKUP.JSON) or {}
	end

	local altered_buckets = {}

	for i = 1, #stats_to_reset do
		local stat_name = stats_to_reset[i]
		local bucket_id = hash_to_bucket(stat_name)
		local stat_bucket_name = stringformat("stats_bucket_%s", bucket_id)

		stat_buckets[stat_bucket_name][stat_name] = value
		altered_buckets[stat_bucket_name] = true
	end

	for bucket_name, _ in pairs(altered_buckets) do
		user_data_update_table[bucket_name] = JSON.stringify(stat_buckets[bucket_name])
	end
end

handlers.resetPlayerStatistics = function (args)
	assert(false, "resetPlayerStatistics not implemented in offline mode")
end

handlers.generateChallenge = function (args)
	return {}
end

handlers.logPlayerExit = function (args, context)
	return
end

handlers.getStoreData = function (args, context)
	local result = server.GetTitleInternalData({
		Keys = {
			"store_data",
		},
	})
	local storeData = result.Data.store_data and JSON.parse(result.Data.store_data)

	return {
		store_data = storeData,
	}
end

handlers.fixTotalCollectedEssence = function (args, context)
	local userInternalDataResult = server.GetUserInternalData({
		PlayFabId = currentPlayerId,
		Keys = {
			"fix_data_ids",
		},
	})
	local userInternalData = userInternalDataResult.Data
	local fixDataIdsString = parse_data_value(userInternalData, "fix_data_ids", TYPES_LOOKUP.STRING) or ","
	local fixDataIds = string.split_deprecated(fixDataIdsString, ",")

	if table.find(fixDataIds, "total_collected_essence") then
		return {
			success = true,
		}
	end

	local userReadOnlyDataResult = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = {
			"weaves_career_progress",
			"weaves_forge_level",
			"weaves_collected_essence",
		},
	})
	local userReadOnlyData = userReadOnlyDataResult.Data
	local titleInternalDataResult = server.GetTitleInternalData({
		Keys = {
			"weaves_progression_settings",
		},
	})
	local titleInternalData = titleInternalDataResult.Data
	local weavesProgressionSettings = parse_data_value(titleInternalData, "weaves_progression_settings", TYPES_LOOKUP.JSON)
	local inventoryResult = server.GetUserInventory({
		PlayFabId = currentPlayerId,
	})
	local inventoryItems = inventoryResult.Inventory
	local currencies = inventoryResult.VirtualCurrency
	local magicItems = {}

	for _, item in pairs(inventoryItems) do
		local customData = item.CustomData

		if customData and customData.rarity == "magic" then
			magicItems[#magicItems + 1] = item
		end
	end

	local essenceSpent = 0
	local weavesForgeLevel = parse_data_value(userReadOnlyData, "weaves_forge_level", TYPES_LOOKUP.NUMBER) or 0
	local forgeLevels = weavesProgressionSettings.forge_levels

	for i = 0, weavesForgeLevel do
		local data = forgeLevels[i]

		if data then
			essenceSpent = essenceSpent + data.essence_cost
		end
	end

	local weavesCareerProgresss = parse_data_value(userReadOnlyData, "weaves_career_progress", TYPES_LOOKUP.JSON) or {}
	local careerProgress = table.values(weavesCareerProgresss)[1]
	local amuletLevel = careerProgress and careerProgress.magic_level or 0
	local magicLevels = weavesProgressionSettings.magic_levels

	for i = 0, amuletLevel do
		local data = magicLevels[i]

		if data then
			essenceSpent = essenceSpent + data.essence_cost
		end
	end

	local itemsData = weavesProgressionSettings.items

	for _, magicItem in pairs(magicItems) do
		local data = itemsData[magicItem.ItemId]

		if data then
			essenceSpent = essenceSpent + (data.essence_cost or 0)
		end
	end

	for _, magicItem in pairs(magicItems) do
		local magicLevel = tonumber(magicItem.CustomData.magic_level or "0")

		for i = 0, magicLevel do
			local data = magicLevels[i]

			if data then
				essenceSpent = essenceSpent + data.essence_cost
			end
		end
	end

	local totalObtainedEssence = essenceSpent + (currencies.ES or 0)
	local weavesCollectedEssence = parse_data_value(userReadOnlyData, "weaves_collected_essence", TYPES_LOOKUP.NUMBER) or 0

	if totalObtainedEssence ~= weavesCollectedEssence then
		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = {
				weaves_collected_essence = totalObtainedEssence,
			},
		})
	end

	fixDataIdsString = fixDataIdsString .. ",total_collected_essence"

	server.UpdateUserInternalData({
		PlayFabId = currentPlayerId,
		Data = {
			fix_data_ids = fixDataIdsString,
		},
	})

	return {
		success = true,
		total_essence = totalObtainedEssence,
	}
end

handlers.updateLoginCounter = function (args, context)
	return
end

local RewardClaimStatus = {
	[0] = "Unclaimed",
	"Claimed",
	"Replaced",
	Claimed = 1,
	Replaced = 2,
	Unclaimed = 0,
}

local function fetchUserData()
	local userReadOnlyDataResult = server.GetUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Keys = {
			"store_rewards_claims",
			"unlocked_cosmetics",
			"chest_inventory",
			"reward_hero_level",
		},
	})
	local storeRewardsClaims = parseUserData(userReadOnlyDataResult.Data, "store_rewards_claims", TYPES_LOOKUP.JSON)
	local chestInventory = parseUserData(userReadOnlyDataResult.Data, "chest_inventory", TYPES_LOOKUP.JSON)
	local rewardHeroLevel = parseUserData(userReadOnlyDataResult.Data, "reward_hero_level", TYPES_LOOKUP.NUMBER)
	local unlockedCosmetics = parseUserData(userReadOnlyDataResult.Data, "unlocked_cosmetics", TYPES_LOOKUP.JSON) or {
		frame = {},
		hat = {},
		skin = {},
	}

	return {
		store_rewards_claims = storeRewardsClaims,
		unlocked_cosmetics = unlockedCosmetics,
		chest_inventory = chestInventory,
		reward_hero_level = rewardHeroLevel,
	}
end

local function fetchTitleData()
	local titleInternalDataResult = server.GetTitleInternalData({
		Keys = {
			"store_login_reward_settings",
		},
	})
	local storeLoginRewardSettings = parseTitleData(titleInternalDataResult.Data, "store_login_reward_settings", TYPES_LOOKUP.JSON) or {}

	return {
		store_login_reward_settings = storeLoginRewardSettings,
	}
end

local largeTimestamp = 9000000000000

local function calculateEndTimestamp(event)
	local start = event.start_timestamp

	if start == 0 then
		return largeTimestamp
	end

	return start + event.cooldown_in_ms * #event.rewards
end

local function findActiveEvent(storeLoginRewardSettings)
	local now = Date.now()
	local activeEvents = table.filter(storeLoginRewardSettings, function (setting)
		local endTimestamp = calculateEndTimestamp(setting)
		local grace_period = setting.grace_period and setting.grace_period or 0

		return now >= setting.start_timestamp and now < endTimestamp + grace_period
	end)
	local keys = table.keys(activeEvents)

	table.sort(keys, function (key_a, key_b)
		local a = activeEvents[key_a]
		local b = activeEvents[key_b]
		local endTimestampA = calculateEndTimestamp(a)
		local endTimestampB = calculateEndTimestamp(b)

		return endTimestampA < endTimestampB
	end)

	local selectedKey = keys[1]

	return {
		name = selectedKey,
		event = activeEvents[selectedKey],
	}
end

local function createUserEventData(event, name)
	local data = {
		end_of_claim_timestamp = 0,
		next_claim_timestamp = 0,
		total_claims = 0,
		claims = table.fill({}, #event.rewards, RewardClaimStatus.Unclaimed),
		id = name,
		type = event.type,
	}
	local now = Date.now()

	if event.type == "personal_time_strike" then
		data.next_claim_timestamp = now
		data.end_of_claim_timestamp = now + event.cooldown_in_ms
		data.rewards = table.clone(event.rewards)
	else
		local start_timestamp = event.start_timestamp
		local end_timestamp = calculateEndTimestamp(event)
		local numSegments = (end_timestamp - start_timestamp) / event.cooldown_in_ms
		local currentRewardIndex = math.floor(numSegments * (now - start_timestamp) / (end_timestamp - start_timestamp))
		local nextClaimTimestamp = start_timestamp + event.cooldown_in_ms * currentRewardIndex

		data.next_claim_timestamp = nextClaimTimestamp
		data.end_of_claim_timestamp = nextClaimTimestamp + event.cooldown_in_ms
	end

	return data
end

local function migrateUserEvent(userEventData, allEvents)
	local temp = {
		"count_down_to_next_claim",
		"reward_index",
		"strike",
		"claimed_rewards",
	}
	local eventData = allEvents[userEventData.id]
	local containsOldData = false

	for k, _ in pairs(userEventData) do
		if table.contains(temp, k) then
			containsOldData = true

			break
		end
	end

	if not containsOldData then
		return userEventData, false
	end

	local oldData = userEventData
	local storedProgress

	if oldData.stored_progress then
		local a, b = migrateUserEvent(oldData.stored_progress, allEvents)

		storedProgress = a
	end

	local numRewards = eventData and #eventData.rewards or 50
	local claims = table.fill({}, numRewards, RewardClaimStatus.Unclaimed)

	if oldData.claimed_rewards and #oldData.claimed_rewards > 0 then
		for i = 1, #oldData.claimed_rewards do
			claims[oldData.claimed_rewards[i]] = RewardClaimStatus.Claimed
		end
	elseif oldData.type == "personal_time_strike" and oldData.total_claims then
		claims = table.fill(claims, oldData.total_claims, RewardClaimStatus.Claimed)
	end

	local multiplier = userEventData.next_claim_timestamp / 1000000000000 > 1 and 1 or 1000
	local nextClaimTimestamp = userEventData.next_claim_timestamp * multiplier
	local endOfClaimTimestamp = userEventData.end_of_claim_timestamp * multiplier

	return {
		id = oldData.id,
		type = oldData.type,
		stored_progress = storedProgress,
		next_claim_timestamp = nextClaimTimestamp,
		end_of_claim_timestamp = endOfClaimTimestamp,
		claims = claims,
		total_claims = oldData.total_claims,
	}, true
end

local function restoreStoredProgress(userEventData, activeEvent, name)
	if not userEventData.stored_progress or userEventData.stored_progress.id ~= name then
		return createUserEventData(activeEvent, name)
	end

	local now = Date.now()
	local newUserEventData = table.clone(userEventData.stored_progress)

	newUserEventData.next_claim_timestamp = now
	newUserEventData.end_of_claim_timestamp = newUserEventData.next_claim_timestamp + activeEvent.cooldown_in_ms

	return newUserEventData
end

local function grantRewards(rewards, unlockedCosmetics, activeEvent, heroLevel, chestInventory, reason)
	local itemTypeLookup = {}
	local itemGrants = {}
	local newCosmetics = {
		hat = {},
		frame = {},
		skin = {},
	}
	local currencySum = {}
	local duplicateCompensation = 0
	local extraAmountItems = {}
	local compensationAmount = activeEvent.duplicate_cosmetic_compensation or 0

	for i = 1, #rewards do
		local reward = rewards[i]
		local rewardType = reward.reward_type

		if rewardType == "currency" then
			currencySum[reward.currency_code] = (currencySum[reward.currency_code] or 0) + reward.amount
		else
			local itemId = reward.item_id

			itemTypeLookup[itemId] = rewardType

			if UNLOCKED_COSMETICS_LOOKUP[rewardType] then
				if not table.contains(unlockedCosmetics[rewardType], itemId) then
					newCosmetics[rewardType][#newCosmetics[rewardType] + 1] = itemId
					unlockedCosmetics[rewardType][#unlockedCosmetics[rewardType] + 1] = itemId
				elseif compensationAmount > 0 then
					duplicateCompensation = duplicateCompensation + compensationAmount
				end
			elseif rewardType == "loot_chest" then
				local chest, updatedChestInventory = generateChest(itemId, chestInventory, heroLevel)

				itemGrants[#itemGrants + 1] = chest
				chestInventory = updatedChestInventory
				extraAmountItems[itemId] = (reward.amount or 1) - 1
			else
				itemGrants[#itemGrants + 1] = {
					PlayFabId = currentPlayerId,
					ItemId = itemId,
				}
				extraAmountItems[itemId] = (reward.amount or 1) - 1
			end
		end
	end

	local itemGrantResults = {}

	if #itemGrants > 0 then
		local catalogItemsLookup = server.GetCatalogItemsLookup()
		local grantItemsResult = server.GrantItemsToUsers({
			ItemGrants = itemGrants,
		})

		for i = 1, #grantItemsResult.ItemGrantResults do
			local result = grantItemsResult.ItemGrantResults[i]
			local amount = extraAmountItems[result.ItemId]

			if amount > 0 then
				local modifyResult = server.ModifyItemUses({
					ItemInstanceId = result.ItemInstanceId,
					PlayFabId = currentPlayerId,
					UsesToAdd = amount,
				})

				result.RemainingUses = modifyResult.RemainingUses

				if catalogItemsLookup[result.ItemId].CustomData.slot_type == "loot_chest" then
					local chestAmount = chestInventory[result.ItemId]["level_" .. heroLevel] or 0

					chestInventory[result.ItemId]["level_" .. heroLevel] = chestAmount + amount
				end
			end
		end

		local temp = {
			"bundle",
			"chips",
			"keep_decoration_painting",
		}

		itemGrantResults = table.filter_to_array(grantItemsResult.ItemGrantResults, function (item)
			return not table.contains(temp, itemTypeLookup[item.ItemId])
		end)
	end

	currencySum.SM = (currencySum.SM or 0) + duplicateCompensation

	local currencyAdded = {}

	for currencyCode, amount in pairs(currencySum) do
		if amount > 0 then
			server.AddUserVirtualCurrency({
				PlayFabId = currentPlayerId,
				Amount = amount,
				VirtualCurrency = currencyCode,
			})

			currencyAdded[#currencyAdded + 1] = {
				code = currencyCode,
				amount = amount,
			}
		end
	end

	return {
		item_grant_results = itemGrantResults,
		unlocked_cosmetics = unlockedCosmetics,
		new_cosmetics = newCosmetics,
		currencies_added = currencyAdded,
		duplicate_compensation = duplicateCompensation,
		chest_inventory = chestInventory,
	}
end

local function calculateCalendarRewardIndex(activeEvent)
	local now = Date.now()
	local start_timestamp = activeEvent.start_timestamp
	local end_timestamp = calculateEndTimestamp(activeEvent)
	local numSegments = #activeEvent.rewards

	return math.floor(numSegments * (now - start_timestamp) / (end_timestamp - start_timestamp))
end

local function claimCalendarRewards(userEventData, activeEvent, unlockedCosmetics, rewardHeroLevel, chestInventory, indexOffset)
	local currentRewardIndex = calculateCalendarRewardIndex(activeEvent)
	local nextClaimTimestamp = activeEvent.start_timestamp + activeEvent.cooldown_in_ms * currentRewardIndex
	local endTime = calculateEndTimestamp(activeEvent)
	local returnData = {
		claimed_rewards = userEventData.claims,
		next_claim_timestamp = nextClaimTimestamp,
		end_of_claim_timestamp = nextClaimTimestamp + activeEvent.cooldown_in_ms,
		total_claims = userEventData.total_claims,
		total_rewards = #activeEvent.rewards,
		rewards = table.slice(activeEvent.rewards, 1, currentRewardIndex),
		event_type = activeEvent.type,
		start_time = activeEvent.start_timestamp,
		end_time = endTime,
		title = activeEvent.title,
		num_allowed_old_segments_to_claim = activeEvent.num_allowed_old_segments_to_claim,
	}
	local index = currentRewardIndex
	local now = Date.now()

	if indexOffset then
		local numAllowedOldSegmentsToClaim = activeEvent.num_allowed_old_segments_to_claim or 0

		if indexOffset > 0 or numAllowedOldSegmentsToClaim < math.abs(indexOffset) then
			return returnData
		end

		index = currentRewardIndex + indexOffset

		if index < 0 then
			return returnData
		end
	elseif now < userEventData.next_claim_timestamp then
		return returnData
	else
		nextClaimTimestamp = nextClaimTimestamp + activeEvent.cooldown_in_ms
	end

	if userEventData.claims[index] ~= RewardClaimStatus.Unclaimed then
		return returnData
	end

	local rewards = activeEvent.rewards[index]

	if not rewards then
		return returnData
	end

	local itemResult = grantRewards(rewards, unlockedCosmetics, activeEvent, rewardHeroLevel, chestInventory, "claimStoreRewardsCalendar")

	userEventData.claims[index] = itemResult.duplicate_compensation > 0 and RewardClaimStatus.Replaced or RewardClaimStatus.Claimed
	userEventData.total_claims = math.index_wrapper(userEventData.total_claims + 1, #activeEvent.rewards)
	userEventData.next_claim_timestamp = nextClaimTimestamp
	userEventData.end_of_claim_timestamp = nextClaimTimestamp + activeEvent.cooldown_in_ms

	server.UpdateUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Data = {
			store_rewards_claims = JSON.stringify(userEventData),
			unlocked_cosmetics = JSON.stringify(itemResult.unlocked_cosmetics),
			chest_inventory = JSON.stringify(itemResult.chest_inventory),
		},
	})

	return table.merge(returnData, {
		claimed_rewards = userEventData.claims,
		total_claims = userEventData.total_claims,
		next_claim_timestamp = userEventData.next_claim_timestamp,
		end_of_claim_timestamp = userEventData.end_of_claim_timestamp,
		chest_inventory = JSON.stringify(itemResult.chest_inventory),
		items = itemResult.item_grant_results or {},
		new_cosmetics = table.flat(table.values(itemResult.new_cosmetics), 2),
		currency_added = itemResult.currencies_added,
		duplicate_compensation = itemResult.duplicate_compensation,
	})
end

local function claimPersonalTimeStrikeRewards(userEventData, activeEvent, eventName, unlockedCosmetics, rewardHeroLevel, chestInventory)
	local endTime = calculateEndTimestamp(activeEvent)
	local now = Date.now()

	if now < userEventData.next_claim_timestamp then
		return {
			next_claim_timestamp = userEventData.next_claim_timestamp,
			end_of_claim_timestamp = endTime,
			total_claims = userEventData.total_claims,
			claimed_rewards = userEventData.claims,
			rewards = activeEvent.rewards,
			event_type = activeEvent.type,
			total_rewards = #activeEvent.rewards,
			start_time = activeEvent.start_timestamp,
			end_time = endTime,
			num_allowed_old_segments_to_claim = activeEvent.num_allowed_old_segments_to_claim,
		}
	end

	if now >= userEventData.end_of_claim_timestamp then
		local storedProgress = userEventData.stored_progress and table.clone(userEventData.stored_progress) or nil

		userEventData = createUserEventData(activeEvent, eventName)
		userEventData.stored_progress = storedProgress
	end

	userEventData.next_claim_timestamp = now + activeEvent.cooldown_in_ms
	userEventData.end_of_claim_timestamp = now + activeEvent.cooldown_in_ms * 2

	local index = userEventData.total_claims + 1

	if index > #activeEvent.rewards then
		index = 1

		for i = 1, #userEventData.claims do
			userEventData.claims[i] = RewardClaimStatus.Unclaimed
		end
	end

	local rewards = activeEvent.rewards[index]
	local itemResult = grantRewards(rewards, unlockedCosmetics, activeEvent, rewardHeroLevel, chestInventory, "claimStoreRewardsCalendar")

	userEventData.total_claims = index
	userEventData.claims[index] = itemResult.duplicate_compensation > 0 and RewardClaimStatus.Replaced or RewardClaimStatus.Claimed

	server.UpdateUserReadOnlyData({
		PlayFabId = currentPlayerId,
		Data = {
			store_rewards_claims = JSON.stringify(userEventData),
			unlocked_cosmetics = JSON.stringify(itemResult.unlocked_cosmetics),
			chest_inventory = JSON.stringify(itemResult.chest_inventory),
		},
	})

	return {
		next_claim_timestamp = userEventData.next_claim_timestamp,
		end_of_claim_timestamp = userEventData.end_of_claim_timestamp,
		total_claims = userEventData.total_claims,
		total_rewards = #activeEvent.rewards,
		rewards = activeEvent.rewards,
		event_type = activeEvent.type,
		start_time = activeEvent.start_timestamp,
		end_time = endTime,
		num_allowed_old_segments_to_claim = activeEvent.num_allowed_old_segments_to_claim,
		chest_inventory = JSON.stringify(itemResult.chest_inventory),
		items = itemResult.item_grant_results or {},
		new_cosmetics = table.flat(table.values(itemResult.new_cosmetics), 2),
		currency_added = itemResult.currencies_added,
	}
end

local function getStoreRewards(titleData, userData)
	local event = findActiveEvent(titleData.store_login_reward_settings)
	local now = Date.now()
	local userEventData = userData.store_rewards_claims
	local newUserEventData, didMigrate

	if not userEventData or table.is_empty(userEventData) then
		newUserEventData = createUserEventData(event.event, event.name)
	else
		userEventData, didMigrate = migrateUserEvent(userEventData, titleData.store_login_reward_settings)

		if userEventData.id ~= event.name then
			local toBeStoredProgress = table.clone(userEventData)

			toBeStoredProgress.stored_progress = nil
			newUserEventData = restoreStoredProgress(userEventData, event.event, event.name)
			newUserEventData.stored_progress = toBeStoredProgress
		elseif event.event.type == "personal_time_strike" and now >= userEventData.end_of_claim_timestamp then
			newUserEventData = createUserEventData(event.event, event.name)
		end

		if didMigrate then
			newUserEventData = newUserEventData or userEventData
		end
	end

	if newUserEventData then
		server.UpdateUserReadOnlyData({
			PlayFabId = currentPlayerId,
			Data = {
				store_rewards_claims = JSON.stringify(newUserEventData),
			},
		})
	else
		newUserEventData = userEventData
	end

	return newUserEventData
end

handlers.getStoreRewards = function (args)
	local titleData = fetchTitleData()
	local userData = fetchUserData()
	local userEvent = getStoreRewards(titleData, userData)
	local activeEvent = findActiveEvent(titleData.store_login_reward_settings)
	local rewards

	if userEvent.type == "calendar" then
		local currentRewardIndex = calculateCalendarRewardIndex(activeEvent.event)

		rewards = table.slice(activeEvent.event.rewards, 1, currentRewardIndex)
	else
		rewards = activeEvent.event.rewards
	end

	local endTime = calculateEndTimestamp(activeEvent.event)

	return {
		claimed_rewards = userEvent.claims,
		next_claim_timestamp = userEvent.next_claim_timestamp,
		end_of_claim_timestamp = userEvent.end_of_claim_timestamp,
		rewards = rewards,
		total_claims = userEvent.total_claims,
		event_type = userEvent.type,
		total_rewards = #activeEvent.event.rewards,
		start_time = activeEvent.event.start_timestamp,
		end_time = endTime,
		title = activeEvent.event.title,
		num_allowed_old_segments_to_claim = activeEvent.event.num_allowed_old_segments_to_claim,
	}
end

handlers.claimStoreRewards = function (args)
	local titleData = fetchTitleData()
	local userData = fetchUserData()
	local event = findActiveEvent(titleData.store_login_reward_settings)
	local userEventData = userData.store_rewards_claims

	if event.name ~= userEventData.id then
		userEventData = getStoreRewards(titleData, userData)

		local endTime = calculateEndTimestamp(event.event)

		return {
			claimed_rewards = userEventData.claims,
			next_claim_timestamp = userEventData.next_claim_timestamp,
			end_of_claim_timestamp = userEventData.end_of_claim_timestamp,
			total_claims = userEventData.total_claims,
			total_rewards = #event.event.rewards,
			rewards = event.event.type == "calendar" and {} or event.event.rewards,
			event_type = event.event.type,
			start_time = event.event.start_timestamp,
			end_time = endTime,
			title = event.event.title,
			num_allowed_old_segments_to_claim = event.event.num_allowed_old_segments_to_claim,
		}
	end

	if userEventData.type == "calendar" then
		return claimCalendarRewards(userEventData, event.event, userData.unlocked_cosmetics, userData.reward_hero_level, userData.chest_inventory, args.offset)
	end

	return claimPersonalTimeStrikeRewards(userEventData, event.event, event.name, userData.unlocked_cosmetics, userData.reward_hero_level, userData.chest_inventory)
end

handlers.deleteMarkedDeeds = function (args)
	local items_marked_for_deletion = args.marked_deeds_list
	local item_revokes = {}

	if table.is_empty(items_marked_for_deletion) then
		return {
			error_message = "no_items_received",
		}
	end

	for i = 1, #items_marked_for_deletion do
		local item = items_marked_for_deletion[i]
		local item_instance_id = item.ItemInstanceId

		item_revokes[#item_revokes + 1] = {
			PlayFabId = currentPlayerId,
			ItemInstanceId = item_instance_id,
		}
	end

	server.RevokeInventoryItems({
		Items = item_revokes,
	})
	table.dump(item_revokes, "DEEDS TO DELETE", 2)

	return {
		item_revokes = item_revokes,
	}
end

return function (_server)
	server = _server

	return handlers
end
