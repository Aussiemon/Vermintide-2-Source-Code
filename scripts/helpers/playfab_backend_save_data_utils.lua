-- chunkname: @scripts/helpers/playfab_backend_save_data_utils.lua

local OnlineMirrorSaveDataVersion = 3
local OfflineBackendSaveDataVersion = 3

DefaultOnlineMirrorSaveData = {
	dirty = false,
	best_power_levels = {},
	read_only_data_mirror = {},
	stats = {},
	user_data = {},
	characters = {},
	items = {},
	version = OnlineMirrorSaveDataVersion,
}
DefaultOfflineBackendSaveData = {
	user_internal_data = {},
	user_read_only_data = {},
	player_statistics = {},
	characters = {},
	items = {},
	user_data = {},
	currencies = {
		ES = 0,
		SM = 0,
		VS = 0,
	},
	version = OfflineBackendSaveDataVersion,
}
OnlineMirrorSaveData = OnlineMirrorSaveData or table.clone(DefaultOnlineMirrorSaveData)
OfflineBackendSaveData = OfflineBackendSaveData or table.clone(DefaultOfflineBackendSaveData)
PlayfabBackendSaveDataUtils = PlayfabBackendSaveDataUtils or {}

PlayfabBackendSaveDataUtils.populate_save_data = function (save_data, id)
	if not save_data.playfab_online_mirror_data then
		save_data.playfab_online_mirror_data = {}
	end

	if not save_data.playfab_online_mirror_data[id] then
		save_data.playfab_online_mirror_data[id] = table.clone(DefaultOnlineMirrorSaveData)
	end

	local mirror_save_data = save_data.playfab_online_mirror_data[id]

	if mirror_save_data.version ~= OnlineMirrorSaveDataVersion then
		print("[PlayfabBackendSaveDataUtils] Wrong playfab_online_mirror_data version for save file, saved: ", mirror_save_data.version, " current: ", OnlineMirrorSaveDataVersion)

		mirror_save_data = table.clone(DefaultOnlineMirrorSaveData)
		save_data.playfab_online_mirror_data[id] = mirror_save_data
	end

	OnlineMirrorSaveData = mirror_save_data

	if not save_data.playfab_offline_backend_data then
		save_data.playfab_offline_backend_data = {}
	end

	if not save_data.playfab_offline_backend_data[id] then
		save_data.playfab_offline_backend_data[id] = table.clone(DefaultOfflineBackendSaveData)
	end

	local offline_save_data = save_data.playfab_offline_backend_data[id]

	if offline_save_data.version ~= OfflineBackendSaveDataVersion then
		print("[PlayfabBackendSaveDataUtils] Wrong playfab_offline_backend_data version for save file, saved: ", offline_save_data.version, " current: ", OfflineBackendSaveDataVersion)

		offline_save_data = table.clone(DefaultOfflineBackendSaveData)
		save_data.playfab_offline_backend_data[id] = offline_save_data
	end

	OfflineBackendSaveData = offline_save_data

	if not offline_save_data.currencies then
		offline_save_data.currencies = table.clone(DefaultOfflineBackendSaveData.currencies)
	else
		for currency_code, default_amount in pairs(DefaultOfflineBackendSaveData.currencies) do
			if not offline_save_data.currencies[currency_code] then
				offline_save_data.currencies[currency_code] = default_amount
			end
		end
	end
end

PlayfabBackendSaveDataUtils.online_data_is_dirty = function ()
	return OnlineMirrorSaveData.dirty
end

PlayfabBackendSaveDataUtils.clear_online_data = function ()
	local data = OnlineMirrorSaveData

	table.clear(data.best_power_levels)
	table.clear(data.read_only_data_mirror)
	table.clear(data.stats)
	table.clear(data.user_data)
	table.clear(data.characters)
	table.clear(data.items)

	data.claimed_achievements = nil
	data.current_daily_quests = nil
	data.daily_quest_refresh_available = nil
	data.daily_quest_update_time = nil
	data.weekly_quest_update_time = nil
	data.current_weekly_quests = nil
	data.essence = nil
	data.dirty = false
