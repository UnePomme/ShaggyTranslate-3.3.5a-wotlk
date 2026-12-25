-- ShaggyTranslate (standalone): the first time it runs, its settings and data are brought over from the ShaggyAIO pack
-- (when that pack is installed). Nothing in the pack is changed.
local ADDON, DBNAME = "ShaggyTranslate", "ShaggyTranslateDB"
local function Copy(t)
	if type(t) ~= "table" then return t end
	local c = {}
	for k, v in pairs(t) do c[k] = Copy(v) end
	return c
end

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(self, event, name)
	if event == "PLAYER_LOGIN" then
		self:UnregisterEvent("PLAYER_LOGIN")
		if Shaggy_ModuleIsOn and Shaggy_ModuleIsOn("Translate") then
			DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99" .. ADDON .. "|r: the ShaggyAIO pack's own " .. ADDON ..
				" is switched on, so this separate copy is off. Switch it off in Shaggy_Hub to use this one.")
		end
		return
	end
	if name ~= ADDON then return end
	self:UnregisterEvent("ADDON_LOADED")
	if Shaggy_ModuleIsOn and Shaggy_ModuleIsOn("Translate") then return end
	local db = _G[DBNAME]
	if type(db) ~= "table" then db = {} _G[DBNAME] = db end
	if not db.importedFromAIO and type(ShaggyCoreCharDB) == "table" then
		if db.translate == nil and ShaggyCoreCharDB.translate ~= nil then db.translate = Copy(ShaggyCoreCharDB.translate) end
		db.importedFromAIO = true
	end
end)
