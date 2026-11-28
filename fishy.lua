local FONT = select(1, GameFontNormalSmall:GetFont())
local fb = CreateFrame"Frame"
local db
local char = string.format("%s - %s", UnitName"player", GetRealmName())
local ADDON_NAME, namespace = ... 	--localization
local L = namespace.L 				--localization
local version = C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version")
local addoninfo = 'v'..version
local _,_,_,interface = GetBuildInfo()
local classicEra = (interface>=10000 and interface<20000)
local forever = (interface>=16000 and interface<20000)
local classicTBC = (interface>=20000 and interface<30000)
local classicWrath = (interface>=30000 and interface<40000)
local classicCata = (interface>=40000 and interface<50000)
local classicMoP = (interface>=50000 and interface<60000)
local junkCatching = (interface>=30000 and interface<60000) -- Wrath -> MoP
local areaTable = {}
local foreverItemsSkillMod = 0


fb:RegisterEvent"PLAYER_ENTERING_WORLD"
fb:RegisterEvent"ADDON_LOADED"
fb:RegisterEvent"CHAT_MSG_SKILL"
fb:RegisterEvent"SKILL_LINES_CHANGED"
fb:RegisterEvent"LOOT_READY"
fb:RegisterEvent"LOOT_CLOSED"
fb:RegisterEvent"ZONE_CHANGED_NEW_AREA"
fb:RegisterEvent"ZONE_CHANGED"
fb:RegisterEvent"UNIT_INVENTORY_CHANGED"

local function Print(text)
	ChatFrame1:AddMessage(string.format("|cffff8000Fishbringer|r: %s", text))
end