end

PlayfabBackendSaveDataUtils.update_offline_data = function (external_cb)
	local online_save_data = OnlineMirrorSaveData
	local offline_save_data = OfflineBackendSaveData

	if not online_save_data.dirty then
		return
	end

	table.clear(offline_save_data.user_internal_data)
	table.clear(offline_save_data.user_read_only_data)
	table.clear(offline_save_data.player_statistics)
	table.clear(offline_save_data.characters)
	table.clear(offline_save_data.items)
	table.clear(offline_save_data.user_data)

	local offline_backend = require("scripts/managers/rest_transport_offline/offline_backend_playfab")
	local server_api = offline_backend.server_api

	server_api.UpdateUserInternalData({
		Data = online_save_data.best_power_levels,
	})
	server_api.UpdateUserReadOnlyData({
		Data = online_save_data.read_only_data_mirror,
	})
	server_api.UpdateUserReadOnlyData({
		Data = {
			claimed_achievements = online_save_data.claimed_achievements,
		},
	})
	server_api.UpdateUserReadOnlyData({
		Data = {
			daily_quest_refresh_available = online_save_data.daily_quest_refresh_available,
		},
	})
	server_api.UpdateUserReadOnlyData({
		Data = {
			daily_quest_update_time = online_save_data.daily_quest_update_time,
		},
	})
	server_api.UpdateUserReadOnlyData({
		Data = {
			current_daily_quests = online_save_data.current_daily_quests,
		},
	})
	server_api.UpdateUserReadOnlyData({
		Data = {
			weekly_quest_update_time = online_save_data.weekly_quest_update_time,
		},
	})
	server_api.UpdateUserReadOnlyData({
		Data = {
			current_weekly_quests = online_save_data.current_weekly_quests,
		},
	})
	server_api.ExecuteCloudScript({
		FunctionName = "savePlayerStatistics3",
		FunctionParameter = {
			stats = online_save_data.stats,
			metadata = Managers.backend:get_metadata(),
		},
	})

	offline_save_data.currencies.ES = online_save_data.essence or DefaultOfflineBackendSaveData.currencies.ES
	offline_save_data.currencies.SM = online_save_data.shillings or DefaultOfflineBackendSaveData.currencies.SM
	offline_save_data.currencies.VS = online_save_data.versus_currency or DefaultOfflineBackendSaveData.currencies.VS
	offline_save_data.characters = table.clone(online_save_data.characters)
	offline_save_data.items = table.clone(online_save_data.items)
	offline_save_data.user_data = table.clone(online_save_data.user_data)
	offline_save_data._update_offline_data_timestamp = os.time()

	PlayfabBackendSaveDataUtils.clear_online_data()
	Managers.save:auto_save(SaveFileName, SaveData, callback(PlayfabBackendSaveDataUtils, "cb_offline_data_updated", external_cb))
end

PlayfabBackendSaveDataUtils.cb_offline_data_updated = function (data, external_cb)
	if data.error then
		external_cb(false)
	else
		external_cb(true)
	end
end

local function flatten_stats(stats, result_table)
	for _, stat in pairs(stats) do
		if stat.value == nil then
			flatten_stats(stat, result_table)
		else
			local database_name = stat.database_name

			if database_name then
				result_table[database_name] = stat
			end
		end
	end
end

