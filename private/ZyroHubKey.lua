-- =====================================================================
--  ZYRO HUB — PANDA VAULT V3 SEPARATE KEY SYSTEM GUI (WINTER EDITION)
--  Контракт Panda Vault V3 (Lite + Separate key system GUI):
--    • Получает context (auth, scriptId, gameId, placeId, error)
--    • Возвращает строку ключа (key), либо nil для отмены
--    • НЕ вызывает PUSL.validateEx и НЕ скачивает основной скрипт —
--      Panda Vault проверяет ключ сам на сервере и потом запускает main.lua
--    • OwnerKeys здесь НЕ хранятся (этот GUI не обфусцируется!):
--      статус Owner / Premium / Free определяется внутри обфусцированного main.lua
-- =====================================================================

local context = (...) or context
if type(context) ~= "table" then context = {} end

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local CONFIG_FOLDER = "ZyroHub_Configs"
local KEY_FILE = CONFIG_FOLDER .. "/_key.txt"
local RESET_FLAG_FILE = CONFIG_FOLDER .. "/_key_reset.flag"

local KeySystemConfig = {
	ServiceId = "zyrohub",
	FallbackGetKeyUrl = "https://ads.pandauth.com/getkey/zurohub",
}

local function trimKey(raw)
	return tostring(raw or ""):match("^%s*(.-)%s*$")
end

local function maskKey(key)
	local k = trimKey(key)
	if #k <= 6 then return k end
	return "••••-" .. string.sub(k, -4)
end

local function hasFileApi()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

local function ensureHubFolder()
	if type(makefolder) == "function" then
		pcall(function()
			if not (type(isfolder) == "function" and isfolder(CONFIG_FOLDER)) then
				makefolder(CONFIG_FOLDER)
			end
		end)
	end
end

local function saveSavedKey(key)
	if not hasFileApi() then return end
	ensureHubFolder()
	pcall(function() writefile(KEY_FILE, tostring(key or "")) end)
end

local function clearSavedKey()
	pcall(function()
		if type(writefile) == "function" then
			ensureHubFolder()
			pcall(writefile, KEY_FILE, "")
		end
		if type(delfile) == "function" then
			if type(isfile) ~= "function" or isfile(KEY_FILE) then
				pcall(delfile, KEY_FILE)
			end
		end
	end)
end

local function consumeResetFlag()
	local flagged = false
	pcall(function()
		if type(isfile) == "function" and isfile(RESET_FLAG_FILE) then
			if type(readfile) == "function" then
				local raw = trimKey(readfile(RESET_FLAG_FILE))
				flagged = (raw ~= "")
			else
				flagged = true
			end
			if type(writefile) == "function" then pcall(writefile, RESET_FLAG_FILE, "") end
			if type(delfile) == "function" then pcall(delfile, RESET_FLAG_FILE) end
		end
	end)
	return flagged
end

local function loadEnvScriptKey()
	if type(script_key) == "string" and trimKey(script_key) ~= "" then
		return trimKey(script_key)
	end
	if getgenv and type(getgenv().script_key) == "string" and trimKey(getgenv().script_key) ~= "" then
		return trimKey(getgenv().script_key)
	end
	return nil
end

local function loadFileSavedKey()
	if not hasFileApi() then return nil end
	local ok, raw = pcall(function()
		return isfile(KEY_FILE) and readfile(KEY_FILE) or nil
	end)
	if ok and type(raw) == "string" then
		local t = trimKey(raw)
		if t ~= "" then return t end
	end
	return nil
end

