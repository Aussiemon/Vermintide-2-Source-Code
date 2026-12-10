-- chunkname: @scripts/settings/offline_backend_playfab/title_internal_data/store_login_reward_settings.lua

OfflineBackendTitleInternalData.store_login_reward_settings = {
	fallback = {
		cooldown_in_ms = 86400000,
		start_timestamp = 0,
		type = "personal_time_strike",
		rewards = {
			{
				{
					amount = 5,
					currency_code = "SM",
					reward_type = "currency",
				},
			},
			{
				{
					amount = 20,
					currency_code = "SM",
					reward_type = "currency",
				},
			},
			{
				{
					amount = 5,
					currency_code = "SM",
					reward_type = "currency",
				},
				{
					item_id = "loot_chest_03_03",
					reward_type = "loot_chest",
				},
			},
			{
				{
					amount = 5,
					currency_code = "SM",
					reward_type = "currency",
				},
			},
			{
				{
					amount = 25,
					currency_code = "SM",
					reward_type = "currency",
				},
			},
			{
				{
					amount = 5,
					currency_code = "SM",
					reward_type = "currency",
				},
				{
					item_id = "loot_chest_02_06",
					reward_type = "loot_chest",
				},
			},
			{
				{
					amount = 25,
					currency_code = "SM",
					reward_type = "currency",
				},
				{
					item_id = "level_chest",
					reward_type = "loot_chest",
				},
			},
			{
				{
					amount = 5,
					currency_code = "SM",
					reward_type = "currency",
				},
			},
		},
	},
}
