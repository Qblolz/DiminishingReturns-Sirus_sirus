--[[
Diminishing Returns - Attach diminishing return icons to unit frames.
sArena (sArena Sirus Reborn / sArena_ReloadedDB) support for the 5.4.8 / Sirus client.
--]]

local addon = _G.DiminishingReturns
if not addon then return end

addon:RegisterAddonSupport('sArena_SirusReborn', function()
	--<GLOBALS
	local _G = _G
	local GetAddOnMetadata = _G.GetAddOnMetadata
	--GLOBALS>

	local db = addon.db:RegisterNamespace('sArena', {profile={
		enabled = true,
		iconSize = 28,
		direction = 'LEFT',
		spacing = 2,
		anchorPoint = 'TOPRIGHT',
		relPoint = 'TOPLEFT',
		xOffset = -8,
		yOffset = 0,
	}})

	local function GetDatabase()
		return db.profile, db
	end

	addon:RegisterFrameConfig('sArena: arena enemies', GetDatabase)

	local function SetupFrame(frame)
		if not frame or frame.drAttached then return end
		local unit = frame.unit
		if not unit or unit == "" then return end
		frame.drAttached = true
		addon:Debug('sArena:SetupFrame', frame:GetName())
		return addon:SpawnFrame(frame, frame, GetDatabase, function()
			return frame.unit or ""
		end, "arena")
	end

	for i = 1, 5 do
		SetupFrame(_G['sArenaEnemyFrame'..i])
	end

	return 'supported', GetAddOnMetadata('sArena_SirusReborn', 'Version') or 'unknown'
end)
