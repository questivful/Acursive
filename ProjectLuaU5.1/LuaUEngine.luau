local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local HttpService = game:GetService("HttpService")

local CONST = {
	MAX_LINE_CHARS = 25000,
	AUTOC_ROW_H = 22,
	AUTOC_MAX_ROWS = 50,
	AUTOC_MAX_H = 176,
	SCROLLBAR_SIZE = 12,
	SCROLL_STEP = 54,
	KEY_REPEAT_DELAY = 0.36,
	KEY_REPEAT_TICK = 0.03,
	BLINK_INTERVAL = 0.52,
	MINIMAP_DIV = 3,
	MINIMAP_WIDTH = 56,
	SCROLL_DAMP = 24,
	CARET_DAMP = 34,
	DOUBLE_CLICK_MS = 0.3,
	PASTE_GAP = 0.25,
	SCROLL_THUMB_MIN = 26,
	FIND_MIN_WIDTH = 220,
	FIND_MAX_WIDTH = 290,
	RELEASE_POLL = 0.03,
	MAX_HISTORY = 200,
	HISTORY_COALESCE_S = 0.45,
	SYNC_PASTE_LIMIT = 3000,
	EDGE_SCROLL_SPEED = 420,
}

local Icons = {
	Keyword = "rbxassetid://138943211585672",
	Function = "rbxassetid://127323245193020",
	Global = "rbxassetid://131643180461501",
	Library = "rbxassetid://90462068188809",
	Class = "rbxassetid://87746604961029",
	Constructor = "rbxassetid://131992096470555",
	Variable = "rbxassetid://109933348812399",
	FindTopChevron = "rbxassetid://81817462736641",
	FindBottomChevron = "rbxassetid://81817462736641",
	FindPrev = "rbxassetid://123393842142851",
	FindNext = "rbxassetid://71631858247362",
	FindClose = "rbxassetid://80750399461762",
	FindMatchCase = "rbxassetid://108524879613542",
	FindWholeWord = "rbxassetid://137472614441080",
	FindRegex = "rbxassetid://79087075619950",
	Fold = "rbxassetid://5642383285",
}

local Baseline = { Instances = {}, Clipboard = "" }

local GlobalSettings = {
	MultiLine = true,
	Wrapped = false,
	SmoothBlinker = true,
	SmoothScroll = true,
	Minimap = true,
	Text = "",
	TextSize = 14,
	Font = Enum.Font.Code,
	TextColor3 = Color3.fromRGB(205, 214, 228),
	BlinkerColor3 = Color3.fromRGB(165, 200, 255),
	HighlightColor = Color3.fromRGB(42, 82, 138),
	PlaceholderText = 'print("Ready")',
	PlaceholderColor3 = Color3.fromRGB(82, 90, 108),
	PasswordMode = false,
	ReadOnly = false,
	HideScrollbars = false,
	TabIndex = 0,
	Lines = true,
	LineNumberColor3 = Color3.fromRGB(72, 78, 96),
	AutoHeight = false,
	BackgroundColor3 = Color3.fromRGB(15, 16, 20),
	BackgroundTransparency = 0,
	IndentGuideColor3 = Color3.fromRGB(34, 38, 48),
	IndentGuideTransparency = 0.2,
	IndentGuideThickness = 1,
	ScrollBarTrackColor3 = Color3.fromRGB(15, 16, 20),
	ScrollBarTrackTransparency = 0,
	ScrollBarThumbColor3 = Color3.fromRGB(46, 50, 62),
	ScrollBarThumbTransparency = 0.15,
	ScrollBarHoverColor3 = Color3.fromRGB(68, 74, 92),
	ScrollBarPressColor3 = Color3.fromRGB(88, 96, 118),
	ScrollBarImageColor3 = Color3.fromRGB(130, 138, 158),
	ScrollBarStrokeColor3 = Color3.fromRGB(24, 26, 34),
	ScrollBarStrokeTransparency = 0,
}

local KeywordSet = {
	["and"] = true, ["break"] = true, ["continue"] = true, ["do"] = true,
	["else"] = true, ["elseif"] = true, ["end"] = true, ["export"] = true,
	["for"] = true, ["function"] = true, ["if"] = true, ["in"] = true,
	["local"] = true, ["not"] = true, ["or"] = true, ["repeat"] = true,
	["return"] = true, ["then"] = true, ["type"] = true, ["until"] = true, ["while"] = true,
}

local LiteralSet = { ["true"] = true, ["false"] = true, ["nil"] = true }

local BuiltinSet = {
	["print"] = true, ["warn"] = true, ["error"] = true, ["assert"] = true,
	["require"] = true, ["pcall"] = true, ["xpcall"] = true, ["pairs"] = true,
	["ipairs"] = true, ["next"] = true, ["select"] = true, ["tonumber"] = true,
	["tostring"] = true, ["typeof"] = true, ["unpack"] = true, ["setmetatable"] = true,
	["getmetatable"] = true, ["rawget"] = true, ["rawset"] = true, ["rawequal"] = true,
	["rawlen"] = true, ["tick"] = true, ["time"] = true, ["wait"] = true,
	["spawn"] = true, ["delay"] = true, ["game"] = true, ["workspace"] = true,
	["script"] = true, ["shared"] = true, ["_G"] = true, ["_VERSION"] = true,
	["plugin"] = true, ["math"] = true, ["string"] = true, ["table"] = true,
	["task"] = true, ["coroutine"] = true, ["os"] = true, ["debug"] = true,
	["utf8"] = true, ["bit32"] = true, ["buffer"] = true, ["loadstring"] = true,
}

local ClassSet = {
	["Instance"] = true, ["Vector3"] = true, ["Vector2"] = true, ["CFrame"] = true,
	["Color3"] = true, ["UDim2"] = true, ["UDim"] = true, ["Ray"] = true,
	["TweenInfo"] = true, ["Enum"] = true, ["ColorSequence"] = true,
	["NumberSequence"] = true, ["NumberRange"] = true, ["Rect"] = true,
	["Faces"] = true, ["Axes"] = true, ["BrickColor"] = true,
	["Vector3int16"] = true, ["Vector2int16"] = true, ["Random"] = true,
	["RaycastParams"] = true, ["OverlapParams"] = true, ["Region3"] = true,
}

local function buildDefaultSyntaxRules()
	local rules = {
		keyword = { color = Color3.fromRGB(244, 112, 103), type = "keyword" },
		literal = { color = Color3.fromRGB(121, 192, 255) },
		self = { color = Color3.fromRGB(255, 166, 87) },
		builtin = { color = Color3.fromRGB(121, 192, 255) },
		class = { color = Color3.fromRGB(86, 212, 221) },
		function_name = { color = Color3.fromRGB(210, 168, 255) },
		property = { color = Color3.fromRGB(165, 214, 255) },
		string_literal = { color = Color3.fromRGB(141, 219, 140) },
		num_integer = { color = Color3.fromRGB(246, 157, 80) },
		number = { color = Color3.fromRGB(246, 157, 80) },
		comment_single = { color = Color3.fromRGB(99, 110, 123) },
		comment_multi = { color = Color3.fromRGB(99, 110, 123) },
		op_add = { color = Color3.fromRGB(139, 148, 158) },
		TextColor = { color = Color3.fromRGB(205, 214, 228) },
		BackgroundColor = { color = Color3.fromRGB(15, 16, 20) },
		SelectionBackgroundColor = { color = Color3.fromRGB(42, 82, 138) },
		FindSelectionBackgroundColor = { color = Color3.fromRGB(168, 116, 28) },
		FindCurrentMatchColor = { color = Color3.fromRGB(224, 148, 42) },
		ScriptRulerColor = { color = Color3.fromRGB(72, 78, 96) },
		CurrentLineHighlightColor = { color = Color3.fromRGB(23, 26, 34) },
		MenuItemBackground = { color = Color3.fromRGB(20, 22, 28) },
		SelectedMenuItemBackground = { color = Color3.fromRGB(35, 62, 104) },
		MenuPrimaryTextColor = { color = Color3.fromRGB(205, 214, 228) },
		MenuSelectedTextColor = { color = Color3.fromRGB(245, 248, 255) },
		MenuSecondaryTextColor = { color = Color3.fromRGB(135, 145, 168) },
		ScriptEditorScrollbarBackground = { color = Color3.fromRGB(15, 16, 20) },
		ScriptEditorScrollbarHandle = { color = Color3.fromRGB(46, 50, 62) },
	}
	for k in pairs(KeywordSet) do rules[k] = rules.keyword end
	for k in pairs(LiteralSet) do rules[k] = rules.literal end
	for k in pairs(BuiltinSet) do rules[k] = rules.builtin end
	for k in pairs(ClassSet) do rules[k] = rules.class end
	return rules
end

local DefaultSyntaxRules = buildDefaultSyntaxRules()

local KeyMaps = {
	Operators = {
		["+"] = "op_add", ["-"] = "op_sub", ["*"] = "op_mul", ["/"] = "op_div",
		["//"] = "op_div", ["^"] = "op_pow", ["%"] = "op_mod", ["=="] = "op_eq",
		["~="] = "op_neq", ["<="] = "op_le", [">="] = "op_ge", ["<"] = "op_lt",
		[">"] = "op_gt", ["="] = "op_assign", [".."] = "op_concat", ["#"] = "op_len",
		[":"] = "op_colon", ["::"] = "op_colon", ["->"] = "op_arrow",
		["+="] = "op_assign", ["-="] = "op_assign", ["*="] = "op_assign",
		["/="] = "op_assign", ["%="] = "op_assign", ["^="] = "op_assign",
		["&"] = "op_ampersand", ["|"] = "op_pipe", ["?"] = "op_question",
	},
	Shift = {
		[Enum.KeyCode.One] = "!", [Enum.KeyCode.Two] = "@", [Enum.KeyCode.Three] = "#",
		[Enum.KeyCode.Four] = "$", [Enum.KeyCode.Five] = "%", [Enum.KeyCode.Six] = "^",
		[Enum.KeyCode.Seven] = "&", [Enum.KeyCode.Eight] = "*", [Enum.KeyCode.Nine] = "(",
		[Enum.KeyCode.Zero] = ")", [Enum.KeyCode.Minus] = "_", [Enum.KeyCode.Equals] = "+",
		[Enum.KeyCode.LeftBracket] = "{", [Enum.KeyCode.RightBracket] = "}",
		[Enum.KeyCode.BackSlash] = "|", [Enum.KeyCode.Semicolon] = ":",
		[Enum.KeyCode.Quote] = '"', [Enum.KeyCode.Comma] = "<",
		[Enum.KeyCode.Period] = ">", [Enum.KeyCode.Slash] = "?", [Enum.KeyCode.Backquote] = "~",
	},
	Unshift = {
		[Enum.KeyCode.One] = "1", [Enum.KeyCode.Two] = "2", [Enum.KeyCode.Three] = "3",
		[Enum.KeyCode.Four] = "4", [Enum.KeyCode.Five] = "5", [Enum.KeyCode.Six] = "6",
		[Enum.KeyCode.Seven] = "7", [Enum.KeyCode.Eight] = "8", [Enum.KeyCode.Nine] = "9",
		[Enum.KeyCode.Zero] = "0", [Enum.KeyCode.Minus] = "-", [Enum.KeyCode.Equals] = "=",
		[Enum.KeyCode.LeftBracket] = "[", [Enum.KeyCode.RightBracket] = "]",
		[Enum.KeyCode.BackSlash] = "\\", [Enum.KeyCode.Semicolon] = ";",
		[Enum.KeyCode.Quote] = "'", [Enum.KeyCode.Comma] = ",",
		[Enum.KeyCode.Period] = ".", [Enum.KeyCode.Slash] = "/",
		[Enum.KeyCode.Backquote] = "`", [Enum.KeyCode.Space] = " ",
		[Enum.KeyCode.KeypadOne] = "1", [Enum.KeyCode.KeypadTwo] = "2",
		[Enum.KeyCode.KeypadThree] = "3", [Enum.KeyCode.KeypadFour] = "4",
		[Enum.KeyCode.KeypadFive] = "5", [Enum.KeyCode.KeypadSix] = "6",
		[Enum.KeyCode.KeypadSeven] = "7", [Enum.KeyCode.KeypadEight] = "8",
		[Enum.KeyCode.KeypadNine] = "9", [Enum.KeyCode.KeypadZero] = "0",
		[Enum.KeyCode.KeypadDivide] = "/", [Enum.KeyCode.KeypadMultiply] = "*",
		[Enum.KeyCode.KeypadMinus] = "-", [Enum.KeyCode.KeypadPlus] = "+",
		[Enum.KeyCode.KeypadPeriod] = ".",
	},
	SinkKeys = {
		Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D,
		Enum.KeyCode.Space, Enum.KeyCode.Up, Enum.KeyCode.Down,
		Enum.KeyCode.Left, Enum.KeyCode.Right, Enum.KeyCode.I,
		Enum.KeyCode.O, Enum.KeyCode.Backspace, Enum.KeyCode.Delete,
		Enum.KeyCode.Return, Enum.KeyCode.KeypadEnter,
		Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.X, Enum.KeyCode.Z,
		Enum.KeyCode.Y, Enum.KeyCode.F, Enum.KeyCode.H, Enum.KeyCode.L,
		Enum.KeyCode.K, Enum.KeyCode.Slash, Enum.KeyCode.Home, Enum.KeyCode.End,
		Enum.KeyCode.PageUp, Enum.KeyCode.PageDown, Enum.KeyCode.Tab,
	},
	SinkSet = {},
}
for _, kc in ipairs(KeyMaps.SinkKeys) do KeyMaps.SinkSet[kc] = true end

local Utils = {}
Utils.AutocompleteKeywords = {}
Utils.DummyLabel = Instance.new("TextLabel")
Utils.CharMetricCache = {}

local function generateKeywords(list, typeName, iconId)
	for i = 1, #list do
		table.insert(Utils.AutocompleteKeywords, { word = list[i], type = typeName, icon = iconId })
	end
end

generateKeywords({"and","break","continue","do","else","elseif","end","export","false","for","function","if","in","local","nil","not","or","repeat","return","self","then","true","type","until","while"},"Keyword",Icons.Keyword)
generateKeywords({"print","warn","error","assert","require","pcall","xpcall","pairs","ipairs","next","select","tonumber","tostring","typeof","unpack","setmetatable","getmetatable","rawget","rawset","tick","time","wait","spawn","delay","loadstring"},"Function",Icons.Function)
generateKeywords({"game","workspace","script","shared","_G","plugin"},"Global",Icons.Global)
generateKeywords({"math","string","table","task","coroutine","os","debug","utf8","bit32","buffer"},"Library",Icons.Library)
generateKeywords({"math.abs","math.acos","math.asin","math.atan","math.atan2","math.ceil","math.clamp","math.cos","math.cosh","math.deg","math.exp","math.floor","math.fmod","math.frexp","math.huge","math.ldexp","math.log","math.log10","math.max","math.min","math.modf","math.noise","math.pi","math.pow","math.rad","math.random","math.randomseed","math.round","math.sign","math.sin","math.sinh","math.sqrt","math.tan","math.tanh"},"Function",Icons.Function)
generateKeywords({"table.concat","table.insert","table.remove","table.sort","table.create","table.find","table.clear","table.pack","table.unpack","table.clone","table.freeze","table.isfrozen","table.move"},"Function",Icons.Function)
generateKeywords({"string.byte","string.char","string.find","string.format","string.gmatch","string.gsub","string.len","string.lower","string.match","string.pack","string.packsize","string.rep","string.reverse","string.split","string.sub","string.unpack","string.upper"},"Function",Icons.Function)
generateKeywords({"task.spawn","task.defer","task.delay","task.wait","task.cancel","task.synchronize","task.desynchronize"},"Function",Icons.Function)
generateKeywords({"coroutine.create","coroutine.resume","coroutine.running","coroutine.status","coroutine.wrap","coroutine.yield","coroutine.isyieldable","coroutine.close"},"Function",Icons.Function)
generateKeywords({"Instance","Vector3","Vector2","CFrame","Color3","UDim2","UDim","Ray","TweenInfo","Enum","ColorSequence","NumberSequence","NumberRange","Rect","Faces","Axes","BrickColor","Random","RaycastParams","OverlapParams"},"Class",Icons.Class)
generateKeywords({"Instance.new","Vector3.new","Vector3.zero","Vector3.one","Vector3.xAxis","Vector3.yAxis","Vector3.zAxis","Vector2.new","Vector2.zero","Vector2.one","Vector2.xAxis","Vector2.yAxis","CFrame.new","CFrame.Angles","CFrame.lookAt","CFrame.identity","Color3.new","Color3.fromRGB","Color3.fromHSV","Color3.fromHex","UDim2.new","UDim2.fromOffset","UDim2.fromScale","UDim.new","TweenInfo.new","Ray.new","Random.new","RaycastParams.new","OverlapParams.new"},"Constructor",Icons.Constructor)

function Utils.colorToHex(c)
	return string.format("#%02X%02X%02X",
		math.clamp(math.floor(c.R * 255 + 0.5), 0, 255),
		math.clamp(math.floor(c.G * 255 + 0.5), 0, 255),
		math.clamp(math.floor(c.B * 255 + 0.5), 0, 255))
end

function Utils.getWordBeforeCursor(text, cursorIndex)
	return (text:sub(1, cursorIndex):match("[%w_%.]+$")) or ""
end

function Utils.getTextSize(text, size, font, limit)
	if typeof(font) == "Font" then
		local dl = Utils.DummyLabel
		dl.Text = text
		dl.TextSize = size
		dl.FontFace = font
		dl.Size = UDim2.new(0, limit.X, 0, limit.Y)
		return dl.TextBounds
	end
	return TextService:GetTextSize(text, size, font, limit)
end

function Utils.getCharMetrics(size, font)
	local key = tostring(size) .. "|" .. tostring(font)
	local cached = Utils.CharMetricCache[key]
	if cached then return cached.w, cached.h end
	local vec = Utils.getTextSize("M", size, font, Vector2.new(10000, 10000))
	local w = math.max(1, vec.X)
	local h = math.max(size, vec.Y + 4)
	Utils.CharMetricCache[key] = { w = w, h = h }
	return w, h
end

