local addon = DiminishingReturns
if not addon then return end

local db, compactParty

local function AttachCompactParty()
	if not db or not compactParty or not compactParty.memberUnitFrames then return end
	for _, member in ipairs(compactParty.memberUnitFrames) do
		local function GetDatabase()
			local unit = member.unit or member.unitToken
			if unit and (unit == "player" or unit:match("^party[1-4]$")) then
				return db.profile[unit], db
			end
		end
		addon:SpawnFrame(member, member, GetDatabase, true)
	end
end

-- FrameXML is a internal fake to have this working like other support
addon:RegisterAddonSupport('FrameXML', function()
	
	db = addon.db:RegisterNamespace('Blizzard', {profile={
		target = {
			enabled = false,
			iconSize = 16,
			direction = 'BOTTOM',
			spacing = 2,
			anchorPoint = 'TOPLEFT',
			relPoint = 'TOPRIGHT',
			xOffset = -25,
			yOffset = -20,
		},
		focus = {
			enabled = false,
			iconSize = 16,
			direction = 'RIGHT',
			spacing = 2,
			anchorPoint = 'TOPLEFT',
			relPoint = 'BOTTOMLEFT',
			xOffset = 14,
			yOffset = 28,
		},
		player = {
			enabled = false,
			iconSize = 16,
			direction = 'BOTTOM',
			spacing = 2,
			anchorPoint = 'TOPLEFT',
			relPoint = 'TOPRIGHT',
			xOffset = -25,
			yOffset = -20,
		},
		party1 = {
			enabled = false,
			iconSize = 16,
			direction = 'RIGHT',
			spacing = 2,
			anchorPoint = 'RIGHT',
			relPoint = 'LEFT',
			xOffset = 0,
			yOffset = 0,
		},
		party2 = {
			enabled = false,
			iconSize = 16,
			direction = 'RIGHT',
			spacing = 2,
			anchorPoint = 'RIGHT',
			relPoint = 'LEFT',
			xOffset = 0,
			yOffset = 0,
		},
		party3 = {
			enabled = false,
			iconSize = 16,
			direction = 'RIGHT',
			spacing = 2,
			anchorPoint = 'RIGHT',
			relPoint = 'LEFT',
			xOffset = 0,
			yOffset = 0,
		},
		party4 = {
			enabled = false,
			iconSize = 16,
			direction = 'RIGHT',
			spacing = 2,
			anchorPoint = 'RIGHT',
			relPoint = 'LEFT',
			xOffset = 0,
			yOffset = 0,
		},
	}})

	-- После контроля враждебный неймплейт пропадает. Иконка остаётся на фрейме цели и фокуса.
	if db.profile.trackControlledTarget == nil then
		db.profile.target.enabled = true
		db.profile.focus.enabled = true
		db.profile.trackControlledTarget = true
	end
	
	local function RegisterFrame(name, unit)
		local function GetDatabase() return db.profile[unit], db end
		local label = unit == 'player' and PLAYER or addon.L[unit]
		addon:RegisterFrameConfig('Blizzard: '..label, GetDatabase)
		addon:RegisterFrame(name, function(frame)
			return addon:SpawnFrame(frame, frame, GetDatabase)
		end)
	end

	RegisterFrame('TargetFrame', 'target')
	RegisterFrame('FocusFrame', 'focus')
	RegisterFrame('PlayerFrame', 'player')
	for i = 1,4 do
		RegisterFrame('PartyMemberFrame'..i, 'party'..i)
	end
	AttachCompactParty()
end)

addon:RegisterAddonSupport('Blizzard_CompactRaidFrames', function()
	compactParty = CompactPartyFrame
	AttachCompactParty()
	addon:AttachCompactArena(CompactArenaFrame)
end)

