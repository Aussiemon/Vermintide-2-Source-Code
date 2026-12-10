-- chunkname: @scripts/managers/rest_transport_offline/offline_backend_playfab.lua

local allowed = not IS_WINDOWS

if GameSettingsDevelopment.use_offline_backend then
	allowed = true
end

assert(allowed, "offline_backend_playfab.lua is only allowed on consoles!")

OfflineBackendTitleInternalData = {}

require("scripts/settings/offline_backend_playfab/title_internal_data/achievement_reward_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/character_starting_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/character_starting_gear")
require("scripts/settings/offline_backend_playfab/title_internal_data/chest_contents")
require("scripts/settings/offline_backend_playfab/title_internal_data/chest_score_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/console_dlc_rewards")
require("scripts/settings/offline_backend_playfab/title_internal_data/deed_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/developer_ids")
require("scripts/settings/offline_backend_playfab/title_internal_data/dlc_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/experience_levels")
require("scripts/settings/offline_backend_playfab/title_internal_data/item_craft_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/level_up_reward_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/loot_tables")
require("scripts/settings/offline_backend_playfab/title_internal_data/mission_reward_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/player_starting_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/vs_player_starting_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/power_level_tables")
require("scripts/settings/offline_backend_playfab/title_internal_data/power_level_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/prestige_rewards")
require("scripts/settings/offline_backend_playfab/title_internal_data/property_tables")
require("scripts/settings/offline_backend_playfab/title_internal_data/pseudo_random_tables")
require("scripts/settings/offline_backend_playfab/title_internal_data/quest_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/rarity_tables")
require("scripts/settings/offline_backend_playfab/title_internal_data/salvage_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/sign_in_rewards")
require("scripts/settings/offline_backend_playfab/title_internal_data/starting_careers")
require("scripts/settings/offline_backend_playfab/title_internal_data/starting_inventory_items")
require("scripts/settings/offline_backend_playfab/title_internal_data/trait_tables")
require("scripts/settings/offline_backend_playfab/title_internal_data/weapon_skin_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/weaves_player_setup")
require("scripts/settings/offline_backend_playfab/title_internal_data/weaves_progression_settings")
require("scripts/settings/offline_backend_playfab/title_internal_data/weaves_reward_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/store_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/dlc_careers")
require("scripts/settings/offline_backend_playfab/title_internal_data/event_reward_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/store_login_reward_settings")
require("scripts/settings/offline_backend_playfab/title_internal_data/vs_character_starting_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/vs_character_starting_gear")
require("scripts/settings/offline_backend_playfab/title_internal_data/vs_level_up_rewards")
require("scripts/settings/offline_backend_playfab/title_internal_data/vs_profile_experience_levels")
require("scripts/settings/offline_backend_playfab/title_internal_data/vs_profile_starting_data")
require("scripts/settings/offline_backend_playfab/title_internal_data/vs_starting_inventory_items")

if not IS_CONSOLE then
	require("scripts/settings/offline_backend_playfab/title_internal_data/vs_character_default_loadouts")
end

OfflineBackendTitleData = {}

local server_api = {}
local EMPTY_TABLE = {}
local cloudscript = local_require("scripts/settings/offline_backend_playfab/cloud_script/cloud_scripts")(server_api)
local ALLOWED_DATA_TYPES = {
	boolean = true,
	number = true,
	string = true,
}
local guid = Application.guid

if IS_PS4 then
	guid = math.uuid
end

local function assert_or_print_exception(condition, format, ...)
	if not condition then
		Crashify.print_exception("OfflineBackendPlayfab", format, ...)
	end
end

DLCUtils.require_list("offline_backend_title_data")

local OfflineBackendCatalogItems = {}
local OfflineBackendCatalogItemsById = {}

