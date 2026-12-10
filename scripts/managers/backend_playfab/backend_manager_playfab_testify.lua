-- chunkname: @scripts/managers/backend_playfab/backend_manager_playfab_testify.lua

local clear_inventory_state
local BackendManagerPlayFabTestify = {
	clear_backend_inventory = function (backend_manager_playfab, slot_types)
		if not clear_inventory_state then
			fassert(slot_types or GameSettingsDevelopment.use_offline_backend, "[Testify] clear_backend_inventory without slot types needs -use-local-backend")

			local backend_mirror = backend_manager_playfab:get_backend_mirror()

			if not backend_mirror or not backend_mirror:ready() then
				return Testify.RETRY
			end

			clear_inventory_state = "clearing"

			local items_interface = backend_manager_playfab:get_interface("items")

			backend_mirror:snippet_clear_inventory(slot_types, function (num_revoked_items)
				printf("[Testify] Revoked %d backend items", num_revoked_items)
				items_interface:make_dirty()

				clear_inventory_state = "saving"

				Managers.save:auto_save(SaveFileName, SaveData, function ()
					clear_inventory_state = "saved"
				end)
			end)

			return Testify.RETRY
		elseif clear_inventory_state ~= "saved" then
			return Testify.RETRY
		end

		clear_inventory_state = nil
	end,
	request_magic_weapons_for_career = function (backend_manager_playfab, career_name)
		local items = backend_manager_playfab:get_interface("items"):get_all_backend_items()

		return table.filter(items, function (item)
			local is_weapon = item.data.slot_type == "melee" or item.data.slot_type == "ranged"
			local is_magic = item.data.rarity == "magic"
			local can_wield = table.contains(item.data.can_wield, career_name)

			return is_weapon and can_wield and is_magic
		end)
	end,
	request_non_magic_weapons_for_career = function (backend_manager_playfab, career_name)
		local items = backend_manager_playfab:get_interface("items"):get_all_backend_items()

		return table.filter(items, function (item)
			local is_weapon = item.data.slot_type == "melee" or item.data.slot_type == "ranged"
			local is_magic = item.data.rarity == "magic"
			local can_wield = table.contains(item.data.can_wield, career_name)

			return is_weapon and can_wield and not is_magic
		end)
	end,
	wait_for_playfab_response = function (backend_manager_playfab, cloudscript_function)
		return Testify.RETRY
	end,
}

return BackendManagerPlayFabTestify
