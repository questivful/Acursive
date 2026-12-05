local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local Library = {}
Library.__index = Library
Library.CustomElements = {}

local Themes = {
	Dark = {
		Background = Color3.fromRGB(16, 16, 16),
		Secondary = Color3.fromRGB(18, 18, 18),
		Tertiary = Color3.fromRGB(24, 24, 24),
		Stroke = Color3.fromRGB(48, 48, 48),
		Accent = Color3.fromRGB(220, 35, 45),
		Text = Color3.fromRGB(220, 220, 220),
		SubText = Color3.fromRGB(140, 140, 140),
		InactiveText = Color3.fromRGB(180, 180, 180),
	},
	Midnight = {
		Background = Color3.fromRGB(10, 12, 20),
		Secondary = Color3.fromRGB(14, 18, 30),
		Tertiary = Color3.fromRGB(20, 26, 45),
		Stroke = Color3.fromRGB(40, 50, 80),
		Accent = Color3.fromRGB(100, 150, 255),
		Text = Color3.fromRGB(200, 220, 255),
		SubText = Color3.fromRGB(120, 140, 180),
		InactiveText = Color3.fromRGB(140, 160, 200),
	},
	Light = {
		Background = Color3.fromRGB(240, 240, 240),
		Secondary = Color3.fromRGB(250, 250, 250),
		Tertiary = Color3.fromRGB(220, 220, 220),
		Stroke = Color3.fromRGB(180, 180, 180),
		Accent = Color3.fromRGB(50, 50, 50),
		Text = Color3.fromRGB(30, 30, 30),
		SubText = Color3.fromRGB(100, 100, 100),
		InactiveText = Color3.fromRGB(80, 80, 80),
	},
	Ocean = {
		Background = Color3.fromRGB(12, 22, 28),
		Secondary = Color3.fromRGB(16, 30, 38),
		Tertiary = Color3.fromRGB(22, 40, 50),
		Stroke = Color3.fromRGB(35, 60, 75),
		Accent = Color3.fromRGB(0, 200, 255),
		Text = Color3.fromRGB(210, 240, 255),
		SubText = Color3.fromRGB(130, 170, 190),
		InactiveText = Color3.fromRGB(150, 190, 210),
	},
	Rose = {
		Background = Color3.fromRGB(24, 12, 16),
		Secondary = Color3.fromRGB(32, 16, 22),
		Tertiary = Color3.fromRGB(45, 22, 30),
		Stroke = Color3.fromRGB(70, 35, 45),
		Accent = Color3.fromRGB(255, 80, 120),
		Text = Color3.fromRGB(255, 220, 230),
		SubText = Color3.fromRGB(180, 140, 150),
		InactiveText = Color3.fromRGB(200, 160, 170),
	},
}

Library.Themes = Themes

local FAST_TWEEN = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local SMOOTH_TWEEN = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local WINDOW_TWEEN = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local NOTIF_TWEEN = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local CONFIG_FOLDER = "nocturne_configs"

local function cloneTable(tbl)
	local copy = {}
	for k, v in pairs(tbl) do
		copy[k] = v
	end
	return copy
end

local function colorToTable(c)
	return { math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255) }
end

local function tableToColor(t)
	if type(t) == "table" and t[1] and t[2] and t[3] then
		return Color3.fromRGB(t[1], t[2], t[3])
	end
	return Color3.fromRGB(220, 35, 45)
end

local function ensureConfigFolder()
	if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
		local ok, exists = pcall(isfolder, CONFIG_FOLDER)
		if ok and not exists then
			pcall(makefolder, CONFIG_FOLDER)
		end
	end
end

local function writeConfigFile(name, jsonStr)
	ensureConfigFolder()
	if typeof(writefile) == "function" then
		local ok = pcall(writefile, CONFIG_FOLDER .. "/" .. name .. ".json", jsonStr)
		if ok then
			return true
		end
	end
	local env = if typeof(getgenv) == "function" then getgenv() else _G
	env.NocturneSavedConfigs = env.NocturneSavedConfigs or {}
	env.NocturneSavedConfigs[name] = jsonStr
	return true
end

local function readConfigFile(name)
	if typeof(isfile) == "function" and typeof(readfile) == "function" then
		local path = CONFIG_FOLDER .. "/" .. name .. ".json"
		local okExists, exists = pcall(isfile, path)
		if okExists and exists then
			local okRead, data = pcall(readfile, path)
			if okRead and type(data) == "string" then
				return data
			end
		end
	end
	local env = if typeof(getgenv) == "function" then getgenv() else _G
	if env.NocturneSavedConfigs and env.NocturneSavedConfigs[name] then
		return env.NocturneSavedConfigs[name]
	end
	return nil
end

local function deleteConfigFile(name)
	if typeof(delfile) == "function" and typeof(isfile) == "function" then
		local path = CONFIG_FOLDER .. "/" .. name .. ".json"
		local okEx, ex = pcall(isfile, path)
		if okEx and ex then
			pcall(delfile, path)
		end
	end
	local env = if typeof(getgenv) == "function" then getgenv() else _G
	if env.NocturneSavedConfigs then
		env.NocturneSavedConfigs[name] = nil
	end
end

local function fetchUrlBytes(url)
	local ok, res = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(res) == "string" and #res > 0 then
		return res
	end
	local reqFn = request or http_request or (syn and syn.request)
	if typeof(reqFn) == "function" then
		local okReq, resp = pcall(reqFn, { Url = url, Method = "GET" })
		if okReq and type(resp) == "table" and type(resp.Body) == "string" and #resp.Body > 0 then
			return resp.Body
		end
	end
	return nil
end

local function resolveCustomAsset(sourceStr)
	if type(sourceStr) ~= "string" or sourceStr == "" or sourceStr == "none" then
		return ""
	end
	if string.sub(sourceStr, 1, 13) == "rbxassetid://" then
		return sourceStr
	end
	if tonumber(sourceStr) then
		return "rbxassetid://" .. sourceStr
	end
	local customAssetFn = getcustomasset or getsynasset
	if typeof(customAssetFn) ~= "function" then
		return sourceStr
	end
	ensureConfigFolder()
	if string.sub(sourceStr, 1, 7) == "http://" or string.sub(sourceStr, 1, 8) == "https://" then
		local hash = 0
		for i = 1, #sourceStr do
			hash = (hash * 31 + string.byte(sourceStr, i)) % 99999999
		end
		local filePath = CONFIG_FOLDER .. "/bg_" .. tostring(hash) .. ".png"
		local alreadyExists = false
		if typeof(isfile) == "function" then
			local okEx, ex = pcall(isfile, filePath)
			alreadyExists = okEx and ex
		end
		if not alreadyExists then
			local bytes = fetchUrlBytes(sourceStr)
			if bytes and typeof(writefile) == "function" then
				pcall(writefile, filePath, bytes)
			else
				return ""
			end
		end
		local okAsset, assetId = pcall(customAssetFn, filePath)
		if okAsset and assetId then
			return assetId
		end
		return ""
	end
	if typeof(isfile) == "function" then
		local okEx, ex = pcall(isfile, sourceStr)
		if okEx and ex then
			local okAsset, assetId = pcall(customAssetFn, sourceStr)
			if okAsset and assetId then
				return assetId
			end
		end
		local inFolder = CONFIG_FOLDER .. "/" .. sourceStr
		local okIn, exIn = pcall(isfile, inFolder)
		if okIn and exIn then
			local okAsset, assetId = pcall(customAssetFn, inFolder)
			if okAsset and assetId then
				return assetId
			end
		end
	end
	return ""
end

local function getGuiParent()
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then
			return hui
		end
	end
	local ok, cg = pcall(function()
		return CoreGui
	end)
	if ok and cg then
		return cg
	end
	local localPlayer = Players.LocalPlayer
	return localPlayer:WaitForChild("PlayerGui")
end

