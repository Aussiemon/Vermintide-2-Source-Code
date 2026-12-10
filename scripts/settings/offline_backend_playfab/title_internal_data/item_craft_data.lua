-- chunkname: @scripts/settings/offline_backend_playfab/title_internal_data/item_craft_data.lua

OfflineBackendTitleInternalData.item_craft_data = {
	rarity_from_rarity_material = {
		crafting_material_dust_1 = "common",
		crafting_material_dust_2 = "rare",
		crafting_material_dust_3 = "exotic",
		crafting_material_dust_4 = "unique",
	},
	rarity_weights = {
		{
			name = "plentiful",
			level_constraints = {
				1,
				10,
			},
			weight_constraints = {
				8,
				1,
			},
		},
		{
			name = "common",
			level_constraints = {
				3,
				10,
			},
			weight_constraints = {
				2.5,
				4,
			},
		},
		{
			name = "rare",
			level_constraints = {
				7,
				15,
			},
			weight_constraints = {
				0.05,
				5,
			},
		},
		{
			name = "exotic",
			level_constraints = {
				10,
				20,
			},
			weight_constraints = {
				0.05,
				0.75,
			},
		},
	},
	rarity_upgrades = {
		common = "rare",
		exotic = "unique",
		plentiful = "common",
		rare = "exotic",
	},
	recipies = {
		craft_random = {
			crafting_materials = {
				crafting_material_scrap = 10,
			},
		},
		craft_weapon = {
			crafting_materials = {
				crafting_material_scrap = 10,
				crafting_material_weapon = 1,
			},
			equipment = {
				slot_type = {
					"ranged",
					"melee",
				},
			},
		},
		craft_jewellery = {
			crafting_materials = {
				crafting_material_jewellery = 1,
				crafting_material_scrap = 10,
			},
			equipment = {
				slot_type = {
					"necklace",
					"ring",
					"trinket",
				},
			},
		},
		reroll_properties = {
			crafting_materials = {
				crafting_material_dust_1 = 1,
				crafting_material_dust_2 = 1,
			},
			equipment = {
				rarity = {
					"common",
					"rare",
					"exotic",
					"unique",
				},
			},
		},
		reroll_traits = {
			crafting_materials = {
				crafting_material_dust_3 = 1,
			},
			equipment = {
				rarity = {
					"exotic",
					"unique",
				},
			},
		},
		salvage = {
			equipment = {
				rarity = {
					"plentiful",
					"common",
					"rare",
					"exotic",
					"unique",
				},
			},
		},
		upgrade_item = {
			common = {
				crafting_materials = {
					crafting_material_dust_1 = 2,
					crafting_material_scrap = 10,
				},
				equipment = {
					rarity = {
						"plentiful",
					},
				},
			},
			rare = {
				crafting_materials = {
					crafting_material_dust_2 = 2,
					crafting_material_scrap = 15,
				},
				equipment = {
					rarity = {
						"common",
					},
				},
			},
			exotic = {
				crafting_materials = {
					crafting_material_dust_3 = 2,
					crafting_material_scrap = 20,
				},
				equipment = {
					rarity = {
						"rare",
					},
				},
			},
			unique = {
				crafting_materials = {
					crafting_material_dust_4 = 5,
				},
				equipment = {
					rarity = {
						"exotic",
					},
				},
			},
		},
		downgrade_material = {
			crafting_material_dust_3 = {
				recipe = {
					crafting_materials = {
						crafting_material_dust_3 = 10,
					},
				},
				result = {
					{
						amount = 20,
						name = "crafting_material_dust_2",
					},
				},
			},
			crafting_material_dust_2 = {
				recipe = {
					crafting_materials = {
						crafting_material_dust_2 = 10,
					},
				},
				result = {
					{
						amount = 20,
						name = "crafting_material_dust_1",
					},
				},
			},
		},
	},
}
