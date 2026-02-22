-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = game:GetService("RunService"):IsStudio();
return {
    Packs = table.freeze({
        Normal = {
            DisplayName = "Normal Seed Pack", 
            Items = {
                {
                    Type = "Seed", 
                    RewardId = "Pumpkin", 
                    Chance = 20
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Watermelon", 
                    Chance = 20
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Peach", 
                    Chance = 20
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Raspberry", 
                    Chance = 15
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Dragon Fruit", 
                    Chance = 15
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Cactus", 
                    Chance = 5
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Pineapple", 
                    Chance = 5
                }
            }
        }, 
        Exotic = {
            DisplayName = "Exotic Seed Pack", 
            EndTime = DateTime.fromUniversalTime(2025, 5, 3, 14), 
            Items = {
                {
                    Type = "Seed", 
                    RewardId = "Papaya", 
                    Icon = "rbxassetid://137358951402692", 
                    Chance = 25
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Banana", 
                    Icon = "rbxassetid://118516260773130", 
                    Chance = 25
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Passionfruit", 
                    Icon = "rbxassetid://139621938553116", 
                    Chance = 25
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Soul Fruit", 
                    Icon = "rbxassetid://111245465505679", 
                    Chance = 15
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Cursed Fruit", 
                    Icon = "rbxassetid://89675695188581", 
                    Chance = 10
                }
            }
        }, 
        SeedSackBasic = {
            DisplayName = "Basic Seed Pack", 
            Items = {
                {
                    Type = "Seed", 
                    RewardId = "Raspberry", 
                    Icon = "rbxassetid://86654246455569", 
                    Chance = 25, 
                    RemoveChance = true
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Cranberry", 
                    Icon = "rbxassetid://84025739268823", 
                    Chance = 25, 
                    RemoveChance = true
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Durian", 
                    Icon = "rbxassetid://80039191190165", 
                    Chance = 20, 
                    RemoveChance = true
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Eggplant", 
                    Icon = "rbxassetid://121511136640913", 
                    Chance = 15, 
                    RemoveChance = true
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Lotus", 
                    Icon = "rbxassetid://104511535272743", 
                    Chance = 10, 
                    RemoveChance = true
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Venus Fly Trap", 
                    Icon = "rbxassetid://139210236985330", 
                    Chance = 4, 
                    RemoveChance = true
                }, 
                {
                    Type = "Pack", 
                    DisplayName = "Rainbow Sack", 
                    RewardId = "RainbowSeedSackBasic", 
                    Icon = "rbxassetid://102551065819622", 
                    Chance = 1, 
                    RemoveChance = true
                }
            }
        }, 
        SeedSackPremium = {
            DisplayName = "Premium Seed Pack", 
            Items = {
                {
                    Type = "Seed", 
                    RewardId = "Cranberry", 
                    Icon = "rbxassetid://84025739268823", 
                    Chance = 25
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Durian", 
                    Icon = "rbxassetid://80039191190165", 
                    Chance = 25
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Eggplant", 
                    Icon = "rbxassetid://121511136640913", 
                    Chance = 25
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Lotus", 
                    Icon = "rbxassetid://104511535272743", 
                    Chance = 15
                }, 
                {
                    Type = "Seed", 
                    RewardId = "Venus Fly Trap", 
                    Icon = "rbxassetid://139210236985330", 
                    Chance = 8
                }, 
                {
                    Type = "Pack", 
                    DisplayName = "Rainbow Sack", 
                    RewardId = "RainbowSeedSackPremium", 
                    Icon = "rbxassetid://102551065819622", 
                    Chance = 2
                }
            }
        }, 
        RainbowSeedSackBasic = {
            DisplayName = "Rainbow Basic Seed Pack", 
            Items = {
                {
                    Type = "RainbowSeed", 
                    RewardId = "Cranberry", 
                    Icon = "rbxassetid://84025739268823", 
                    Chance = 25, 
                    RemoveChance = true
                }, 
                {
                    Type = "RainbowSeed", 
                    RewardId = "Durian", 
                    Icon = "rbxassetid://80039191190165", 
                    Chance = 25, 
                    RemoveChance = true
                }, 
                {
                    Type = "RainbowSeed", 
                    RewardId = "Eggplant", 
                    Icon = "rbxassetid://121511136640913", 
                    Chance = 25, 
                    RemoveChance = true
                }, 
                {
                    Type = "RainbowSeed", 
                    RewardId = "Lotus", 
                    Icon = "rbxassetid://104511535272743", 
                    Chance = 15, 
                    RemoveChance = true
                }, 
                {
                    Type = "RainbowSeed", 
                    RewardId = "Venus Fly Trap", 
                    Icon = "rbxassetid://139210236985330", 
                    Chance = 10, 
                    RemoveChance = true
                }
            }
        }, 
        RainbowSeedSackPremium = {
            DisplayName = "Rainbow Premium Seed Pack", 
            Items = {
                {
                    Type = "RainbowSeed", 
                    RewardId = "Cranberry", 
                    Icon = "rbxassetid://84025739268823", 
                    Chance = 25
                }, 
                {
                    Type = "RainbowSeed", 
                    RewardId = "Durian", 
                    Icon = "rbxassetid://80039191190165", 
                    Chance = 25
                }, 
                {
                    Type = "RainbowSeed", 
                    RewardId = "Eggplant", 
                    Icon = "rbxassetid://121511136640913", 
                    Chance = 25
                }, 
                {
                    Type = "RainbowSeed", 
                    RewardId = "Lotus", 
                    Icon = "rbxassetid://104511535272743", 
                    Chance = 15
                }, 
                {
                    Type = "RainbowSeed", 
                    RewardId = "Venus Fly Trap", 
                    Icon = "rbxassetid://139210236985330", 
                    Chance = 10
                }
            }
        }
    }), 
    GetTextDisplayForItem = function(_, v2) --[[ Line: 304 ]] --[[ Name: GetTextDisplayForItem ]]
        if v2.DisplayName then
            return v2.DisplayName;
        else
            return v2.RewardId;
        end;
    end
};