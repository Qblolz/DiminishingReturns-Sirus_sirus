local addon = DiminishingReturns

if not addon then return end

addon:RegisterAddonSupport('XPerl', function()
      local defaults = {
            enabled = true,
            iconSize = 24,
            direction = 'RIGHT',
            spacing = 2,
            anchorPoint = 'BOTTOMLEFT',
            relPoint = 'TOPLEFT',
            xOffset = 4,
            yOffset = 4,
      }

		local db = addon.db:RegisterNamespace('XPerl', {profile={
			target = defaults,
			focus  = defaults,
			player = defaults,
		}})

		local function ucfirst(s)
			return s:sub(1,1):upper()..s:sub(2)
		end

      local function RegisterFrame(unit)
		local function GetDatabase() return db.profile[unit], db end
		local label = unit == 'player' and PLAYER or addon.L[unit]
		addon:RegisterFrameConfig('XPerl: '..label, GetDatabase)
		return addon:RegisterFrame('XPerl_'..ucfirst(unit), function(frame)
			  return addon:SpawnFrame(frame, frame, GetDatabase)
		end)

      end

      local gotTarget = RegisterFrame('target')
      local gotFocus  = RegisterFrame('focus')
      local gotPlayer = RegisterFrame('player')

	if (not gotTarget or not gotFocus or not gotPlayer) and type(XPerl_SecureUnitButton_OnLoad) == 'function' then
            hooksecurefunc('XPerl_SecureUnitButton_OnLoad', addon.CheckFrame)
      end
end)