local function getGuiRoot()
	local ok, cg = pcall(function() return CoreGui end)
	if ok and cg then
		local f = Instance.new("Folder")
		local can = pcall(function() f.Parent = CoreGui end)
		f:Destroy()
		if can then return CoreGui end
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function readContextPremiumAndExpiry()
	local isPrem = false
	local expiry = nil
	local visited = {}
	local function isPremText(v)
		if type(v) ~= "string" then return false end
		local s = string.lower((v:match("^%s*(.-)%s*$") or ""))
		return s == "premium" or string.find(s, "premium", 1, true) ~= nil
	end
	local function inspect(tbl, depth)
		if type(tbl) ~= "table" or visited[tbl] or (depth or 0) > 3 then return end
		visited[tbl] = true
		local d = (depth or 0) + 1
		if tbl.isPremium == true or tbl.IsPremium == true or tbl.is_premium == true or tbl.ispremium == true
			or tbl.premium == true or tbl.Premium == true or tbl.PANDA_PREMIUM == true then
			isPrem = true
		end
		if isPremText(tbl.tier) or isPremText(tbl.Tier) or isPremText(tbl.keyType) or isPremText(tbl.key_type)
			or isPremText(tbl.type) or isPremText(tbl.Type) or isPremText(tbl.plan) or isPremText(tbl.role)
			or isPremText(tbl.note) or isPremText(tbl.label) then
			isPrem = true
		end
		if not expiry then
			local e = tbl.expires or tbl.expiresAt or tbl.expires_at or tbl.expiry or tbl.expiration
			if type(e) == "string" and e ~= "" then expiry = e end
		end
		inspect(tbl.auth, d)
		inspect(tbl.data, d)
		inspect(tbl.key, d)
		inspect(tbl.keyInfo, d)
		inspect(tbl.key_info, d)
		inspect(tbl.user, d)
	end
	inspect(context, 0)
	return isPrem, expiry
end

local function publishPendingAuth(key)
	local cleanKey = trimKey(key)
	local ctxPrem, ctxExpiry = readContextPremiumAndExpiry()
	local payload = {
		verified = true,
		tier = ctxPrem and "Premium" or "Free",
		isPremium = ctxPrem == true,
		isOwner = false,
		expires = tostring(ctxExpiry or "Panda Vault"),
		key = cleanKey,
		serviceId = tostring(KeySystemConfig.ServiceId),
		verifiedAt = os.time(),
	}
	if getgenv then
		getgenv().ZyroHubAuth = payload
	end
	_G.ZyroHubAuth = payload
	return payload
end

local function clearPendingAuth()
	if getgenv then
		getgenv().ZyroHubAuth = nil
		getgenv().script_key = nil
		getgenv().PANDA_PREMIUM = nil
		getgenv().isPremium = nil
	end
	_G.ZyroHubAuth = nil
	script_key = nil
end

local function getActiveGetKeyUrl()
	local authObj = context.auth
	if type(authObj) == "table" then
		if type(authObj.getKeyUrl) == "function" then
			local ok, url = pcall(function() return authObj.getKeyUrl() end)
			if ok and type(url) == "string" and url ~= "" then return url end
		elseif type(authObj.getKeyUrl) == "string" and authObj.getKeyUrl ~= "" then
			return authObj.getKeyUrl
		elseif type(authObj.keyUrl) == "string" and authObj.keyUrl ~= "" then
			return authObj.keyUrl
		end
	end
	if type(context.getKeyUrl) == "string" and context.getKeyUrl ~= "" then
		return context.getKeyUrl
	end
	return KeySystemConfig.FallbackGetKeyUrl
end

local function formatVaultError(rawErr)
	local s = tostring(rawErr or "")
	if s == "" then return nil end
	local low = string.lower(s)
	if string.find(low, "invalid", 1, true) or string.find(low, "expired", 1, true) or string.find(low, "hwid", 1, true) then
		return "Неверный, истёкший или чужой HWID ключ"
	end
	return s
end

local callNum = 1
if getgenv then
	callNum = (tonumber(getgenv().ZyroHubKeyAttempts) or 0) + 1
	getgenv().ZyroHubKeyAttempts = callNum
end

