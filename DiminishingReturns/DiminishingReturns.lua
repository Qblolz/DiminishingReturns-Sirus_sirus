-- Addon creation and initialization

DiminishingReturns = CreateFrame("Frame")
local addon = DiminishingReturns
local messages = {
	UpdateDR = true, RemoveDR = true, EnableDR = true, DisableDR = true,
	SetTestMode = true, OnConfigChanged = true, OnFrameConfigChanged = true, OnProfileChanged = true,
}
local function HandleGameEvent(method)
	return function(frame, event)
		if not messages[event] then return method(frame, event) end
	end
end

function addon:EmbedEvents(frame)
	LibStub('LibAdiEvent-1.0').Embed(frame)
	frame.__RegisterEvent = HandleGameEvent(frame.__RegisterEvent)
	frame.__UnregisterEvent = HandleGameEvent(frame.__UnregisterEvent)
	frame:SetMessageChannel(self)
end
addon:EmbedEvents(addon)

-- Debugging code
if tekDebug then
	local frame = tekDebug:GetFrame("DiminishingReturns")
	function addon:Debug(...) frame:AddMessage(strjoin(" ", tostringall(...))) end
else
	function addon.Debug() end
end

local DEFAULT_CONFIG = {
	learnCategories = true,
	categories = { ['*'] = false },
	resetDelay = LibStub('DRData-1.0'):GetResetTime(),
	pveMode = false,
	soundAtReset = false,
	resetSound = LibStub('LibSharedMedia-3.0'):GetDefault('sound'),
	bigTimer = false,
}
addon.DEFAULT_CONFIG = DEFAULT_CONFIG

function addon:OnProfileChanged()
	self:CheckActivation()
	self:TriggerMessage('OnProfileChanged')
end

local function OnLoad(self, event, name, ...)
	if name:lower() ~= "diminishingreturns" then return end
	self:UnregisterEvent('ADDON_LOADED', OnLoad)
	OnLoad = nil
	
	local db = LibStub('AceDB-3.0'):New("DiminishingReturnsDB", {profile=DEFAULT_CONFIG})
	db.RegisterCallback(self, 'OnProfileChanged')
	db.RegisterCallback(self, 'OnProfileCopied', 'OnProfileChanged')
	db.RegisterCallback(self, 'OnProfileReset', 'OnProfileChanged')
	self.db = db
	
	-- Optional LibDualSpec-1.0 support
	local LibDualSpec = LibStub('LibDualSpec-1.0', true)
	if LibDualSpec then
		self.LibDualSpec = LibDualSpec
		LibDualSpec:EnhanceDatabase(db, "Diminishing Returns")
	end

	addon:LoadAddonSupport()

	if IsLoggedIn() then
		self:CheckActivation('OnLoad')
	end
end

addon:RegisterEvent('ADDON_LOADED', OnLoad)

-- Test mode
function addon:SetTestMode(mode)
	self.testMode = mode
	addon:TriggerMessage('SetTestMode', self.testMode)
end

SLASH_DRTEST1 = "/drtest"
SlashCmdList.DRTEST = function()
	addon:SetTestMode(not addon.testMode)
end
