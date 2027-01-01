-- ShaggyTranslate (standalone): when the ShaggyAIO pack is loaded with its own ShaggyTranslate module switched on, this copy
-- stays off (switch that module off in Shaggy_Hub to use this one)
if Shaggy_ModuleIsOn and Shaggy_ModuleIsOn("Translate") then return end
--[[
	ShaggyTranslate (new code by Shaggy): English <-> Spanish and English <-> Portuguese chat translation, all inside the game.
	The translating is done by Shaggy_Phrasebook.lua (word lists, phrases and a few grammar rules; rough on
	purpose). Nothing outside the game is used: no companion program, no internet.
	- Chat you receive (say, yell, party, raid, battleground, guild, officer, whispers, and optionally your numbered
	  channels) that is in the other language is printed translated under the original:  ST [Guild] Name (es): ...
	  Whispers also get the line in that person's WIM window, or their conversation in ShaggyMessenger.
	- Sending:  /spanish need a tank for heroic  posts the Spanish to the channel it was typed in (also from a WIM
	  whisper window);  /english ...  does the same the other way;  /st ...  translates into the language that
	  is not yours. What you typed is shown to you under the posted line (only you see it).
	- /stranslate (or the Shaggy Minimap Menu) opens the options: your language, which chats are translated
	  (a pick list: say, party, guild, whispers, each numbered channel ...), and incoming translation on / off.
	Earlier versions sent chat to a companion program (Google Translate) through a line of coloured pixels on the
	screen. That was cut in 3.0.93; the files are kept in the pack's _cut folder (ShaggyTranslate-companion).
	Uses no Blizzard dropdown menus (those can block Set Focus in unit menus).
]]
-- code, name, and the word for its chat command where the name will not do
local LANGS = { { "en", "English" }, { "es", "Spanish" }, { "br", "Portuguese (Brazil)", "brazilian" }, { "pt", "Portuguese (Portugal)", "portugal" } }
local LOCALE = { enUS = "en", enGB = "en", esES = "es", esMX = "es", ptBR = "br", ptPT = "pt" }
local OWN = LOCALE[GetLocale()] or "en"
local NAME = {}
for _, l in ipairs(LANGS) do NAME[l[1]] = l[2] end
local DB
-- the language on the other side of "lang": yours, or for your own the one picked as "the other language"
local function Other(lang)
	local d = DB()
	if lang ~= d.read then return d.read end
	return d.other
end

-- settings: in ShaggyTranslateDB (saved per character)
local function Store()
	ShaggyTranslateDB = ShaggyTranslateDB or {}
	return ShaggyTranslateDB