local hasError = (context.error ~= nil and tostring(context.error) ~= "")
local skipAutoOnce = consumeResetFlag()
if getgenv and getgenv().ZyroHubSkipAutoKey == true then
	skipAutoOnce = true
	getgenv().ZyroHubSkipAutoKey = nil
end
if _G.ZyroHubSkipAutoKey == true then
	skipAutoOnce = true
	_G.ZyroHubSkipAutoKey = nil
end

if hasError or callNum > 1 then
	warn(string.format("[ZyroHubKey] call #%d | scriptId=%s | error=%s", callNum, tostring(context.scriptId), tostring(context.error)))
end

local savedFileKey = loadFileSavedKey()

if hasError or skipAutoOnce then
	clearSavedKey()
	clearPendingAuth()
	savedFileKey = nil
elseif callNum == 1 and not skipAutoOnce then
	if savedFileKey and #savedFileKey >= 6 then
		publishPendingAuth(savedFileKey)
		return savedFileKey
	end
	local useEnvKey = getgenv and getgenv().ZyroHubUseEnvKey == true
	if useEnvKey then
		local envKey = loadEnvScriptKey()
		if envKey and #envKey >= 6 then
			saveSavedKey(envKey)
			publishPendingAuth(envKey)
			return envKey
		end
	end
elseif callNum > 1 then
	clearSavedKey()
	clearPendingAuth()
	savedFileKey = nil
	hasError = true
	context.error = "Повторный запуск лоадера (#" .. tostring(callNum) .. "). Введите ключ вручную."
end

local guiRoot = getGuiRoot()
if guiRoot:FindFirstChild("Zyro_KeyGate") then
	guiRoot.Zyro_KeyGate:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "Zyro_KeyGate"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = guiRoot

local conns = {}
local function track(c)
	table.insert(conns, c)
	return c
end

local function makeCorner(p, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = p
	return c
end

local CARD_W, CARD_H = 412, 212

-- Внешняя обёртка для мягкого морозного свечения + масштабирования
local wrap = Instance.new("Frame")
wrap.Name = "WinterWrap"
wrap.Size = UDim2.new(0, CARD_W, 0, CARD_H)
wrap.Position = UDim2.new(0.5, -CARD_W / 2, 0.5, -CARD_H / 2)
wrap.BackgroundTransparency = 1
wrap.BorderSizePixel = 0
wrap.Parent = screenGui

local wrapScale = Instance.new("UIScale")
wrapScale.Scale = 0.88
wrapScale.Parent = wrap

local glowFrame = Instance.new("Frame")
glowFrame.Name = "FrostGlow"
glowFrame.Size = UDim2.new(1, 10, 1, 10)
glowFrame.Position = UDim2.new(0, -5, 0, -5)
glowFrame.BackgroundColor3 = hasError and Color3.fromRGB(255, 86, 110) or Color3.fromRGB(110, 206, 255)
glowFrame.BackgroundTransparency = 0.84
glowFrame.BorderSizePixel = 0
glowFrame.ZIndex = 1
glowFrame.Parent = wrap
makeCorner(glowFrame, 20)

local glowStroke = Instance.new("UIStroke")
glowStroke.Color = hasError and Color3.fromRGB(255, 110, 130) or Color3.fromRGB(150, 224, 255)
glowStroke.Thickness = 2
glowStroke.Transparency = 0.72
glowStroke.Parent = glowFrame

-- Основная зимняя карточка
local card = Instance.new("Frame")
card.Name = "WinterCard"
card.Size = UDim2.new(1, 0, 1, 0)
card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
card.BorderSizePixel = 0
card.ClipsDescendants = true
card.ZIndex = 2
card.Parent = wrap
makeCorner(card, 16)

local cardGrad = Instance.new("UIGradient")
cardGrad.Rotation = 132
cardGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 27, 46)),
	ColorSequenceKeypoint.new(0.45, Color3.fromRGB(19, 44, 72)),
	ColorSequenceKeypoint.new(0.82, Color3.fromRGB(14, 34, 58)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 24, 42)),
})
cardGrad.Parent = card