function Utils.measureWidth(str, size, font, cw)
	if str == "" then return 0 end
	if font == Enum.Font.Code or font == Enum.Font.RobotoMono then
		return (utf8.len(str) or #str) * cw
	end
	return Utils.getTextSize(str, size, font, Vector2.new(10000, 10000)).X
end

function Utils.getCharacter(keyCode, isShiftDown)
	if keyCode.Value >= Enum.KeyCode.A.Value and keyCode.Value <= Enum.KeyCode.Z.Value then
		local s = UserInputService:GetStringForKeyCode(keyCode)
		return isShiftDown and s:upper() or s:lower()
	end
	if isShiftDown and KeyMaps.Shift[keyCode] then return KeyMaps.Shift[keyCode] end
	if KeyMaps.Unshift[keyCode] then return KeyMaps.Unshift[keyCode] end
	return ""
end

do
	local gsub = string.gsub
	function Utils.escapeRichText(s)
		s = gsub(s, "&", "&amp;")
		s = gsub(s, "<", "&lt;")
		s = gsub(s, ">", "&gt;")
		return s
	end
end

function Utils.getNextWordBoundary(text, index)
	local len = #text
	if index >= len then return len end
	local i = index + 1
	while i <= len and text:sub(i, i):match("%s") do i = i + 1 end
	if i > len then return len end
	local isWord = text:sub(i, i):match("[%w_]") ~= nil
	while i <= len do
		local c = text:sub(i, i)
		if c:match("%s") or (c:match("[%w_]") ~= nil) ~= isWord then break end
		i = i + 1
	end
	return i - 1
end

function Utils.getPrevWordBoundary(text, index)
	if index <= 0 then return 0 end
	local i = index
	while i >= 1 and text:sub(i, i):match("%s") do i = i - 1 end
	if i < 1 then return 0 end
	local isWord = text:sub(i, i):match("[%w_]") ~= nil
	while i >= 1 do
		local c = text:sub(i, i)
		if c:match("%s") or (c:match("[%w_]") ~= nil) ~= isWord then break end
		i = i - 1
	end
	return i
end

function Utils.getWordAtIndex(text, index)
	local s, e = index, index
	while s > 0 and text:sub(s, s):match("[%w_]") do s = s - 1 end
	while e < #text and text:sub(e + 1, e + 1):match("[%w_]") do e = e + 1 end
	return s, e
end

function Utils.findWrapPoint(text, startIdx, endIdx, textSize, font, limit, defaultHeight)
	local lo, hi, best = startIdx, endIdx, startIdx
	while lo <= hi do
		local mid = math.floor((lo + hi) / 2)
		if Utils.getTextSize(text:sub(startIdx, mid), textSize, font, limit).Y <= defaultHeight then
			best = mid
			lo = mid + 1
		else
			hi = mid - 1
		end
	end
	if best < endIdx then
		local spaceBack = text:sub(startIdx, best):match(".*()%s")
		if spaceBack and spaceBack > 1 then return startIdx + spaceBack - 1 end
	end
	return best
end

function Utils.countWord(str, word)
	local count = 0
	for _ in str:gmatch("%f[%w]" .. word .. "%f[%W]") do count = count + 1 end
	return count
end

function Utils.getBlockDelta(lineStr)
	local clean = lineStr:gsub('".-"', ""):gsub("'.-'", ""):gsub("%-%-.*", "")
	local opens = Utils.countWord(clean, "if") + Utils.countWord(clean, "while")
		+ Utils.countWord(clean, "for") + Utils.countWord(clean, "function")
		+ Utils.countWord(clean, "repeat")
	if clean:match("^%s*do%f[%W]") then opens = opens + 1 end
	local _, ob = clean:gsub("{", "")
	local closes = Utils.countWord(clean, "end") + Utils.countWord(clean, "until")
	local _, cb = clean:gsub("}", "")
	return (opens + ob) - (closes + cb)
end

local ScrollBar = {}
ScrollBar.__index = ScrollBar

function ScrollBar.new(container, isVertical)
	local self = setmetatable({}, ScrollBar)
	self.Container = container
	self.IsVertical = isVertical
	self.ViewSize = 0
	self.ContentSize = 0
	self.ScrollPos = 0
	self.Connections = {}
	self.OnScroll = nil
	self.IsDraggingThumb = false

	local get = container.GetAttribute
	self.TrackColor = get(container, "ScrollBarTrackColor3") or GlobalSettings.ScrollBarTrackColor3
	self.ThumbColor = get(container, "ScrollBarThumbColor3") or GlobalSettings.ScrollBarThumbColor3
	self.HoverColor = get(container, "ScrollBarHoverColor3") or GlobalSettings.ScrollBarHoverColor3
	self.PressColor = get(container, "ScrollBarPressColor3") or GlobalSettings.ScrollBarPressColor3
	self.TrackTransparency = get(container, "ScrollBarTrackTransparency") or GlobalSettings.ScrollBarTrackTransparency
	self.ThumbTransparency = get(container, "ScrollBarThumbTransparency") or GlobalSettings.ScrollBarThumbTransparency
	local SSZ = CONST.SCROLLBAR_SIZE

	local bar = Instance.new("Frame")
	bar.Name = isVertical and "VScrollBar" or "HScrollBar"
	bar.BackgroundColor3 = self.TrackColor
	bar.BorderSizePixel = 0
	bar.Size = isVertical and UDim2.new(0, SSZ, 1, 0) or UDim2.new(1, -SSZ, 0, SSZ)
	bar.Position = isVertical and UDim2.new(1, -SSZ, 0, 0) or UDim2.new(0, 0, 1, -SSZ)
	bar.ZIndex = 100
	bar.BackgroundTransparency = self.TrackTransparency
	bar.Visible = false
	bar.Parent = container
	self.BarFrame = bar

	local track = Instance.new("Frame")
	track.Name = "Track"
	track.BackgroundTransparency = 1
	track.BorderSizePixel = 0
	track.Size = isVertical and UDim2.new(1, 0, 1, -4) or UDim2.new(1, -4, 1, 0)
	track.Position = isVertical and UDim2.new(0, 0, 0, 2) or UDim2.new(0, 2, 0, 0)
	track.ZIndex = 100
	track.Parent = bar
	self.Track = track

	local thumb = Instance.new("Frame")
	thumb.Name = "Thumb"
	thumb.BackgroundColor3 = self.ThumbColor
	thumb.BorderSizePixel = 0
	thumb.Size = isVertical and UDim2.new(1, -4, 0, 30) or UDim2.new(0, 30, 1, -4)
	thumb.Position = isVertical and UDim2.new(0, 2, 0, 0) or UDim2.new(0, 0, 0, 2)
	thumb.ZIndex = 101
	thumb.Visible = false
	thumb.BackgroundTransparency = self.ThumbTransparency
	thumb.Parent = track
	self.Thumb = thumb

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = thumb

	local trackBtn = Instance.new("TextButton")
	trackBtn.Size = UDim2.new(1, 0, 1, 0)
	trackBtn.BackgroundTransparency = 1
	trackBtn.Text = ""
	trackBtn.ZIndex = 100
	trackBtn.Parent = track

	local thumbBtn = Instance.new("TextButton")
	thumbBtn.Size = UDim2.new(1, 0, 1, 0)
	thumbBtn.BackgroundTransparency = 1
	thumbBtn.Text = ""
	thumbBtn.ZIndex = 102
	thumbBtn.Parent = thumb

	local dragStartMouse, dragStartOffset = 0, 0
	table.insert(self.Connections, thumbBtn.MouseEnter:Connect(function()
		thumb.BackgroundColor3 = self.HoverColor
		thumb.BackgroundTransparency = 0
	end))
	table.insert(self.Connections, thumbBtn.MouseLeave:Connect(function()
		if not self.IsDraggingThumb then
			thumb.BackgroundColor3 = self.ThumbColor
			thumb.BackgroundTransparency = self.ThumbTransparency
		end
	end))
	table.insert(self.Connections, thumbBtn.MouseButton1Down:Connect(function()
		self.IsDraggingThumb = true
		thumb.BackgroundColor3 = self.PressColor
		thumb.BackgroundTransparency = 0
		local loc = UserInputService:GetMouseLocation()
		dragStartMouse = isVertical and loc.Y or loc.X
		dragStartOffset = isVertical and thumb.Position.Y.Offset or thumb.Position.X.Offset
	end))
	table.insert(self.Connections, trackBtn.MouseButton1Down:Connect(function()
		local loc = UserInputService:GetMouseLocation()
		local trackPos = isVertical and track.AbsolutePosition.Y or track.AbsolutePosition.X
		local trackSize = isVertical and track.AbsoluteSize.Y or track.AbsoluteSize.X
		local thumbSize = isVertical and thumb.AbsoluteSize.Y or thumb.AbsoluteSize.X
		local maxOffset = math.max(0, trackSize - thumbSize)
		if maxOffset <= 0 then return end
		local ratio = math.clamp(((isVertical and loc.Y or loc.X) - trackPos - (thumbSize / 2)) / maxOffset, 0, 1)
		local maxScroll = math.max(0, self.ContentSize - self.ViewSize)
		if self.OnScroll then self.OnScroll(ratio * maxScroll, true) end
	end))
	table.insert(self.Connections, UserInputService.InputChanged:Connect(function(input)
		if self.IsDraggingThumb and input.UserInputType == Enum.UserInputType.MouseMovement then
			local loc = UserInputService:GetMouseLocation()
			local delta = (isVertical and loc.Y or loc.X) - dragStartMouse
			local trackSize = isVertical and track.AbsoluteSize.Y or track.AbsoluteSize.X
			local thumbSize = isVertical and thumb.AbsoluteSize.Y or thumb.AbsoluteSize.X
			local maxOffset = math.max(0, trackSize - thumbSize)
			local ratio = maxOffset > 0 and (math.clamp(dragStartOffset + delta, 0, maxOffset) / maxOffset) or 0
			local maxScroll = math.max(0, self.ContentSize - self.ViewSize)
			if self.OnScroll then self.OnScroll(ratio * maxScroll, true) end
		end
	end))
	table.insert(self.Connections, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 and self.IsDraggingThumb then
			self.IsDraggingThumb = false
			thumb.BackgroundColor3 = self.ThumbColor
			thumb.BackgroundTransparency = self.ThumbTransparency
		end
	end))

	return self
end

function ScrollBar:SetColors(trackColor, thumbColor)
	self.TrackColor = trackColor or self.TrackColor
	self.ThumbColor = thumbColor or self.ThumbColor
	self.BarFrame.BackgroundColor3 = self.TrackColor
	if not self.IsDraggingThumb then self.Thumb.BackgroundColor3 = self.ThumbColor end
end

function ScrollBar:UpdateMetrics(viewSize, contentSize, scrollPos)
	self.ViewSize = viewSize
	self.ContentSize = contentSize
	self.ScrollPos = scrollPos
	if contentSize <= viewSize + 1 then
		self.BarFrame.Visible = false
		self.Thumb.Visible = false
		return
	end
	self.BarFrame.Visible = true
	self.Thumb.Visible = true
	local trackSize = self.IsVertical and self.Track.AbsoluteSize.Y or self.Track.AbsoluteSize.X
	if trackSize <= 0 then return end
	local maxScroll = contentSize - viewSize
	local thumbSize = math.max(CONST.SCROLL_THUMB_MIN, math.clamp(viewSize / contentSize, 0, 1) * trackSize)
	local scrollRatio = maxScroll > 0 and math.clamp(scrollPos / maxScroll, 0, 1) or 0
	local thumbOffset = scrollRatio * (trackSize - thumbSize)
	if self.IsVertical then
		self.Thumb.Size = UDim2.new(1, -4, 0, thumbSize)
		self.Thumb.Position = UDim2.new(0, 2, 0, thumbOffset)
	else
		self.Thumb.Size = UDim2.new(0, thumbSize, 1, -4)
		self.Thumb.Position = UDim2.new(0, thumbOffset, 0, 2)
	end
end

function ScrollBar:Destroy()
	for i = 1, #self.Connections do self.Connections[i]:Disconnect() end
	table.clear(self.Connections)
	if self.BarFrame then self.BarFrame:Destroy() end
end

local LuaUEngine = {}
LuaUEngine.__index = LuaUEngine

function LuaUEngine.HighlightFrame(parent, text, config)
	config = config or {}
	local dummy = setmetatable({ SyntaxRules = config.SyntaxRules or DefaultSyntaxRules }, LuaUEngine)
	text = text:gsub("\t", "    ")
	local container = Instance.new("Frame")
	container.Name = "SyntaxFrame"
	container.Size = config.Size or UDim2.new(1, 0, 1, 0)
	container.BackgroundTransparency = config.BackgroundTransparency or 1
	container.BackgroundColor3 = config.BackgroundColor3 or GlobalSettings.BackgroundColor3
	container.BorderSizePixel = 0
	container.Parent = parent

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.RichText = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.Font = config.Font or Enum.Font.Code
	label.TextSize = config.TextSize or 14
	label.TextColor3 = config.TextColor3 or GlobalSettings.TextColor3
	label.Text = dummy:ApplySyntax(text, "none")
	label.Parent = container

	if config.Copyable then
		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, 0, 1, 0)
		box.BackgroundTransparency = 1
		box.TextTransparency = 1
		box.TextXAlignment = Enum.TextXAlignment.Left
		box.TextYAlignment = Enum.TextYAlignment.Top
		box.Font = config.Font or Enum.Font.Code
		box.TextSize = config.TextSize or 14
		box.Text = text
		box.ClearTextOnFocus = false
		box.TextEditable = false
		box.Parent = container
	end
	return container, label
end