local zones = {
--Cata renewed zones
	[1] = -70, --Durotar
	[7] = -70, --Mulgore
	[10] = -20, --The Barrens
	[14] = 130, --Arathi Highlands
	[18] = -70, --Tirisfal Glades
	[21] = -20, --Silverpine Forest
	[22] = 205, --Western Plaguelands
	[23] = 330, --Eastern Plaguelands
	[25] = 55, --Hillsbrad Foothills
	[26] = 205, --The Hinterlands
	[27] = -70, --Dun Morogh
	[36] = 330, --Burning Steppes
	[37] = -70, --Elwynn Forest
	[42] = 330, --Deadwind Pass
	[47] = 55, --Duskwood
	[48] = -20, --Loch Modan
	[49] = 55, --Redridge Mountains
	[51] = 130, --Swamp of Sorrows
	[52] = -20, --Westfall
	[56] = 55, --Wetlands
	[57] = -70, --Teldrassil
	[62] = -20, --Darkshore
	[63] = 55, --Ashenvale
	[64] = 130, --Thousand Needles
	[65] = 55, --Stonetalon Mountains
	[66] = 130, --Desolace
	[69] = 205, --Feralas
	[70] = 130, --Dustwallow Marsh
	[71] = 205, --Tanaris
	[76] = 205, --Azshara
	[77] = 205, --Felwood
	[78] = 205, --Un'Goro Crater
	[80] = 205, --Moonglade
	[81] = 330, --Silithus
	[83] = 330, --Winterspring
	[84] = -20, --Stormwind City
	[85] = -20, --Orgrimmar
	[87] = -20, --Ironforge
	[88] = -20, --Thunder Bluff
	[89] = -20, --Darnassus
--	[224] = 130 --Stranglethorn Vale
	[50] = 130, --Northern Stranglethorn
	[210] = 130, --The cape of Stranglethorn
	[998] = -20, --Undercity
--end of cata renewed zones
	[114] = 380,
	[115] = 380,
	[116] = 380,
	[117] = 380,
	[118] = 480,
	[119] = 430,
	[123] = 430,
	[125] = 430,
	[126] = 430,
	[127] = 405,
	[170] = 480,
	[198] = 555, -- Mount Hyjal
	[204] = 555, -- Abyssal Depths
	[205] = 555, -- Shimmering Expanse
	[207] = 555, -- Deepholm
	[241] = 555, -- Twilight Highlands
	[249] = 555, -- Uldum
	[371] = 630, -- The Jade Forest
	[376] = 630, -- Valley of the Four Winds
	[378] = 630, -- The wandering Isle
	[379] = 630, -- Kun Lai Summit
	[388] = 630, -- Townlong Steppes
	[390] = 630, -- Vale of Eternal Blossoms
	[418] = 630, -- Karasang Wilds
	[422] = 630, -- Dread Wastes
	[433] = 630, -- The Veiled Stair
	[504] = 630, -- Isle of Thunder
	[507] = 630, -- Isle of Giants
	[554] = 630, -- Timeless Isle
	[1411] = -70,
	[1412] = -70,
	[1413] = -20,
	[1416] = 130,
	[1417] = 130,
	[1420] = -70,
	[1421] = -20,
	[1422] = 205,
	[1423] = 330,
	[1424] = 55,
	[1425] = 205,
	[1426] = -70,
	[1428] = 330,
	[1429] = -70,
	[1430] = 330,
	[1431] = 55,
	[1432] = -20,
	[1433] = 55,
	[1434] = 130,
	[1435] = 130,
	[1436] = -20,
	[1437] = 55,
	[1438] = -70,
	[1439] = -20,
	[1440] = 55,
	[1441] = 130,
	[1442] = 55,
	[1443] = 130,
	[1444] = 205,
	[1445] = 130,
	[1446] = 205,
	[1447] = 205,
	[1448] = 205,
	[1449] = 205,
	[1450] = 205,
	[1451] = 330,
	[1452] = 330,
	[1453] = -20,
	[1454] = -20,
	[1455] = -20,
	[1456] = -20,
	[1457] = -20,
	[1458] = -20,
	[1941] = -70,
	[1942] = -20,
	[1943] = -70,
	[1944] = 280,
	[1946] = 305,
	[1947] = -20,
	[1948] = 280,
	[1950] = -20,
	[1951] = 380,
	[1952] = 355,
	[1953] = 380,
	[1954] = -20,
	[2521] = -70, --Zephras Isle
}
local subzones = {
	[297] = 205,
	[718] = -20, --Wailing Caverns Entrance
	[719] = -20, --BFD Entrance
	[1112] = 330,
	[1222] = 330,
	[1227] = 330,
	[1477] = 205, -- ST Entrance
	[1977] = 330, -- ZG Entrance
	[2100] = 205, --Maraudon Entrance
	[3140] = 330,
	[3614] = 395,
	[3621] = 395,
	[3653] = 355,
	[3656] = 355,
	[3658] = 355,
	[3679] = 405,
	[3690] = 405,
	[3691] = 405,
	[3692] = 405,
	[3979] = 480,
	[3859] = 405,
	[3974] = 405,
	[3975] = 405,
	[3976] = 405,
}
local instances = {
	[36] = -20,
	[43] = -20,
	[48] = -20,
	[109] = 205,
	[309] = 309,
	[329] = 330,
	[349] = 205,
	[548] = 130,
	[1001] = 130,
	[1004] = 130,
	[1007] = 330,
}
local fishingpoles = { 
	[6256] = true,
	[6365] = true,
	[6366] = true,
	[6367] = true,
	[12225] = true,
	[19022] = true,
	[19970] = true,
	[25978] = true,
	[44050] = true,
	[45120] = true,
	[45858] = true,
	[45991] = true,
	[45992] = true,
	[46337] = true,
	[52678] = true,
	[84660] = true,
	[84661] = true,
}

local function GetNumFishToLevel(skillRank)
	local classicScale=25
	local expScale=75
	local numFishToLevel
	if skillRank <= 300 then
		numFishToLevel=(skillRank-50) / 25
		if numFishToLevel < 1 then
			numFishToLevel = 1
		end
	else
		numFishToLevel=math.floor((skillRank-315)/expScale)+10
	end

	return numFishToLevel
end	

local resetCounterTime
local function UpdateFishCount(shouldIncrement)
	if shouldIncrement and IsFishingLoot() and (resetCounterTime == nil or resetCounterTime < GetTime()-0.5) then
		db[char].fishCaught = db[char].fishCaught + 1
	end

	Fishbringer.fishCount:SetFormattedText(
		L["%d fish caught at this level"],
		db[char].fishCaught
	)
end

