--[[
Diminishing Returns - Attach diminishing return icons to unit frames.
Copyright 2009-2012 Adirelle (adirelle@gmail.com)
All rights reserved.
--]]

local addon = _G.DiminishingReturns
if not addon then return end

-- FrameXML is a internal fake to have this working like other support
addon:RegisterAddonSupport('FrameXML', function()
	--<GLOBALS
	local _G = _G
	local CreateFrame = _G.CreateFrame
	local GetBuildInfo = _G.GetBuildInfo
	local gsub = _G.gsub
	--GLOBALS>

	local defaults = {
		profile = {
			['**'] = {
				enabled = true,
				iconSize = 16,
				spacing = 2,
			},
			player = {
				direction = 'RIGHT',
				anchorPoint = 'BOTTOMLEFT',
				relPoint = 'TOPLEFT',
				xOffset = 110,
				yOffset = -20,
			},
			target = {
				direction = 'RIGHT',
				anchorPoint = 'BOTTOMLEFT',
				relPoint = 'TOPLEFT',
				xOffset = 8,
				yOffset = -20,
			},
			party = {
				direction = 'RIGHT',
				anchorPoint = 'TOPLEFT',
				relPoint = 'TOPRIGHT',
				xOffset = -8,
				yOffset = -28,
			}
		}
	}
	defaults.profile.focus = defaults.profile.target
	defaults.profile.party = defaults.profile.target

	local db = addon.db:RegisterNamespace('Blizzard', defaults)

	local function RegisterFrame(name, unit)
		local refUnit = gsub(unit, "%d+$", "")
		local function GetDatabase() return db.profile[refUnit], db end
		addon:RegisterFrameConfig('Blizzard: '..addon.L[refUnit], GetDatabase)
		addon:RegisterFrame(name, function(frame)
			return addon:SpawnFrame(frame, frame, GetDatabase, nil, refUnit)
		end)
	end

	RegisterFrame('TargetFrame', 'target')
	RegisterFrame('FocusFrame', 'focus')
	RegisterFrame('PlayerFrame', 'player')
	for i = 1, 4 do
		RegisterFrame('PartyMemberFrame'..i, 'party'..i)
	end

	-- The Dragonflight-style client uses CompactPartyFrameMember1..5 for
	-- party frames instead of PartyMemberFrame1..4. Their unit token is
	-- stored on the frame itself (the player's own frame is "player", which
	-- is already handled by PlayerFrame above).
	local function SpawnCompactFrame(frame)
		if not frame or frame.drAttached then return end
		local unit = frame.unit
		if not unit or unit == "" then return end
		frame.drAttached = true
		local function GetDatabase() return db.profile.party, db end
		return addon:SpawnFrame(frame, frame, GetDatabase, function()
			local currentUnit = frame.unit
			if not currentUnit or currentUnit == "" or currentUnit == "player" then
				return ""
			end
			return currentUnit
		end, "party")
	end

	local function SpawnCompactFrames()
		for i = 1, 5 do
			SpawnCompactFrame(_G['CompactPartyFrameMember'..i])
		end
	end

	local retryFrame = CreateFrame('Frame')
	retryFrame:RegisterEvent('PLAYER_ENTERING_WORLD')
	retryFrame:RegisterEvent('GROUP_ROSTER_UPDATE')
	retryFrame:SetScript('OnEvent', function()
		C_Timer.After(0.2, SpawnCompactFrames)
	end)
	SpawnCompactFrames()

	return 'supported', GetBuildInfo()
end)

