--[[
	ShaggySkin: the look of the Shaggy addons (new code by Shaggy).

	Near-black windows with a thin Diablo frame, framed Diablo buttons with pointed ends, dark bars for edit boxes
	and the font ShaggyReliquary, drawn by Shaggy for these addons, whose small letters are smaller capitals. Artwork from DiabolicUI by Lars Norberg (Goldpaw), MIT License (see
	LICENSE-DiabolicUI.txt in this folder).

	Every Shaggy addon carries this folder (skin\) and loads this file first, so each one has the look on its own.
	When several are installed, the newest copy of this file is the one used (each copy reads the art from its own
	folder, and the art is the same in all of them).

	Use from an addon that lists its frames and offers SetSkin / Plain (see ShaggyAuctions, ShaggyDisenchant):
	  ShaggySkin.Attach(lib)          lib.SetSkin(...) with the Shaggy look; lib.Plain(kind, frame) undoes a frame
	  ShaggySkin.Apply(lib, kind, obj, on)
	    kind: "window", "panel", "button", "edit", "text" (text: obj.skinSize, the font size; 16 if not set)
	  ShaggySkin.Dress(window)        for a window built with the game's own templates: gives it and everything in it
	                                  the look (backdrops, panel buttons, input boxes, text), and again each time it
	                                  opens, so parts made later get it too
	                                  (a part with .shaggyNoDress = true, and everything in it, is left as it is)

	Layers, the same in every Shaggy addon, so that no part of one window lies over another window:
	  HIGH               windows: the one clicked or opened last comes to the front, with everything in it
	  DIALOG             small windows that ask or show something for a moment
	  FULLSCREEN_DIALOG  menus and pick-lists: ShaggySkin.Menu(frame)
	A click outside a window ends typing in it (it stays open); a click outside a menu closes the menu.
]]
local addonName = ...
local VERSION = 13
if ShaggySkin and (ShaggySkin.version or 0) >= VERSION then return end
-- (an older copy that was loaded first stops looking after the clicks: this one does it)
if ShaggySkin and ShaggySkin.care then ShaggySkin.care:Hide() end

local S = {}
ShaggySkin = S
S.version = VERSION
-- The font draws its letters bigger than the sizes used in these addons mean: this much of a size is written
S.LETTER = 0.82
S.buttons = "stone"      -- the look of the framed buttons: "stone" (worn grey) or "dark" (S.Buttons)

local MEDIA = [[Interface\AddOns\]] .. (addonName or "ShaggyAuctions") .. [[\skin\]]
local FONT = MEDIA .. [[ShaggyReliquary.ttf]]
local BAR = MEDIA .. [[statusbars\DiabolicUI_StatusBar_512x64_Dark_Warcraft.tga]]
local EDGE = MEDIA .. [[textures\DiabolicUI_Tooltip_Small.tga]]
local BTN_NORMAL = MEDIA .. [[textures\DiabolicUI_UIButton_300x51_Normal.tga]]
local BTN_PUSHED = MEDIA .. [[textures\DiabolicUI_UIButton_300x51_Pushed.tga]]
local WHITE = [[Interface\Buttons\WHITE8X8]]

local BD_WINDOW = {
	bgFile = [[Interface\ChatFrame\ChatFrameBackground]], edgeFile = EDGE,
	edgeSize = 16, tile = false, tileSize = 0, insets = { left = 3, right = 3, top = 3, bottom = 3 },
}
local BD_BAR = { bgFile = BAR, edgeFile = WHITE, edgeSize = 1.5 }

-- A font file added while the game is running cannot be read until the game is restarted, and text given a font
-- that cannot be read throws "Font not set". So the font is tried on a spare text first; until the restart the
-- text keeps the font it had.
local fontProbe, fontOK
local function FontOK()
	if fontOK then return true end
	fontProbe = fontProbe or UIParent:CreateFontString()
	pcall(fontProbe.SetFont, fontProbe, [[Fonts\FRIZQT__.TTF]], 12)
	local ok = pcall(fontProbe.SetFont, fontProbe, FONT, 12)
	ok = ok and pcall(fontProbe.SetText, fontProbe, "a")
	local file = ok and fontProbe:GetFont()
	if type(file) == "string" and file:lower():find("shaggyreliquary", 1, true) then fontOK = true end
	return fontOK