local cardStroke = Instance.new("UIStroke")
cardStroke.Thickness = 1.5
cardStroke.Transparency = 0.08
cardStroke.Color = Color3.fromRGB(255, 255, 255)
cardStroke.Parent = card

local strokeGrad = Instance.new("UIGradient")
strokeGrad.Rotation = 25
if hasError then
	strokeGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 92, 114)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 178, 190)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 62, 92)),
	})
else
	strokeGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(82, 178, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(228, 246, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(72, 152, 248)),
	})
end
strokeGrad.Parent = cardStroke

-- Мягкие полярные блики и снежная подсветка сверху/снизу
local auroraTop = Instance.new("Frame")
auroraTop.Size = UDim2.new(1, 0, 0, 3)
auroraTop.Position = UDim2.new(0, 0, 0, 0)
auroraTop.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
auroraTop.BorderSizePixel = 0
auroraTop.ZIndex = 4
auroraTop.Parent = card

local auroraGrad = Instance.new("UIGradient")
auroraGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(96, 202, 255)),
	ColorSequenceKeypoint.new(0.35, Color3.fromRGB(235, 248, 255)),
	ColorSequenceKeypoint.new(0.7, Color3.fromRGB(112, 214, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(84, 166, 255)),
})
auroraGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.85),
	NumberSequenceKeypoint.new(0.25, 0.12),
	NumberSequenceKeypoint.new(0.5, 0.02),
	NumberSequenceKeypoint.new(0.75, 0.12),
	NumberSequenceKeypoint.new(1, 0.85),
})
auroraGrad.Parent = auroraTop

local topWash = Instance.new("Frame")
topWash.Size = UDim2.new(1, 0, 0, 88)
topWash.BackgroundColor3 = Color3.fromRGB(142, 216, 255)
topWash.BackgroundTransparency = 0.91
topWash.BorderSizePixel = 0
topWash.ZIndex = 2
topWash.Parent = card

local topWashGrad = Instance.new("UIGradient")
topWashGrad.Rotation = 90
topWashGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.25),
	NumberSequenceKeypoint.new(1, 1),
})
topWashGrad.Parent = topWash

-- Лёгкие снежные сугробы в углах
local function addSnowMound(w, h, xScale, xOff, yScale, yOff, alpha)
	local m = Instance.new("Frame")
	m.Size = UDim2.new(0, w, 0, h)
	m.Position = UDim2.new(xScale, xOff, yScale, yOff)
	m.BackgroundColor3 = Color3.fromRGB(224, 244, 255)
	m.BackgroundTransparency = alpha
	m.BorderSizePixel = 0
	m.Active = false
	m.ZIndex = 3
	m.Parent = card
	makeCorner(m, math.floor(h / 2))
	return m
end

addSnowMound(150, 34, 0, -28, 1, -13, 0.88)
addSnowMound(124, 28, 1, -96, 1, -11, 0.9)
addSnowMound(112, 22, 0.5, -56, 1, -8, 0.93)

-- Лёгкий падающий снег внутри окна
local snowLayer = Instance.new("Frame")
snowLayer.Name = "SnowLayer"
snowLayer.Size = UDim2.new(1, 0, 1, 0)
snowLayer.BackgroundTransparency = 1
snowLayer.Active = false
snowLayer.ZIndex = 3
snowLayer.Parent = card

local rng = Random.new(20261221)
local flakes = {}
for _ = 1, 26 do
	local sz = rng:NextInteger(2, 5)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(0, sz, 0, sz)
	f.BackgroundColor3 = (rng:NextNumber() > 0.35) and Color3.fromRGB(242, 250, 255) or Color3.fromRGB(168, 224, 255)
	f.BackgroundTransparency = rng:NextNumber(0.22, 0.68)
	f.BorderSizePixel = 0
	f.Active = false
	f.ZIndex = 3
	f.Parent = snowLayer
	makeCorner(f, 99)
	local fx = rng:NextNumber(0.02, 0.98)
	local fy = rng:NextNumber(0.0, 0.98)
	f.Position = UDim2.new(fx, 0, fy, 0)
	table.insert(flakes, {
		frame = f,
		x = fx,
		y = fy,
		sp = rng:NextNumber(0.11, 0.28),
		amp = rng:NextNumber(0.008, 0.026),
		fr = rng:NextNumber(1.1, 2.5),
		ph = rng:NextNumber(0, math.pi * 2),
	})