end
function DB()
	local store = Store()
	local d = store.translate
	if not d then d = {} store.translate = d end
	if not NAME[d.read] then d.read = OWN end                              -- your language: chat is translated into it
	if not NAME[d.other] or d.other == d.read then d.other = (d.read == "es") and "en" or "es" end   -- the one /st writes in
	if d.incoming == nil then d.incoming = (d.bridge ~= false) end         -- (bridge = the setting's old name)
	if d.channels == nil then d.channels = true end                        -- (old tick box: numbered channels on / off)
	if type(d.chats) ~= "table" then d.chats = {} end                      -- chat name -> false when switched off
	return d
end
-- which chats are translated: "Say", "Guild" ... and "#general", "#trade" ... for numbered channels (all on by default)
local TYPES = { "Say", "Yell", "Party", "Raid", "Raid Warning", "Battleground", "Guild", "Officer", "Whisper" }
local function ChatOn(key)
	local d = DB()
	local v = d.chats[key]
	if v == nil then
		if key:sub(1, 1) == "#" then return d.channels ~= false end
		return true
	end
	return v
end
local function Print(msg) DEFAULT_CHAT_FRAME:AddMessage("|cff66ccffShaggyTranslate|r: " .. msg) end

------------------------------------------------------------------------
-- chat you receive
------------------------------------------------------------------------
local LABEL = {
	CHAT_MSG_SAY = "Say", CHAT_MSG_YELL = "Yell", CHAT_MSG_PARTY = "Party", CHAT_MSG_PARTY_LEADER = "Party",
	CHAT_MSG_RAID = "Raid", CHAT_MSG_RAID_LEADER = "Raid", CHAT_MSG_RAID_WARNING = "Raid Warning",
	CHAT_MSG_BATTLEGROUND = "Battleground", CHAT_MSG_BATTLEGROUND_LEADER = "Battleground",
	CHAT_MSG_GUILD = "Guild", CHAT_MSG_OFFICER = "Officer", CHAT_MSG_WHISPER = "Whisper", CHAT_MSG_CHANNEL = true,
}
local recent = {}
local wimLines
-- the game's word that a whisper of yours went out: the note waiting for it may be shown
local sent = CreateFrame("Frame")
sent:RegisterEvent("CHAT_MSG_WHISPER_INFORM")
sent:SetScript("OnEvent", function(self, event, msg, who)
	if not wimLines or type(who) ~= "string" then return end
	who = who:lower():gsub("%-.*$", "")
	for _, e in ipairs(wimLines) do
		if e.wait and type(e[1]) == "string" and e[1]:lower():gsub("%-.*$", "") == who then e.wait = nil e[3] = GetTime() + .3 break end
	end
end)
-- translated whispers for WIM: added a moment later, so WIM has shown the original line (and made the window) first
wimLines = {}
local wimTimer = CreateFrame("Frame") wimTimer:Hide()
wimTimer:SetScript("OnUpdate", function(self)
	local now, left = GetTime(), 0
	for i = #wimLines, 1, -1 do
		local e = wimLines[i]
		-- a whisper you sent: its note waits until the game says the whisper went out. No word within 4 seconds:
		-- it did not arrive (the player is offline, or ignores you), and the note says so
		if e.wait and now >= e.dead then
			e.wait = nil
			e[3] = now
			e[2] = ("|cff66ccffST|r: not delivered (%s is offline or ignoring you): %s"):format(tostring(e[1]), e.text)
			e[4] = e[2]
		end
		if not e.wait and now >= e[3] then
			table.remove(wimLines, i)
			local info = ChatTypeInfo and ChatTypeInfo[e[5] or "WHISPER"]
			local r, g, b = info and info.r or 1, info and info.g or .5, info and info.b or 1
			if e[4] then DEFAULT_CHAT_FRAME:AddMessage(e[4], r, g, b) end   -- a line for the chat frame
			local all = e[1] and WIM and WIM.windows and WIM.windows.active and WIM.windows.active.whisper
			local win = all and (all[e[1]] or all[e[1]:sub(1, 1):upper() .. e[1]:sub(2):lower()])
			if win and win.AddMessage then pcall(win.AddMessage, win, e[2], r, g, b) end
			-- and into that person's conversation in ShaggyMessenger
			if e[1] and ShaggyMessenger and ShaggyMessenger.Note then pcall(ShaggyMessenger.Note, e[1], e[2]) end
		else left = left + 1 end
	end
	if left == 0 then self:Hide() end
end)
local listen = CreateFrame("Frame")
for e in pairs(LABEL) do listen:RegisterEvent(e) end
-- the game's own languages (Orcish, Common ...): do you speak this one?
local function Speaks(language)
	if not language or language == "" then return true end
	for i = 1, (GetNumLanguages and GetNumLanguages() or 0) do if GetLanguageByIndex(i) == language then return true end end
	return false
end
local lastGame            -- the last line guessed at: { who, language, what was shown, the guesses word by word }
listen:SetScript("OnEvent", function(self, event, msg, sender, language, chanName)
	if type(msg) ~= "string" or msg == "" or not sender or sender == UnitName("player") then return end
	-- said in a language of the game that you do not speak: the game has put made-up words in its place. A guess at
	-- what it was (Shaggy_GameLanguages.lua), whatever the setting for chat in Spanish is
	if not Speaks(language) and ShaggyGameLanguages and DB().game ~= false then
		local clean = msg:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h", ""):gsub("|h", "")
		local ok, name, guess, whole, detail = pcall(ShaggyGameLanguages.Read, clean, language)
		if ok and name and guess and guess:find("%a") then
			lastGame = { sender, language, clean, detail }
			local info = ChatTypeInfo and ChatTypeInfo[event:sub(10)]
			DEFAULT_CHAT_FRAME:AddMessage(("|cff66ccffST|r [%s] %s (%s, a guess): %s"):format(LABEL[event] == true and "Channel" or LABEL[event], sender, language, guess),
				info and info.r or 1, info and info.g or .75, info and info.b or .75)
		end
		return
	end
	if not DB().incoming or not ShaggyPhrasebook then return end
	local label = LABEL[event]
	if event == "CHAT_MSG_CHANNEL" then
		label = (chanName or "Channel"):gsub("^%d+%.%s*", ""):gsub("%s+%-.*$", "")
		if not ChatOn("#" .. label:lower()) then return end
	elseif not ChatOn(label) then return end
	-- the same line from the same person within 30 s (trade spam) only once
	local key, now = sender .. "\001" .. msg, GetTime()
	if recent[key] and now - recent[key] < 30 then return end
	recent[key] = now
	if math.random(50) == 1 then for k, t in pairs(recent) do if now - t > 30 then recent[k] = nil end end end
	local to = DB().read
	local clean = msg:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h", ""):gsub("|h", "")
	local ok, from = pcall(ShaggyPhrasebook.Detect, clean, DB().other)
	-- ("pt" is Portuguese from either country)
	if not ok or not from or from == to or (from == "pt" and (to == "br" or to == "pt")) then return end
	local ok2, res, unknown, total = pcall(ShaggyPhrasebook.Translate, clean, from, to)
	-- shown only when it changed something and at least half the words were known
	if not ok2 or not res or res == "" or res:lower() == clean:lower() or (unknown or 0) * 2 > (total or 1) then return end
	local info = ChatTypeInfo and ChatTypeInfo[event:sub(10)]
	DEFAULT_CHAT_FRAME:AddMessage(("|cff66ccffST|r [%s] %s (%s): %s"):format(label, sender, from, res),
		info and info.r or 1, info and info.g or .75, info and info.b or .75)
	if event == "CHAT_MSG_WHISPER" then   -- also into that person's WIM window, right under their line
		wimLines[#wimLines + 1] = { sender, ("|cff66ccffST|r (%s): %s"):format(from, res), GetTime() + .2 }
		wimTimer:Show()
	end
end)

------------------------------------------------------------------------
-- sending:  /spanish text,  /english text,  /st text
------------------------------------------------------------------------
local function FindLang(word)
	word = (word or ""):lower()
	if word == "" then return end
	for _, l in ipairs(LANGS) do
		if l[1] == word or l[2]:lower() == word or l[3] == word then return l[1] end
	end
	if #word >= 3 then
		for _, l in ipairs(LANGS) do
			if l[2]:lower():sub(1, #word) == word then return l[1] end
		end
	end
end

-- fallback when the channel can't be worked out: the translation is put into a chat box, to send with Enter
local reopen
local reopener = CreateFrame("Frame") reopener:Hide()
reopener:SetScript("OnUpdate", function(self, elapsed)
	self.t = (self.t or 0) + elapsed
	if self.t < .1 then return end
	self.t = 0
	self:Hide()
	local p = reopen
	reopen = nil
	if not p then return end
	if p.box then
		if p.box.SetText then p.box:SetText(p.text or "") end
		if p.box.SetFocus then p.box:SetFocus() end
		return
	end
	ChatFrame_OpenChat(p.text or "")   -- the game puts the text in on the next frame
end)

local DIRECT = { SAY = true, YELL = true, PARTY = true, RAID = true, GUILD = true, OFFICER = true, BATTLEGROUND = true, RAID_WARNING = true, EMOTE = true }
local function Send(lang, text, editBox)
	text = (text or ""):gsub("^%s+", "")
	if not lang or text == "" then
		Print("type  /spanish hello there,  /portuguese hello there  (or /english hola).  /stranslate opens the options.")
		return
	end
	if not ShaggyPhrasebook then Print("the phrasebook did not load.") return end
	local from = Other(lang)
	if lang == DB().read then          -- into your own language: from whatever the text looks like
		local okd, seen = pcall(ShaggyPhrasebook.Detect, text, from)
		if okd and seen == "pt" then from = (from == "pt") and "pt" or "br" elseif okd and seen and seen ~= lang then from = seen end
	end
	local ok, res = pcall(ShaggyPhrasebook.Translate, text, from, lang)
	if not ok or not res or res == "" then Print("could not translate that.") return end
	local focus = GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()
	local name = editBox and editBox.GetName and editBox:GetName() or ""
	local kind, target
	if focus and focus ~= editBox and focus == _G.ShaggyMessengerBox and ShaggyMessenger and (ShaggyMessenger.Target or ShaggyMessenger.Selected) then
		-- typed in ShaggyMessenger's box: to whoever its open tab talks to (a whisper to the person whose
		-- conversation is open, the guild, the group, a channel)
		if ShaggyMessenger.Target then
			kind, target = ShaggyMessenger.Target()
		else
			local who = ShaggyMessenger.Selected()
			if who then kind, target = "WHISPER", who end
		end
	elseif focus and focus ~= editBox and focus.GetParent then
		-- another box has the keyboard: a WIM window (it passes its slash commands on to the chat box)
		local w = focus:GetParent()
		if w and w.type == "whisper" and w.theUser and not w.isBN then kind, target = "WHISPER", w.theUser
		elseif w and w.type == "chat" and w.chatType and DIRECT[tostring(w.chatType):upper()] then kind = tostring(w.chatType):upper() end
	elseif name:match("^ChatFrame%d*EditBox$") then
		local t = editBox:GetAttribute("chatType") or "SAY"
		if t == "WHISPER" then kind, target = t, editBox:GetAttribute("tellTarget")
		elseif t == "CHANNEL" then kind, target = t, editBox:GetAttribute("channelTarget")
		elseif DIRECT[t] then kind = t end
	end
	if kind and (target or (kind ~= "WHISPER" and kind ~= "CHANNEL")) then
		if #res > 255 then   -- one chat line holds 255 bytes; don't cut through an accented letter
			res = res:sub(1, 255)
			while #res > 0 and res:byte(-1) >= 128 and res:byte(-1) < 192 do res = res:sub(1, -2) end
			if #res > 0 and res:byte(-1) >= 192 then res = res:sub(1, -2) end
		end
		SendChatMessage(res, kind, nil, target)
		-- what you typed, shown to you only, under the line that was sent (chat frame, and the WIM window for whispers)
		local where = (kind == "WHISPER") and ("To " .. tostring(target)) or (kind == "CHANNEL") and ("Channel " .. tostring(target)) or (kind:sub(1, 1) .. kind:sub(2):lower():gsub("_", " "))
		wimLines[#wimLines + 1] = { (kind == "WHISPER") and target or nil, ("|cff66ccffST|r (%s): %s"):format(from, text), GetTime() + .6,
			("|cff66ccffST|r [%s] (%s): %s"):format(where, from, text), kind }
		if kind == "WHISPER" then
			local e = wimLines[#wimLines]
			e.wait, e.dead, e.text = true, GetTime() + 4, text
		end
		wimTimer:Show()
		return
	end
	if name:match("^ChatFrame%d*EditBox$") and (focus == nil or focus == editBox) then reopen = { text = res }
	elseif focus and focus.SetText then reopen = { box = focus, text = res } end
	if reopen then reopener:Show() end
	Print(NAME[lang] .. ": " .. res)
end

------------------------------------------------------------------------
-- the game's own languages:  /stsee text,  /stsay words,  /stwords,  /stlast
------------------------------------------------------------------------
-- the language you are speaking now (the one picked in the chat box, or your first): the name its made-up words are
-- kept under, and the name to send a line with. Where the game is not in English the names are not known: your
-- side's own language is taken then, which is the one you speak unless you picked another.
local function Speaking(editBox)
	local GL = ShaggyGameLanguages
	local l = editBox and editBox.language
	if (not l or l == "") and GetDefaultLanguage then l = GetDefaultLanguage("player") end
	if GL and l and GL.Has(l) then return l, l end
	local side = UnitFactionGroup and UnitFactionGroup("player")
	if side == "Alliance" then return "Common" elseif side == "Horde" then return "Orcish" end
	return l
end
local function NoLanguage(l)
	Print("the made-up words of " .. tostring(l or "your language") .. " are not known here.")
end
-- /stsee follow me: what those who do not speak your language see, and what ShaggyTranslate would make of it
SLASH_SHAGGYSTSEE1 = "/stsee"
SlashCmdList.SHAGGYSTSEE = function(msg, editBox)
	local GL, l = ShaggyGameLanguages, Speaking(editBox)
	msg = (msg or ""):gsub("^%s+", "")
	if msg == "" then Print("type  /stsee follow me  to see what a line looks like to those who do not speak your language.") return end
	if not (GL and GL.Has(l)) then NoLanguage(l) return end
	local made = GL.Scramble(msg, l)
	local _, guess = GL.Read(made, l)
	Print(("said in %s, they see: |cffffffff%s|r"):format(l, made))
	Print(("with ShaggyTranslate they read: |cffffffff%s|r"):format(guess or "?"))
end
-- /stwords: the made-up words of your language (the ones that read as real words first)
SLASH_SHAGGYSTWORDS1 = "/stwords"
SlashCmdList.SHAGGYSTWORDS = function(msg, editBox)
	local GL, l = ShaggyGameLanguages, Speaking(editBox)
	if not (GL and GL.Has(l)) then NoLanguage(l) return end
	Print(("whatever you say in %s, those who do not speak it see only these made-up words. Send some with  /stsay no ha"):format(l))
	if GL.Real(l) then Print("they read as real words: |cffffffff" .. GL.Real(l) .. "|r") end
	local all = GL.All(l)
	table.sort(all, function(a, b) if #a ~= #b then return #a < #b end return a:lower() < b:lower() end)
	local line = {}
	for i, w in ipairs(all) do
		line[#line + 1] = w:lower()
		if #line == 14 or i == #all then Print("|cffaaaaaa" .. table.concat(line, "  ") .. "|r") line = {} end
	end
end
-- /stsay no ha: says something that is shown to the other side as exactly these made-up words
SLASH_SHAGGYSTSAY1 = "/stsay"
SlashCmdList.SHAGGYSTSAY = function(msg, editBox)
	local GL = ShaggyGameLanguages
	local l, sendAs = Speaking(editBox)
	msg = (msg or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if msg == "" then Print("type  /stsay no ha  with words from  /stwords : the other side is shown exactly those.") return end
	if not (GL and GL.Has(l)) then NoLanguage(l) return end
	local send, missing = {}, {}
	for w in msg:gmatch("%S+") do
		local typed = GL.TypeFor(w, l)
		if typed then send[#send + 1] = typed else missing[#missing + 1] = w end
	end
	if #missing > 0 then
		Print(("%s has no made-up word \"%s\". /stwords lists the ones it has."):format(l, table.concat(missing, "\", \"")))
		return
	end
	local line = table.concat(send, " ")
	local kind = "SAY"
	if editBox and editBox.GetAttribute and editBox:GetAttribute("chatType") == "YELL" then kind = "YELL" end
	SendChatMessage(line, kind, sendAs)
	Print(("those who do not speak %s see: |cffffffff%s|r"):format(l, GL.Scramble(line, l)))
end
-- /stlast: the other words the last guess could have been
SLASH_SHAGGYSTLAST1 = "/stlast"
SlashCmdList.SHAGGYSTLAST = function()
	if not lastGame then Print("nothing said in a language you do not speak has been guessed at yet.") return end
	Print(("%s, in %s: |cffaaaaaa%s|r"):format(lastGame[1], tostring(lastGame[2]), lastGame[3]))
	for i, d in ipairs(lastGame[4] or {}) do
		local t = {}
		for _, c in ipairs(d) do t[#t + 1] = ("%s %d%%"):format(c[1], math.floor(c[2] * 100 + 0.5)) end
		if #t > 1 then Print(("  %d: %s"):format(i, table.concat(t, ",  "))) end
	end
end

-- /st text = into the language that is not yours;  /st spanish text also works
SLASH_SHAGGYST1 = "/st"
SlashCmdList.SHAGGYST = function(msg, editBox)
	msg = (msg or ""):gsub("^%s+", "")
	local first, rest = msg:match("^(%S+)%s+(.+)$")
	local lang = FindLang(first)
	Send(lang or Other(DB().read), lang and rest or msg, editBox)
end
for _, l in ipairs(LANGS) do
	local id = "SHAGGYST_" .. l[1]:upper()
	_G["SLASH_" .. id .. "1"] = "/" .. (l[3] or l[2]:lower())
	SlashCmdList[id] = function(msg, editBox) Send(l[1], msg, editBox) end
end
-- /portuguese writes Brazilian unless Portugal is picked as the other language; /ptbr and /ptpt say which
SLASH_SHAGGYST_BR2 = "/ptbr"
SLASH_SHAGGYST_PT2 = "/ptpt"
SLASH_SHAGGYST_PORTUGUESE1 = "/portuguese"
SlashCmdList.SHAGGYST_PORTUGUESE = function(msg, editBox) Send((DB().other == "pt") and "pt" or "br", msg, editBox) end

------------------------------------------------------------------------
-- window
------------------------------------------------------------------------
local win
local lists = {}
-- the numbered channels you are in right now (General, Trade, your own ...)
local function Channels()
	local out, list = {}, { GetChannelList() }
	for i = 2, #list, 2 do
		if type(list[i]) == "string" and list[i] ~= "" then out[#out + 1] = list[i] end
	end
	return out
end
local function Refresh()
	if not win then return end
	local d = DB()
	win.read:SetText(NAME[d.read] .. "   (chat in the others is translated into it)")
	win.other:SetText(NAME[d.other] .. "   (/st writes in it)")
	win.incoming:SetChecked(d.incoming)
	win.game:SetChecked(d.game ~= false)
	-- the chats line: "all", or the ones that are on
	local on, total = {}, 0
	for _, t in ipairs(TYPES) do total = total + 1 if ChatOn(t) then on[#on + 1] = t end end
	for _, c in ipairs(Channels()) do total = total + 1 if ChatOn("#" .. c:lower()) then on[#on + 1] = c end end
	local text = (#on == total) and "all" or (#on == 0) and "none" or table.concat(on, ", ")
	if #text > 52 then text = #on .. " of " .. total .. " chats" end
	win.chats:SetText(text)
end

-- a small pick-list under a button (no Blizzard dropdowns)
local function MakeList(button, key)
	local list = CreateFrame("Frame", nil, win)
	list:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
	list:SetBackdropColor(0, 0, 0, .95)
	list:SetFrameStrata("FULLSCREEN_DIALOG")
	list:SetPoint("TOPLEFT", button, "BOTTOMLEFT", 0, 2)
	list:SetWidth(200) list:SetHeight(#LANGS * 16 + 12)
	for i, l in ipairs(LANGS) do
		local b = CreateFrame("Button", nil, list)
		b:SetHeight(16) b:SetWidth(188)
		b:SetPoint("TOPLEFT", 6, -6 - (i - 1) * 16)
		b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
		local fs = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
		fs:SetPoint("LEFT", 4, 0)
		fs:SetText(l[2] .. (l[1] == OWN and " (yours)" or ""))
		b:SetScript("OnClick", function()
			DB()[key] = l[1]
			list:Hide()
			Refresh()
		end)
	end
	list:Hide()
	if ShaggySkin and ShaggySkin.Menu then ShaggySkin.Menu(list) end
	lists[#lists + 1] = list
	button:SetScript("OnClick", function()
		local show = not list:IsShown()
		for _, other in ipairs(lists) do other:Hide() end
		if show then list:Show() end
	end)
end

local function Check(parent, anchor, text, key)
	local c = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
	c:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
	local fs = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	fs:SetPoint("LEFT", c, "RIGHT", 2, 0)
	fs:SetText(text)
	c:SetScript("OnClick", function(self) DB()[key] = self:GetChecked() and true or false end)
	return c
end

-- a label, a "Change..." button and the current choice under them
local function LangRow(anchor, y, label, key)
	local l = win:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	if anchor then l:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, y) else l:SetPoint("TOPLEFT", 24, y) end
	l:SetText(label)
	local btn = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
	btn:SetWidth(100) btn:SetHeight(22)
	btn:SetPoint("LEFT", l, "RIGHT", 10, 0)
	btn:SetText("Change...")
	local cur = win:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	cur:SetPoint("TOPLEFT", l, "BOTTOMLEFT", 0, -8)
	MakeList(btn, key)
	return cur
end

-- "Chats to translate": a list where every line can be switched on or off (it stays open while you click)
local function MakeChatList(button)
	local list = CreateFrame("Frame", nil, win)
	list:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
	list:SetBackdropColor(0, 0, 0, .95)
	list:SetFrameStrata("FULLSCREEN_DIALOG")
	list:SetPoint("TOPLEFT", button, "BOTTOMLEFT", 0, 2)
	list:SetWidth(200)
	list:Hide()
	if ShaggySkin and ShaggySkin.Menu then ShaggySkin.Menu(list) end
	local rows = {}
	local function Fill()
		local items = {}
		for _, t in ipairs(TYPES) do items[#items + 1] = { t, t } end
		for _, c in ipairs(Channels()) do items[#items + 1] = { "#" .. c:lower(), c .. " (channel)" } end
		for i, it in ipairs(items) do
			local b = rows[i]
			if not b then
				b = CreateFrame("Button", nil, list)
				b:SetHeight(16) b:SetWidth(188)
				b:SetPoint("TOPLEFT", 6, -6 - (i - 1) * 16)
				b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
				b.tick = b:CreateTexture(nil, "ARTWORK")
				b.tick:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
				b.tick:SetWidth(16) b.tick:SetHeight(16)
				b.tick:SetPoint("LEFT", 2, 0)
				b.text = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
				b.text:SetPoint("LEFT", 22, 0)
				b:SetScript("OnClick", function(self)
					DB().chats[self.key] = not ChatOn(self.key)
					if ChatOn(self.key) then self.tick:Show() else self.tick:Hide() end
					Refresh()
				end)
				rows[i] = b
			end
			b.key = it[1]
			b.text:SetText(it[2])
			if ChatOn(it[1]) then b.tick:Show() else b.tick:Hide() end
			b:Show()
		end
		for i = #items + 1, #rows do rows[i]:Hide() end
		list:SetHeight(#items * 16 + 12)
	end
	lists[#lists + 1] = list
	button:SetScript("OnClick", function()
		local show = not list:IsShown()
		for _, other in ipairs(lists) do other:Hide() end
		if show then Fill() list:Show() end
	end)
end

local function MakeWindow()
	win = CreateFrame("Frame", "ShaggyTranslateFrame", UIParent)
	win:SetWidth(380) win:SetHeight(374)
	win:SetPoint("CENTER")
	win:SetFrameStrata("HIGH")
	win:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
		tile = true, tileSize = 32, edgeSize = 32, insets = { left = 11, right = 12, top = 12, bottom = 11 } })
	win:EnableMouse(true) win:SetMovable(true) win:RegisterForDrag("LeftButton")
	win:SetScript("OnDragStart", win.StartMoving)
	win:SetScript("OnDragStop", win.StopMovingOrSizing)
	tinsert(UISpecialFrames, "ShaggyTranslateFrame")   -- Esc closes it

	local title = win:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
	title:SetPoint("TOP", 0, -18) title:SetText("ShaggyTranslate")
	local close = CreateFrame("Button", nil, win, "UIPanelCloseButton")
	close:SetPoint("TOPRIGHT", -6, -6)

	win.read = LangRow(nil, -50, "My language:", "read")
	win.other = LangRow(win.read, -16, "The other language:", "other")

	local cl = win:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	cl:SetPoint("TOPLEFT", win.other, "BOTTOMLEFT", 0, -16)
	cl:SetText("Chats to translate:")
	local cb = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
	cb:SetWidth(100) cb:SetHeight(22)
	cb:SetPoint("LEFT", cl, "RIGHT", 10, 0)
	cb:SetText("Change...")
	win.chats = win:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	win.chats:SetPoint("TOPLEFT", cl, "BOTTOMLEFT", 0, -8)
	MakeChatList(cb)

	local spacer = CreateFrame("Frame", nil, win)
	spacer:SetPoint("TOPLEFT", win.chats, "BOTTOMLEFT", -4, -8) spacer:SetWidth(1) spacer:SetHeight(1)
	win.incoming = Check(win, spacer, "Translate the chat I receive", "incoming")
	win.game = Check(win, win.incoming, "Guess at Orcish, Common and other languages I don't speak", "game")

	local help = win:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
	help:SetPoint("BOTTOMLEFT", 24, 20) help:SetPoint("BOTTOMRIGHT", -24, 20)
	help:SetJustifyH("LEFT") help:SetJustifyV("BOTTOM")
	help:SetHeight(52)
	help:SetText("English, Spanish and Portuguese, translated inside the game (rough). Sending:  /spanish need a tank  posts the Spanish to the channel you typed it in (also in WIM and ShaggyMessenger whisper windows);  /portuguese  (Brazil),  /portugal  and  /english  work the same way.")
	win:SetScript("OnHide", function() for _, l in ipairs(lists) do l:Hide() end end)
	win:Hide()   -- new frames start shown: without this the first click "closed" it and it took a second one
end

function ShaggyTranslate_Toggle()
	if not win then
		MakeWindow()
		-- the Shaggy look (skin\ShaggySkin.lua, loaded first)
		if ShaggySkin and ShaggySkin.Dress then ShaggySkin.Dress(win) end
	end
	if win:IsShown() then win:Hide() else Refresh() win:Show() end
end
SLASH_SHAGGYTRANSLATE1 = "/stranslate"
SLASH_SHAGGYTRANSLATE2 = "/strans"
SlashCmdList.SHAGGYTRANSLATE = function() ShaggyTranslate_Toggle() end