for item_name, props in pairs(ItemMasterList) do
	local catalog_item = {}

	catalog_item.ItemId = item_name
	catalog_item.CanBecomeCharacter = false
	catalog_item.IsStackable = props.can_stack == true
	catalog_item.IsTradable = false
	catalog_item.InitialLimitedEditionCount = 0
	catalog_item.IsLimitedEdition = false
	catalog_item.Consumable = {
		UsageCount = 1,
	}
	catalog_item.CustomData = props
	OfflineBackendCatalogItems[#OfflineBackendCatalogItems + 1] = catalog_item
	OfflineBackendCatalogItemsById[item_name] = catalog_item
end

function grant_item_to_user(item_id, custom_data)
	local inventory_items = OfflineBackendSaveData.items
	local catalog_item = OfflineBackendCatalogItemsById[item_id]

	if not catalog_item then
		print("[OfflineBackend] Granting item to failed. ItemMasterList has no item with id:", item_id)

		return nil
	end

	local is_stackable = catalog_item.IsStackable
	local catalog_custom_data = catalog_item.CustomData
	local bundle = catalog_custom_data and catalog_custom_data.bundle
	local consumable = catalog_item.consumable
	local item
	local items = {}

	if is_stackable then
		for i = 1, #inventory_items do
			local inventory_item = inventory_items[i]

			if inventory_item.ItemId == item_id then
				item = inventory_item
				item.RemainingUses = item.RemainingUses + 1

				break
			end
		end
	elseif bundle then
		local currency_data = bundle.BundledVirtualCurrencies

		if currency_data then
			for currency, amount in pairs(currency_data) do
				local request = {
					VirtualCurrency = currency,
					Amount = amount,
				}

				server_api.AddUserVirtualCurrency(request)
			end
		end

		local bundled_items = bundle.BundledItems

		if bundled_items then
			for i = 1, #bundled_items do
				local sub_items = grant_item_to_user(bundled_items[i])

				table.append(items, sub_items)
			end
		end
	end

	if consumable then
		print(string.format("[OfflineBackend] Item %q was consumed", catalog_item.name))

		return nil
	end

	if not item then
		item = {
			RemainingUses = 1,
			ItemInstanceId = guid(),
			ItemId = item_id,
			CustomData = custom_data,
		}
		inventory_items[#inventory_items + 1] = item
	end

	if #items > 0 then
		for i = 1, #items do
			items[i].BundleParent = item.ItemInstanceId
		end
	end

	table.insert(items, 1, item)

	return items
end

server_api.GetTitleInternalData = function (request)
	local keys = request.Keys
	local result = {}

	for i = 1, #keys do
		local key = keys[i]

		result[key] = OfflineBackendTitleInternalData[key]
	end

	return {
		Data = table.clone(result),
	}
end

server_api.GetCatalogItems = function (request)
	return {
		Catalog = table.clone(OfflineBackendCatalogItems),
	}
end

server_api.GetAllUsersCharacters = function (request)
	return {
		Characters = table.clone(OfflineBackendSaveData.characters),
	}
end

server_api.GetCharacterReadOnlyData = function (request)
	local characters = OfflineBackendSaveData.characters
	local character_id = request.CharacterId

	for i = 1, #characters do
		local character = characters[i]

		if character.CharacterId == character_id then
			return {
				CharacterId = character_id,
				Data = table.clone(character.ReadOnlyData),
			}
		end
	end
end

server_api.GetUserInventory = function (request)
	return {
		Inventory = table.clone(OfflineBackendSaveData.items),
		VirtualCurrency = table.clone(OfflineBackendSaveData.currencies),
	}
end

server_api.GetUserInternalData = function (request)
	local user_internal_data = OfflineBackendSaveData.user_internal_data
	local keys = request.Keys
	local result = {}

	for i = 1, #keys do
		local key = keys[i]

		result[key] = user_internal_data[key]
	end

	return {
		Data = table.clone(result),
	}
end

server_api.GetUserReadOnlyData = function (request)
	local user_read_only_data = OfflineBackendSaveData.user_read_only_data
	local keys = request.Keys
	local result = {}

	for i = 1, #keys do
		local key = keys[i]

		result[key] = user_read_only_data[key]
	end

	return {
		Data = table.clone(result),
	}
end

server_api.GetUserData = function (request)
	local user_data = OfflineBackendSaveData.user_data
	local keys = request.Keys

	if not keys then
		return {
			Data = table.clone(user_data),
		}
	end

	local result = {}

	for i = 1, #keys do
		local key = keys[i]

		result[key] = user_data[key]
	end

	return {
		Data = table.clone(result),
	}
end

server_api.GetPlayerStatistics = function (request)
	local player_statistics = OfflineBackendSaveData.player_statistics
	local statistic_names = request.StatisticNames
	local result = {}

	if not statistic_names then
		result = player_statistics
	else
		for i = 1, #statistic_names do
			local name = statistic_names[i]

			for j = 1, #player_statistics do
				local stat = player_statistics[j]

				if name == stat.StatisticName then
					result[#result + 1] = stat

					break
				end
			end
		end
	end

	return {
		Statistics = table.clone(result),
	}
end

server_api.GrantCharacterToUser = function (request)
	local characters = OfflineBackendSaveData.characters

	characters[#characters + 1] = {
		CharacterId = guid(),
		CharacterName = request.CharacterName,
		CharacterType = request.CharacterType,
		ReadOnlyData = {},
	}
end

server_api.GrantItemsToUser = function (request)
	local item_ids = request.ItemIds
	local granted_items = {}
	local uses_incremented_by = {}

	for i = 1, #item_ids do
		local item_id = item_ids[i]
		local custom_data = {}
		local items = grant_item_to_user(item_id, custom_data)

		if items then
			for j = 1, #items do
				local item = items[j]

				granted_items[item.ItemInstanceId] = item
				uses_incremented_by[item.ItemInstanceId] = (uses_incremented_by[item.ItemInstanceId] or 0) + 1
			end
		end
	end

	local item_grant_results = {}

	for item_instance_id, item in pairs(granted_items) do
		local result = table.clone(item)

		result.Result = true
		result.UsesIncrementedBy = uses_incremented_by[item_instance_id]
		item_grant_results[#item_grant_results + 1] = result
	end

	return {
		ItemGrantResults = item_grant_results,
	}
end

server_api.GrantItemsToUsers = function (request)
	local item_grants = request.ItemGrants
	local granted_items = {}
	local uses_incremented_by = {}

	for i = 1, #item_grants do
		local grant = item_grants[i]
		local item_id = grant.ItemId
		local custom_data = grant.Data or {}
		local items = grant_item_to_user(item_id, custom_data)

		if items then
			for j = 1, #items do
				local item = items[j]

				granted_items[item.ItemInstanceId] = item
				uses_incremented_by[item.ItemInstanceId] = (uses_incremented_by[item.ItemInstanceId] or 0) + 1
			end
		end
	end

	local item_grant_results = {}

	for item_instance_id, item in pairs(granted_items) do
		local result = table.clone(item)

		result.Result = true
		result.UsesIncrementedBy = uses_incremented_by[item_instance_id]
		item_grant_results[#item_grant_results + 1] = result
	end

	return {
		ItemGrantResults = item_grant_results,
	}
end

server_api.UpdateUserInternalData = function (request)
	local user_internal_data = OfflineBackendSaveData.user_internal_data
	local data = request.Data

	for key, value in pairs(data) do
		assert_or_print_exception(ALLOWED_DATA_TYPES[type(value)], "Tried to set invalid data type '%s' for UserInternalData key '%s'", type(value), key)

		user_internal_data[key] = {
			Value = value,
		}
	end
end

server_api.UpdateUserReadOnlyData = function (request)
	local user_read_only_data = OfflineBackendSaveData.user_read_only_data
	local data = request.Data

	for key, value in pairs(data) do
		assert_or_print_exception(ALLOWED_DATA_TYPES[type(value)], "Tried to set invalid data type '%s' for UserReadOnlyData key '%s'", type(value), key)

		user_read_only_data[key] = {
			Value = value,
		}
	end
end

server_api.UpdateUserData = function (request)
	local user_data = OfflineBackendSaveData.user_data
	local data = request.Data

	for key, value in pairs(data) do
		assert_or_print_exception(ALLOWED_DATA_TYPES[type(value)], "Tried to set invalid data type '%s' for UserData key '%s'", type(value), key)

		user_data[key] = {
			Value = value,
		}
	end
end

server_api.UpdatePlayerStatistics = function (request)
	local player_statistics = OfflineBackendSaveData.player_statistics
	local stats_to_update = request.Statistics

	for i = 1, #stats_to_update do
		local update_stat = stats_to_update[i]
		local name = update_stat.StatisticName
		local value = update_stat.Value
		local found = false

		for j = 1, #player_statistics do
			local stat = player_statistics[j]

			if name == stat.StatisticName then
				stat.Value = value
				found = true

				break
			end
		end

		if not found then
			player_statistics[#player_statistics + 1] = {
				StatisticName = name,
				Value = value,
			}
		end
	end
end

server_api.UpdateCharacterReadOnlyData = function (request)
	local characters = OfflineBackendSaveData.characters
	local character_id = request.CharacterId
	local data = request.Data
	local keys_to_remove = request.KeysToRemove

	for i = 1, #characters do
		local character = characters[i]

		if character.CharacterId == character_id then
			local character_read_only_data = character.ReadOnlyData

			if data then
				for key, value in pairs(data) do
					character_read_only_data[key] = {
						Value = value,
					}
				end
			end

			if keys_to_remove then
				for j = 1, #keys_to_remove do
					local key = keys_to_remove[j]

					character_read_only_data[key] = nil
				end
			end

			break
		end
	end
end

server_api.UpdateUserInventoryItemCustomData = function (request)
	local inventory_items = OfflineBackendSaveData.items
	local item_instance_id = request.ItemInstanceId
	local data = request.Data
	local keys_to_remove = request.KeysToRemove

	for i = 1, #inventory_items do
		local item = inventory_items[i]

		if item_instance_id == item.ItemInstanceId then
			local custom_data = item.CustomData

			if data then
				for key, value in pairs(data) do
					custom_data[key] = value
				end
			end

			if keys_to_remove then
				for j = 1, #keys_to_remove do
					local key = keys_to_remove[j]

					custom_data[key] = nil
				end
			end
		end
	end
end

server_api.RevokeInventoryItems = function (request)
	local inventory_items = OfflineBackendSaveData.items
	local items_to_revoke = request.Items

	for i = 1, #items_to_revoke do
		local revoke_item = items_to_revoke[i]
		local revoke_item_instance_id = revoke_item.ItemInstanceId

		for j = 1, #inventory_items do
			local item = inventory_items[j]

			if revoke_item_instance_id == item.ItemInstanceId then
				table.remove(inventory_items, j)

				break
			end
		end
	end
end

server_api.ConsumeItem = function (request)
	local inventory_items = OfflineBackendSaveData.items
	local item_instance_id = request.ItemInstanceId
	local consume_count = request.ConsumeCount

	for i = 1, #inventory_items do
		local item = inventory_items[i]

		if item_instance_id == item.ItemInstanceId then
			local new_remaining_uses = math.max(item.RemainingUses - consume_count, 0)

			if new_remaining_uses == 0 then
				table.remove(inventory_items, i)
			else
				item.RemainingUses = new_remaining_uses
			end

			return {
				ItemInstanceId = item_instance_id,
				RemainingUses = new_remaining_uses,
			}
		end
	end
end

server_api.ModifyItemUses = function (request)
	local inventory_items = OfflineBackendSaveData.items
	local item_instance_id = request.ItemInstanceId
	local uses_to_add = request.UsesToAdd

	for i = 1, #inventory_items do
		local item = inventory_items[i]

		if item_instance_id == item.ItemInstanceId then
			local new_remaining_uses = math.max(item.RemainingUses + uses_to_add, 0)

			if new_remaining_uses == 0 then
				table.remove(inventory_items, i)
			else
				item.RemainingUses = new_remaining_uses
			end

			return {
				ItemInstanceId = item_instance_id,
				RemainingUses = new_remaining_uses,
			}
		end
	end
end

server_api.ExecuteCloudScript = function (request)
	local func_name = request.FunctionName
	local func_param = request.FunctionParameter
	local func = cloudscript[func_name]

	fassert(func, string.format("[OfflineBackend] Cloudscript is missing function %q", func_name))

	local func_result = func(func_param)
	local result = {
		FunctionResult = func_result,
	}

	return result
end

server_api.WritePlayerEvent = function (request)
	table.dump(request, "[OfflineBackend] PlayerEvent", 10)
end

server_api.AddUserVirtualCurrency = function (request)
	local currency_code = request.VirtualCurrency
	local add_amount = request.Amount
	local currencies = OfflineBackendSaveData.currencies
	local current_amount = currencies[currency_code]
	local new_amount = current_amount + add_amount

	currencies[currency_code] = new_amount

	return {
		Balance = new_amount,
	}
end

server_api.SubtractUserVirtualCurrency = function (request)
	local currency_code = request.VirtualCurrency
	local subtract_amount = request.Amount
	local currencies = OfflineBackendSaveData.currencies
	local current_amount = currencies[currency_code]
	local new_amount = math.max(current_amount - subtract_amount, 0)

	currencies[currency_code] = new_amount

	return {
		Balance = new_amount,
	}
end

server_api.GetStoreItems = function (request)
	local store_id = request.StoreId
	local stores_data = OfflineBackendTitleInternalData.Store
	local store_result = EMPTY_TABLE

	for _, store_data in ipairs(stores_data) do
		if store_data.StoreId == store_id then
			store_result = store_data

			break
		end
	end

	return store_result
end

server_api.PurchaseItem = function (request)
	local currency_request = {
		VirtualCurrency = request.VirtualCurrency,
		Amount = request.Price,
	}

	server_api.SubtractUserVirtualCurrency(currency_request)

	local item_id = request.ItemId
	local item_request = {
		ItemIds = {
			item_id,
		},
	}
	local results = server_api.GrantItemsToUser(item_request)
	local item_grant_results = results.ItemGrantResults

	for i = 1, #item_grant_results do
		if not item_grant_results[i].BundleParent then
			item_grant_results[i].UnitCurrency = request.VirtualCurrency
			item_grant_results[i].UnitPrice = request.Price

			break
		end
	end

	return {
		Items = item_grant_results,
	}
end

server_api.GetCatalogItemsLookup = function (request)
	return table.clone(OfflineBackendCatalogItemsById)
end

local function login_offline_mode(request, cb)
	local save_data = OfflineBackendSaveData
	local new_character_data = save_data.user_read_only_data.characters_data and cjson.decode(save_data.user_read_only_data.characters_data.Value) or {}
	local user_read_only_data = {}

	for k, v in pairs(save_data.user_read_only_data) do
		local value_type = type(v.Value)

		if value_type ~= "string" then
			user_read_only_data[k] = {
				Value = cjson.encode(v.Value),
			}
		else
			user_read_only_data[k] = {
				Value = v.Value,
			}
		end
	end

	local user_data = {}

	for k, v in pairs(save_data.user_data) do
		local value_type = type(v.Value)

		if value_type ~= "string" then
			user_data[k] = {
				Value = cjson.encode(v.Value),
			}
		else
			user_data[k] = {
				Value = v.Value,
			}
		end
	end

	local result = {
		SessionTicket = "",
		InfoResultPayload = {
			UserReadOnlyData = user_read_only_data,
			UserData = user_data,
			TitleData = table.clone(OfflineBackendTitleData),
		},
		NewlyCreated = #save_data.characters == 0 and table.size(new_character_data) == 0,
		SettingsForUser = {},
	}

	cb(result)
end

local endpoints = {
	POST = {
		["playfabapi.com/Client/LoginWithXbox"] = login_offline_mode,
		["playfabapi.com/Client/LoginWithPSN"] = login_offline_mode,
		["playfabapi.com/Client/LoginWithSteam"] = login_offline_mode,
		["playfabapi.com/Client/ExecuteCloudScript"] = function (request, cb)
			local response = server_api.ExecuteCloudScript(request)

			cb(response or EMPTY_TABLE)
		end,
		["playfabapi.com/Client/GetUserInventory"] = function (request, cb)
			local response = server_api.GetUserInventory(request)

			cb(response or EMPTY_TABLE)
		end,
		["playfabapi.com/Client/GetAllUsersCharacters"] = function (request, cb)
			local response = server_api.GetAllUsersCharacters(request)

			cb(response or EMPTY_TABLE)
		end,
		["playfabapi.com/Client/GetCharacterReadOnlyData"] = function (request, cb)
			local response = server_api.GetCharacterReadOnlyData(request)

			cb(response or EMPTY_TABLE)
		end,
		["playfabapi.com/Client/GetUserReadOnlyData"] = function (request, cb)
			local response = server_api.GetUserReadOnlyData(request)

			cb(response or EMPTY_TABLE)
		end,
		["playfabapi.com/Client/GetUserData"] = function (request, cb)
			local response = server_api.GetUserData(request)

			cb(response or EMPTY_TABLE)
		end,
		["playfabapi.com/Client/UpdateUserData"] = function (request, cb)
			local response = server_api.UpdateUserData(request)

			cb(response or EMPTY_TABLE)
		end,
		["playfabapi.com/Client/GetStoreItems"] = function (request, cb)
			local response = server_api.GetStoreItems(request)

			cb(response or EMPTY_TABLE)
		end,
		["playfabapi.com/Client/PurchaseItem"] = function (request, cb)
			local response = server_api.PurchaseItem(request)

			cb(response or EMPTY_TABLE)
		end,
		["playfabapi.com/Client/GetAccountInfo"] = function (request, cb)
			cb({
				AccountInfo = EMPTY_TABLE,
			})
		end,
		["playfabapi.com/Client/LinkCustomID"] = function (request, cb)
			cb(EMPTY_TABLE)
		end,
	},
}

return {
	endpoints = endpoints,
	server_api = server_api,
}