end

local function ArtAlpha(obj, pattern, alpha)
	for _, r in ipairs({ obj:GetRegions() }) do
		if r.IsObjectType and r:IsObjectType("Texture") then
			local t = r:GetTexture()
			if type(t) == "string" and t:find(pattern) then r:SetAlpha(alpha) end
		end
	end
end

local function ButtonArt(b, alpha)
	for _, get in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetDisabledTexture" }) do
		local t = b[get] and b[get](b)
		if t then t:SetAlpha(alpha) end
	end
	ArtAlpha(b, "UI%-Panel%-Button", alpha)
end

-- text in the Diablo font; what it had before is kept on the object and put back when the look is taken off
local function Font(obj, size, on)
	if not obj or not obj.SetFont then return end
	if on then
		if not FontOK() then return end
		if not obj.shaggyFontObj then obj.shaggyFontObj = obj:GetFontObject() or false end
		obj:SetFont(FONT, size * S.LETTER)
	elseif obj.shaggyFontObj ~= nil then
		if obj.shaggyFontObj then obj:SetFontObject(obj.shaggyFontObj) end
		obj.shaggyFontObj = nil
	end
end
S.Font = Font

-- Buttons: a stone slab in an ornate bronze frame with pointed ends (DiabolicUI's wide button art), drawn in
-- three pieces so the ends keep their shape at any width: left end, stretched middle, right end.
-- The art inside the 512x128 file: x 88..424, y 32..98; the ends are 54 wide.
local BU0, BU1, BU2, BU3 = 88 / 512, 142 / 512, 370 / 512, 424 / 512
local BV0, BV1 = 32 / 128, 98 / 128
local capped = setmetatable({}, { __mode = "k" })   -- button -> { on, down, over, l, m, r, f }

local function LayCaps(obj)
	local set = capped[obj]
	if not set then return end
	if not set.on then
		set.l:Hide() set.m:Hide() set.r:Hide() set.f:Hide()
		return
	end
	local w, h = obj:GetWidth() or 0, obj:GetHeight() or 0
	local capW = math.floor(54 * (h + 2) / 66 + 0.5)
	if h < 12 or w < capW * 2 + 6 then
		-- too small for the frame (little square buttons): a plain dark slab
		set.l:Hide() set.m:Hide() set.r:Hide() set.f:Hide()
		obj:SetBackdrop(BD_BAR)
		obj:SetBackdropColor(0.30, 0.26, 0.23, 1)
		obj:SetBackdropBorderColor(0.60, 0.45, 0.25, 0.9)
		return
	end
	obj:SetBackdrop(nil)
	local dark = (obj.shaggyLook or S.buttons) == "dark"
	local live = not obj.IsEnabled or (obj:IsEnabled() or 0) ~= 0          -- (the game says 1 or 0)
	local file = not live and BTN_NORMAL or set.down and BTN_PUSHED or dark and set.over and S.lit or BTN_NORMAL
	local shade = live and 1 or 0.55
	set.l:SetTexture(file) set.m:SetTexture(file) set.r:SetTexture(file)
	set.l:SetTexCoord(BU0, BU1, BV0, BV1)
	set.m:SetTexCoord(BU1, BU2, BV0, BV1)
	set.r:SetTexCoord(BU2, BU3, BV0, BV1)
	set.l:ClearAllPoints() set.m:ClearAllPoints() set.r:ClearAllPoints()
	set.l:SetPoint("TOPLEFT", obj, "TOPLEFT", 0, 1)
	set.l:SetPoint("BOTTOMLEFT", obj, "BOTTOMLEFT", 0, -1)
	set.l:SetWidth(capW)
	set.r:SetPoint("TOPRIGHT", obj, "TOPRIGHT", 0, 1)
	set.r:SetPoint("BOTTOMRIGHT", obj, "BOTTOMRIGHT", 0, -1)
	set.r:SetWidth(capW)
	set.m:SetPoint("TOPLEFT", set.l, "TOPRIGHT", 0, 0)
	set.m:SetPoint("BOTTOMRIGHT", set.r, "BOTTOMLEFT", 0, 0)
	for _, t in ipairs({ set.l, set.m, set.r }) do
		t:SetVertexColor(shade, shade, shade, 1)
		t:Show()
	end
	-- the slab in the art is almost black: left so in the dark look
	if dark then set.f:Hide() return end
	-- else worn grey stone over its face, half see-through
	local ix, iy = math.floor(capW * 0.8 + 0.5), math.floor((h + 2) * 0.2 + 0.5)
	set.f:ClearAllPoints()
	set.f:SetPoint("TOPLEFT", obj, "TOPLEFT", ix, 1 - iy)
	set.f:SetPoint("BOTTOMRIGHT", obj, "BOTTOMRIGHT", -ix, iy - 1)
	local grey = (set.down and 0.55 or 0.8) * shade
	set.f:SetVertexColor(grey, grey * 0.97, grey * 0.93, 0.5)
	set.f:Show()
end

local function CapHighlight(obj, on)
	local hl = obj.highlight or (obj.GetHighlightTexture and obj:GetHighlightTexture())
	if hl and hl.SetTexture then
		if on and (obj.shaggyLook or S.buttons) == "dark" then hl:SetTexture(0, 0, 0, 0) elseif on then hl:SetTexture(1, 0.82, 0.55, 0.10) else hl:SetTexture(1, 1, 1, 0.2) end
	end
end

local function Over(self) local s = capped[self] if s then s.over = true if s.on then LayCaps(self) end end end
local function Away(self) local s = capped[self] if s then s.over = false if s.on then LayCaps(self) end end end
local function Caps(obj)
	local set = capped[obj]
	if not set then
		set = { l = obj:CreateTexture(nil, "BACKGROUND"), m = obj:CreateTexture(nil, "BACKGROUND"), r = obj:CreateTexture(nil, "BACKGROUND"),
			f = obj:CreateTexture(nil, "BORDER") }
		set.f:SetTexture(BAR)
		capped[obj] = set
		obj:HookScript("OnSizeChanged", LayCaps)
		obj:HookScript("OnMouseDown", function(self) local s = capped[self] if s and s.on then s.down = true LayCaps(self) end end)
		obj:HookScript("OnMouseUp", function(self) local s = capped[self] if s and s.on then s.down = false LayCaps(self) end end)
		obj:HookScript("OnHide", function(self) local s = capped[self] if s then s.over, s.down = false, false end end)
		obj:HookScript("OnShow", LayCaps)
		obj:HookScript("OnEnter", Over)
		obj:HookScript("OnLeave", Away)
		-- (a script set later takes the place of what was hooked: hooked again)
		hooksecurefunc(obj, "SetScript", function(self, what)
			if what == "OnEnter" then self:HookScript("OnEnter", Over) elseif what == "OnLeave" then self:HookScript("OnLeave", Away) end
		end)
		if obj.Enable then hooksecurefunc(obj, "Enable", LayCaps) end
		if obj.Disable then hooksecurefunc(obj, "Disable", LayCaps) end
	end
	set.on, set.down = true, false
	CapHighlight(obj, true)
	LayCaps(obj)
end

local function NoCaps(obj)
	local set = capped[obj]
	if set and set.on then
		set.on = false
		CapHighlight(obj, false)
		LayCaps(obj)
	end
end

-- the look of all framed buttons, changed at once: "stone" or "dark". lit: the art for the dark one under the mouse
function S.Buttons(look, lit)
	S.buttons = look == "dark" and "dark" or "stone"
	S.lit = lit
	for obj, set in pairs(capped) do
		if set.on then CapHighlight(obj, true) LayCaps(obj) end
	end
end

-- one button that keeps a look of its own, whatever the others have (nil: as the others)
function S.ButtonLook(obj, look)
	if obj.shaggyLook == look then return end
	obj.shaggyLook = look
	local set = capped[obj]
	if set and set.on then CapHighlight(obj, true) LayCaps(obj) end
end

-- The words of a framed button, up by one: a capital in the exact middle of the button leaves the small capitals after
-- it under the middle, and the word looks low. Only text that hangs on the middle of its button (none set: it does)
local MIDDLE = { CENTER = true, LEFT = true, RIGHT = true }
local function Raise(fs, on)
	if (fs.shaggyUp or false) == (on and true or false) then return end
	local up, points = on and 1 or -1, {}
	for i = 1, fs:GetNumPoints() or 0 do
		local p = { fs:GetPoint(i) }
		if not MIDDLE[p[1]] or not MIDDLE[p[3] or p[1]] then return end
		points[i] = p
	end
	if #points == 0 then points[1] = { "CENTER", fs:GetParent(), "CENTER", 0, 0 } end
	fs.shaggyUp = on and true or nil
	fs:ClearAllPoints()
	for _, p in ipairs(points) do fs:SetPoint(p[1], p[2] or fs:GetParent(), p[3] or p[1], p[4] or 0, (p[5] or 0) + up) end
end

-- a framed button wide enough for its text between the two framed ends
function S.FitButton(obj)
	local set = capped[obj]
	local fs = obj.GetFontString and obj:GetFontString()
	if not (set and set.on and fs) then return end
	local h = obj:GetHeight() or 22
	local capW = math.floor(54 * (h + 2) / 66 + 0.5)
	local need = math.ceil((fs:GetStringWidth() or 0) + capW * 2 + 8)
	if need > (obj:GetWidth() or 0) then
		obj.shaggyWidth = obj.shaggyWidth or obj:GetWidth()
		obj:SetWidth(need)
	end
end

-- the Shaggy windows are drawn a little bigger than the game's, so their text reads easily
S.SCALE = 1.12

-- ------------------------------------------------------------------------------------------------
-- windows and menus: which is in front, and what a click outside of them does
-- ------------------------------------------------------------------------------------------------
local windows = setmetatable({}, { __mode = "k" })
local menus = setmetatable({}, { __mode = "k" })       -- pick-list -> { when it was opened, what was clicked for it }
local drop = { at = 0 }                                -- the same for the game's own drop-down menus
local FRONT = { HIGH = true, DIALOG = true, FULLSCREEN = true, FULLSCREEN_DIALOG = true }

local function Front(self)
	if FRONT[self:GetFrameStrata() or ""] and self:GetParent() == UIParent and not (InCombatLockdown() and self:IsProtected()) then self:Raise() end
end
function S.Window(f)
	if windows[f] or not f.HookScript then return end
	windows[f] = true
	-- (what is part of the screen, a bar or a tracker, stays in its low layer and is never brought to the front)
	if f:GetParent() == UIParent and FRONT[f:GetFrameStrata() or ""] and f:GetObjectType() == "Frame" then
		if f.SetToplevel then f:SetToplevel(true) end
		f:HookScript("OnShow", Front)
	end
end
function S.Menu(f)
	if menus[f] then return end
	menus[f] = { at = 0 }
	f:SetFrameStrata("FULLSCREEN_DIALOG")
	if f.SetToplevel then f:SetToplevel(true) end
	f:EnableMouse(true)
	f:HookScript("OnShow", function(self)
		menus[self].at, menus[self].by = GetTime(), GetMouseFocus()
		self:Raise()
	end)
end

-- is `f` the frame `root`, or somewhere in it
local function Inside(f, root)
	while f do
		if f == root then return true end
		f = f.GetParent and f:GetParent()
	end
	return false
end
-- does `f` belong to a Shaggy addon
local function Ours(f)
	while f do
		local name = f.GetName and f:GetName()
		if windows[f] or (type(name) == "string" and name:find("^Shaggy")) then return true end
		f = f.GetParent and f:GetParent()
	end
	return false
end
-- the box in `f` that is typed in
local function Typing(f)
	if f:GetObjectType() == "EditBox" and f:HasFocus() then return f end
	for _, c in ipairs({ f:GetChildren() }) do
		local e = c:IsShown() and Typing(c)
		if e then return e end
	end
end

-- a menu that is open when the mouse goes down: true when it is to be closed. The button it was opened with is left to
-- close it itself; if it does not, the menu is closed after the click (`late`)
local function Outside(m, on)
	if GetTime() - m.at < 0.08 then return false end
	if on and on == m.by then m.late = m.at return false end
	return true
end
local function CloseDrop() if CloseDropDownMenus then CloseDropDownMenus() end end
local function DropIsOurs()
	local open = UIDROPDOWNMENU_OPEN_MENU
	local name = type(open) == "string" and open or type(open) == "table" and open.GetName and open:GetName()
	return (type(name) == "string" and name:find("^Shaggy") ~= nil) or Ours(drop.by)
end

local function Press()
	local on = GetMouseFocus()
	for f, m in pairs(menus) do
		if f:IsShown() and not Inside(on, f) and Outside(m, on) then f:Hide() end
	end
	if DropDownList1 and DropDownList1:IsShown() and DropIsOurs() then
		local at = on
		for i = 1, UIDROPDOWNMENU_MAXLEVELS or 2 do
			if at and Inside(at, _G["DropDownList" .. i]) then at = nil end
		end
		if (at or not on) and Outside(drop, on) then CloseDrop() end
	end
	-- (with Shift, Ctrl or Alt held a click puts a link into the box: the typing goes on)
	if IsShiftKeyDown() or IsControlKeyDown() or IsAltKeyDown() then return end
	for f in pairs(windows) do
		if f:IsVisible() and not Inside(on, f) then
			local e = Typing(f)
			if e then e:ClearFocus() end
		end
	end
end
local function Released()
	for f, m in pairs(menus) do
		if m.late then
			if m.late == m.at and f:IsShown() then f:Hide() end
			m.late = nil
		end
	end
	if drop.late then
		if drop.late == drop.at and DropDownList1:IsShown() then CloseDrop() end
		drop.late = nil
	end
end

local care = CreateFrame("Frame")
S.care = care
local down, up = false, nil
care:SetScript("OnUpdate", function()
	local now = (IsMouseButtonDown("LeftButton") or IsMouseButtonDown("RightButton")) and true or false
	if now ~= down then
		down = now
		if now then Press() else up = GetTime() end
	elseif up and not now and GetTime() - up > 0.05 then
		up = nil
		Released()
	end
end)
if DropDownList1 and DropDownList1.HookScript then
	DropDownList1:HookScript("OnShow", function() drop.at, drop.by = GetTime(), GetMouseFocus() end)
end

function S.Apply(lib, kind, obj, on)
	if kind == "window" and on then S.Window(obj) end
	-- (only windows of their own: one that sits inside a game window, like ShaggyAuctions in the auction house, keeps its size)
	if kind == "window" and obj.SetScale and obj.GetParent and obj:GetParent() == UIParent then
		if on and not obj.shaggyScale then
			obj.shaggyScale = obj:GetScale() or 1
			obj:SetScale(obj.shaggyScale * S.SCALE)
		elseif not on and obj.shaggyScale then
			obj:SetScale(obj.shaggyScale)
			obj.shaggyScale = nil
		end
	end
	if kind == "window" or kind == "panel" then
		if on then
			obj:SetBackdrop(BD_WINDOW)
			-- a little see-through, like tooltips
			obj:SetBackdropColor(0.03, 0.02, 0.02, kind == "window" and 0.86 or 0.55)
			obj:SetBackdropBorderColor(1, 1, 1, 1)
		elseif lib and lib.Plain then
			lib.Plain(kind, obj)
		end
	elseif kind == "text" then
		Font(obj, obj.skinSize or 16, on)
	elseif kind == "button" then
		if on then
			ButtonArt(obj, 0)
			Caps(obj)
		else
			NoCaps(obj)
			obj:SetBackdrop(nil)
			ButtonArt(obj, 1)
		end
		local fs = obj:GetFontString()
		-- (a little smaller than the headings, which are 20, and than plain text of the usual size)
		if fs then
			Font(fs, fs.skinSize or obj.skinSize or 15, on)
			Raise(fs, on)
		end
		if on then
			S.FitButton(obj)
		elseif obj.shaggyWidth then
			obj:SetWidth(obj.shaggyWidth)
			obj.shaggyWidth = nil
		end
	elseif kind == "edit" then
		if on then
			ArtAlpha(obj, "Common%-Input%-Border", 0)
			obj:SetBackdrop(BD_BAR)
			obj:SetBackdropColor(0.27, 0.21, 0.16, 1)
			obj:SetBackdropBorderColor(0.43, 0.33, 0.20, 0.8)
			obj:SetTextInsets(6, 6, 0, 0) -- the text a little in from the bar's edge
		else
			obj:SetBackdrop(nil)
			ArtAlpha(obj, "Common%-Input%-Border", 1)
			obj:SetTextInsets(0, 0, 0, 0)
		end
		Font(obj, 16, on)
	end
end

-- one skin function per addon (the same one every time, so SetSkin sees no change when called again)
local skins = setmetatable({}, { __mode = "k" })
function S.For(lib)
	local fn = skins[lib]
	if not fn then
		fn = function(kind, obj, on) ShaggySkin.Apply(lib, kind, obj, on) end
		skins[lib] = fn
	end
	return fn
end

-- ------------------------------------------------------------------------------------------------
-- Dress: the look for a whole window made from the game's templates, found by what the parts are
-- ------------------------------------------------------------------------------------------------
local dressed = setmetatable({}, { __mode = "k" })

local function HasTexture(obj, pattern)
	for _, r in ipairs({ obj:GetRegions() }) do
		if r.IsObjectType and r:IsObjectType("Texture") then
			local t = r:GetTexture()
			if type(t) == "string" and t:find(pattern) then return true end
		end
	end
	return false
end

local function IsPanelButton(b)
	local n = b.GetNormalTexture and b:GetNormalTexture()
	local t = n and n:GetTexture()
	return type(t) == "string" and t:find("UI%-Panel%-Button") ~= nil
end

-- text keeps about the size it had: the Diablo font draws small, so a third bigger
local function DressText(fs)
	if dressed[fs] then return end
	-- (it has its size already: the words of a framed button. A third bigger once more would be too big)
	if fs.shaggyFontObj ~= nil then dressed[fs] = true return end
	local _, h = fs:GetFont()
	if not h then return end
	dressed[fs] = true
	-- a text can ask for its own size (fs.skinSize set before it is dressed)
	fs.skinSize = fs.skinSize or math.min(22, math.floor((h or 12) * 4 / 3 + 0.5))
	S.Apply(nil, "text", fs, true)
end

local Walk
function Walk(f, root)
	-- a part that keeps its own look (chat text, say, which has to stay easy to read): f.shaggyNoDress = true
	if f.shaggyNoDress then return end
	if not dressed[f] then
		local t = f.GetObjectType and f:GetObjectType()
		if t == "EditBox" then
			if HasTexture(f, "Common%-Input%-Border") then
				dressed[f] = true
				S.Apply(nil, "edit", f, true)
			end
		elseif (t == "Button" or t == "CheckButton") and IsPanelButton(f) then
			dressed[f] = true
			S.Apply(nil, "button", f, true)
			-- text set later (a button that shows the current choice) still fits
			hooksecurefunc(f, "SetText", S.FitButton)
		elseif f.GetBackdrop and f:GetBackdrop() then
			dressed[f] = true
			S.Apply(nil, f == root and "window" or "panel", f, true)
			-- a panel opened on its own later (a pick-list) dresses what it holds then
			if f ~= root then f:HookScript("OnShow", function(self) Walk(self, root) end) end
		end
	end
	for _, r in ipairs({ f:GetRegions() }) do
		if r.IsObjectType and r:IsObjectType("FontString") then DressText(r) end
	end
	for _, c in ipairs({ f:GetChildren() }) do Walk(c, root) end
end

function S.Dress(root)
	if not root then return end
	Walk(root, root)
	S.Window(root)
	if not root.shaggyDressHook then
		root.shaggyDressHook = true
		root:HookScript("OnShow", function(self) Walk(self, self) end)
	end
end

function S.Attach(lib)
	if lib and lib.SetSkin then lib.SetSkin(S.For(lib)) end
end