local finishedLooting = true
local function LootClosed()
	finishedLooting = true
end

local function IncrementFishCount()
	if finishedLooting then
		finishedLooting = false
		UpdateFishCount(true)
	end
end

local function ResetFishCounter(numFish)
	db[char].fishToCatch = numFish
	db[char].fishCaught = 0
 	UpdateFishCount(false)
end

local function populateAreaTable()
	local areaName
	for areaId=1,10500 do
	   areaName=C_Map.GetAreaInfo(areaId)
	   if areaName then
		  areaTable[areaName]=areaId
	   end
	end
end

--[[ GetExploredAreaIDsAtPosition doesn't always work for many locations - UNRELIABLE
local function getPlayerAreaId()
	local areaId
	local unit = "Player"
	local mapId = C_Map.GetBestMapForUnit(unit)
	local mapPos = C_Map.GetPlayerMapPosition(mapId, unit)
	areaIds = C_MapExplorationInfo.GetExploredAreaIDsAtPosition(mapId,mapPos)
	if areaIds and areaIds[1] then
		areaId = areaIds[1]
	end
	return areaId
end
--]]

local function UpdateCatchInfo()
	local zoneText
	local zoneSkill
	
	if IsInInstance() then
		local _,_,_,_,_,_,_,instanceId = GetInstanceInfo()
		zoneSkill = instances[instanceId]
		zoneText = GetRealZoneText()
	else
		zoneText = GetSubZoneText()
		if zoneText == "" then
			zoneText = GetRealZoneText()
		end
		local areaId = areaTable[zoneText]
		if areaId then
			zoneSkill = subzones[areaId]
		end
		if not zoneSkill then
			local mapId = C_Map.GetBestMapForUnit("Player")
			if mapId then
				zoneText = C_Map.GetMapInfo(mapId).name
				zoneSkill = zones[mapId]
			end
		end
	end
	-- Sometimes we can trigger this before the player is in any zone
	if not zoneText then
		return
	end

	local maxZoneSkill
	if not zoneSkill then
		zoneSkill = 0
		maxZoneSkill = 0
	else
		maxZoneSkill = zoneSkill + 95
	end

	FishbringerDB.chance = junkCatching and
		((db[char].fishingSkill + db[char].fishingBuff) / maxZoneSkill)^2 or
		(db[char].fishingSkill + db[char].fishingBuff - zoneSkill) * 0.01 + 0.05
	FishbringerDB.chance = FishbringerDB.chance > 1 and 1 or FishbringerDB.chance
	
	if zoneSkill < 0 then 
		zoneSkill = 1
	end

	if FishbringerDB.chance > 1 then 
		FishbringerDB.chance = 1
	elseif FishbringerDB.chance < 0 then 
		FishbringerDB.chance = 0
	end

	local color
	if FishbringerDB.chance == 0 then
		color = "ffff2020"
	elseif FishbringerDB.chance <= 0.5 then 
		color = "ffff8040"
	elseif FishbringerDB.chance < 1 then 
		color = "ffffff00"
	else
		color = "ff40bf40"
	end
	if zoneSkill == 0 then
		Fishbringer.zoneInfo:SetFormattedText(
			"|c%s%s|r\n" .. L["No fish in this zone"],
			color, zoneText
		)
		Fishbringer.catchRate:SetText("")
	else
		local areaSkillText = junkCatching and "" or format(L["%d skill needed to fish"] .. "\n", zoneSkill)
		Fishbringer.zoneInfo:SetFormattedText(
			"|c%s%s|r\n" .. areaSkillText .. L["%d skill needed for 100%% catch rate"],
			color, zoneText, maxZoneSkill
		)
		local chance = floor(FishbringerDB.chance * 100)
		Fishbringer.catchRate:SetFormattedText(L["%d%% catch rate"] .. (junkCatching and " (" .. L["%d%% junk rate"] .. ")" or ""), chance, 100 - chance)
	end
end