local function createStroke(parent, thickness, color, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Thickness = thickness
	stroke.Color = color
	stroke.Transparency = transparency
	stroke.BorderOffset = UDim.new(0, 0)
	stroke.LineJoinMode = Enum.LineJoinMode.Miter
	stroke.Parent = parent
	return stroke
end

local function createShadow(parent, config)
	local shadow = Instance.new("UIShadow")
	shadow.BlurRadius = UDim.new(0, config.BlurRadius or 10)
	shadow.Color = config.Color or Color3.fromRGB(255, 255, 255)
	shadow.Enabled = if config.Enabled == nil then true else config.Enabled
	shadow.Inset = config.Inset or false
	shadow.Mode = config.Mode or Enum.ApplyShadowMode.Shape
	shadow.Offset = config.Offset or UDim2.fromOffset(0, 0)
	shadow.ShowBehindParent = if config.ShowBehindParent == nil then true else config.ShowBehindParent
	shadow.Spread = config.Spread or UDim2.fromOffset(0, 0)
	shadow.Transparency = config.Transparency or 0.25
	shadow.ZIndex = config.ZIndex or -1
	shadow.Parent = parent
	return shadow
end

local function roundify(parent, radius)
	if not radius or radius <= 0 then
		return nil
	end
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

function Library:RegisterTheme(name, themeData)
	Themes[name] = cloneTable(themeData)
end

function Library:ExtendSection(methodName, builderFn)
	Library.CustomElements[methodName] = builderFn
end

function Library:CreateWindow(options)
	options = options or {}
	local guiParent = getGuiParent()

	local existing = guiParent:FindFirstChild("NocturneLibraryGui")
	if existing then
		existing:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "NocturneLibraryGui"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = 2147483647
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = guiParent

	local width = options.Width or 625
	local height = options.Height or 750
	local initialTheme = options.Theme or "Dark"
	local activeTheme = cloneTable(Themes[initialTheme] or Themes.Dark)
	local configName = options.ConfigName or "default"

	local loadedData = nil
	if options.AutoLoad ~= false then
		local raw = readConfigFile(configName)
		if raw then
			local ok, decoded = pcall(function()
				return HttpService:JSONDecode(raw)
			end)
			if ok and type(decoded) == "table" then
				loadedData = decoded
			end
		end
	end

	if loadedData and loadedData.Window and loadedData.Window.ThemeName and Themes[loadedData.Window.ThemeName] then
		initialTheme = loadedData.Window.ThemeName
		activeTheme = cloneTable(Themes[initialTheme])
		if loadedData.Window.Accent then
			activeTheme.Accent = tableToColor(loadedData.Window.Accent)
		end
	end

	local winState = if loadedData and loadedData.Window then loadedData.Window else {}
	local skipIntro = options.SkipIntro == true

	local mainFrame = Instance.new("CanvasGroup")
	mainFrame.Name = "MainWindow"
	mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	mainFrame.Size = if skipIntro then UDim2.fromOffset(width, height) else UDim2.fromOffset(width, 0)
	mainFrame.GroupTransparency = if skipIntro then 0 else 1
	mainFrame.Visible = skipIntro
	if winState.Position then
		local p = winState.Position
		mainFrame.Position = UDim2.new(p[1] or 0.5, p[2] or 0, p[3] or 0.5, p[4] or 0)
	else
		mainFrame.Position = UDim2.fromScale(0.5, 0.5)
	end
	mainFrame.BackgroundColor3 = activeTheme.Background
	mainFrame.BorderSizePixel = 0
	mainFrame.ClipsDescendants = true
	mainFrame.Parent = screenGui
	roundify(mainFrame, 0)

	createShadow(mainFrame, {
		BlurRadius = 24,
		Color = Color3.fromRGB(0, 0, 0),
		Spread = UDim2.fromOffset(3, 3),
		Offset = UDim2.fromOffset(0, 4),
		Transparency = 0.52,
		Inset = false,
		ShowBehindParent = true,
		Mode = Enum.ApplyShadowMode.Shape,
		ZIndex = -2,
	})

	local bgImageLabel = Instance.new("ImageLabel")
	bgImageLabel.Name = "BackgroundImage"
	bgImageLabel.Size = UDim2.fromScale(1, 1)
	bgImageLabel.BackgroundTransparency = 1
	bgImageLabel.BorderSizePixel = 0
	bgImageLabel.ScaleType = Enum.ScaleType.Crop
	bgImageLabel.Image = ""
	bgImageLabel.ImageTransparency = 0.3
	bgImageLabel.Visible = false
	bgImageLabel.ZIndex = 0
	bgImageLabel.Parent = mainFrame

	local bgContrastOverlay = Instance.new("Frame")
	bgContrastOverlay.Name = "BackgroundContrast"
	bgContrastOverlay.Size = UDim2.fromScale(1, 1)
	bgContrastOverlay.BackgroundColor3 = activeTheme.Background
	bgContrastOverlay.BackgroundTransparency = 0.45
	bgContrastOverlay.BorderSizePixel = 0
	bgContrastOverlay.Visible = false
	bgContrastOverlay.ZIndex = 0
	bgContrastOverlay.Parent = bgImageLabel

	local strokeHost1 = Instance.new("Frame")
	strokeHost1.Name = "BorderLayer1"
	strokeHost1.BackgroundTransparency = 1
	strokeHost1.Size = UDim2.fromScale(1, 1)
	strokeHost1.BorderSizePixel = 0
	strokeHost1.ZIndex = 2
	strokeHost1.Parent = mainFrame
	local strokeLayer1 = Instance.new("UIStroke")
	strokeLayer1.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	strokeLayer1.BorderOffset = UDim.new(0, 0)
	strokeLayer1.Thickness = 1
	strokeLayer1.Color = activeTheme.Accent
	strokeLayer1.Transparency = 0.78
	strokeLayer1.Parent = strokeHost1

	local strokeHost2 = Instance.new("Frame")
	strokeHost2.Name = "BorderLayer2"
	strokeHost2.BackgroundTransparency = 1
	strokeHost2.Size = UDim2.fromScale(1, 1)
	strokeHost2.BorderSizePixel = 0
	strokeHost2.ZIndex = 3
	strokeHost2.Parent = mainFrame
	local strokeLayer2 = Instance.new("UIStroke")
	strokeLayer2.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	strokeLayer2.BorderOffset = UDim.new(0, 0)
	strokeLayer2.Thickness = 1
	strokeLayer2.Color = activeTheme.Accent
	strokeLayer2.Transparency = 0.86
	strokeLayer2.Parent = strokeHost2

	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 28)
	header.BackgroundColor3 = activeTheme.Secondary
	header.BorderSizePixel = 0
	header.ZIndex = 1
	header.Parent = mainFrame
	roundify(header, 0)

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, -160, 1, 0)
	titleLabel.Position = UDim2.fromOffset(10, 0)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Font = Enum.Font.Code
	titleLabel.Text = options.Title or "nocturne | dev build"
	titleLabel.TextColor3 = activeTheme.Text
	titleLabel.TextSize = 13
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.BorderSizePixel = 0
	titleLabel.Parent = header

	local tabContainer = Instance.new("Frame")
	tabContainer.Name = "TabBar"
	tabContainer.Size = UDim2.new(1, -16, 0, 24)
	tabContainer.Position = UDim2.fromOffset(8, 30)
	tabContainer.BackgroundTransparency = 1
	tabContainer.BorderSizePixel = 0
	tabContainer.ZIndex = 1
	tabContainer.Parent = mainFrame

	local tabBottomLine = Instance.new("Frame")
	tabBottomLine.Size = UDim2.new(1, 0, 0, 1)
	tabBottomLine.Position = UDim2.new(0, 0, 1, -1)
	tabBottomLine.BackgroundColor3 = activeTheme.Stroke
	tabBottomLine.BorderSizePixel = 0
	tabBottomLine.ZIndex = 1
	tabBottomLine.Parent = tabContainer

	local tabButtonsRow = Instance.new("Frame")
	tabButtonsRow.Size = UDim2.new(1, -148, 1, -1)
	tabButtonsRow.BackgroundTransparency = 1
	tabButtonsRow.BorderSizePixel = 0
	tabButtonsRow.ZIndex = 2
	tabButtonsRow.Parent = tabContainer

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	tabLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	tabLayout.Padding = UDim.new(0, 4)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Parent = tabButtonsRow

	local filterBox = Instance.new("TextBox")
	filterBox.Name = "FilterBox"
	filterBox.Size = UDim2.fromOffset(140, 19)
	filterBox.Position = UDim2.new(1, -140, 0, 2)
	filterBox.BackgroundColor3 = activeTheme.Tertiary
	filterBox.BorderSizePixel = 0
	filterBox.Font = Enum.Font.Code
	filterBox.Text = ""
	filterBox.PlaceholderText = "filter..."
	filterBox.PlaceholderColor3 = activeTheme.SubText
	filterBox.TextColor3 = activeTheme.Text
	filterBox.TextSize = 11
	filterBox.ClearTextOnFocus = false
	filterBox.TextXAlignment = Enum.TextXAlignment.Left
	filterBox.ZIndex = 4
	filterBox.Visible = options.ShowFilter ~= false
	filterBox.Parent = tabContainer
	local filterStroke = createStroke(filterBox, 1, activeTheme.Stroke, 0)
	local filterPad = Instance.new("UIPadding")
	filterPad.PaddingLeft = UDim.new(0, 6)
	filterPad.PaddingRight = UDim.new(0, 6)
	filterPad.Parent = filterBox

	local activeIndicator = Instance.new("Frame")
	activeIndicator.Name = "ActiveTabGlowBar"
	activeIndicator.Size = UDim2.fromOffset(42, 2)
	activeIndicator.Position = UDim2.new(0, 10, 1, -2)
	activeIndicator.BackgroundColor3 = activeTheme.Accent
	activeIndicator.BorderSizePixel = 0
	activeIndicator.ZIndex = 5
	activeIndicator.Parent = tabContainer

	local tabIndicatorShadow = createShadow(activeIndicator, {
		BlurRadius = 10,
		Color = activeTheme.Accent,
		Enabled = true,
		Spread = UDim2.fromOffset(4, 2),
		Offset = UDim2.fromOffset(0, 0),
		Transparency = 0.18,
		Inset = false,
		ShowBehindParent = true,
		Mode = Enum.ApplyShadowMode.Shape,
		ZIndex = -1,
	})

	local bodyFrame = Instance.new("Frame")
	bodyFrame.Name = "BodyContainer"
	bodyFrame.Size = UDim2.new(1, -16, 1, -66)
	bodyFrame.Position = UDim2.fromOffset(8, 56)
	bodyFrame.BackgroundColor3 = activeTheme.Secondary
	bodyFrame.BorderSizePixel = 0
	bodyFrame.ZIndex = 1
	bodyFrame.Parent = mainFrame
	local bodyStroke = createStroke(bodyFrame, 1, activeTheme.Stroke, 0)

	local pageHolder = Instance.new("Frame")
	pageHolder.Name = "Pages"
	pageHolder.Size = UDim2.new(1, -12, 1, -12)
	pageHolder.Position = UDim2.fromOffset(6, 6)
	pageHolder.BackgroundTransparency = 1
	pageHolder.BorderSizePixel = 0
	pageHolder.ClipsDescendants = true
	pageHolder.Parent = bodyFrame

	local windowObj = {
		ScreenGui = screenGui,
		MainFrame = mainFrame,
		Tabs = {},
		ActiveTab = nil,
		TabIndicator = activeIndicator,
		TabIndicatorShadow = tabIndicatorShadow,
		TabIndicatorGlowEnabled = if winState.TabIndicatorGlowEnabled ~= nil then winState.TabIndicatorGlowEnabled else true,
		ToggleGlowEnabled = if winState.ToggleGlowEnabled ~= nil then winState.ToggleGlowEnabled else true,
		GroupAccentGlow = if winState.GroupAccentGlow ~= nil then winState.GroupAccentGlow else true,
		CurrentTheme = activeTheme,
		ThemeName = initialTheme,
		BorderStyle = winState.BorderStyle or "Triple Offset",
		TabPosition = winState.TabPosition or options.TabPosition or "Top",
		AllowDetach = if winState.AllowDetach ~= nil then winState.AllowDetach else (if options.AllowDetach == nil then true else options.AllowDetach),
		SettingsIconColor = if winState.SettingsIconColor then tableToColor(winState.SettingsIconColor) else activeTheme.Text,
		ThemeObjects = {},
		ThemeListeners = {},
		RGBEnabled = winState.RGBEnabled == true,
		RGBHue = 0,
		IsVisible = true,
		ToggleKey = if winState.ToggleKey and Enum.KeyCode[winState.ToggleKey] then Enum.KeyCode[winState.ToggleKey] else (options.ToggleKey or Enum.KeyCode.RightShift),
		NotificationPosition = winState.NotificationPosition or options.NotificationPosition or "TopRight",
		DragEffect = winState.DragEffect or options.DragEffect or "Normal",
		SectionIcon = winState.SectionIcon or options.SectionIcon or "rbxassetid://134271374549103",
		ShowTargetAvatars = if options.ShowTargetAvatars == nil then true else options.ShowTargetAvatars,
		BackgroundImage = winState.BackgroundImage or options.BackgroundImage or "",
		BackgroundOpacity = winState.BackgroundOpacity or options.BackgroundOpacity or 70,
		BackgroundContrast = winState.BackgroundContrast or options.BackgroundContrast or 45,
		SpinningCursors = {},
		SectionShadows = {},
		ToggleShadows = {},
		SectionIcons = {},
		SectionRegistry = {},
		ConfigRegistry = {},
		DetachedWindows = {},
		ConfigName = configName,
		AutoSave = if options.AutoSave == nil then true else options.AutoSave,
		LoadedConfigData = loadedData,
		IsLoadingConfig = false,
		SaveScheduled = false,
		FilterQuery = "",
		SettingsTabIcon = nil,
		HasNonSettingsTab = false,
	}

	function windowObj:ApplyBackgroundVisuals()
		local hasBg = self.BackgroundImage ~= ""
		bgImageLabel.Visible = hasBg
		bgContrastOverlay.Visible = hasBg
		if hasBg then
			bgImageLabel.ImageTransparency = math.clamp(1 - (self.BackgroundOpacity / 100), 0, 1)
			bgContrastOverlay.BackgroundTransparency = math.clamp(1 - (self.BackgroundContrast / 100), 0, 1)
			bgContrastOverlay.BackgroundColor3 = self.CurrentTheme.Background
			bodyFrame.BackgroundTransparency = 0.25
			header.BackgroundTransparency = 0.25
		else
			bodyFrame.BackgroundTransparency = 0
			header.BackgroundTransparency = 0
		end
	end

	function windowObj:SetBackgroundImage(sourceStr)
		self.BackgroundImage = sourceStr or ""
		if self.BackgroundImage == "" or self.BackgroundImage == "none" then
			self.BackgroundImage = ""
			bgImageLabel.Image = ""
			self:ApplyBackgroundVisuals()
			self:ScheduleAutoSave()
			return true
		end
		task.spawn(function()
			local resolved = resolveCustomAsset(self.BackgroundImage)
			if resolved ~= "" then
				bgImageLabel.Image = resolved
				self:ApplyBackgroundVisuals()
			else
				self.BackgroundImage = ""
				bgImageLabel.Image = ""
				self:ApplyBackgroundVisuals()
			end
			self:ScheduleAutoSave()
		end)
		return true
	end

	function windowObj:SetBackgroundOpacity(pct)
		self.BackgroundOpacity = math.clamp(pct, 0, 100)
		self:ApplyBackgroundVisuals()
	end

	function windowObj:SetBackgroundContrast(pct)
		self.BackgroundContrast = math.clamp(pct, 0, 100)
		self:ApplyBackgroundVisuals()
	end

	if windowObj.BackgroundImage ~= "" then
		windowObj:SetBackgroundImage(windowObj.BackgroundImage)
	end

	function windowObj:ApplyTabPosition(posName)
		self.TabPosition = posName
		for _, item in ipairs(self.Tabs) do
			item.Label.AnchorPoint = Vector2.new(0, 0)
			item.Label.Rotation = 0
			item.Label.TextXAlignment = Enum.TextXAlignment.Left
			if item.Icon then
				item.Icon.AnchorPoint = Vector2.new(0, 0)
				item.Icon.Rotation = 0
			end
		end
		if posName == "Top" then
			tabContainer.Position = UDim2.fromOffset(8, 30)
			tabContainer.Size = UDim2.new(1, -16, 0, 24)
			tabBottomLine.Size = UDim2.new(1, 0, 0, 1)
			tabBottomLine.Position = UDim2.new(0, 0, 1, -1)
			tabButtonsRow.Size = UDim2.new(1, -148, 1, -1)
			tabButtonsRow.Position = UDim2.fromOffset(0, 0)
			tabLayout.FillDirection = Enum.FillDirection.Horizontal
			tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
			tabLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
			filterBox.Parent = tabContainer
			filterBox.Size = UDim2.fromOffset(140, 19)
			filterBox.Position = UDim2.new(1, -140, 0, 2)
			bodyFrame.Position = UDim2.fromOffset(8, 56)
			bodyFrame.Size = UDim2.new(1, -16, 1, -66)
			for _, item in ipairs(self.Tabs) do
				item.Button.Size = UDim2.fromOffset(88, 22)
				item.Label.Size = UDim2.new(1, item.HasIcon and -20 or 0, 1, 0)
				item.Label.Position = UDim2.fromOffset(item.HasIcon and 16 or 0, 0)
				if item.Icon then
					item.Icon.Position = UDim2.new(0, 6, 0.5, -6)
				end
			end
		elseif posName == "Left" then
			tabContainer.Position = UDim2.fromOffset(8, 34)
			tabContainer.Size = UDim2.new(0, 96, 1, -42)
			tabBottomLine.Size = UDim2.new(0, 1, 1, 0)
			tabBottomLine.Position = UDim2.new(1, -1, 0, 0)
			tabButtonsRow.Size = UDim2.new(1, -1, 1, 0)
			tabButtonsRow.Position = UDim2.fromOffset(0, 0)
			tabLayout.FillDirection = Enum.FillDirection.Vertical
			tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
			tabLayout.VerticalAlignment = Enum.VerticalAlignment.Top
			filterBox.Parent = header
			filterBox.Size = UDim2.fromOffset(140, 18)
			filterBox.Position = UDim2.new(1, -148, 0.5, -9)
			bodyFrame.Position = UDim2.fromOffset(108, 34)
			bodyFrame.Size = UDim2.new(1, -116, 1, -42)
			for _, item in ipairs(self.Tabs) do
				item.Button.Size = UDim2.new(1, -4, 0, 26)
				item.Label.Size = UDim2.new(1, item.HasIcon and -22 or -8, 1, 0)
				item.Label.Position = UDim2.fromOffset(item.HasIcon and 20 or 6, 0)
				if item.Icon then
					item.Icon.Position = UDim2.new(0, 5, 0.5, -6)
				end
			end
		elseif posName == "Left Rotated" then
			tabContainer.Position = UDim2.fromOffset(8, 34)
			tabContainer.Size = UDim2.new(0, 28, 1, -42)
			tabBottomLine.Size = UDim2.new(0, 1, 1, 0)
			tabBottomLine.Position = UDim2.new(1, -1, 0, 0)
			tabButtonsRow.Size = UDim2.new(1, -1, 1, 0)
			tabButtonsRow.Position = UDim2.fromOffset(0, 0)
			tabLayout.FillDirection = Enum.FillDirection.Vertical
			tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			tabLayout.VerticalAlignment = Enum.VerticalAlignment.Top
			filterBox.Parent = header
			filterBox.Size = UDim2.fromOffset(140, 18)
			filterBox.Position = UDim2.new(1, -148, 0.5, -9)
			bodyFrame.Position = UDim2.fromOffset(40, 34)
			bodyFrame.Size = UDim2.new(1, -48, 1, -42)
			for _, item in ipairs(self.Tabs) do
				item.Button.Size = UDim2.new(1, -2, 0, 80)
				item.Label.Rotation = -90
				item.Label.AnchorPoint = Vector2.new(0.5, 0.5)
				item.Label.Size = UDim2.fromOffset(64, 20)
				item.Label.Position = UDim2.new(0.5, 0, 0.5, item.HasIcon and 6 or 0)
				if item.Icon then
					item.Icon.Rotation = -90
					item.Icon.AnchorPoint = Vector2.new(0.5, 0.5)
					item.Icon.Position = UDim2.new(0.5, -6, 0, 6)
				end
			end
		end
		if self.ActiveTab then
			task.defer(function()
				RunService.Heartbeat:Wait()
				if self.ActiveTab then
					self:SelectTab(self.ActiveTab)
				end
			end)
		end
	end

	function windowObj:SetTabPosition(posName)
		self:ApplyTabPosition(posName)
		self:ScheduleAutoSave()
	end

	function windowObj:RefreshTabOrder()
		local settingsTab
		local others = {}
		for _, tab in ipairs(self.Tabs) do
			if string.lower(tab.Name) == "settings" then
				settingsTab = tab
			else
				table.insert(others, tab)
			end
		end
		for index, tab in ipairs(others) do
			tab.Button.LayoutOrder = index
		end
		if settingsTab then
			settingsTab.Button.LayoutOrder = #others + 1
		end
		if self.ActiveTab then
			task.defer(function()
				RunService.Heartbeat:Wait()
				if self.ActiveTab then
					self:SelectTab(self.ActiveTab)
				end
			end)
		end
	end

	function windowObj:ScheduleAutoSave()
		if not self.AutoSave or self.IsLoadingConfig then
			return
		end
		if self.SaveScheduled then
			return
		end
		self.SaveScheduled = true
		task.delay(0.45, function()
			self.SaveScheduled = false
			if self.ScreenGui and self.ScreenGui.Parent then
				self:SaveConfig(self.ConfigName)
			end
		end)
	end

	function windowObj:SaveConfig(name)
		name = name or self.ConfigName or "default"
		local payload = {
			Window = {
				ThemeName = self.ThemeName,
				Accent = colorToTable(self.CurrentTheme.Accent),
				RGBEnabled = self.RGBEnabled,
				DragEffect = self.DragEffect,
				NotificationPosition = self.NotificationPosition,
				BorderStyle = self.BorderStyle,
				TabPosition = self.TabPosition,
				AllowDetach = self.AllowDetach,
				SettingsIconColor = colorToTable(self.SettingsIconColor),
				TabIndicatorGlowEnabled = self.TabIndicatorGlowEnabled,
				ToggleGlowEnabled = self.ToggleGlowEnabled,
				GroupAccentGlow = self.GroupAccentGlow,
				ToggleKey = self.ToggleKey.Name,
				SectionIcon = self.SectionIcon,
				BackgroundImage = self.BackgroundImage,
				BackgroundOpacity = self.BackgroundOpacity,
				BackgroundContrast = self.BackgroundContrast,
				Position = {
					mainFrame.Position.X.Scale,
					mainFrame.Position.X.Offset,
					mainFrame.Position.Y.Scale,
					mainFrame.Position.Y.Offset,
				},
			},
			Controls = {},
			Sections = {},
		}
		for flag, entry in pairs(self.ConfigRegistry) do
			local ok, val = pcall(entry.get)
			if ok then
				if typeof(val) == "Color3" then
					payload.Controls[flag] = { __type = "Color3", value = colorToTable(val) }
				elseif typeof(val) == "EnumItem" then
					payload.Controls[flag] = { __type = "KeyCode", value = val.Name }
				else
					payload.Controls[flag] = val
				end
			end
		end
		for secKey, secEntry in pairs(self.SectionRegistry) do
			payload.Sections[secKey] = secEntry.getState()
		end
		local ok, encoded = pcall(function()
			return HttpService:JSONEncode(payload)
		end)
		if ok and encoded then
			writeConfigFile(name, encoded)
		end
	end

	function windowObj:LoadConfig(name)
		name = name or self.ConfigName or "default"
		local raw = readConfigFile(name)
		if not raw then
			return false
		end
		local ok, decoded = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if not ok or type(decoded) ~= "table" then
			return false
		end
		self.IsLoadingConfig = true
		self.LoadedConfigData = decoded
		if decoded.Window then
			local w = decoded.Window
			if w.ThemeName and Themes[w.ThemeName] then
				self:SetTheme(w.ThemeName)
			end
			if w.Accent then
				self:SetAccent(tableToColor(w.Accent))
			end
			if w.RGBEnabled ~= nil then
				self.RGBEnabled = w.RGBEnabled
			end
			if w.DragEffect then
				self:SetDragEffect(w.DragEffect)
			end
			if w.NotificationPosition then
				self:SetNotificationPosition(w.NotificationPosition)
			end
			if w.BorderStyle then
				self:SetBorderStyle(w.BorderStyle)
			end
			if w.TabPosition then
				self:ApplyTabPosition(w.TabPosition)
			end
			if w.AllowDetach ~= nil then
				self.AllowDetach = w.AllowDetach
			end
			if w.SettingsIconColor and self.SettingsTabIcon then
				self.SettingsIconColor = tableToColor(w.SettingsIconColor)
				self.SettingsTabIcon.ImageColor3 = self.SettingsIconColor
			end
			if w.SectionIcon then
				self:SetSectionIcon(w.SectionIcon)
			end
			if w.BackgroundOpacity then
				self.BackgroundOpacity = w.BackgroundOpacity
			end
			if w.BackgroundContrast then
				self.BackgroundContrast = w.BackgroundContrast
			end
			if w.BackgroundImage ~= nil then
				self:SetBackgroundImage(w.BackgroundImage)
			end
			if w.ToggleKey and Enum.KeyCode[w.ToggleKey] then
				self.ToggleKey = Enum.KeyCode[w.ToggleKey]
			end
			if w.Position then
				mainFrame.Position = UDim2.new(w.Position[1] or 0.5, w.Position[2] or 0, w.Position[3] or 0.5, w.Position[4] or 0)
			end
		end
		if decoded.Sections then
			for secKey, secData in pairs(decoded.Sections) do
				if self.SectionRegistry[secKey] then
					pcall(self.SectionRegistry[secKey].applyState, secData)
				end
			end
		end
		if decoded.Controls then
			for flag, val in pairs(decoded.Controls) do
				if self.ConfigRegistry[flag] then
					if type(val) == "table" and val.__type == "Color3" then
						pcall(self.ConfigRegistry[flag].set, tableToColor(val.value))
					elseif type(val) == "table" and val.__type == "KeyCode" then
						if Enum.KeyCode[val.value] then
							pcall(self.ConfigRegistry[flag].set, Enum.KeyCode[val.value])
						end
					else
						pcall(self.ConfigRegistry[flag].set, val)
					end
				end
			end
		end
		self.IsLoadingConfig = false
		return true
	end

	function windowObj:DeleteConfig(name)
		name = name or self.ConfigName or "default"
		deleteConfigFile(name)
	end

	function windowObj:ResetConfig()
		self.IsLoadingConfig = true
		self.LoadedConfigData = nil
		deleteConfigFile(self.ConfigName)
		self.RGBEnabled = false
		self:SetTheme("Dark")
		self:SetAccent(Themes.Dark.Accent)
		self:SetDragEffect("Normal")
		self:SetNotificationPosition("TopRight")
		self:SetBorderStyle("Triple Offset")
		self:ApplyTabPosition("Top")
		self.AllowDetach = true
		self.SettingsIconColor = Themes.Dark.Text
		if self.SettingsTabIcon then
			self.SettingsTabIcon.ImageColor3 = self.SettingsIconColor
		end
		self:SetBackgroundImage("")
		self.BackgroundOpacity = 70
		self.BackgroundContrast = 45
		self:ApplyBackgroundVisuals()
		mainFrame.Position = UDim2.fromScale(0.5, 0.5)
		for _, secEntry in pairs(self.SectionRegistry) do
			pcall(secEntry.reset)
		end
		for _, entry in pairs(self.ConfigRegistry) do
			if entry.reset then
				pcall(entry.reset)
			end
		end
		self.IsLoadingConfig = false
		self:SaveConfig(self.ConfigName)
		self:Notify({
			Title = "config",
			Description = "reset all settings to default",
			Duration = 2.5,
		})
	end

	local dragging = false
	local dragStartMouse = Vector2.zero
	local dragStartPos = UDim2.new()

	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 and mainFrame.Visible then
			dragging = true
			dragStartMouse = Vector2.new(input.Position.X, input.Position.Y)
			dragStartPos = mainFrame.Position
			if windowObj.DragEffect == "Collapse" then
				TweenService:Create(mainFrame, WINDOW_TWEEN, {
					Size = UDim2.fromOffset(width, 0),
					GroupTransparency = 1,
				}):Play()
			elseif windowObj.DragEffect == "Fade" then
				TweenService:Create(mainFrame, FAST_TWEEN, {
					GroupTransparency = 0.55,
				}):Play()
			end
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStartMouse
			mainFrame.Position = UDim2.new(
				dragStartPos.X.Scale,
				dragStartPos.X.Offset + delta.X,
				dragStartPos.Y.Scale,
				dragStartPos.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 and dragging then
			dragging = false
			if windowObj.DragEffect == "Collapse" then
				TweenService:Create(mainFrame, WINDOW_TWEEN, {
					Size = UDim2.fromOffset(width, height),
					GroupTransparency = 0,
				}):Play()
			elseif windowObj.DragEffect == "Fade" then
				TweenService:Create(mainFrame, FAST_TWEEN, {
					GroupTransparency = 0,
				}):Play()
			end
			windowObj:ScheduleAutoSave()
		end
	end)

	local notifHolder = Instance.new("Frame")
	notifHolder.Name = "NotificationHolder"
	notifHolder.BackgroundTransparency = 1
	notifHolder.BorderSizePixel = 0
	notifHolder.ZIndex = 50
	notifHolder.Parent = screenGui

	local notifLayout = Instance.new("UIListLayout")
	notifLayout.Padding = UDim.new(0, 8)
	notifLayout.SortOrder = Enum.SortOrder.LayoutOrder
	notifLayout.Parent = notifHolder

	local function applyNotifPosition(posName)
		windowObj.NotificationPosition = posName
		if posName == "TopRight" then
			notifHolder.AnchorPoint = Vector2.new(1, 0)
			notifHolder.Position = UDim2.new(1, -18, 0, 18)
			notifHolder.Size = UDim2.new(0, 270, 1, -36)
			notifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
			notifLayout.VerticalAlignment = Enum.VerticalAlignment.Top
		elseif posName == "TopLeft" then
			notifHolder.AnchorPoint = Vector2.new(0, 0)
			notifHolder.Position = UDim2.new(0, 18, 0, 18)
			notifHolder.Size = UDim2.new(0, 270, 1, -36)
			notifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
			notifLayout.VerticalAlignment = Enum.VerticalAlignment.Top
		elseif posName == "BottomRight" then
			notifHolder.AnchorPoint = Vector2.new(1, 1)
			notifHolder.Position = UDim2.new(1, -18, 1, -24)
			notifHolder.Size = UDim2.new(0, 270, 1, -48)
			notifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
			notifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
		elseif posName == "BottomLeft" then
			notifHolder.AnchorPoint = Vector2.new(0, 1)
			notifHolder.Position = UDim2.new(0, 18, 1, -24)
			notifHolder.Size = UDim2.new(0, 270, 1, -48)
			notifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
			notifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
		elseif posName == "BottomCenter" then
			notifHolder.AnchorPoint = Vector2.new(0.5, 1)
			notifHolder.Position = UDim2.new(0.5, 0, 1, -28)
			notifHolder.Size = UDim2.new(0, 290, 1, -56)
			notifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			notifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
		end
	end

	applyNotifPosition(windowObj.NotificationPosition)

	function windowObj:BindTheme(obj, prop, key)
		table.insert(self.ThemeObjects, { obj = obj, prop = prop, key = key })
		obj[prop] = self.CurrentTheme[key]
	end

	function windowObj:OnThemeChanged(fn)
		table.insert(self.ThemeListeners, fn)
		fn(self.CurrentTheme)
	end

	local function refreshAllTheme()
		for _, item in ipairs(windowObj.ThemeObjects) do
			if item.obj and item.obj.Parent then
				pcall(function()
					item.obj[item.prop] = windowObj.CurrentTheme[item.key]
				end)
			end
		end
		for _, fn in ipairs(windowObj.ThemeListeners) do
			pcall(fn, windowObj.CurrentTheme)
		end
		windowObj:ApplyBackgroundVisuals()
	end

	function windowObj:SetTheme(themeName)
		if not Themes[themeName] then
			return
		end
		self.CurrentTheme = cloneTable(Themes[themeName])
		self.ThemeName = themeName
		refreshAllTheme()
		self:ScheduleAutoSave()
	end

	function windowObj:SetAccent(color)
		self.CurrentTheme.Accent = color
		for _, item in ipairs(self.ThemeObjects) do
			if item.key == "Accent" and item.obj and item.obj.Parent then
				pcall(function()
					item.obj[item.prop] = color
				end)
			end
		end
		for _, fn in ipairs(self.ThemeListeners) do
			pcall(fn, self.CurrentTheme)
		end
		if not self.RGBEnabled then
			self:ScheduleAutoSave()
		end
	end

	function windowObj:SetBorderStyle(style)
		self.BorderStyle = style
		if style == "Triple Offset" then
			strokeLayer1.Transparency = 0.78
			strokeLayer2.Transparency = 0.86
			bodyStroke.Transparency = 0
		elseif style == "Double Crisp" then
			strokeLayer1.Transparency = 0.65
			strokeLayer2.Transparency = 1
			bodyStroke.Transparency = 0
		elseif style == "Minimal Hairline" then
			strokeLayer1.Transparency = 0.88
			strokeLayer2.Transparency = 1
			bodyStroke.Transparency = 0.4
		end
		self:ScheduleAutoSave()
	end

	windowObj:SetBorderStyle(windowObj.BorderStyle)

	function windowObj:SetDragEffect(effect)
		self.DragEffect = effect
		self:ScheduleAutoSave()
	end

	function windowObj:SetSectionIcon(assetId)
		self.SectionIcon = assetId
		for _, iconImg in ipairs(self.SectionIcons) do
			if iconImg and iconImg.Parent then
				iconImg.Image = assetId
			end
		end
		self:ScheduleAutoSave()
	end

	function windowObj:SetVisible(state)
		self.IsVisible = state
		if state then
			mainFrame.Visible = true
			TweenService:Create(mainFrame, WINDOW_TWEEN, {
				Size = UDim2.fromOffset(width, height),
				GroupTransparency = 0,
			}):Play()
			for _, dw in ipairs(self.DetachedWindows) do
				if dw.frame and dw.frame.Parent then
					dw.frame.Visible = true
					TweenService:Create(dw.frame, WINDOW_TWEEN, {
						Size = UDim2.fromOffset(dw.w, dw.h),
						GroupTransparency = 0,
					}):Play()
				end
			end
		else
			local tw = TweenService:Create(mainFrame, WINDOW_TWEEN, {
				Size = UDim2.fromOffset(width, 0),
				GroupTransparency = 1,
			})
			tw:Play()
			tw.Completed:Connect(function()
				if not self.IsVisible then
					mainFrame.Visible = false
				end
			end)
			for _, dw in ipairs(self.DetachedWindows) do
				if dw.frame and dw.frame.Parent then
					local dtw = TweenService:Create(dw.frame, WINDOW_TWEEN, {
						Size = UDim2.fromOffset(dw.w, 0),
						GroupTransparency = 1,
					})
					dtw:Play()
					dtw.Completed:Connect(function()
						if not self.IsVisible and dw.frame and dw.frame.Parent then
							dw.frame.Visible = false
						end
					end)
				end
			end
		end
	end

	function windowObj:Toggle()
		self:SetVisible(not self.IsVisible)
	end

	function windowObj:SetTitle(text)
		titleLabel.Text = text
	end

	function windowObj:SetNotificationPosition(posName)
		applyNotifPosition(posName)
		self:ScheduleAutoSave()
	end

	function windowObj:Filter(query)
		self.FilterQuery = string.lower(query or "")
		for _, tab in ipairs(self.Tabs) do
			if tab.FilterSections then
				tab:FilterSections(self.FilterQuery)
			end
		end
	end

	filterBox:GetPropertyChangedSignal("Text"):Connect(function()
		windowObj:Filter(filterBox.Text)
	end)

	filterBox.Focused:Connect(function()
		TweenService:Create(filterStroke, FAST_TWEEN, { Color = windowObj.CurrentTheme.Accent }):Play()
	end)

	filterBox.FocusLost:Connect(function()
		TweenService:Create(filterStroke, FAST_TWEEN, { Color = windowObj.CurrentTheme.Stroke }):Play()
	end)

	function windowObj:Notify(cfg)
		cfg = cfg or {}
		local title = cfg.Title or "nocturne"
		local text = cfg.Description or cfg.Text or ""
		local duration = cfg.Duration or 3.5
		local accentColor = cfg.Color or self.CurrentTheme.Accent

		local card = Instance.new("CanvasGroup")
		card.Size = UDim2.new(1, 0, 0, 0)
		card.AutomaticSize = Enum.AutomaticSize.Y
		card.BackgroundColor3 = self.CurrentTheme.Secondary
		card.BorderSizePixel = 0
		card.GroupTransparency = 1
		card.ClipsDescendants = true
		card.Parent = notifHolder
		local cardStroke = createStroke(card, 1, self.CurrentTheme.Stroke, 0)
		self:BindTheme(card, "BackgroundColor3", "Secondary")
		self:BindTheme(cardStroke, "Color", "Stroke")

		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 7)
		pad.PaddingBottom = UDim.new(0, 8)
		pad.PaddingLeft = UDim.new(0, 10)
		pad.PaddingRight = UDim.new(0, 10)
		pad.Parent = card

		local innerLayout = Instance.new("UIListLayout")
		innerLayout.Padding = UDim.new(0, 4)
		innerLayout.SortOrder = Enum.SortOrder.LayoutOrder
		innerLayout.Parent = card

		local nTitle = Instance.new("TextLabel")
		nTitle.Size = UDim2.new(1, 0, 0, 14)
		nTitle.BackgroundTransparency = 1
		nTitle.Font = Enum.Font.Code
		nTitle.Text = title
		nTitle.TextColor3 = self.CurrentTheme.Text
		nTitle.TextSize = 12
		nTitle.TextXAlignment = Enum.TextXAlignment.Left
		nTitle.LayoutOrder = 1
		nTitle.Parent = card
		self:BindTheme(nTitle, "TextColor3", "Text")

		if text ~= "" then
			local nBody = Instance.new("TextLabel")
			nBody.Size = UDim2.new(1, 0, 0, 0)
			nBody.AutomaticSize = Enum.AutomaticSize.Y
			nBody.BackgroundTransparency = 1
			nBody.Font = Enum.Font.Code
			nBody.Text = text
			nBody.TextColor3 = self.CurrentTheme.SubText
			nBody.TextSize = 11
			nBody.TextWrapped = true
			nBody.TextXAlignment = Enum.TextXAlignment.Left
			nBody.LayoutOrder = 2
			nBody.Parent = card
			self:BindTheme(nBody, "TextColor3", "SubText")
		end

		local progressBg = Instance.new("Frame")
		progressBg.Size = UDim2.new(1, 0, 0, 2)
		progressBg.BackgroundColor3 = self.CurrentTheme.Tertiary
		progressBg.BorderSizePixel = 0
		progressBg.LayoutOrder = 3
		progressBg.Parent = card
		self:BindTheme(progressBg, "BackgroundColor3", "Tertiary")

		local progressFill = Instance.new("Frame")
		progressFill.Size = UDim2.fromScale(1, 1)
		progressFill.BackgroundColor3 = accentColor
		progressFill.BorderSizePixel = 0
		progressFill.Parent = progressBg

		TweenService:Create(card, NOTIF_TWEEN, { GroupTransparency = 0 }):Play()
		TweenService:Create(progressFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) }):Play()

		task.delay(duration, function()
			if card and card.Parent then
				local outTween = TweenService:Create(card, NOTIF_TWEEN, { GroupTransparency = 1 })
				outTween:Play()
				outTween.Completed:Connect(function()
					if card and card.Parent then
						card:Destroy()
					end
				end)
			end
		end)
	end

	function windowObj:Destroy()
		screenGui:Destroy()
	end

	windowObj:BindTheme(mainFrame, "BackgroundColor3", "Background")
	windowObj:BindTheme(strokeLayer1, "Color", "Accent")
	windowObj:BindTheme(strokeLayer2, "Color", "Accent")
	windowObj:BindTheme(header, "BackgroundColor3", "Secondary")
	windowObj:BindTheme(titleLabel, "TextColor3", "Text")
	windowObj:BindTheme(tabBottomLine, "BackgroundColor3", "Stroke")
	windowObj:BindTheme(filterBox, "BackgroundColor3", "Tertiary")
	windowObj:BindTheme(filterBox, "TextColor3", "Text")
	windowObj:BindTheme(filterBox, "PlaceholderColor3", "SubText")
	windowObj:BindTheme(filterStroke, "Color", "Stroke")
	windowObj:BindTheme(activeIndicator, "BackgroundColor3", "Accent")
	windowObj:BindTheme(tabIndicatorShadow, "Color", "Accent")
	windowObj:BindTheme(bodyFrame, "BackgroundColor3", "Secondary")
	windowObj:BindTheme(bodyStroke, "Color", "Stroke")

	UserInputService.InputBegan:Connect(function(input, gp)
		if gp then
			return
		end
		if input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode == windowObj.ToggleKey then
			windowObj:Toggle()
		end
	end)

	RunService.RenderStepped:Connect(function(dt)
		if windowObj.RGBEnabled then
			windowObj.RGBHue = (windowObj.RGBHue + dt * 0.2) % 1
			windowObj:SetAccent(Color3.fromHSV(windowObj.RGBHue, 1, 1))
		end
		for i = #windowObj.SpinningCursors, 1, -1 do
			local cursor = windowObj.SpinningCursors[i]
			if cursor and cursor.Parent then
				cursor.Rotation = (cursor.Rotation + dt * 180) % 360
			else
				table.remove(windowObj.SpinningCursors, i)
			end
		end
	end)

	function windowObj:SelectTab(tabRef)
		for _, item in ipairs(self.Tabs) do
			local isTarget = (item == tabRef)
			item.Page.Visible = isTarget
			item.Stroke.Color = if isTarget then self.CurrentTheme.Stroke else self.CurrentTheme.Background
			TweenService:Create(item.Button, FAST_TWEEN, {
				BackgroundColor3 = if isTarget then self.CurrentTheme.Tertiary else self.CurrentTheme.Background,
			}):Play()
			TweenService:Create(item.Label, FAST_TWEEN, {
				TextColor3 = if isTarget then self.CurrentTheme.Text else self.CurrentTheme.SubText,
			}):Play()
		end
		self.ActiveTab = tabRef
		if self.TabPosition == "Top" then
			local btnAbsPos = tabRef.Button.AbsolutePosition.X - tabContainer.AbsolutePosition.X
			local barWidth = math.max(32, tabRef.Button.AbsoluteSize.X * 0.55)
			local targetX = btnAbsPos + (tabRef.Button.AbsoluteSize.X - barWidth) / 2
			TweenService:Create(activeIndicator, FAST_TWEEN, {
				Position = UDim2.new(0, targetX, 1, -2),
				Size = UDim2.fromOffset(barWidth, 2),
			}):Play()
		else
			local btnAbsY = tabRef.Button.AbsolutePosition.Y - tabContainer.AbsolutePosition.Y
			local barHeight = math.max(14, tabRef.Button.AbsoluteSize.Y * 0.55)
			local targetY = btnAbsY + (tabRef.Button.AbsoluteSize.Y - barHeight) / 2
			TweenService:Create(activeIndicator, FAST_TWEEN, {
				Position = UDim2.new(1, -2, 0, targetY),
				Size = UDim2.fromOffset(2, barHeight),
			}):Play()
		end
	end

	windowObj:OnThemeChanged(function(theme)
		for _, item in ipairs(windowObj.Tabs) do
			local isTarget = (item == windowObj.ActiveTab)
			item.Stroke.Color = if isTarget then theme.Stroke else theme.Background
			item.Label.TextColor3 = if isTarget then theme.Text else theme.SubText
			item.Button.BackgroundColor3 = if isTarget then theme.Tertiary else theme.Background
		end
	end)

	function windowObj:AddTab(name, iconAssetId)
		local tabCount = #self.Tabs + 1
		local hasIcon = iconAssetId ~= nil and iconAssetId ~= ""

		local tabButton = Instance.new("TextButton")
		tabButton.Name = name .. "Tab"
		tabButton.Size = UDim2.fromOffset(88, 22)
		tabButton.BackgroundColor3 = self.CurrentTheme.Background
		tabButton.BorderSizePixel = 0
		tabButton.Selectable = false
		tabButton.Text = ""
		tabButton.AutoButtonColor = false
		tabButton.Parent = tabButtonsRow
		local tabStroke = createStroke(tabButton, 1, self.CurrentTheme.Background, 0)

		local tabIcon = nil
		if hasIcon then
			tabIcon = Instance.new("ImageLabel")
			tabIcon.Size = UDim2.fromOffset(12, 12)
			tabIcon.Position = UDim2.new(0, 6, 0.5, -6)
			tabIcon.BackgroundTransparency = 1
			tabIcon.BorderSizePixel = 0
			tabIcon.Image = iconAssetId
			tabIcon.ImageColor3 = self.CurrentTheme.Text
			tabIcon.Parent = tabButton
		end

		local tabLabel = Instance.new("TextLabel")
		tabLabel.Size = UDim2.new(1, hasIcon and -20 or 0, 1, 0)
		tabLabel.Position = UDim2.fromOffset(hasIcon and 16 or 0, 0)
		tabLabel.BackgroundTransparency = 1
		tabLabel.BorderSizePixel = 0
		tabLabel.Font = Enum.Font.Code
		tabLabel.Text = name
		tabLabel.TextColor3 = self.CurrentTheme.SubText
		tabLabel.TextSize = 12
		tabLabel.Parent = tabButton

		local scrollPage = Instance.new("ScrollingFrame")
		scrollPage.Name = name .. "Page"
		scrollPage.Size = UDim2.fromScale(1, 1)
		scrollPage.BackgroundTransparency = 1
		scrollPage.BorderSizePixel = 0
		scrollPage.ScrollBarThickness = 2
		scrollPage.ScrollBarImageColor3 = Color3.fromRGB(90, 90, 90)
		scrollPage.CanvasSize = UDim2.fromOffset(0, 0)
		scrollPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scrollPage.Visible = false
		scrollPage.Parent = pageHolder

		local columnsHolder = Instance.new("Frame")
		columnsHolder.Size = UDim2.new(1, -4, 0, 0)
		columnsHolder.AutomaticSize = Enum.AutomaticSize.Y
		columnsHolder.BackgroundTransparency = 1
		columnsHolder.BorderSizePixel = 0
		columnsHolder.Parent = scrollPage

		local leftCol = Instance.new("Frame")
		leftCol.Name = "LeftColumn"
		leftCol.Size = UDim2.new(0.5, -4, 0, 0)
		leftCol.AutomaticSize = Enum.AutomaticSize.Y
		leftCol.Position = UDim2.fromOffset(0, 0)
		leftCol.BackgroundTransparency = 1
		leftCol.BorderSizePixel = 0
		leftCol.Parent = columnsHolder

		local leftLayout = Instance.new("UIListLayout")
		leftLayout.Padding = UDim.new(0, 8)
		leftLayout.SortOrder = Enum.SortOrder.LayoutOrder
		leftLayout.Parent = leftCol

		local rightCol = Instance.new("Frame")
		rightCol.Name = "RightColumn"
		rightCol.Size = UDim2.new(0.5, -4, 0, 0)
		rightCol.AutomaticSize = Enum.AutomaticSize.Y
		rightCol.Position = UDim2.new(0.5, 4, 0, 0)
		rightCol.BackgroundTransparency = 1
		rightCol.BorderSizePixel = 0
		rightCol.Parent = columnsHolder

		local rightLayout = Instance.new("UIListLayout")
		rightLayout.Padding = UDim.new(0, 8)
		rightLayout.SortOrder = Enum.SortOrder.LayoutOrder
		rightLayout.Parent = rightCol

		local tabObj = {
			Name = name,
			Button = tabButton,
			Label = tabLabel,
			Icon = tabIcon,
			HasIcon = hasIcon,
			Stroke = tabStroke,
			Page = scrollPage,
			ColumnsHolder = columnsHolder,
			LeftColumn = leftCol,
			RightColumn = rightCol,
			Sections = {},
			Window = self,
			Order = tabCount,
		}

		function tabObj:SetIcon(assetId)
			if tabIcon then
				tabIcon.Image = assetId
			end
		end

		function tabObj:SetIconColor(color)
			if tabIcon then
				tabIcon.ImageColor3 = color
			end
		end

		function tabObj:FilterSections(query)
			local q = string.lower(query or "")
			for _, sec in ipairs(self.Sections) do
				if q == "" then
					sec.Card.Visible = true
				else
					local matched = string.find(string.lower(sec.Title), q, 1, true) ~= nil
					if not matched then
						for _, desc in ipairs(sec.Body:GetDescendants()) do
							if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and desc.Text ~= "" then
								if string.find(string.lower(desc.Text), q, 1, true) then
									matched = true
									break
								end
							end
						end
					end
					sec.Card.Visible = matched
				end
			end
		end

		table.insert(self.Tabs, tabObj)
		self:RefreshTabOrder()

		tabButton.MouseButton1Click:Connect(function()
			self:SelectTab(tabObj)
		end)

		local isSettings = string.lower(name) == "settings"
		if not isSettings then
			if not self.HasNonSettingsTab then
				self.HasNonSettingsTab = true
				task.defer(function()
					self:SelectTab(tabObj)
				end)
			end
		elseif #self.Tabs == 1 then
			task.defer(function()
				self:SelectTab(tabObj)
			end)
		end

		function tabObj:AddSection(title, columnSide, defaultExpanded, customIcon)
			local win = self.Window
			local secKey = name .. "/" .. title
			local defaultSide = if columnSide == "right" then "right" else "left"
			local defaultExp = if defaultExpanded == nil then true else defaultExpanded
			local savedSec = if win.LoadedConfigData and win.LoadedConfigData.Sections then win.LoadedConfigData.Sections[secKey] else nil
			local currentSide = if savedSec and savedSec.Column then savedSec.Column else defaultSide
			local expanded = if savedSec and savedSec.Expanded ~= nil then savedSec.Expanded else defaultExp
			local targetParent = if currentSide == "right" then rightCol else leftCol
			local initialOrder = #targetParent:GetChildren() * 10
			local flagCounts = {}

			local function makeFlag(cfgFlag, elemName)
				if cfgFlag then
					return cfgFlag
				end
				local base = secKey .. "/" .. (elemName or "item")
				flagCounts[base] = (flagCounts[base] or 0) + 1
				if flagCounts[base] == 1 then
					return base
				end
				return base .. "#" .. tostring(flagCounts[base])
			end

			local function registerControl(flag, getFn, setFn, defaultVal)
				win.ConfigRegistry[flag] = {
					get = getFn,
					set = setFn,
					reset = function()
						pcall(setFn, defaultVal)
					end,
				}
				if win.LoadedConfigData and win.LoadedConfigData.Controls and win.LoadedConfigData.Controls[flag] ~= nil then
					local savedVal = win.LoadedConfigData.Controls[flag]
					win.IsLoadingConfig = true
					if type(savedVal) == "table" and savedVal.__type == "Color3" then
						pcall(setFn, tableToColor(savedVal.value))
					elseif type(savedVal) == "table" and savedVal.__type == "KeyCode" then
						if Enum.KeyCode[savedVal.value] then
							pcall(setFn, Enum.KeyCode[savedVal.value])
						end
					else
						pcall(setFn, savedVal)
					end
					win.IsLoadingConfig = false
				end
			end

			local sectionCard = Instance.new("Frame")
			sectionCard.Name = title .. "Section"
			sectionCard.Size = UDim2.new(1, 0, 0, 26)
			sectionCard.AutomaticSize = Enum.AutomaticSize.Y
			sectionCard.BackgroundColor3 = win.CurrentTheme.Secondary
			sectionCard.BorderSizePixel = 0
			sectionCard.LayoutOrder = if savedSec and savedSec.Order then savedSec.Order else initialOrder
			sectionCard.Parent = targetParent
			roundify(sectionCard, 0)
			local sectionStroke = createStroke(sectionCard, 1, win.CurrentTheme.Stroke, 0)
			win:BindTheme(sectionCard, "BackgroundColor3", "Secondary")
			win:BindTheme(sectionStroke, "Color", "Stroke")

			local topAccent = Instance.new("Frame")
			topAccent.Name = "TopAccentLine"
			topAccent.Size = UDim2.new(1, 0, 0, 1)
			topAccent.Position = UDim2.fromOffset(0, 0)
			topAccent.BackgroundColor3 = win.CurrentTheme.Accent
			topAccent.BorderSizePixel = 0
			topAccent.ZIndex = 4
			topAccent.Parent = sectionCard
			win:BindTheme(topAccent, "BackgroundColor3", "Accent")

			local topAccentShadow = createShadow(topAccent, {
				BlurRadius = 6,
				Color = win.CurrentTheme.Accent,
				Enabled = win.GroupAccentGlow,
				Spread = UDim2.fromOffset(0, 1),
				Transparency = 0.35,
				ShowBehindParent = true,
				ZIndex = -1,
			})
			win:BindTheme(topAccentShadow, "Color", "Accent")
			table.insert(win.SectionShadows, topAccentShadow)

			local sectionLayout = Instance.new("UIListLayout")
			sectionLayout.SortOrder = Enum.SortOrder.LayoutOrder
			sectionLayout.Padding = UDim.new(0, 0)
			sectionLayout.Parent = sectionCard

			local headerBtn = Instance.new("TextButton")
			headerBtn.Size = UDim2.new(1, 0, 0, 24)
			headerBtn.BackgroundTransparency = 1
			headerBtn.BorderSizePixel = 0
			headerBtn.Selectable = false
			headerBtn.Text = ""
			headerBtn.AutoButtonColor = false
			headerBtn.LayoutOrder = 1
			headerBtn.Parent = sectionCard

			local sectionTitle = Instance.new("TextLabel")
			sectionTitle.Size = UDim2.new(1, -28, 1, 0)
			sectionTitle.Position = UDim2.fromOffset(8, 2)
			sectionTitle.BackgroundTransparency = 1
			sectionTitle.BorderSizePixel = 0
			sectionTitle.Font = Enum.Font.Code
			sectionTitle.Text = title
			sectionTitle.TextColor3 = win.CurrentTheme.Text
			sectionTitle.TextSize = 12
			sectionTitle.TextXAlignment = Enum.TextXAlignment.Left
			sectionTitle.Parent = headerBtn
			win:BindTheme(sectionTitle, "TextColor3", "Text")

			local toggleIcon = Instance.new("ImageLabel")
			toggleIcon.Size = UDim2.fromOffset(12, 12)
			toggleIcon.Position = UDim2.new(1, -18, 0.5, -6)
			toggleIcon.BackgroundTransparency = 1
			toggleIcon.BorderSizePixel = 0
			toggleIcon.Image = customIcon or win.SectionIcon
			toggleIcon.ImageColor3 = win.CurrentTheme.SubText
			toggleIcon.Rotation = if expanded then 180 else 0
			toggleIcon.Parent = headerBtn
			win:BindTheme(toggleIcon, "ImageColor3", "SubText")
			if not customIcon then
				table.insert(win.SectionIcons, toggleIcon)
			end

			local sectionBody = Instance.new("Frame")
			sectionBody.Size = UDim2.new(1, 0, 0, 0)
			sectionBody.AutomaticSize = Enum.AutomaticSize.Y
			sectionBody.BackgroundTransparency = 1
			sectionBody.BorderSizePixel = 0
			sectionBody.Visible = expanded
			sectionBody.LayoutOrder = 2
			sectionBody.Parent = sectionCard

			local bodyPad = Instance.new("UIPadding")
			bodyPad.PaddingLeft = UDim.new(0, 8)
			bodyPad.PaddingRight = UDim.new(0, 8)
			bodyPad.PaddingBottom = UDim.new(0, 8)
			bodyPad.PaddingTop = UDim.new(0, 2)
			bodyPad.Parent = sectionBody

			local bodyLayout = Instance.new("UIListLayout")
			bodyLayout.Padding = UDim.new(0, 6)
			bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
			bodyLayout.Parent = sectionBody

			local function setExpanded(state)
				expanded = state
				sectionBody.Visible = expanded
				TweenService:Create(toggleIcon, FAST_TWEEN, {
					Rotation = if expanded then 180 else 0,
				}):Play()
			end

			local detachedHost = nil
			local detachedRecord = nil
			local isDetached = false

			local function attachSection(colFrame, orderVal)
				isDetached = false
				if detachedRecord then
					for i, item in ipairs(win.DetachedWindows) do
						if item == detachedRecord then
							table.remove(win.DetachedWindows, i)
							break
						end
					end
					detachedRecord = nil
				end
				if detachedHost then
					local oldHost = detachedHost
					detachedHost = nil
					sectionCard.Parent = colFrame
					oldHost:Destroy()
				else
					sectionCard.Parent = colFrame
				end
				sectionCard.ZIndex = 1
				sectionCard.Position = UDim2.fromOffset(0, 0)
				sectionCard.Size = UDim2.new(1, 0, 0, 26)
				sectionCard.AutomaticSize = Enum.AutomaticSize.Y
				sectionCard.LayoutOrder = orderVal or 10
				currentSide = if colFrame == rightCol then "right" else "left"
			end

			win.SectionRegistry[secKey] = {
				getState = function()
					return {
						Column = currentSide,
						Order = sectionCard.LayoutOrder,
						Expanded = expanded,
					}
				end,
				applyState = function(st)
					if isDetached then
						attachSection(if st.Column == "right" then rightCol else leftCol, st.Order or 10)
					end
					if st.Column then
						currentSide = st.Column
						sectionCard.Parent = if currentSide == "right" then rightCol else leftCol
					end
					if st.Order then
						sectionCard.LayoutOrder = st.Order
					end
					if st.Expanded ~= nil then
						setExpanded(st.Expanded)
					end
				end,
				reset = function()
					attachSection(if defaultSide == "right" then rightCol else leftCol, initialOrder)
					setExpanded(defaultExp)
				end,
			}

			local secPressing = false
			local secDragging = false
			local secPressPos = Vector2.zero
			local secStartScreenPos = Vector2.zero
			local secStartLocalPos = Vector2.zero
			local placeholder = nil
			local targetColFrame = targetParent

			local function normalizeColumnOrders(colFrame)
				local items = {}
				for _, child in ipairs(colFrame:GetChildren()) do
					if child:IsA("Frame") and child ~= placeholder then
						table.insert(items, child)
					end
				end
				table.sort(items, function(a, b)
					return a.LayoutOrder < b.LayoutOrder
				end)
				for idx, item in ipairs(items) do
					item.LayoutOrder = idx * 10
				end
			end

			local function isInsideMainWindow(mouseX, mouseY)
				local mp = mainFrame.AbsolutePosition
				local ms = mainFrame.AbsoluteSize
				return mouseX >= mp.X and mouseX <= (mp.X + ms.X) and mouseY >= mp.Y and mouseY <= (mp.Y + ms.Y)
			end

			local function updatePlaceholderPlacement(mouseX, mouseY)
				local midX = columnsHolder.AbsolutePosition.X + columnsHolder.AbsoluteSize.X * 0.5
				targetColFrame = if mouseX < midX then leftCol else rightCol
				currentSide = if targetColFrame == rightCol then "right" else "left"
				if placeholder.Parent ~= targetColFrame then
					placeholder.Parent = targetColFrame
				end
				local siblings = {}
				for _, child in ipairs(targetColFrame:GetChildren()) do
					if child:IsA("Frame") and child ~= placeholder and child ~= sectionCard then
						table.insert(siblings, child)
					end
				end
				table.sort(siblings, function(a, b)
					return a.LayoutOrder < b.LayoutOrder
				end)
				local insertOrder = (#siblings + 1) * 10
				for idx, sib in ipairs(siblings) do
					local sibMidY = sib.AbsolutePosition.Y + sib.AbsoluteSize.Y * 0.5
					if mouseY < sibMidY then
						insertOrder = (idx * 10) - 5
						break
					end
				end
				placeholder.LayoutOrder = insertOrder
			end

			headerBtn.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then
					secPressing = true
					secDragging = false
					secPressPos = Vector2.new(input.Position.X, input.Position.Y)
					if isDetached and detachedHost then
						secStartScreenPos = Vector2.new(detachedHost.Position.X.Offset, detachedHost.Position.Y.Offset)
					else
						secStartLocalPos = sectionCard.AbsolutePosition - columnsHolder.AbsolutePosition
						secStartScreenPos = sectionCard.AbsolutePosition
					end
				end
			end)

			UserInputService.InputChanged:Connect(function(input)
				if not secPressing or input.UserInputType ~= Enum.UserInputType.MouseMovement then
					return
				end
				local mousePos = Vector2.new(input.Position.X, input.Position.Y)
				local delta = mousePos - secPressPos
				if not secDragging and delta.Magnitude > 6 then
					secDragging = true
					if not isDetached then
						local curSize = sectionCard.AbsoluteSize
						placeholder = Instance.new("Frame")
						placeholder.Size = UDim2.new(1, 0, 0, curSize.Y)
						placeholder.BackgroundColor3 = win.CurrentTheme.Tertiary
						placeholder.BackgroundTransparency = 0.5
						placeholder.BorderSizePixel = 0
						placeholder.LayoutOrder = sectionCard.LayoutOrder
						createStroke(placeholder, 1, win.CurrentTheme.Accent, 0.4)
						placeholder.Parent = sectionCard.Parent
						sectionCard.AutomaticSize = Enum.AutomaticSize.None
						sectionCard.Size = UDim2.fromOffset(curSize.X, curSize.Y)
						sectionCard.ZIndex = 20
						sectionStroke.Color = win.CurrentTheme.Accent
						sectionCard.Parent = columnsHolder
					else
						sectionStroke.Color = win.CurrentTheme.Accent
					end
				end
				if secDragging then
					if isDetached and detachedHost then
						detachedHost.Position = UDim2.fromOffset(secStartScreenPos.X + delta.X, secStartScreenPos.Y + delta.Y)
						if win.AllowDetach and isInsideMainWindow(mousePos.X, mousePos.Y) then
							if not placeholder then
								placeholder = Instance.new("Frame")
								placeholder.Size = UDim2.new(1, 0, 0, sectionCard.AbsoluteSize.Y)
								placeholder.BackgroundColor3 = win.CurrentTheme.Tertiary
								placeholder.BackgroundTransparency = 0.5
								placeholder.BorderSizePixel = 0
								createStroke(placeholder, 1, win.CurrentTheme.Accent, 0.4)
							end
							updatePlaceholderPlacement(mousePos.X, mousePos.Y)
						elseif placeholder then
							placeholder:Destroy()
							placeholder = nil
						end
					else
						sectionCard.Position = UDim2.fromOffset(secStartLocalPos.X + delta.X, secStartLocalPos.Y + delta.Y)
						if win.AllowDetach and not isInsideMainWindow(mousePos.X, mousePos.Y) then
							if placeholder then
								placeholder.Visible = false
							end
						else
							if placeholder then
								placeholder.Visible = true
							end
							updatePlaceholderPlacement(mousePos.X, mousePos.Y)
						end
					end
				end
			end)

			UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 and secPressing then
					secPressing = false
					if secDragging then
						secDragging = false
						local mousePos = Vector2.new(input.Position.X, input.Position.Y)
						sectionStroke.Color = win.CurrentTheme.Stroke
						if isDetached then
							if placeholder and isInsideMainWindow(mousePos.X, mousePos.Y) then
								local finalOrder = placeholder.LayoutOrder
								placeholder:Destroy()
								placeholder = nil
								attachSection(targetColFrame, finalOrder)
								normalizeColumnOrders(leftCol)
								normalizeColumnOrders(rightCol)
								win:ScheduleAutoSave()
							elseif placeholder then
								placeholder:Destroy()
								placeholder = nil
							end
						else
							if win.AllowDetach and not isInsideMainWindow(mousePos.X, mousePos.Y) then
								if placeholder then
									placeholder:Destroy()
									placeholder = nil
								end
								isDetached = true
								local cardW = sectionCard.AbsoluteSize.X + 12
								local cardH = sectionCard.AbsoluteSize.Y + 12
								detachedHost = Instance.new("CanvasGroup")
								detachedHost.Name = title .. "Detached"
								detachedHost.Size = UDim2.fromOffset(cardW, cardH)
								detachedHost.Position = UDim2.fromOffset(secStartScreenPos.X + (mousePos.X - secPressPos.X) - 6, secStartScreenPos.Y + (mousePos.Y - secPressPos.Y) - 6)
								detachedHost.BackgroundColor3 = win.CurrentTheme.Background
								detachedHost.BorderSizePixel = 0
								detachedHost.ClipsDescendants = true
								detachedHost.ZIndex = 30
								detachedHost.Parent = screenGui
								local dhStroke = createStroke(detachedHost, 1, win.CurrentTheme.Stroke, 0)
								win:BindTheme(detachedHost, "BackgroundColor3", "Background")
								win:BindTheme(dhStroke, "Color", "Stroke")
								createShadow(detachedHost, {
									BlurRadius = 18,
									Color = Color3.fromRGB(0, 0, 0),
									Spread = UDim2.fromOffset(2, 2),
									Offset = UDim2.fromOffset(0, 3),
									Transparency = 0.5,
									ShowBehindParent = true,
									ZIndex = -1,
								})
								local dhPad = Instance.new("UIPadding")
								dhPad.PaddingTop = UDim.new(0, 6)
								dhPad.PaddingBottom = UDim.new(0, 6)
								dhPad.PaddingLeft = UDim.new(0, 6)
								dhPad.PaddingRight = UDim.new(0, 6)
								dhPad.Parent = detachedHost
								sectionCard.Position = UDim2.fromOffset(0, 0)
								sectionCard.Size = UDim2.new(1, 0, 0, 26)
								sectionCard.AutomaticSize = Enum.AutomaticSize.Y
								sectionCard.ZIndex = 1
								sectionCard.Parent = detachedHost
								detachedRecord = { frame = detachedHost, w = cardW, h = cardH }
								table.insert(win.DetachedWindows, detachedRecord)
								sectionCard:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
									if isDetached and detachedHost and detachedHost.Parent then
										local newH = sectionCard.AbsoluteSize.Y + 12
										detachedRecord.h = newH
										if win.IsVisible then
											detachedHost.Size = UDim2.fromOffset(cardW, newH)
										end
									end
								end)
								normalizeColumnOrders(leftCol)
								normalizeColumnOrders(rightCol)
							else
								local finalOrder = if placeholder then placeholder.LayoutOrder else 10
								if placeholder then
									placeholder:Destroy()
									placeholder = nil
								end
								sectionCard.ZIndex = 1
								sectionCard.Position = UDim2.fromOffset(0, 0)
								sectionCard.Size = UDim2.new(1, 0, 0, 26)
								sectionCard.AutomaticSize = Enum.AutomaticSize.Y
								sectionCard.LayoutOrder = finalOrder
								sectionCard.Parent = targetColFrame
								normalizeColumnOrders(leftCol)
								normalizeColumnOrders(rightCol)
								win:ScheduleAutoSave()
							end
						end
					else
						setExpanded(not expanded)
						win:ScheduleAutoSave()
					end
				end
			end)

			local sectionObj = {
				Title = title,
				Card = sectionCard,
				Body = sectionBody,
				Window = win,
			}

			table.insert(tabObj.Sections, sectionObj)

			function sectionObj:SetIcon(assetId)
				toggleIcon.Image = assetId
			end

			function sectionObj:SetVisible(vis)
				sectionCard.Visible = vis
			end

			local function createColorPicker(parent, initialColor, callback)
				local h, s, v = Color3.toHSV(initialColor)
				local currentColor = initialColor

				local pickerDrawer = Instance.new("Frame")
				pickerDrawer.Size = UDim2.new(1, 0, 0, 0)
				pickerDrawer.AutomaticSize = Enum.AutomaticSize.Y
				pickerDrawer.BackgroundColor3 = win.CurrentTheme.Background
				pickerDrawer.BorderSizePixel = 0
				pickerDrawer.Visible = false
				pickerDrawer.Parent = parent
				local drawerStroke = createStroke(pickerDrawer, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(pickerDrawer, "BackgroundColor3", "Background")
				win:BindTheme(drawerStroke, "Color", "Stroke")

				local pickerPad = Instance.new("UIPadding")
				pickerPad.PaddingTop = UDim.new(0, 6)
				pickerPad.PaddingBottom = UDim.new(0, 6)
				pickerPad.PaddingLeft = UDim.new(0, 6)
				pickerPad.PaddingRight = UDim.new(0, 6)
				pickerPad.Parent = pickerDrawer

				local pickerLayout = Instance.new("UIListLayout")
				pickerLayout.Padding = UDim.new(0, 6)
				pickerLayout.SortOrder = Enum.SortOrder.LayoutOrder
				pickerLayout.Parent = pickerDrawer

				local svSquare = Instance.new("TextButton")
				svSquare.Size = UDim2.new(1, 0, 0, 90)
				svSquare.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
				svSquare.Text = ""
				svSquare.AutoButtonColor = false
				svSquare.BorderSizePixel = 0
				svSquare.Selectable = false
				svSquare.LayoutOrder = 1
				svSquare.ClipsDescendants = true
				svSquare.Parent = pickerDrawer
				local svStroke = createStroke(svSquare, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(svStroke, "Color", "Stroke")

				local svWhite = Instance.new("Frame")
				svWhite.Size = UDim2.fromScale(1, 1)
				svWhite.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				svWhite.BorderSizePixel = 0
				svWhite.Active = false
				svWhite.ZIndex = 2
				svWhite.Parent = svSquare

				local whiteGradient = Instance.new("UIGradient")
				whiteGradient.Rotation = 0
				whiteGradient.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
				whiteGradient.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 1),
				})
				whiteGradient.Parent = svWhite

				local svBlack = Instance.new("Frame")
				svBlack.Size = UDim2.fromScale(1, 1)
				svBlack.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
				svBlack.BorderSizePixel = 0
				svBlack.Active = false
				svBlack.ZIndex = 3
				svBlack.Parent = svSquare

				local blackGradient = Instance.new("UIGradient")
				blackGradient.Rotation = 90
				blackGradient.Color = ColorSequence.new(Color3.fromRGB(0, 0, 0))
				blackGradient.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(1, 0),
				})
				blackGradient.Parent = svBlack

				local svCursor = Instance.new("ImageLabel")
				svCursor.Size = UDim2.fromOffset(14, 14)
				svCursor.AnchorPoint = Vector2.new(0.5, 0.5)
				svCursor.BackgroundTransparency = 1
				svCursor.BorderSizePixel = 0
				svCursor.Image = "rbxassetid://93992148478224"
				svCursor.ImageColor3 = Color3.fromRGB(255, 255, 255)
				svCursor.ZIndex = 6
				svCursor.Parent = svSquare
				table.insert(win.SpinningCursors, svCursor)

				local hueBar = Instance.new("TextButton")
				hueBar.Size = UDim2.new(1, 0, 0, 12)
				hueBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				hueBar.Text = ""
				hueBar.AutoButtonColor = false
				hueBar.BorderSizePixel = 0
				hueBar.Selectable = false
				hueBar.LayoutOrder = 2
				hueBar.ClipsDescendants = true
				hueBar.Parent = pickerDrawer
				local hueStroke = createStroke(hueBar, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(hueStroke, "Color", "Stroke")

				local hueGradient = Instance.new("UIGradient")
				hueGradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 0, 0)),
					ColorSequenceKeypoint.new(0.167, Color3.fromRGB(255, 255, 0)),
					ColorSequenceKeypoint.new(0.333, Color3.fromRGB(0, 255, 0)),
					ColorSequenceKeypoint.new(0.500, Color3.fromRGB(0, 255, 255)),
					ColorSequenceKeypoint.new(0.667, Color3.fromRGB(0, 0, 255)),
					ColorSequenceKeypoint.new(0.833, Color3.fromRGB(255, 0, 255)),
					ColorSequenceKeypoint.new(1.000, Color3.fromRGB(255, 0, 0)),
				})
				hueGradient.Parent = hueBar

				local hueCursor = Instance.new("Frame")
				hueCursor.Size = UDim2.new(0, 4, 1, 0)
				hueCursor.AnchorPoint = Vector2.new(0.5, 0.5)
				hueCursor.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				hueCursor.BorderSizePixel = 0
				hueCursor.ZIndex = 5
				hueCursor.Parent = hueBar
				createStroke(hueCursor, 1, Color3.fromRGB(0, 0, 0), 0)

				local function applyVisuals(skipCallback)
					local c = Color3.fromHSV(h, s, v)
					currentColor = c
					svSquare.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
					svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
					hueCursor.Position = UDim2.new(h, 0, 0.5, 0)
					if not skipCallback and callback then
						callback(c)
					end
				end

				applyVisuals(true)

				local draggingSV = false
				local function updateSV(x, y)
					s = math.clamp((x - svSquare.AbsolutePosition.X) / math.max(1, svSquare.AbsoluteSize.X), 0, 1)
					v = math.clamp(1 - (y - svSquare.AbsolutePosition.Y) / math.max(1, svSquare.AbsoluteSize.Y), 0, 1)
					applyVisuals(false)
				end

				svSquare.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						draggingSV = true
						updateSV(input.Position.X, input.Position.Y)
					end
				end)

				local draggingHue = false
				local function updateHue(x)
					h = math.clamp((x - hueBar.AbsolutePosition.X) / math.max(1, hueBar.AbsoluteSize.X), 0, 1)
					applyVisuals(false)
				end

				hueBar.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						draggingHue = true
						updateHue(input.Position.X)
					end
				end)

				UserInputService.InputChanged:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement then
						if draggingSV then
							updateSV(input.Position.X, input.Position.Y)
						elseif draggingHue then
							updateHue(input.Position.X)
						end
					end
				end)

				UserInputService.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						if draggingSV or draggingHue then
							draggingSV = false
							draggingHue = false
							win:ScheduleAutoSave()
						end
					end
				end)

				local function setColor(newColor)
					h, s, v = Color3.toHSV(newColor)
					applyVisuals(false)
				end

				return pickerDrawer, setColor, function() return currentColor end
			end

			function sectionObj:AddToggle(cfg)
				local defaultVal = cfg.Default or false
				local state = defaultVal
				local open = false
				local flag = makeFlag(cfg.Flag, cfg.Name)

				local wrapper = Instance.new("Frame")
				wrapper.Size = UDim2.new(1, 0, 0, 18)
				wrapper.AutomaticSize = Enum.AutomaticSize.Y
				wrapper.BackgroundTransparency = 1
				wrapper.BorderSizePixel = 0
				wrapper.Parent = sectionBody

				local wrapLayout = Instance.new("UIListLayout")
				wrapLayout.Padding = UDim.new(0, 4)
				wrapLayout.SortOrder = Enum.SortOrder.LayoutOrder
				wrapLayout.Parent = wrapper

				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, 0, 0, 18)
				row.BackgroundTransparency = 1
				row.BorderSizePixel = 0
				row.LayoutOrder = 1
				row.Parent = wrapper

				local checkBtn = Instance.new("TextButton")
				checkBtn.Size = UDim2.fromOffset(12, 12)
				checkBtn.Position = UDim2.new(0, 0, 0.5, -6)
				checkBtn.BackgroundColor3 = if state then win.CurrentTheme.Accent else win.CurrentTheme.Tertiary
				checkBtn.BorderSizePixel = 0
				checkBtn.Selectable = false
				checkBtn.Text = ""
				checkBtn.AutoButtonColor = false
				checkBtn.Parent = row
				local boxStroke = createStroke(checkBtn, 1, if state then win.CurrentTheme.Accent else win.CurrentTheme.Stroke, 0)

				local checkGlow = createShadow(checkBtn, {
					BlurRadius = 9,
					Color = win.CurrentTheme.Accent,
					Enabled = state and win.ToggleGlowEnabled,
					Spread = UDim2.fromOffset(2, 2),
					Transparency = 0.3,
					ShowBehindParent = true,
					ZIndex = -1,
				})
				table.insert(win.ToggleShadows, { shadow = checkGlow, getState = function() return state end })

				local labelBtn = Instance.new("TextButton")
				labelBtn.Size = UDim2.new(1, -68, 1, 0)
				labelBtn.Position = UDim2.fromOffset(18, 0)
				labelBtn.BackgroundTransparency = 1
				labelBtn.BorderSizePixel = 0
				labelBtn.Selectable = false
				labelBtn.Font = Enum.Font.Code
				labelBtn.Text = cfg.Name
				labelBtn.TextColor3 = if state then win.CurrentTheme.Text else win.CurrentTheme.InactiveText
				labelBtn.TextSize = 12
				labelBtn.TextXAlignment = Enum.TextXAlignment.Left
				labelBtn.AutoButtonColor = false
				labelBtn.Parent = row

				local function refreshToggleVisuals()
					local theme = win.CurrentTheme
					checkGlow.Enabled = state and win.ToggleGlowEnabled
					checkGlow.Color = theme.Accent
					checkBtn.BackgroundColor3 = if state then theme.Accent else theme.Tertiary
					boxStroke.Color = if state then theme.Accent else theme.Stroke
					labelBtn.TextColor3 = if state then theme.Text else theme.InactiveText
				end

				win:OnThemeChanged(refreshToggleVisuals)

				local function applyState(newState)
					state = newState
					refreshToggleVisuals()
					if cfg.Callback then
						cfg.Callback(state)
					end
					win:ScheduleAutoSave()
				end

				if not cfg.NoSave then
					registerControl(flag, function() return state end, applyState, defaultVal)
				end

				checkBtn.MouseButton1Click:Connect(function()
					applyState(not state)
				end)

				labelBtn.MouseButton1Click:Connect(function()
					applyState(not state)
				end)

				if cfg.Keybind then
					local bindBtn = Instance.new("TextButton")
					bindBtn.Size = UDim2.fromOffset(36, 14)
					bindBtn.Position = UDim2.new(1, -36, 0.5, -7)
					bindBtn.BackgroundColor3 = win.CurrentTheme.Tertiary
					bindBtn.BorderSizePixel = 0
					bindBtn.Selectable = false
					bindBtn.Font = Enum.Font.Code
					bindBtn.Text = cfg.Keybind
					bindBtn.TextColor3 = win.CurrentTheme.Text
					bindBtn.TextSize = 10
					bindBtn.AutoButtonColor = false
					bindBtn.Parent = row
					local bindStroke = createStroke(bindBtn, 1, win.CurrentTheme.Stroke, 0)
					win:BindTheme(bindBtn, "BackgroundColor3", "Tertiary")
					win:BindTheme(bindBtn, "TextColor3", "Text")
					win:BindTheme(bindStroke, "Color", "Stroke")
					local waiting = false
					bindBtn.MouseButton1Click:Connect(function()
						waiting = true
						bindBtn.Text = "..."
					end)
					UserInputService.InputBegan:Connect(function(input, gp)
						if not waiting or gp then
							return
						end
						if input.KeyCode ~= Enum.KeyCode.Unknown then
							waiting = false
							bindBtn.Text = input.KeyCode.Name
							if cfg.KeybindCallback then
								cfg.KeybindCallback(input.KeyCode)
							end
							win:ScheduleAutoSave()
						elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
							waiting = false
							bindBtn.Text = "M2"
							win:ScheduleAutoSave()
						end
					end)
					if not cfg.NoSave then
						registerControl(flag .. "/keybind", function() return bindBtn.Text end, function(val)
							bindBtn.Text = val
						end, cfg.Keybind)
					end
				end

				if cfg.Color then
					local swatchBtn = Instance.new("TextButton")
					swatchBtn.Size = UDim2.fromOffset(22, 11)
					swatchBtn.Position = UDim2.new(1, -22, 0.5, -5)
					swatchBtn.BackgroundColor3 = cfg.Color
					swatchBtn.BorderSizePixel = 0
					swatchBtn.Selectable = false
					swatchBtn.Text = ""
					swatchBtn.AutoButtonColor = false
					swatchBtn.Parent = row
					local swatchStroke = createStroke(swatchBtn, 1, win.CurrentTheme.Stroke, 0)
					win:BindTheme(swatchStroke, "Color", "Stroke")
					local swGlow = createShadow(swatchBtn, {
						BlurRadius = 7,
						Color = cfg.Color,
						Enabled = win.ToggleGlowEnabled,
						Spread = UDim2.fromOffset(1, 1),
						Transparency = 0.45,
						ShowBehindParent = true,
						ZIndex = -1,
					})
					table.insert(win.ToggleShadows, { shadow = swGlow, getState = function() return true end })

					local pickerDrawer, setPickerColor, getPickerColor = createColorPicker(wrapper, cfg.Color, function(c)
						swatchBtn.BackgroundColor3 = c
						swGlow.Color = c
						if cfg.ColorCallback then
							cfg.ColorCallback(c)
						end
					end)
					pickerDrawer.LayoutOrder = 2

					if not cfg.NoSave then
						registerControl(flag .. "/color", getPickerColor, setPickerColor, cfg.Color)
					end

					swatchBtn.MouseButton1Click:Connect(function()
						open = not open
						pickerDrawer.Visible = open
					end)
				end

				return {
					Set = applyState,
					Get = function()
						return state
					end,
				}
			end

			function sectionObj:AddDropdown(cfg)
				local optionsList = cfg.Options or {}
				local defaultVal = cfg.Default or optionsList[1] or ""
				local selected = defaultVal
				local open = false
				local optionButtons = {}
				local flag = makeFlag(cfg.Flag, cfg.Name)

				local wrapper = Instance.new("Frame")
				wrapper.Size = UDim2.new(1, 0, 0, 36)
				wrapper.AutomaticSize = Enum.AutomaticSize.Y
				wrapper.BackgroundTransparency = 1
				wrapper.BorderSizePixel = 0
				wrapper.Parent = sectionBody

				local wrapLayout = Instance.new("UIListLayout")
				wrapLayout.SortOrder = Enum.SortOrder.LayoutOrder
				wrapLayout.Padding = UDim.new(0, 3)
				wrapLayout.Parent = wrapper

				local nameLabel = Instance.new("TextLabel")
				nameLabel.Size = UDim2.new(1, 0, 0, 14)
				nameLabel.BackgroundTransparency = 1
				nameLabel.BorderSizePixel = 0
				nameLabel.Font = Enum.Font.Code
				nameLabel.Text = cfg.Name
				nameLabel.TextColor3 = win.CurrentTheme.SubText
				nameLabel.TextSize = 11
				nameLabel.TextXAlignment = Enum.TextXAlignment.Left
				nameLabel.LayoutOrder = 1
				nameLabel.Parent = wrapper
				win:BindTheme(nameLabel, "TextColor3", "SubText")

				local trigger = Instance.new("TextButton")
				trigger.Size = UDim2.new(1, 0, 0, 20)
				trigger.BackgroundColor3 = win.CurrentTheme.Tertiary
				trigger.BorderSizePixel = 0
				trigger.Selectable = false
				trigger.Text = ""
				trigger.AutoButtonColor = false
				trigger.LayoutOrder = 2
				trigger.Parent = wrapper
				local triggerStroke = createStroke(trigger, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(trigger, "BackgroundColor3", "Tertiary")
				win:BindTheme(triggerStroke, "Color", "Stroke")

				local valueLabel = Instance.new("TextLabel")
				valueLabel.Size = UDim2.new(1, -24, 1, 0)
				valueLabel.Position = UDim2.fromOffset(6, 0)
				valueLabel.BackgroundTransparency = 1
				valueLabel.BorderSizePixel = 0
				valueLabel.Font = Enum.Font.Code
				valueLabel.Text = selected
				valueLabel.TextColor3 = win.CurrentTheme.Text
				valueLabel.TextSize = 11
				valueLabel.TextXAlignment = Enum.TextXAlignment.Left
				valueLabel.Parent = trigger
				win:BindTheme(valueLabel, "TextColor3", "Text")

				local plusLabel = Instance.new("TextLabel")
				plusLabel.Size = UDim2.fromOffset(16, 20)
				plusLabel.Position = UDim2.new(1, -18, 0, 0)
				plusLabel.BackgroundTransparency = 1
				plusLabel.BorderSizePixel = 0
				plusLabel.Font = Enum.Font.Code
				plusLabel.Text = "+"
				plusLabel.TextColor3 = win.CurrentTheme.SubText
				plusLabel.TextSize = 11
				plusLabel.Parent = trigger
				win:BindTheme(plusLabel, "TextColor3", "SubText")

				local listFrame = Instance.new("Frame")
				listFrame.Size = UDim2.new(1, 0, 0, 0)
				listFrame.BackgroundColor3 = win.CurrentTheme.Background
				listFrame.BorderSizePixel = 0
				listFrame.ClipsDescendants = true
				listFrame.Visible = false
				listFrame.LayoutOrder = 3
				listFrame.Parent = wrapper
				local listStroke = createStroke(listFrame, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(listFrame, "BackgroundColor3", "Background")
				win:BindTheme(listStroke, "Color", "Stroke")

				local listPad = Instance.new("UIPadding")
				listPad.PaddingTop = UDim.new(0, 2)
				listPad.PaddingBottom = UDim.new(0, 2)
				listPad.PaddingLeft = UDim.new(0, 2)
				listPad.PaddingRight = UDim.new(0, 2)
				listPad.Parent = listFrame

				local listLayout = Instance.new("UIListLayout")
				listLayout.Padding = UDim.new(0, 2)
				listLayout.Parent = listFrame

				local function getTargetHeight()
					return (#optionButtons * 20) + math.max(0, #optionButtons - 1) * 2 + 4
				end

				local function setDropdownOpen(shouldOpen)
					open = shouldOpen
					plusLabel.Text = if open then "-" else "+"
					if open then
						listFrame.Visible = true
						TweenService:Create(listFrame, SMOOTH_TWEEN, {
							Size = UDim2.new(1, 0, 0, getTargetHeight()),
						}):Play()
					else
						local closeTw = TweenService:Create(listFrame, SMOOTH_TWEEN, {
							Size = UDim2.new(1, 0, 0, 0),
						})
						closeTw:Play()
						closeTw.Completed:Connect(function()
							if not open then
								listFrame.Visible = false
							end
						end)
					end
				end

				local function refreshOptionColors()
					local theme = win.CurrentTheme
					for _, item in ipairs(optionButtons) do
						local active = (item.value == selected)
						item.btn.BackgroundColor3 = if active then theme.Tertiary else theme.Background
						item.btn.TextColor3 = if active then theme.Text else theme.InactiveText
					end
				end

				local function setSelected(val)
					selected = val
					valueLabel.Text = selected
					refreshOptionColors()
					if cfg.Callback then
						cfg.Callback(selected)
					end
					win:ScheduleAutoSave()
				end

				local function buildOptions(newList)
					for _, item in ipairs(optionButtons) do
						item.btn:Destroy()
					end
					table.clear(optionButtons)
					optionsList = newList or {}
					for _, opt in ipairs(optionsList) do
						local optBtn = Instance.new("TextButton")
						optBtn.Size = UDim2.new(1, 0, 0, 20)
						optBtn.BackgroundColor3 = if opt == selected then win.CurrentTheme.Tertiary else win.CurrentTheme.Background
						optBtn.BorderSizePixel = 0
						optBtn.Selectable = false
						optBtn.Font = Enum.Font.Code
						optBtn.Text = " " .. opt
						optBtn.TextColor3 = if opt == selected then win.CurrentTheme.Text else win.CurrentTheme.InactiveText
						optBtn.TextSize = 11
						optBtn.TextXAlignment = Enum.TextXAlignment.Left
						optBtn.AutoButtonColor = false
						optBtn.Parent = listFrame
						table.insert(optionButtons, { btn = optBtn, value = opt })
						optBtn.MouseEnter:Connect(function()
							if opt ~= selected then
								TweenService:Create(optBtn, FAST_TWEEN, {
									BackgroundColor3 = win.CurrentTheme.Tertiary,
								}):Play()
							end
						end)
						optBtn.MouseLeave:Connect(function()
							if opt ~= selected then
								TweenService:Create(optBtn, FAST_TWEEN, {
									BackgroundColor3 = win.CurrentTheme.Background,
								}):Play()
							end
						end)
						optBtn.MouseButton1Click:Connect(function()
							setDropdownOpen(false)
							setSelected(opt)
						end)
					end
				end

				buildOptions(optionsList)
				win:OnThemeChanged(refreshOptionColors)

				if not cfg.NoSave then
					registerControl(flag, function() return selected end, setSelected, defaultVal)
				end

				trigger.MouseButton1Click:Connect(function()
					setDropdownOpen(not open)
				end)

				return {
					Set = setSelected,
					Get = function()
						return selected
					end,
					Refresh = buildOptions,
				}
			end

			function sectionObj:AddMultiDropdown(cfg)
				local optionsList = cfg.Options or {}
				local defaultSet = {}
				if cfg.Default then
					for _, v in ipairs(cfg.Default) do
						defaultSet[v] = true
					end
				end
				local selectedSet = cloneTable(defaultSet)
				local open = false
				local optionButtons = {}
				local flag = makeFlag(cfg.Flag, cfg.Name)

				local wrapper = Instance.new("Frame")
				wrapper.Size = UDim2.new(1, 0, 0, 36)
				wrapper.AutomaticSize = Enum.AutomaticSize.Y
				wrapper.BackgroundTransparency = 1
				wrapper.BorderSizePixel = 0
				wrapper.Parent = sectionBody

				local wrapLayout = Instance.new("UIListLayout")
				wrapLayout.SortOrder = Enum.SortOrder.LayoutOrder
				wrapLayout.Padding = UDim.new(0, 3)
				wrapLayout.Parent = wrapper

				local nameLabel = Instance.new("TextLabel")
				nameLabel.Size = UDim2.new(1, 0, 0, 14)
				nameLabel.BackgroundTransparency = 1
				nameLabel.BorderSizePixel = 0
				nameLabel.Font = Enum.Font.Code
				nameLabel.Text = cfg.Name
				nameLabel.TextColor3 = win.CurrentTheme.SubText
				nameLabel.TextSize = 11
				nameLabel.TextXAlignment = Enum.TextXAlignment.Left
				nameLabel.LayoutOrder = 1
				nameLabel.Parent = wrapper
				win:BindTheme(nameLabel, "TextColor3", "SubText")

				local trigger = Instance.new("TextButton")
				trigger.Size = UDim2.new(1, 0, 0, 20)
				trigger.BackgroundColor3 = win.CurrentTheme.Tertiary
				trigger.BorderSizePixel = 0
				trigger.Selectable = false
				trigger.Text = ""
				trigger.AutoButtonColor = false
				trigger.LayoutOrder = 2
				trigger.Parent = wrapper
				local triggerStroke = createStroke(trigger, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(trigger, "BackgroundColor3", "Tertiary")
				win:BindTheme(triggerStroke, "Color", "Stroke")

				local function formatSelected()
					local list = {}
					for _, opt in ipairs(optionsList) do
						if selectedSet[opt] then
							table.insert(list, opt)
						end
					end
					if #list == 0 then
						return "None"
					end
					return table.concat(list, ", ")
				end

				local valueLabel = Instance.new("TextLabel")
				valueLabel.Size = UDim2.new(1, -24, 1, 0)
				valueLabel.Position = UDim2.fromOffset(6, 0)
				valueLabel.BackgroundTransparency = 1
				valueLabel.BorderSizePixel = 0
				valueLabel.Font = Enum.Font.Code
				valueLabel.Text = formatSelected()
				valueLabel.TextTruncate = Enum.TextTruncate.AtEnd
				valueLabel.TextColor3 = win.CurrentTheme.Text
				valueLabel.TextSize = 11
				valueLabel.TextXAlignment = Enum.TextXAlignment.Left
				valueLabel.Parent = trigger
				win:BindTheme(valueLabel, "TextColor3", "Text")

				local plusLabel = Instance.new("TextLabel")
				plusLabel.Size = UDim2.fromOffset(16, 20)
				plusLabel.Position = UDim2.new(1, -18, 0, 0)
				plusLabel.BackgroundTransparency = 1
				plusLabel.BorderSizePixel = 0
				plusLabel.Font = Enum.Font.Code
				plusLabel.Text = "+"
				plusLabel.TextColor3 = win.CurrentTheme.SubText
				plusLabel.TextSize = 11
				plusLabel.Parent = trigger
				win:BindTheme(plusLabel, "TextColor3", "SubText")

				local listFrame = Instance.new("Frame")
				listFrame.Size = UDim2.new(1, 0, 0, 0)
				listFrame.BackgroundColor3 = win.CurrentTheme.Background
				listFrame.BorderSizePixel = 0
				listFrame.ClipsDescendants = true
				listFrame.Visible = false
				listFrame.LayoutOrder = 3
				listFrame.Parent = wrapper
				local listStroke = createStroke(listFrame, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(listFrame, "BackgroundColor3", "Background")
				win:BindTheme(listStroke, "Color", "Stroke")

				local listPad = Instance.new("UIPadding")
				listPad.PaddingTop = UDim.new(0, 2)
				listPad.PaddingBottom = UDim.new(0, 2)
				listPad.PaddingLeft = UDim.new(0, 2)
				listPad.PaddingRight = UDim.new(0, 2)
				listPad.Parent = listFrame

				local listLayout = Instance.new("UIListLayout")
				listLayout.Padding = UDim.new(0, 2)
				listLayout.Parent = listFrame

				local function getTargetHeight()
					return (#optionButtons * 20) + math.max(0, #optionButtons - 1) * 2 + 4
				end

				local function setDropdownOpen(shouldOpen)
					open = shouldOpen
					plusLabel.Text = if open then "-" else "+"
					if open then
						listFrame.Visible = true
						TweenService:Create(listFrame, SMOOTH_TWEEN, {
							Size = UDim2.new(1, 0, 0, getTargetHeight()),
						}):Play()
					else
						local closeTw = TweenService:Create(listFrame, SMOOTH_TWEEN, {
							Size = UDim2.new(1, 0, 0, 0),
						})
						closeTw:Play()
						closeTw.Completed:Connect(function()
							if not open then
								listFrame.Visible = false
							end
						end)
					end
				end

				local function refreshColors()
					local theme = win.CurrentTheme
					for _, item in ipairs(optionButtons) do
						local active = selectedSet[item.value] == true
						item.btn.BackgroundColor3 = if active then theme.Tertiary else theme.Background
						item.btn.TextColor3 = if active then theme.Text else theme.InactiveText
					end
				end

				local function getSelectedList()
					local list = {}
					for _, opt in ipairs(optionsList) do
						if selectedSet[opt] then
							table.insert(list, opt)
						end
					end
					return list
				end

				for _, opt in ipairs(optionsList) do
					local optBtn = Instance.new("TextButton")
					optBtn.Size = UDim2.new(1, 0, 0, 20)
					optBtn.BackgroundColor3 = if selectedSet[opt] then win.CurrentTheme.Tertiary else win.CurrentTheme.Background
					optBtn.BorderSizePixel = 0
					optBtn.Selectable = false
					optBtn.Font = Enum.Font.Code
					optBtn.Text = " " .. opt
					optBtn.TextColor3 = if selectedSet[opt] then win.CurrentTheme.Text else win.CurrentTheme.InactiveText
					optBtn.TextSize = 11
					optBtn.TextXAlignment = Enum.TextXAlignment.Left
					optBtn.AutoButtonColor = false
					optBtn.Parent = listFrame

					table.insert(optionButtons, { btn = optBtn, value = opt })

					optBtn.MouseEnter:Connect(function()
						if not selectedSet[opt] then
							TweenService:Create(optBtn, FAST_TWEEN, {
								BackgroundColor3 = win.CurrentTheme.Tertiary,
							}):Play()
						end
					end)

					optBtn.MouseLeave:Connect(function()
						if not selectedSet[opt] then
							TweenService:Create(optBtn, FAST_TWEEN, {
								BackgroundColor3 = win.CurrentTheme.Background,
							}):Play()
						end
					end)

					optBtn.MouseButton1Click:Connect(function()
						selectedSet[opt] = (not selectedSet[opt]) or nil
						valueLabel.Text = formatSelected()
						refreshColors()
						if cfg.Callback then
							cfg.Callback(getSelectedList())
						end
						win:ScheduleAutoSave()
					end)
				end

				win:OnThemeChanged(refreshColors)

				local function setSelected(newSet)
					selectedSet = {}
					if type(newSet) == "table" then
						for _, v in ipairs(newSet) do
							selectedSet[v] = true
						end
					end
					valueLabel.Text = formatSelected()
					refreshColors()
					if cfg.Callback then
						cfg.Callback(getSelectedList())
					end
					win:ScheduleAutoSave()
				end

				if not cfg.NoSave then
					registerControl(flag, getSelectedList, setSelected, cfg.Default)
				end

				trigger.MouseButton1Click:Connect(function()
					setDropdownOpen(not open)
				end)

				return {
					Set = setSelected,
					Get = getSelectedList,
				}
			end

			function sectionObj:AddSlider(cfg)
				local minVal = cfg.Min or 0
				local maxVal = cfg.Max or 100
				local defaultVal = math.clamp(cfg.Default or minVal, minVal, maxVal)
				local rounding = cfg.Rounding or 1
				local suffix = cfg.Suffix or ""
				local value = defaultVal
				local flag = makeFlag(cfg.Flag, cfg.Name)

				local wrapper = Instance.new("Frame")
				wrapper.Size = UDim2.new(1, 0, 0, 32)
				wrapper.AutomaticSize = Enum.AutomaticSize.Y
				wrapper.BackgroundTransparency = 1
				wrapper.BorderSizePixel = 0
				wrapper.Parent = sectionBody

				local wrapLayout = Instance.new("UIListLayout")
				wrapLayout.SortOrder = Enum.SortOrder.LayoutOrder
				wrapLayout.Padding = UDim.new(0, 4)
				wrapLayout.Parent = wrapper

				local headerRow = Instance.new("Frame")
				headerRow.Size = UDim2.new(1, 0, 0, 14)
				headerRow.BackgroundTransparency = 1
				headerRow.BorderSizePixel = 0
				headerRow.LayoutOrder = 1
				headerRow.Parent = wrapper

				local nameLabel = Instance.new("TextLabel")
				nameLabel.Size = UDim2.new(1, -60, 1, 0)
				nameLabel.BackgroundTransparency = 1
				nameLabel.Font = Enum.Font.Code
				nameLabel.Text = cfg.Name
				nameLabel.TextColor3 = win.CurrentTheme.InactiveText
				nameLabel.TextSize = 12
				nameLabel.TextXAlignment = Enum.TextXAlignment.Left
				nameLabel.Parent = headerRow
				win:BindTheme(nameLabel, "TextColor3", "InactiveText")

				local valueLabel = Instance.new("TextLabel")
				valueLabel.Size = UDim2.fromOffset(60, 14)
				valueLabel.Position = UDim2.new(1, -60, 0, 0)
				valueLabel.BackgroundTransparency = 1
				valueLabel.Font = Enum.Font.Code
				valueLabel.Text = tostring(value) .. suffix
				valueLabel.TextColor3 = win.CurrentTheme.Text
				valueLabel.TextSize = 11
				valueLabel.TextXAlignment = Enum.TextXAlignment.Right
				valueLabel.Parent = headerRow
				win:BindTheme(valueLabel, "TextColor3", "Text")

				local sliderBg = Instance.new("Frame")
				sliderBg.Size = UDim2.new(1, 0, 0, 8)
				sliderBg.BackgroundColor3 = win.CurrentTheme.Tertiary
				sliderBg.BorderSizePixel = 0
				sliderBg.LayoutOrder = 2
				sliderBg.Parent = wrapper
				local bgStroke = createStroke(sliderBg, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(sliderBg, "BackgroundColor3", "Tertiary")
				win:BindTheme(bgStroke, "Color", "Stroke")

				local fill = Instance.new("Frame")
				fill.Size = UDim2.new((value - minVal) / (maxVal - minVal), 0, 1, 0)
				fill.BackgroundColor3 = win.CurrentTheme.Accent
				fill.BorderSizePixel = 0
				fill.Parent = sliderBg
				win:BindTheme(fill, "BackgroundColor3", "Accent")

				local fillGlow = createShadow(fill, {
					BlurRadius = 6,
					Color = win.CurrentTheme.Accent,
					Enabled = win.ToggleGlowEnabled,
					Spread = UDim2.fromOffset(1, 1),
					Transparency = 0.4,
					ShowBehindParent = true,
					ZIndex = -1,
				})
				win:BindTheme(fillGlow, "Color", "Accent")

				local sliderBtn = Instance.new("TextButton")
				sliderBtn.Size = UDim2.fromScale(1, 1)
				sliderBtn.BackgroundTransparency = 1
				sliderBtn.Text = ""
				sliderBtn.AutoButtonColor = false
				sliderBtn.Parent = sliderBg

				local draggingSlider = false

				local function updateFromMouse(x)
					local rel = math.clamp((x - sliderBg.AbsolutePosition.X) / math.max(1, sliderBg.AbsoluteSize.X), 0, 1)
					local raw = minVal + (maxVal - minVal) * rel
					local rounded = math.floor(raw / rounding + 0.5) * rounding
					rounded = math.clamp(rounded, minVal, maxVal)
					value = rounded
					fill.Size = UDim2.new((value - minVal) / (maxVal - minVal), 0, 1, 0)
					valueLabel.Text = tostring(value) .. suffix
					if cfg.Callback then
						cfg.Callback(value)
					end
				end

				sliderBtn.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						draggingSlider = true
						updateFromMouse(input.Position.X)
					end
				end)

				UserInputService.InputChanged:Connect(function(input)
					if draggingSlider and input.UserInputType == Enum.UserInputType.MouseMovement then
						updateFromMouse(input.Position.X)
					end
				end)

				UserInputService.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 and draggingSlider then
						draggingSlider = false
						win:ScheduleAutoSave()
					end
				end)

				local function setValue(v)
					value = math.clamp(tonumber(v) or minVal, minVal, maxVal)
					fill.Size = UDim2.new((value - minVal) / (maxVal - minVal), 0, 1, 0)
					valueLabel.Text = tostring(value) .. suffix
					if cfg.Callback then
						cfg.Callback(value)
					end
					win:ScheduleAutoSave()
				end

				if not cfg.NoSave then
					registerControl(flag, function() return value end, setValue, defaultVal)
				end

				return {
					Set = setValue,
					Get = function() return value end,
				}
			end

			function sectionObj:AddButton(cfg)
				local wrapper = Instance.new("TextButton")
				wrapper.Size = UDim2.new(1, 0, 0, 22)
				wrapper.BackgroundColor3 = win.CurrentTheme.Tertiary
				wrapper.BorderSizePixel = 0
				wrapper.Selectable = false
				wrapper.Font = Enum.Font.Code
				wrapper.Text = cfg.Name
				wrapper.TextColor3 = win.CurrentTheme.Text
				wrapper.TextSize = 12
				wrapper.AutoButtonColor = false
				wrapper.Parent = sectionBody
				local stroke = createStroke(wrapper, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(wrapper, "BackgroundColor3", "Tertiary")
				win:BindTheme(wrapper, "TextColor3", "Text")
				win:BindTheme(stroke, "Color", "Stroke")

				wrapper.MouseEnter:Connect(function()
					TweenService:Create(wrapper, FAST_TWEEN, {
						BackgroundColor3 = win.CurrentTheme.Background,
					}):Play()
				end)

				wrapper.MouseLeave:Connect(function()
					TweenService:Create(wrapper, FAST_TWEEN, {
						BackgroundColor3 = win.CurrentTheme.Tertiary,
					}):Play()
				end)

				wrapper.MouseButton1Click:Connect(function()
					if cfg.Callback then
						cfg.Callback()
					end
				end)

				return {
					SetText = function(t)
						wrapper.Text = t
					end,
				}
			end

			function sectionObj:AddTextbox(cfg)
				local defaultVal = cfg.Default or ""
				local value = defaultVal
				local flag = makeFlag(cfg.Flag, cfg.Name)

				local wrapper = Instance.new("Frame")
				wrapper.Size = UDim2.new(1, 0, 0, 36)
				wrapper.AutomaticSize = Enum.AutomaticSize.Y
				wrapper.BackgroundTransparency = 1
				wrapper.BorderSizePixel = 0
				wrapper.Parent = sectionBody

				local wrapLayout = Instance.new("UIListLayout")
				wrapLayout.SortOrder = Enum.SortOrder.LayoutOrder
				wrapLayout.Padding = UDim.new(0, 3)
				wrapLayout.Parent = wrapper

				local nameLabel = Instance.new("TextLabel")
				nameLabel.Size = UDim2.new(1, 0, 0, 14)
				nameLabel.BackgroundTransparency = 1
				nameLabel.BorderSizePixel = 0
				nameLabel.Font = Enum.Font.Code
				nameLabel.Text = cfg.Name
				nameLabel.TextColor3 = win.CurrentTheme.SubText
				nameLabel.TextSize = 11
				nameLabel.TextXAlignment = Enum.TextXAlignment.Left
				nameLabel.LayoutOrder = 1
				nameLabel.Parent = wrapper
				win:BindTheme(nameLabel, "TextColor3", "SubText")

				local textBox = Instance.new("TextBox")
				textBox.Size = UDim2.new(1, 0, 0, 20)
				textBox.BackgroundColor3 = win.CurrentTheme.Tertiary
				textBox.BorderSizePixel = 0
				textBox.Font = Enum.Font.Code
				textBox.Text = value
				textBox.PlaceholderText = cfg.Placeholder or ""
				textBox.PlaceholderColor3 = win.CurrentTheme.SubText
				textBox.TextColor3 = win.CurrentTheme.Text
				textBox.TextSize = 11
				textBox.TextXAlignment = Enum.TextXAlignment.Left
				textBox.ClearTextOnFocus = false
				textBox.LayoutOrder = 2
				textBox.Parent = wrapper
				local textStroke = createStroke(textBox, 1, win.CurrentTheme.Stroke, 0)
				local textPad = Instance.new("UIPadding")
				textPad.PaddingLeft = UDim.new(0, 6)
				textPad.PaddingRight = UDim.new(0, 6)
				textPad.Parent = textBox
				win:BindTheme(textBox, "BackgroundColor3", "Tertiary")
				win:BindTheme(textBox, "TextColor3", "Text")
				win:BindTheme(textStroke, "Color", "Stroke")

				local function setValue(v)
					v = tostring(v or "")
					if cfg.Numeric then
						v = v:gsub("[^%d%.%-]", "")
					end
					value = v
					if textBox.Text ~= v then
						textBox.Text = v
					end
					if cfg.Callback then
						cfg.Callback(v)
					end
					win:ScheduleAutoSave()
				end

				textBox:GetPropertyChangedSignal("Text"):Connect(function()
					if textBox.Text ~= value then
						setValue(textBox.Text)
					end
				end)

				textBox.Focused:Connect(function()
					TweenService:Create(textStroke, FAST_TWEEN, { Color = win.CurrentTheme.Accent }):Play()
				end)

				textBox.FocusLost:Connect(function()
					TweenService:Create(textStroke, FAST_TWEEN, { Color = win.CurrentTheme.Stroke }):Play()
				end)

				if not cfg.NoSave then
					registerControl(flag, function() return value end, setValue, defaultVal)
				end

				return {
					Set = setValue,
					Get = function() return value end,
					TextBox = textBox,
				}
			end

			function sectionObj:AddLabel(cfg)
				local label = Instance.new("TextLabel")
				label.Size = UDim2.new(1, 0, 0, 16)
				label.AutomaticSize = Enum.AutomaticSize.Y
				label.BackgroundTransparency = 1
				label.BorderSizePixel = 0
				label.Font = Enum.Font.Code
				label.Text = cfg.Text or cfg.Name or ""
				label.TextColor3 = win.CurrentTheme.SubText
				label.TextSize = cfg.TextSize or 11
				label.TextWrapped = true
				label.TextXAlignment = Enum.TextXAlignment.Left
				label.Parent = sectionBody
				win:BindTheme(label, "TextColor3", "SubText")

				return {
					SetText = function(t)
						label.Text = t
					end,
				}
			end

			function sectionObj:AddKeybind(cfg)
				local defaultKey = cfg.Default
				if type(defaultKey) == "string" then
					defaultKey = Enum.KeyCode[defaultKey] or Enum.KeyCode.Unknown
				end
				defaultKey = defaultKey or Enum.KeyCode.Unknown
				local currentKey = defaultKey
				local flag = makeFlag(cfg.Flag, cfg.Name)

				local wrapper = Instance.new("Frame")
				wrapper.Size = UDim2.new(1, 0, 0, 18)
				wrapper.BackgroundTransparency = 1
				wrapper.BorderSizePixel = 0
				wrapper.Parent = sectionBody

				local label = Instance.new("TextLabel")
				label.Size = UDim2.new(1, -80, 1, 0)
				label.BackgroundTransparency = 1
				label.Font = Enum.Font.Code
				label.Text = cfg.Name
				label.TextColor3 = win.CurrentTheme.InactiveText
				label.TextSize = 12
				label.TextXAlignment = Enum.TextXAlignment.Left
				label.Parent = wrapper
				win:BindTheme(label, "TextColor3", "InactiveText")

				local bindBtn = Instance.new("TextButton")
				bindBtn.Size = UDim2.fromOffset(70, 16)
				bindBtn.Position = UDim2.new(1, -70, 0.5, -8)
				bindBtn.BackgroundColor3 = win.CurrentTheme.Tertiary
				bindBtn.BorderSizePixel = 0
				bindBtn.Font = Enum.Font.Code
				bindBtn.Text = currentKey.Name
				bindBtn.TextColor3 = win.CurrentTheme.Text
				bindBtn.TextSize = 10
				bindBtn.AutoButtonColor = false
				bindBtn.Parent = wrapper
				local stroke = createStroke(bindBtn, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(bindBtn, "BackgroundColor3", "Tertiary")
				win:BindTheme(bindBtn, "TextColor3", "Text")
				win:BindTheme(stroke, "Color", "Stroke")

				local waiting = false

				local function setKey(key)
					currentKey = key
					bindBtn.Text = key.Name
					if cfg.Callback then
						cfg.Callback(key)
					end
					win:ScheduleAutoSave()
				end

				bindBtn.MouseButton1Click:Connect(function()
					waiting = true
					bindBtn.Text = "..."
				end)

				UserInputService.InputBegan:Connect(function(input, gp)
					if not waiting or gp then
						return
					end
					if input.KeyCode ~= Enum.KeyCode.Unknown then
						waiting = false
						setKey(input.KeyCode)
					end
				end)

				if not cfg.NoSave then
					registerControl(flag, function() return currentKey.Name end, function(val)
						if type(val) == "string" and Enum.KeyCode[val] then
							setKey(Enum.KeyCode[val])
						end
					end, defaultKey.Name)
				end

				return {
					Set = setKey,
					Get = function() return currentKey end,
				}
			end

			function sectionObj:AddColorPicker(cfg)
				local defaultColor = cfg.Default or Color3.fromRGB(255, 255, 255)
				local open = false
				local flag = makeFlag(cfg.Flag, cfg.Name)

				local wrapper = Instance.new("Frame")
				wrapper.Size = UDim2.new(1, 0, 0, 18)
				wrapper.AutomaticSize = Enum.AutomaticSize.Y
				wrapper.BackgroundTransparency = 1
				wrapper.BorderSizePixel = 0
				wrapper.Parent = sectionBody

				local wrapLayout = Instance.new("UIListLayout")
				wrapLayout.SortOrder = Enum.SortOrder.LayoutOrder
				wrapLayout.Padding = UDim.new(0, 4)
				wrapLayout.Parent = wrapper

				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, 0, 0, 18)
				row.BackgroundTransparency = 1
				row.BorderSizePixel = 0
				row.LayoutOrder = 1
				row.Parent = wrapper

				local labelBtn = Instance.new("TextButton")
				labelBtn.Size = UDim2.new(1, -50, 1, 0)
				labelBtn.BackgroundTransparency = 1
				labelBtn.Font = Enum.Font.Code
				labelBtn.Text = cfg.Name
				labelBtn.TextColor3 = win.CurrentTheme.InactiveText
				labelBtn.TextSize = 12
				labelBtn.TextXAlignment = Enum.TextXAlignment.Left
				labelBtn.AutoButtonColor = false
				labelBtn.Parent = row
				win:BindTheme(labelBtn, "TextColor3", "InactiveText")

				local swatchBtn = Instance.new("TextButton")
				swatchBtn.Size = UDim2.fromOffset(22, 11)
				swatchBtn.Position = UDim2.new(1, -22, 0.5, -5)
				swatchBtn.BackgroundColor3 = defaultColor
				swatchBtn.BorderSizePixel = 0
				swatchBtn.Text = ""
				swatchBtn.AutoButtonColor = false
				swatchBtn.Parent = row
				local stroke = createStroke(swatchBtn, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(stroke, "Color", "Stroke")

				local glow = createShadow(swatchBtn, {
					BlurRadius = 7,
					Color = defaultColor,
					Enabled = win.ToggleGlowEnabled,
					Spread = UDim2.fromOffset(1, 1),
					Transparency = 0.45,
					ShowBehindParent = true,
					ZIndex = -1,
				})

				local pickerDrawer, setPickerColor, getPickerColor = createColorPicker(wrapper, defaultColor, function(c)
					swatchBtn.BackgroundColor3 = c
					glow.Color = c
					if cfg.Callback then
						cfg.Callback(c)
					end
				end)
				pickerDrawer.LayoutOrder = 2

				swatchBtn.MouseButton1Click:Connect(function()
					open = not open
					pickerDrawer.Visible = open
				end)

				if not cfg.NoSave then
					registerControl(flag, getPickerColor, setPickerColor, defaultColor)
				end

				return {
					Set = setPickerColor,
					Get = getPickerColor,
				}
			end

			for methodName, builder in pairs(Library.CustomElements) do
				if not sectionObj[methodName] then
					sectionObj[methodName] = builder
				end
			end

			return sectionObj
		end

		return tabObj
	end

	local function buildSettingsTab()
		local settingsTab = windowObj:AddTab("Settings", options.SettingsTabIcon or "rbxassetid://134271374549103")
		windowObj.SettingsTabIcon = settingsTab.Icon

		local appearance = settingsTab:AddSection("Appearance", "left", true)

		local themeNames = {}
		for themeName in pairs(Themes) do
			table.insert(themeNames, themeName)
		end
		table.sort(themeNames)

		appearance:AddDropdown({
			Name = "Theme",
			Options = themeNames,
			Default = windowObj.ThemeName,
			Flag = "Settings/Theme",
			Callback = function(v)
				windowObj:SetTheme(v)
			end,
		})

		appearance:AddColorPicker({
			Name = "Accent",
			Default = windowObj.CurrentTheme.Accent,
			Flag = "Settings/Accent",
			Callback = function(c)
				windowObj:SetAccent(c)
			end,
		})

		appearance:AddDropdown({
			Name = "Border style",
			Options = { "Triple Offset", "Double Crisp", "Minimal Hairline" },
			Default = windowObj.BorderStyle,
			Flag = "Settings/BorderStyle",
			Callback = function(v)
				windowObj:SetBorderStyle(v)
			end,
		})

		local layout = settingsTab:AddSection("Layout", "right", true)

		layout:AddDropdown({
			Name = "Tab position",
			Options = { "Top", "Left", "Left Rotated" },
			Default = windowObj.TabPosition,
			Flag = "Settings/TabPosition",
			Callback = function(v)
				windowObj:ApplyTabPosition(v)
				windowObj:ScheduleAutoSave()
			end,
		})

		layout:AddDropdown({
			Name = "Drag effect",
			Options = { "Normal", "Collapse", "Fade" },
			Default = windowObj.DragEffect,
			Flag = "Settings/DragEffect",
			Callback = function(v)
				windowObj:SetDragEffect(v)
			end,
		})

		layout:AddDropdown({
			Name = "Notification position",
			Options = { "TopRight", "TopLeft", "BottomRight", "BottomLeft", "BottomCenter" },
			Default = windowObj.NotificationPosition,
			Flag = "Settings/NotificationPosition",
			Callback = function(v)
				windowObj:SetNotificationPosition(v)
			end,
		})

		layout:AddToggle({
			Name = "Allow detach",
			Default = windowObj.AllowDetach,
			Flag = "Settings/AllowDetach",
			Callback = function(v)
				windowObj.AllowDetach = v
			end,
		})

		layout:AddKeybind({
			Name = "Toggle key",
			Default = windowObj.ToggleKey,
			Flag = "Settings/ToggleKey",
			Callback = function(k)
				windowObj.ToggleKey = k
			end,
		})

		local visual = settingsTab:AddSection("Visual", "left", true)

		visual:AddToggle({
			Name = "RGB accent",
			Default = windowObj.RGBEnabled,
			Flag = "Settings/RGB",
			Callback = function(v)
				windowObj.RGBEnabled = v
			end,
		})

		visual:AddToggle({
			Name = "Tab indicator glow",
			Default = windowObj.TabIndicatorGlowEnabled,
			Flag = "Settings/TabIndicatorGlow",
			Callback = function(v)
				windowObj.TabIndicatorGlowEnabled = v
				tabIndicatorShadow.Enabled = v
			end,
		})

		visual:AddToggle({
			Name = "Toggle glow",
			Default = windowObj.ToggleGlowEnabled,
			Flag = "Settings/ToggleGlow",
			Callback = function(v)
				windowObj.ToggleGlowEnabled = v
				for _, entry in ipairs(windowObj.ToggleShadows) do
					if entry.shadow then
						entry.shadow.Enabled = v and entry.getState()
					end
				end
			end,
		})

		visual:AddToggle({
			Name = "Group accent glow",
			Default = windowObj.GroupAccentGlow,
			Flag = "Settings/GroupAccentGlow",
			Callback = function(v)
				windowObj.GroupAccentGlow = v
				for _, shadow in ipairs(windowObj.SectionShadows) do
					if shadow then
						shadow.Enabled = v
					end
				end
			end,
		})

		local background = settingsTab:AddSection("Background", "right", true)

		local bgTextBox
		bgTextBox = background:AddTextbox({
			Name = "Image URL or path",
			Default = windowObj.BackgroundImage,
			Flag = "Settings/BackgroundImage",
			Callback = function(v)
				windowObj.BackgroundImage = v
			end,
		})

		background:AddButton({
			Name = "Apply background",
			Callback = function()
				windowObj:SetBackgroundImage(bgTextBox:Get())
			end,
		})

		background:AddSlider({
			Name = "Background opacity",
			Min = 0,
			Max = 100,
			Default = windowObj.BackgroundOpacity,
			Suffix = "%",
			Flag = "Settings/BackgroundOpacity",
			Callback = function(v)
				windowObj.BackgroundOpacity = v
				windowObj:ApplyBackgroundVisuals()
			end,
		})

		background:AddSlider({
			Name = "Background contrast",
			Min = 0,
			Max = 100,
			Default = windowObj.BackgroundContrast,
			Suffix = "%",
			Flag = "Settings/BackgroundContrast",
			Callback = function(v)
				windowObj.BackgroundContrast = v
				windowObj:ApplyBackgroundVisuals()
			end,
		})

		background:AddButton({
			Name = "Clear background",
			Callback = function()
				bgTextBox:Set("")
				windowObj:SetBackgroundImage("")
			end,
		})

		local configSection = settingsTab:AddSection("Config", "left", true)

		local nameBox
		nameBox = configSection:AddTextbox({
			Name = "Config name",
			Default = windowObj.ConfigName,
			NoSave = true,
		})

		configSection:AddButton({
			Name = "Save config",
			Callback = function()
				local name = nameBox:Get()
				if name ~= "" then
					windowObj.ConfigName = name
					windowObj:SaveConfig(name)
					windowObj:Notify({ Title = "config", Description = "saved as " .. name, Duration = 2 })
				end
			end,
		})

		configSection:AddButton({
			Name = "Load config",
			Callback = function()
				local name = nameBox:Get()
				if name ~= "" then
					windowObj.ConfigName = name
					local ok = windowObj:LoadConfig(name)
					windowObj:Notify({ Title = "config", Description = ok and ("loaded " .. name) or ("not found " .. name), Duration = 2 })
				end
			end,
		})

		configSection:AddButton({
			Name = "Delete config",
			Callback = function()
				local name = nameBox:Get()
				if name ~= "" then
					windowObj:DeleteConfig(name)
					windowObj:Notify({ Title = "config", Description = "deleted " .. name, Duration = 2 })
				end
			end,
		})

		configSection:AddButton({
			Name = "Reset config",
			Callback = function()
				windowObj:ResetConfig()
			end,
		})
	end

	buildSettingsTab()

	if not skipIntro then
		task.defer(function()
			mainFrame.Visible = true
			TweenService:Create(mainFrame, WINDOW_TWEEN, {
				Size = UDim2.fromOffset(width, height),
				GroupTransparency = 0,
			}):Play()
		end)
	end

	return windowObj
end

return Library
