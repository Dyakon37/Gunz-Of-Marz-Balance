require("Items/ProceduralDistributions")
require("Vehicles/VehicleDistributions")
require("Items/Distribution_BagsAndContainers")
require("Definitions/AttachedWeaponDefinitions")

local pd = ProceduralDistributions.list
local vd = VehicleDistributions
local bd = BagsAndContainers

local Distribution = require("Distribution/Functions.lua")
local tables = { ProceduralDistributions.list, VehicleDistributions, SuburbsDistributions, BagsAndContainers }

local lootMultiplier = 1

local function isWeaponItem(itemFullType)
    if itemFullType == "MarzGuns.DEAGLE" then return true end
    if string.find(itemFullType, "^MarzGuns%..*_Spawner$") then
        if string.find(itemFullType, "Optics") or
           string.find(itemFullType, "Light_Laser") or
           string.find(itemFullType, "Muzzle") or
           string.find(itemFullType, "Foregrip") or
           string.find(itemFullType, "Suppressor") or
           string.find(itemFullType, "Bayonet") or
           string.find(itemFullType, "Attachment") or
           string.find(itemFullType, "Magazine") or
           string.find(itemFullType, "Ordnance") then
            return false
        end
        return true
    end
    return false
end

local function isAttachmentItem(itemFullType)
    if string.find(itemFullType, "^MarzGuns%..*_Spawner$") then
        if string.find(itemFullType, "Optics") or
           string.find(itemFullType, "Light_Laser") or
           string.find(itemFullType, "Muzzle") or
           string.find(itemFullType, "Foregrip") or
           string.find(itemFullType, "Suppressor") or
           string.find(itemFullType, "Bayonet") or
           string.find(itemFullType, "Attachment") then
            return true
        end
    end
    return false
end