function LuaUEngine.newConsole(container, config)
	config = config or {}
	local console = { Container = container, Config = config }
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, 0, 1, 0)
	scroll.BackgroundTransparency = config.BackgroundTransparency or 0
	scroll.BackgroundColor3 = config.BackgroundColor3 or Color3.fromRGB(13, 14, 18)
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 6
	scroll.ScrollBarImageColor3 = Color3.fromRGB(68, 74, 92)
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.Parent = container

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll

	local dummy = setmetatable({ SyntaxRules = config.SyntaxRules or DefaultSyntaxRules }, LuaUEngine)
	local logs, lineCount = {}, 0

	function console:Log(text)
		lineCount = lineCount + 1
		local ts = config.TextSize or 14
		local frame = Instance.new("Frame")
		frame.Size = UDim2.new(1, 0, 0, ts + 6)
		frame.BackgroundTransparency = 1
		frame.LayoutOrder = lineCount
		text = text:gsub("\t", "    ")

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -12, 1, 0)
		label.Position = UDim2.new(0, 6, 0, 0)
		label.BackgroundTransparency = 1
		label.RichText = true
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Font = config.Font or Enum.Font.Code
		label.TextSize = ts
		label.TextColor3 = config.TextColor3 or GlobalSettings.TextColor3
		label.Text = dummy:ApplySyntax(text, "none")
		label.Parent = frame

		if config.Copyable ~= false then
			local box = Instance.new("TextBox")
			box.Size = UDim2.new(1, 0, 1, 0)
			box.BackgroundTransparency = 1
			box.TextTransparency = 1
			box.TextXAlignment = Enum.TextXAlignment.Left
			box.Font = config.Font or Enum.Font.Code
			box.TextSize = ts
			box.Text = text
			box.ClearTextOnFocus = false
			box.TextEditable = false
			box.Parent = frame
		end

		frame.Parent = scroll
		logs[#logs + 1] = frame
		task.defer(function()
			if scroll.Parent then scroll.CanvasPosition = Vector2.new(0, scroll.AbsoluteCanvasSize.Y) end
		end)
	end

	function console:Clear()
		for i = 1, #logs do logs[i]:Destroy() end
		table.clear(logs)
		lineCount = 0
	end
	return console
end

function LuaUEngine.new(canvasGroup)
	if canvasGroup and canvasGroup:IsA("CanvasGroup") then
		local replacement = Instance.new("Frame")
		replacement.Name = canvasGroup.Name
		replacement.Size = canvasGroup.Size
		replacement.Position = canvasGroup.Position
		replacement.AnchorPoint = canvasGroup.AnchorPoint
		replacement.BackgroundColor3 = canvasGroup:GetAttribute("BackgroundColor3") or canvasGroup.BackgroundColor3
		replacement.BackgroundTransparency = canvasGroup:GetAttribute("BackgroundTransparency") or canvasGroup.BackgroundTransparency
		replacement.BorderColor3 = canvasGroup.BorderColor3
		replacement.BorderSizePixel = 0
		replacement.ZIndex = canvasGroup.ZIndex
		replacement.LayoutOrder = canvasGroup.LayoutOrder
		replacement.ClipsDescendants = true
		replacement.Parent = canvasGroup.Parent
		for k, v in pairs(canvasGroup:GetAttributes()) do replacement:SetAttribute(k, v) end
		for _, child in ipairs(canvasGroup:GetChildren()) do child.Parent = replacement end
		canvasGroup:Destroy()
		canvasGroup = replacement
	end

	local initText = canvasGroup:GetAttribute("Text")
	if initText and initText:find("\t", 1, true) then
		initText = initText:gsub("\t", "    ")
		canvasGroup:SetAttribute("Text", initText)
	end

	local self = setmetatable({}, LuaUEngine)
	self.CanvasGroup = canvasGroup
	self.Connections = {}
	self.Destroyed = false
	self.LinesPool = {}
	self.HighlightPool = {}
	self.LineNumbersPool = {}
	self.MinimapLinesPool = {}
	self.FoldButtonsPool = {}
	self.IndentGuidesPool = {}
	self.AutocompleteRows = {}
	self.FoldedLines = {}
	self.CurrentFoldPairs = {}
	self.SyntaxRules = DefaultSyntaxRules
	self.IsFocused = false
	self.IsDragging = false
	self.IsDraggingGutter = false
	self.GutterAnchorLine = 1
	self.DraggingMinimap = false
	self.IsPasting = false
	self.CursorIndex = 0
	self.SelectionStart = 0
	self.ScrollOffset = Vector2.new(0, 0)
	self.TargetScrollOffset = Vector2.new(0, 0)
	self.CaretPos = Vector2.new(6, 6)
	self.TargetCaretPos = Vector2.new(6, 6)
	self.LineHighlightY = 6
	self.TargetLineHighlightY = 6
	self.MinimapScrollY = 0
	self.DocumentHeight = 0
	self.CachedDocumentWidth = 0
	self.HeldKey = nil
	self.KeyTimer = 0
	self.KeyTick = 0
	self.BlinkTimer = 0
	self.ClickCount = 0
	self.LastClickTime = 0
	self.LastTypedChar = ""
	self.LastTypedTick = 0
	self.LastHistoryTime = 0
	self.LastHistoryType = ""
	self.History = { { text = initText or "", cursor = 0, sel = 0 } }
	self.HistoryIdx = 1
	self.SinkActionName = "LuaUEngineSink_" .. HttpService:GenerateGUID(false)
	self.FindUI = nil
	self.FindMatches = {}
	self.CurrentMatchIndex = 0
	self.FindTextConn = nil
	self.FindResizeConn = nil
	self.FindEscConn = nil
	self.SuppressedKeys = {}
	self.AwaitingRelease = false
	self.AutocompleteVisible = false
	self.AutocompleteMatches = {}
	self.AutocompleteIndex = 1
	self.AutocompleteSelectionColor = DefaultSyntaxRules.SelectedMenuItemBackground.color
	self.AutocompleteBackgroundColor = DefaultSyntaxRules.MenuItemBackground.color
	self.AutocompleteTextColor = DefaultSyntaxRules.MenuPrimaryTextColor.color
	self.AutocompleteSelectedTextColor = DefaultSyntaxRules.MenuSelectedTextColor.color

	Baseline.Instances[#Baseline.Instances + 1] = self
	canvasGroup.BackgroundColor3 = canvasGroup:GetAttribute("BackgroundColor3") or GlobalSettings.BackgroundColor3
	canvasGroup.BorderSizePixel = 0
	canvasGroup.ClipsDescendants = true
	canvasGroup.Active = true

	do
		local outer = Instance.new("Frame")
		outer.Name = "LuaUEngineLineNumbers"
		outer.BackgroundColor3 = Color3.fromRGB(17, 18, 23)
		outer.BorderSizePixel = 0
		outer.ClipsDescendants = true
		outer.ZIndex = 11
		outer.Parent = canvasGroup
		self.LineNumbersContainer = outer

		local sep = Instance.new("Frame")
		sep.Name = "GutterDivider"
		sep.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
		sep.BorderSizePixel = 0
		sep.Size = UDim2.new(0, 1, 1, 0)
		sep.Position = UDim2.new(1, -1, 0, 0)
		sep.ZIndex = 12
		sep.Parent = outer

		local accent = Instance.new("Frame")
		accent.Name = "GutterActiveAccent"
		accent.BackgroundColor3 = Color3.fromRGB(82, 139, 255)
		accent.BorderSizePixel = 0
		accent.Size = UDim2.new(0, 2, 0, 18)
		accent.Visible = false
		accent.ZIndex = 13
		accent.Parent = outer
		self.GutterActiveAccent = accent

		local inner = Instance.new("Frame")
		inner.Name = "LuaUEngineLineNumbersInner"
		inner.BackgroundTransparency = 1
		inner.Size = UDim2.new(1, 0, 0, 0)
		inner.Parent = outer
		self.LineNumbersInner = inner
	end

	do
		local outer = Instance.new("Frame")
		outer.Name = "LuaUEngineMinimap"
		outer.BackgroundColor3 = GlobalSettings.BackgroundColor3
		outer.BorderSizePixel = 0
		outer.ClipsDescendants = true
		outer.ZIndex = 3
		outer.Parent = canvasGroup
		self.MinimapContainer = outer

		local mSep = Instance.new("Frame")
		mSep.BackgroundColor3 = Color3.fromRGB(26, 29, 38)
		mSep.BorderSizePixel = 0
		mSep.Size = UDim2.new(0, 1, 1, 0)
		mSep.ZIndex = 4
		mSep.Parent = outer

		local inner = Instance.new("Frame")
		inner.Name = "LuaUEngineMinimapInner"
		inner.BackgroundTransparency = 1
		inner.Size = UDim2.new(1, 0, 1, 0)
		inner.Parent = outer
		self.MinimapInner = inner

		local slider = Instance.new("Frame")
		slider.Name = "LuaUEngineMinimapSlider"
		slider.BackgroundColor3 = Color3.fromRGB(100, 112, 140)
		slider.BackgroundTransparency = 0.86
		slider.BorderSizePixel = 0
		slider.ZIndex = 4
		slider.Parent = inner
		self.MinimapSlider = slider
	end

	do
		local c = Instance.new("Frame")
		c.Name = "LuaUEngineTextContainer"
		c.BackgroundTransparency = 1
		c.ClipsDescendants = true
		c.ZIndex = 2
		c.Parent = canvasGroup
		self.TextContainer = c

		local curLine = Instance.new("Frame")
		curLine.Name = "LuaUEngineCurrentLine"
		curLine.BackgroundColor3 = DefaultSyntaxRules.CurrentLineHighlightColor.color
		curLine.BackgroundTransparency = 0.25
		curLine.BorderSizePixel = 0
		curLine.ZIndex = 1
		curLine.Visible = false
		curLine.Parent = c
		self.CurrentLineHighlight = curLine

		local inner = Instance.new("Frame")
		inner.Name = "LuaUEngineInnerFrame"
		inner.BackgroundTransparency = 1
		inner.Size = UDim2.new(0, 0, 0, 0)
		inner.ZIndex = 2
		inner.Parent = c
		self.InnerFrame = inner

		local guides = Instance.new("Frame")
		guides.Name = "LuaUEngineIndentGuides"
		guides.BackgroundTransparency = 1
		guides.Size = UDim2.new(0, 0, 0, 0)
		guides.ZIndex = 1
		guides.Parent = inner
		self.IndentGuideContainer = guides
	end

	local function makeOverlayLabel(name, z, color, vis)
		local l = Instance.new("TextLabel")
		l.Name = name
		l.Size = UDim2.new(0, 10000, 0, 25)
		l.Position = UDim2.new(0, 6, 0, 6)
		l.BackgroundTransparency = 1
		l.TextWrapped = false
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextYAlignment = Enum.TextYAlignment.Top
		l.ZIndex = z
		if color then l.TextColor3 = color end
		if vis ~= nil then l.Visible = vis end
		l.Parent = self.InnerFrame
		return l
	end

	self.PlaceholderLabel = makeOverlayLabel("PlaceholderTextLabel", 2)
	self.GhostTextLabel = makeOverlayLabel("GhostTextLabel", 3, Color3.fromRGB(86, 94, 114), false)

	local hc = Instance.new("Frame")
	hc.Name = "LuaUEngineHighlightContainer"
	hc.Size = UDim2.new(0, 0, 0, 0)
	hc.BackgroundTransparency = 1
	hc.ZIndex = 2
	hc.Parent = self.InnerFrame
	self.HighlightContainer = hc

	local blinker = Instance.new("Frame")
	blinker.Name = "LuaUEngineBlinker"
	blinker.Size = UDim2.new(0, 2, 0, 16)
	blinker.BackgroundColor3 = GlobalSettings.BlinkerColor3
	blinker.BorderSizePixel = 0
	blinker.Visible = false
	blinker.ZIndex = 5
	blinker.Parent = self.InnerFrame
	self.Blinker = blinker

	local pb = Instance.new("TextBox")
	pb.Name = "LuaUEnginePasteBox"
	pb.Size = UDim2.new(1, 0, 1, 0)
	pb.BackgroundTransparency = 1
	pb.TextTransparency = 1
	pb.ClearTextOnFocus = false
	pb.MultiLine = true
	pb.Text = ""
	pb.ZIndex = 10
	pb.Parent = canvasGroup
	self.PasteBox = pb

	do
		local ui = Instance.new("Frame")
		ui.Name = "AutocompleteUI"
		ui.Size = UDim2.new(0, 250, 0, 176)
		ui.BackgroundColor3 = self.AutocompleteBackgroundColor
		ui.BorderSizePixel = 0
		ui.ZIndex = 100
		ui.Visible = false
		ui.Parent = canvasGroup
		self.AutocompleteUI = ui

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 5)
		corner.Parent = ui

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(42, 46, 58)
		stroke.Thickness = 1
		stroke.Parent = ui

		local scroll = Instance.new("ScrollingFrame")
		scroll.Size = UDim2.new(1, -4, 1, -4)
		scroll.Position = UDim2.new(0, 2, 0, 2)
		scroll.BackgroundTransparency = 1
		scroll.ScrollBarThickness = 3
		scroll.ScrollBarImageColor3 = Color3.fromRGB(68, 74, 92)
		scroll.BorderSizePixel = 0
		scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.None
		scroll.ZIndex = 101
		scroll.Parent = ui
		self.AutocompleteScroll = scroll

		local layout = Instance.new("UIListLayout")
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = scroll

		local hint = Instance.new("Frame")
		hint.Name = "AutocompleteHint"
		hint.BackgroundColor3 = self.AutocompleteBackgroundColor
		hint.BorderSizePixel = 0
		hint.Visible = false
		hint.ZIndex = 101
		hint.Parent = ui
		self.AutocompleteHint = hint

		local hCorner = Instance.new("UICorner")
		hCorner.CornerRadius = UDim.new(0, 4)
		hCorner.Parent = hint

		local hs = Instance.new("UIStroke")
		hs.Color = Color3.fromRGB(42, 46, 58)
		hs.Thickness = 1
		hs.Parent = hint

		local ht = Instance.new("TextLabel")
		ht.Size = UDim2.new(1, -12, 1, 0)
		ht.Position = UDim2.new(0, 6, 0, 0)
		ht.BackgroundTransparency = 1
		ht.TextColor3 = DefaultSyntaxRules.MenuSecondaryTextColor.color
		ht.Font = Enum.Font.Code
		ht.TextSize = 12
		ht.TextXAlignment = Enum.TextXAlignment.Left
		ht.ZIndex = 102
		ht.Parent = hint
		self.AutocompleteHintText = ht
	end

	if not canvasGroup:GetAttribute("HideScrollbars") then
		self.VScrollBar = ScrollBar.new(canvasGroup, true)
		self.VScrollBar.OnScroll = function(newY, instant)
			self:SetScrollTarget(Vector2.new(self.TargetScrollOffset.X, newY), instant)
		end
		self.HScrollBar = ScrollBar.new(canvasGroup, false)
		self.HScrollBar.OnScroll = function(newX, instant)
			self:SetScrollTarget(Vector2.new(newX, self.TargetScrollOffset.Y), instant)
		end
	end

	table.insert(self.Connections, self.MinimapContainer.MouseEnter:Connect(function()
		self.MinimapSlider.BackgroundTransparency = 0.74
	end))
	table.insert(self.Connections, self.MinimapContainer.MouseLeave:Connect(function()
		if not self.DraggingMinimap then self.MinimapSlider.BackgroundTransparency = 0.86 end
	end))

	table.insert(self.Connections, self.PasteBox:GetPropertyChangedSignal("Text"):Connect(function()
		local text = self.PasteBox.Text
		if text == "" then return end
		task.defer(function()
			if self.PasteBox and self.PasteBox.Text == text then self.PasteBox.Text = "" end
		end)
		if self.AwaitingRelease or text == "\n" or text == "\r\n" or text == "\r" then return end
		local isManual = (#text == 1) and (text == self.LastTypedChar) and ((tick() - self.LastTypedTick) < CONST.PASTE_GAP)
		if not isManual then self:PasteChunked(text) end
	end))

	table.insert(self.Connections, self.PasteBox.FocusLost:Connect(function()
		if not self.IsFocused then return end
		task.defer(function()
			if self.IsFocused and not self.Destroyed and not self.AwaitingRelease and self.PasteBox then
				self.PasteBox:CaptureFocus()
			end
		end)
	end))

	local function isInside(gui, pos)
		if not gui or not gui.Visible then return false end
		local ap, as = gui.AbsolutePosition, gui.AbsoluteSize
		return pos.X >= ap.X and pos.X <= ap.X + as.X and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y
	end

	table.insert(self.Connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if self.Destroyed then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local pos = input.Position
			if (self.VScrollBar and isInside(self.VScrollBar.BarFrame, pos))
				or (self.HScrollBar and isInside(self.HScrollBar.BarFrame, pos))
				or (self.FindUI and isInside(self.FindUI, pos)) then
				return
			end
			if self.MinimapContainer and self.MinimapContainer.Visible and isInside(self.MinimapContainer, pos) then
				self.DraggingMinimap = true
				self.MinimapSlider.BackgroundTransparency = 0.72
				self:ScrollToMinimap(pos.Y)
				return
			end
			if self.AutocompleteUI.Visible and (isInside(self.AutocompleteUI, pos) or isInside(self.AutocompleteHint, pos)) then
				return
			end
			if self.LineNumbersContainer and self.LineNumbersContainer.Visible and isInside(self.LineNumbersContainer, pos) then
				for _, fb in ipairs(self.FoldButtonsPool) do
					if fb.Visible and isInside(fb, pos) then return end
				end
				self:Focus()
				self:HideAutocomplete()
				local clickedLine = self:GetLineAtY((pos.Y - self.InnerFrame.AbsolutePosition.Y) - 6)
				self.GutterAnchorLine = clickedLine
				self.IsDraggingGutter = true
				self:SelectLineRange(clickedLine, clickedLine)
				self:UpdateBlinker(false)
				return
			end
			if isInside(self.CanvasGroup, pos) then
				self:Focus()
				self:HideAutocomplete()
				local relX = (pos.X - self.InnerFrame.AbsolutePosition.X) - 6
				local relY = (pos.Y - self.InnerFrame.AbsolutePosition.Y) - 6
				local shiftDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
				local closestIdx = self:GetClosestCursorIndex(relX, relY)
				local now = tick()
				self.ClickCount = ((now - self.LastClickTime) < CONST.DOUBLE_CLICK_MS) and (self.ClickCount + 1) or 1
				self.LastClickTime = now
				local dispText = self:GetDisplayText()
				if self.ClickCount == 2 then
					self.SelectionStart, self.CursorIndex = Utils.getWordAtIndex(dispText, closestIdx)
				elseif self.ClickCount >= 3 then
					local lm = self:GetLineMapCached(dispText, self.CanvasGroup:GetAttribute("TextSize"), self.CanvasGroup:GetAttribute("Font"), self:GetLimit())
					for i = 1, #lm do
						local line = lm[i]
						if closestIdx >= (line.startIdx - 1) and closestIdx <= (line.renderEndIdx or line.endIdx) then
							self.SelectionStart = line.startIdx - 1
							self.CursorIndex = line.endIdx
							break
						end
					end
				elseif shiftDown then
					self.CursorIndex = closestIdx
				else
					self.SelectionStart = closestIdx
					self.CursorIndex = closestIdx
				end
				self.IsDragging = true
				self:UpdateBlinker(false)
			else
				self:Unfocus()
			end
		elseif input.UserInputType == Enum.UserInputType.Keyboard then
			if not self.IsFocused then return end
			if self.AwaitingRelease then
				if KeyMaps.SinkSet[input.KeyCode] then self.SuppressedKeys[input.KeyCode] = true end
				return
			end
			if gameProcessed and not KeyMaps.SinkSet[input.KeyCode] then return end
			if self.SuppressedKeys[input.KeyCode] then return end

			local shiftDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
			local ctrlDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
			local altDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) or UserInputService:IsKeyDown(Enum.KeyCode.RightAlt)

			if ctrlDown and input.KeyCode == Enum.KeyCode.Space then
				self:UpdateAutocompleteUI(true)
				return
			end
			if self.AutocompleteVisible then
				local text = self.CanvasGroup:GetAttribute("Text") or ""
				local word = Utils.getWordBeforeCursor(text, self.CursorIndex)
				local match = self.AutocompleteMatches[self.AutocompleteIndex]
				local kc = input.KeyCode
				if kc == Enum.KeyCode.Down then
					self.AutocompleteIndex = math.min(self.AutocompleteIndex + 1, #self.AutocompleteMatches)
					self:RenderAutocomplete(); return
				elseif kc == Enum.KeyCode.Up then
					self.AutocompleteIndex = math.max(self.AutocompleteIndex - 1, 1)
					self:RenderAutocomplete(); return
				elseif kc == Enum.KeyCode.Right then
					if self.GhostTextLabel.Visible and self:CommitAutocomplete() then return end
				elseif kc == Enum.KeyCode.Tab then
					if self:CommitAutocomplete() then return end
				elseif kc == Enum.KeyCode.Return or kc == Enum.KeyCode.KeypadEnter then
					if match and match.word == word then self:HideAutocomplete(); return
					elseif self:CommitAutocomplete() then return end
				elseif kc == Enum.KeyCode.Escape then
					self:HideAutocomplete(); return
				end
			end

			if input.KeyCode == Enum.KeyCode.Escape then
				if self.FindUI then self:CloseFindUI(); return
				elseif self.SelectionStart ~= self.CursorIndex then
					self.SelectionStart = self.CursorIndex; self:UpdateBlinker(false); return
				end
			end

			if ctrlDown and shiftDown and input.KeyCode == Enum.KeyCode.F then self:Format(); return
			elseif ctrlDown and shiftDown and input.KeyCode == Enum.KeyCode.K then self:DeleteCurrentLine(); return
			elseif ctrlDown and input.KeyCode == Enum.KeyCode.Slash then self:ToggleComment(); return
			elseif ctrlDown and input.KeyCode == Enum.KeyCode.L then self:SelectCurrentLine(); return
			elseif ctrlDown and input.KeyCode == Enum.KeyCode.D then self:DuplicateLine(); return
			elseif ctrlDown and input.KeyCode == Enum.KeyCode.A then
				self.SelectionStart = 0; self.CursorIndex = #(self:GetDisplayText()); self:UpdateBlinker(true); return
			elseif ctrlDown and input.KeyCode == Enum.KeyCode.Z then self:Undo(); return
			elseif ctrlDown and input.KeyCode == Enum.KeyCode.Y then self:Redo(); return
			elseif ctrlDown and input.KeyCode == Enum.KeyCode.C then self:Copy(); return
			elseif ctrlDown and input.KeyCode == Enum.KeyCode.X then self:Cut(); return
			elseif ctrlDown and input.KeyCode == Enum.KeyCode.V then self.LastTypedChar = ""; return
			elseif ctrlDown and input.KeyCode == Enum.KeyCode.F then self:ToggleFindUI(false); return
			elseif ctrlDown and input.KeyCode == Enum.KeyCode.H then self:OpenFindUI(true); return
			elseif altDown and (input.KeyCode == Enum.KeyCode.Up or input.KeyCode == Enum.KeyCode.Down) then
				self:MoveLines(input.KeyCode == Enum.KeyCode.Up and -1 or 1); return
			end

			local kc = input.KeyCode
			local isRepeatable = kc == Enum.KeyCode.Backspace or kc == Enum.KeyCode.Delete
				or kc == Enum.KeyCode.Return or kc == Enum.KeyCode.KeypadEnter
				or kc == Enum.KeyCode.Left or kc == Enum.KeyCode.Right
				or kc == Enum.KeyCode.Up or kc == Enum.KeyCode.Down
				or kc == Enum.KeyCode.Tab or Utils.getCharacter(kc, shiftDown) ~= ""
			self:ProcessKey(kc, shiftDown, ctrlDown)
			if isRepeatable then
				self.HeldKey = kc; self.KeyTimer = 0; self.KeyTick = 0
			end
		end
	end))

	table.insert(self.Connections, UserInputService.InputChanged:Connect(function(input)
		if self.Destroyed then return end
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			local pos = input.Position
			if isInside(self.CanvasGroup, pos) then
				if self.AutocompleteUI.Visible and isInside(self.AutocompleteUI, pos) then return end
				local dir = -math.sign(input.Position.Z)
				local shiftDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
				if shiftDown then
					local ts = self.CanvasGroup:GetAttribute("TextSize") or 14
					local font = self.CanvasGroup:GetAttribute("Font") or Enum.Font.Code
					local lineNumMargin = self:GetLineNumberMargin(ts, font)
					local scrollbarW = (self.VScrollBar and self.VScrollBar.BarFrame.Visible) and CONST.SCROLLBAR_SIZE or 0
					local minimapMargin = (self.CanvasGroup:GetAttribute("Minimap") ~= false) and CONST.MINIMAP_WIDTH or 0
					local viewportW = math.max(0, (self.CanvasGroup.AbsoluteSize.X - 12) - lineNumMargin - minimapMargin - scrollbarW)
					local maxX = math.max(0, (self.CachedDocumentWidth or 0) - viewportW)
					self:SetScrollTarget(Vector2.new(math.clamp(self.TargetScrollOffset.X + dir * CONST.SCROLL_STEP, 0, maxX), self.TargetScrollOffset.Y), false)
				else
					local maxY = math.max(0, self.DocumentHeight - self.CanvasGroup.AbsoluteSize.Y)
					self:SetScrollTarget(Vector2.new(self.TargetScrollOffset.X, math.clamp(self.TargetScrollOffset.Y + dir * CONST.SCROLL_STEP, 0, maxY)), false)
				end
			end
			return
		end
		if self.DraggingMinimap and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			self:ScrollToMinimap(input.Position.Y); return
		end
		if self.IsDraggingGutter and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			self:SelectLineRange(self.GutterAnchorLine, self:GetLineAtY((input.Position.Y - self.InnerFrame.AbsolutePosition.Y) - 6))
			self:UpdateBlinker(false); return
		end
		if self.IsDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local pos = input.Position
			self.CursorIndex = self:GetClosestCursorIndex((pos.X - self.InnerFrame.AbsolutePosition.X) - 6, (pos.Y - self.InnerFrame.AbsolutePosition.Y) - 6)
			self:UpdateBlinker(true)
		end
	end))

	table.insert(self.Connections, UserInputService.InputEnded:Connect(function(input)
		if self.Destroyed then return end
		if input.KeyCode and self.SuppressedKeys[input.KeyCode] then self.SuppressedKeys[input.KeyCode] = nil end
		if input.KeyCode == self.HeldKey then
			self.HeldKey = nil
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			self.IsDragging = false
			self.IsDraggingGutter = false
			if self.DraggingMinimap then
				self.DraggingMinimap = false
				self.MinimapSlider.BackgroundTransparency = 0.86
			end
		end
	end))

	table.insert(self.Connections, RunService.RenderStepped:Connect(function(dt)
		if self.Destroyed then return end
		if dt > 0.1 then dt = 0.016 end

		if self.HeldKey then
			self.KeyTimer = self.KeyTimer + dt
			if self.KeyTimer > CONST.KEY_REPEAT_DELAY then
				self.KeyTick = self.KeyTick + dt
				if self.KeyTick > CONST.KEY_REPEAT_TICK then
					self.KeyTick = 0
					local shift = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
					local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
					self:ProcessKey(self.HeldKey, shift, ctrl)
				end
			end
		end

		if self.IsDragging then
			local mPos = UserInputService:GetMouseLocation()
			local tcPos, tcSize = self.TextContainer.AbsolutePosition, self.TextContainer.AbsoluteSize
			local edgeDeltaY = 0
			if mPos.Y < tcPos.Y + 8 then edgeDeltaY = -CONST.EDGE_SCROLL_SPEED * dt
			elseif mPos.Y > tcPos.Y + tcSize.Y - 8 then edgeDeltaY = CONST.EDGE_SCROLL_SPEED * dt end
			if edgeDeltaY ~= 0 then
				local maxY = math.max(0, self.DocumentHeight - self.CanvasGroup.AbsoluteSize.Y)
				self:SetScrollTarget(Vector2.new(self.TargetScrollOffset.X, math.clamp(self.TargetScrollOffset.Y + edgeDeltaY, 0, maxY)), true)
				self.CursorIndex = self:GetClosestCursorIndex((mPos.X - self.InnerFrame.AbsolutePosition.X) - 6, (mPos.Y - self.InnerFrame.AbsolutePosition.Y) - 6)
				self:UpdateBlinker(false)
			end
		end

		local sDiff = self.TargetScrollOffset - self.ScrollOffset
		if sDiff.Magnitude > 0.4 then
			if self.CanvasGroup:GetAttribute("SmoothScroll") ~= false then
				self.ScrollOffset = self.ScrollOffset:Lerp(self.TargetScrollOffset, 1 - math.exp(-CONST.SCROLL_DAMP * dt))
			else
				self.ScrollOffset = self.TargetScrollOffset
			end
			self:UpdateBlinker(false)
		elseif sDiff.Magnitude > 0 then
			self.ScrollOffset = self.TargetScrollOffset
			self:UpdateBlinker(false)
		end

		local cDiff = self.TargetCaretPos - self.CaretPos
		if cDiff.Magnitude > 0.25 then
			self.CaretPos = self.CanvasGroup:GetAttribute("SmoothBlinker")
				and self.CaretPos:Lerp(self.TargetCaretPos, 1 - math.exp(-CONST.CARET_DAMP * dt))
				or self.TargetCaretPos
			self.Blinker.Position = UDim2.new(0, math.round(self.CaretPos.X), 0, math.round(self.CaretPos.Y))
		elseif cDiff.Magnitude > 0 then
			self.CaretPos = self.TargetCaretPos
			self.Blinker.Position = UDim2.new(0, math.round(self.CaretPos.X), 0, math.round(self.CaretPos.Y))
		end

		local lDiff = self.TargetLineHighlightY - self.LineHighlightY
		if math.abs(lDiff) > 0.25 then
			self.LineHighlightY = self.CanvasGroup:GetAttribute("SmoothBlinker")
				and (self.LineHighlightY + lDiff * (1 - math.exp(-CONST.CARET_DAMP * dt)))
				or self.TargetLineHighlightY
			local yVal = math.round(self.LineHighlightY) - math.round(self.ScrollOffset.Y)
			self.CurrentLineHighlight.Position = UDim2.new(0, 0, 0, yVal)
			self.GutterActiveAccent.Position = UDim2.new(0, 0, 0, yVal)
		elseif math.abs(lDiff) > 0 then
			self.LineHighlightY = self.TargetLineHighlightY
			local yVal = math.round(self.LineHighlightY) - math.round(self.ScrollOffset.Y)
			self.CurrentLineHighlight.Position = UDim2.new(0, 0, 0, yVal)
			self.GutterActiveAccent.Position = UDim2.new(0, 0, 0, yVal)
		end

		if self.IsFocused then
			if self.SelectionStart == self.CursorIndex then
				self.BlinkTimer = self.BlinkTimer + dt
				if self.BlinkTimer > CONST.BLINK_INTERVAL then
					self.BlinkTimer = 0
					self.Blinker.Visible = not self.Blinker.Visible
				end
			else
				self.Blinker.Visible = false
			end
		end
	end))

	table.insert(self.Connections, self.CanvasGroup:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if not self.Destroyed then self:UpdateBlinker(false) end
	end))

	table.insert(self.Connections, canvasGroup.AttributeChanged:Connect(function(attributeName)
		if self.Destroyed then return end
		local value = canvasGroup:GetAttribute(attributeName)
		local updateAttrs = {
			Text = true, TextSize = true, Font = true, Minimap = true,
			HighlightColor = true, PasswordMode = true, HideScrollbars = true,
			Wrapped = true, Lines = true, LineNumberColor3 = true, TextColor3 = true,
			AutoHeight = true, IndentGuideColor3 = true,
			IndentGuideTransparency = true, IndentGuideThickness = true,
		}
		if updateAttrs[attributeName] then
			if attributeName == "Text" then self.CachedText = nil end
			self:UpdateBlinker(true)
		elseif attributeName == "BackgroundColor3" then
			self.CanvasGroup.BackgroundColor3 = value
		elseif attributeName == "BackgroundTransparency" then
			self.CanvasGroup.BackgroundTransparency = value
		elseif attributeName == "BlinkerColor" or attributeName == "BlinkerColor3" then
			self.Blinker.BackgroundColor3 = value
		elseif attributeName == "PlaceholderColor3" then
			self.PlaceholderLabel.TextColor3 = value
		elseif attributeName == "PlaceholderText" then
			self.PlaceholderLabel.Text = value
		end
	end))

	local proxyObj = setmetatable({}, {
		__index = function(_, key)
			local av = canvasGroup:GetAttribute(key)
			if av ~= nil then return av end
			if type(self[key]) == "function" then
				return function(_, ...) return self[key](self, ...) end
			end
			return self[key]
		end,
		__newindex = function(_, key, value)
			local allowed = {
				Text = true, MultiLine = true, Wrapped = true, Minimap = true,
				SmoothBlinker = true, SmoothScroll = true, TextSize = true, TextColor3 = true,
				BlinkerColor = true, BlinkerColor3 = true, HighlightColor = true, Font = true,
				PlaceholderText = true, PlaceholderColor3 = true, AutoHeight = true,
				MaxLength = true, PasswordMode = true, ReadOnly = true, HideScrollbars = true,
				TabIndex = true, Lines = true, LineNumberColor3 = true,
				BackgroundColor3 = true, BackgroundTransparency = true,
				IndentGuideColor3 = true, IndentGuideTransparency = true, IndentGuideThickness = true,
				ScrollBarTrackColor3 = true, ScrollBarTrackTransparency = true,
				ScrollBarThumbColor3 = true, ScrollBarThumbTransparency = true,
				ScrollBarHoverColor3 = true, ScrollBarPressColor3 = true,
				ScrollBarImageColor3 = true, ScrollBarStrokeColor3 = true,
				ScrollBarStrokeTransparency = true,
			}
			if key == "Text" and type(value) == "string" then value = value:gsub("\t", "    ") end
			if allowed[key] then canvasGroup:SetAttribute(key, value)
			else rawset(self, key, value) end
		end,
	})

	for key, def in pairs(GlobalSettings) do
		if canvasGroup:GetAttribute(key) == nil then proxyObj[key] = def end
	end

	self.PlaceholderLabel.Text = proxyObj.PlaceholderText
	self.PlaceholderLabel.TextColor3 = proxyObj.PlaceholderColor3
	self.PlaceholderLabel.Font = proxyObj.Font
	self.PlaceholderLabel.TextSize = proxyObj.TextSize
	self:UpdateBlinker(true)

	return proxyObj
end

function LuaUEngine:SetScrollTarget(vec, instant)
	self.TargetScrollOffset = vec
	if instant or self.CanvasGroup:GetAttribute("SmoothScroll") == false then
		self.ScrollOffset = vec
		self:UpdateBlinker(false)
	end
end