end

-- Мерцающие ледяные звёздочки
local sparkles = {}
for _, pos in ipairs({
	{ 0.78, 0.14 },
	{ 0.86, 0.34 },
	{ 0.08, 0.76 },
	{ 0.92, 0.72 },
}) do
	local sp = Instance.new("Frame")
	sp.Size = UDim2.new(0, 4, 0, 4)
	sp.Position = UDim2.new(pos[1], 0, pos[2], 0)
	sp.Rotation = 45
	sp.BackgroundColor3 = Color3.fromRGB(214, 244, 255)
	sp.BackgroundTransparency = 0.55
	sp.BorderSizePixel = 0
	sp.Active = false
	sp.ZIndex = 3
	sp.Parent = snowLayer
	table.insert(sparkles, { frame = sp, ph = rng:NextNumber(0, math.pi * 2), sp = rng:NextNumber(1.6, 2.8) })
end

-- Шапка окна (перетаскиваемая)
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 50)
header.BackgroundTransparency = 1
header.ZIndex = 5
header.Parent = card

-- Встроенная иконка снежинки (без спецсимволов, всегда чёткая)
local iconBg = Instance.new("Frame")
iconBg.Size = UDim2.new(0, 30, 0, 30)
iconBg.Position = UDim2.new(0, 16, 0.5, -15)
iconBg.BackgroundColor3 = Color3.fromRGB(36, 90, 146)
iconBg.BackgroundTransparency = 0.25
iconBg.BorderSizePixel = 0
iconBg.ZIndex = 6
iconBg.Parent = header
makeCorner(iconBg, 99)

local iconStroke = Instance.new("UIStroke")
iconStroke.Color = Color3.fromRGB(168, 228, 255)
iconStroke.Thickness = 1.2
iconStroke.Transparency = 0.2
iconStroke.Parent = iconBg

local flakeIcon = Instance.new("Frame")
flakeIcon.Size = UDim2.new(0, 16, 0, 16)
flakeIcon.Position = UDim2.new(0.5, -8, 0.5, -8)
flakeIcon.BackgroundTransparency = 1
flakeIcon.ZIndex = 7
flakeIcon.Parent = iconBg

for _, rot in ipairs({ 0, 60, 120 }) do
	local arm = Instance.new("Frame")
	arm.Size = UDim2.new(0, 14, 0, 2)
	arm.Position = UDim2.new(0.5, -7, 0.5, -1)
	arm.Rotation = rot
	arm.BackgroundColor3 = Color3.fromRGB(228, 246, 255)
	arm.BorderSizePixel = 0
	arm.ZIndex = 7
	arm.Parent = flakeIcon
	makeCorner(arm, 99)
end

local flakeCenter = Instance.new("Frame")
flakeCenter.Size = UDim2.new(0, 4, 0, 4)
flakeCenter.Position = UDim2.new(0.5, -2, 0.5, -2)
flakeCenter.BackgroundColor3 = Color3.fromRGB(122, 214, 255)
flakeCenter.BorderSizePixel = 0
flakeCenter.ZIndex = 8
flakeCenter.Parent = flakeIcon
makeCorner(flakeCenter, 99)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 120, 0, 20)
title.Position = UDim2.new(0, 54, 0, 8)
title.BackgroundTransparency = 1
title.Text = "ZYRO HUB"
title.TextColor3 = Color3.fromRGB(242, 250, 255)
title.Font = Enum.Font.GothamBlack
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 6
title.Parent = header

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(0, 200, 0, 14)
subtitle.Position = UDim2.new(0, 54, 0, 28)
subtitle.BackgroundTransparency = 1
subtitle.Text = "KEY SYSTEM  •  WINTER"
subtitle.TextColor3 = Color3.fromRGB(142, 208, 248)
subtitle.Font = Enum.Font.GothamBold
subtitle.TextSize = 9.5
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.ZIndex = 6
subtitle.Parent = header