PlayfabBackendSaveDataUtils.store_online_data = function (mirror)
	assert(not Managers.account:offline_mode(), "[PlayfabBackendSaveDataUtils] Shouldn't call this function when being offline")
	print(">> STORING ONLINE BACKEND DATA")
	PlayfabBackendSaveDataUtils.clear_online_data()

	local online_save_data = OnlineMirrorSaveData

	online_save_data.dirty = true
	online_save_data._store_online_data_timestamp = os.time()

	for key, value in pairs(mirror._best_power_levels) do
		online_save_data.best_power_levels[key] = value
	end

	for key, value in pairs(mirror._read_only_data_mirror) do
		if not string.find(key, "stats_bucket_") and key ~= "claimed_achievements" and key ~= "daily_quest_refresh_available" and key ~= "daily_quest_update_time" and key ~= "current_daily_quests" and key ~= "current_event_quests" and key ~= "weekly_quest_update_time" and key ~= "current_weekly_quests" then
			online_save_data.read_only_data_mirror[key] = value
		end
	end

	online_save_data.read_only_data_mirror.unlocked_keep_decorations = cjson.encode(mirror:get_unlocked_keep_decorations())

	local claimed_achievements_string = ""

	for achievement_id, _ in pairs(mirror._claimed_achievements) do
		claimed_achievements_string = claimed_achievements_string .. "," .. achievement_id
	end

	online_save_data.claimed_achievements = claimed_achievements_string

	local mirror_quest_data = mirror._quest_data

	online_save_data.daily_quest_refresh_available = mirror_quest_data.daily_quest_refresh_available
	online_save_data.daily_quest_update_time = 1527206400000
	online_save_data.current_daily_quests = mirror_quest_data.current_daily_quests and cjson.encode(mirror_quest_data.current_daily_quests)
	online_save_data.weekly_quest_update_time = 1527206400000
	online_save_data.current_weekly_quests = mirror_quest_data.current_weekly_quests and cjson.encode(mirror_quest_data.current_weekly_quests)

	local stats_definitions = PlayfabBackendSaveDataUtils.STATS_DEFINITIONS

	if not stats_definitions then
		stats_definitions = {}

		flatten_stats(StatisticsDefinitions.player, stats_definitions)

		PlayfabBackendSaveDataUtils.STATS_DEFINITIONS = stats_definitions
	end

	for name, value in pairs(mirror._stats) do
		local number_value = tonumber(value)

		if number_value and number_value > 0 then
			local stat_def = stats_definitions[name]

			if stat_def then
				online_save_data.stats[#online_save_data.stats + 1] = {
					database_name = name,
					persistent_value = value,
					source = stat_def.source,
				}
			else
				print(string.format("[PlayfabBackendSaveDataUtils.store_online_data] Missing stat %q", tostring(name)))
			end
		end
	end

	for career_name, data in pairs(mirror._career_data_mirror) do
		local character_id = mirror._career_lookup[career_name]
		local playfab_name = CareerSettings[career_name] and CareerSettings[career_name].playfab_name

		if playfab_name then
			local read_only_data = {}

			for key, value in pairs(data) do
				read_only_data[key] = {
					Value = value,
				}
			end

			online_save_data.characters[#online_save_data.characters + 1] = {
				CharacterId = character_id,
				CharacterName = playfab_name,
				CharacterType = career_name,
				ReadOnlyData = read_only_data,
			}
		else
			Application.error(string.format("[PlayfabBackendSaveDataUtils:store_online_data] There is no career implemented called %q - SKIPPING", career_name))
		end
	end

	for _, item in pairs(mirror._inventory_items) do
		online_save_data.items[#online_save_data.items + 1] = {
			ItemInstanceId = item.ItemInstanceId,
			ItemId = item.ItemId,
			CustomData = item.CustomData,
			RemainingUses = item.RemainingUses,
		}
	end

	local mirror_user_data = mirror._user_data

	for key, value in pairs(mirror_user_data) do
		online_save_data.user_data[key] = {
			Value = value,
		}
	end

	online_save_data.essence = mirror:get_essence()

	local peddler_interface = Managers.backend:get_interface("peddler")

	online_save_data.shillings = peddler_interface:get_chips("SM")
	online_save_data.versus_currency = peddler_interface:get_chips("VS")
end