local function GetFishingSkill()
	if forever then
		local fishingIndex = select(4,GetProfessions())
		if fishingIndex then
			local _,_,skillLevel, maxSkillLevel, _,_,_,skillModifier = GetProfessionInfo(fishingIndex)
			return skillLevel, skillModifier, maxSkillLevel
		else
			return
		end
	else
		for i = 1, GetNumSkillLines() do
			local skillName, _, _, skillRank, _, skillModifier, skillMaxRank, _, _, _, _, _, _= GetSkillLineInfo(i)
			if skillName == L["Fishing"] then 
				return skillRank, skillModifier, skillMaxRank
			end
		end
	end
end

local function UpdateSkill(forceResetFishCounter)
	if not db then 
		return
	end
	local skillRank, skillModifier, skillMaxRank = GetFishingSkill()

	if not skillRank then
		return
	end

	local totalSkillModifier = foreverItemsSkillMod + skillModifier

	db[char].maxFishingSkill = skillMaxRank

	local fishNeededText = ""
	local skillRankText = skillRank

	local fishNeeded = GetNumFishToLevel(skillRank)
	local iFishNeeded = math.floor(fishNeeded+0.5)
	local strFishNeeded
	if skillRank ~= skillMaxRank then
		skillRankText = string.format("%d(%d)", skillRank, skillMaxRank)
		if not classicMoP then
			if skillRank>50 then
				if iFishNeeded == 1 then
					strFishNeeded = string.format("%d+",iFishNeeded)
				else
					strFishNeeded = string.format("≈%d",iFishNeeded)
				end
			else
				strFishNeeded = string.format("%d", iFishNeeded)
			end
			fishNeededText = string.format(L["%%%d chance to skill up (%s Fish)"], 100/fishNeeded, strFishNeeded)
		end
	end

	local skillModifierText = ""
	if totalSkillModifier > 0 then
		skillModifierText = (foreverItemsSkillMod>0 and string.format(" +%d|TInterface\\Icons\\Inv_fishingpole_01:0|t", foreverItemsSkillMod) or "") ..
			(skillModifier>0 and (string.format(" +%d", skillModifier) .. (forever and "|TInterface\\Icons\\Inv_misc_food_26:0|t" or "")) or "") ..
			string.format(" = %d", skillRank+totalSkillModifier)
	end

	Fishbringer.content:SetFormattedText(
		L["%s%s fishing skill"],
		skillRankText,
		skillModifierText
	)

	Fishbringer.fishNeeded:SetText(
		fishNeededText
	)


	if forceResetFishCounter or db[char].fishingSkill ~= skillRank then
		db[char].fishingSkill = skillRank
		ResetFishCounter(fishNeeded)
		UpdateCatchInfo()
	end
	
	if db[char].fishingBuff ~= totalSkillModifier then
		db[char].fishingBuff = totalSkillModifier
		UpdateCatchInfo()
	end
end

local function Update()
	UpdateSkill(false)
	UpdateCatchInfo()
end

local function CycleAlignment()
	if db[char].alignment == "RIGHT" then
		db[char].alignment = "LEFT"
	elseif db[char].alignment == "LEFT" then
		db[char].alignment = "CENTER"
	else
		db[char].alignment = "RIGHT"
	end

	-- Update all
	Fishbringer.title:SetJustifyH(db[char].alignment)
	Fishbringer.zoneInfo:SetJustifyH(db[char].alignment)
	Fishbringer.catchRate:SetJustifyH(db[char].alignment)
	Fishbringer.content:SetJustifyH(db[char].alignment)
	Fishbringer.fishNeeded:SetJustifyH(db[char].alignment)
	Fishbringer.fishCount:SetJustifyH(db[char].alignment)
end

local function Toggle()
	if db[char].isShown then 
		Fishbringer:Hide()
		db[char].isShown = false
	else
		Update()
		Fishbringer:Show()
		db[char].isShown = true
	end
end

local function ToggleFishCount()
	if db[char].isFishCountShown then
		Fishbringer.fishCount:Hide()
		db[char].isFishCountShown = false
	else
		Fishbringer.fishCount:Show()
		db[char].isFishCountShown = true
	end
end

local function toggleTitle()
	if db[char].isTitleShown then
		Fishbringer.title:Hide()
		db[char].isTitleShown = false
	else
		Fishbringer.title:Show()
		db[char].isTitleShown = true
	end
end