function LuaUEngine:GetLineNumberMargin(ts, font)
	if not self.CanvasGroup:GetAttribute("Lines") then return 0 end
	local count = self.CachedLineMap and #self.CachedLineMap or 100
	local cw = Utils.getCharMetrics(ts, font)
	return math.max(40, (#(tostring(count)) * cw) + 28)
end

function LuaUEngine:ApplyThemeRules(rules)
	self.SyntaxRules = rules or DefaultSyntaxRules
	if type(rules) == "table" then
		local function setIf(rule, apply)
			if rules[rule] and rules[rule].color then apply(rules[rule].color) end
		end
		setIf("TextColor", function(c) self.CanvasGroup:SetAttribute("TextColor3", c) end)
		setIf("BackgroundColor", function(c)
			self.CanvasGroup.BackgroundColor3 = c
			self.LineNumbersContainer.BackgroundColor3 = Color3.new(math.min(1, c.R + 0.008), math.min(1, c.G + 0.008), math.min(1, c.B + 0.012))
			self.MinimapContainer.BackgroundColor3 = c
		end)
		setIf("SelectionBackgroundColor", function(c) self.CanvasGroup:SetAttribute("HighlightColor", c) end)
		setIf("ScriptRulerColor", function(c) self.CanvasGroup:SetAttribute("LineNumberColor3", c) end)
		setIf("CurrentLineHighlightColor", function(c) self.CurrentLineHighlight.BackgroundColor3 = c end)
		setIf("MenuItemBackground", function(c)
			self.AutocompleteUI.BackgroundColor3 = c
			self.AutocompleteHint.BackgroundColor3 = c
			self.AutocompleteBackgroundColor = c
		end)
		setIf("SelectedMenuItemBackground", function(c) self.AutocompleteSelectionColor = c end)
		setIf("MenuPrimaryTextColor", function(c) self.AutocompleteTextColor = c end)
		setIf("MenuSelectedTextColor", function(c) self.AutocompleteSelectedTextColor = c end)
		setIf("MenuSecondaryTextColor", function(c) self.AutocompleteHintText.TextColor3 = c end)
		local scrollBg = rules.ScriptEditorScrollbarBackground and rules.ScriptEditorScrollbarBackground.color
		local scrollHandle = rules.ScriptEditorScrollbarHandle and rules.ScriptEditorScrollbarHandle.color
		if scrollBg or scrollHandle then
			if self.VScrollBar then self.VScrollBar:SetColors(scrollBg, scrollHandle) end
			if self.HScrollBar then self.HScrollBar:SetColors(scrollBg, scrollHandle) end
		end
	end
	self.CachedText = nil
	self:UpdateBlinker(false)
end

function LuaUEngine:Format()
	local rawText = self.CanvasGroup:GetAttribute("Text") or ""
	if rawText == "" then return end
	local lines, start = {}, 1
	while true do
		local nl = rawText:find("\n", start, true)
		if not nl then lines[#lines + 1] = rawText:sub(start); break end
		lines[#lines + 1] = rawText:sub(start, nl - 1)
		start = nl + 1
	end
	if #lines > 1 and lines[#lines] == "" and rawText:sub(-1) == "\n" then table.remove(lines) end

	local result, indent = {}, 0
	for i = 1, #lines do
		local trimmed = lines[i]:match("^%s*(.-)%s*$") or ""
		if trimmed == "" then
			result[#result + 1] = ""
		else
			local leadingClose = 0
			local firstWord = trimmed:match("^([%w_]+)")
			if firstWord == "end" or firstWord == "until" or firstWord == "else" or firstWord == "elseif"
				or trimmed:sub(1, 1):match("[%]%)}]") then
				leadingClose = 1
			end
			result[#result + 1] = string.rep("    ", math.max(0, indent - leadingClose)) .. trimmed
			indent = math.max(0, indent + Utils.getBlockDelta(trimmed))
		end
	end
	local finalText = table.concat(result, "\n") .. (rawText:sub(-1) == "\n" and "\n" or "")
	self.CursorIndex = math.clamp(self.CursorIndex, 0, #finalText)
	self.SelectionStart = self.CursorIndex
	self.CanvasGroup:SetAttribute("Text", finalText)
	self:PushHistory("format")
	self:UpdateBlinker(true)
end

function LuaUEngine:GetPhysicalLines(text)
	local lines, idx, len = {}, 1, #text
	while idx <= len do
		local nl = text:find("\n", idx, true)
		local e = nl and (nl - 1) or len
		lines[#lines + 1] = { text = text:sub(idx, e), startIdx = idx, endIdx = e }
		idx = nl and (nl + 1) or (len + 1)
	end
	if text == "" or text:sub(-1) == "\n" then
		lines[#lines + 1] = { text = "", startIdx = len + 1, endIdx = len }
	end
	return lines
end

function LuaUEngine:GetSelectedPhysicalLineRange(text)
	local pLines = self:GetPhysicalLines(text)
	local minI = math.min(self.SelectionStart, self.CursorIndex)
	local maxI = math.max(self.SelectionStart, self.CursorIndex)
	local firstL, lastL = 1, #pLines
	for i = 1, #pLines do
		if minI >= (pLines[i].startIdx - 1) and minI <= pLines[i].endIdx then firstL = i; break end
	end
	for i = firstL, #pLines do
		if maxI >= (pLines[i].startIdx - 1) and maxI <= pLines[i].endIdx then lastL = i; break end
	end
	if maxI > minI and lastL > firstL and maxI == (pLines[lastL].startIdx - 1) then lastL = lastL - 1 end
	return pLines, firstL, lastL
end

function LuaUEngine:SelectLineRange(lineA, lineB)
	local pLines = self:GetPhysicalLines(self:GetDisplayText())
	local l1 = math.clamp(math.min(lineA, lineB), 1, #pLines)
	local l2 = math.clamp(math.max(lineA, lineB), 1, #pLines)
	if lineB >= lineA then
		self.SelectionStart = pLines[l1].startIdx - 1
		self.CursorIndex = pLines[l2].endIdx
	else
		self.SelectionStart = pLines[l2].endIdx
		self.CursorIndex = pLines[l1].startIdx - 1
	end
end

function LuaUEngine:SelectCurrentLine()
	local text = self:GetDisplayText()
	local pLines, l1 = self:GetSelectedPhysicalLineRange(text)
	self.SelectionStart = pLines[l1].startIdx - 1
	self.CursorIndex = math.min(#text, pLines[l1].endIdx + 1)
	self:UpdateBlinker(true)
end

function LuaUEngine:DeleteCurrentLine()
	if self.CanvasGroup:GetAttribute("ReadOnly") then return end
	local text = self.CanvasGroup:GetAttribute("Text") or ""
	local pLines, l1, l2 = self:GetSelectedPhysicalLineRange(text)
	local delStart, delEnd = pLines[l1].startIdx - 1, pLines[l2].endIdx
	if delEnd < #text then delEnd = delEnd + 1 elseif delStart > 0 then delStart = delStart - 1 end
	local newText = text:sub(1, delStart) .. text:sub(delEnd + 1)
	self.CursorIndex = math.clamp(delStart, 0, #newText)
	self.SelectionStart = self.CursorIndex
	self.CanvasGroup:SetAttribute("Text", newText)
	self:PushHistory("delete_line")
	self:UpdateBlinker(true)
end

function LuaUEngine:DuplicateLine()
	if self.CanvasGroup:GetAttribute("ReadOnly") then return end
	local text = self.CanvasGroup:GetAttribute("Text") or ""
	local pLines, l1, l2 = self:GetSelectedPhysicalLineRange(text)
	local blockEnd = pLines[l2].endIdx
	local ins = "\n" .. text:sub(pLines[l1].startIdx, blockEnd)
	local newText = text:sub(1, blockEnd) .. ins .. text:sub(blockEnd + 1)
	self.CursorIndex = self.CursorIndex + #ins
	self.SelectionStart = self.SelectionStart + #ins
	self.CanvasGroup:SetAttribute("Text", newText)
	self:PushHistory("duplicate")
	self:UpdateBlinker(true)
end

function LuaUEngine:MoveLines(dir)
	if self.CanvasGroup:GetAttribute("ReadOnly") then return end
	local text = self.CanvasGroup:GetAttribute("Text") or ""
	local pLines, l1, l2 = self:GetSelectedPhysicalLineRange(text)
	if (dir < 0 and l1 <= 1) or (dir > 0 and l2 >= #pLines) then return end
	local linesText = {}
	for i = 1, #pLines do linesText[i] = pLines[i].text end
	local deltaChars = 0
	if dir < 0 then
		local swapLine = table.remove(linesText, l1 - 1)
		table.insert(linesText, l2, swapLine)
		deltaChars = -(#swapLine + 1)
	else
		local swapLine = table.remove(linesText, l2 + 1)
		table.insert(linesText, l1, swapLine)
		deltaChars = #swapLine + 1
	end
	local newText = table.concat(linesText, "\n")
	self.CursorIndex = math.clamp(self.CursorIndex + deltaChars, 0, #newText)
	self.SelectionStart = math.clamp(self.SelectionStart + deltaChars, 0, #newText)
	self.CanvasGroup:SetAttribute("Text", newText)
	self:PushHistory("move_lines")
	self:UpdateBlinker(true)
end

function LuaUEngine:ToggleComment()
	if self.CanvasGroup:GetAttribute("ReadOnly") then return end
	local text = self.CanvasGroup:GetAttribute("Text") or ""
	local pLines, l1, l2 = self:GetSelectedPhysicalLineRange(text)
	local allCommented, minIndent = true, math.huge
	for i = l1, l2 do
		local lt = pLines[i].text
		if lt:match("%S") then
			minIndent = math.min(minIndent, #(lt:match("^([ ]*)") or ""))
			if not lt:match("^%s*%-%-") then allCommented = false end
		end
	end
	if minIndent == math.huge then minIndent = 0 end
	local linesText = {}
	for i = 1, #pLines do linesText[i] = pLines[i].text end
	local firstDelta, totalDelta = 0, 0
	for i = l1, l2 do
		local lt = linesText[i]
		if lt:match("%S") then
			local delta = 0
			if allCommented then
				local pre, post = lt:match("^(%s*)%-%-%s?(.*)$")
				if pre then
					local updated = pre .. post
					delta = #updated - #lt
					linesText[i] = updated
				end
			else
				linesText[i] = lt:sub(1, minIndent) .. "-- " .. lt:sub(minIndent + 1)
				delta = 3
			end
			if i == l1 then firstDelta = delta end
			totalDelta = totalDelta + delta
		end
	end
	local newText = table.concat(linesText, "\n")
	if self.SelectionStart == self.CursorIndex then
		self.CursorIndex = math.clamp(self.CursorIndex + firstDelta, 0, #newText)
		self.SelectionStart = self.CursorIndex
	elseif self.SelectionStart <= self.CursorIndex then
		self.SelectionStart = math.clamp(self.SelectionStart + firstDelta, 0, #newText)
		self.CursorIndex = math.clamp(self.CursorIndex + totalDelta, 0, #newText)
	else
		self.CursorIndex = math.clamp(self.CursorIndex + firstDelta, 0, #newText)
		self.SelectionStart = math.clamp(self.SelectionStart + totalDelta, 0, #newText)
	end
	self.CanvasGroup:SetAttribute("Text", newText)
	self:PushHistory("comment")
	self:UpdateBlinker(true)
end

function LuaUEngine:IndentSelection(isOutdent)
	local text = self.CanvasGroup:GetAttribute("Text") or ""
	local pLines, l1, l2 = self:GetSelectedPhysicalLineRange(text)
	local linesText = {}
	for i = 1, #pLines do linesText[i] = pLines[i].text end
	local firstDelta, totalDelta = 0, 0
	for i = l1, l2 do
		local lt, delta = linesText[i], 0
		if isOutdent then
			local sp = lt:match("^( +)")
			if sp then
				local rem = math.min(4, #sp)
				linesText[i] = lt:sub(rem + 1)
				delta = -rem
			end
		elseif lt ~= "" or l1 == l2 then
			linesText[i] = "    " .. lt
			delta = 4
		end
		if i == l1 then firstDelta = delta end
		totalDelta = totalDelta + delta
	end
	local newText = table.concat(linesText, "\n")
	if self.SelectionStart <= self.CursorIndex then
		self.SelectionStart = math.max(pLines[l1].startIdx - 1, self.SelectionStart + firstDelta)
		self.CursorIndex = math.clamp(self.CursorIndex + totalDelta, 0, #newText)
	else
		self.CursorIndex = math.max(pLines[l1].startIdx - 1, self.CursorIndex + firstDelta)
		self.SelectionStart = math.clamp(self.SelectionStart + totalDelta, 0, #newText)
	end
	self.CanvasGroup:SetAttribute("Text", newText)
	self:PushHistory("indent")
	self:UpdateBlinker(true)
end

function LuaUEngine:ScrollToMinimap(mouseY)
	if not self.MinimapContainer or not self.MinimapContainer.Visible then return end
	local relY = mouseY - self.MinimapContainer.AbsolutePosition.Y
	local miniV = self.MinimapContainer.AbsoluteSize.Y
	local ts = self.CanvasGroup:GetAttribute("TextSize") or 14
	local ratio = CONST.MINIMAP_DIV / ts
	local clickY = relY + (self.MinimapScrollY or 0)
	local sliderH = math.min(miniV, (self.CanvasGroup.AbsoluteSize.Y - 12) * ratio)
	local sMain = math.clamp((clickY - (sliderH / 2)) / ratio, 0, math.max(0, self.DocumentHeight - self.CanvasGroup.AbsoluteSize.Y))
	self:SetScrollTarget(Vector2.new(self.TargetScrollOffset.X, sMain), true)
end

function LuaUEngine:ToggleFindUI(expandReplace)
	if self.FindUI then self:CloseFindUI() else self:OpenFindUI(expandReplace) end
end

function LuaUEngine:OpenFindUI(expandReplace)
	if self.FindUI then
		if expandReplace then
			local r2 = self.FindUI:FindFirstChild("Row2_Replace")
			local r3 = self.FindUI:FindFirstChild("Row3_Options")
			local r1 = self.FindUI:FindFirstChild("Row1_Find")
			local tb = r1 and r1:FindFirstChild("ToggleExpandBtn")
			if r2 and not r2.Visible then
				r2.Visible = true
				if r3 then r3.Position = UDim2.new(0, 0, 0, 62) end
				local w = math.clamp(self.CanvasGroup.AbsoluteSize.X - 24, CONST.FIND_MIN_WIDTH, CONST.FIND_MAX_WIDTH)
				self.FindUI.Size = UDim2.new(0, w, 0, 96)
				if tb then
					for _, c in ipairs(tb:GetChildren()) do
						if c:IsA("ImageLabel") then c.Rotation = 180 end
					end
				end
			end
		end
		local r1 = self.FindUI:FindFirstChild("Row1_Find")
		local fb = r1 and r1:FindFirstChild("FindBox")
		if fb then fb:CaptureFocus() end
		return
	end

	local initW = math.clamp(self.CanvasGroup.AbsoluteSize.X - 24, CONST.FIND_MIN_WIDTH, CONST.FIND_MAX_WIDTH)
	local findUI = Instance.new("Frame")
	findUI.Name = "FindReplacePanel"
	findUI.AnchorPoint = Vector2.new(1, 0)
	findUI.Position = UDim2.new(1, -18, 0, 8)
	findUI.Size = UDim2.new(0, initW, 0, expandReplace and 96 or 66)
	findUI.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	findUI.BorderSizePixel = 0
	findUI.ZIndex = 110
	Instance.new("UICorner", findUI).CornerRadius = UDim.new(0, 6)
	local pStroke = Instance.new("UIStroke", findUI)
	pStroke.Color = Color3.fromRGB(44, 48, 62)
	local pad = Instance.new("UIPadding", findUI)
	pad.PaddingTop, pad.PaddingBottom, pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 6)

	local function makeRow(name, y, h, vis)
		local f = Instance.new("Frame", findUI)
		f.Name, f.Size, f.Position, f.BackgroundTransparency, f.ZIndex = name, UDim2.new(1, 0, 0, h), UDim2.new(0, 0, 0, y), 1, 111
		if vis ~= nil then f.Visible = vis end
		return f
	end

	local function makeInput(parent, name, ph)
		local box = Instance.new("TextBox", parent)
		box.Name, box.Size, box.Position = name, UDim2.new(1, -96, 1, 0), UDim2.new(0, 24, 0, 0)
		box.BackgroundColor3 = Color3.fromRGB(12, 13, 17)
		box.TextColor3 = Color3.fromRGB(214, 222, 236)
		box.PlaceholderColor3 = Color3.fromRGB(88, 96, 114)
		box.BorderSizePixel, box.TextSize, box.Font = 0, 13, Enum.Font.Code
		box.TextXAlignment, box.PlaceholderText, box.ClearTextOnFocus, box.ClipsDescendants, box.Text, box.ZIndex = Enum.TextXAlignment.Left, ph, false, true, "", 112
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)
		local st = Instance.new("UIStroke", box)
		st.Color = Color3.fromRGB(36, 40, 52)
		local pd = Instance.new("UIPadding", box)
		pd.PaddingLeft, pd.PaddingRight = UDim.new(0, 6), UDim.new(0, 6)
		return box, st
	end

	local function makeIconBtn(parent, name, x, y, w, h, img)
		local b = Instance.new("ImageButton", parent)
		b.Name, b.Size, b.Position, b.BackgroundTransparency, b.ZIndex = name, UDim2.new(0, w, 0, h), UDim2.new(1, x, 0, y), 1, 112
		b.Image, b.ImageColor3 = img or "", Color3.fromRGB(180, 190, 210)
		return b
	end

	local row1 = makeRow("Row1_Find", 0, 26)
	local toggleBtn = Instance.new("ImageButton", row1)
	toggleBtn.Name, toggleBtn.Size, toggleBtn.Position, toggleBtn.BackgroundTransparency, toggleBtn.ZIndex = "ToggleExpandBtn", UDim2.new(0, 20, 0, 22), UDim2.new(0, 0, 0, 2), 1, 112
	local function makeChev(yScale)
		local c = Instance.new("ImageLabel", toggleBtn)
		c.Size, c.Position, c.AnchorPoint = UDim2.new(0, 14, 0, 14), UDim2.new(0.5, 0, yScale, 0), Vector2.new(0.5, 0.5)
		c.Rotation, c.BackgroundTransparency, c.Image, c.ImageColor3, c.ZIndex = expandReplace and 180 or 0, 1, Icons.FindTopChevron, Color3.fromRGB(160, 170, 192), 113
		return c
	end
	local topChev, botChev = makeChev(0.35), makeChev(0.68)
	local findBox, fbStroke = makeInput(row1, "FindBox", "Find...")
	local prevBtn = makeIconBtn(row1, "FindPrevBtn", -66, 3, 20, 20, Icons.FindPrev)
	local nextBtn = makeIconBtn(row1, "FindNextBtn", -44, 3, 20, 20, Icons.FindNext)
	local closeBtn = makeIconBtn(row1, "CloseBtn", -20, 3, 20, 20, Icons.FindClose)

	local row2 = makeRow("Row2_Replace", 30, 26, expandReplace == true)
	local replaceBox, rbStroke = makeInput(row2, "ReplaceBox", "Replace...")
	local function makeTextBtn(name, x, w, txt)
		local b = Instance.new("TextButton", row2)
		b.Name, b.Size, b.Position = name, UDim2.new(0, w, 0, 22), UDim2.new(1, x, 0, 2)
		b.BackgroundColor3, b.BorderSizePixel, b.Font, b.TextSize = Color3.fromRGB(28, 32, 42), 0, Enum.Font.Code, 11
		b.TextColor3, b.Text, b.AutoButtonColor, b.ZIndex = Color3.fromRGB(195, 205, 224), txt, false, 112
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
		return b
	end
	local replaceNext = makeTextBtn("ReplaceNextBtn", -66, 28, "Rep")
	local replaceAll = makeTextBtn("ReplaceAllBtn", -34, 32, "All")

	local row3 = makeRow("Row3_Options", expandReplace and 62 or 32, 22)
	local function makeOptBtn(name, x, img)
		local b = Instance.new("ImageButton", row3)
		b.Name, b.Size, b.Position = name, UDim2.new(0, 22, 0, 22), UDim2.new(0, x, 0, 0)
		b.BackgroundColor3, b.BackgroundTransparency, b.Image, b.ZIndex = Color3.fromRGB(34, 58, 96), 1, img, 112
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
		return b
	end
	local matchCase = makeOptBtn("MatchCaseBtn", 24, Icons.FindMatchCase)
	local matchWord = makeOptBtn("MatchWholeWordBtn", 48, Icons.FindWholeWord)
	local useRegex = makeOptBtn("UseRegexBtn", 72, Icons.FindRegex)

	local showLbl = Instance.new("TextLabel", row3)
	showLbl.Name, showLbl.Size, showLbl.Position = "Show", UDim2.new(1, -100, 1, 0), UDim2.new(0, 98, 0, 0)
	showLbl.BackgroundTransparency, showLbl.TextColor3, showLbl.TextSize = 1, Color3.fromRGB(140, 150, 172), 12
	showLbl.Font, showLbl.TextXAlignment, showLbl.Text, showLbl.ZIndex = Enum.Font.Code, Enum.TextXAlignment.Right, "", 112

	self.FindUI = findUI
	findUI.Parent = self.CanvasGroup
	self.FindMatches = {}
	self.CurrentMatchIndex = 0
	local findOptions = { MatchCase = false, WholeWord = false, Regex = false }
	local expanded = expandReplace == true

	local function addHover(btn, isSolid)
		if isSolid then
			btn.MouseEnter:Connect(function() btn.BackgroundColor3 = Color3.fromRGB(44, 52, 70) end)
			btn.MouseLeave:Connect(function() btn.BackgroundColor3 = Color3.fromRGB(28, 32, 42) end)
			return
		end
		local hov = Instance.new("Frame", btn)
		hov.Size, hov.BackgroundColor3, hov.BackgroundTransparency, hov.BorderSizePixel, hov.ZIndex = UDim2.new(1, 0, 1, 0), Color3.fromRGB(58, 66, 86), 1, 0, 111
		Instance.new("UICorner", hov).CornerRadius = UDim.new(0, 4)
		btn.MouseEnter:Connect(function() hov.BackgroundTransparency = 0.55 end)
		btn.MouseLeave:Connect(function() hov.BackgroundTransparency = 1 end)
	end

	local function updateMatches(query, avoidJump)
		self.FindMatches = {}
		if not query or query == "" then
			showLbl.Text = ""
			self.CurrentMatchIndex = 0
			if avoidJump then self:UpdateBlinker(false)
			else self.SelectionStart = self.CursorIndex; self:UpdateBlinker(true) end
			return
		end
		local editorText = self.CanvasGroup:GetAttribute("Text") or ""
		local target = findOptions.MatchCase and editorText or editorText:lower()
		local pattern = findOptions.Regex and query or query:gsub("([%%%.%+%-%*%?%[%]%^%$%(%)])", "%%%1")
		if not findOptions.MatchCase then pattern = pattern:lower() end
		if findOptions.WholeWord then pattern = "%f[%w_]" .. pattern .. "%f[^%w_]" end
		local searchStart = 1
		while searchStart <= #target + 1 do
			local ok, s, e = pcall(function() return target:find(pattern, searchStart, false) end)
			if not ok or not s then break end
			if e < s then searchStart = s + 1
			else self.FindMatches[#self.FindMatches + 1] = { s = s - 1, e = e }; searchStart = e + 1 end
			if #self.FindMatches >= 10000 then break end
		end
		local count = #self.FindMatches
		if count == 0 then
			self.CurrentMatchIndex = 0
			showLbl.Text = "No results"
			showLbl.TextColor3 = Color3.fromRGB(224, 108, 117)
			if avoidJump then self:UpdateBlinker(false)
			else self.SelectionStart = self.CursorIndex; self:UpdateBlinker(true) end
			return
		end
		showLbl.TextColor3 = Color3.fromRGB(140, 150, 172)
		if not avoidJump then
			local picked = 1
			for i = 1, count do
				if self.FindMatches[i].s >= self.CursorIndex then picked = i; break end
			end
			self.CurrentMatchIndex = picked
			showLbl.Text = picked .. " / " .. count
			self.SelectionStart = self.FindMatches[picked].s
			self.CursorIndex = self.FindMatches[picked].e
			self:UpdateBlinker(true)
		else
			self.CurrentMatchIndex = math.clamp(self.CurrentMatchIndex, 1, count)
			showLbl.Text = self.CurrentMatchIndex .. " / " .. count
			self:UpdateBlinker(false)
		end
	end

	local function jumpTo(idx)
		local count = #self.FindMatches
		if count == 0 then return end
		if idx < 1 then idx = count elseif idx > count then idx = 1 end
		self.CurrentMatchIndex = idx
		showLbl.Text = idx .. " / " .. count
		self.SelectionStart = self.FindMatches[idx].s
		self.CursorIndex = self.FindMatches[idx].e
		self:UpdateBlinker(true)
	end

	addHover(closeBtn); closeBtn.MouseButton1Click:Connect(function() self:CloseFindUI(); self:Focus() end)
	addHover(prevBtn); prevBtn.MouseButton1Click:Connect(function() jumpTo(self.CurrentMatchIndex - 1) end)
	addHover(nextBtn); nextBtn.MouseButton1Click:Connect(function() jumpTo(self.CurrentMatchIndex + 1) end)
	addHover(toggleBtn); toggleBtn.MouseButton1Click:Connect(function()
		expanded = not expanded
		topChev.Rotation, botChev.Rotation = expanded and 180 or 0, expanded and 180 or 0
		row2.Visible = expanded
		local w = math.clamp(self.CanvasGroup.AbsoluteSize.X - 24, CONST.FIND_MIN_WIDTH, CONST.FIND_MAX_WIDTH)
		row3.Position = UDim2.new(0, 0, 0, expanded and 62 or 32)
		findUI.Size = UDim2.new(0, w, 0, expanded and 96 or 66)
	end)

	findBox.Focused:Connect(function() fbStroke.Color = Color3.fromRGB(82, 139, 255); self:Unfocus() end)
	findBox.FocusLost:Connect(function(enter)
		fbStroke.Color = Color3.fromRGB(36, 40, 52)
		if enter then
			local shiftDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
			jumpTo(self.CurrentMatchIndex + (shiftDown and -1 or 1))
			task.defer(function()
				if findBox and self.FindUI then findBox:CaptureFocus(); findBox.CursorPosition = #findBox.Text + 1 end
			end)
		end
	end)
	findBox:GetPropertyChangedSignal("Text"):Connect(function()
		local clean = findBox.Text:gsub("[\n\r]", "")
		if findBox.Text ~= clean then findBox.Text = clean; return end
		updateMatches(clean, false)
	end)

	if self.SelectionStart ~= self.CursorIndex then
		local s, e = math.min(self.SelectionStart, self.CursorIndex), math.max(self.SelectionStart, self.CursorIndex)
		local selected = (self.CanvasGroup:GetAttribute("Text") or ""):sub(s + 1, e)
		if selected ~= "" and not selected:find("\n", 1, true) then findBox.Text = selected end
	end

	if self.FindTextConn then self.FindTextConn:Disconnect() end
	self.FindTextConn = self.CanvasGroup:GetAttributeChangedSignal("Text"):Connect(function()
		if findBox and findBox.Parent then updateMatches(findBox.Text, true) end
	end)

	addHover(replaceNext, true)
	replaceNext.MouseButton1Click:Connect(function()
		if self.CanvasGroup:GetAttribute("ReadOnly") or #self.FindMatches == 0 then return end
		local m = self.FindMatches[math.clamp(self.CurrentMatchIndex, 1, #self.FindMatches)]
		local editorText = self.CanvasGroup:GetAttribute("Text") or ""
		local rep = replaceBox.Text
		self.CursorIndex = m.s + #rep
		self.SelectionStart = self.CursorIndex
		self.CanvasGroup:SetAttribute("Text", editorText:sub(1, m.s) .. rep .. editorText:sub(m.e + 1))
		self:PushHistory("replace")
		updateMatches(findBox.Text, false)
	end)

	addHover(replaceAll, true)
	replaceAll.MouseButton1Click:Connect(function()
		if self.CanvasGroup:GetAttribute("ReadOnly") or #self.FindMatches == 0 then return end
		local editorText = self.CanvasGroup:GetAttribute("Text") or ""
		local rep, parts, lastEnd = replaceBox.Text, {}, 0
		for i = 1, #self.FindMatches do
			local m = self.FindMatches[i]
			parts[#parts + 1] = editorText:sub(lastEnd + 1, m.s)
			parts[#parts + 1] = rep
			lastEnd = m.e
		end
		parts[#parts + 1] = editorText:sub(lastEnd + 1)
		local newText = table.concat(parts)
		self.CursorIndex = math.clamp(self.CursorIndex, 0, #newText)
		self.SelectionStart = self.CursorIndex
		self.CanvasGroup:SetAttribute("Text", newText)
		self:PushHistory("replace_all")
		updateMatches(findBox.Text, false)
	end)

	replaceBox.Focused:Connect(function() rbStroke.Color = Color3.fromRGB(82, 139, 255); self:Unfocus() end)
	replaceBox.FocusLost:Connect(function() rbStroke.Color = Color3.fromRGB(36, 40, 52) end)
	replaceBox:GetPropertyChangedSignal("Text"):Connect(function()
		local clean = replaceBox.Text:gsub("[\n\r]", "")
		if replaceBox.Text ~= clean then replaceBox.Text = clean end
	end)

	local function hookOpt(btn, key)
		addHover(btn)
		local function sync()
			local st = findOptions[key]
			btn.ImageColor3 = st and Color3.fromRGB(235, 242, 255) or Color3.fromRGB(130, 140, 160)
			btn.BackgroundTransparency = st and 0.25 or 1
		end
		sync()
		btn.MouseButton1Click:Connect(function()
			findOptions[key] = not findOptions[key]
			sync()
			updateMatches(findBox.Text, false)
		end)
	end
	hookOpt(matchCase, "MatchCase")
	hookOpt(matchWord, "WholeWord")
	hookOpt(useRegex, "Regex")

	self.FindEscConn = UserInputService.InputBegan:Connect(function(inp)
		if self.Destroyed or not self.FindUI then return end
		if inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode == Enum.KeyCode.Escape then
			if findBox:IsFocused() or replaceBox:IsFocused() then self:CloseFindUI(); self:Focus() end
		end
	end)
	self.FindResizeConn = self.CanvasGroup:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if not self.FindUI then return end
		local w = math.clamp(self.CanvasGroup.AbsoluteSize.X - 24, CONST.FIND_MIN_WIDTH, CONST.FIND_MAX_WIDTH)
		self.FindUI.Size = UDim2.new(0, w, 0, self.FindUI.Size.Y.Offset)
	end)
	task.defer(function()
		if findBox and findBox.Parent then findBox:CaptureFocus(); findBox.CursorPosition = #findBox.Text + 1 end
	end)
end

function LuaUEngine:CloseFindUI()
	if not self.FindUI then return end
	local menu = self.FindUI
	self.FindUI = nil
	menu:Destroy()
	if self.FindTextConn then self.FindTextConn:Disconnect(); self.FindTextConn = nil end
	if self.FindResizeConn then self.FindResizeConn:Disconnect(); self.FindResizeConn = nil end
	if self.FindEscConn then self.FindEscConn:Disconnect(); self.FindEscConn = nil end
	self.FindMatches = {}
	self.CurrentMatchIndex = 0
	self.SelectionStart = self.CursorIndex
	self:UpdateBlinker(true)
end

function LuaUEngine:Import(module)
	if typeof(module) == "string" then
		local sm = self.CanvasGroup:FindFirstChild(module)
		if sm and sm:IsA("ModuleScript") then
			local rules = require(sm)
			self:ApplyThemeRules(type(rules) == "function" and rules() or rules)
		end
	elseif typeof(module) == "Instance" and module:IsA("ModuleScript") then
		local rules = require(module)
		self:ApplyThemeRules(type(rules) == "function" and rules() or rules)
	elseif type(module) == "table" then
		self:ApplyThemeRules(module)
	end
end

function LuaUEngine:ImportTheme(url)
	task.spawn(function()
		pcall(function()
			local loadFunc = loadstring or (getfenv and getfenv().loadstring)
			local source
			if getgenv and getgenv().game and getgenv().game.HttpGet then source = getgenv().game:HttpGet(url)
			elseif game and game.HttpGet then source = game:HttpGet(url)
			else source = HttpService:GetAsync(url) end
			if loadFunc then
				local fn = loadFunc(source)
				if fn then
					local r = fn()
					self:ApplyThemeRules(type(r) == "function" and r() or r)
				end
			end
		end)
	end)
end

function LuaUEngine:GetSyntaxStateAt(text, targetIdx, startIdx, startStateStr)
	local i = startIdx or 1
	local state = startStateStr
	while i < targetIdx do
		if state and state ~= "none" then
			local sType, sClose = state:match("^(.-)_(.-)$")
			if not sType then sType, sClose = "comment", "\n" end
			if state == "comment_\\n" then
				local nl = text:find("\n", i, true)
				if nl and nl < targetIdx then i = nl + 1; state = "none" else break end
			elseif sType == "string" and (sClose == '"' or sClose == "'" or sClose == "`") then
				local endIdx, s = nil, i
				while s < targetIdx do
					local nq = text:find(sClose, s, true)
					if not nq then break end
					local bs, bi = 0, nq - 1
					while bi >= 1 and text:sub(bi, bi) == "\\" do bs = bs + 1; bi = bi - 1 end
					if (bs % 2) == 0 then endIdx = nq; break else s = nq + 1 end
				end
				if endIdx and endIdx < targetIdx then i = endIdx + 1; state = "none" else break end
			else
				local e = text:find(sClose, i, true)
				if e and (e + #sClose) <= targetIdx then i = e + #sClose; state = "none" else break end
			end
		else
			local nc = text:find('[\"\'`%[%-]', i)
			if not nc or nc >= targetIdx then break end
			i = nc
			local c = text:sub(i, i)
			if c == '"' or c == "'" or c == "`" then
				state = "string_" .. c; i = i + 1
			elseif c == "[" and text:sub(i, i + 20):match("^%[=*%[") then
				local m = text:sub(i, i + 20):match("^%[=*%[")
				state = "string_]" .. string.rep("=", #m - 2) .. "]"; i = i + #m
			elseif c == "-" and text:sub(i + 1, i + 1) == "-" then
				local m = text:sub(i + 2, i + 22):match("^%[=*%[")
				if m then state = "comment_]" .. string.rep("=", #m - 2) .. "]"; i = i + 2 + #m
				else state = "comment_\\n"; i = i + 2 end
			else
				i = i + 1
			end
		end
	end
	return state
end

function LuaUEngine:ApplySyntaxCached(lineData, lineText, startState)
	local key = startState or "none"
	if lineData.richText and lineData.syntaxStateStr == key and lineData.cachedLineText == lineText then
		return lineData.richText
	end
	local rich = self:ApplySyntax(lineText, startState)
	lineData.richText = rich
	lineData.syntaxStateStr = key
	lineData.cachedLineText = lineText
	return rich
end

function LuaUEngine:ApplySyntax(lineText, startStateStr)
	if lineText == "" then return "" end
	if #lineText > CONST.MAX_LINE_CHARS then return Utils.escapeRichText(lineText) end
	local rules = type(self.SyntaxRules) == "table" and self.SyntaxRules or DefaultSyntaxRules
	local function hexOf(rule, fallback)
		local r = rules[rule]
		return (r and r.color) and Utils.colorToHex(r.color) or fallback
	end
	local commentHex = hexOf("comment_single", "#636E7B")
	local stringHex = hexOf("string_literal", "#8DDB8C")
	local numberHex = hexOf("num_integer", hexOf("number", "#F69D50"))
	local opHex = hexOf("op_add", "#8B949E")
	local defaultHex = hexOf("TextColor", "#CDD9E5")
	local keywordHex = hexOf("keyword", "#F47067")
	local literalHex = hexOf("literal", keywordHex)
	local builtinHex = hexOf("builtin", "#79C0FF")
	local classHex = hexOf("class", "#56D4DD")
	local funcHex = hexOf("function_name", "#D2A8FF")
	local propHex = hexOf("property", "#A5D6FF")
	local selfHex = hexOf("self", "#FFA657")

	local results, len, i, state = {}, #lineText, 1, startStateStr
	if state and state ~= "none" then
		local sType, sClose = state:match("^(.-)_(.-)$")
		if not sType then sType, sClose = "comment", "\n" end
		if sClose == "\\n" then
			return '<font color="' .. commentHex .. '">' .. Utils.escapeRichText(lineText) .. "</font>"
		end
		local closeHex = (sType == "comment") and commentHex or stringHex
		local endIdx
		if sType == "string" and (sClose == '"' or sClose == "'" or sClose == "`") then
			local s = i
			while s <= len do
				local nq = lineText:find(sClose, s, true)
				if not nq then break end
				local bs, bi = 0, nq - 1
				while bi >= 1 and lineText:sub(bi, bi) == "\\" do bs = bs + 1; bi = bi - 1 end
				if (bs % 2) == 0 then endIdx = nq; break else s = nq + 1 end
			end
		else
			endIdx = lineText:find(sClose, i, true)
		end
		if endIdx then
			results[#results + 1] = '<font color="' .. closeHex .. '">' .. Utils.escapeRichText(lineText:sub(i, (endIdx + #sClose) - 1)) .. "</font>"
			i = endIdx + #sClose
		else
			return '<font color="' .. closeHex .. '">' .. Utils.escapeRichText(lineText:sub(i)) .. "</font>"
		end
	end

	local prevMember = false
	while i <= len do
		local c = lineText:sub(i, i)
		if c:match("[%a_]") then
			local s = i
			while i <= len and lineText:sub(i, i):match("[%w_]") do i = i + 1 end
			local word = lineText:sub(s, i - 1)
			local j = i
			while j <= len and lineText:sub(j, j):match("%s") do j = j + 1 end
			local nextCh = j <= len and lineText:sub(j, j) or ""
			local isCall = nextCh == "(" or nextCh == "{" or nextCh == '"' or nextCh == "'"
			local rule, hex = rules[word], defaultHex
			if prevMember then
				hex = isCall and funcHex or propHex
			elseif rule and rule.color then
				hex = Utils.colorToHex(rule.color)
			elseif word == "self" then hex = selfHex
			elseif KeywordSet[word] then hex = keywordHex
			elseif LiteralSet[word] then hex = literalHex
			elseif ClassSet[word] then hex = classHex
			elseif BuiltinSet[word] then hex = builtinHex
			elseif isCall then hex = funcHex end
			prevMember = false
			results[#results + 1] = '<font color="' .. hex .. '">' .. Utils.escapeRichText(word) .. "</font>"
		elseif c:match("%d") or (c == "." and lineText:sub(i + 1, i + 1):match("%d")) then
			prevMember = false
			local s = i
			if c == "0" and (lineText:sub(i + 1, i + 1) == "x" or lineText:sub(i + 1, i + 1) == "X") then
				i = i + 2
				while i <= len and lineText:sub(i, i):match("[%da-fA-F_]") do i = i + 1 end
			elseif c == "0" and (lineText:sub(i + 1, i + 1) == "b" or lineText:sub(i + 1, i + 1) == "B") then
				i = i + 2
				while i <= len and lineText:sub(i, i):match("[01_]") do i = i + 1 end
			else
				while i <= len and lineText:sub(i, i):match("[%d%._]") do
					if lineText:sub(i, i + 1) == ".." then break end
					i = i + 1
				end
				if i <= len and (lineText:sub(i, i) == "e" or lineText:sub(i, i) == "E") then
					i = i + 1
					if i <= len and (lineText:sub(i, i) == "+" or lineText:sub(i, i) == "-") then i = i + 1 end
					while i <= len and lineText:sub(i, i):match("[%d_]") do i = i + 1 end
				end
			end
			results[#results + 1] = '<font color="' .. numberHex .. '">' .. Utils.escapeRichText(lineText:sub(s, i - 1)) .. "</font>"
		elseif c == '"' or c == "'" or c == "`" then
			prevMember = false
			local s, q = i, c
			i = i + 1
			while i <= len do
				local nq = lineText:find(q, i, true)
				if not nq then i = len + 1; break end
				local bs, bi = 0, nq - 1
				while bi >= (s + 1) and lineText:sub(bi, bi) == "\\" do bs = bs + 1; bi = bi - 1 end
				if (bs % 2) == 0 then i = nq + 1; break end
				i = nq + 1
			end
			results[#results + 1] = '<font color="' .. stringHex .. '">' .. Utils.escapeRichText(lineText:sub(s, i - 1)) .. "</font>"
		elseif c == "[" and lineText:sub(i, i + 20):match("^%[=*%[") then
			prevMember = false
			local s, m = i, lineText:sub(i, i + 20):match("^%[=*%[")
			local closeStr = "]" .. string.rep("=", #m - 2) .. "]"
			local e = lineText:find(closeStr, i + #m, true)
			i = e and (e + #closeStr) or (len + 1)
			results[#results + 1] = '<font color="' .. stringHex .. '">' .. Utils.escapeRichText(lineText:sub(s, i - 1)) .. "</font>"
		elseif c == "-" and lineText:sub(i + 1, i + 1) == "-" then
			prevMember = false
			local s, m = i, lineText:sub(i + 2, i + 22):match("^%[=*%[")
			if m then
				local closeStr = "]" .. string.rep("=", #m - 2) .. "]"
				local e = lineText:find(closeStr, i + 2 + #m, true)
				i = e and (e + #closeStr) or (len + 1)
			else
				i = len + 1
			end
			results[#results + 1] = '<font color="' .. commentHex .. '">' .. Utils.escapeRichText(lineText:sub(s, i - 1)) .. "</font>"
		elseif c:match("[%p]") then
			local op3, op2, step, opStr, rule = lineText:sub(i, i + 2), lineText:sub(i, i + 1), 1, c, nil
			if op3 == "..." or op3 == "..=" then step, opStr, rule = 3, op3, "op_concat"
			elseif KeyMaps.Operators[op2] then step, opStr, rule = 2, op2, KeyMaps.Operators[op2]
			else rule = KeyMaps.Operators[c] end
			prevMember = (opStr == "." or opStr == ":")
			local hex = (rule and rules[rule] and rules[rule].color) and Utils.colorToHex(rules[rule].color) or opHex
			results[#results + 1] = '<font color="' .. hex .. '">' .. Utils.escapeRichText(opStr) .. "</font>"
			i = i + step
		else
			if not c:match("%s") then prevMember = false end
			local s = i
			while i <= len and lineText:sub(i, i):match("%s") do i = i + 1 end
			if i == s then i = i + 1 end
			results[#results + 1] = Utils.escapeRichText(lineText:sub(s, i - 1))
		end
	end
	return table.concat(results)
end

function LuaUEngine:GetDisplayText()
	local raw = self.CanvasGroup:GetAttribute("Text") or ""
	if self.CanvasGroup:GetAttribute("PasswordMode") then
		return string.rep(".", utf8.len(raw) or #raw)
	end
	return raw
end

function LuaUEngine:PushHistory(actionType)
	local cur = self.CanvasGroup:GetAttribute("Text") or ""
	if self.History[self.HistoryIdx].text == cur then return end
	while #self.History > self.HistoryIdx do table.remove(self.History) end
	local now = tick()
	if actionType == "type" and self.LastHistoryType == "type"
		and (now - self.LastHistoryTime) < CONST.HISTORY_COALESCE_S and self.HistoryIdx > 1 then
		self.History[self.HistoryIdx] = { text = cur, cursor = self.CursorIndex, sel = self.SelectionStart }
	else
		self.History[#self.History + 1] = { text = cur, cursor = self.CursorIndex, sel = self.SelectionStart }
		if #self.History > CONST.MAX_HISTORY then table.remove(self.History, 1) end
		self.HistoryIdx = #self.History
	end
	self.LastHistoryTime = now
	self.LastHistoryType = actionType or ""
end

function LuaUEngine:Undo()
	if self.HistoryIdx > 1 then
		self.HistoryIdx = self.HistoryIdx - 1
		local s = self.History[self.HistoryIdx]
		self.LastHistoryType = ""
		self.CanvasGroup:SetAttribute("Text", s.text)
		self.CursorIndex = math.clamp(s.cursor, 0, #s.text)
		self.SelectionStart = math.clamp(s.sel, 0, #s.text)
		self:UpdateBlinker(true)
	end
end

function LuaUEngine:Redo()
	if self.HistoryIdx < #self.History then
		self.HistoryIdx = self.HistoryIdx + 1
		local s = self.History[self.HistoryIdx]
		self.LastHistoryType = ""
		self.CanvasGroup:SetAttribute("Text", s.text)
		self.CursorIndex = math.clamp(s.cursor, 0, #s.text)
		self.SelectionStart = math.clamp(s.sel, 0, #s.text)
		self:UpdateBlinker(true)
	end
end

function LuaUEngine:Copy()
	if self.SelectionStart ~= self.CursorIndex then
		local s, e = math.min(self.SelectionStart, self.CursorIndex), math.max(self.SelectionStart, self.CursorIndex)
		Baseline.Clipboard = (self.CanvasGroup:GetAttribute("Text") or ""):sub(s + 1, e)
		if setclipboard then setclipboard(Baseline.Clipboard) end
	end
end

function LuaUEngine:Cut()
	if not self.CanvasGroup:GetAttribute("ReadOnly") and self.SelectionStart ~= self.CursorIndex then
		self:Copy()
		self:DeleteSelection("cut")
	end
end

function LuaUEngine:PasteChunked(text)
	if self.CanvasGroup:GetAttribute("ReadOnly") or self.IsPasting then return end
	text = text:gsub("\r", ""):gsub("\t", "    ")
	local maxLen = self.CanvasGroup:GetAttribute("MaxLength")
	if maxLen and maxLen > 0 then
		local cur = self.CanvasGroup:GetAttribute("Text") or ""
		local minI, maxI = math.min(self.SelectionStart, self.CursorIndex), math.max(self.SelectionStart, self.CursorIndex)
		local remaining = maxLen - ((utf8.len(cur) or 0) - (utf8.len(cur:sub(minI + 1, maxI)) or 0))
		if remaining <= 0 then return end
		local endOff = utf8.offset(text, remaining + 1)
		if endOff then text = text:sub(1, endOff - 1) end
	end
	local function applyPaste()
		if self.Destroyed then self.IsPasting = false; return end
		if self.SelectionStart ~= self.CursorIndex then
			local s, e = math.min(self.SelectionStart, self.CursorIndex), math.max(self.SelectionStart, self.CursorIndex)
			local cur = self.CanvasGroup:GetAttribute("Text") or ""
			self.CursorIndex, self.SelectionStart = s, s
			self.CanvasGroup:SetAttribute("Text", cur:sub(1, s) .. cur:sub(e + 1))
		end
		local cur = self.CanvasGroup:GetAttribute("Text") or ""
		self.CursorIndex = self.CursorIndex + #text
		self.SelectionStart = self.CursorIndex
		self.CanvasGroup:SetAttribute("Text", cur:sub(1, self.CursorIndex - #text) .. text .. cur:sub((self.CursorIndex - #text) + 1))
		self:PushHistory("paste")
		self.IsPasting = false
		self:UpdateBlinker(true)
	end
	if #text <= CONST.SYNC_PASTE_LIMIT then applyPaste() else self.IsPasting = true; task.spawn(applyPaste) end
end

function LuaUEngine:Paste()
	if not self.CanvasGroup:GetAttribute("ReadOnly") and Baseline.Clipboard and Baseline.Clipboard ~= "" then
		self:PasteChunked(Baseline.Clipboard)
	end
end

function LuaUEngine:Focus()
	if not self.IsFocused then
		self.IsFocused = true
		self.Blinker.Visible = self.SelectionStart == self.CursorIndex
		self.BlinkTimer = 0
		table.clear(self.SuppressedKeys)
		local anyHeld = false
		for kc in pairs(KeyMaps.SinkSet) do
			if UserInputService:IsKeyDown(kc) then self.SuppressedKeys[kc] = true; anyHeld = true end
		end
		ContextActionService:BindAction(self.SinkActionName, function() return Enum.ContextActionResult.Sink end, false, unpack(KeyMaps.SinkKeys))
		self.AwaitingRelease = anyHeld
		if anyHeld then
			local pollToken = (self.ReleasePollToken or 0) + 1
			self.ReleasePollToken = pollToken
			task.spawn(function()
				while self.IsFocused and not self.Destroyed and self.ReleasePollToken == pollToken do
					local stillHeld = false
					for kc in pairs(KeyMaps.SinkSet) do
						if UserInputService:IsKeyDown(kc) then self.SuppressedKeys[kc] = true; stillHeld = true end
					end
					if not stillHeld then break end
					task.wait(CONST.RELEASE_POLL)
				end
				if self.IsFocused and not self.Destroyed and self.ReleasePollToken == pollToken then
					self.AwaitingRelease = false
					if self.PasteBox then self.PasteBox:CaptureFocus() end
				end
			end)
		else
			self.PasteBox:CaptureFocus()
		end
	elseif not self.AwaitingRelease then
		self.PasteBox:CaptureFocus()
	end
	self:UpdateBlinker(true)
end

function LuaUEngine:Unfocus()
	if not self.IsFocused then return end
	self.IsFocused = false
	self.AwaitingRelease = false
	self.ReleasePollToken = (self.ReleasePollToken or 0) + 1
	self.Blinker.Visible = false
	self.HeldKey = nil
	self.IsDragging = false
	self.IsDraggingGutter = false
	self.DraggingMinimap = false
	self.SelectionStart = self.CursorIndex
	self:HideAutocomplete()
	self:UpdateBlinker(false)
	ContextActionService:UnbindAction(self.SinkActionName)
	self.PasteBox:ReleaseFocus()
end

function LuaUEngine:HideAutocomplete()
	self.AutocompleteVisible = false
	self.AutocompleteUI.Visible = false
	self.AutocompleteHint.Visible = false
	self.GhostTextLabel.Visible = false
	self.AutocompleteMatches = {}
	self.AutocompleteIndex = 1
end

function LuaUEngine:RenderAutocomplete()
	self.AutocompleteVisible = true
	self.AutocompleteUI.Visible = true
	local ROW_H, rows, needed = CONST.AUTOC_ROW_H, self.AutocompleteRows, #self.AutocompleteMatches
	local curWord = Utils.getWordBeforeCursor(self.CanvasGroup:GetAttribute("Text") or "", self.CursorIndex)
	for i = 1, needed do
		local row = rows[i]
		if not row then
			row = {}
			local rf = Instance.new("Frame", self.AutocompleteScroll)
			rf.Name, rf.Size, rf.BackgroundColor3, rf.BackgroundTransparency, rf.BorderSizePixel, rf.ZIndex = "ACRow" .. i, UDim2.new(1, 0, 0, ROW_H), self.AutocompleteBackgroundColor, 1, 0, 101
			Instance.new("UICorner", rf).CornerRadius = UDim.new(0, 3)
			local btn = Instance.new("TextButton", rf)
			btn.Size, btn.BackgroundTransparency, btn.Text, btn.ZIndex = UDim2.new(1, 0, 1, 0), 1, "", 102
			local icon = Instance.new("ImageLabel", rf)
			icon.Size, icon.Position, icon.AnchorPoint, icon.BackgroundTransparency, icon.ZIndex = UDim2.new(0, 14, 0, 14), UDim2.new(0, 6, 0.5, 0), Vector2.new(0, 0.5), 1, 102
			local label = Instance.new("TextLabel", rf)
			label.Size, label.Position, label.BackgroundTransparency = UDim2.new(1, -28, 1, 0), UDim2.new(0, 26, 0, 0), 1
			label.Font, label.TextSize, label.RichText, label.TextXAlignment, label.ZIndex = Enum.Font.Code, 13, true, Enum.TextXAlignment.Left, 102
			row.Frame, row.Button, row.Icon, row.Label = rf, btn, icon, label
			rows[i] = row
			btn.MouseButton1Click:Connect(function()
				if not self.Destroyed then self.AutocompleteIndex = i; self:CommitAutocomplete() end
			end)
		end
		local m, sel = self.AutocompleteMatches[i], (i == self.AutocompleteIndex)
		row.Frame.BackgroundColor3 = sel and self.AutocompleteSelectionColor or self.AutocompleteBackgroundColor
		row.Frame.BackgroundTransparency = sel and 0 or 1
		row.Icon.Image = m.icon
		if curWord ~= "" and m.word:lower():sub(1, #curWord) == curWord:lower() then
			row.Label.Text = '<font color="#79C0FF">' .. Utils.escapeRichText(m.word:sub(1, #curWord)) .. "</font>" .. Utils.escapeRichText(m.word:sub(#curWord + 1))
		else
			row.Label.Text = Utils.escapeRichText(m.word)
		end
		row.Label.TextColor3 = sel and self.AutocompleteSelectedTextColor or self.AutocompleteTextColor
		row.Frame.Visible = true
		row.Frame.LayoutOrder = i
	end
	for i = needed + 1, #rows do rows[i].Frame.Visible = false end
	self.AutocompleteScroll.CanvasSize = UDim2.new(0, 0, 0, needed * ROW_H)
	local sp, selTop = self.AutocompleteScroll.CanvasPosition.Y, (self.AutocompleteIndex - 1) * ROW_H
	local selBot = selTop + ROW_H
	if selTop < sp then self.AutocompleteScroll.CanvasPosition = Vector2.new(0, selTop)
	elseif selBot > sp + self.AutocompleteScroll.AbsoluteWindowSize.Y then
		self.AutocompleteScroll.CanvasPosition = Vector2.new(0, selBot - self.AutocompleteScroll.AbsoluteWindowSize.Y)
	end
end

function LuaUEngine:CommitAutocomplete()
	if not self.AutocompleteVisible or #self.AutocompleteMatches == 0 then return false end
	local m = self.AutocompleteMatches[self.AutocompleteIndex]
	local text = self.CanvasGroup:GetAttribute("Text") or ""
	local word = Utils.getWordBeforeCursor(text, self.CursorIndex)
	local before = text:sub(1, self.CursorIndex - #word)
	self.CanvasGroup:SetAttribute("Text", before .. m.word .. text:sub(self.CursorIndex + 1))
	self.CursorIndex = #before + #m.word
	self.SelectionStart = self.CursorIndex
	self:PushHistory("autocomplete")
	self:HideAutocomplete()
	self:UpdateBlinker(true)
	return true
end

function LuaUEngine:UpdateAutocompleteUI(manual)
	if not self.IsFocused or self.SelectionStart ~= self.CursorIndex or self.CanvasGroup:GetAttribute("PasswordMode") then
		self:HideAutocomplete(); return
	end
	local text = self.CanvasGroup:GetAttribute("Text") or ""
	local word = Utils.getWordBeforeCursor(text, self.CursorIndex)
	if not manual and #word < 1 then self:HideAutocomplete(); return end

	local dynamic = {}
	local chunk = text:sub(math.max(1, self.CursorIndex - 8000), math.min(#text, self.CursorIndex + 4000))
	for name in chunk:gmatch("local%s+([%w_]+)") do dynamic[name] = "Variable" end
	for name in chunk:gmatch("function%s+([%w_%.%:]+)") do dynamic[name] = "Function" end
	for name in chunk:gmatch("([%w_]+)%s*=") do if not dynamic[name] then dynamic[name] = "Variable" end end

	local prefixMatches, subMatches, lower, added = {}, {}, word:lower(), {}
	local function add(w, t, icon)
		if added[w] or w == word then return end
		if lower == "" then prefixMatches[#prefixMatches + 1] = { word = w, type = t, icon = icon }; added[w] = true; return end
		local wl = w:lower()
		if wl:sub(1, #lower) == lower then prefixMatches[#prefixMatches + 1] = { word = w, type = t, icon = icon }; added[w] = true
		elseif #lower >= 2 and wl:find(lower, 1, true) then subMatches[#subMatches + 1] = { word = w, type = t, icon = icon }; added[w] = true end
	end
	for w, t in pairs(dynamic) do add(w, t, Icons.Variable) end
	for i = 1, #Utils.AutocompleteKeywords do
		local item = Utils.AutocompleteKeywords[i]
		add(item.word, item.type, item.icon)
	end
	local matches = {}
	for i = 1, math.min(#prefixMatches, CONST.AUTOC_MAX_ROWS) do matches[#matches + 1] = prefixMatches[i] end
	for i = 1, #subMatches do
		if #matches >= CONST.AUTOC_MAX_ROWS then break end
		matches[#matches + 1] = subMatches[i]
	end
	if #matches == 0 then self:HideAutocomplete(); return end
	self.AutocompleteMatches = matches
	self.AutocompleteIndex = math.clamp(self.AutocompleteIndex, 1, #matches)
	self:RenderAutocomplete()
	self:UpdateBlinker(false)
end

function LuaUEngine:ProcessKey(keyCode, isShiftDown, isCtrlDown)
	if self.AwaitingRelease or self.SuppressedKeys[keyCode] then return end
	if (self.CanvasGroup:GetAttribute("ReadOnly") or self.IsPasting)
		and keyCode ~= Enum.KeyCode.Left and keyCode ~= Enum.KeyCode.Right
		and keyCode ~= Enum.KeyCode.Up and keyCode ~= Enum.KeyCode.Down
		and keyCode ~= Enum.KeyCode.Home and keyCode ~= Enum.KeyCode.End
		and keyCode ~= Enum.KeyCode.PageUp and keyCode ~= Enum.KeyCode.PageDown then
		return
	end
	local dispText = self:GetDisplayText()

	if self.AutocompleteVisible then
		local text = self.CanvasGroup:GetAttribute("Text") or ""
		local word = Utils.getWordBeforeCursor(text, self.CursorIndex)
		local match = self.AutocompleteMatches[self.AutocompleteIndex]
		if keyCode == Enum.KeyCode.Down then
			self.AutocompleteIndex = math.min(self.AutocompleteIndex + 1, #self.AutocompleteMatches); self:RenderAutocomplete(); return
		elseif keyCode == Enum.KeyCode.Up then
			self.AutocompleteIndex = math.max(self.AutocompleteIndex - 1, 1); self:RenderAutocomplete(); return
		elseif keyCode == Enum.KeyCode.Right then
			if self.GhostTextLabel.Visible and self:CommitAutocomplete() then return end
		elseif keyCode == Enum.KeyCode.Tab then
			if self:CommitAutocomplete() then return end
		elseif keyCode == Enum.KeyCode.Return or keyCode == Enum.KeyCode.KeypadEnter then
			if match and match.word == word then self:HideAutocomplete(); return elseif self:CommitAutocomplete() then return end
		elseif keyCode == Enum.KeyCode.Escape then
			self:HideAutocomplete(); return
		end
	end

	if keyCode == Enum.KeyCode.Tab then
		if self.CanvasGroup:GetAttribute("MultiLine") then
			if self.SelectionStart ~= self.CursorIndex or isShiftDown then self:IndentSelection(isShiftDown)
			else self:AppendText("    "); self:UpdateBlinker(true) end
		else
			local myTab, nextInst, bestDist = self.CanvasGroup:GetAttribute("TabIndex") or 0, nil, math.huge
			for i = 1, #Baseline.Instances do
				local inst = Baseline.Instances[i]
				local t = inst.CanvasGroup:GetAttribute("TabIndex") or 0
				if isShiftDown and t < myTab and (myTab - t) < bestDist then bestDist = myTab - t; nextInst = inst
				elseif not isShiftDown and t > myTab and (t - myTab) < bestDist then bestDist = t - myTab; nextInst = inst end
			end
			if nextInst then self:Unfocus(); nextInst:Focus() end
		end
		return
	elseif keyCode == Enum.KeyCode.Backspace then
		if isCtrlDown then
			if self.SelectionStart ~= self.CursorIndex then self:DeleteSelection("delete")
			elseif self.CursorIndex > 0 then
				local target = Utils.getPrevWordBoundary(dispText, self.CursorIndex)
				local txt = self.CanvasGroup:GetAttribute("Text") or ""
				self.CanvasGroup:SetAttribute("Text", txt:sub(1, target) .. txt:sub(self.CursorIndex + 1))
				self.CursorIndex, self.SelectionStart = target, target
				self:PushHistory("delete")
			end
			self:UpdateBlinker(true); self:UpdateAutocompleteUI(false)
		else
			self:RemoveChar()
		end
	elseif keyCode == Enum.KeyCode.Delete then
		if isCtrlDown then
			if self.SelectionStart ~= self.CursorIndex then self:DeleteSelection("delete")
			elseif self.CursorIndex < #dispText then
				local target = Utils.getNextWordBoundary(dispText, self.CursorIndex)
				local txt = self.CanvasGroup:GetAttribute("Text") or ""
				self.CanvasGroup:SetAttribute("Text", txt:sub(1, self.CursorIndex) .. txt:sub(target + 1))
				self:PushHistory("delete")
			end
			self:UpdateBlinker(true); self:UpdateAutocompleteUI(false)
		else
			self:DeleteForward()
		end
	elseif keyCode == Enum.KeyCode.Return or keyCode == Enum.KeyCode.KeypadEnter then
		if self.CanvasGroup:GetAttribute("MultiLine") then
			self.LastTypedChar, self.LastTypedTick = "\n", tick()
			if self.SelectionStart ~= self.CursorIndex then self:DeleteSelection("newline") end
			local txt = self.CanvasGroup:GetAttribute("Text") or ""
			local before, after = txt:sub(1, self.CursorIndex), txt:sub(self.CursorIndex + 1)
			local lineBefore = before:match("[^\n]*$") or ""
			local indent = lineBefore:match("^([ \t]*)") or ""
			local prevWord = lineBefore:match("([%w_]+)%s*$")
			local needsEnd = prevWord == "then" or prevWord == "do" or prevWord == "repeat" or prevWord == "function"
			local alreadyHasEnd = after:match("^%s*end%f[%W]") ~= nil
			if not alreadyHasEnd and (needsEnd or lineBefore:match("function%s*.*%(.*%)%s*$") or lineBefore:match("^%s*do%s*$")) then
				local closer = prevWord == "repeat" and "until " or "end"
				self.CanvasGroup:SetAttribute("Text", before .. "\n" .. indent .. "    \n" .. indent .. closer .. after)
				self.CursorIndex = self.CursorIndex + 1 + #indent + 4
			elseif (lineBefore:match("%{%s*$") and after:sub(1, 1) == "}")
				or (lineBefore:match("%(%s*$") and after:sub(1, 1) == ")")
				or (lineBefore:match("%[%s*$") and after:sub(1, 1) == "]") then
				self.CanvasGroup:SetAttribute("Text", before .. "\n" .. indent .. "    \n" .. indent .. after)
				self.CursorIndex = self.CursorIndex + 1 + #indent + 4
			elseif lineBefore:match("%{%s*$") or lineBefore:match("%(%s*$") or lineBefore:match("%[%s*$") or needsEnd then
				local ins = "\n" .. indent .. "    "
				self.CanvasGroup:SetAttribute("Text", before .. ins .. after)
				self.CursorIndex = self.CursorIndex + #ins
			else
				local ins = "\n" .. indent
				self.CanvasGroup:SetAttribute("Text", before .. ins .. after)
				self.CursorIndex = self.CursorIndex + #ins
			end
			self.SelectionStart = self.CursorIndex
			self:PushHistory("newline"); self:UpdateBlinker(true); self:HideAutocomplete()
		end
	elseif keyCode == Enum.KeyCode.Left then
		if isCtrlDown then self.CursorIndex = Utils.getPrevWordBoundary(dispText, self.CursorIndex)
		elseif self.SelectionStart ~= self.CursorIndex and not isShiftDown then self.CursorIndex = math.min(self.SelectionStart, self.CursorIndex)
		else
			local off = utf8.offset(dispText, -1, self.CursorIndex + 1)
			if off then self.CursorIndex = off - 1 end
		end
		if not isShiftDown then self.SelectionStart = self.CursorIndex end
		self:HideAutocomplete(); self:UpdateBlinker(true)
	elseif keyCode == Enum.KeyCode.Right then
		if isCtrlDown then self.CursorIndex = Utils.getNextWordBoundary(dispText, self.CursorIndex)
		elseif self.SelectionStart ~= self.CursorIndex and not isShiftDown then self.CursorIndex = math.max(self.SelectionStart, self.CursorIndex)
		elseif self.CursorIndex < #dispText then
			local off = utf8.offset(dispText, 2, self.CursorIndex + 1)
			self.CursorIndex = off and (off - 1) or #dispText
		end
		if not isShiftDown then self.SelectionStart = self.CursorIndex end
		self:HideAutocomplete(); self:UpdateBlinker(true)
	elseif keyCode == Enum.KeyCode.Up or keyCode == Enum.KeyCode.Down then
		local font, ts = self.CanvasGroup:GetAttribute("Font"), self.CanvasGroup:GetAttribute("TextSize")
		local lm = self:GetLineMapCached(dispText, ts, font, self:GetLimit())
		local idx = 1
		for i = 1, #lm do
			if self.CursorIndex >= (lm[i].startIdx - 1) and self.CursorIndex <= lm[i].endIdx then idx = i; break end
		end
		if keyCode == Enum.KeyCode.Up then
			if idx > 1 then
				local cur = lm[idx]
				local sub = (cur.startIdx <= self.CursorIndex) and dispText:sub(cur.startIdx, math.min(self.CursorIndex, cur.renderEndIdx or cur.endIdx)) or ""
				local cw = Utils.getCharMetrics(ts, font)
				self.CursorIndex = self:GetClosestIndexInLine(lm[idx - 1], Utils.measureWidth(sub, ts, font, cw), dispText, ts, font)
			else
				self.CursorIndex = 0
			end
		else
			if idx < #lm then
				local cur = lm[idx]
				local sub = (cur.startIdx <= self.CursorIndex) and dispText:sub(cur.startIdx, math.min(self.CursorIndex, cur.renderEndIdx or cur.endIdx)) or ""
				local cw = Utils.getCharMetrics(ts, font)
				self.CursorIndex = self:GetClosestIndexInLine(lm[idx + 1], Utils.measureWidth(sub, ts, font, cw), dispText, ts, font)
			else
				self.CursorIndex = #dispText
			end
		end
		if not isShiftDown then self.SelectionStart = self.CursorIndex end
		self:HideAutocomplete(); self:UpdateBlinker(true)
	elseif keyCode == Enum.KeyCode.Home then
		if isCtrlDown then self.CursorIndex = 0
		else
			local lm = self:GetLineMapCached(dispText, self.CanvasGroup:GetAttribute("TextSize"), self.CanvasGroup:GetAttribute("Font"), self:GetLimit())
			for i = 1, #lm do
				if self.CursorIndex >= (lm[i].startIdx - 1) and self.CursorIndex <= lm[i].endIdx then
					local ls = lm[i].startIdx - 1
					local lineStr = dispText:sub(lm[i].startIdx, lm[i].renderEndIdx or lm[i].endIdx)
					local sp = #(lineStr:match("^([ \t]*)") or "")
					self.CursorIndex = (self.CursorIndex == ls + sp or sp == #lineStr) and ls or (ls + sp)
					break
				end
			end
		end
		if not isShiftDown then self.SelectionStart = self.CursorIndex end
		self:HideAutocomplete(); self:UpdateBlinker(true)
	elseif keyCode == Enum.KeyCode.End then
		if isCtrlDown then self.CursorIndex = #dispText
		else
			local lm = self:GetLineMapCached(dispText, self.CanvasGroup:GetAttribute("TextSize"), self.CanvasGroup:GetAttribute("Font"), self:GetLimit())
			for i = 1, #lm do
				if self.CursorIndex >= (lm[i].startIdx - 1) and self.CursorIndex <= lm[i].endIdx then
					self.CursorIndex = lm[i].renderEndIdx or lm[i].endIdx; break
				end
			end
		end
		if not isShiftDown then self.SelectionStart = self.CursorIndex end
		self:HideAutocomplete(); self:UpdateBlinker(true)
	elseif keyCode == Enum.KeyCode.PageUp or keyCode == Enum.KeyCode.PageDown then
		local lm = self:GetLineMapCached(dispText, self.CanvasGroup:GetAttribute("TextSize"), self.CanvasGroup:GetAttribute("Font"), self:GetLimit())
		local vis = math.max(1, math.floor(self.CanvasGroup.AbsoluteSize.Y / (lm[1] and lm[1].height or 16)))
		local idx = 1
		for i = 1, #lm do
			if self.CursorIndex >= (lm[i].startIdx - 1) and self.CursorIndex <= lm[i].endIdx then idx = i; break end
		end
		local tgt = (keyCode == Enum.KeyCode.PageUp) and math.max(1, idx - vis) or math.min(#lm, idx + vis)
		self.CursorIndex = lm[tgt].renderEndIdx or lm[tgt].endIdx
		if not isShiftDown then self.SelectionStart = self.CursorIndex end
		self:HideAutocomplete(); self:UpdateBlinker(true)
	else
		local mapped = Utils.getCharacter(keyCode, isShiftDown)
		if mapped ~= "" then
			self.LastTypedChar, self.LastTypedTick = mapped, tick()
			self:AppendText(mapped)
		end
	end
end

function LuaUEngine:DeleteSelection(actionType)
	if self.SelectionStart == self.CursorIndex then return false end
	local s, e = math.min(self.SelectionStart, self.CursorIndex), math.max(self.SelectionStart, self.CursorIndex)
	local txt = self.CanvasGroup:GetAttribute("Text") or ""
	self.CursorIndex, self.SelectionStart = s, s
	self.CanvasGroup:SetAttribute("Text", txt:sub(1, s) .. txt:sub(e + 1))
	self:PushHistory(actionType or "delete")
	return true
end

function LuaUEngine:DeleteForward()
	if self.SelectionStart ~= self.CursorIndex then
		self:DeleteSelection("delete"); self:UpdateAutocompleteUI(false); return
	end
	local txt = self.CanvasGroup:GetAttribute("Text") or ""
	if self.CursorIndex < #txt then
		local before, after = txt:sub(1, self.CursorIndex), txt:sub(self.CursorIndex + 1)
		local off = utf8.offset(after, 2)
		self.CanvasGroup:SetAttribute("Text", before .. (off and after:sub(off) or ""))
		self:PushHistory("delete")
	end
	self:UpdateAutocompleteUI(false)
end

function LuaUEngine:AppendText(character)
	if character == "\t" then character = "    " end
	local pairsMap = { ["("] = ")", ["{"] = "}", ["["] = "]" }
	local quoteMap = { ['"'] = '"', ["'"] = "'", ["`"] = "`" }
	local closeSet = { [")"] = true, ["}"] = true, ["]"] = true }

	if self.SelectionStart ~= self.CursorIndex and (pairsMap[character] or quoteMap[character]) then
		local closeChar = pairsMap[character] or quoteMap[character]
		local minI, maxI = math.min(self.SelectionStart, self.CursorIndex), math.max(self.SelectionStart, self.CursorIndex)
		local txt = self.CanvasGroup:GetAttribute("Text") or ""
		self.CanvasGroup:SetAttribute("Text", txt:sub(1, minI) .. character .. txt:sub(minI + 1, maxI) .. closeChar .. txt:sub(maxI + 1))
		self.SelectionStart, self.CursorIndex = minI + 1, maxI + 1
		self:PushHistory("wrap"); self:UpdateBlinker(true); self:HideAutocomplete()
		return
	end

	local maxLen = self.CanvasGroup:GetAttribute("MaxLength")
	if maxLen and maxLen > 0 then
		local cur = self.CanvasGroup:GetAttribute("Text") or ""
		local minI, maxI = math.min(self.SelectionStart, self.CursorIndex), math.max(self.SelectionStart, self.CursorIndex)
		local nextCount = (utf8.len(cur) or 0) - (utf8.len(cur:sub(minI + 1, maxI)) or 0) + (utf8.len(character) or 0)
		if nextCount > maxLen then return end
	end
	if self.SelectionStart ~= self.CursorIndex then self:DeleteSelection("type") end

	local txt = self.CanvasGroup:GetAttribute("Text") or ""
	local before, after = txt:sub(1, self.CursorIndex), txt:sub(self.CursorIndex + 1)
	local nextChar = after:sub(1, 1)

	if (quoteMap[character] or closeSet[character]) and nextChar == character then
		self.CursorIndex = self.CursorIndex + 1
		self.SelectionStart = self.CursorIndex
		self:UpdateBlinker(true); self:UpdateAutocompleteUI(false)
		return
	elseif (pairsMap[character] or quoteMap[character]) and (nextChar == "" or nextChar:match("[%s%)%]%}%,%;]")) then
		local closeChar = pairsMap[character] or quoteMap[character]
		self.CanvasGroup:SetAttribute("Text", before .. character .. closeChar .. after)
		self.CursorIndex = self.CursorIndex + 1
		self.SelectionStart = self.CursorIndex
		self:PushHistory("type"); self:UpdateBlinker(true); self:UpdateAutocompleteUI(false)
		return
	end

	self.CursorIndex = self.CursorIndex + #character
	self.SelectionStart = self.CursorIndex
	local result = before .. character .. after
	self.CanvasGroup:SetAttribute("Text", result)

	local line = result:sub(1, self.CursorIndex):match("[^\n]*$")
	if line and (line:match("^%s*end$") or line:match("^%s*until$") or line:match("^%s*else$")
		or line:match("^%s*elseif.*$") or line:match("^%s*%}$") or line:match("^%s*%]$") or line:match("^%s*%)$")) then
		local sp = line:match("^(%s+)")
		if sp and #sp >= 4 then
			local b = result:sub(1, self.CursorIndex - #line)
			self.CanvasGroup:SetAttribute("Text", b .. line:sub(5) .. result:sub(self.CursorIndex + 1))
			self.CursorIndex = self.CursorIndex - 4
			self.SelectionStart = self.CursorIndex
		end
	end
	self:PushHistory("type")
	self:UpdateAutocompleteUI(false)
end

function LuaUEngine:RemoveChar()
	if self.SelectionStart ~= self.CursorIndex then
		self:DeleteSelection("delete"); self:UpdateAutocompleteUI(false); return
	end
	local txt = self.CanvasGroup:GetAttribute("Text") or ""
	if self.CursorIndex > 0 then
		local before, after = txt:sub(1, self.CursorIndex), txt:sub(self.CursorIndex + 1)
		local prev, nxt = before:sub(-1), after:sub(1, 1)
		local pairsMap = { ["("] = ")", ["{"] = "}", ["["] = "]" }
		local quoteMap = { ['"'] = '"', ["'"] = "'", ["`"] = "`" }
		if pairsMap[prev] == nxt or (quoteMap[prev] and quoteMap[prev] == nxt) then after = after:sub(2) end
		local trailingSpaces = before:match("( +)$")
		local lineStartSp = before:match("[^\n]*$")
		if trailingSpaces and lineStartSp == trailingSpaces and (#trailingSpaces % 4 == 0) and #trailingSpaces >= 4 then
			before = before:sub(1, -5)
			self.CursorIndex = #before
			self.SelectionStart = self.CursorIndex
			self.CanvasGroup:SetAttribute("Text", before .. after)
			self:PushHistory("delete")
		else
			local off = utf8.offset(before, -1)
			if off then
				before = before:sub(1, off - 1)
				self.CursorIndex = #before
				self.SelectionStart = self.CursorIndex
				self.CanvasGroup:SetAttribute("Text", before .. after)
				self:PushHistory("delete")
			end
		end
	end
	self:UpdateAutocompleteUI(false)
end

function LuaUEngine:GetLimit()
	if not (self.CanvasGroup:GetAttribute("Wrapped") or false) then return Vector2.new(10000, 10000) end
	local font = self.CanvasGroup:GetAttribute("Font") or Enum.Font.Code
	local ts = self.CanvasGroup:GetAttribute("TextSize") or 14
	local lineNumMargin = self:GetLineNumberMargin(ts, font)
	local minimapMargin = (self.CanvasGroup:GetAttribute("Minimap") ~= false) and CONST.MINIMAP_WIDTH or 0
	local scrollbarW = (self.VScrollBar and self.VScrollBar.BarFrame.Visible) and CONST.SCROLLBAR_SIZE or 0
	return Vector2.new(math.max(40, (self.CanvasGroup.AbsoluteSize.X - 16) - lineNumMargin - minimapMargin - scrollbarW), 10000)
end

function LuaUEngine:GetLineMapCached(text, ts, font, limit)
	if self.CachedText == text and self.CachedTextSize == ts and self.CachedFont == font
		and self.CachedLimitX == limit.X and self.CachedLimitY == limit.Y then
		return self.CachedLineMap
	end
	self.CachedText, self.CachedTextSize, self.CachedFont, self.CachedLimitX, self.CachedLimitY = text, ts, font, limit.X, limit.Y
	self.CachedLineMap = self:GetLineMap(text, ts, font, limit)
	return self.CachedLineMap
end

function LuaUEngine:GetLineMap(text, ts, font, limit)
	local pLines, idx, len = {}, 1, #text
	while idx <= len do
		local nl = text:find("\n", idx, true)
		local e = nl and (nl - 1) or len
		pLines[#pLines + 1] = { text = text:sub(idx, e), startIdx = idx, endIdx = e }
		idx = nl and (nl + 1) or (len + 1)
	end
	if text:sub(-1) == "\n" then pLines[#pLines + 1] = { text = "", startIdx = len + 1, endIdx = len } end

	local stack, foldPairs = {}, {}
	for i = 1, #pLines do
		local delta = Utils.getBlockDelta(pLines[i].text)
		if delta > 0 then
			for _ = 1, delta do stack[#stack + 1] = i end
		elseif delta < 0 then
			for _ = 1, -delta do
				if #stack > 0 then
					local si = table.remove(stack)
					if si < i then foldPairs[si] = i end
				end
			end
		end
	end
	self.CurrentFoldPairs = foldPairs

	local cw, defaultH = Utils.getCharMetrics(ts, font)
	if text == "" then
		self.CachedDocumentWidth = 12
		return { { startIdx = 1, endIdx = 0, y = 0, height = defaultH, lineNumber = 1, indentLevel = 0 } }
	end

	local indents, lastKnownIndent = {}, 0
	for i = 1, #pLines do
		local t = pLines[i].text
		if t:match("%S") then lastKnownIndent = math.floor(#(t:match("^( *)") or "") / 4) end
		indents[i] = lastKnownIndent
	end
	for i = #pLines - 1, 1, -1 do
		if not pLines[i].text:match("%S") then indents[i] = math.min(indents[i], indents[i + 1] or 0) end
	end

	local segments, y, wrapped, i = {}, 0, limit.X < 10000, 1
	while i <= #pLines do
		local p = pLines[i]
		local foldTarget = self.FoldedLines[i] and foldPairs[i]
		if foldTarget and foldTarget > i then
			local ep = pLines[foldTarget]
			segments[#segments + 1] = { startIdx = p.startIdx, endIdx = ep.startIdx - 1, renderEndIdx = p.endIdx, y = y, height = defaultH, lineNumber = i, isFolded = true, indentLevel = indents[i] or 0 }
			y = y + defaultH
			i = foldTarget
		else
			if not wrapped or p.startIdx > p.endIdx then
				segments[#segments + 1] = { startIdx = p.startIdx, endIdx = p.endIdx, y = y, height = defaultH, lineNumber = i, indentLevel = indents[i] or 0 }
				y = y + defaultH
			else
				local cs, firstWrap = p.startIdx, true
				while cs <= p.endIdx do
					if Utils.getTextSize(text:sub(cs, p.endIdx), ts, font, limit).Y <= defaultH then
						segments[#segments + 1] = { startIdx = cs, endIdx = p.endIdx, y = y, height = defaultH, lineNumber = firstWrap and i or nil, indentLevel = firstWrap and (indents[i] or 0) or 0 }
						y = y + defaultH; break
					else
						local wi = math.max(cs, Utils.findWrapPoint(text, cs, p.endIdx, ts, font, limit, defaultH))
						segments[#segments + 1] = { startIdx = cs, endIdx = wi, y = y, height = defaultH, lineNumber = firstWrap and i or nil, indentLevel = firstWrap and (indents[i] or 0) or 0 }
						y = y + defaultH; cs = wi + 1; firstWrap = false
					end
				end
			end
			i = i + 1
		end
	end

	if not wrapped then
		local maxW = 12
		for k = 1, #segments do
			local seg = segments[k]
			local rEnd = seg.renderEndIdx or seg.endIdx
			local s = (seg.startIdx <= rEnd) and text:sub(seg.startIdx, rEnd) or ""
			local w = Utils.measureWidth(s, ts, font, cw) + (seg.isFolded and (4 * cw) or 0)
			if w > maxW then maxW = w end
		end
		self.CachedDocumentWidth = maxW + 24
	else
		self.CachedDocumentWidth = limit.X
	end
	return segments
end

function LuaUEngine:GetLineAtY(clickY)
	local text = self:GetDisplayText()
	local lm = self:GetLineMapCached(text, self.CanvasGroup:GetAttribute("TextSize") or 14, self.CanvasGroup:GetAttribute("Font") or Enum.Font.Code, self:GetLimit())
	if #lm == 0 then return 1 end
	local opt, minD = lm[1], math.huge
	for i = 1, #lm do
		local d = math.abs((lm[i].y + lm[i].height / 2) - clickY)
		if d < minD then minD = d; opt = lm[i] end
	end
	return opt.lineNumber or 1
end

function LuaUEngine:GetClosestIndexInLine(lineData, targetX, text, ts, font)
	if targetX <= 0 then return lineData.startIdx - 1 end
	local cw = Utils.getCharMetrics(ts, font)
	local rEnd = lineData.renderEndIdx or lineData.endIdx
	local lineStr = (lineData.startIdx <= rEnd) and text:sub(lineData.startIdx, rEnd) or ""
	local lineLen = utf8.len(lineStr) or #lineStr
	if lineLen == 0 then return lineData.startIdx - 1 end
	local clicked
	if font == Enum.Font.Code or font == Enum.Font.RobotoMono then
		clicked = math.clamp(math.floor((targetX / cw) + 0.5), 0, lineLen)
	else
		local bestChar, bestDiff = 0, math.huge
		for c = 0, lineLen do
			local off = utf8.offset(lineStr, c + 1)
			local diff = math.abs(Utils.measureWidth(off and lineStr:sub(1, off - 1) or lineStr, ts, font, cw) - targetX)
			if diff < bestDiff then bestDiff = diff; bestChar = c end
		end
		clicked = bestChar
	end
	local off = utf8.offset(lineStr, clicked + 1)
	return off and (lineData.startIdx - 1 + off - 1) or rEnd
end

function LuaUEngine:GetClosestCursorIndex(clickX, clickY)
	local text = self:GetDisplayText()
	if text == "" then return 0 end
	local font = self.CanvasGroup:GetAttribute("Font") or Enum.Font.Code
	local ts = self.CanvasGroup:GetAttribute("TextSize") or 14
	local lm = self:GetLineMapCached(text, ts, font, self:GetLimit())
	if #lm == 0 then return 0 end
	local opt, minD = lm[1], math.huge
	for i = 1, #lm do
		local d = math.abs((lm[i].y + lm[i].height / 2) - clickY)
		if d < minD then minD = d; opt = lm[i] end
	end
	return self:GetClosestIndexInLine(opt, clickX, text, ts, font)
end

function LuaUEngine:UpdateBlinker(autoScroll)
	if self.Destroyed then return end
	if autoScroll == nil then autoScroll = true end

	local rawText = self.CanvasGroup:GetAttribute("Text") or ""
	local dispText = self:GetDisplayText()
	local font = self.CanvasGroup:GetAttribute("Font") or Enum.Font.Code
	local ts = self.CanvasGroup:GetAttribute("TextSize") or 14
	local hlColor = self.CanvasGroup:GetAttribute("HighlightColor") or GlobalSettings.HighlightColor
	local textColor = self.CanvasGroup:GetAttribute("TextColor3") or GlobalSettings.TextColor3
	local lineNumColor = self.CanvasGroup:GetAttribute("LineNumberColor3") or GlobalSettings.LineNumberColor3
	local hasLines = self.CanvasGroup:GetAttribute("Lines") or false
	local hasMinimap = self.CanvasGroup:GetAttribute("Minimap") ~= false
	local guideColor = self.CanvasGroup:GetAttribute("IndentGuideColor3") or GlobalSettings.IndentGuideColor3
	local guideTrans = self.CanvasGroup:GetAttribute("IndentGuideTransparency")
	if guideTrans == nil then guideTrans = GlobalSettings.IndentGuideTransparency end
	local guideThickness = self.CanvasGroup:GetAttribute("IndentGuideThickness") or 1

	self.CursorIndex = math.clamp(self.CursorIndex, 0, #dispText)
	self.SelectionStart = math.clamp(self.SelectionStart, 0, #dispText)
	self.PlaceholderLabel.TextSize, self.PlaceholderLabel.Font, self.PlaceholderLabel.Visible = ts, font, rawText == ""
	self.GhostTextLabel.TextSize, self.GhostTextLabel.Font = ts, font

	local cw, defaultH = Utils.getCharMetrics(ts, font)
	local limit = self:GetLimit()
	local lm = self:GetLineMapCached(dispText, ts, font, limit)
	defaultH = lm[1] and lm[1].height or defaultH

	local lineNumMargin = self:GetLineNumberMargin(ts, font)
	local scrollbarW = (self.VScrollBar and self.VScrollBar.BarFrame.Visible) and CONST.SCROLLBAR_SIZE or 0
	local scrollbarH = (self.HScrollBar and self.HScrollBar.BarFrame.Visible) and CONST.SCROLLBAR_SIZE or 0
	local minimapMargin = hasMinimap and CONST.MINIMAP_WIDTH or 0

	self.LineNumbersContainer.Visible = hasLines
	self.LineNumbersContainer.Size = UDim2.new(0, lineNumMargin, 1, -scrollbarH)
	self.MinimapContainer.Visible = hasMinimap
	self.MinimapContainer.Size = UDim2.new(0, minimapMargin, 1, -scrollbarH)
	self.MinimapContainer.Position = UDim2.new(1, -(minimapMargin + scrollbarW), 0, 0)
	self.TextContainer.Size = UDim2.new(1, -(lineNumMargin + minimapMargin + scrollbarW), 1, -scrollbarH)
	self.TextContainer.Position = UDim2.new(0, lineNumMargin, 0, 0)

	local lastLine = lm[#lm]
	self.DocumentHeight = (lastLine and (lastLine.y + lastLine.height) or defaultH) + 28
	if self.CanvasGroup:GetAttribute("AutoHeight") then
		local th = self.DocumentHeight + 12
		if self.CanvasGroup.Size.Y.Offset ~= th then
			self.CanvasGroup.Size = UDim2.new(self.CanvasGroup.Size.X.Scale, self.CanvasGroup.Size.X.Offset, 0, th)
		end
	end

	local curX, curY, curH, activeLine, activeIndent, lastSeenLine = 0, 0, defaultH, 1, 0, 1
	if dispText ~= "" then
		for k = 1, #lm do
			local line = lm[k]
			if line.lineNumber then lastSeenLine = line.lineNumber end
			if self.CursorIndex >= (line.startIdx - 1) and self.CursorIndex <= line.endIdx then
				if self.FoldedLines[lastSeenLine] and self.CursorIndex > (line.renderEndIdx or line.endIdx) then
					self.FoldedLines[lastSeenLine] = nil
					self.CachedText = nil
					lm = self:GetLineMapCached(dispText, ts, font, limit)
				end
				break
			end
		end
		lastSeenLine = 1
		for k = 1, #lm do
			local line = lm[k]
			if line.lineNumber then lastSeenLine = line.lineNumber end
			if self.CursorIndex >= (line.startIdx - 1) and self.CursorIndex <= line.endIdx then
				activeLine, activeIndent = lastSeenLine, line.indentLevel or 0
				local sub = (line.startIdx <= self.CursorIndex) and dispText:sub(line.startIdx, math.min(self.CursorIndex, line.renderEndIdx or line.endIdx)) or ""
				curX, curY, curH = Utils.measureWidth(sub, ts, font, cw), line.y, line.height
				break
			end
		end
	end

	local viewportW = math.max(1, (self.CanvasGroup.AbsoluteSize.X - 12) - lineNumMargin - minimapMargin - scrollbarW)
	local viewportH = math.max(1, (self.CanvasGroup.AbsoluteSize.Y - 12) - scrollbarH)
	local docW = self.CachedDocumentWidth or 0
	local maxScrollY = math.max(0, self.DocumentHeight - (self.CanvasGroup.AbsoluteSize.Y - scrollbarH))
	local maxScrollX = math.max(0, docW - viewportW)

	if autoScroll then
		local tx, ty = self.TargetScrollOffset.X, self.TargetScrollOffset.Y
		if curX < tx then tx = math.max(0, curX - 16) elseif curX > ((tx + viewportW) - 8) then tx = (curX - viewportW) + 24 end
		if curY < ty then ty = curY elseif (curY + curH) > (ty + viewportH) then ty = (curY + curH) - viewportH end
		self.TargetScrollOffset = Vector2.new(math.clamp(tx, 0, maxScrollX), math.clamp(ty, 0, maxScrollY))
		if self.CanvasGroup:GetAttribute("SmoothScroll") == false then self.ScrollOffset = self.TargetScrollOffset end
	else
		self.TargetScrollOffset = Vector2.new(math.clamp(self.TargetScrollOffset.X, 0, maxScrollX), math.clamp(self.TargetScrollOffset.Y, 0, maxScrollY))
		self.ScrollOffset = Vector2.new(math.clamp(self.ScrollOffset.X, 0, maxScrollX), math.clamp(self.ScrollOffset.Y, 0, maxScrollY))
	end

	local soX, soY = math.round(self.ScrollOffset.X), math.round(self.ScrollOffset.Y)
	self.InnerFrame.Position = UDim2.new(0, -soX, 0, -soY)
	self.LineNumbersInner.Position = UDim2.new(0, 0, 0, -soY)

	if self.VScrollBar then self.VScrollBar:UpdateMetrics(self.CanvasGroup.AbsoluteSize.Y - scrollbarH, self.DocumentHeight, soY) end
	if self.HScrollBar then self.HScrollBar:UpdateMetrics(viewportW + 12, docW, soX) end

	if self.IsFocused then
		self.CurrentLineHighlight.Visible = true
		self.GutterActiveAccent.Visible = hasLines
		self.TargetLineHighlightY = 6 + curY
		self.CurrentLineHighlight.Size = UDim2.new(1, 0, 0, curH)
		self.GutterActiveAccent.Size = UDim2.new(0, 2, 0, curH)
		if not self.CanvasGroup:GetAttribute("SmoothBlinker") then self.LineHighlightY = self.TargetLineHighlightY end
		local yVal = math.round(self.LineHighlightY) - soY
		self.CurrentLineHighlight.Position = UDim2.new(0, 0, 0, yVal)
		self.GutterActiveAccent.Position = UDim2.new(0, 0, 0, yVal)
	else
		self.CurrentLineHighlight.Visible = false
		self.GutterActiveAccent.Visible = false
	end

	local viewTop, viewBot = soY, soY + viewportH + 20
	local firstIdx, lastIdx = 1, #lm
	if #lm > 0 then
		local L, R, bF = 1, #lm, 1
		while L <= R do
			local M = math.floor((L + R) / 2)
			if (lm[M].y + lm[M].height) >= viewTop then bF = M; R = M - 1 else L = M + 1 end
		end
		firstIdx = bF
		local bL = bF
		L, R = bF, #lm
		while L <= R do
			local M = math.floor((L + R) / 2)
			if lm[M].y <= viewBot then bL = M; L = M + 1 else R = M - 1 end
		end
		lastIdx = bL
	end

	local bracketColor = (type(self.SyntaxRules) == "table" and self.SyntaxRules.SelectionBackgroundColor and self.SyntaxRules.SelectionBackgroundColor.color) or Color3.fromRGB(64, 78, 108)
	local matchIdx1, matchIdx2
	if self.SelectionStart == self.CursorIndex and self.IsFocused then
		local cc, ci = dispText:sub(self.CursorIndex, self.CursorIndex), self.CursorIndex
		if not cc:match("[%[%(%{%]%)%}]") then cc = dispText:sub(self.CursorIndex + 1, self.CursorIndex + 1); ci = self.CursorIndex + 1 end
		if cc:match("[%[%(%{%]%)%}]") then
			local pairsFwd, pairsRev = { ["("] = ")", ["{"] = "}", ["["] = "]" }, { [")"] = "(", ["}"] = "{", ["]"] = "[" }
			local dir, target = pairsFwd[cc] and 1 or -1, pairsFwd[cc] or pairsRev[cc]
			local depth, si, steps = 0, ci, 0
			while si > 0 and si <= #dispText and steps < 20000 do
				steps = steps + 1
				local c = dispText:sub(si, si)
				if c == cc then depth = depth + 1 elseif c == target then depth = depth - 1 end
				if depth == 0 then matchIdx1, matchIdx2 = ci, si; break end
				si = si + dir
			end
		end
	end

	local syntaxState, processedUpTo = "none", 1
	if #lm > 0 and firstIdx > 1 then
		local targetStart = lm[firstIdx].startIdx
		local startParse = math.max(1, targetStart - 10000)
		if startParse > 1 then
			local nl = dispText:find("\n", startParse, true)
			if nl and nl < targetStart then startParse = nl + 1 end
		end
		syntaxState = self:GetSyntaxStateAt(dispText, targetStart, startParse, "none")
		processedUpTo = targetStart
	end

	local visLines, visHighlights, visNums, visFolds, visGuides = 0, 0, 0, 0, 0
	local activeGuideColor = Color3.fromRGB(68, 78, 102)
	local function highlightLine(startIdx, endIdx, color, transparency, lineData)
		if endIdx < (lineData.startIdx - 1) or startIdx > lineData.endIdx then return end
		local rEnd = lineData.renderEndIdx or lineData.endIdx
		local hStart, hEnd = math.max(lineData.startIdx, startIdx + 1), math.min(rEnd, endIdx)
		local offX, w = 0, 0
		if hStart <= hEnd then
			offX = Utils.measureWidth(dispText:sub(lineData.startIdx, hStart - 1), ts, font, cw)
			w = Utils.measureWidth(dispText:sub(lineData.startIdx, hEnd), ts, font, cw) - offX
		else
			offX = Utils.measureWidth((lineData.startIdx <= rEnd) and dispText:sub(lineData.startIdx, rEnd) or "", ts, font, cw)
		end
		if endIdx >= lineData.endIdx and lineData.endIdx ~= #dispText then
			w = (hStart > lineData.endIdx) and cw or (w + (lineData.isFolded and (4 * cw) or cw))
		elseif lineData.isFolded and endIdx >= rEnd then
			w = w + (4 * cw)
		end
		if w <= 0 then return end
		visHighlights = visHighlights + 1
		local f = self.HighlightPool[visHighlights]
		if not f then
			f = Instance.new("Frame", self.HighlightContainer)
			f.BorderSizePixel, f.ZIndex = 0, 2
			self.HighlightPool[visHighlights] = f
		end
		f.BackgroundColor3, f.BackgroundTransparency = color, transparency
		f.Position, f.Size, f.Visible = UDim2.new(0, 6 + offX, 0, 6 + lineData.y), UDim2.new(0, w, 0, lineData.height), true
	end

	for i = firstIdx, lastIdx do
		local lineData = lm[i]
		if lineData then
			syntaxState = self:GetSyntaxStateAt(dispText, lineData.startIdx, processedUpTo, syntaxState)
			processedUpTo = lineData.startIdx
			visLines = visLines + 1
			local label = self.LinesPool[visLines]
			if not label then
				label = Instance.new("TextLabel", self.InnerFrame)
				label.BackgroundTransparency, label.RichText, label.TextXAlignment, label.TextYAlignment, label.ZIndex = 1, true, Enum.TextXAlignment.Left, Enum.TextYAlignment.Top, 3
				self.LinesPool[visLines] = label
			end
			local rEnd = lineData.renderEndIdx or lineData.endIdx
			local stringOnLine = (lineData.startIdx <= rEnd) and dispText:sub(lineData.startIdx, rEnd) or ""
			local effIndent = lineData.isFolded and 0 or (lineData.indentLevel or 0)
			for level = 0, effIndent - 1 do
				visGuides = visGuides + 1
				local guide = self.IndentGuidesPool[visGuides]
				if not guide then
					guide = Instance.new("Frame", self.IndentGuideContainer)
					guide.BorderSizePixel, guide.ZIndex = 0, 1
					self.IndentGuidesPool[visGuides] = guide
				end
				local isActiveGuide = self.IsFocused and (level == activeIndent - 1)
				guide.BackgroundColor3 = isActiveGuide and activeGuideColor or guideColor
				guide.BackgroundTransparency = isActiveGuide and 0.1 or guideTrans
				guide.Position = UDim2.new(0, 6 + level * 4 * cw + 1, 0, 6 + lineData.y)
				guide.Size = UDim2.new(0, guideThickness, 0, lineData.height)
				guide.Visible = true
			end

			local ghost = ""
			if self.AutocompleteVisible and self.IsFocused and #self.AutocompleteMatches > 0 then
				local m = self.AutocompleteMatches[self.AutocompleteIndex]
				if m then
					local curWord = Utils.getWordBeforeCursor(dispText, self.CursorIndex)
					local after = dispText:sub(self.CursorIndex + 1, self.CursorIndex + 1)
					if curWord ~= "" and m.word:lower():sub(1, #curWord) == curWord:lower() and #m.word > #curWord
						and (after == "" or after:match("[%s%p]")) and self.CursorIndex >= (lineData.startIdx - 1) and self.CursorIndex <= lineData.endIdx then
						ghost = m.word:sub(#curWord + 1)
						local cil = self.CursorIndex - lineData.startIdx + 1
						stringOnLine = stringOnLine:sub(1, cil) .. string.rep(" ", #ghost) .. stringOnLine:sub(cil + 1)
					end
				end
			end

			label.Font, label.TextSize, label.TextColor3 = font, ts, textColor
			local rich = (ghost ~= "") and self:ApplySyntax(stringOnLine, syntaxState) or self:ApplySyntaxCached(lineData, stringOnLine, syntaxState)
			label.Text = lineData.isFolded and (rich .. ' <font color="#636E7B">...</font>') or rich
			label.Position, label.Size, label.Visible = UDim2.new(0, 6, 0, 6 + lineData.y), UDim2.new(0, 10000, 0, lineData.height), true

			if hasLines and lineData.lineNumber then
				visNums = visNums + 1
				local numLabel = self.LineNumbersPool[visNums]
				if not numLabel then
					numLabel = Instance.new("TextLabel", self.LineNumbersInner)
					numLabel.BackgroundTransparency, numLabel.TextXAlignment, numLabel.TextYAlignment, numLabel.ZIndex = 1, Enum.TextXAlignment.Right, Enum.TextYAlignment.Top, 3
					self.LineNumbersPool[visNums] = numLabel
				end
				numLabel.Font, numLabel.TextSize = font, ts
				numLabel.TextColor3 = (lineData.lineNumber == activeLine and self.IsFocused) and Color3.fromRGB(205, 214, 234) or lineNumColor
				numLabel.Text = tostring(lineData.lineNumber)
				numLabel.Position, numLabel.Size, numLabel.Visible = UDim2.new(0, 0, 0, 6 + lineData.y), UDim2.new(1, -24, 0, defaultH), true

				if self.CurrentFoldPairs and self.CurrentFoldPairs[lineData.lineNumber] then
					visFolds = visFolds + 1
					local fb = self.FoldButtonsPool[visFolds]
					if not fb then
						fb = Instance.new("ImageButton", self.LineNumbersInner)
						fb.BackgroundTransparency, fb.Image, fb.Size, fb.ZIndex = 1, Icons.Fold, UDim2.new(0, 14, 0, 14), 12
						fb.MouseEnter:Connect(function() fb:SetAttribute("IsHovered", true); if not self.Destroyed then self:UpdateBlinker(false) end end)
						fb.MouseLeave:Connect(function() fb:SetAttribute("IsHovered", false); if not self.Destroyed then self:UpdateBlinker(false) end end)
						fb.MouseButton1Click:Connect(function()
							if self.Destroyed then return end
							local ln = fb:GetAttribute("LineNumber")
							if ln then self.FoldedLines[ln] = not self.FoldedLines[ln]; self.CachedText = nil; self:UpdateBlinker(false) end
						end)
						self.FoldButtonsPool[visFolds] = fb
					end
					fb:SetAttribute("LineNumber", lineData.lineNumber)
					fb.ImageRectOffset, fb.ImageRectSize = Vector2.new(144, 16), Vector2.new(16, 16)
					fb.Rotation = self.FoldedLines[lineData.lineNumber] and 0 or 90
					fb.ImageColor3 = (fb:GetAttribute("IsHovered") or (lineData.lineNumber == activeLine and self.IsFocused)) and Color3.fromRGB(220, 228, 245) or lineNumColor
					fb.Position = UDim2.new(1, -18, 0, 6 + lineData.y + (defaultH - 14) / 2)
					fb.Visible = true
				end
			end

			if matchIdx1 and matchIdx1 >= lineData.startIdx and matchIdx1 <= rEnd then highlightLine(matchIdx1 - 1, matchIdx1, bracketColor, 0.35, lineData) end
			if matchIdx2 and matchIdx2 >= lineData.startIdx and matchIdx2 <= rEnd then highlightLine(matchIdx2 - 1, matchIdx2, bracketColor, 0.35, lineData) end

			if self.FindMatches and #self.FindMatches > 0 then
				local findColor = (type(self.SyntaxRules) == "table" and self.SyntaxRules.FindSelectionBackgroundColor and self.SyntaxRules.FindSelectionBackgroundColor.color) or Color3.fromRGB(168, 116, 28)
				local curMatchColor = (type(self.SyntaxRules) == "table" and self.SyntaxRules.FindCurrentMatchColor and self.SyntaxRules.FindCurrentMatchColor.color) or Color3.fromRGB(224, 148, 42)
				for j = 1, #self.FindMatches do
					local m = self.FindMatches[j]
					if m.e >= (lineData.startIdx - 1) and m.s <= lineData.endIdx then
						highlightLine(m.s, m.e, j == self.CurrentMatchIndex and curMatchColor or findColor, j == self.CurrentMatchIndex and 0.42 or 0.65, lineData)
					end
				end
			end

			if self.SelectionStart ~= self.CursorIndex then
				local selS, selE = math.min(self.SelectionStart, self.CursorIndex), math.max(self.SelectionStart, self.CursorIndex)
				if selE >= (lineData.startIdx - 1) and selS <= lineData.endIdx then highlightLine(selS, selE, hlColor, 0.45, lineData) end
			end
		end
	end

	for i = visLines + 1, #self.LinesPool do self.LinesPool[i].Visible = false end
	for i = visHighlights + 1, #self.HighlightPool do self.HighlightPool[i].Visible = false end
	for i = visFolds + 1, #self.FoldButtonsPool do self.FoldButtonsPool[i].Visible = false end
	for i = visGuides + 1, #self.IndentGuidesPool do self.IndentGuidesPool[i].Visible = false end
	for i = (hasLines and (visNums + 1) or 1), #self.LineNumbersPool do self.LineNumbersPool[i].Visible = false end

	if hasMinimap then
		local ratio = CONST.MINIMAP_DIV / ts
		local H_main, V_main, V_mini = self.DocumentHeight, self.CanvasGroup.AbsoluteSize.Y - 12, self.MinimapContainer.AbsoluteSize.Y
		local H_mini, maxS_main = H_main * ratio, math.max(0, H_main - V_main)
		local S_mini = maxS_main > 0 and ((soY / maxS_main) * math.max(0, H_mini - V_mini)) or 0
		self.MinimapScrollY = S_mini
		self.MinimapInner.Size, self.MinimapInner.Position = UDim2.new(1, 0, 0, H_mini), UDim2.new(0, 0, 0, -S_mini)
		self.MinimapSlider.Size, self.MinimapSlider.Position = UDim2.new(1, 0, 0, math.min(V_mini, V_main * ratio)), UDim2.new(0, 0, 0, soY * ratio)

		local mStart, mEnd, mFirst, mLast = S_mini, S_mini + V_mini + 10, 1, #lm
		if #lm > 0 then
			local L, R, bF = 1, #lm, 1
			while L <= R do
				local M = math.floor((L + R) / 2)
				if ((lm[M].y + lm[M].height) * ratio) >= mStart then bF = M; R = M - 1 else L = M + 1 end
			end
			mFirst = bF
			local bL = bF
			L, R = bF, #lm
			while L <= R do
				local M = math.floor((L + R) / 2)
				if (lm[M].y * ratio) <= mEnd then bL = M; L = M + 1 else R = M - 1 end
			end
			mLast = bL
		end

		local mCount, mState, mProcessed = 0, "none", 1
		if #lm > 0 and mFirst > 1 then
			local ts0 = lm[mFirst].startIdx
			local sp = math.max(1, ts0 - 10000)
			if sp > 1 then
				local nl = dispText:find("\n", sp, true)
				if nl and nl < ts0 then sp = nl + 1 end
			end
			mState, mProcessed = self:GetSyntaxStateAt(dispText, ts0, sp, "none"), ts0
		end
		for i = mFirst, mLast do
			local lineData = lm[i]
			mState = self:GetSyntaxStateAt(dispText, lineData.startIdx, mProcessed, mState)
			mProcessed = lineData.startIdx
			mCount = mCount + 1
			local ml = self.MinimapLinesPool[mCount]
			if not ml then
				ml = Instance.new("TextLabel", self.MinimapInner)
				ml.BackgroundTransparency, ml.RichText, ml.TextXAlignment, ml.TextYAlignment, ml.ZIndex = 1, true, Enum.TextXAlignment.Left, Enum.TextYAlignment.Top, 2
				self.MinimapLinesPool[mCount] = ml
			end
			local rEnd = lineData.renderEndIdx or lineData.endIdx
			local s = (lineData.startIdx <= rEnd) and dispText:sub(lineData.startIdx, rEnd) or ""
			ml.Font, ml.TextSize, ml.TextColor3 = font, 3, textColor
			local rich = self:ApplySyntaxCached(lineData, s, mState)
			ml.Text = lineData.isFolded and (rich .. ' <font color="#636E7B">...</font>') or rich
			ml.Position, ml.Size, ml.Visible = UDim2.new(0, 4, 0, lineData.y * ratio), UDim2.new(1, -4, 0, lineData.height * ratio), true
		end
		for i = mCount + 1, #self.MinimapLinesPool do self.MinimapLinesPool[i].Visible = false end
	end

	self.TargetCaretPos = Vector2.new(6 + curX, 6 + curY)
	self.Blinker.Size = UDim2.new(0, 2, 0, curH)
	if not self.CanvasGroup:GetAttribute("SmoothBlinker") then
		self.CaretPos = self.TargetCaretPos
		self.Blinker.Position = UDim2.new(0, math.round(self.CaretPos.X), 0, math.round(self.CaretPos.Y))
	end
	self.BlinkTimer = 0
	if self.IsFocused then self.Blinker.Visible = self.SelectionStart == self.CursorIndex end

	if self.AutocompleteVisible and #self.AutocompleteMatches > 0 then
		local absX = (6 + curX) - soX
		local absY = (6 + curY + curH) - soY + 4
		local dynamicHeight = math.min(#self.AutocompleteMatches * CONST.AUTOC_ROW_H + 4, CONST.AUTOC_MAX_H)
		self.AutocompleteUI.Size = UDim2.new(0, 250, 0, dynamicHeight)
		if absY + dynamicHeight > self.CanvasGroup.AbsoluteSize.Y then absY = (6 + curY) - soY - dynamicHeight - 4 end
		self.AutocompleteUI.Position = UDim2.new(0, math.clamp(lineNumMargin + absX, lineNumMargin, math.max(lineNumMargin, self.CanvasGroup.AbsoluteSize.X - 256)), 0, math.max(4, absY))
		local m = self.AutocompleteMatches[self.AutocompleteIndex]
		if m then
			self.AutocompleteHintText.Text = m.type
			local bounds = Utils.getTextSize(m.type, 12, Enum.Font.Code, Vector2.new(1000, 22))
			self.AutocompleteHint.Size = UDim2.new(0, bounds.X + 14, 0, 22)
			self.AutocompleteHint.Position = UDim2.new(1, 6, 0, (self.AutocompleteIndex - 1) * CONST.AUTOC_ROW_H - self.AutocompleteScroll.CanvasPosition.Y + 2)
			self.AutocompleteHint.Visible = true
			local curWord = Utils.getWordBeforeCursor(dispText, self.CursorIndex)
			local after = dispText:sub(self.CursorIndex + 1, self.CursorIndex + 1)
			if curWord ~= "" and m.word:lower():sub(1, #curWord) == curWord:lower() and #m.word > #curWord and (after == "" or after:match("[%s%p]")) then
				self.GhostTextLabel.Text = m.word:sub(#curWord + 1)
				self.GhostTextLabel.Position = UDim2.new(0, 6 + curX, 0, 6 + curY)
				self.GhostTextLabel.Visible = true
			else
				self.GhostTextLabel.Visible = false
			end
		else
			self.GhostTextLabel.Visible = false
		end
	else
		self.AutocompleteHint.Visible = false
		self.GhostTextLabel.Visible = false
	end
end

function LuaUEngine:Destroy()
	if self.Destroyed then return end
	self.Destroyed = true
	self:Unfocus()
	self:CloseFindUI()
	for i = 1, #self.Connections do self.Connections[i]:Disconnect() end
	table.clear(self.Connections)
	for i = #Baseline.Instances, 1, -1 do
		if Baseline.Instances[i] == self then table.remove(Baseline.Instances, i); break end
	end
	if self.VScrollBar then self.VScrollBar:Destroy(); self.VScrollBar = nil end
	if self.HScrollBar then self.HScrollBar:Destroy(); self.HScrollBar = nil end
	for _, pool in ipairs({ self.LinesPool, self.HighlightPool, self.LineNumbersPool, self.MinimapLinesPool, self.FoldButtonsPool, self.IndentGuidesPool }) do
		for i = 1, #pool do
			if pool[i] and pool[i].Destroy then pool[i]:Destroy() end
		end
		table.clear(pool)
	end
	for i = 1, #self.AutocompleteRows do
		if self.AutocompleteRows[i] and self.AutocompleteRows[i].Frame then self.AutocompleteRows[i].Frame:Destroy() end
	end
	table.clear(self.AutocompleteRows)
	if self.CanvasGroup then self.CanvasGroup:ClearAllChildren() end
end

return LuaUEngine
