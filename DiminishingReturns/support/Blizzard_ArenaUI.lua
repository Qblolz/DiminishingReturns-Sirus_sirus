local addon = DiminishingReturns
if not addon then return end

local db
local function GetDatabase()
	return db.profile, db
end

local function InitDatabase()
	if db then return end

	db = addon.db:RegisterNamespace('Blizzard_ArenaUI', {profile={
		enabled = true,
		iconSize = 16,
		direction = 'LEFT',
		spacing = 2,
		anchorPoint = 'RIGHT',
		relPoint = 'LEFT',
		xOffset = -4,
		yOffset = -2,
	}})

	addon:RegisterFrameConfig(addon.L['Blizzard: arena enemies'], GetDatabase)
end

local attached = {}
local function SetupFrame(frame)
	if not attached[frame] then
		attached[frame] = addon:SpawnFrame(frame, frame, GetDatabase)
	end
	return attached[frame]
end

function addon:AttachCompactArena(group)
	if not group or not group.memberUnitFrames then return end
	InitDatabase()
	for _, member in ipairs(group.memberUnitFrames) do
		SetupFrame(member)
	end
end

addon:RegisterAddonSupport('Blizzard_ArenaUI', function()
	InitDatabase()
	for i = 1,5 do
		addon:RegisterFrame('ArenaEnemyFrame'..i, SetupFrame)
	end
	
end)

addon:RegisterAddonSupport('sArena', function()
	local db = addon.db:RegisterNamespace('sArena', {profile={
		enabled = true, iconSize = 20, direction = 'LEFT', spacing = 2,
		anchorPoint = 'RIGHT', relPoint = 'LEFT', xOffset = -4, yOffset = -2,
	}})
	local function GetDatabase()
		return db.profile, db
	end
	addon:RegisterFrameConfig('sArena', GetDatabase)
	local function SetupFrame(frame)
		return addon:SpawnFrame(frame.displayFrame or frame, frame, GetDatabase)
	end
	for i = 1,5 do
		addon:RegisterFrame('sArenaEnemyFrame'..i, SetupFrame)
	end
end)