local function getForeverItemsSkillMod()
	local link
	local stats
	local skill
	local totalSkill = 0
	for slot = 1,18 do
		link = GetInventoryItemLink("player", slot)
		if link then
			stats = C_Item.GetItemStats(link)
			if stats then
				skill = stats.ITEM_MOD_FISHING_SHORT
				if skill then
					totalSkill = totalSkill + skill
				end
			end
		end
	end
	return totalSkill
end

local function CheckForFishingPole()
	local itemid = GetInventoryItemID("player",INVSLOT_MAINHAND)
	if itemid and fishingpoles[itemid] then
		if forever then
			foreverItemsSkillMod = getForeverItemsSkillMod()
		end
		Update()
		Fishbringer:Show()
		db[char].isShown = true
	else
		Fishbringer:Hide()
		db[char].isShown = false
	end
end

local function InitializeDB(resetDatabase)
	db = FishbringerDB
	if not db then 
		db = {}
		FishbringerDB = db
	end
	populateAreaTable()
	if resetDatabase or not db[char] then 
		db[char] = {
			fishingSkill = 0, 
			fishingBuff = 0,
			fishCaught = 0,
			fishToCatch = 0,
			maxFishingSkill = 0,
			isShown = false,
			isFishCountShown = true,
			isTitleShown = true,
			alignment = "LEFT",
			isGradiant = true,
		}
	end
end

local function setTitleText()

	local name
	if db[char].isGradiant == nil then
		db[char].isGradiant = true
	end
	if db[char].isGradiant then
		name = "|cff0000ffF|cff0049ffi|cff0069ffs|cff0083ffh|cff0099ffb|cff00acffr|cff00bfffi|cff00d0ffn|cff00e1ffg|cff00f0ffe|cff00ffffr"
	else
		name = "Fishbringer"
	end
	Fishbringer.title:SetText(name)

end

local function toggleColor()
	db[char].isGradiant=not db[char].isGradiant
	setTitleText()
end

local function createTextLine(relativeTo)
	local fs = Fishbringer:CreateFontString(nil, "OVERLAY")
	fs:SetHeight(15)
	fs:SetWidth(Fishbringer:GetWidth() - 10)
	fs:SetFont(FONT, 12)
	fs:SetWordWrap(false)
	fs:SetShadowOffset(1, -1)
	fs:SetJustifyH(db[char].alignment)
	fs:SetPoint("TOP", relativeTo, "BOTTOM", 0, 0)
	return fs
end

local function InitializeFrame()
	-- Frame madness
	if Fishbringer then
		return
	end

	local Fishbringer = CreateFrame("Frame", "Fishbringer", UIParent, "BackdropTemplate")

	Fishbringer:EnableMouse(true)
	Fishbringer:SetMovable(true)
	Fishbringer:SetUserPlaced(true)
	Fishbringer:SetHeight(150)
	Fishbringer:SetWidth(270)
	Fishbringer:SetBackdrop({
		bgFile = "Interface\\ChatFrame\\ChatFrameBackground", 
		tile = true, 
		tileSize = 16, 
		insets = {
			left = 4, 
			right = 4, 
			top = 4,
			bottom = 4
		},
	})
	Fishbringer:SetBackdropColor(0, 0, 0, 0)
	Fishbringer:SetScript("OnMouseDown", function(self) 
		if IsAltKeyDown() then 
			self:SetBackdropColor(0, 0, 0, .6)
			self:StartMoving() 
		end 
	end)
	Fishbringer:SetScript("OnMouseUp", function(self) 
		self:StopMovingOrSizing()
		self:SetBackdropColor(0, 0, 0, 0)
	end)
	Fishbringer:SetPoint("RIGHT", UIParent, "RIGHT", -10, 0)

	if not db[char].isShown then
		Fishbringer:Hide()
	end

	local title = Fishbringer:CreateFontString(nil, "OVERLAY")
	title:SetHeight(15)
	title:SetWidth(Fishbringer:GetWidth() - 10)
	title:SetPoint("TOPLEFT", Fishbringer, "TOPLEFT", 3, -10)
	title:SetJustifyH(db[char].alignment)
	title:SetFont(FONT, 16)
	title:SetShadowOffset(1, -1)

	Fishbringer.title = title
	setTitleText()

	local zoneInfo = Fishbringer:CreateFontString(nil, "OVERLAY")
	zoneInfo:SetHeight(50)
	zoneInfo:SetWidth(Fishbringer:GetWidth() - 10)
	zoneInfo:SetPoint("TOP", Fishbringer.title, "BOTTOM", 0, 0)
	zoneInfo:SetJustifyH(db[char].alignment)
	zoneInfo:SetFont(FONT, 12)
	zoneInfo:SetShadowOffset(1, -1)
	Fishbringer.zoneInfo = zoneInfo

	local catchRate = Fishbringer:CreateFontString(nil, "OVERLAY")
	catchRate:SetHeight(15)
	catchRate:SetWidth(Fishbringer:GetWidth() - 10)
	catchRate:SetPoint("TOP", Fishbringer.zoneInfo, "BOTTOM", 0, 0)
	catchRate:SetJustifyH(db[char].alignment)
	catchRate:SetFont(FONT, 14)
	catchRate:SetWordWrap(false)
	catchRate:SetShadowOffset(1, -1)
	Fishbringer.catchRate = catchRate

	Fishbringer.content = createTextLine(Fishbringer.catchRate)
	Fishbringer.fishNeeded = createTextLine(Fishbringer.content)
	Fishbringer.fishCount = createTextLine(Fishbringer.content)
	Fishbringer.fishCount:SetPoint("TOP", Fishbringer.fishNeeded, "BOTTOM", 0, -7)

	if not db[char].isFishCountShown then
		Fishbringer.fishCount:Hide()
	end
	if not db[char].isTitleShown then
		Fishbringer.title:Hide()
	end