-- Тонкая морозная линия под шапкой
local headerDiv = Instance.new("Frame")
headerDiv.Size = UDim2.new(1, -32, 0, 1)
headerDiv.Position = UDim2.new(0, 16, 0, 52)
headerDiv.BackgroundColor3 = Color3.fromRGB(172, 224, 255)
headerDiv.BackgroundTransparency = 0.72
headerDiv.BorderSizePixel = 0
headerDiv.ZIndex = 5
headerDiv.Parent = card

local divGrad = Instance.new("UIGradient")
divGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.18, 0.15),
	NumberSequenceKeypoint.new(0.5, 0),
	NumberSequenceKeypoint.new(0.82, 0.15),
	NumberSequenceKeypoint.new(1, 1),
})
divGrad.Parent = headerDiv

-- Поле ввода ключа на всю ширину
local boxBg = Instance.new("Frame")
boxBg.Size = UDim2.new(1, -32, 0, 44)
boxBg.Position = UDim2.new(0, 16, 0, 68)
boxBg.BackgroundColor3 = Color3.fromRGB(9, 22, 38)
boxBg.BackgroundTransparency = 0.18
boxBg.BorderSizePixel = 0
boxBg.ZIndex = 5
boxBg.Parent = card
makeCorner(boxBg, 10)

local boxStroke = Instance.new("UIStroke")
boxStroke.Color = Color3.fromRGB(96, 174, 228)
boxStroke.Thickness = 1.2
boxStroke.Transparency = 0.36
boxStroke.Parent = boxBg

local keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.new(1, -24, 1, 0)
keyBox.Position = UDim2.new(0, 12, 0, 0)
keyBox.BackgroundTransparency = 1
keyBox.PlaceholderText = "Вставьте ключ доступа..."
keyBox.PlaceholderColor3 = Color3.fromRGB(132, 172, 206)
keyBox.Text = savedFileKey or ""
keyBox.TextColor3 = Color3.fromRGB(240, 250, 255)
keyBox.Font = Enum.Font.GothamBold
keyBox.TextSize = 13
keyBox.TextXAlignment = Enum.TextXAlignment.Left
keyBox.ClearTextOnFocus = false
keyBox.ZIndex = 6
keyBox.Parent = boxBg

-- Статусная строка
local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -32, 0, 22)
statusLbl.Position = UDim2.new(0, 16, 0, 120)
statusLbl.BackgroundTransparency = 1
if hasError then
	statusLbl.Text = formatVaultError(context.error) or "Ошибка проверки ключа"
	statusLbl.TextColor3 = Color3.fromRGB(255, 134, 148)
elseif savedFileKey then
	statusLbl.Text = "Сохранён ключ (" .. maskKey(savedFileKey) .. ") — нажмите Активировать"
	statusLbl.TextColor3 = Color3.fromRGB(168, 218, 252)
else
	statusLbl.Text = "Введите ключ или получите его по ссылке ниже"
	statusLbl.TextColor3 = Color3.fromRGB(154, 194, 226)
end
statusLbl.Font = Enum.Font.GothamMedium
statusLbl.TextSize = 11.5
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
statusLbl.ZIndex = 5
statusLbl.Parent = card

-- Кнопки
local submitBtn = Instance.new("TextButton")
submitBtn.Size = UDim2.new(0.5, -22, 0, 42)
submitBtn.Position = UDim2.new(0, 16, 1, -58)
submitBtn.BackgroundTransparency = 1
submitBtn.BorderSizePixel = 0
submitBtn.Text = ""
submitBtn.AutoButtonColor = false
submitBtn.ZIndex = 6
submitBtn.Parent = card

