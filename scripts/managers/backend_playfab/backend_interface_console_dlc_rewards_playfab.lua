-- chunkname: @scripts/managers/backend_playfab/backend_interface_console_dlc_rewards_playfab.lua

local PlayFabClientApi = require("PlayFab.PlayFabClientApi")

BackendInterfaceConsoleDlcRewardsPlayfab = class(BackendInterfaceConsoleDlcRewardsPlayfab)

BackendInterfaceConsoleDlcRewardsPlayfab.init = function (self, backend_mirror)
	self._backend_mirror = backend_mirror
end

BackendInterfaceConsoleDlcRewardsPlayfab.ready = function (self)
	return true
end

BackendInterfaceConsoleDlcRewardsPlayfab.update = function (self, dt)
	return
end

BackendInterfaceConsoleDlcRewardsPlayfab.reward_claimed = function (self, reward_id)
	local mirror = self._backend_mirror
	local claimed_rewards = mirror:get_claimed_console_dlc_rewards()

	return claimed_rewards[reward_id]
end

BackendInterfaceConsoleDlcRewardsPlayfab.claim_reward = function (self, reward_id, external_cb)
	local request = {
		FunctionName = "generateConsoleDlcRewards",
		FunctionParameter = {
			reward_id = reward_id,
		},
	}
	local request_cb = callback(self, "claim_reward_request_cb", external_cb)
	local request_queue = self._backend_mirror:request_queue()

	request_queue:enqueue(request, request_cb, false)
end

BackendInterfaceConsoleDlcRewardsPlayfab.claim_reward_request_cb = function (self, external_cb, result)
	if result.Error then
		table.dump(result, "", 5)
		fassert(false, "claim_reward_request_cb: it failed!")
	else
		local function_result = result.FunctionResult

		if not function_result then
			Managers.backend:playfab_api_error(result)

			return
		end

		local error_message = function_result.error_message
		local reward_id = function_result.reward_id

		if error_message then
			print(string.format("[BackendInterfaceConsoleDlcRewardsPlayfab] Error when claiming reward %s: %s", reward_id, error_message))

			if external_cb then
				external_cb(false)
			end
		else
			local items = function_result.items
			local presentation_text = function_result.presentation_text
			local backend_mirror = self._backend_mirror

			if items then
				for i = 1, #items do
					local item = items[i]
					local backend_id = item.ItemInstanceId
					local amount = item.UsesIncrementedBy or 1

					backend_mirror:add_item(backend_id, item)
				end
			end

			local new_cosmetics = function_result.new_cosmetics

			if new_cosmetics then
				for i = 1, #new_cosmetics do
					backend_mirror:add_item(nil, {
						ItemId = new_cosmetics[i],
					})
				end
			end

			backend_mirror:set_console_dlc_reward_claimed(reward_id, true)

			if external_cb then
				external_cb(true, items, presentation_text)
			end
		end
	end
end

BackendInterfaceConsoleDlcRewardsPlayfab.remove_reward = function (self, reward_id, external_cb)
	local request = {
		FunctionName = "removeConsoleDlcRewards",
		FunctionParameter = {
			reward_id = reward_id,
		},
	}
	local request_cb = callback(self, "remove_reward_request_cb", external_cb)
	local request_queue = self._backend_mirror:request_queue()

	request_queue:enqueue(request, request_cb, false)
end

BackendInterfaceConsoleDlcRewardsPlayfab.remove_reward_request_cb = function (self, external_cb, result)
	if result.Error then
		table.dump(result, "", 5)
		fassert(false, "remove_reward_request_cb: it failed!")
	else
		local function_result = result.FunctionResult

		if not function_result then
			Managers.backend:playfab_api_error(result)

			return
		end

		local error_message = function_result.error_message
		local reward_id = function_result.reward_id

		if error_message then
			print(string.format("[BackendInterfaceConsoleDlcRewardsPlayfab] Error when removing reward %s: %s", reward_id, error_message))

			if external_cb then
				external_cb(false)
			end
		else
			if reward_id then
				local remaining_uses = function_result.remaining_uses
				local backend_mirror = self._backend_mirror

				for backend_id, amount in pairs(remaining_uses) do
					if amount > 0 then
						backend_mirror:update_item_field(backend_id, "RemainingUses", amount)
					else
						backend_mirror:remove_item(backend_id)
					end
				end

				backend_mirror:set_console_dlc_reward_claimed(reward_id, false)
			end

			local removed_cosmetics = function_result.removed_cosmetics

			if removed_cosmetics then
				local backend_mirror = self._backend_mirror

				for i = 1, #removed_cosmetics do
					backend_mirror:remove_item(removed_cosmetics[i])
				end
			end

			if external_cb then
				external_cb(true)
			end
		end
	end
end
