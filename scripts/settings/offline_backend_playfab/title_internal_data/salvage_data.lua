-- chunkname: @scripts/settings/offline_backend_playfab/title_internal_data/salvage_data.lua

OfflineBackendTitleInternalData.salvage_data = {
	materials_from_rarity = {
		plentiful = {
			{
				amount = 1,
				name = "crafting_material_scrap",
			},
		},
		common = {
			{
				amount = 2,
				name = "crafting_material_scrap",
			},
			{
				amount = 1,
				name = "crafting_material_dust_1",
			},
			{
				amount = 1,
				chance = 0.5,
				name = "crafting_material_dust_1",
			},
		},
		rare = {
			{
				amount = 3,
				name = "crafting_material_scrap",
			},
			{
				amount = 1,
				name = "crafting_material_dust_2",
			},
			{
				amount = 1,
				chance = 0.5,
				name = "crafting_material_dust_2",
			},
		},
		exotic = {
			{
				amount = 4,
				name = "crafting_material_scrap",
			},
			{
				amount = 1,
				name = "crafting_material_dust_3",
			},
			{
				amount = 1,
				chance = 0.5,
				name = "crafting_material_dust_3",
			},
		},
		unique = {
			{
				amount = 5,
				name = "crafting_material_scrap",
			},
			{
				amount = 1,
				name = "crafting_material_dust_4",
			},
		},
	},
	materials_from_slot_type = {
		melee = {
			{
				amount = 1,
				chance = 0.3,
				name = "crafting_material_weapon",
			},
		},
		ring = {
			{
				amount = 1,
				chance = 0.3,
				name = "crafting_material_jewellery",
			},
		},
		necklace = {
			{
				amount = 1,
				chance = 0.3,
				name = "crafting_material_jewellery",
			},
		},
		trinket = {
			{
				amount = 1,
				chance = 0.3,
				name = "crafting_material_jewellery",
			},
		},
		ranged = {
			{
				amount = 1,
				chance = 0.3,
				name = "crafting_material_weapon",
			},
		},
		hat = {
			{
				amount = 10,
				name = "crafting_material_scrap",
			},
			{
				amount = 5,
				name = "crafting_material_dust_1",
			},
			{
				amount = 5,
				name = "crafting_material_dust_2",
			},
			{
				amount = 5,
				name = "crafting_material_dust_3",
			},
		},
		skin = {
			{
				amount = 10,
				name = "crafting_material_scrap",
			},
			{
				amount = 5,
				name = "crafting_material_dust_1",
			},
			{
				amount = 5,
				name = "crafting_material_dust_2",
			},
			{
				amount = 5,
				name = "crafting_material_dust_3",
			},
		},
	},
}