local submitBg = Instance.new("Frame")
submitBg.Size = UDim2.new(1, 0, 1, 0)
submitBg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
submitBg.BorderSizePixel = 0
submitBg.Active = false
submitBg.ZIndex = 6
submitBg.Parent = submitBtn
makeCorner(submitBg, 10)

local submitGrad = Instance.new("UIGradient")
submitGrad.Rotation = 15
submitGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 102, 218)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(54, 152, 248)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 86, 198)),
})
submitGrad.Parent = submitBg

local submitStroke = Instance.new("UIStroke")
submitStroke.Color = Color3.fromRGB(168, 224, 255)
submitStroke.Thickness = 1.25
submitStroke.Transparency = 0.18
submitStroke.Parent = submitBg

local submitLbl = Instance.new("TextLabel")
submitLbl.Size = UDim2.new(1, 0, 1, 0)
submitLbl.BackgroundTransparency = 1
submitLbl.Text = "Активировать"
submitLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
submitLbl.TextStrokeTransparency = 0.78
submitLbl.TextStrokeColor3 = Color3.fromRGB(8, 34, 78)
submitLbl.Font = Enum.Font.GothamBold
submitLbl.TextSize = 13.5
submitLbl.Active = false
submitLbl.ZIndex = 7
submitLbl.Parent = submitBtn

local getKeyBtn = Instance.new("TextButton")
getKeyBtn.Size = UDim2.new(0.5, -22, 0, 42)
getKeyBtn.Position = UDim2.new(0.5, 6, 1, -58)
getKeyBtn.BackgroundColor3 = Color3.fromRGB(34, 68, 108)
getKeyBtn.BackgroundTransparency = 0.06
getKeyBtn.BorderSizePixel = 0
getKeyBtn.Text = "Получить ключ"
getKeyBtn.TextColor3 = Color3.fromRGB(246, 252, 255)
getKeyBtn.TextStrokeTransparency = 0.82
getKeyBtn.TextStrokeColor3 = Color3.fromRGB(8, 24, 48)
getKeyBtn.Font = Enum.Font.GothamBold
getKeyBtn.TextSize = 13.5
getKeyBtn.AutoButtonColor = false
getKeyBtn.ZIndex = 6
getKeyBtn.Parent = card
makeCorner(getKeyBtn, 10)

local getKeyStroke = Instance.new("UIStroke")
getKeyStroke.Color = Color3.fromRGB(132, 204, 248)
getKeyStroke.Thickness = 1.2
getKeyStroke.Transparency = 0.24
getKeyStroke.Parent = getKeyBtn

-- Плавные анимации снега, перелива и вращения снежинки
local tStart = os.clock()
local closing = false
track(RunService.RenderStepped:Connect(function(dt)
	if closing or not screenGui or not screenGui.Parent then return end
	local sDt = math.min(dt, 0.1)
	local now = os.clock() - tStart
	for i = 1, #flakes do
		local fl = flakes[i]
		fl.y = fl.y + fl.sp * sDt
		if fl.y > 1.04 then
			fl.y = -0.04
			fl.x = (fl.x * 1.37 + 0.19) % 0.94 + 0.03
		end
		fl.frame.Position = UDim2.new(math.clamp(fl.x + math.sin(now * fl.fr + fl.ph) * fl.amp, 0.01, 0.99), 0, fl.y, 0)
	end
	for i = 1, #sparkles do
		local sp = sparkles[i]
		sp.frame.BackgroundTransparency = 0.45 + math.sin(now * sp.sp + sp.ph) * 0.4
	end
	flakeIcon.Rotation = (now * 16) % 360
	strokeGrad.Offset = Vector2.new(math.sin(now * 1.4) * 0.35, 0)
	submitGrad.Offset = Vector2.new(math.sin(now * 1.8) * 0.28, 0)
end))