local function addItem(distName, itemFullType, weight, distro)
    local dist = distro[distName]
    if not dist or not dist.items then
        return
    end
    local finalWeight = weight * lootMultiplier
    if isWeaponItem(itemFullType) or isAttachmentItem(itemFullType) then
        finalWeight = finalWeight * 1.5
    end
    dist.items[#dist.items + 1] = itemFullType
    dist.items[#dist.items + 1] = finalWeight
end

local function injectNewWeapons()
    local sandbox = (SandboxVars and SandboxVars.MarzGuns) or {}

    lootMultiplier = tonumber(sandbox.LootMultiplier) or 1
    if lootMultiplier < 0 then lootMultiplier = 0 end

    local spawnHighCapMags = sandbox.SpawnHighCapMags
    if spawnHighCapMags == nil then spawnHighCapMags = true end

    local spawnExplosives = sandbox.SpawnExplosives == true

    local function addMag(distName, itemFullType, weight, distro)
        if not spawnHighCapMags then return end
        addItem(distName, itemFullType, weight, distro)
    end

    -- Оружейные магазины (равномерный микс всех категорий мода)
    addItem("GunStoreCases", "MarzGuns.World_Import_Rifle_Spawner", 8, pd)
    addItem("GunStoreCases", "MarzGuns.World_Russian_Rifle_Spawner", 8, pd)
    addItem("GunStoreCases", "MarzGuns.World_Short_SMG_Spawner", 8, pd)
    addItem("GunStoreCases", "MarzGuns.World_Oldies_Spawner", 8, pd)

    addItem("GunStoreGuns", "MarzGuns.World_Import_Rifle_Spawner", 8, pd)
    addItem("GunStoreGuns", "MarzGuns.World_Russian_Rifle_Spawner", 8, pd)
    addItem("GunStoreGuns", "MarzGuns.World_Army_Rifle_Spawner", 8, pd)
    addItem("GunStoreGuns", "MarzGuns.World_Short_SMG_Spawner", 8, pd)
    addItem("GunStoreGuns", "MarzGuns.World_Surplus_Rifle_Spawner", 8, pd)

    addItem("GunStoreRifles", "MarzGuns.World_Import_Rifle_Spawner", 8, pd)
    addItem("GunStoreRifles", "MarzGuns.World_Russian_Rifle_Spawner", 8, pd)
    addItem("GunStoreRifles", "MarzGuns.World_Army_Rifle_Spawner", 8, pd)
    addItem("GunStoreRifles", "MarzGuns.World_Surplus_Rifle_Spawner", 8, pd)
    addItem("GunStoreRifles", "MarzGuns.World_Oldies_Spawner", 8, pd)
    addItem("GunStoreRifles", "MarzGuns.Zombie_Civilian_SemiRifle_Spawner", 8, pd)
    addItem("GunStoreRifles", "MarzGuns.World_Big_Game_Rifle_Spawner", 3, pd)

    addItem("GunStorePistols", "MarzGuns.World_Import_Pistol_Spawner", 8, pd)
    addItem("GunStorePistols", "MarzGuns.World_Short_SMG_Spawner", 8, pd)
    addItem("GunStoreShotguns", "MarzGuns.Zombie_Civilian_Shotgun_Spawner", 10, pd)

    -- Военные шкафы и ящики
    for distName, dist in pairs(pd) do
        local low = string.lower(distName)
        if (string.find(low, "army") or string.find(low, "military") or distName == "CrateWeapons") and
           not string.find(low, "ammo") and not string.find(low, "med") and not string.find(low, "food") then
            addItem(distName, "MarzGuns.World_Army_Rifle_Spawner", 4, pd)
            addItem(distName, "MarzGuns.World_Import_Rifle_Spawner", 10, pd)
            addItem(distName, "MarzGuns.World_Russian_Rifle_Spawner", 10, pd)
            addItem(distName, "MarzGuns.World_Short_SMG_Spawner", 9, pd)
            addItem(distName, "MarzGuns.World_Army_Heavy_Spawner", 5, pd)
        end
    end

    addItem("ArmySurplusCases", "MarzGuns.World_Surplus_Rifle_Spawner", 8, pd)
    addItem("ArmySurplusCases", "MarzGuns.World_Oldies_Spawner", 6, pd)
    addItem("ArmySurplusMisc", "MarzGuns.World_Surplus_Rifle_Spawner", 4, pd)

    -- Полиция, SWAT и тюрьма
    addItem("PoliceStorageGuns", "MarzGuns.Zombie_Police_Shotgun_Spawner", 8, pd)
    addItem("PoliceStorageGuns", "MarzGuns.Zombie_Police_SMG_Spawner", 8, pd)
    addItem("PoliceStorageGuns", "MarzGuns.World_Short_SMG_Spawner", 6, pd)

    addItem("PoliceEvidence", "MarzGuns.World_Import_Rifle_Spawner", 5, pd)
    addItem("PoliceEvidence", "MarzGuns.World_Russian_Rifle_Spawner", 5, pd)
    addItem("PoliceEvidence", "MarzGuns.World_Import_Pistol_Spawner", 5, pd)
    addItem("PoliceEvidence", "MarzGuns.Zombie_Police_Shotgun_Spawner", 5, pd)

    addItem("PrisonArmoryShotguns", "MarzGuns.Zombie_Police_Shotgun_Spawner", 10, pd)
    addItem("PrisonArmoryShotguns", "MarzGuns.Zombie_SWAT_Shotgun_Spawner", 5, pd)
    addItem("PrisonStorageGuns", "MarzGuns.Zombie_Police_Shotgun_Spawner", 8, pd)
    addItem("PrisonStorageGuns", "MarzGuns.Zombie_Police_Revolver_Spawner", 8, pd)
    addItem("PrisonStorageGuns", "MarzGuns.Zombie_Hunter_SemiRifles_Spawner", 6, pd)
    addItem("PrisonRiotStorage", "MarzGuns.Zombie_Police_SMG_Spawner", 6, pd)
    addItem("PrisonGuardLockers", "MarzGuns.Zombie_Police_Handgun_Spawner", 6, pd)
    addItem("PrisonGuardLockers", "MarzGuns.Zombie_Police_Revolver_Spawner", 4, pd)

    -- Ломбарды, притоны, охотники и тайники
    addItem("PawnShopGunsSpecial", "MarzGuns.World_Oldies_Spawner", 8, pd)
    addItem("PawnShopGunsSpecial", "MarzGuns.Zombie_Cowboy_Revolver_Spawner", 6, pd)
    addItem("PawnShopGunsSpecial", "MarzGuns.Zombie_Crime_Rifle_Spawner", 6, pd)
    addItem("PawnShopGunsSpecial", "MarzGuns.World_Short_SMG_Spawner", 6, pd)
    addItem("PawnShopGunsSpecial", "MarzGuns.World_Import_Rifle_Spawner", 5, pd)
    addItem("PawnShopGunsSpecial", "MarzGuns.World_Big_Game_Rifle_Spawner", 2, pd)

    addItem("PawnShopGuns", "MarzGuns.World_Oldies_Spawner", 8, pd)
    addItem("PawnShopGuns", "MarzGuns.Zombie_Civilian_Revolver_Spawner", 8, pd)
    addItem("PawnShopGuns", "MarzGuns.Zombie_Civilian_Handgun_Spawner", 6, pd)
    addItem("PawnShopGuns", "MarzGuns.Zombie_Cowboy_Rifles_Spawner", 6, pd)
    addItem("PawnShopGuns", "MarzGuns.World_Surplus_Rifle_Spawner", 6, pd)
    addItem("PawnShopGuns", "MarzGuns.World_Import_Pistol_Spawner", 5, pd)

    addItem("DrugLabGuns", "MarzGuns.World_Russian_Rifle_Spawner", 10, pd)
    addItem("DrugLabGuns", "MarzGuns.World_Short_SMG_Spawner", 10, pd)
    addItem("DrugLabGuns", "MarzGuns.World_Import_Pistol_Spawner", 8, pd)
    addItem("DrugShackWeapons", "MarzGuns.World_Russian_Rifle_Spawner", 10, pd)
    addItem("DrugShackWeapons", "MarzGuns.World_Short_SMG_Spawner", 10, pd)
    addItem("DrugShackWeapons", "MarzGuns.World_Import_Pistol_Spawner", 6, pd)
    addItem("DrugLabMoney", "MarzGuns.World_Russian_Rifle_Spawner", 8, pd)

    addItem("HuntingLockers", "MarzGuns.Zombie_Hunter_SemiRifles_Spawner", 12, pd)
    addItem("HuntingLockers", "MarzGuns.World_Big_Game_Rifle_Spawner", 3, pd)
    addItem("GarageFirearms", "MarzGuns.Zombie_Hunter_SemiRifles_Spawner", 8, pd)
    addItem("GarageFirearms", "MarzGuns.World_Surplus_Rifle_Spawner", 6, pd)
    addItem("RangerStorageGuns", "MarzGuns.Zombie_Hunter_SemiRifles_Spawner", 10, pd)
    addItem("RangerStorageGuns", "MarzGuns.Zombie_Civilian_SemiRifle_Spawner", 8, pd)
    addItem("RangerStorageGuns", "MarzGuns.Zombie_Cowboy_Revolver_Spawner", 6, pd)
    addItem("RangerStorageGuns", "MarzGuns.Zombie_Civilian_Revolver_Spawner", 6, pd)
    addItem("CampingStoreGear", "MarzGuns.Zombie_Hunter_SemiRifles_Spawner", 4, pd)
    addItem("Hunter", "MarzGuns.World_Surplus_Rifle_Spawner", 3, pd)
    addItem("Trapper", "MarzGuns.World_Surplus_Rifle_Spawner", 3, pd)

    -- Дома, убежища и поздний лут
    addItem("FirearmWeapons", "MarzGuns.Zombie_Civilian_Handgun_Spawner", 6, pd)
    addItem("FirearmWeapons", "MarzGuns.Zombie_Civilian_Shotgun_Spawner", 6, pd)
    addItem("FirearmWeapons", "MarzGuns.Zombie_Civilian_SemiRifle_Spawner", 5, pd)

    addItem("FirearmWeapons_Mid", "MarzGuns.Zombie_Civilian_Rifle_Spawner", 8, pd)
    addItem("FirearmWeapons_Mid", "MarzGuns.Zombie_Hunter_SemiRifles_Spawner", 6, pd)
    addItem("FirearmWeapons_Mid", "MarzGuns.World_Oldies_Spawner", 6, pd)
    addItem("FirearmWeapons_Mid", "MarzGuns.World_Short_SMG_Spawner", 5, pd)

    addItem("FirearmWeapons_Late", "MarzGuns.World_Import_Rifle_Spawner", 7, pd)
    addItem("FirearmWeapons_Late", "MarzGuns.World_Army_Rifle_Spawner", 7, pd)
    addItem("FirearmWeapons_Late", "MarzGuns.World_Russian_Rifle_Spawner", 7, pd)
    addItem("FirearmWeapons_Late", "MarzGuns.World_Anachronistic_Spawner", 5, pd)

    addItem("SafehouseBin", "MarzGuns.World_Oldies_Spawner", 8, pd)
    addItem("SafehouseBin_Mid", "MarzGuns.World_Oldies_Spawner", 8, pd)
    addItem("SafehouseBin_Late", "MarzGuns.World_Russian_Rifle_Spawner", 8, pd)

addItem("SafehouseBin_Late", "MarzGuns.World_Import_Rifle_Spawner", 8, pd)
addItem("SafehouseBin_Late", "MarzGuns.World_Anachronistic_Spawner", 5, pd)
addItem("PlankStashGun", "MarzGuns.Zombie_Civilian_Handgun_Spawner", 10, pd)
addItem("PlankStashGun", "MarzGuns.Zombie_Civilian_Revolver_Spawner", 8, pd)
addItem("PlankStashGun", "MarzGuns.World_Import_Pistol_Spawner", 5, pd)
addItem("PlankStashGun", "MarzGuns.Zombie_Crime_Rifle_Spawner", 3, pd)
addItem("PlankStashGun", "MarzGuns.World_Russian_Rifle_Spawner", 2, pd)
addItem("BarCounterWeapon", "MarzGuns.Zombie_Civilian_Shotgun_Spawner", 4, pd)
addItem("BarCounterWeapon", "MarzGuns.Zombie_Civilian_Revolver_Spawner", 4, pd)
addItem("SchoolLockersBad", "MarzGuns.Zombie_Civilian_Handgun_Spawner", 0.01, pd)
addItem("SchoolLockersBad", "MarzGuns.Zombie_Civilian_Revolver_Spawner", 0.01, pd)
addItem("Antiques", "MarzGuns.World_Big_Game_Rifle_Spawner", 0.5, pd)
addItem("WardrobeClassy", "MarzGuns.World_Big_Game_Rifle_Spawner", 0.05, pd)
-- Обвесы и насадки
addItem("GunStoreGuns", "MarzGuns.World_Optics_Reflex_Spawner", 10, pd)
addItem("GunStoreRifles", "MarzGuns.World_Optics_Reflex_Spawner", 8, pd)
addItem("GunStorePistols", "MarzGuns.World_Optics_Reflex_Spawner", 8, pd)
addItem("GunStoreCases", "MarzGuns.World_Optics_Reflex_Spawner", 8, pd)
addItem("GunStoreAccessories", "MarzGuns.World_Optics_Reflex_Spawner", 10, pd)
addItem("ArmyStorageGuns", "MarzGuns.World_Optics_Reflex_Spawner", 8, pd)
addItem("MilitaryLocker", "MarzGuns.World_Optics_Reflex_Spawner", 8, pd)
addItem("ArmyBunkerStorage", "MarzGuns.World_Optics_Reflex_Spawner", 6, pd)
addItem("SWATStorageGuns", "MarzGuns.World_Optics_Reflex_Spawner", 10, pd)
addItem("PoliceStorageGuns", "MarzGuns.World_Optics_Reflex_Spawner", 6, pd)
addItem("GarageFirearms", "MarzGuns.World_Optics_Reflex_Spawner", 6, pd)
addItem("GunStoreGuns", "MarzGuns.World_Optics_Magnified_Spawner", 8, pd)
addItem("GunStoreRifles", "MarzGuns.World_Optics_Magnified_Spawner", 10, pd)
addItem("GunStoreCases", "MarzGuns.World_Optics_Magnified_Spawner", 8, pd)
addItem("GunStoreAccessories", "MarzGuns.World_Optics_Magnified_Spawner", 10, pd)
addItem("ArmyStorageGuns", "MarzGuns.World_Optics_Magnified_Spawner", 8, pd)
addItem("MilitaryLocker", "MarzGuns.World_Optics_Magnified_Spawner", 8, pd)
addItem("ArmyBunkerStorage", "MarzGuns.World_Optics_Magnified_Spawner", 6, pd)
addItem("HuntingLockers", "MarzGuns.World_Optics_Magnified_Spawner", 8, pd)
addItem("RangerStorageGuns", "MarzGuns.World_Optics_Magnified_Spawner", 6, pd)
addItem("SWATStorageGuns", "MarzGuns.World_Optics_Magnified_Spawner", 6, pd)
addItem("GarageFirearms", "MarzGuns.World_Optics_Magnified_Spawner", 6, pd)
addItem("GunStorePistols", "MarzGuns.World_Optics_Pistol_Spawner", 10, pd)
addItem("GunStoreAccessories", "MarzGuns.World_Optics_Pistol_Spawner", 8, pd)
addItem("ArmyStorageGuns", "MarzGuns.World_Optics_Pistol_Spawner", 6, pd)
addItem("SWATStorageGuns", "MarzGuns.World_Optics_Pistol_Spawner", 8, pd)
addItem("PoliceStorageGuns", "MarzGuns.World_Optics_Pistol_Spawner", 6, pd)
addItem("GunStoreGuns", "MarzGuns.World_Tactical_Light_Laser_Spawner", 8, pd)
addItem("GunStorePistols", "MarzGuns.World_Tactical_Light_Laser_Spawner", 8, pd)
addItem("GunStoreAccessories", "MarzGuns.World_Tactical_Light_Laser_Spawner", 8, pd)
addItem("ArmyStorageGuns", "MarzGuns.World_Tactical_Light_Laser_Spawner", 8, pd)
addItem("MilitaryLocker", "MarzGuns.World_Tactical_Light_Laser_Spawner", 8, pd)
addItem("ArmyBunkerStorage", "MarzGuns.World_Tactical_Light_Laser_Spawner", 6, pd)
addItem("SWATStorageGuns", "MarzGuns.World_Tactical_Light_Laser_Spawner", 10, pd)
addItem("PoliceStorageGuns", "MarzGuns.World_Tactical_Light_Laser_Spawner", 6, pd)
addItem("HuntingLockers", "MarzGuns.World_Tactical_Light_Laser_Spawner", 5, pd)
addItem("BanditGloveBox", "MarzGuns.World_Tactical_Light_Laser_Spawner", 4, vd)
addItem("GunStoreGuns", "MarzGuns.World_Muzzle_Device_Spawner", 8, pd)
addItem("GunStoreRifles", "MarzGuns.World_Muzzle_Device_Spawner", 8, pd)
addItem("GunStoreCases", "MarzGuns.World_Muzzle_Device_Spawner", 6, pd)
addItem("GunStoreAccessories", "MarzGuns.World_Muzzle_Device_Spawner", 8, pd)
addItem("ArmyStorageGuns", "MarzGuns.World_Muzzle_Device_Spawner", 8, pd)
addItem("MilitaryLocker", "MarzGuns.World_Muzzle_Device_Spawner", 8, pd)
addItem("ArmyBunkerStorage", "MarzGuns.World_Muzzle_Device_Spawner", 6, pd)
addItem("SWATStorageGuns", "MarzGuns.World_Muzzle_Device_Spawner", 6, pd)
addItem("GarageFirearms", "MarzGuns.World_Muzzle_Device_Spawner", 6, pd)
addItem("GunStoreGuns", "MarzGuns.World_Foregrip_Rail_Spawner", 8, pd)
addItem("GunStoreRifles", "MarzGuns.World_Foregrip_Rail_Spawner", 8, pd)
addItem("GunStoreShotguns", "MarzGuns.World_Foregrip_Rail_Spawner", 6, pd)
addItem("GunStoreAccessories", "MarzGuns.World_Foregrip_Rail_Spawner", 8, pd)
addItem("ArmyStorageGuns", "MarzGuns.World_Foregrip_Rail_Spawner", 8, pd)
addItem("MilitaryLocker", "MarzGuns.World_Foregrip_Rail_Spawner", 8, pd)
addItem("ArmyBunkerStorage", "MarzGuns.World_Foregrip_Rail_Spawner", 6, pd)
addItem("SWATStorageGuns", "MarzGuns.World_Foregrip_Rail_Spawner", 8, pd)
addItem("PoliceStorageGuns", "MarzGuns.World_Foregrip_Rail_Spawner", 6, pd)
addItem("HuntingLockers", "MarzGuns.World_Foregrip_Rail_Spawner", 6, pd)
addItem("GarageFirearms", "MarzGuns.World_Foregrip_Rail_Spawner", 6, pd)
addItem("CampingStoreGear", "MarzGuns.World_Foregrip_Rail_Spawner", 4, pd)
addItem("GunStoreAccessories", "MarzGuns.World_Suppressor_Spawner", 8, pd)
addItem("GunStoreGuns", "MarzGuns.World_Suppressor_Spawner", 6, pd)
addItem("GunStorePistols", "MarzGuns.World_Suppressor_Spawner", 6, pd)
addItem("GunStoreRifles", "MarzGuns.World_Suppressor_Spawner", 6, pd)
addItem("GunStoreCases", "MarzGuns.World_Suppressor_Spawner", 6, pd)
addItem("ArmyStorageGuns", "MarzGuns.World_Suppressor_Spawner", 8, pd)
addItem("MilitaryLocker", "MarzGuns.World_Suppressor_Spawner", 8, pd)
addItem("ArmyBunkerStorage", "MarzGuns.World_Suppressor_Spawner", 6, pd)
addItem("SWATStorageGuns", "MarzGuns.World_Suppressor_Spawner", 6, pd)
addItem("PoliceEvidence", "MarzGuns.World_Suppressor_Spawner", 5, pd)
addItem("PoliceStorageGuns", "MarzGuns.World_Suppressor_Spawner", 4, pd)
addItem("DrugLabGuns", "MarzGuns.World_Suppressor_Spawner", 6, pd)
addItem("DrugShackWeapons", "MarzGuns.World_Suppressor_Spawner", 6, pd)
addItem("PawnShopGunsSpecial", "MarzGuns.World_Suppressor_Spawner", 5, pd)
addItem("GarageFirearms", "MarzGuns.World_Suppressor_Spawner", 4, pd)
addItem("DrugLabMoney", "MarzGuns.World_Suppressor_Spawner", 3, pd)
addItem("FirearmWeapons_Late", "MarzGuns.World_Suppressor_Spawner", 4, pd)
addItem("SafehouseBin_Late", "MarzGuns.World_Suppressor_Spawner", 5, pd)
addItem("PlankStashGun", "MarzGuns.World_Suppressor_Spawner", 3, pd)
addItem("SurvivalistTruckBed", "MarzGuns.World_Suppressor_Spawner", 4, vd)
addItem("SurvivalistSeatRear", "MarzGuns.World_Suppressor_Spawner", 3, vd)
addItem("BanditTruckBed", "MarzGuns.World_Suppressor_Spawner", 3, vd)
addItem("PoliceSWATTruckBed", "MarzGuns.World_Suppressor_Spawner", 4, vd)
addItem("BanditBag_Late", "MarzGuns.World_Suppressor_Spawner", 3, bd)
addItem("SurvivorBag_Late", "MarzGuns.World_Suppressor_Spawner", 2, bd)
addItem("GunStoreCases", "MarzGuns.World_Bayonet_Spawner", 6, pd)
addItem("GunStoreAccessories", "MarzGuns.World_Bayonet_Spawner", 6, pd)
addItem("ArmyStorageGuns", "MarzGuns.World_Bayonet_Spawner", 6, pd)
addItem("GarageFirearms", "MarzGuns.World_Bayonet_Spawner", 4, pd)
addItem("SafehouseBin", "MarzGuns.World_Bayonet_Spawner", 4, pd)
addItem("GunStoreAccessories", "MarzGuns.World_Russian_Attachment_Spawner", 8, pd)
addItem("GunStoreRifles", "MarzGuns.World_Russian_Attachment_Spawner", 6, pd)
addItem("ArmyStorageGuns", "MarzGuns.World_Russian_Attachment_Spawner", 6, pd)
addItem("MilitaryLocker", "MarzGuns.World_Russian_Attachment_Spawner", 6, pd)
addItem("ArmyBunkerStorage", "MarzGuns.World_Russian_Attachment_Spawner", 5, pd)
addItem("DrugLabGuns", "MarzGuns.World_Russian_Attachment_Spawner", 10, pd)
addItem("DrugShackWeapons", "MarzGuns.World_Russian_Attachment_Spawner", 10, pd)
addItem("DrugLabMoney", "MarzGuns.World_Russian_Attachment_Spawner", 6, pd)
addItem("PoliceEvidence", "MarzGuns.World_Russian_Attachment_Spawner", 6, pd)
addItem("SafehouseBin_Late", "MarzGuns.World_Russian_Attachment_Spawner", 6, pd)
addItem("ArmySurplusMisc", "MarzGuns.World_Russian_Attachment_Spawner", 5, pd)
addItem("SurvivalistTruckBed", "MarzGuns.World_Russian_Attachment_Spawner", 6, vd)
addItem("SurvivalistSeatRear", "MarzGuns.World_Russian_Attachment_Spawner", 6, vd)
addItem("SurvivalistSeatFront", "MarzGuns.World_Russian_Attachment_Spawner", 6, vd)
-- Боеприпасы и расширенные магазины
addItem("ArmyStorageAmmunition", "MarzGuns.762x51Box100_M60", 1, pd)
addItem("ArmySurplusAmmoBoxes", "MarzGuns.762x51Box100_M60", 0.67, pd)
addMag("GunStoreGuns", "MarzGuns.World_HighCap_AR_Magazine_Spawner", 3, pd)
addMag("ArmyStorageGuns", "MarzGuns.World_HighCap_AR_Magazine_Spawner", 3, pd)
addMag("MilitaryLocker", "MarzGuns.World_HighCap_AR_Magazine_Spawner", 3, pd)
addMag("ArmyStorageGuns", "MarzGuns.World_HighCap_Russian_Magazine_Spawner", 3, pd)
addMag("MilitaryLocker", "MarzGuns.World_HighCap_Russian_Magazine_Spawner", 3, pd)
addMag("ArmyStorageGuns", "MarzGuns.World_HighCap_Tactical_Magazine_Spawner", 3, pd)
addMag("SWATStorageGuns", "MarzGuns.World_HighCap_AR_Magazine_Spawner", 3, pd)
addMag("DrugLabGuns", "MarzGuns.World_HighCap_Russian_Magazine_Spawner", 3, pd)
addMag("DrugShackWeapons", "MarzGuns.World_HighCap_Russian_Magazine_Spawner", 3, pd)
addMag("SurvivalistGloveBox", "MarzGuns.World_HighCap_Russian_Magazine_Spawner", 2, vd)
addMag("SurvivalistTruckBed", "MarzGuns.World_HighCap_Russian_Magazine_Spawner", 2, vd)
addMag("BanditTruckBed", "MarzGuns.World_HighCap_Russian_Magazine_Spawner", 1, vd)
addMag("SWATStorageGuns", "MarzGuns.World_HighCap_Tactical_Magazine_Spawner", 3, pd)
addMag("PoliceStorageGuns", "MarzGuns.World_HighCap_Tactical_Magazine_Spawner", 3, pd)
addMag("GunStoreCases", "MarzGuns.World_HighCap_Tactical_Magazine_Spawner", 3, pd)
addMag("GunStoreCases", "MarzGuns.World_HighCap_Oldies_Magazine_Spawner", 2, pd)
addMag("SafehouseBin", "MarzGuns.World_HighCap_Oldies_Magazine_Spawner", 2, pd)
addMag("GunStoreMagsAmmo", "MarzGuns.World_HighCap_AR_Magazine_Spawner", 3, pd)
addMag("GunStoreMagsAmmo", "MarzGuns.World_HighCap_Tactical_Magazine_Spawner", 3, pd)
addMag("GunStoreMagsAmmo", "MarzGuns.World_HighCap_Oldies_Magazine_Spawner", 2, pd)
addMag("GunStoreMagsAmmo", "MarzGuns.World_HighCap_Russian_Magazine_Spawner", 3, pd)
addMag("GunStoreAmmunition", "MarzGuns.World_HighCap_AR_Magazine_Spawner", 2, pd)
addMag("GunStoreAmmunition", "MarzGuns.World_HighCap_Tactical_Magazine_Spawner", 2, pd)
addMag("ArmyStorageAmmunition", "MarzGuns.World_HighCap_AR_Magazine_Spawner", 3, pd)
addMag("ArmySurplusAmmoBoxes", "MarzGuns.World_HighCap_AR_Magazine_Spawner", 2, pd)
addMag("SWATStorageAmmunition", "MarzGuns.World_HighCap_Tactical_Magazine_Spawner", 3, pd)
addMag("SWATStorageAmmunition", "MarzGuns.World_HighCap_AR_Magazine_Spawner", 2, pd)
addMag("PoliceStorageAmmunition", "MarzGuns.World_HighCap_Tactical_Magazine_Spawner", 2, pd)
addMag("DrugLabMoney", "MarzGuns.World_HighCap_Russian_Magazine_Spawner", 2, pd)
-- Сумки и оружейные кейсы
addItem("Bag_Police", "MarzGuns.Zombie_Police_Handgun_Spawner", 6, bd)
addItem("Bag_Police", "MarzGuns.Zombie_Police_Revolver_Spawner", 4, bd)
addItem("Bag_Police", "MarzGuns.Zombie_Police_Shotgun_Spawner", 6, bd)
addItem("Bag_Police", "MarzGuns.Zombie_Police_SMG_Spawner", 4, bd)
addItem("BanditBag", "MarzGuns.Zombie_Crime_Rifle_Spawner", 3, bd)
addItem("BanditBag", "MarzGuns.World_Short_SMG_Spawner", 3, bd)
addItem("BanditBag_Early", "MarzGuns.Zombie_Civilian_Handgun_Spawner", 3, bd)
addItem("BanditBag_Early", "MarzGuns.World_Short_SMG_Spawner", 2, bd)
addItem("BanditBag_Mid", "MarzGuns.Zombie_Crime_Rifle_Spawner", 3, bd)
addItem("BanditBag_Mid", "MarzGuns.World_Short_SMG_Spawner", 3, bd)
addItem("BanditBag_Late", "MarzGuns.Zombie_Crime_Rifle_Spawner", 4, bd)
addItem("BanditBag_Late", "MarzGuns.World_Army_Rifle_Spawner", 3, bd)
addItem("BanditBag_Late", "MarzGuns.World_Anachronistic_Spawner", 2, bd)
addMag("BanditBag_Late", "MarzGuns.World_HighCap_AR_Magazine_Spawner", 2, bd)
addItem("SurvivorBag", "MarzGuns.Zombie_Civilian_Shotgun_Spawner", 6, bd)
addItem("SurvivorBag", "MarzGuns.Zombie_Civilian_Rifle_Spawner", 6, bd)
addItem("SurvivorBag", "MarzGuns.Zombie_Survivalist_Rifle_Spawner", 4, bd)
addItem("SurvivorBag", "MarzGuns.World_HighCap_Russian_Magazine_Spawner", 1, bd)
addItem("SurvivorBag_Mid", "MarzGuns.Zombie_Civilian_Shotgun_Spawner", 5, bd)
addItem("SurvivorBag_Mid", "MarzGuns.Zombie_Civilian_Rifle_Spawner", 5, bd)
addItem("SurvivorBag_Mid", "MarzGuns.Zombie_Survivalist_Rifle_Spawner", 4, bd)
addItem("SurvivorBag_Late", "MarzGuns.Zombie_Survivalist_Rifle_Spawner", 5, bd)
addItem("SurvivorBag_Late", "MarzGuns.Zombie_Civilian_Rifle_Spawner", 4, bd)
addItem("SurvivorBag_Late", "MarzGuns.World_Anachronistic_Spawner", 2, bd)
addMag("SurvivorBag_Late", "MarzGuns.World_HighCap_Russian_Magazine_Spawner", 2, bd)
addItem("ALICEpack_Army", "MarzGuns.World_Army_Rifle_Spawner", 5, bd)
addItem("ALICEpack_Army", "MarzGuns.World_Import_Rifle_Spawner", 5, bd)
addItem("ALICEpack_Army", "MarzGuns.Zombie_Army_Handgun_Spawner", 4, bd)
addMag("ALICEpack_Army", "MarzGuns.World_HighCap_AR_Magazine_Spawner", 2, bd)
addItem("HandbagsAndPurses", "MarzGuns.Zombie_Civilian_Revolver_Spawner", 0.1, bd)
addItem("PistolCase1", "MarzGuns.Zombie_Civilian_Handgun_Spawner", 30, bd)
addItem("PistolCase2", "MarzGuns.Zombie_Army_Handgun_Spawner", 25, bd)
addItem("PistolCase3", "MarzGuns.DEAGLE", 30, bd)
addItem("PistolCase3", "MarzGuns.50Magazine8_DEAGLE", 15, bd)
addItem("PistolCase3", "MarzGuns.50Magazine12_DEAGLE", 8, bd)
addItem("PistolCase3", "MarzGuns.50_Box", 13.3, bd)
addItem("RevolverCase1", "MarzGuns.Zombie_Civilian_Revolver_Spawner", 25, bd)
addItem("RevolverCase2", "MarzGuns.Zombie_Cowboy_Revolver_Spawner", 25, bd)
addItem("RevolverCase3", "MarzGuns.Zombie_Police_Revolver_Spawner", 25, bd)
addItem("RifleCase1", "MarzGuns.Zombie_Civilian_SemiRifle_Spawner", 20, bd)
addItem("RifleCase2", "MarzGuns.Zombie_Hunter_SemiRifles_Spawner", 20, bd)
addItem("RifleCase3", "MarzGuns.World_Army_Rifle_Spawner", 15, bd)
addItem("RifleCase4", "MarzGuns.World_Import_Rifle_Spawner", 15, bd)
addItem("RifleCase4", "MarzGuns.World_HighCap_AR_Magazine_Spawner", 2, bd)
addItem("ShotgunCase1", "MarzGuns.Zombie_Police_Shotgun_Spawner", 20, bd)
addItem("ShotgunCase2", "MarzGuns.Zombie_Civilian_Shotgun_Spawner", 20, bd)
-- Транспорт
addItem("SurvivalistTruckBed", "MarzGuns.World_Import_Rifle_Spawner", 6, vd)
addItem("SurvivalistTruckBed", "MarzGuns.World_Russian_Rifle_Spawner", 6, vd)
addItem("SurvivalistTruckBed", "MarzGuns.Zombie_Survivalist_Rifle_Spawner", 6, vd)
addItem("SurvivalistSeatRear", "MarzGuns.World_Import_Rifle_Spawner", 5, vd)
addItem("SurvivalistSeatRear", "MarzGuns.World_Russian_Rifle_Spawner", 5, vd)
addItem("SurvivalistSeatFront", "MarzGuns.World_Russian_Rifle_Spawner", 5, vd)
addItem("SurvivalistSeatFront", "MarzGuns.World_Short_SMG_Spawner", 5, vd)
addItem("SurvivalistGloveBox", "MarzGuns.World_Short_SMG_Spawner", 10, vd)
addItem("SurvivalistGloveBox", "MarzGuns.Zombie_Survivalist_Rifle_Spawner", 8, vd)
addItem("BanditSeatFront", "MarzGuns.World_Import_Pistol_Spawner", 4, vd)
addItem("BanditTruckBed", "MarzGuns.World_Russian_Rifle_Spawner", 4, vd)
addItem("BanditTruckBed", "MarzGuns.Zombie_Crime_Rifle_Spawner", 4, vd)
addItem("BanditSeatRear", "MarzGuns.World_Short_SMG_Spawner", 4, vd)
addItem("LuxuryGloveBox", "MarzGuns.World_Import_Pistol_Spawner", 0.5, vd)
addItem("HunterGloveBox", "MarzGuns.Zombie_Hunter_SemiRifles_Spawner", 10, vd)
addItem("HunterTruckBed", "MarzGuns.Zombie_Hunter_SemiRifles_Spawner", 15, vd)
addItem("AdventurerTruckBed", "MarzGuns.World_Big_Game_Rifle_Spawner", 4, vd)
addItem("AdventurerSeatFront", "MarzGuns.World_Big_Game_Rifle_Spawner", 2, vd)
addItem("PoliceGloveBox", "MarzGuns.Zombie_Police_Handgun_Spawner", 12, vd)
addItem("PoliceGloveBox", "MarzGuns.Zombie_Police_Revolver_Spawner", 6, vd)
addItem("PoliceSeatFront", "MarzGuns.Zombie_Police_Handgun_Spawner", 8, vd)
addItem("PoliceTruckBed", "MarzGuns.Zombie_Police_Shotgun_Spawner", 10, vd)
addItem("PoliceSeatRear", "MarzGuns.Zombie_Police_Shotgun_Spawner", 6, vd)
addItem("PoliceSWATGloveBox", "MarzGuns.Zombie_SWAT_Handgun_Spawner", 12, vd)
addItem("PoliceSWATSeatFront", "MarzGuns.Zombie_SWAT_Handgun_Spawner", 8, vd)
addItem("PoliceSWATTruckBed", "MarzGuns.Zombie_Police_SMG_Spawner", 10, vd)
addItem("PoliceSWATTruckBed", "MarzGuns.Zombie_SWAT_Shotgun_Spawner", 6, vd)
addItem("PoliceSWATSeatRear", "MarzGuns.Zombie_Police_SMG_Spawner", 6, vd)
addItem("PoliceSheriffSeatFront", "MarzGuns.Zombie_Cowboy_Revolver_Spawner", 8, vd)
addItem("PoliceSheriffSeatFront", "MarzGuns.Zombie_Police_Handgun_Spawner", 6, vd)
addItem("RangerGloveBox", "MarzGuns.Zombie_Civilian_Revolver_Spawner", 10, vd)
addItem("RangerGloveBox", "MarzGuns.Zombie_Cowboy_Revolver_Spawner", 6, vd)
addItem("RangerSeatFront", "MarzGuns.Zombie_Civilian_Revolver_Spawner", 6, vd)
addItem("RangerTruckBed", "MarzGuns.Zombie_Hunter_SemiRifles_Spawner", 10, vd)
addItem("RangerSeatRear", "MarzGuns.Zombie_Hunter_SemiRifles_Spawner", 6, vd)
addItem("ArmyGloveBox", "MarzGuns.Zombie_Army_Handgun_Spawner", 10, vd)
addItem("ArmyLightSeatFront", "MarzGuns.Zombie_Army_Handgun_Spawner", 8, vd)
addItem("ArmyLightTruckBed", "MarzGuns.World_Army_Rifle_Spawner", 8, vd)
addItem("ArmyLightTruckBed", "MarzGuns.World_Import_Rifle_Spawner", 8, vd)
addItem("ArmyHeavyTruckBed", "MarzGuns.World_Army_Rifle_Spawner", 8, vd)
addItem("ArmyHeavyTruckBed", "MarzGuns.World_Import_Rifle_Spawner", 8, vd)
addItem("ArmyHeavyTruckBed", "MarzGuns.World_Army_Heavy_Spawner", 4, vd)
addMag("ArmyLightTruckBed", "MarzGuns.World_HighCap_AR_Magazine_Spawner", 2, vd)
addMag("ArmyHeavyTruckBed", "MarzGuns.World_HighCap_AR_Magazine_Spawner", 2, vd)
-- Баланс RepairPack
addItem("GunStoreAccessories", "MarzGuns.RepairPack", 6, pd)
addItem("GunStoreCounter", "MarzGuns.RepairPack", 4.5, pd)
addItem("StoreShelfMechanics", "MarzGuns.RepairPack", 1.5, pd)
addItem("ToolStoreMisc", "MarzGuns.RepairPack", 1.5, pd)
addItem("ToolStoreMetalwork", "MarzGuns.RepairPack", 0.8, pd)
addItem("JanitorChemicals", "MarzGuns.RepairPack", 1.5, pd)
addItem("GarageTools", "MarzGuns.RepairPack", 0.8, pd)
addItem("CrateTools", "MarzGuns.RepairPack", 0.8, pd)
addItem("CrateMechanics", "MarzGuns.RepairPack", 0.8, pd)
addItem("LockerArmyBedroom", "MarzGuns.RepairPack", 2, pd)
addItem("ArmyBunkerStorage", "MarzGuns.RepairPack", 2, pd)
if spawnExplosives then
addItem("ArmyStorageGuns", "MarzGuns.World_Ordnance_Spawner", 3, pd)
addItem("ArmyBunkerStorage", "MarzGuns.World_Ordnance_Spawner", 2, pd)
addItem("LockerArmyBedroom", "MarzGuns.World_Ordnance_Spawner", 1, pd)
addItem("PoliceEvidence", "MarzGuns.World_Ordnance_Spawner", 1, pd)
addItem("ArmyHeavyTruckBed", "MarzGuns.World_Ordnance_Spawner", 2, vd)
end
end
Events.OnPreDistributionMerge.Add(injectNewWeapons)
local function applyDistributionPass()
Distribution.Insert("Base.556Box", 0.16, tables, "MarzGuns.223_Box")
Distribution.Insert("Base.556Carton", 0.16, tables, "MarzGuns.223_Carton")
Distribution.Insert("Base.308Box", 0.16, tables, "MarzGuns.308_Box")
Distribution.Insert("Base.308Carton", 0.16, tables, "MarzGuns.308_Carton")
Distribution.Insert("Base.Bullets44Box", 0.16, tables, "MarzGuns.50_Box")
Distribution.Insert("Base.Bullets44Carton", 0.16, tables, "MarzGuns.50_Carton")
Distribution.Insert("Base.3030Box", 0.16, tables, "MarzGuns.4570_Box")
Distribution.Insert("Base.3030Carton", 0.16, tables, "MarzGuns.4570_Carton")
Distribution.Insert("Base.308Box", 0.16, tables, "MarzGuns.3006_Box")
Distribution.Insert("Base.308Carton", 0.16, tables, "MarzGuns.3006_Carton")
Distribution.Insert("Base.Whetstone", 0.12, tables, "MarzGuns.RepairPack")
Distribution.Insert("Base.308Box", 0.25, tables, "MarzGuns.RepairPack")
Distribution.Insert("Base.556Box", 0.25, tables, "MarzGuns.RepairPack")
for distName, dist in pairs(pd) do
local low = string.lower(distName)
if (string.find(low, "army") or string.find(low, "military") or distName == "CrateWeapons") and
not string.find(low, "ammo") and not string.find(low, "med") and not string.find(low, "food") then
if dist and dist.items then
for i = #dist.items - 1, 1, -2 do
local it = tostring(dist.items[i])
local lowIt = string.lower(it)
if it == "Base.AssaultRifle" or it == "Base.AssaultRifle2" or
string.find(lowIt, "pistol") or string.find(lowIt, "handgun") or string.find(lowIt, "revolver") then
table.remove(dist.items, i + 1)
table.remove(dist.items, i)
end
end
end
end
end
end
Events.OnPostDistributionMerge.Add(applyDistributionPass)
local function nerfAllStoreAndArmyAmmo()
local targetKeywords = {
"gunstore", "gunclub", "shooting", "range", "armory",
"army", "military", "bunker", "crateammunition", "crateweapons",
"police", "swat", "pawnshop"
}
local function isTargetName(str)
if not str then return false end
local low = string.lower(str)
for _, kw in ipairs(targetKeywords) do
if string.find(low, kw) then
return true
end
end
return false
end
local function isAmmoItem(fullType)
local lowItem = string.lower(fullType)
if string.find(lowItem, "mag") or string.find(lowItem, "clip") then
return false
end
return string.find(lowItem, "box") or
string.find(lowItem, "carton") or
string.find(lowItem, "bullets") or
string.find(lowItem, "shells") or
string.find(lowItem, "ammo") or
string.find(lowItem, "556") or
string.find(lowItem, "762") or
string.find(lowItem, "308") or
string.find(lowItem, "223") or
string.find(lowItem, "357") or
string.find(lowItem, "38") or
string.find(lowItem, "44") or
string.find(lowItem, "45") or
string.find(lowItem, "50") or
string.find(lowItem, "9mm") or
string.find(lowItem, "12g")
end
local function cutContainer(dist)
if not dist or not dist.items then return end
for i = 1, #dist.items, 2 do
local fullType = dist.items[i]
local weight = dist.items[i + 1]
if type(fullType) == "string" and type(weight) == "number" then
if isAmmoItem(fullType) then
dist.items[i + 1] = weight / 15
end
end
end
end
for procName, dist in pairs(ProceduralDistributions.list) do
if isTargetName(procName) and type(dist) == "table" then
cutContainer(dist)
end
end
for roomName, roomData in pairs(SuburbsDistributions) do
if type(roomData) == "table" then
for contName, cont in pairs(roomData) do
if (isTargetName(roomName) or isTargetName(contName)) and type(cont) == "table" then
cutContainer(cont)
end
end
end
end
print("[GoM_AmmoFix] Ammo weights cut by 15x!")
end
Events.OnPostDistributionMerge.Add(nerfAllStoreAndArmyAmmo)
local cleanedContainers = {}
local function getGunCategory(w)
if not w then return "handgun" end
local ft = string.lower(w:getFullType())
local ammo = w.getAmmoType and string.lower(tostring(w:getAmmoType())) or ""
local anim = w.getSwingAnim and w:getSwingAnim() or ""
if anim == "Shotgun" or string.find(ammo, "shotgun") or string.find(ammo, "12g") or string.find(ft, "shotgun") then
return "shotgun"
end
if (w.isTwoHandWeapon and w:isTwoHandWeapon()) or
(w.isRequiresEquippedBothHands and w:isRequiresEquippedBothHands()) or
anim == "Rifle" then
return "rifle"
end
return "handgun"
end
local function isPortableCaseOrBag(container)
if not container then return false end
if container.getContainingItem and container:getContainingItem() ~= nil then
return true
end
return false
end
local function syncRemoveItem(container, item)
if not container or not item then return end
if isServer() and sendRemoveItemFromContainer then
sendRemoveItemFromContainer(container, item)
end
container:Remove(item)
end
local function syncAddItem(container, itemType)
if not container or not itemType then return end
local added = container:AddItem(itemType)
if added and isServer() and sendAddItemToContainer then
sendAddItemToContainer(container, added)
end
return added
end
local function cleanMarzAmmoInContainer(container)
if isClient() then return end
if not container or cleanedContainers[container] then return end
if isPortableCaseOrBag(container) then
cleanedContainers[container] = true
return
end
local items = container:getItems()
if not items or items:size() == 0 then return end
for i = 0, items:size() - 1 do
local item = items:get(i)
if item and string.find(item:getFullType(), "_Spawner") then
return
end
end
local ammoBoxes = {}
local firearms = {}
local repairPacks = {}
for i = 0, items:size() - 1 do
local item = items:get(i)
if item then
local fullType = item:getFullType()
local low = string.lower(fullType)
if not string.find(low, "mag") and not string.find(low, "clip") then
if string.find(low, "box") or string.find(low, "carton") or
string.find(low, "bullets") or string.find(low, "shells") then
if item:getDisplayCategory() == "Ammo" or item:getCategory() == "Ammo" then
table.insert(ammoBoxes, item)
end
end
end
if instanceof(item, "HandWeapon") and item:isRanged() then
table.insert(firearms, item)
end
if fullType == "MarzGuns.RepairPack" then
table.insert(repairPacks, item)
end
end
end
local chosenGun = nil
if #firearms >= 1 then
local keepWeapon = (ZombRand(100) < 50) and 1 or 0
if keepWeapon == 1 then
local modGuns = {}
for _, w in ipairs(firearms) do
if string.find(w:getFullType(), "^MarzGuns%.") then
table.insert(modGuns, w)
end
end
local pool = (#modGuns > 0) and modGuns or firearms
local rifles = {}
local shotguns = {}
local handguns = {}
for _, w in ipairs(pool) do
local cat = getGunCategory(w)
if cat == "rifle" then
table.insert(rifles, w)
elseif cat == "shotgun" then
table.insert(shotguns, w)
else
table.insert(handguns, w)
end
end
if #rifles > 0 then
chosenGun = rifles[ZombRand(#rifles) + 1]
elseif #shotguns > 0 then
chosenGun = shotguns[ZombRand(#shotguns) + 1]
elseif #handguns > 0 and ZombRand(100) < 25 then
chosenGun = handguns[ZombRand(#handguns) + 1]
end
for i = #firearms, 1, -1 do
if firearms[i] ~= chosenGun then
syncRemoveItem(container, firearms[i])
end
end
if chosenGun then
local maxCond = chosenGun:getConditionMax()
local minCond = math.max(1, math.floor(maxCond * 0.45))
local maxRandCond = math.max(minCond, math.floor(maxCond * 0.95))
chosenGun:setCondition(ZombRand(minCond, maxRandCond + 1))
if isServer() and sendItemStats then
sendItemStats(chosenGun)
end
end
else
for i = #firearms, 1, -1 do
syncRemoveItem(container, firearms[i])
end
end
end
if chosenGun then
local expectedBox = chosenGun.getAmmoBox and chosenGun:getAmmoBox() or nil
local ammoType = chosenGun.getAmmoType and chosenGun:getAmmoType() or nil
if not expectedBox and ammoType then
local lowAmmo = string.lower(tostring(ammoType))
if string.find(lowAmmo, "shotgun") or string.find(lowAmmo, "12g") then
expectedBox = "Base.ShotgunShellsBox"
end
end
local matchingBoxes = {}
for i = #ammoBoxes, 1, -1 do
local box = ammoBoxes[i]
local isMatch = false
if expectedBox and box:getFullType() == expectedBox then
isMatch = true
elseif ammoType and string.find(string.lower(tostring(ammoType)), "shotgun") and
string.find(string.lower(box:getFullType()), "shotgunshells") then
isMatch = true
end
if isMatch then
table.insert(matchingBoxes, box)
else
syncRemoveItem(container, box)
end
end
if #matchingBoxes > 2 then
local keepCount = (ZombRand(100) < 50) and 1 or 2
for i = #matchingBoxes, keepCount + 1, -1 do
syncRemoveItem(container, matchingBoxes[i])
end
elseif #matchingBoxes == 0 and expectedBox and ZombRand(100) < 100 then
syncAddItem(container, expectedBox)
end
else
if #ammoBoxes > 2 then
local keepCount = (ZombRand(100) < 50) and 1 or 2
for i = #ammoBoxes, keepCount + 1, -1 do
syncRemoveItem(container, ammoBoxes[i])
end
end
end
if #repairPacks > 1 then
for i = #repairPacks, 2, -1 do
syncRemoveItem(container, repairPacks[i])
end
end
cleanedContainers[container] = true
end
Events.OnRefreshInventoryWindowContainers.Add(function(inventoryPage, state)
if isClient() then return end
if state ~= "end" or not inventoryPage or not inventoryPage.backpacks then return end
pcall(function()
for _, bp in ipairs(inventoryPage.backpacks) do
if bp and bp.inventory and bp.inventory:getType() ~= "floor" then
local parent = bp.inventory:getParent()
if not parent or not instanceof(parent, "IsoPlayer") then
cleanMarzAmmoInContainer(bp.inventory)
end
end
end
end)
end)