end

local function UpdateFishingSkill(self, event, text)
	if event == "SKILL_LINES_CHANGED" or (event == "CHAT_MSG_SKILL" and text and string.find(text,"Fishing")) then
		resetCounterTime = GetTime()
		return UpdateSkill(false)
	end
end

fb:SetScript("OnEvent", function(self, event, ...)
	self[event](self, event, ...)
end)

fb.PLAYER_ENTERING_WORLD = function()
	CheckForFishingPole()
	UpdateFishCount(false)
end

fb.ADDON_LOADED = function(self, event, addon)
	if addon ~= "Fishbringer" then
		return
	end
	InitializeDB(false)
	InitializeFrame()
end

fb.CHAT_MSG_SKILL = UpdateFishingSkill
fb.SKILL_LINES_CHANGED = UpdateFishingSkill
fb.LOOT_READY = IncrementFishCount
fb.LOOT_CLOSED = LootClosed
fb.ZONE_CHANGED_NEW_AREA = UpdateCatchInfo
fb.ZONE_CHANGED = UpdateCatchInfo
fb.UNIT_INVENTORY_CHANGED = CheckForFishingPole

local function ShowHelp()
	Print(L["Nat Pagle would be proud of you."])
	Print(L["- /fishbringer show - Toggles visibility."])
	Print(L["- /fishbringer align - Cycles through text alignment."])
	Print(L["- /fishbringer count - Toggles fish count visibility."])
	Print(L["- /fishbringer reset - Resets the fish database."])
	Print(L["- /fishbringer color - Enables/disables gradient color."])
	Print(L["- /fishbringer title - Enables/disables title."])
end

SlashCmdList["FISHBRINGER"] = function(cmdArg)
	local arg = strlower(cmdArg)
	if arg == "align" then
		CycleAlignment()
	elseif arg == "show" or arg == "hide" then
		Toggle()
	elseif arg == "count" then
		ToggleFishCount()
	elseif arg == "reset" then
		InitializeDB(true)
		UpdateSkill(true)
		UpdateCatchInfo()
	elseif arg == "color" then
		toggleColor()
	elseif arg == "title" then
		toggleTitle()
	else
		ShowHelp()
	end
end

SLASH_FISHBRINGER1 = "/fishbringer"
-- Hail to Fishing Buddy!
if not select(4, C_AddOns.GetAddOnInfo"FishingBuddy") then
	SLASH_FISHBRINGER2 = "/fb"
end

Print(L["Pack yer bags, we be leavin' fer fishin'!"])