-- Ховер и фокус-эффекты
track(keyBox.Focused:Connect(function()
	TweenService:Create(boxStroke, TweenInfo.new(0.18), { Color = Color3.fromRGB(168, 228, 255), Transparency = 0.05 }):Play()
	TweenService:Create(boxBg, TweenInfo.new(0.18), { BackgroundTransparency = 0.08 }):Play()
end))
track(keyBox.FocusLost:Connect(function()
	TweenService:Create(boxStroke, TweenInfo.new(0.22), { Color = Color3.fromRGB(96, 174, 228), Transparency = 0.36 }):Play()
	TweenService:Create(boxBg, TweenInfo.new(0.22), { BackgroundTransparency = 0.18 }):Play()
end))

track(submitBtn.MouseEnter:Connect(function()
	TweenService:Create(submitStroke, TweenInfo.new(0.15), { Color = Color3.fromRGB(224, 246, 255), Transparency = 0.02 }):Play()
end))
track(submitBtn.MouseLeave:Connect(function()
	TweenService:Create(submitStroke, TweenInfo.new(0.15), { Color = Color3.fromRGB(168, 224, 255), Transparency = 0.18 }):Play()
end))

track(getKeyBtn.MouseEnter:Connect(function()
	TweenService:Create(getKeyBtn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(48, 92, 140), BackgroundTransparency = 0.02 }):Play()
	TweenService:Create(getKeyStroke, TweenInfo.new(0.15), { Color = Color3.fromRGB(192, 234, 255), Transparency = 0.06 }):Play()
end))
track(getKeyBtn.MouseLeave:Connect(function()
	TweenService:Create(getKeyBtn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(34, 68, 108), BackgroundTransparency = 0.06 }):Play()
	TweenService:Create(getKeyStroke, TweenInfo.new(0.15), { Color = Color3.fromRGB(132, 204, 248), Transparency = 0.24 }):Play()
end))

-- Плавное появление
TweenService:Create(wrapScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()

local resultKey = nil
local done = false
local finished = Instance.new("BindableEvent")

local function finishWith(key)
	if done then return end
	done = true
	closing = true
	resultKey = key
	for i = 1, #conns do
		pcall(function() conns[i]:Disconnect() end)
	end
	table.clear(conns)
	local tw = TweenService:Create(wrapScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.9 })
	tw:Play()
	tw.Completed:Wait()
	if screenGui and screenGui.Parent then
		screenGui:Destroy()
	end
	finished:Fire()
end

track(getKeyBtn.MouseButton1Click:Connect(function()
	local url = getActiveGetKeyUrl()
	if type(setclipboard) == "function" then
		pcall(setclipboard, url)
		statusLbl.TextColor3 = Color3.fromRGB(156, 242, 224)
		statusLbl.Text = "Ссылка скопирована в буфер обмена"
	else
		statusLbl.TextColor3 = Color3.fromRGB(156, 242, 224)
		statusLbl.Text = url
	end
end))

track(submitBtn.MouseButton1Click:Connect(function()
	if done then return end
	local key = trimKey(keyBox.Text)
	if key == "" then
		statusLbl.TextColor3 = Color3.fromRGB(255, 134, 148)
		statusLbl.Text = "Введите ключ"
		return
	end
	if #key < 6 then
		statusLbl.TextColor3 = Color3.fromRGB(255, 134, 148)
		statusLbl.Text = "Некорректный формат ключа"
		return
	end
	submitBtn.Active = false
	saveSavedKey(key)
	publishPendingAuth(key)
	statusLbl.TextColor3 = Color3.fromRGB(156, 242, 224)
	statusLbl.Text = "Проверка ключа на сервере..."
	task.delay(0.08, function()
		finishWith(key)
	end)
end))

finished.Event:Wait()
finished:Destroy()
return resultKey
