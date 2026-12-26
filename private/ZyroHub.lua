local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer

if getgenv and getgenv().RCU_Unload then
	pcall(getgenv().RCU_Unload)
end

local CONFIG_FOLDER = "ZyroHub_Configs"
local AUTOLOAD_META_FILE = CONFIG_FOLDER .. "/_autoload.json"
local PET_EQUIP_DEFAULT_DELAY = 0.5
local BOX_WORKERS = 1
local BOX_AUTO_DELAY = 0.18
local POTION_WORKERS = 1
local POTION_AUTO_DELAY = 0.3
local FRUIT_WORKERS = 1
local FRUIT_AUTO_DELAY = 0.3
local ANCIENT_REWARDS_FIXED_DELAY = 0.1
local WINTER_REWARDS_DELAY = 0.03
local PLAYTIME_REWARD_COUNT = 12
local CAP_1_UD_AMOUNT = 1e36
local MAX_V2_AFTER_1N_THRESHOLD = 1e30
local DEFAULT_TRANSPARENCY = 90
local TUTORIAL_STEPS = { 2, 3, 4, 5, 6, 7, 8, 9, 10 }
local TUTORIAL_STEP_COOLDOWN = 0.3
local TUTORIAL_FINAL_STEP = 10

local MAX_MIN_TIER = 1
local MAX_MAX_TIER = 82

local PET_TEAM_OPTIONS = {
	{ label = "Default", teamKey = "equippedPets", teamId = "default" },
	{ label = "Mine", teamKey = "mineEquippedPets", teamId = "mine" },
	{ label = "Fishing", teamKey = "fishingPetsEquipped", teamId = "fishing" },
	{ label = "Christmas", teamKey = "christmas2026PetsEquipped", teamId = "christmas" },
}

local PET_TEAM_LABELS = { "Default", "Mine", "Fishing", "Christmas" }

local ALL_SUFFIX_LABELS = {
	"K", "M", "B", "T",
	"Qd", "Qn", "Sx", "Sp", "O", "N",
	"de", "Ud", "DD", "tdD", "qdD", "QnD", "sxD", "SpD", "OcD", "NvD",
	"Vgn", "UVg", "DVg", "TVg", "qtV", "QnV", "SeV",
	"SPG", "OVG", "NVG",
	"TGN", "UTG", "DTG", "tsTG", "qtTG", "QnTG", "ssTG", "SpTG", "OcTG",
	"NoAG", "UnAG", "DuAG", "TeAG", "QdAG", "QnAG", "SxAG", "SpAG", "OcAG", "NvAG",
	"CT",
	"Aa", "Ab", "Ac", "Ad", "Ae", "Af", "Ag", "Ah", "Ai", "Aj", "Ak", "Al", "Am",
	"An", "Ao", "Ap", "Aq", "Ar", "As", "At", "Au", "Av", "Aw", "Ax", "Ay", "Az",
	"Ba", "Bb", "Bc", "Bd", "Be", "Bf", "Bg", "Bh", "Bi", "Bj", "Bk", "Bl", "Bm",
	"Bn", "Bo", "Bp", "Bq", "Br", "Bs", "Bt", "Bu", "Bv", "Bw", "Bx", "By", "Bz",
	"Ca", "Cb", "Cc", "Cd", "Ce", "Cf", "Cg", "Ch", "Ci", "Cj", "Ck", "Cl", "Cm",
	"Cn", "Co", "Cp", "Cq", "Cr", "Cs", "Ct", "Cu", "Cv", "Cw", "Cx", "Cy", "Cz",
	"Da", "Db", "Dc", "Dd", "De", "Df", "Dg", "Dh", "Di", "Dj", "Dk", "Dl", "Dm",
	"Dn", "Do", "Dp", "Dq", "Dr", "Ds", "Dt", "Du", "Dv", "Dw", "Dx", "Dy", "Dz",
	"Ea", "Eb", "Ec", "Ed", "Ee", "Ef", "Eg", "Eh", "Ei", "Ej", "Ek", "El", "Em",
	"En", "Eo", "Ep", "Eq", "Er", "Es", "Et", "Eu", "Ev", "Ew", "Ex", "Ey", "Ez",
	"Fa", "Fb", "Fc", "Fd", "Fe", "Ff", "Fg", "Fh", "Fi", "Fj", "Fk", "Fl", "Fm",
	"Fn", "Fo", "Fp", "Fq", "Fr", "Fs", "Ft", "Fu", "Fv", "Fw", "Fx", "Fy", "Fz",
	"Ga", "Gb", "Gc", "Gd", "Ge", "Gf", "Gg", "Gh", "Gi", "Gj", "Gk", "Gl", "Gm",
	"Gn", "Go", "Gp", "Gq", "Gr", "Gs", "Gt", "Gu", "Gv", "Gw", "Gx", "Gy", "Gz",
}

local AccessConfig = {
	-- true: запретить запуск основного скрипта без предварительного прохождения ZyroHub_KeyLoader.lua
	RequireLoader = false,
	-- Список Owner-ключей (хранится только в обфусцированном main.lua)
	OwnerKeys = {
		["ZYROHUB-ZG24-TDCZ-RUP7-5GMS"] = true,
	},
	-- Необязательно: Roblox UserId владельца (например [123456789] = true)
	-- Оставьте пустым, чтобы альт-аккаунты получали Owner при вводе Owner-ключа
	OwnerUserIds = {},
	-- Запасной список Premium-ключей
	PremiumKeys = {
		-- ["PREMIUM-KEY-EXAMPLE-123"] = true,
	},
}

local App = {
	Data = nil,
	RebirthPresets = nil,
	TARGET_1_UD_INDEX = nil,
	State = nil,
	Connections = {},
	Remotes = {},
	Busy = {},
	Ticks = {},
	Theme = {},
	UI = { cards = {}, boxes = {}, inds = {}, switches = {}, navs = {}, pages = {}, entries = {}, refreshers = {}, winIcons = {} },
	autoBoxWorkersRunning = 0,
	autoPotionWorkersRunning = 0,
	autoFruitWorkersRunning = 0,
	cachedPetEquipRemote = nil,
	petUtilsCache = nil,
	petsEquippedLimitFn = nil,
	circusTeleOnce = false,
	cachedCircusCf = nil,
	lastCircusRet = 0,
	circusScanBusy = false,
	cachedClicks = nil,
	cachedRebirths = nil,
	purchasedGamepasses = {},
	tradingAltCycles = {},
	trading50UdReachedAt = nil,
	tradingLastActionAt = 0,
	tradingHooked = false,
	tradingStatus = "Idle.",
	lastClicksSample = nil,
	lastRebirthsSample = nil,
	lastSampleClock = nil,
	clicksPerSec = 0,
	gainPerClick = 0,
	bestMaxIdx = nil,
	maxV2Idx = 3,
	maxV2Done = false,
	maxV2Gen = 0,
	maxV2RestartTok = 0,
	lastInfoUi = 0,
	maxV2StepNextAllowedClock = 0,
	maxV2StepStarted = false,
	Auth = { verified = false, tier = "Free", isPremium = false, isOwner = false, expires = "None", key = "" },
	-- Добавляйте сюда ключи функций, которые должны быть доступны только Premium/Owner:
	-- например: AutoAuraEnchant = true, AutoTradingMain = true
	PremiumFeatures = {},
	tutorialAutoConsumed = false,
	hatchWatcherBound = false,
	savedConfigs = {},
	autoSaveToken = 0,
	ScreenGui = nil,
	Window = nil,
	windowScale = nil,
	WinterOverlay = nil,
	mainStroke = nil,
	Body = nil,
	Pane = nil,
	ddPopup = nil,
	ddAnchor = nil,
	ddOpenedAt = 0,
	ddTok = 0,
	exitOv = nil,
	exitTok = 0,
	visTok = 0,
	tabTok = 0,
	prevTab = "Auto Farm",
	sideDrag = false,
	settingSyncGen = {},
	fn = {},
}

local function isFiniteNum(n)
	return typeof(n) == "number" and n == n and math.abs(n) ~= math.huge
end

local function isTouchOrMouse1(input)
	if not input then return false end
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function isMoveInput(input)
	if not input then return false end
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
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

local function isKeyInList(map, key)
	if type(map) ~= "table" or type(key) ~= "string" then return false end
	local norm = string.upper(key:match("^%s*(.-)%s*$") or "")
	if norm == "" then return false end
	if map[key] == true or map[norm] == true then return true end
	for k, v in pairs(map) do
		if type(k) == "string" and v == true then
			if string.upper(k:match("^%s*(.-)%s*$") or "") == norm then return true end
		elseif type(k) == "number" and type(v) == "string" then
			if string.upper(v:match("^%s*(.-)%s*$") or "") == norm then return true end
		end
	end
	return false
end

local function readSavedKeyForTier()
	if not hasFileApi() then return "" end
	local kf = CONFIG_FOLDER .. "/_key.txt"
	local ok, raw = pcall(function()
		return isfile(kf) and readfile(kf) or ""
	end)
	if ok and type(raw) == "string" then
		return raw:match("^%s*(.-)%s*$") or ""
	end
	return ""
end

local function readPandaServerPremiumMeta()
	local isPrem = false
	local expiry = nil
	local function inspectTbl(t)
		if type(t) ~= "table" then return end
		if t.isPremium == true or t.premium == true then isPrem = true end
		if type(t.tier) == "string" and string.lower(t.tier) == "premium" then isPrem = true end
		if type(t.keyType) == "string" and string.lower(t.keyType) == "premium" then isPrem = true end
		if type(t.type) == "string" and string.lower(t.type) == "premium" then isPrem = true end
		if not expiry then
			local e = t.expires or t.expiresAt or t.expiry
			if type(e) == "string" and e ~= "" then expiry = e end
		end
	end
	if getgenv then
		local g = getgenv()
		if g.PANDA_PREMIUM == true or g.isPremium == true then isPrem = true end
		inspectTbl(g.PANDA_AUTH)
		inspectTbl(g.key_info)
		inspectTbl(g.keyData)
	end
	if _G.PANDA_PREMIUM == true or _G.isPremium == true then isPrem = true end
	inspectTbl(_G.PANDA_AUTH)
	return isPrem, expiry
end

function App.initAuthSession()
	local rawAuth = (getgenv and getgenv().ZyroHubAuth) or _G.ZyroHubAuth
	local envKey = ""
	if type(script_key) == "string" then
		envKey = script_key:match("^%s*(.-)%s*$") or ""
	end
	if envKey == "" and getgenv and type(getgenv().script_key) == "string" then
		envKey = getgenv().script_key:match("^%s*(.-)%s*$") or ""
	end
	local pandaPrem, pandaExp = readPandaServerPremiumMeta()

	local isOwnerUserId = LocalPlayer and type(AccessConfig.OwnerUserIds) == "table" and AccessConfig.OwnerUserIds[LocalPlayer.UserId] == true

	if type(rawAuth) == "table" and rawAuth.verified == true then
		local key = tostring(rawAuth.key or "")
		if key == "" and envKey ~= "" then key = envKey end
		local isOwn = isOwnerUserId
			or isKeyInList(AccessConfig.OwnerKeys, key)
			or (rawAuth.isOwner == true and key == "")
		local isPrem = isOwn
			or isKeyInList(AccessConfig.PremiumKeys, key)
			or pandaPrem
			or (rawAuth.isPremium == true and (key == "" or string.lower(tostring(rawAuth.tier or "")) == "premium"))
		local tier = isOwn and "Owner" or (isPrem and "Premium" or "Free")
		local expText = pandaExp or tostring(rawAuth.expires or "Unknown")
		App.Auth = {
			verified = true,
			tier = tier,
			isPremium = isPrem,
			isOwner = isOwn,
			expires = expText,
			key = key,
		}
		if getgenv then
			getgenv().ZyroHubAuth = nil
			getgenv().ZyroHubKeyAttempts = nil
		end
		_G.ZyroHubAuth = nil
		return true
	end

	if getgenv then
		getgenv().ZyroHubKeyAttempts = nil
	end

	if envKey == "" then
		envKey = readSavedKeyForTier()
	end

	if AccessConfig.RequireLoader then
		return false
	end

	local isOwn = isOwnerUserId or isKeyInList(AccessConfig.OwnerKeys, envKey)
	local isPrem = isOwn or isKeyInList(AccessConfig.PremiumKeys, envKey) or pandaPrem
	local tier = isOwn and "Owner" or (isPrem and "Premium" or "Free")
	App.Auth = {
		verified = (envKey ~= ""),
		tier = tier,
		isPremium = isPrem,
		isOwner = isOwn,
		expires = pandaExp or ((envKey ~= "" and "Active") or "Free"),
		key = envKey,
	}
	return true
end

function App.isPremium()
	return App.Auth and (App.Auth.isOwner == true or App.Auth.isPremium == true)
end

function App.isOwner()
	return App.Auth and App.Auth.isOwner == true
end

function App.isFeatureLocked(featureKey)
	if not featureKey or not App.PremiumFeatures then return false end
	return App.PremiumFeatures[featureKey] == true and not App.isPremium()
end

local function trackConn(c)
	table.insert(App.Connections, c)
	return c
end

local function buildDataTable()
	local suffixList, suffixMultipliers = {}, {}
	for idx, lbl in ipairs(ALL_SUFFIX_LABELS) do
		local mult = 10 ^ (idx * 3)
		table.insert(suffixList, { mult, lbl })
		suffixMultipliers[string.lower(lbl)] = mult
	end
	suffixMultipliers["dc"] = 1e33
	suffixMultipliers["no"] = 1e30
	suffixMultipliers["qtv"] = 1e75

	return {
		TargetRemoteName = "jag k\195\164nner en bot, hon heter anna, anna heter hon",
		Fallback1UdPreset = { label = "1Ud", amount = 1e36, args = { 76 } },
		Suffixes = suffixList,
		Multipliers = suffixMultipliers,
		PetTeams = PET_TEAM_OPTIONS,
		PetTeamLabels = PET_TEAM_LABELS,
		AuraDice = {
			{ label = "Aura Dice", args = { "auraDice", true } },
			{ label = "Fire Aura Dice", args = { "fireAuraDice", true } },
			{ label = "Magic Aura Dice", args = { "magicAuraDice", true } },
			{ label = "Void Aura Dice", args = { "voidAuraDice", true } },
			{ label = "Royal Aura Dice", args = { "royalAuraDice", true } },
			{ label = "Insane Aura Dice", args = { "insaneAuraDice", true } },
			{ label = "Divine Aura Dice", args = { "divineAuraDice", true } },
			{ label = "Celestial Aura Dice", args = { "celestialAuraDice", true } },
			{ label = "Chaos Aura Dice", args = { "chaosAuraDice", true } },
			{ label = "Galaxy Aura Dice", args = { "galaxyAuraDice", true } },
			{ label = "Secret Aura Dice", args = { "secretAuraDice", nil } },
			{ label = "Honey Aura Dice", args = { "honeyAuraDice", true }, separatorBefore = true },
			{ label = "Dungeon Aura Dice", args = { "dungeonAuraDice", true } },
		},
		DiscontinuedDice = {
			{ label = "Chocolate Aura Dice", args = { "chocolateAuraDice", true } },
			{ label = "Frozen Aura Dice", args = { "frozenAuraDice", true } },
			{ label = "Gingerbread Aura Dice", args = { "gingerbreadAuraDice", true } },
			{ label = "Easter Dice", args = { "easterDice", true } },
			{ label = "Carrot Dice", args = { "carrotDice", true } },
			{ label = "Bunny Dice", args = { "bunnyDice", true } },
		},
		Eggs = {
			{ label = "Snowman", eggId = "Snowman" },
			{ label = "Christmas 2026", eggId = "Christmas 2026" },
			{ label = "Basic", eggId = "Basic" },
			{ label = "Forest", eggId = "Forest" },
			{ label = "Farm", eggId = "Farm" },
			{ label = "Desert", eggId = "Desert" },
			{ label = "Nuclear", eggId = "Nuclear" },
			{ label = "Atlantis", eggId = "Atlantis" },
			{ label = "Kingdom", eggId = "Kingdom" },
			{ label = "City", eggId = "City" },
			{ label = "Hacker", eggId = "Hacker" },
			{ label = "Cave", eggId = "Cave" },
			{ label = "Volcano", eggId = "Volcano" },
			{ label = "Heaven", eggId = "Heaven" },
			{ label = "Cloud", eggId = "Cloud" },
			{ label = "Magic", eggId = "Magic" },
			{ label = "Circus", eggId = "Circus" },
			{ label = "Jungle", eggId = "Jungle" },
			{ label = "Steampunk", eggId = "Steampunk" },
			{ label = "Sakura", eggId = "Sakura" },
			{ label = "Lab", eggId = "Lab" },
			{ label = "Moon", eggId = "Moon" },
			{ label = "Alien", eggId = "Alien" },
			{ label = "Tech City", eggId = "Tech City" },
			{ label = "Nebula Forest", eggId = "Nebula Forest" },
			{ label = "Void", eggId = "Void" },
			{ label = "Spaceship", eggId = "Spaceship" },
			{ label = "Space Warzone", eggId = "Space Warzone" },
			{ label = "Comet", eggId = "Comet" },
			{ label = "Starfactory", eggId = "Starfactory" },
			{ label = "Glacier Moon", eggId = "Glacier Moon" },
			{ label = "Mars Colony", eggId = "Mars Colony" },
			{ label = "Starfall Valley", eggId = "Starfall Valley" },
			{ label = "Black Hole", eggId = "Black Hole" },
			{ label = "Skylands", eggId = "Skylands" },
			{ label = "Sky Garden", eggId = "Sky Garden" },
			{ label = "Cloudy World", eggId = "Cloudy World" },
			{ label = "Ashwind Realm", eggId = "Ashwind Realm" },
			{ label = "Frozen Forest", eggId = "Frozen Forest" },
			{ label = "Ancient Ruins", eggId = "Ancient Ruins" },
			{ label = "Monochrome World", eggId = "Monochrome World" },
			{ label = "Wild West", eggId = "Wild West" },
			{ label = "Bee World", eggId = "Bee World" },
			{ label = "Neon World", eggId = "Neon World" },
			{ label = "Thunder Isles", eggId = "Thunder Isles" },
			{ label = "Sunken Temple", eggId = "Sunken Temple" },
			{ label = "Swamp World", eggId = "Swamp World" },
			{ label = "Crystal Islands", eggId = "Crystal Islands" },
			{ label = "Blossom Clouds", eggId = "Blossom Clouds" },
			{ label = "Aurora World", eggId = "Aurora World" },
			{ label = "Obsidian Spires", eggId = "Obsidian Spires" },
			{ label = "Samurai World", eggId = "Samurai World" },
			{ label = "Skyward Falls", eggId = "Skyward Falls" },
			{ label = "Paradox Spawn", eggId = "Paradox Spawn" },
			{ label = "Primitive Fields", eggId = "Primitive Fields" },
			{ label = "Dino World", eggId = "Dino World" },
			{ label = "Sandy Dunes", eggId = "Sandy Dunes" },
			{ label = "Atomic World", eggId = "Atomic World" },
			{ label = "Magnetar Yard", eggId = "Magnetar Yard" },
			{ label = "Sunken Village", eggId = "Sunken Village" },
			{ label = "Carnival City", eggId = "Carnival City" },
			{ label = "Glitched World", eggId = "Glitched World" },
			{ label = "Enchanted Mansion", eggId = "Enchanted Mansion" },
			{ label = "Minions Village", eggId = "Minions Village" },
			{ label = "Fire Kingdom", eggId = "Fire Kingdom" },
			{ label = "Fish", eggId = "Fish" },
			{ label = "Underwater", eggId = "Underwater" },
			{ label = "Treasure", eggId = "Treasure" },
			{ label = "Miner", eggId = "Miner" },
			{ label = "Underground", eggId = "Underground" },
			{ label = "Bat", eggId = "Bat" },
			{ label = "Zombie", eggId = "Zombie" },
			{ label = "Skeleton", eggId = "Skeleton" },
			{ label = "Skull", eggId = "Skull" },
			{ label = "Spider", eggId = "Spider" },
			{ label = "Cursed", eggId = "Cursed" },
		},
		EggHatchModes = { "1", "Max" },
		Potions = {
			{ label = "Clicks Potion", itemName = "clicks", itemClass = "potion" },
			{ label = "Mega Clicks Potion", itemName = "megaClicks", itemClass = "potion" },
			{ label = "Ultra Clicks Potion", itemName = "ultraClicks", itemClass = "potion" },
			{ label = "Giant Clicks Potion", itemName = "giantClicks", itemClass = "potion" },
			{ label = "Colossal Clicks Potion", itemName = "colossalClicks", itemClass = "potion" },
			{ label = "Luck Potion", itemName = "luck", itemClass = "potion" },
			{ label = "Mega Luck Potion", itemName = "megaLuck", itemClass = "potion" },
			{ label = "Ultra Luck Potion", itemName = "ultraLuck", itemClass = "potion" },
			{ label = "Giant Luck Potion", itemName = "giantLuck", itemClass = "potion" },
			{ label = "Colossal Luck Potion", itemName = "colossalLuck", itemClass = "potion" },
			{ label = "RNG Luck Potion", itemName = "rngLuck", itemClass = "potion" },
			{ label = "Gems Potion", itemName = "gems", itemClass = "potion" },
			{ label = "Mega Gems Potion", itemName = "megaGems", itemClass = "potion" },
			{ label = "Ultra Gems Potion", itemName = "ultraGems", itemClass = "potion" },
			{ label = "Giant Gems Potion", itemName = "giantGems", itemClass = "potion" },
			{ label = "Colossal Gems Potion", itemName = "colossalGems", itemClass = "potion" },
			{ label = "Hatch Potion", itemName = "hatch", itemClass = "potion" },
			{ label = "Mega Hatch Potion", itemName = "megaHatch", itemClass = "potion" },
			{ label = "Ultra Hatch Potion", itemName = "ultraHatch", itemClass = "potion" },
			{ label = "Giant Hatch Potion", itemName = "giantHatch", itemClass = "potion" },
			{ label = "Shiny Potion", itemName = "shiny", itemClass = "potion" },
			{ label = "Mega Shiny Potion", itemName = "megaShiny", itemClass = "potion" },
			{ label = "Golden Potion", itemName = "golden", itemClass = "potion" },
			{ label = "Mega Golden Potion", itemName = "megaGolden", itemClass = "potion" },
			{ label = "Toxic Potion", itemName = "toxic", itemClass = "potion" },
			{ label = "Mega Toxic Potion", itemName = "megaToxic", itemClass = "potion" },
			{ label = "Galaxy Potion", itemName = "galaxy", itemClass = "potion" },
			{ label = "Mega Galaxy Potion", itemName = "megaGalaxy", itemClass = "potion" },
			{ label = "Miner Potion", itemName = "miner", itemClass = "potion" },
			{ label = "Mega Miner Potion", itemName = "megaMiner", itemClass = "potion" },
			{ label = "Fishing Potion", itemName = "fishing", itemClass = "potion" },
			{ label = "Mega Fishing Potion", itemName = "megaFishing", itemClass = "potion" },
			{ label = "Ultra Fishing Potion", itemName = "ultraFishing", itemClass = "potion" },
			{ label = "Dungeon Potion", itemName = "dungeon", itemClass = "potion" },
			{ label = "Mega Dungeon Potion", itemName = "megaDungeon", itemClass = "potion" },
		},
		Fruits = {
			{ label = "Apple", itemName = "apple", itemClass = "fruit" },
			{ label = "Golden Apple", itemName = "goldenApple", itemClass = "fruit" },
			{ label = "Diamond Apple", itemName = "diamondApple", itemClass = "fruit" },
			{ label = "Galaxy Apple", itemName = "galaxyApple", itemClass = "fruit" },
			{ label = "Grape", itemName = "grape", itemClass = "fruit" },
			{ label = "Golden Grape", itemName = "goldenGrape", itemClass = "fruit" },
			{ label = "Diamond Grape", itemName = "diamondGrape", itemClass = "fruit" },
			{ label = "Galaxy Grape", itemName = "galaxyGrape", itemClass = "fruit" },
			{ label = "Carrot", itemName = "carrot", itemClass = "fruit" },
			{ label = "Golden Carrot", itemName = "goldenCarrot", itemClass = "fruit" },
			{ label = "Diamond Carrot", itemName = "diamondCarrot", itemClass = "fruit" },
			{ label = "Galaxy Carrot", itemName = "galaxyCarrot", itemClass = "fruit" },
			{ label = "Strawberry", itemName = "strawberry", itemClass = "fruit" },
			{ label = "Golden Strawberry", itemName = "goldenStrawberry", itemClass = "fruit" },
			{ label = "Diamond Strawberry", itemName = "diamondStrawberry", itemClass = "fruit" },
			{ label = "Galaxy Strawberry", itemName = "galaxyStrawberry", itemClass = "fruit" },
			{ label = "Pineapple", itemName = "pineapple", itemClass = "fruit" },
			{ label = "Golden Pineapple", itemName = "goldenPineapple", itemClass = "fruit" },
			{ label = "Diamond Pineapple", itemName = "diamondPineapple", itemClass = "fruit" },
			{ label = "Galaxy Pineapple", itemName = "galaxyPineapple", itemClass = "fruit" },
			{ label = "Banana", itemName = "banana", itemClass = "fruit" },
			{ label = "Golden Banana", itemName = "goldenBanana", itemClass = "fruit" },
			{ label = "Diamond Banana", itemName = "diamondBanana", itemClass = "fruit" },
			{ label = "Galaxy Banana", itemName = "galaxyBanana", itemClass = "fruit" },
		},
		Smoothie = {
			{ label = "Clicks Smoothie", itemClass = "smoothie" },
			{ label = "Gem Smoothie", itemClass = "smoothie" },
			{ label = "Luck Smoothie", itemClass = "smoothie" },
			{ label = "Timber Smoothie", itemClass = "smoothie" },
			{ label = "Fruit Smoothie", itemClass = "smoothie" },
			{ label = "Golden Smoothie", itemClass = "smoothie" },
			{ label = "Ultra Smoothie", itemClass = "smoothie" },
			{ label = "Insane Smoothie", itemClass = "smoothie" },
			{ label = "Chaos Smoothie", itemClass = "smoothie" },
			{ label = "Divine Smoothie", itemClass = "smoothie" },
		},
		Stars = {
			{ label = "Click Star" },
			{ label = "Gem Star" },
			{ label = "Lucky Star" },
			{ label = "Mega Lucky Star" },
			{ label = "Ultra Lucky Star" },
			{ label = "Secret Star" },
			{ label = "Golden Star" },
			{ label = "Toxic Star" },
			{ label = "Galaxy Star" },
			{ label = "Shiny Star" },
			{ label = "Insane Star" },
			{ label = "Chaos Star" },
			{ label = "Dice Star" },
		},
		Boxes = {
			{ label = "Potions Box", itemName = "potionsBox", itemClass = "box" },
			{ label = "Fruits Box", itemName = "fruitsBox", itemClass = "box" },
			{ label = "Dice Box", itemName = "diceBox", itemClass = "box" },
			{ label = "Potions Chest", itemName = "potionsChest", itemClass = "box" },
			{ label = "Fruits Chest", itemName = "fruitsChest", itemClass = "box" },
			{ label = "Dice Chest", itemName = "diceChest", itemClass = "box" },
			{ label = "Potions Vault", itemName = "potionsVault", itemClass = "box" },
			{ label = "Fruits Vault", itemName = "fruitsVault", itemClass = "box" },
			{ label = "Dice Vault", itemName = "diceVault", itemClass = "box" },
			{ label = "Seeds Box", itemName = "seedsBox", itemClass = "box" },
			{ label = "Totems Box", itemName = "totemsBox", itemClass = "box" },
			{ label = "Tap Orbs Box", itemName = "tapOrbsBox", itemClass = "box" },
		},
		Upgrades = {
			{ label = "Free Auto Clicker", arg = "freeAutoClicker" },
			{ label = "Rebirth Buttons", arg = "rebirthButtons" },
			{ label = "Click Multiplier", arg = "clicksMultiplier" },
			{ label = "Luck Multiplier", arg = "luckMultiplier" },
			{ label = "Pet Equip", arg = "petEquip" },
			{ label = "Golden Pets Luck", arg = "goldenPetsLuck" },
			{ label = "Epic Clciks", arg = "epicClicks" },
			{ label = "Toxic Pets Luck", arg = "toxicPetsLuck" },
			{ label = "Auras Luck", arg = "aurasLuck" },
			{ label = "Hatch Speed", arg = "hatchSpeed" },
			{ label = "More wood", arg = "moreWood" },
			{ label = "Better Auto Roll", arg = "betterAutoRoll" },
			{ label = "Egg Luck Combo", arg = "eggLuckCombo" },
			{ label = "Tree Cooldown", arg = "treeCooldown" },
			{ label = "Steampunk Machine Max Duration", arg = "steampunkMachineMaxDuration" },
		},
		SkillCategories = {
			{ label = "Dungeons", remoteCategory = "dungeonsUpgrades" },
			{ label = "Upgrades", remoteCategory = "base" },
			{ label = "Minigames", remoteCategory = "minigamesUpgrades" },
			{ label = "Fishing", remoteCategory = "fishingUpgrades" },
			{ label = "Eggs", remoteCategory = "eggUpgrades" },
			{ label = "Rewards", remoteCategory = "rewards" },
			{ label = "Boosts", remoteCategory = "boosts" },
		},
		SkillTree = {
			Dungeons = {},
			Upgrades = {
				{ skill = "clicksMultiplier", maxLevel = 11 }, { skill = "epicClickChance", maxLevel = 3 },
				{ skill = "keepRingItems", maxLevel = 3 }, { skill = "gemsMultiplier", maxLevel = 9 },
				{ skill = "auraLuck", maxLevel = 5 }, { skill = "extraRoll", maxLevel = 2 },
				{ skill = "keepDice", maxLevel = 2 }, { skill = "auraRollSpeed", maxLevel = 2 },
				{ skill = "extraRoll2", maxLevel = 2 }, { skill = "spaceCoinsMultiplier", maxLevel = 5 },
			},
			Minigames = {
				{ skill = "circusMinigameLuck", maxLevel = 4 }, { skill = "ultraCircusMinigame", maxLevel = 1 },
				{ skill = "circusMinigameLuckAutoClick", maxLevel = 2 }, { skill = "ancientWheelKeepTicketChance", maxLevel = 4 },
				{ skill = "fruitDuration", maxLevel = 2 }, { skill = "doubleFarmItems", maxLevel = 1 },
				{ skill = "goldenFruitLuck", maxLevel = 1 }, { skill = "diamondFruitLuck", maxLevel = 1 },
				{ skill = "galaxyFruitLuck", maxLevel = 1 }, { skill = "moreItems", maxLevel = 1 },
			},
			Fishing = {
				{ skill = "fishingCoins", maxLevel = 4 }, { skill = "fishingPetEquip", maxLevel = 4 },
				{ skill = "fishingEvolutionsLuck", maxLevel = 3 }, { skill = "fishingLuckMultiplier", maxLevel = 5 },
				{ skill = "fishingSpeed", maxLevel = 2 }, { skill = "fishingBaitLuck", maxLevel = 2 },
				{ skill = "fishingEggPrice", maxLevel = 2 }, { skill = "fishingEggOpen", maxLevel = 1 },
			},
			Eggs = {
				{ skill = "shinyPetsLuck", maxLevel = 3 }, { skill = "goldenPetsLuck", maxLevel = 3 },
				{ skill = "toxicPetsLuck", maxLevel = 2 }, { skill = "galaxyPetsLuck", maxLevel = 1 },
				{ skill = "petsEquipped", maxLevel = 1 }, { skill = "luckMultiplier", maxLevel = 17 },
				{ skill = "skylandsSupremeHatching", maxLevel = 1 }, { skill = "globalLuckyEggLuck", maxLevel = 1 },
				{ skill = "eternalPityDivideBy", maxLevel = 2 }, { skill = "secretsLuck", maxLevel = 7 },
				{ skill = "divineLuck", maxLevel = 6 }, { skill = "secretPity", maxLevel = 1 },
				{ skill = "secretPityDivideBy", maxLevel = 1 }, { skill = "hatchSpeed", maxLevel = 6 },
				{ skill = "extraEgg", maxLevel = 2 }, { skill = "eggHatchCombo", maxLevel = 2 },
				{ skill = "eggsOpen", maxLevel = 2 },
			},
			Rewards = {
				{ skill = "fallingStarsMagnet", maxLevel = 6 }, { skill = "starsAutoCollect", maxLevel = 5 },
				{ skill = "meteorsAutoCollect", maxLevel = 4 }, { skill = "moreUfoItems", maxLevel = 3 },
				{ skill = "ufoAutoCollect", maxLevel = 5 }, { skill = "chestCooldown", maxLevel = 4 },
				{ skill = "doubleChestItems", maxLevel = 1 }, { skill = "playtimeRewardLuck", maxLevel = 3 },
				{ skill = "dailyBoostDuration", maxLevel = 2 },
			},
			Boosts = {
				{ skill = "starsDuration", maxLevel = 2 }, { skill = "moreFallingStars", maxLevel = 3 },
				{ skill = "steampunkMachineMaxDuration", maxLevel = 9 }, { skill = "steampunkMachineMaxDuration2", maxLevel = 2 },
				{ skill = "lunarForgeBoostsDuration", maxLevel = 3 }, { skill = "boostsSpinWheelDuration", maxLevel = 2 },
				{ skill = "potionsDuration", maxLevel = 3 }, { skill = "potionsMultiplier", maxLevel = 1 },
				{ skill = "fruitDuration", maxLevel = 2 }, { skill = "fruitSmoothieDuration", maxLevel = 1 },
				{ skill = "maxBees", maxLevel = 6 },
			},
		},
		AncientGamepasses = {
			{ label = "Auto Clicker Gamepass", arg = "autoClickerGamepass" },
			{ label = "Pets Equipped Gamepass", arg = "petsEquippedGamepass" },
		},
		CircusModes = { "Normal", "Extra", "Ultra" },
		FrozenModes = { "Normal", "Mega" },
		AncientWheelModes = { "Normal", "Mega", "Ultra" },
		FishingLocations = { "Fishing Bay", "Frozen Bay", "Volcano Bay" },
		FishingLocationIds = {
			["Fishing Bay"] = "fishingBay",
			["Frozen Bay"] = "frozenBay",
			["Volcano Bay"] = "volcanoBay",
		},
		FishingRodOrder = {
			"woodenFishingRod", "stoneFishingRod", "ancientFishingRod",
			"krakenFishingRod", "thunderFishingRod", "magicFishingRod",
			"frozenFishingRod", "radiantFishingRod", "infernoFishingRod",
		},
		FishingRodUpgradeModes = { "Auto Upgrade", "Auto Farm" },
		GardenSeeds = {
			{ label = "Basic Seed", id = "basicSeed", rank = 1 },
			{ label = "Epic Seed", id = "epicSeed", rank = 2 },
			{ label = "Ultra Seed", id = "ultraSeed", rank = 3 },
			{ label = "Insane Seed", id = "insaneSeed", rank = 4 },
			{ label = "Chaos Seed", id = "chaosSeed", rank = 5 },
		},
		GardenSeedOrderModes = { "Worst First", "Best First" },
		NormalChestKeys = {
			"spawn", "nuclear", "cloud", "kingdom", "circus", "lab",
			"tech", "mars", "cloudy", "blossom", "dino", "clan",
		},
		CarnivalClaimTiers = {
			"1: Epic Seed",
			"2: Ultra Seed",
			"3: Galaxy Aura Dice",
			"4: Insane Seed",
			"5: Divine Smoothie",
			"6: Chaos Seed",
			"7: 100 Trade Tokens",
			"8: Exclusive Egg",
			"9: 300 Trade Tokens",
			"10: Illusion Beast",
			"11: Illusion Beast (Golden)",
			"12: Illusion Beast (Toxic)",
			"13: Illusion Beast (Golden Shiny)",
			"14: Illusion Beast (Galaxy)",
			"15: Illusion Beast (Toxic Shiny)",
			"16: Illusion Beast (Galaxy Shiny)",
		},
		FarmUpgrades = {
			{ label = "Apples", id = "appleFarm", price = 2500 },
			{ label = "Carrots", id = "carrotFarm", price = 15000 },
			{ label = "Grapes", id = "grapeFarm", price = 100000 },
			{ label = "Strawberries", id = "strawberryFarm", price = 500000 },
			{ label = "Pineapples", id = "pineappleFarm", price = 1000000 },
			{ label = "Bananas", id = "bananaFarm", price = 1000000000000 },
		},
		TapOrbs = {
			{ label = "Basic Orb", id = "basicOrb", luck = 0 },
			{ label = "Golden Orb", id = "goldenOrb", luck = 1 },
			{ label = "Emerald Orb", id = "emeraldOrb", luck = 5 },
			{ label = "Diamond Orb", id = "diamondOrb", luck = 25 },
			{ label = "Void Orb", id = "voidOrb", luck = 150 },
			{ label = "Celestial Orb", id = "celestialOrb", luck = 1000 },
		},
		TapOrbLabels = {
			"Basic Orb", "Golden Orb", "Emerald Orb",
			"Diamond Orb", "Void Orb", "Celestial Orb",
		},
		TapOrbOpenAmounts = { "1", "Max" },
		TapSkins = {
			{ label = "Aqua Tap Skin", id = "aquaTapSkin", layoutOrder = 11, forgePoints = 1, clicks = 0.1, epicClick = 0, luck = 0, eggs = 0 },
			{ label = "Nature Tap Skin", id = "natureTapSkin", layoutOrder = 10, forgePoints = 2, clicks = 0.25, epicClick = 0, luck = 0, eggs = 0 },
			{ label = "Bubblegum Tap Skin", id = "bubblegumTapSkin", layoutOrder = 9, forgePoints = 3, clicks = 0.4, epicClick = 0.03, luck = 0.1, eggs = 0 },
			{ label = "Honey Tap Skin", id = "honeyTapSkin", layoutOrder = 8, forgePoints = 4, clicks = 0.6, epicClick = 0.05, luck = 0.2, eggs = 0 },
			{ label = "Thunder Tap Skin", id = "thunderTapSkin", layoutOrder = 7, forgePoints = 5, clicks = 0.8, epicClick = 0.07, luck = 0.3, eggs = 0 },
			{ label = "Flame Tap Skin", id = "flameTapSkin", layoutOrder = 6, forgePoints = 10, clicks = 1, epicClick = 0.08, luck = 0.5, eggs = 0 },
			{ label = "Frostbite Tap Skin", id = "frostbiteTapSkin", layoutOrder = 5, forgePoints = 50, clicks = 1.25, epicClick = 0.1, luck = 0.65, eggs = 0 },
			{ label = "Toxic Tap Skin", id = "toxicTapSkin", layoutOrder = 4, forgePoints = 250, clicks = 1.5, epicClick = 0.12, luck = 0.8, eggs = 0 },
			{ label = "Void Tap Skin", id = "voidTapSkin", layoutOrder = 3, forgePoints = 1000, clicks = 1.75, epicClick = 0.14, luck = 1, eggs = 0 },
			{ label = "Galaxy Tap Skin", id = "galaxyTapSkin", layoutOrder = 2, forgePoints = 2500, clicks = 2, epicClick = 0.17, luck = 1.25, eggs = 1 },
			{ label = "Rainbow Tap Skin", id = "rainbowTapSkin", layoutOrder = 1, forgePoints = 7500, clicks = 2.5, epicClick = 0.2, luck = 1.5, eggs = 1 },
		},
		FishdexLocationOptions = {
			{ label = "Fishing Bay" },
			{ label = "Frozen Bay" },
			{ label = "Volcano Bay" },
		},
		FishdexMutations = {
			{ label = "Normal", tier = 1 },
			{ label = "Golden", tier = 2 },
			{ label = "Toxic", tier = 3 },
			{ label = "Galaxy", tier = 4 },
		},
		FishRarityOrder = {
			Common = 1, Uncommon = 2, Rare = 3, Epic = 4,
			Legendary = 5, Mythical = 6, Eternal = 7, Ultimate = 8,
		},
		FishList = {
			{ id = "tuna", name = "Tuna", rarity = "Common", world = "fishingBay", order = 1 },
			{ id = "sardine", name = "Sardine", rarity = "Common", world = "fishingBay", order = 2 },
			{ id = "trout", name = "Trout", rarity = "Common", world = "fishingBay", order = 3 },
			{ id = "perch", name = "Perch", rarity = "Uncommon", world = "fishingBay", order = 4 },
			{ id = "carp", name = "Carp", rarity = "Uncommon", world = "fishingBay", order = 5 },
			{ id = "goldfish", name = "Goldfish", rarity = "Uncommon", world = "fishingBay", order = 6 },
			{ id = "zander", name = "Zander", rarity = "Rare", world = "fishingBay", order = 7 },
			{ id = "tigerBarb", name = "Tiger Barb", rarity = "Rare", world = "fishingBay", order = 8 },
			{ id = "moorishIdol", name = "Moorish Idol", rarity = "Epic", world = "fishingBay", order = 9 },
			{ id = "starfish", name = "Starfish", rarity = "Epic", world = "fishingBay", order = 10 },
			{ id = "clownfish", name = "Clownfish", rarity = "Legendary", world = "fishingBay", order = 11 },
			{ id = "shark", name = "Shark", rarity = "Legendary", world = "fishingBay", order = 12 },
			{ id = "swordfish", name = "Swordfish", rarity = "Mythical", world = "fishingBay", order = 13 },
			{ id = "octopus", name = "Octopus", rarity = "Mythical", world = "fishingBay", order = 14 },
			{ id = "anglerFish", name = "Angler Fish", rarity = "Eternal", world = "fishingBay", order = 15 },
			{ id = "orca", name = "Orca", rarity = "Eternal", world = "fishingBay", order = 16 },
			{ id = "theKraken", name = "The Kraken", rarity = "Ultimate", world = "fishingBay", order = 17 },
			{ id = "winterFish1", name = "Ice Anchovy", rarity = "Common", world = "frozenBay", order = 18 },
			{ id = "winterFish2", name = "Glacier Carp", rarity = "Uncommon", world = "frozenBay", order = 19 },
			{ id = "winterFish3", name = "Frozen Bass", rarity = "Rare", world = "frozenBay", order = 20 },
			{ id = "winterFish4", name = "Frostfin", rarity = "Epic", world = "frozenBay", order = 21 },
			{ id = "winterFish5", name = "Antractic Fish", rarity = "Legendary", world = "frozenBay", order = 22 },
			{ id = "winterFish6", name = "Frozen Orca", rarity = "Mythical", world = "frozenBay", order = 23 },
			{ id = "winterFish7", name = "Frozen Angler Fish", rarity = "Mythical", world = "frozenBay", order = 24 },
			{ id = "winterFish8", name = "Winter Squid", rarity = "Eternal", world = "frozenBay", order = 25 },
			{ id = "winterFish9", name = "Frozen Megalodon", rarity = "Ultimate", world = "frozenBay", order = 26 },
			{ id = "volcanoFish1", name = "Burned Fish", rarity = "Common", world = "volcanoBay", order = 27 },
			{ id = "volcanoFish2", name = "Magma Nemo", rarity = "Uncommon", world = "volcanoBay", order = 28 },
			{ id = "volcanoFish3", name = "Magma Pike", rarity = "Rare", world = "volcanoBay", order = 29 },
			{ id = "volcanoFish4", name = "Obsidian Fish", rarity = "Epic", world = "volcanoBay", order = 30 },
			{ id = "volcanoFish5", name = "Devilfish", rarity = "Legendary", world = "volcanoBay", order = 31 },
			{ id = "volcanoFish6", name = "Magma Squid", rarity = "Mythical", world = "volcanoBay", order = 32 },
			{ id = "volcanoFish7", name = "Magma Anglerfish", rarity = "Mythical", world = "volcanoBay", order = 33 },
			{ id = "volcanoFish8", name = "Lava Sawfish", rarity = "Eternal", world = "volcanoBay", order = 34 },
			{ id = "volcanoFish9", name = "Fire Serpent", rarity = "Ultimate", world = "volcanoBay", order = 35 },
		},
		MineModes = { "Normal Ores", "AFK Ores", "Both" },
		MineFarmModes = { "Legit Farm", "Fast Legit Farm", "Teleport Farm" },
		PickaxeRuneTiers = { "Tier 1", "Tier 2", "Tier 3", "Tier 4" },
		MarketSlotLabels = { "Slot 1", "Slot 2", "Slot 3", "Slot 4", "Slot 5" },
		TreeFarmModes = { "Legit Farm", "Fast Legit Farm", "Teleport Farm" },
		TreeGroups = {
			{ id = "spawn", label = "Spawn" },
			{ id = "fall", label = "Fall" },
			{ id = "powerful", label = "Powerful" },
			{ id = "desert", label = "Desert" },
			{ id = "nuclear", label = "Nuclear" },
			{ id = "atlantis", label = "Atlantis" },
			{ id = "kingdom", label = "Kingdom" },
			{ id = "city", label = "City" },
			{ id = "cave", label = "Cave" },
			{ id = "volcano", label = "Volcano" },
			{ id = "heaven", label = "Heaven" },
			{ id = "magic", label = "Magic" },
			{ id = "circus", label = "Circus" },
			{ id = "jungle", label = "Jungle" },
			{ id = "steampunk", label = "Steampunk" },
			{ id = "sakura", label = "Sakura" },
		},
		BuildingGroups = {
			{
				key = "misc", label = "Spawn / Event / Misc", color = Color3.fromRGB(115, 200, 255),
				items = {
					{ id = "immortalHeart", name = "Immortal Heart" },
					{ id = "axesUpgraderFrame", name = "Axe Upgrader" },
					{ id = "kingdomChest", name = "Kingdom Chest" },
					{ id = "woodenBridge", name = "Wooden Bridge" },
					{ id = "boostSpin", name = "Boosts Spin" },
				},
			},
			{
				key = "train", label = "Train Station", color = Color3.fromRGB(255, 196, 86),
				items = {
					{ id = "lightSwitch1", name = "Light Switch #1" },
					{ id = "lightSwitch2", name = "Light Switch #2" },
					{ id = "lightSwitch3", name = "Light Switch #3" },
					{ id = "lightSwitch4", name = "Light Switch #4" },
					{ id = "lightSwitch5", name = "Light Switch #5" },
					{ id = "lightSwitch6", name = "Light Switch #6" },
					{ id = "dynamite1", name = "Dynamite #1" },
					{ id = "dynamite2", name = "Dynamite #2" },
					{ id = "dynamite3", name = "Dynamite #3" },
					{ id = "detonator", name = "Detonator" },
					{ id = "rails1", name = "Rails #1" },
					{ id = "rails2", name = "Rails #2" },
					{ id = "platform", name = "Platform" },
					{ id = "lamps", name = "Lamps" },
					{ id = "seats", name = "Seats" },
					{ id = "crates", name = "Crates" },
					{ id = "plants", name = "Plants" },
					{ id = "basicTrainUpgrade1", name = "Basic Train Upgrade #1" },
					{ id = "basicTrainUpgrade2", name = "Basic Train Upgrade #2" },
					{ id = "basicTrainUpgrade3", name = "Basic Train Upgrade #3" },
					{ id = "megaTrainUpgrade1", name = "Mega Train Upgrade #1" },
					{ id = "megaTrainUpgrade2", name = "Mega Train Upgrade #2" },
					{ id = "merchantTrainUpgrade1", name = "Merchant Train Upgrade #1" },
					{ id = "merchantTrainUpgrade2", name = "Merchant Train Upgrade #2" },
				},
			},
			{
				key = "mine", label = "Mine Rooms & AFK Ores", color = Color3.fromRGB(168, 178, 200),
				items = {
					{ id = "room2", name = "Mine Room #2" },
					{ id = "room3", name = "Mine Room #3" },
					{ id = "room4", name = "Mine Room #4" },
					{ id = "room5", name = "Mine Room #5" },
					{ id = "room6", name = "Mine Room #6" },
					{ id = "room7", name = "Mine Room #7" },
					{ id = "room8", name = "Mine Room #8" },
					{ id = "room9", name = "Mine Room #9" },
					{ id = "room10", name = "Mine Room #10" },
					{ id = "room11", name = "Mine Room #11" },
					{ id = "room12", name = "Mine Room #12" },
					{ id = "roomAFK", name = "Mine AFK Room" },
					{ id = "afkOre2", name = "AFK Ore - Tier 2" },
					{ id = "afkOre3", name = "AFK Ore - Tier 3" },
					{ id = "afkOre4", name = "AFK Ore - Tier 4" },
					{ id = "afkOre5", name = "AFK Ore - Tier 5" },
					{ id = "undergroundEgg", name = "Underground Egg" },
					{ id = "batEgg", name = "Underground Egg (Bat)" },
				},
			},
			{
				key = "chests", label = "Chests", color = Color3.fromRGB(255, 214, 92),
				items = {
					{ id = "cloudChest", name = "Cloud Chest" },
					{ id = "circusChest", name = "Circus Chest" },
					{ id = "labChest", name = "Lab Chest" },
					{ id = "techChest", name = "Tech Chest" },
					{ id = "marsChest", name = "Mars Chest" },
					{ id = "cloudyChest", name = "Cloudy Chest" },
					{ id = "blossomChest", name = "Blossom Chest" },
					{ id = "dinoChest", name = "Dino Chest" },
				},
			},
			{
				key = "secret", label = "Secret Room & Supreme", color = Color3.fromRGB(196, 128, 255),
				items = {
					{ id = "secretRoomLuck1", name = "+100% Secret Egg Luck" },
					{ id = "secretRoomLuck2", name = "+150% Secret Egg Luck" },
					{ id = "secretRoomLuck3", name = "+250% Secret Egg Luck" },
					{ id = "secretRoomLuck4", name = "+300% Secret Egg Luck" },
					{ id = "secretRoomHatchSpeed1", name = "+15% Secret Egg Hatch Speed" },
					{ id = "secretRoomHatchSpeed2", name = "+25% Secret Egg Hatch Speed" },
					{ id = "secretRoomHatchSpeed3", name = "+35% Secret Egg Hatch Speed" },
					{ id = "secretRoomEggOpen1", name = "+1 Secret Egg Open (1)" },
					{ id = "secretRoomEggOpen2", name = "+1 Secret Egg Open (2)" },
					{ id = "secretRoomPrice1", name = "-5 Secret Egg Price (1)" },
					{ id = "secretRoomPrice2", name = "-5 Secret Egg Price (2)" },
					{ id = "secretRoomPrice3", name = "-5 Secret Egg Price (3)" },
					{ id = "secretRoomSupreme", name = "Unlock Supreme in Secret Egg" },
					{ id = "treasureSupreme", name = "Unlock Supreme in Treasure Egg" },
				},
			},
			{
				key = "dungeon", label = "Dungeon Upgrades", color = Color3.fromRGB(255, 108, 122),
				items = {
					{ id = "dungeonLuck1", name = "+10% Luck" },
					{ id = "dungeonLuck2", name = "+15% Luck" },
					{ id = "dungeonLuck3", name = "+25% Luck" },
					{ id = "dungeonLuck4", name = "+50% Luck" },
					{ id = "dungeonHatchSpeed1", name = "+15% Hatch Speed" },
					{ id = "dungeonClicks1", name = "+10% Clicks" },
					{ id = "dungeonClicks2", name = "+15% Clicks" },
					{ id = "dungeonClicks3", name = "+25% Clicks" },
					{ id = "dungeonGems1", name = "+10% Gems" },
					{ id = "dungeonGems2", name = "+15% Gems" },
					{ id = "dungeonGems3", name = "+25% Gems" },
					{ id = "dungeonSeason1", name = "+5% Season XP" },
					{ id = "dungeonSeason2", name = "+15% Season XP" },
				},
			},
			{
				key = "explorer", label = "Explorer Room", color = Color3.fromRGB(88, 224, 178),
				items = {
					{ id = "shelf1", name = "Shelf #1" },
					{ id = "shelf2", name = "Shelf #2" },
					{ id = "shelf3", name = "Shelf #3" },
					{ id = "shelf4", name = "Shelf #4" },
					{ id = "techCar", name = "Tech Car" },
					{ id = "clocks", name = "Clocks" },
					{ id = "telescope1", name = "Telescope #1" },
					{ id = "telescope2", name = "Telescope #2" },
					{ id = "carpets", name = "Carpets" },
					{ id = "moais", name = "Moais" },
					{ id = "dices", name = "Dices" },
					{ id = "fossilizedEgg", name = "Fossilized Egg" },
					{ id = "fossilizedSkull", name = "Fossilized Skull" },
					{ id = "fossilizedSword", name = "Fossilized Sword" },
					{ id = "fossilizedClover", name = "Fossilized Clover" },
					{ id = "fossilizedFish", name = "Fossilized Fish" },
					{ id = "worldMap", name = "World Map" },
					{ id = "globe", name = "Globe" },
					{ id = "pileOfBooks", name = "Pile of Books" },
					{ id = "goldenRoksek", name = "Golden Roksek" },
					{ id = "treasureMap", name = "Treasure Map" },
					{ id = "magicSoul", name = "Magic Soul" },
					{ id = "clownHat", name = "Clown Hat" },
					{ id = "tikiTotem", name = "Tiki Totem" },
					{ id = "spaceGeode", name = "Space Geode" },
					{ id = "mysteriousSmoothie", name = "Mysterious Smoothie" },
					{ id = "emeraldEgg", name = "Emerald Egg" },
					{ id = "diamondEgg", name = "Diamond Egg" },
					{ id = "goldenEgg", name = "Golden Egg" },
					{ id = "ironEgg", name = "Iron Egg" },
				},
			},
			{
				key = "minionVillage", label = "Minion Village", color = Color3.fromRGB(142, 224, 118),
				items = {
					{ id = "minionVillage1", name = "Rock #1" },
					{ id = "minionVillage2", name = "Rock #2" },
					{ id = "minionVillage3", name = "Rock #3" },
					{ id = "minionVillage4", name = "Rock #4" },
					{ id = "minionVillage5", name = "Rock #5" },
					{ id = "minionVillage6", name = "Rock #6" },
					{ id = "minionVillage7", name = "Rock #7" },
					{ id = "minionVillage8", name = "Tree #1" },
					{ id = "minionVillage9", name = "Tree #2" },
					{ id = "minionVillage10", name = "Tree #3" },
					{ id = "minionVillage11", name = "Tree #4" },
					{ id = "minionVillage12", name = "Tree #5" },
					{ id = "minionVillage13", name = "Tree #6" },
					{ id = "minionVillage14", name = "Tree #7" },
					{ id = "minionVillage15", name = "Tree #8" },
					{ id = "minionVillage16", name = "Tree #9" },
					{ id = "minionVillage17", name = "Tree #10" },
					{ id = "minionVillage18", name = "Tree #11" },
					{ id = "minionVillage19", name = "Tree #12" },
					{ id = "minionVillage20", name = "Tree #13" },
					{ id = "minionVillage21", name = "Lamp #1" },
					{ id = "minionVillage22", name = "Lamp #2" },
					{ id = "minionVillage23", name = "Lamp #3" },
					{ id = "minionVillage24", name = "Lamp #4" },
					{ id = "minionVillage25", name = "Lamp #5" },
					{ id = "minionVillage26", name = "Lamp #6" },
					{ id = "minionVillage27", name = "Lamp #7" },
					{ id = "minionVillage28", name = "Lamp #8" },
					{ id = "minionVillage29", name = "Lamp #9" },
					{ id = "minionVillage30", name = "Lamp #10" },
					{ id = "minionVillage31", name = "Bench #1" },
					{ id = "minionVillage32", name = "Bench #2" },
					{ id = "minionVillage33", name = "Bench #3" },
					{ id = "minionVillage34", name = "Bench #4" },
					{ id = "minionVillage35", name = "Boxes #1" },
					{ id = "minionVillage36", name = "Boxes #2" },
					{ id = "minionVillage37", name = "Boxes #3" },
					{ id = "minionVillage38", name = "Boxes #4" },
					{ id = "minionVillage39", name = "Boxes #5" },
					{ id = "minionVillage40", name = "Fountain" },
					{ id = "minionVillage41", name = "Fireplace #1" },
					{ id = "minionVillage42", name = "Fireplace #2" },
					{ id = "minionVillage43", name = "Wooden Cart #1" },
					{ id = "minionVillage44", name = "Wooden Cart #2" },
					{ id = "minionVillage45", name = "Well" },
					{ id = "minionVillage46", name = "Wheat" },
					{ id = "minionVillage47", name = "Windmill" },
					{ id = "minionVillage48", name = "Village House #1" },
					{ id = "minionVillage49", name = "Village House #2" },
					{ id = "minionVillage50", name = "Village House #3" },
				},
			},
			{
				key = "clan", label = "Clan Buildings", color = Color3.fromRGB(255, 162, 92),
				isClan = true,
				items = {},
			},
		},
		DungeonModes = {
			"Basic",
			"Hard (150% HP & X5 Rewards)",
			"Extreme (300% HP & X15 Rewards)",
			"Hardcore (600% HP & X30 Rewards)",
			"Impossible (1,300% HP & X60 Rewards)",
		},
		ChristmasUpgrades = {
			{ id = "christmasCandiesMultiplier", label = "Christmas Candies Multiplier" },
			{ id = "christmas2026PetsEquipped", label = "Christmas Pets Equipped" },
			{ id = "christmas2026EggsOpened", label = "Christmas Eggs Opened" },
			{ id = "christmas2026SnowballsMultiplier", label = "Snowballs Multiplier" },
			{ id = "christmasBackpackCapacity", label = "Backpack Capacity" },
			{ id = "christmasMaxGiftPerDelivery", label = "Max Gifts Per Delivery" },
		},
		ChristmasClasses = {
			{ id = "elf", label = "Elf (50%)", odds = 50 },
			{ id = "snowman", label = "Snowman (25%)", odds = 25 },
			{ id = "gingerbread", label = "Gingerbread (12%)", odds = 12 },
			{ id = "reindeer", label = "Reindeer (7%)", odds = 7 },
			{ id = "nutcracker", label = "Nutcracker (3.5%)", odds = 3.5 },
			{ id = "toymaker", label = "Toymaker (1.5%)", odds = 1.5 },
			{ id = "yeti", label = "Yeti (0.6%)", odds = 0.6 },
			{ id = "krampus", label = "Krampus (0.3%)", odds = 0.3 },
			{ id = "santaClaus", label = "Santa Claus (0.09%)", odds = 0.09 },
			{ id = "northStar", label = "North Star (0.01%)", odds = 0.01 },
		},
		ChristmasClassLabels = {
			"Elf (50%)", "Snowman (25%)", "Gingerbread (12%)", "Reindeer (7%)", "Nutcracker (3.5%)",
			"Toymaker (1.5%)", "Yeti (0.6%)", "Krampus (0.3%)", "Santa Claus (0.09%)", "North Star (0.01%)",
		},
		SnowballCraftOptions = {
			{ label = "All Owned", slot = -1, currency = nil, itemName = nil, cost = 1 },
			{ label = "Snowballs (25k)", slot = 0, currency = "snowball2026", itemName = nil, cost = 25000 },
			{ label = "Orb Snowball", slot = 1, currency = nil, itemName = "orbSnowball", cost = 1 },
			{ label = "Seed Snowball", slot = 2, currency = nil, itemName = "seedSnowball", cost = 1 },
			{ label = "Chocolate Snowball", slot = 3, currency = nil, itemName = "chocolateSnowball", cost = 1 },
			{ label = "Dice Snowball", slot = 4, currency = nil, itemName = "diceSnowball", cost = 1 },
			{ label = "Ticket Snowball", slot = 5, currency = nil, itemName = "ticketSnowball", cost = 1 },
			{ label = "Smoothie Snowball", slot = 6, currency = nil, itemName = "smoothieSnowball", cost = 1 },
			{ label = "Insane Snowball", slot = 7, currency = nil, itemName = "insaneSnowball", cost = 1 },
		},
		SnowballCraftModes = {
			"All Owned", "Snowballs (25k)", "Orb Snowball", "Seed Snowball", "Chocolate Snowball",
			"Dice Snowball", "Ticket Snowball", "Smoothie Snowball", "Insane Snowball",
		},
		ElfTutelDifficulties = {
			{ key = "easy", label = "Easy", color = Color3.fromRGB(86, 212, 128) },
			{ key = "medium", label = "Medium", color = Color3.fromRGB(246, 190, 72) },
			{ key = "hard", label = "Hard", color = Color3.fromRGB(238, 92, 92) },
			{ key = "impossible", label = "Impossible", color = Color3.fromRGB(178, 108, 255) },
		},
		SnowmanFarmModes = { "Legit Farm", "Fast Legit Farm", "Teleport Farm" },
		SnowmanUpgrades = {
			{ id = "christmasBackpackCapacity", label = "Backpack Capacity" },
			{ id = "christmas2026SnowballsMultiplier", label = "Snowballs Multiplier" },
			{ id = "christmasCandiesMultiplier", label = "Candies Multiplier" },
			{ id = "christmasCollectingRange", label = "Collecting Range" },
			{ id = "christmasWalkSpeed", label = "Walk Speed" },
			{ id = "christmasAutoSnowCollecting", label = "Auto Snow Collecting" },
		},
		WinterShopItems = {
			{ id = "santaBooth", label = "Santa Booth", kind = "player" },
			{ id = "santaBag", label = "Santa Bag (x5)", kind = "player" },
			{ id = "winterTicket", label = "Winter Tickets (x100)", kind = "player" },
			{ id = "christmasTreeHoverboard", label = "Christmas Tree Hoverboard", kind = "global" },
			{ id = "tradeTokens", label = "Trade Tokens (x1,000)", kind = "global" },
			{ id = "gingerbreadExclusiveEgg", label = "Gingerbread Exclusive Egg (x3)", kind = "global" },
			{ id = "gingerbreadTutelPet", label = "Gingerbread Tutel Pet", kind = "global" },
		},
		PetRarities = {
			{ label = "Common" }, { label = "Uncommon" }, { label = "Rare" },
			{ label = "Epic" }, { label = "Legendary" }, { label = "Mythical" },
			{ label = "Eternal" }, { label = "Secret" }, { label = "Divine" },
			{ label = "Mysterious" }, { label = "Exclusive" }, { label = "Supreme" },
			{ label = "Ultimate" },
		},
		AuraRarities = {
			{ label = "Common" }, { label = "Uncommon" }, { label = "Rare" },
			{ label = "Epic" }, { label = "Legendary" }, { label = "Mythical" },
			{ label = "Eternal" }, { label = "Secret" }, { label = "Supreme" },
			{ label = "Ultimate" },
		},
		AuraList = {
			{ label = "Sun Aura", arg = "sunAura" },
			{ label = "Nebula Aura", arg = "nebulaAura" },
			{ label = "Solar System Aura", arg = "solarSystemAura" },
			{ label = "Chaos Aura", arg = "chaosAura" },
			{ label = "Plasma Aura", arg = "plasmaAura" },
			{ label = "Archangel Aura", arg = "archangelAura" },
			{ label = "Dark Matter Aura", arg = "darkMatterAura" },
			{ label = "Phoenix Aura", arg = "phoenixAura" },
			{ label = "Starlight Aura", arg = "starlightAura" },
			{ label = "Nova Aura", arg = "novaAura" },
			{ label = "Nightwing Aura", arg = "nightwingAura" },
			{ label = "Money Aura", arg = "moneyAura" },
		},
		ThemeNames = { "Default", "Midnight", "Emerald", "Crimson", "Cosmic", "Winter" },
		DeveloperTabs = {},
		PremiumTabs = {},
		EventTabs = { { name = "Christmas", icon = "🎄" } },
		Tabs = {
			{ name = "Auto Farm", icon = "👑" }, { name = "Eggs", icon = "🥚" },
			{ name = "Axe/Tree", icon = "🪓" }, { name = "Farming", icon = "🌾" },
			{ name = "Pet Crafting", icon = "🐾" }, { name = "Machines/Minigames", icon = "🎮" },
			{ name = "Minions Village", icon = "🔨" }, { name = "Dungeon", icon = "🛡" },
			{ name = "Mining", icon = "⛏" }, { name = "Fishing", icon = "🎣" },
			{ name = "Building", icon = "🏗" }, { name = "Quests", icon = "📜" },
			{ name = "Auto Use", icon = "🧪" },
			{ name = "Auto Claim/Collect", icon = "🎁" },
			{ name = "Misc", icon = "✨" }, { name = "Webhook", icon = "📡" }, { name = "Settings", icon = "⚙" },
		},
		Themes = {
			Default = {
				WindowBg = Color3.fromRGB(19, 23, 28), TopBarBg = Color3.fromRGB(24, 29, 36),
				SidebarBg = Color3.fromRGB(21, 25, 31), CardBg = Color3.fromRGB(32, 38, 46),
				ControlBg = Color3.fromRGB(26, 31, 38), PopupBg = Color3.fromRGB(23, 28, 34),
				ActiveTabBg = Color3.fromRGB(48, 68, 96), CardStroke = Color3.fromRGB(84, 98, 116),
				AccentLine = Color3.fromRGB(64, 145, 255), TextPrimary = Color3.fromRGB(246, 249, 252),
				TextSecondary = Color3.fromRGB(194, 204, 216), TextMuted = Color3.fromRGB(148, 160, 174),
				AccentBlue = Color3.fromRGB(64, 145, 255), SwitchOffBg = Color3.fromRGB(44, 51, 60),
				SwitchOffKnob = Color3.fromRGB(152, 162, 174), SwitchOnBg = Color3.fromRGB(64, 145, 255),
				SwitchOnKnob = Color3.fromRGB(255, 255, 255),
			},
			Midnight = {
				WindowBg = Color3.fromRGB(13, 17, 32), TopBarBg = Color3.fromRGB(18, 24, 45),
				SidebarBg = Color3.fromRGB(15, 20, 38), CardBg = Color3.fromRGB(24, 32, 56),
				ControlBg = Color3.fromRGB(19, 25, 45), PopupBg = Color3.fromRGB(17, 23, 42),
				ActiveTabBg = Color3.fromRGB(54, 72, 128), CardStroke = Color3.fromRGB(86, 108, 168),
				AccentLine = Color3.fromRGB(122, 158, 255), TextPrimary = Color3.fromRGB(244, 247, 255),
				TextSecondary = Color3.fromRGB(188, 202, 236), TextMuted = Color3.fromRGB(142, 158, 198),
				AccentBlue = Color3.fromRGB(122, 158, 255), SwitchOffBg = Color3.fromRGB(34, 44, 76),
				SwitchOffKnob = Color3.fromRGB(146, 162, 200), SwitchOnBg = Color3.fromRGB(122, 158, 255),
				SwitchOnKnob = Color3.fromRGB(255, 255, 255),
			},
			Emerald = {
				WindowBg = Color3.fromRGB(13, 25, 22), TopBarBg = Color3.fromRGB(18, 33, 29),
				SidebarBg = Color3.fromRGB(15, 28, 25), CardBg = Color3.fromRGB(24, 44, 38),
				ControlBg = Color3.fromRGB(19, 36, 31), PopupBg = Color3.fromRGB(17, 32, 28),
				ActiveTabBg = Color3.fromRGB(34, 82, 66), CardStroke = Color3.fromRGB(68, 128, 106),
				AccentLine = Color3.fromRGB(52, 212, 144), TextPrimary = Color3.fromRGB(242, 254, 249),
				TextSecondary = Color3.fromRGB(182, 218, 202), TextMuted = Color3.fromRGB(136, 174, 158),
				AccentBlue = Color3.fromRGB(52, 212, 144), SwitchOffBg = Color3.fromRGB(32, 54, 47),
				SwitchOffKnob = Color3.fromRGB(142, 176, 162), SwitchOnBg = Color3.fromRGB(52, 212, 144),
				SwitchOnKnob = Color3.fromRGB(255, 255, 255),
			},
			Crimson = {
				WindowBg = Color3.fromRGB(27, 15, 19), TopBarBg = Color3.fromRGB(35, 19, 25),
				SidebarBg = Color3.fromRGB(30, 17, 21), CardBg = Color3.fromRGB(46, 26, 33),
				ControlBg = Color3.fromRGB(38, 21, 27), PopupBg = Color3.fromRGB(34, 19, 24),
				ActiveTabBg = Color3.fromRGB(92, 42, 56), CardStroke = Color3.fromRGB(136, 76, 92),
				AccentLine = Color3.fromRGB(245, 82, 118), TextPrimary = Color3.fromRGB(255, 244, 247),
				TextSecondary = Color3.fromRGB(222, 186, 194), TextMuted = Color3.fromRGB(178, 142, 152),
				AccentBlue = Color3.fromRGB(245, 82, 118), SwitchOffBg = Color3.fromRGB(58, 33, 41),
				SwitchOffKnob = Color3.fromRGB(174, 142, 152), SwitchOnBg = Color3.fromRGB(245, 82, 118),
				SwitchOnKnob = Color3.fromRGB(255, 255, 255),
			},
			Cosmic = {
				WindowBg = Color3.fromRGB(13, 11, 26), TopBarBg = Color3.fromRGB(18, 15, 36),
				SidebarBg = Color3.fromRGB(15, 13, 31), CardBg = Color3.fromRGB(24, 20, 48),
				ControlBg = Color3.fromRGB(20, 17, 40), PopupBg = Color3.fromRGB(17, 14, 34),
				ActiveTabBg = Color3.fromRGB(88, 52, 168), CardStroke = Color3.fromRGB(138, 108, 224),
				AccentLine = Color3.fromRGB(168, 112, 255), TextPrimary = Color3.fromRGB(248, 246, 255),
				TextSecondary = Color3.fromRGB(198, 188, 236), TextMuted = Color3.fromRGB(142, 132, 184),
				AccentBlue = Color3.fromRGB(132, 176, 255), SwitchOffBg = Color3.fromRGB(34, 29, 64),
				SwitchOffKnob = Color3.fromRGB(158, 148, 204), SwitchOnBg = Color3.fromRGB(156, 108, 255),
				SwitchOnKnob = Color3.fromRGB(13, 11, 26),
			},
			Winter = {
				WindowBg = Color3.fromRGB(16, 28, 44), TopBarBg = Color3.fromRGB(21, 36, 56),
				SidebarBg = Color3.fromRGB(18, 32, 50), CardBg = Color3.fromRGB(28, 48, 74),
				ControlBg = Color3.fromRGB(22, 39, 60), PopupBg = Color3.fromRGB(20, 35, 55),
				ActiveTabBg = Color3.fromRGB(44, 94, 142), CardStroke = Color3.fromRGB(116, 176, 224),
				AccentLine = Color3.fromRGB(130, 214, 255), TextPrimary = Color3.fromRGB(248, 252, 255),
				TextSecondary = Color3.fromRGB(198, 224, 244), TextMuted = Color3.fromRGB(150, 182, 208),
				AccentBlue = Color3.fromRGB(115, 206, 255), SwitchOffBg = Color3.fromRGB(35, 58, 86),
				SwitchOffKnob = Color3.fromRGB(162, 194, 220), SwitchOnBg = Color3.fromRGB(115, 206, 255),
				SwitchOnKnob = Color3.fromRGB(16, 28, 44),
			},
		},
	}
end

local function formatNum(num)
	if typeof(num) ~= "number" then return tostring(num) end
	if not isFiniteNum(num) then return "0" end
	local absNum = math.abs(num)
	if absNum < 1000 then
		if num % 1 == 0 then return tostring(math.floor(num)) end
		return string.format("%.2f", num):gsub("%.?0+$", "")
	end
	for i = #App.Data.Suffixes, 1, -1 do
		local item = App.Data.Suffixes[i]
		if absNum >= item[1] then
			return string.format("%.2f", num / item[1]):gsub("%.?0+$", "") .. item[2]
		end
	end
	return string.format("%.2e", num)
end

local function formatRebirthPresetLabel(num)
	if typeof(num) ~= "number" then return tostring(num) end
	if not isFiniteNum(num) then return "0" end
	local absNum = math.abs(num)
	if absNum < 1000 then
		if num % 1 == 0 then return tostring(math.floor(num)) end
		return string.format("%.2f", num):gsub("%.?0+$", "")
	end
	for i = #App.Data.Suffixes, 1, -1 do
		local item = App.Data.Suffixes[i]
		if absNum >= item[1] then
			local scaled = num / item[1]
			local rounded = math.floor(scaled + 0.5)
			if math.abs(scaled - rounded) < 1e-6 then
				return tostring(rounded) .. item[2]
			end
			return string.format("%.2f", scaled):gsub("%.?0+$", "") .. item[2]
		end
	end
	return string.format("%.2e", num)
end

local function parseNumberValue(raw)
	if typeof(raw) == "number" then return isFiniteNum(raw) and raw or 0 end
	if raw == nil then return 0 end
	local str = tostring(raw)
	local numPart, sufPart = str:match("^%s*([%-+]?[%d%.]+)%s*(%a*)%s*$")
	local base = tonumber(numPart)
	if not isFiniteNum(base) then
		local cleaned = (str:gsub(",", "")):gsub("%s+", "")
		local n = tonumber(cleaned)
		return isFiniteNum(n) and n or 0
	end
	if not sufPart or sufPart == "" then return base end
	local mult = App.Data.Multipliers[string.lower(sufPart)]
	if isFiniteNum(mult) then
		local prod = base * mult
		return isFiniteNum(prod) and prod or base
	end
	return base
end

local function buildRebirthPresets(liveList)
	local presets = {
		{ label = "Max", isMax = true, sequential250De = false },
		{ label = "Max v2", isMax = true, sequential250De = true },
	}
	local rebList = (type(liveList) == "table" and #liveList > 0) and liveList or nil
	if not rebList then
		pcall(function()
			local sharedFolder = ReplicatedStorage:FindFirstChild("Shared") or ReplicatedStorage:WaitForChild("Shared", 5)
			local listFolder = sharedFolder and (sharedFolder:FindFirstChild("List") or sharedFolder:WaitForChild("List", 5))
			local rebMod = listFolder and (listFolder:FindFirstChild("Rebirths") or listFolder:WaitForChild("Rebirths", 5))
			if rebMod then
				local r = require(rebMod)
				if type(r) == "table" and #r > 0 then
					rebList = r
					App.sharedRebirthsList = r
				end
			end
		end)
	end
	if type(rebList) == "table" and #rebList > 0 then
		App.rebirthPresetsFromLive = true
	else
		App.rebirthPresetsFromLive = false
		rebList = {
			1, 5, 10, 25, 50, 100, 200, 500, 1000, 2500, 5000, 10000, 15000, 25000, 50000,
			100000, 200000, 500000, 1000000, 2500000, 5000000, 10000000, 25000000, 50000000,
			100000000, 250000000, 500000000, 1000000000, 2500000000, 5000000000, 10000000000,
			25000000000, 50000000000, 150000000000, 500000000000, 1000000000000, 5000000000000,
			25000000000000, 100000000000000, 250000000000000, 500000000000000, 1000000000000000,
			2500000000000000, 10000000000000000, 25000000000000000, 1e17, 2.5e17, 5e17, 1e18,
			5e18, 2.5e19, 1e20, 2.5e20, 1e21, 5e21, 2.5e22, 1e23, 5e23, 1e24, 5e24, 2.5e25,
			1e26, 5e26, 2.5e27, 1e28, 5e28, 2.5e29, 1e30, 1e31, 5e31, 2.5e32, 1e33, 1e34,
			5e34, 2.5e35, 1e36, 1e37, 5e37, 2.5e38, 1e39, 1e40, 5e40,
		}
	end
	for key, val in ipairs(rebList) do
		if type(val) == "number" then
			table.insert(presets, { label = formatNum(val), amount = val, args = { key } })
		end
	end
	return presets
end

local function ensurePresetCapacity(targetIdx)
	if not App.RebirthPresets or #App.RebirthPresets < 3 then
		App.RebirthPresets = buildRebirthPresets(App.sharedRebirthsList)
		App.TARGET_1_UD_INDEX = nil
	end
	if #App.RebirthPresets > 0 then
		local curIdx = tonumber(App.State.RebirthModeIndex)
		if type(curIdx) ~= "number" or curIdx < 1 or curIdx > #App.RebirthPresets then
			App.State.RebirthModeIndex = math.clamp(math.floor(curIdx or 1), 1, #App.RebirthPresets)
		end
	end
end

local function normalizeMode(val, list, fallback)
	local low = string.lower(tostring(val or ""))
	for _, item in ipairs(list) do
		if string.lower(item) == low then return item end
	end
	return fallback
end

local function normalizeAmount(val)
	local n = tonumber(val)
	if n and isFiniteNum(n) and n > 0 then
		return math.floor(n)
	end
	return 1
end

local function buildInitialState()
	return {
		Running = true, AutoClick = false, AutoRebirth = false, AutoUpgradeRebirths = false,
		AutoEquipBestPets = false, SelectedPetTeams = { Default = true }, AutoEquipBestAura = false, AutoUpgradeSkills = false,
		SelectedSkillCategories = { Dungeons = true }, RebirthModeIndex = 1, RebirthDelay = 0.1,
		MaxV2After1NDefaultDelay = 0,
		MaxV2DelaysAfter1N = {
			["1N"] = 0.2, ["5N"] = 0.2, ["25N"] = 0.35, ["100N"] = 0.65,
			["500N"] = 2, ["1De"] = 3, ["10De"] = 5, ["50De"] = 5, ["250De"] = 10,
		},
		UpgradeDelay = 1.0, EquipPetsDelay = PET_EQUIP_DEFAULT_DELAY,
		SelectedUpgrades = {}, ActiveTab = "Auto Farm", AutoUseSection = "Potion", SearchQuery = "", ConfigName = "",
		SelectedConfig = "--", AutoloadConfig = "none", AutoSaveConfig = false,
		TransparencyPercent = DEFAULT_TRANSPARENCY, ThemeName = "Default", MaxGain01s = 0, MaxGain03s = 0,
		MaxLastTier = "None", CircusGamemode = "Normal", AutoPlayCircus = false,
		MaxCircusAutoClickLuck = false, FrozenTreasureGamemode = "Normal", AutoPlayFrozenTreasure = false,
		AutoPlayCarnival = false, CarnivalClaimTier = "16: Illusion Beast (Galaxy Shiny)",
		AutoClaimAchievements = false, PlaytimeRewardsTimer = 0.5, AutoClaimPlaytimeRewards = false,
		AutoClaimPrestige = false, AutoClaimItemSupplyBox = false, AutoClaimAncientRewards = false,
		AncientRewardsDelay = ANCIENT_REWARDS_FIXED_DELAY, SelectedAuraDice = {},
		SelectedDiscontinuedAuraDice = {}, AutoRollAura = false, SelectedPotions = {},
		PotionsUseAmount = 1, AutoUsePotions = false, SelectedFruits = {},
		FruitsUseAmount = 1, AutoUseFruits = false, SelectedSmoothie = {},
		SmoothieUseAmount = 1, AutoUseSmoothie = false, SelectedStars = {},
		StarsUseAmount = 1, AutoUseStars = false, SelectedBoxes = {},
		BoxesUseAmount = 1, AutoOpenBoxes = false, SelectedAncientGamepasses = {},
		AutoBuyAncientGamepasses = false, AutoSpinAncientWheel = false, AncientWheelMode = "Normal",
		AutoFishing = false, FishingLocation = "Fishing Bay",
		AutoUpgradeFishingRod = false, FishingRodUpgradeMode = "Auto Upgrade",
		AutoSellFish = false, AutoFishingUpgrades = false,
		AutoCompleteFishdex = false, AutoCollectFishdexRewards = false,
		SelectedFishdexLocations = { ["Fishing Bay"] = true },
		SelectedFishdexMutations = { Normal = true },
		AutoCollectChests = false, AutoCollectMiniChests = false,
		AutoGardenPlant = false,
		SelectedGardenSeeds = { ["Basic Seed"] = true, ["Epic Seed"] = true, ["Ultra Seed"] = true, ["Insane Seed"] = true, ["Chaos Seed"] = true },
		GardenSeedOrder = "Worst First",
		AutoGardenCollect = false,
		SelectedFarmUpgrades = { Apples = true, Carrots = true, Grapes = true, Strawberries = true, Pineapples = true, Bananas = true },
		AutoFarmUpgrades = false, AutoFarmerUpgrades = false, AutoCollectFruits = false,
		AutoOpenTapOrb = false, SelectedTapOrb = "Basic Orb", TapOrbOpenAmount = "1",
		AutoTapForge = false, SelectedTapForgeSkins = {}, AutoEquipTapSkin = false,
		AutoCollectItems = false, AutoCompleteTutorial = false,
		PotatoMode = false, MuteMusic = false, MuteSound = false, HidePopUps = false, HideAuras = false,
		HideBoosts = false, DisableCameraShake = false, DisableWeatherParticles = false, DisableBoostsList = false,
		OgPetsAnimations = false, HideTradingStats = false, HideYourNickname = false,
		HideYourPets = false, HideOtherPets = false, HidePetsInfo = false, CustomVisiblePets = false,
		DisableChatChannels = false, HideServerTips = false, HideMythicalNotification = false,
		HideEternalNotification = false, HideHatchGlobalNotification = false, HideAurasGlobalNotification = false,
		DisableAutoArchive = false, DisableShinyCrafting = false, LockAutoClicker = false,
		SelectedEgg = "Basic", EggHatchMode = "1", AutoHatch = false, HideHatchAnimation = false,
		AutoWinterRewards = false,
		AutoClaimDailyReward = false,
		DungeonMode = "Basic", AutoPlayDungeon = false, AutoEquipBestDungeonPets = false,
		WebhookUrl = "",
		WebhookPetsEnabled = false,
		WebhookPetRarities = { Secret = true, Eternal = true, Exclusive = true },
		WebhookAurasEnabled = false,
		WebhookAuras = {},
		WebhookExclusiveEggsEnabled = false,
		WebhookIgnoreF2PExclusiveEggs = true,
		WebhookDropsEnabled = true,
		WebhookTradesEnabled = true,
		WebhookBoothBuyEnabled = false,
		WebhookBoothSellEnabled = false,
		AutoChristmasUpgrade = false,
		SelectedChristmasUpgrades = {
			["Christmas Candies Multiplier"] = true,
			["Christmas Pets Equipped"] = true,
			["Christmas Eggs Opened"] = true,
			["Snowballs Multiplier"] = true,
			["Backpack Capacity"] = true,
			["Max Gifts Per Delivery"] = true,
		},
		AutoChristmasPrestige = false,
		AutoChristmasTree = false,
		AutoChristmasClasses = false, ChristmasClassTarget = "Toymaker (1.5%)",
		AutoDeliveryGift = false, AutoSnowman = false, SnowmanFarmMode = "Legit Farm",
		AutoSnowmanUpgrades = false,
		SelectedSnowmanUpgrades = {
			["Backpack Capacity"] = true,
			["Snowballs Multiplier"] = true,
			["Candies Multiplier"] = true,
			["Collecting Range"] = true,
			["Walk Speed"] = true,
			["Auto Snow Collecting"] = true,
		},
		AutoChristmasBackpackUpgrader = false,
		AutoWinterShop = false,
		SelectedWinterShopItems = {
			["Santa Booth"] = true,
			["Santa Bag (x5)"] = true,
			["Winter Tickets (x100)"] = true,
			["Christmas Tree Hoverboard"] = true,
			["Trade Tokens (x1,000)"] = true,
			["Gingerbread Exclusive Egg (x3)"] = true,
			["Gingerbread Tutel Pet"] = true,
		},
		AutoSnowballMachine = false, SnowballCraftMode = "All Owned",
		AutoCompleteSantaPass = false, AutoClaimSantaPass = false,
		AutoCompleteElfTutel = false, SelectedElfTutelQuests = {},
		TradingMainUsername = "", TradingAltUsername = "",
		AutoAcceptTrade = false, AutoTradingMain = false, AutoTradingAlt = false,
		AutoAuraEnchant = false, SelectedAuraEnchantTarget = "Best", SelectedAuraEnchantGuid = "",
		SelectedAuraEnchants = {},
		AutoMiscAuraEnchant = false, SelectedMiscAuraEnchantTarget = "", SelectedMiscAuraEnchantGuid = "",
		SelectedMiscAuraEnchants = {},
		AutoMine = false, MineMode = "Normal Ores", MineFarmMode = "Teleport Farm",
		AutoUpgradePickaxe = false, AutoEnchantPickaxe = false, PickaxeRuneTier = "Tier 1",
		AutoMineUpgrades = false, SelectedMineUpgrades = {},
		AutoOreProcessor = false, SelectedOreProcessorRecipes = {},
		AutoUndergroundMarket = false, SelectedMarketSlots = { ["Slot 1"] = true, ["Slot 2"] = true, ["Slot 3"] = true, ["Slot 4"] = true, ["Slot 5"] = true },
		AutoClaimMinerQuests = false,
		AutoBuildSelected = false, AutoBuildAll = false, AutoBuildClan = false, SelectedBuildings = {},
		AutoFarmTree = false, TreeFarmMode = "Teleport Farm", SelectedTreeGroups = {},
		AutoUpgradeAxe = false, AutoForestUpgrades = false, SelectedForestUpgrades = {},
		AutoLumberjackClaim = false, AutoLumberjackUpgrade = false, AutoLumberjackSend = false,
		LumberjackMapId = "spawn", LumberjackHours = "1",
		BoothSniperAutoBuy = false, BoothSniperCategory = "All", BoothSniperTargets = {},
	}
end


local function useTrackedEntry(opts)
	if not opts or not opts.entry then return false, "no_entry" end
	return App.useEntryFromInventory(opts.entry, opts.amount, opts.itemClass)
end

local function getAllTabs()
	local out = {}
	for _, t in ipairs(App.Data.DeveloperTabs or {}) do table.insert(out, t) end
	for _, t in ipairs(App.Data.PremiumTabs or {}) do table.insert(out, t) end
	for _, t in ipairs(App.Data.EventTabs or {}) do table.insert(out, t) end
	for _, t in ipairs(App.Data.Tabs or {}) do table.insert(out, t) end
	return out
end

local function getSelectedEntries(listData, mapData)
	local list = {}
	for _, entry in ipairs(listData) do
		if mapData[entry.label] then table.insert(list, entry) end
	end
	return list
end

local function openSelectedBoxesOnce(amount)
	if not App.State.Running or App.Busy.OpenBoxesOnce then return end
	local selected = getSelectedEntries(App.Data.Boxes, App.State.SelectedBoxes)
	if #selected == 0 then return end
	App.Busy.OpenBoxesOnce = true
	task.spawn(function()
		local amt = tonumber(amount) or normalizeAmount(App.State.BoxesUseAmount)
		for _, entry in ipairs(selected) do
			if not App.State.Running then break end
			useTrackedEntry({ entry = entry, itemClass = "box", amount = amt })
		end
		App.Busy.OpenBoxesOnce = false
	end)
end

local function ensurePoolWorkers(cfg)
	if not App.State.Running or not App.State[cfg.stateKey] or App[cfg.runningKey] >= cfg.workers then return end
	for _ = 1, cfg.workers - App[cfg.runningKey] do
		App[cfg.runningKey] += 1
		task.spawn(function()
			while App.State.Running and App.State[cfg.stateKey] do
				local listData = App.Data[cfg.dataKey]
				local mapData = App.State[cfg.mapKey]
				local amt = normalizeAmount(App.State[cfg.amountKey])
				local usedAny = false
				if type(listData) == "table" and type(mapData) == "table" then
					for i = 1, #listData do
						if not App.State.Running or not App.State[cfg.stateKey] then break end
						local entry = listData[i]
						if entry and mapData[entry.label] then
							local ok = useTrackedEntry({
								entry = entry,
								itemClass = cfg.itemClass,
								amount = amt,
							})
							if ok then
								usedAny = true
								task.wait(0.05)
							end
						end
					end
				end
				task.wait(usedAny and cfg.delay or math.max(cfg.delay, 0.55))
			end
			App[cfg.runningKey] -= 1
		end)
	end
end

local function ensureAutoBoxWorkers()
	ensurePoolWorkers({
		stateKey = "AutoOpenBoxes", runningKey = "autoBoxWorkersRunning", workers = BOX_WORKERS,
		dataKey = "Boxes", mapKey = "SelectedBoxes", amountKey = "BoxesUseAmount",
		itemClass = "box", delay = BOX_AUTO_DELAY,
	})
end

local function ensureAutoPotionWorkers()
	ensurePoolWorkers({
		stateKey = "AutoUsePotions", runningKey = "autoPotionWorkersRunning", workers = POTION_WORKERS,
		dataKey = "Potions", mapKey = "SelectedPotions", amountKey = "PotionsUseAmount",
		itemClass = "potion", delay = POTION_AUTO_DELAY,
	})
end

local function ensureAutoFruitWorkers()
	ensurePoolWorkers({
		stateKey = "AutoUseFruits", runningKey = "autoFruitWorkersRunning", workers = FRUIT_WORKERS,
		dataKey = "Fruits", mapKey = "SelectedFruits", amountKey = "FruitsUseAmount",
		itemClass = "fruit", delay = FRUIT_AUTO_DELAY,
	})
end

local function getExactKnitService(svcName)
	if type(App.cachedExactServices) ~= "table" then
		App.cachedExactServices = {}
	end
	local cached = App.cachedExactServices[svcName]
	if type(cached) == "table" then return cached end
	local k = App.cachedKnit
	if type(k) ~= "table" then
		local okK, mod = pcall(function()
			local pkg = ReplicatedStorage:FindFirstChild("Packages")
			local km = pkg and pkg:FindFirstChild("Knit")
			return km and require(km)
		end)
		if okK and type(mod) == "table" then
			k = mod
			App.cachedKnit = mod
		end
	end
	if type(k) == "table" and type(k.GetService) == "function" then
		local okS, svc = pcall(k.GetService, svcName)
		if okS and type(svc) == "table" then
			App.cachedExactServices[svcName] = svc
			return svc
		end
	end
	return nil
end


local function getLivePlayerDataForPets()
	if type(App.getLiveGameData) == "function" then
		return App.getLiveGameData()
	end
	return nil
end

local function executeAutoPetEquip()
	if App.executeAutoPetEquip then
		return App.executeAutoPetEquip()
	end
end

do
	local function getSelectedPetTeamConfigs()
		local out = {}
		local sel = App.State and App.State.SelectedPetTeams
		if type(sel) ~= "table" then return out end
		for _, item in ipairs(PET_TEAM_OPTIONS) do
			if sel[item.label] then
				table.insert(out, item)
			end
		end
		return out
	end

	local function getPetEquipService()
		if type(App.cachedPetService) == "table" and type(App.cachedPetService.equipPet) == "function" then
			return App.cachedPetService
		end
		local ok, svc = pcall(function()
			local pkg = ReplicatedStorage:FindFirstChild("Packages")
			local knitMod = pkg and pkg:FindFirstChild("Knit")
			local Knit_m = App.cachedKnit or (knitMod and require(knitMod))
			return Knit_m and Knit_m.GetService("PetService")
		end)
		if ok and type(svc) == "table" and type(svc.equipPet) == "function" then
			App.cachedPetService = svc
			return svc
		end
		return nil
	end

	local function getPetEquipModules()
		if not App.cachedUtilMod then
			pcall(function() App.cachedUtilMod = require(ReplicatedStorage.Shared.Util) end)
		end
		if not App.valuesTableCache then
			pcall(function() App.valuesTableCache = require(ReplicatedStorage.Shared.Values) end)
		end
		if not App.sharedPetsDir then
			pcall(function() App.sharedPetsDir = require(ReplicatedStorage.Shared.List.Pets.Pets) end)
		end
		return App.cachedUtilMod, App.valuesTableCache, App.sharedPetsDir
	end

	local function getTeamEquipLimit(data, teamCfg, valuesTbl)
		local limit = 8
		if type(valuesTbl) ~= "table" then return limit end
		local fn = valuesTbl.petsEquipped
		if teamCfg.teamId == "mine" then
			fn = valuesTbl.minePetsEquipped or fn
		elseif teamCfg.teamId == "fishing" then
			fn = valuesTbl.fishingPetsEquipped or fn
		elseif teamCfg.teamId == "christmas" then
			fn = valuesTbl.christmas2026PetsEquipped or fn
		end
		if type(fn) == "function" then
			local okL, lim = pcall(fn, LocalPlayer, data)
			if okL and type(lim) == "number" and lim > 0 then
				limit = math.floor(lim)
			end
		end
		return limit
	end

	local function getSpecialMultFilterForTeam(teamId)
		if teamId == "christmas" then return "christmasCandy" end
		if teamId == "mine" then return "pickaxeDamage" end
		if teamId == "fishing" then return "fishCoins" end
		return nil
	end

	local function computeCheapPetInvSignature(data, selectedTeams)
		local inv = data and data.inventory and data.inventory.pet
		if type(inv) ~= "table" then return "0:0:0" end
		local stacks, totalAmt, rough = 0, 0, 0
		for _, rec in pairs(inv) do
			if type(rec) == "table" then
				stacks += 1
				local am = tonumber(rec.am) or 1
				totalAmt += am
				local nm = rec.nm
				local nmLen = type(nm) == "string" and #nm or 0
				local ti = tonumber(rec.ti) or 0
				local sh = rec.sh and 1 or 0
				rough += nmLen + ti * 7 + sh * 13
			end
		end
		local eqParts = {}
		if selectedTeams then
			for i, teamCfg in ipairs(selectedTeams) do
				local eq = data[teamCfg.teamKey]
				local cnt = 0
				if type(eq) == "table" then
					for _ in pairs(eq) do cnt += 1 end
				end
				eqParts[i] = teamCfg.teamKey .. "=" .. tostring(cnt)
			end
		end
		return tostring(stacks) .. ":" .. tostring(totalAmt) .. ":" .. tostring(rough) .. "|" .. table.concat(eqParts, ",")
	end

	local function buildExactBestPetIdsForTeam(data, teamCfg, utilMod, valuesTbl, petsDir)
		if type(data) ~= "table" or type(data.inventory) ~= "table" or type(data.inventory.pet) ~= "table" then
			return {}, {}
		end
		local limit = getTeamEquipLimit(data, teamCfg, valuesTbl)
		local specialKey = getSpecialMultFilterForTeam(teamCfg.teamId)
		local itemUtils = (type(utilMod) == "table" and type(utilMod.itemUtils) == "table") and utilMod.itemUtils or nil
		local petUtils = (type(utilMod) == "table" and type(utilMod.petUtils) == "table") and utilMod.petUtils or nil
		local getItemFn = (itemUtils and type(itemUtils.getItemFromId) == "function") and itemUtils.getItemFromId or nil
		local createItemFn = (itemUtils and type(itemUtils.createItemFromData) == "function") and itemUtils.createItemFromData or nil

		local avgMult = nil
		if not specialKey and petUtils and type(petUtils.getAverageMultiplier) == "function" then
			local okAvg, resAvg = pcall(petUtils.getAverageMultiplier, data)
			if okAvg and type(resAvg) == "number" then avgMult = resAvg end
		end
		local multOpts = { ignoreServer = true, averageMultiplier = avgMult }

		local entries = {}
		for guid, rec in pairs(data.inventory.pet) do
			if type(guid) == "string" and guid ~= "" and type(rec) == "table" and type(rec.nm) == "string" then
				local amt = math.floor(tonumber(rec.am) or 1)
				if amt > 0 then
					local itemObj = nil
					if getItemFn then
						local okI, obj = pcall(getItemFn, data, guid)
						if okI and obj then itemObj = obj end
					end
					if not itemObj and createItemFn then
						local okI, obj = pcall(createItemFn, rec)
						if okI and obj then itemObj = obj end
					end
					if itemObj and type(itemObj.getAmount) == "function" then
						local okA, a = pcall(itemObj.getAmount, itemObj)
						if okA and tonumber(a) and tonumber(a) > 0 then
							amt = math.floor(tonumber(a))
						end
					end

					if specialKey then
						local spName = nil
						if itemObj and type(itemObj.getSpecialMultiplierName) == "function" then
							local okN, n = pcall(itemObj.getSpecialMultiplierName, itemObj)
							if okN and type(n) == "string" then spName = n end
						end
						if spName == specialKey then
							local score = 0
							if itemObj and type(itemObj.getSpecialMultiplierAmount) == "function" then
								local okV, v = pcall(itemObj.getSpecialMultiplierAmount, itemObj, data)
								if okV and tonumber(v) then score = tonumber(v) end
							end
							entries[#entries + 1] = { guid = guid, amt = amt, score = score }
						end
					else
						local score = nil
						if itemObj and type(itemObj.getMultiplier) == "function" then
							local okM, m = pcall(itemObj.getMultiplier, itemObj, data, multOpts)
							if okM and tonumber(m) then score = tonumber(m) end
						end
						if not score then
							local cfg = type(petsDir) == "table" and petsDir[rec.nm] or nil
							local tierMult = (tonumber(rec.ti) == 2 and 1.5) or (tonumber(rec.ti) == 3 and 2) or (tonumber(rec.ti) == 4 and 3) or (tonumber(rec.ti) == 5 and 5) or 1
							score = ((cfg and tonumber(cfg.multiplier)) or tonumber(rec.mu) or 1) * tierMult
						end
						entries[#entries + 1] = { guid = guid, amt = amt, score = score }
					end
				end
			end
		end

		table.sort(entries, function(a, b)
			if a.score ~= b.score then return a.score > b.score end
			if a.amt ~= b.amt then return a.amt > b.amt end
			return a.guid < b.guid
		end)

		local targetIds, targetCounts = {}, {}
		for _, row in ipairs(entries) do
			if #targetIds >= limit then break end
			for _ = 1, row.amt do
				if #targetIds >= limit then break end
				targetIds[#targetIds + 1] = row.guid
				targetCounts[row.guid] = (targetCounts[row.guid] or 0) + 1
			end
		end
		return targetIds, targetCounts
	end

	local function buildCountsSignature(countsMap)
		local parts = {}
		for guid, cnt in pairs(countsMap) do
			parts[#parts + 1] = tostring(guid) .. ":" .. tostring(cnt)
		end
		table.sort(parts)
		return table.concat(parts, "|")
	end

	function App.executeAutoPetEquip()
		if not App.State.Running or not App.State.AutoEquipBestPets then return end
		if _G.isTrading or App.activeTradePartner then return end
		local selectedTeams = getSelectedPetTeamConfigs()
		if #selectedTeams == 0 then return end
		local data = getLivePlayerDataForPets()
		if type(data) ~= "table" then return end

		local now = os.clock()
		local invSig = computeCheapPetInvSignature(data, selectedTeams)
		if not App.petEquipDirty and App.lastPetEquipInvSig == invSig and (now - (App.lastPetEquipFullCheckAt or 0)) < 15 then
			return
		end

		local petSvc = getPetEquipService()
		if not petSvc then return end

		App.petEquipDirty = false
		App.lastPetEquipInvSig = invSig
		App.lastPetEquipFullCheckAt = now
		local utilMod, valuesTbl, petsDir = getPetEquipModules()
		App.lastEquippedTeamSigs = App.lastEquippedTeamSigs or {}
		for _, teamCfg in ipairs(selectedTeams) do
			if not App.State.Running or not App.State.AutoEquipBestPets then break end
			local targetIds, targetCounts = buildExactBestPetIdsForTeam(data, teamCfg, utilMod, valuesTbl, petsDir)
			if #targetIds > 0 then
				local curTeamTbl = type(data[teamCfg.teamKey]) == "table" and data[teamCfg.teamKey] or {}
				local curIds, curUnique, targetUnique, matchCount = {}, 0, 0, 0
				for k, _ in pairs(curTeamTbl) do
					curIds[#curIds + 1] = k
					curUnique += 1
					if targetCounts[k] then matchCount += 1 end
				end
				for _ in pairs(targetCounts) do targetUnique += 1 end

				local targetSig = buildCountsSignature(targetCounts)
				local keysMatch = (curUnique == targetUnique and matchCount == targetUnique)
				local alreadySynced = keysMatch and (App.lastEquippedTeamSigs[teamCfg.teamKey] == targetSig)

				if not alreadySynced then
					local flags = {}
					if teamCfg.teamId and teamCfg.teamId ~= "default" then
						flags[teamCfg.teamId] = true
					end
					if #curIds > 0 and type(petSvc.unequipPet) == "function" then
						pcall(petSvc.unequipPet, petSvc, curIds, flags)
					end
					local okEq, resEq = pcall(petSvc.equipPet, petSvc, targetIds, flags)
					if okEq and resEq ~= false then
						App.lastEquippedTeamSigs[teamCfg.teamKey] = targetSig
					end
				end
			end
			task.wait(0.05)
		end
	end

	function App.getBestPetGuidsForTrade(data, maxCount)
		local cap = math.max(1, math.floor(tonumber(maxCount) or 8))
		if type(data) ~= "table" or type(data.inventory) ~= "table" or type(data.inventory.pet) ~= "table" then
			return {}
		end
		local utilMod, _, petsDir = getPetEquipModules()
		local itemUtils = (type(utilMod) == "table" and type(utilMod.itemUtils) == "table") and utilMod.itemUtils or nil
		local createItemFn = (itemUtils and type(itemUtils.createItemFromData) == "function") and itemUtils.createItemFromData or nil
		local candidates = {}

		for guid, rec in pairs(data.inventory.pet) do
			if type(guid) == "string" and guid ~= "" and type(rec) == "table" and type(rec.nm) == "string" then
				local amt = math.floor(tonumber(rec.am) or 1)
				local cfg = type(petsDir) == "table" and petsDir[rec.nm] or nil
				local untradeable = (type(cfg) == "table" and cfg.untradeable == true)
				local locked = (rec.lk == true)
				local score = nil

				if not untradeable and not locked and amt > 0 and createItemFn then
					local okItem, itemObj = pcall(createItemFn, rec)
					if okItem and itemObj then
						if type(itemObj.isUntradeable) == "function" then
							local okU, resU = pcall(itemObj.isUntradeable, itemObj)
							if okU and resU == true then untradeable = true end
						end
						if not untradeable and type(itemObj.getLocked) == "function" then
							local okL, resL = pcall(itemObj.getLocked, itemObj)
							if okL and resL == true then locked = true end
						end
						if not untradeable and not locked and type(itemObj.getAmount) == "function" then
							local okA, resA = pcall(itemObj.getAmount, itemObj)
							if okA and tonumber(resA) then amt = math.floor(tonumber(resA)) end
						end
						if not untradeable and not locked and amt > 0 and type(itemObj.getMultiplier) == "function" then
							local okM, resM = pcall(itemObj.getMultiplier, itemObj)
							if okM and tonumber(resM) then score = tonumber(resM) end
						end
					end
				end

				if not untradeable and not locked and amt > 0 then
					if not score then
						local tierMult = (tonumber(rec.ti) == 2 and 1.5) or (tonumber(rec.ti) == 3 and 2) or (tonumber(rec.ti) == 4 and 3) or (tonumber(rec.ti) == 5 and 5) or 1
						score = ((cfg and tonumber(cfg.multiplier)) or tonumber(rec.mu) or 1) * tierMult
					end
					candidates[#candidates + 1] = {
						guid = guid,
						name = rec.nm,
						amt = amt,
						score = score,
					}
				end
			end
		end

		table.sort(candidates, function(a, b)
			if a.score ~= b.score then return a.score > b.score end
			if a.amt ~= b.amt then return a.amt > b.amt end
			return a.guid < b.guid
		end)

		local out, remaining = {}, cap
		for _, row in ipairs(candidates) do
			if remaining <= 0 then break end
			local take = math.min(remaining, row.amt)
			if take > 0 then
				table.insert(out, { guid = row.guid, class = "pet", name = row.name, amount = take })
				remaining -= take
			end
		end
		return out
	end

	local function getSharedAurasTable()
		if type(App.sharedAuras) == "table" then return App.sharedAuras end
		pcall(function()
			local sh = ReplicatedStorage:FindFirstChild("Shared")
			local list = sh and sh:FindFirstChild("List")
			local items = list and list:FindFirstChild("Items")
			local mod = items and items:FindFirstChild("Auras")
			if mod then
				local tbl = require(mod)
				if type(tbl) == "table" then App.sharedAuras = tbl end
			end
		end)
		return App.sharedAuras
	end

	local function findAuraCfg(auraName, aurasDir)
		if type(aurasDir) ~= "table" or type(auraName) ~= "string" then return nil end
		if type(aurasDir[auraName]) == "table" then return aurasDir[auraName] end
		local low = string.lower(auraName)
		for k, cfg in pairs(aurasDir) do
			if type(cfg) == "table" and (string.lower(tostring(k)) == low or string.lower(tostring(cfg.name or "")) == low) then
				return cfg
			end
		end
		return nil
	end

	local function computeAuraScore(auraName, aurasDir)
		local cfg = findAuraCfg(auraName, aurasDir)
		if type(cfg) ~= "table" then return 0, 0, 999999 end
		local multScore = 0
		if type(cfg.multipliers) == "table" then
			for _, v in pairs(cfg.multipliers) do
				if type(v) == "number" and isFiniteNum(v) then
					multScore += v
				end
			end
		elseif type(cfg.multipliers) == "number" and isFiniteNum(cfg.multipliers) then
			multScore = cfg.multipliers
		end
		local rarityScore = (type(cfg.chance) == "number" and cfg.chance > 0 and isFiniteNum(cfg.chance)) and (1 / cfg.chance) or 0
		local layoutOrder = tonumber(cfg.layoutOrder) or 999999
		return multScore, rarityScore, layoutOrder
	end

	local function getEquippedAuraId(data)
		if type(data) ~= "table" then return nil end
		if type(data.equippedAura) == "string" and data.equippedAura ~= "" then return data.equippedAura end
		if type(data.equippedAuras) == "table" then
			for k, v in pairs(data.equippedAuras) do
				if type(v) == "string" and v ~= "" then return v end
				if v == true and type(k) == "string" and k ~= "" then return k end
			end
		end
		return nil
	end

	function App.executeAutoEquipAura()
		if not App.State.Running or not App.State.AutoEquipBestAura then return end
		local data = getLivePlayerDataForPets()
		if type(data) ~= "table" or type(data.inventory) ~= "table" then return end

		local curEquipped = getEquippedAuraId(data)
		local auraTbl = data.inventory.aura
		local auraStacks, auraTotal = 0, 0
		if type(auraTbl) == "table" then
			for _, rec in pairs(auraTbl) do
				if type(rec) == "table" then
					auraStacks += 1
					auraTotal += (tonumber(rec.am) or 1)
				end
			end
		end
		local auraSig = tostring(auraStacks) .. ":" .. tostring(auraTotal) .. ":" .. tostring(curEquipped or "")
		local now = os.clock()
		if not App.auraEquipDirty and App.lastAuraEquipSig == auraSig and (now - (App.lastAuraEquipCheckAt or 0)) < 15 then
			return
		end
		App.auraEquipDirty = false
		App.lastAuraEquipSig = auraSig
		App.lastAuraEquipCheckAt = now

		local aurasDir = getSharedAurasTable()
		local bestGuid, bestName, bestM, bestR, bestO = nil, nil, -1, -1, math.huge

		local function scanAuraTable(bucketName, tbl)
			if type(tbl) ~= "table" then return end
			local bLow = string.lower(tostring(bucketName or ""))
			for guid, rec in pairs(tbl) do
				if type(guid) == "string" and guid ~= "" and type(rec) == "table" and type(rec.nm) == "string" then
					local clLow = string.lower(tostring(rec.cl or ""))
					local isAura = (clLow == "aura" or bLow == "aura" or bLow == "auras") or (findAuraCfg(rec.nm, aurasDir) ~= nil)
					local amt = tonumber(rec.am) or 1
					if isAura and amt > 0 then
						local m, r, o = computeAuraScore(rec.nm, aurasDir)
						local better = (m > bestM)
							or (m == bestM and r > bestR)
							or (m == bestM and r == bestR and o < bestO)
						if not bestGuid or better then
							bestGuid, bestName, bestM, bestR, bestO = guid, rec.nm, m, r, o
						end
					end
				end
			end
		end

		scanAuraTable("aura", auraTbl)
		if not bestGuid then
			for bucketName, bucketTbl in pairs(data.inventory) do
				if bucketName ~= "pet" and bucketName ~= "aura" then
					scanAuraTable(bucketName, bucketTbl)
				end
			end
		end
		if not bestGuid then return end

		if curEquipped and (curEquipped == bestGuid or curEquipped == bestName) then
			return
		end

		local pSvc = getExactKnitService("PlayerService")
		if type(pSvc) == "table" and type(pSvc.profileEquip) == "function" then
			local ok, res = pcall(function() return pSvc:profileEquip(bestGuid) end)
			local afterData = getLivePlayerDataForPets()
			local afterEq = getEquippedAuraId(afterData)
			if ok and (res == "success" or res == true or afterEq == bestGuid or afterEq == bestName) then
				return
			end
			if afterEq == curEquipped then
				pcall(function() return pSvc:profileEquip(bestName) end)
			end
		end
	end

	function App.executeAutoPrestige()
		if not App.State.Running or not App.State.AutoClaimPrestige then return end
		local pSvc = getExactKnitService("PrestigeService")
		if type(pSvc) ~= "table" or type(pSvc.claim) ~= "function" then return end
		local ok = pcall(function() return pSvc:claim() end)
		if not ok and App.cachedExactServices then
			App.cachedExactServices.PrestigeService = nil
		end
	end

	function App.executeAutoClaimAchievements()
		if not App.State.Running or not App.State.AutoClaimAchievements then return end
		local rewardSvc = App.getRewardService and App.getRewardService() or getExactKnitService("RewardService")
		if type(rewardSvc) ~= "table" or type(rewardSvc.claimAchievement) ~= "function" then return end

		local function claimAch(achKey)
			if App.flushWebhookNow then App.flushWebhookNow() end
			local ok, res = pcall(function()
				return rewardSvc:claimAchievement(achKey)
			end)
			if ok then
				local succ = (res == "success" or res == true)
				if succ and App.flushWebhookSource then
					App.flushWebhookSource("event", "Achievements", 2.0, nil, true)
				end
				return succ, res
			end
			App.cachedRewardService = nil
			if App.cachedExactServices then App.cachedExactServices.RewardService = nil end
			return false
		end

		if type(App.sharedAchievements) ~= "table" then
			pcall(function()
				local sf = ReplicatedStorage:FindFirstChild("Shared")
				local lf = sf and sf:FindFirstChild("List")
				local am = lf and lf:FindFirstChild("Achievements")
				if am then
					local tbl = require(am)
					if type(tbl) == "table" then App.sharedAchievements = tbl end
				end
			end)
		end

		local data = getLivePlayerDataForPets()
		if type(App.sharedAchievements) == "table" and type(data) == "table" and type(data.claimedAchievements) == "table" then
			local claimable = {}
			for achKey, achCfg in pairs(App.sharedAchievements) do
				if type(achKey) == "string" and type(achCfg) == "table" and type(achCfg.list) == "table" and type(achCfg.getValue) == "function" then
					local tierIdx = 1
					for claimedKey, _ in pairs(data.claimedAchievements) do
						if string.find(tostring(claimedKey), achKey, 1, true) then
							tierIdx = tierIdx + 1
						end
					end
					local tierCfg = achCfg.list[tierIdx]
					if type(tierCfg) == "table" and type(tierCfg.amount) == "number" then
						local okVal, curVal = pcall(achCfg.getValue, data)
						if okVal and type(curVal) == "number" and curVal >= tierCfg.amount then
							table.insert(claimable, achKey)
						end
					end
				end
			end
			if #claimable == 0 then return end
			for i, achKey in ipairs(claimable) do
				if not App.State.Running or not App.State.AutoClaimAchievements then break end
				if i > 1 then task.wait(0.1) end
				claimAch(achKey)
			end
			return
		end

		local keys, seen = {}, {}
		local function addKey(k)
			if type(k) == "string" and k ~= "" and not seen[k] then
				seen[k] = true
				table.insert(keys, k)
			end
		end

		local function collectFromList(tbl)
			if type(tbl) ~= "table" then return end
			for k, v in pairs(tbl) do
				if type(k) == "string" then
					addKey(k)
					if type(v) == "table" and type(v.id) == "string" then addKey(v.id) end
				elseif type(v) == "table" then
					if type(v.id) == "string" then addKey(v.id)
					elseif type(v.key) == "string" then addKey(v.key)
					elseif type(v.name) == "string" then addKey(v.name) end
				elseif type(v) == "string" then
					addKey(v)
				end
			end
		end

		collectFromList(App.sharedAchievements)
		if type(data) == "table" and type(data.achievements) == "table" then
			for k in pairs(data.achievements) do addKey(k) end
		end
		if #keys == 0 then
			for _, k in ipairs({
				"christmasEvent2026", "rebirths", "eggsOpened", "auraRolls", "timePlayed",
				"playtimeRewards", "fruitsCollected", "treesDestroyed", "fallingStarsCollected",
				"eternalsHatched", "secretsHatched", "divineHatched", "mysteriousHatched",
				"fruitsConsumed", "potionsUsed", "dungeon", "fishing", "honey", "tapOrbs",
				"totalVillageCoins",
			}) do
				addKey(k)
			end
		end

		for i, achKey in ipairs(keys) do
			if not App.State.Running or not App.State.AutoClaimAchievements then break end
			if i > 1 then task.wait(0.1) end
			claimAch(achKey)
		end
	end

	local function getLocalKnit()
		if type(App.cachedKnit) == "table" then return App.cachedKnit end
		local ok, k = pcall(function()
			local pkg = ReplicatedStorage:FindFirstChild("Packages")
			local km = pkg and pkg:FindFirstChild("Knit")
			return km and require(km)
		end)
		if ok and type(k) == "table" then
			App.cachedKnit = k
			return k
		end
		return nil
	end

	local function getLocalKnitService(svcName)
		local k = getLocalKnit()
		if not k or type(k.GetService) ~= "function" then return nil end
		local ok, svc = pcall(k.GetService, svcName)
		return (ok and type(svc) == "table") and svc or nil
	end

	local function getLocalServerTime()
		local k = getLocalKnit()
		if k and type(k.serverTimeNow) == "number" then return k.serverTimeNow end
		local ok, st = pcall(function() return workspace:GetServerTimeNow() end)
		if ok and type(st) == "number" then return st end
		return os.time()
	end

	function App.hookSupplyDropEvents()
		if App.supplyDropConn then return end
		local evSvc = getLocalKnitService("EventService")
		if evSvc and evSvc.spawnSupplyDrop and type(evSvc.spawnSupplyDrop.Connect) == "function" then
			App.pendingSupplyDrops = App.pendingSupplyDrops or {}
			App.supplyDropConn = trackConn(evSvc.spawnSupplyDrop:Connect(function(payload)
				if type(payload) == "table" and payload.supplyDropId ~= nil then
					local id = payload.supplyDropId
					local dropAt = (tonumber(payload.spawnedAt) or os.time()) + 180
					App.pendingSupplyDrops[tostring(id)] = {
						id = id,
						readyAt = os.clock() + math.max(0, dropAt - os.time()),
						expireAt = os.clock() + 1500,
						lastTryAt = 0,
					}
				end
			end))
		end
	end

	function App.executeAutoClaimSupplyBox()
		if not App.State.Running or not App.State.AutoClaimItemSupplyBox then return end
		App.hookSupplyDropEvents()
		local evSvc = getLocalKnitService("EventService")
		local now = os.clock()

		-- 1. Trigger ProximityPrompts on spawned Supply Drop models in workspace (never use inventory items!)
		local debris = workspace:FindFirstChild("Debris")
		if debris then
			for _, desc in ipairs(debris:GetDescendants()) do
				if desc:IsA("ProximityPrompt") then
					local objLow = string.lower(tostring(desc.ObjectText or ""))
					local pName = desc.Parent and string.lower(tostring(desc.Parent.Name or "")) or ""
					local gpName = (desc.Parent and desc.Parent.Parent) and string.lower(tostring(desc.Parent.Parent.Name or "")) or ""
					if (string.find(objLow, "supply drop", 1, true) or string.find(pName, "supplydrop", 1, true) or string.find(gpName, "supplydrop", 1, true))
						and not string.find(objLow, "santa", 1, true)
					then
						if type(fireproximityprompt) == "function" then
							if App.flushWebhookNow then App.flushWebhookNow() end
							local okPr = pcall(fireproximityprompt, desc)
							if okPr and App.flushWebhookSource then
								App.flushWebhookSource("box", "Supply Drop", 2.0, nil, true)
							end
						end
					end
				end
			end
		end

		-- 2. Claim any pending supply drop IDs received from EventService.spawnSupplyDrop
		if evSvc and type(evSvc.claimSupplyDrop) == "function" and type(App.pendingSupplyDrops) == "table" then
			for key, info in pairs(App.pendingSupplyDrops) do
				if now >= (info.expireAt or 0) then
					App.pendingSupplyDrops[key] = nil
				elseif now >= (info.readyAt or 0) and (now - (info.lastTryAt or 0)) >= 2.0 then
					info.lastTryAt = now
					if App.flushWebhookNow then App.flushWebhookNow() end
					local ok, status = pcall(function() return evSvc:claimSupplyDrop(info.id) end)
					if ok and status == "success" then
						App.pendingSupplyDrops[key] = nil
						if App.flushWebhookSource then
							App.flushWebhookSource("box", "Supply Drop", 2.0, nil, true)
						end
					end
				end
			end
		end
	end

	function App.executeAutoCollectChests()
		if not App.State.Running or not App.State.AutoCollectChests then return end
		local rewardSvc = App.getRewardService and App.getRewardService() or getLocalKnitService("RewardService")
		if not rewardSvc or type(rewardSvc.claimChest) ~= "function" then return end
		local data = getLivePlayerDataForPets()
		if type(data) ~= "table" then return end
		local chestData = type(data.chests) == "table" and data.chests or {}
		local buildings = type(data.buildings) == "table" and data.buildings or {}
		local clanBuildings = type(data.clanBuildings) == "table" and data.clanBuildings or {}
		local clanId = tostring(data.clanId or "")
		local nowServer = getLocalServerTime()

		local chestDefs = nil
		pcall(function()
			chestDefs = require(ReplicatedStorage.Shared.List.Chests)
		end)

		local inGroup = true
		pcall(function()
			if LocalPlayer and type(LocalPlayer.IsInGroup) == "function" then
				local fnMod = require(ReplicatedStorage.Shared.Functions)
				if type(fnMod) == "table" and type(fnMod.isInGroup) == "function" then
					inGroup = fnMod.isInGroup(LocalPlayer) == true
				end
			end
		end)

		App.chestClaimTryAt = App.chestClaimTryAt or {}
		local nowClk = os.clock()

		local function tryClaimNormalChest(key, def)
			if type(key) ~= "string" or key == "" then return end
			if string.find(string.lower(key), "mini", 1, true) then return end
			if App.chestClaimTryAt[key] and (nowClk - App.chestClaimTryAt[key]) < 5.0 then return end
			if type(def) == "table" then
				if def.group and not inGroup then return end
				if def.clan and clanId == "" then return end
				if def.buildingId and not (buildings[def.buildingId] or clanBuildings[def.buildingId]) then return end
				local cd = tonumber(def.cooldown) or 21600
				local last = tonumber(chestData[key]) or 0
				local cdRed = 0
				pcall(function()
					local valMod = require(ReplicatedStorage.Shared.Values)
					if def.chestCooldownUpgrades ~= false and type(valMod) == "table" and type(valMod.chestCooldown) == "function" then
						cdRed = tonumber(valMod.chestCooldown(LocalPlayer, data)) or 0
					end
				end)
				if (nowServer - last) < (cd - cdRed) then return end
			end
			App.chestClaimTryAt[key] = nowClk
			if App.flushWebhookNow then App.flushWebhookNow() end
			local okCh, resCh = pcall(function() return rewardSvc:claimChest(key, true) end)
			if okCh and resCh ~= false and resCh ~= "cooldown" and resCh ~= "error" and App.flushWebhookSource then
				local chLabel = tostring((type(def) == "table" and def.name) or key)
				App.flushWebhookSource("chest", chLabel .. " Chest", 2.0, nil, true)
			end
		end

		if type(chestDefs) == "table" then
			for key, def in pairs(chestDefs) do
				if not App.State.Running or not App.State.AutoCollectChests then break end
				tryClaimNormalChest(key, def)
				task.wait(0.05)
			end
		else
			for _, key in ipairs(App.Data.NormalChestKeys or {}) do
				if not App.State.Running or not App.State.AutoCollectChests then break end
				tryClaimNormalChest(key, nil)
				task.wait(0.05)
			end
		end
	end

	function App.executeAutoCollectMiniChests()
		if not App.State.Running or not App.State.AutoCollectMiniChests then return end
		local rewardSvc = App.getRewardService and App.getRewardService() or getLocalKnitService("RewardService")
		if not rewardSvc or type(rewardSvc.claimMiniChest) ~= "function" then return end
		local data = getLivePlayerDataForPets()
		if type(data) ~= "table" then return end
		local miniData = type(data.miniChests) == "table" and data.miniChests or {}
		local nowServer = getLocalServerTime()
		local nowClk = os.clock()
		App.miniChestTryAt = App.miniChestTryAt or {}
		local cs = game:GetService("CollectionService")
		for _, inst in ipairs(cs:GetTagged("MiniChest")) do
			if not App.State.Running or not App.State.AutoCollectMiniChests then break end
			if inst and inst:IsDescendantOf(workspace) then
				local mcId = inst:GetAttribute("miniChestId")
				local mcName = inst:GetAttribute("miniChestName")
				if mcName ~= nil then
					local last = miniData[mcName]
					if not last or typeof(last) == "boolean" then last = 0 end
					if (nowServer - (tonumber(last) or 0)) >= 86400 then
						local key = tostring(mcId or mcName)
						if not App.miniChestTryAt[key] or (nowClk - App.miniChestTryAt[key]) >= 3.0 then
							App.miniChestTryAt[key] = nowClk
							if App.flushWebhookNow then App.flushWebhookNow() end
							local okMc, resMc = pcall(function() return rewardSvc:claimMiniChest(mcId, mcName, true) end)
							if okMc and resMc ~= false and resMc ~= "cooldown" and resMc ~= "error" and App.flushWebhookSource then
								local mcLbl = tostring(mcName or "Mini"):gsub("^%s+", ""):gsub("%s+$", "")
								if not string.find(string.lower(mcLbl), "chest", 1, true) then
									mcLbl = mcLbl .. " Mini Chest"
								end
								App.flushWebhookSource("chest", mcLbl, 2.0, nil, true)
							end
							task.wait(0.08)
						end
					end
				end
			end
		end
	end

	local function setGardenStatus(msg)
		local s = tostring(msg or "Idle.")
		if App.gardenStatus == s then return end
		App.gardenStatus = s
		if App.fn.gardenStatusUpdater then App.fn.gardenStatusUpdater(s) end
	end

	local function getGardenGrowReduction(data)
		local red = 0
		pcall(function()
			local utilMod = require(ReplicatedStorage.Shared.Util)
			if type(utilMod) == "table" and type(utilMod.upgradeUtils) == "table" and type(utilMod.upgradeUtils.getAllUpgradeMultipliers) == "function" then
				red = tonumber(utilMod.upgradeUtils.getAllUpgradeMultipliers(data, "plantGrowingTime")) or 0
			end
		end)
		return math.clamp(red, 0, 0.99)
	end

	function App.executeAutoGardenCollect()
		if not App.State.Running or not App.State.AutoGardenCollect then return end
		local gSvc = getLocalKnitService("GardenService")
		if not gSvc or type(gSvc.claimPlant) ~= "function" then
			setGardenStatus("GardenService unavailable.")
			return
		end
		local data = getLivePlayerDataForPets()
		if type(data) ~= "table" or type(data.gardenPlants) ~= "table" then return end
		local plantsMod = nil
		pcall(function() plantsMod = require(ReplicatedStorage.Shared.List.Skylands.Plants) end)
		local growRed = getGardenGrowReduction(data)
		local nowServer = getLocalServerTime()
		local claimed = 0
		for slotKey, plantRec in pairs(data.gardenPlants) do
			if not App.State.Running or not App.State.AutoGardenCollect then break end
			if type(plantRec) == "table" and plantRec.plantName then
				local pDef = type(plantsMod) == "table" and plantsMod[plantRec.plantName] or nil
				local dur = (type(pDef) == "table" and tonumber(pDef.duration)) or 0
				local plantedAt = tonumber(plantRec.plantedAt) or 0
				if nowServer >= plantedAt + dur * (1 - growRed) then
					local slotNum = tonumber(slotKey) or slotKey
					local ok, res = pcall(function() return gSvc:claimPlant(slotNum, true) end)
					if ok and (res == "success" or res == true or res == nil) then
						claimed += 1
					end
					task.wait(0.06)
				end
			end
		end
		if claimed > 0 then
			setGardenStatus("Collected " .. tostring(claimed) .. " plant(s).")
		end
	end

	function App.executeAutoGardenPlant()
		if not App.State.Running or not App.State.AutoGardenPlant then return end
		local gSvc = getLocalKnitService("GardenService")
		if not gSvc or type(gSvc.plantSeed) ~= "function" then
			setGardenStatus("GardenService unavailable.")
			return
		end
		local data = getLivePlayerDataForPets()
		if type(data) ~= "table" then return end
		local plots = type(data.gardenPlants) == "table" and data.gardenPlants or {}
		local emptySlots = {}
		for slot = 1, 6 do
			if plots[tostring(slot)] == nil and plots[slot] == nil then
				table.insert(emptySlots, slot)
			end
		end
		if #emptySlots == 0 then
			setGardenStatus("All garden plots occupied.")
			return
		end
		local selMap = App.State.SelectedGardenSeeds or {}
		local seedCounts = {}
		if type(data.inventory) == "table" then
			for bName, bTbl in pairs(data.inventory) do
				if bName ~= "pet" and type(bTbl) == "table" then
					for _, rec in pairs(bTbl) do
						if type(rec) == "table" and type(rec.nm) == "string" then
							local amt = tonumber(rec.am) or 1
							if amt > 0 then
								seedCounts[rec.nm] = (seedCounts[rec.nm] or 0) + math.floor(amt)
							end
						end
					end
				end
			end
		end
		local candidates = {}
		for _, sd in ipairs(App.Data.GardenSeeds or {}) do
			if selMap[sd.label] and (seedCounts[sd.id] or 0) > 0 then
				table.insert(candidates, { id = sd.id, label = sd.label, rank = sd.rank, count = seedCounts[sd.id] })
			end
		end
		if #candidates == 0 then
			setGardenStatus("No selected seeds available.")
			return
		end
		local bestFirst = (App.State.GardenSeedOrder == "Best First")
		table.sort(candidates, function(a, b)
			if bestFirst then return a.rank > b.rank end
			return a.rank < b.rank
		end)
		local planted = 0
		for _, slot in ipairs(emptySlots) do
			if not App.State.Running or not App.State.AutoGardenPlant then break end
			local pick = nil
			for _, c in ipairs(candidates) do
				if c.count > 0 then pick = c; break end
			end
			if not pick then break end
			local ok = pcall(function() return gSvc:plantSeed(pick.id, slot) end)
			if ok then
				pick.count -= 1
				planted += 1
				setGardenStatus("Planted " .. pick.label .. " (Slot " .. tostring(slot) .. ")")
			end
			task.wait(0.08)
		end
		if planted == 0 then
			setGardenStatus("Waiting for empty slot...")
		end
	end

	function App.isAncientPassOwned(data, passArg)
		if type(passArg) ~= "string" or passArg == "" then return false end
		if App.purchasedGamepasses[passArg] then return true end
		if type(data) ~= "table" then return false end
		if type(data.ancientShop) == "table" and data.ancientShop[passArg] then return true end
		if type(data.passes) == "table" and data.passes[passArg] then return true end
		local baseKey = passArg:gsub("Gamepass$", "")
		if baseKey ~= passArg then
			if type(data.ancientShop) == "table" and data.ancientShop[baseKey] then return true end
			if type(data.passes) == "table" and data.passes[baseKey] then return true end
		end
		return false
	end

	function App.executeAutoBuyAncientGamepasses()
		if not App.State.Running or not App.State.AutoBuyAncientGamepasses then return end
		local data = getLivePlayerDataForPets()
		if type(data) ~= "table" or type(data.ancientShop) ~= "table" then return end

		local rewardSvc = App.getRewardService and App.getRewardService() or getExactKnitService("RewardService")
		if type(rewardSvc) ~= "table" or type(rewardSvc.buyAncientShop) ~= "function" then return end

		for _, gp in ipairs(App.Data.AncientGamepasses or {}) do
			if not App.State.Running or not App.State.AutoBuyAncientGamepasses then break end
			local arg = gp.arg
			if arg and App.State.SelectedAncientGamepasses[gp.label] and not App.isAncientPassOwned(data, arg) then
				local ok, res = pcall(function() return rewardSvc:buyAncientShop(arg) end)
				if ok and (res == "success" or res == true or App.isAncientPassOwned(getLivePlayerDataForPets(), arg)) then
					App.purchasedGamepasses[arg] = true
				end
				task.wait(0.08)
			end
		end
	end

	local TRADING_REBIRTH_GOAL = 5e37
	local TRADING_FROZEN_TICKET_LIMIT = 25
	local TRADING_POST_50UD_WAIT = 1.0
	local TRADING_MAIN_PET_COUNT = 8

	local function setTradeStatus(msg)
		local s = tostring(msg or "Idle.")
		if App.tradingStatus == s then return end
		App.tradingStatus = s
		if App.fn.tradingStatusUpdater then
			App.fn.tradingStatusUpdater(s)
		end
	end

	local function trimStr(s)
		return tostring(s or ""):match("^%s*@*(.-)%s*$")
	end

	local function escapeLuaPattern(s)
		return (tostring(s or ""):gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1"))
	end

	function App.isMainAccountName(candidateName)
		local target = string.lower(trimStr(App.State and App.State.TradingMainUsername))
		local candRaw = trimStr(candidateName)
		local cand = string.lower(candRaw)
		if target == "" or cand == "" then return false end
		if cand == target then return true end
		local plr = Players:FindFirstChild(candRaw)
		if plr and string.lower(trimStr(plr.DisplayName)) == target then
			return true
		end
		return false
	end

	local function matchesAltPattern(cand, rawEntry)
		local pat = string.lower(trimStr(rawEntry))
		if pat == "" or cand == "" then return false end
		if cand == pat then return true end
		if string.sub(pat, -1) == "*" then
			local starPref = string.sub(pat, 1, -2)
			if starPref ~= "" and string.sub(cand, 1, #starPref) == starPref then
				return true
			end
		end
		local prefix = pat:match("^(.-)[_%-]?%d+$") or pat
		if prefix ~= "" and string.find(prefix, "alt", 1, true) then
			if cand == prefix then return true end
			if cand:match("^" .. escapeLuaPattern(prefix) .. "[_%-]?%d+$") then
				return true
			end
		end
		return false
	end

	function App.isAltAccountName(candidateName)
		local rawTarget = tostring(App.State and App.State.TradingAltUsername or "")
		local candRaw = trimStr(candidateName)
		local cand = string.lower(candRaw)
		if trimStr(rawTarget) == "" or cand == "" then return false end
		local plr = Players:FindFirstChild(candRaw)
		local disp = plr and string.lower(trimStr(plr.DisplayName)) or ""
		for entry in string.gmatch(rawTarget, "[^,;\r\n]+") do
			if matchesAltPattern(cand, entry) then return true end
			if disp ~= "" and matchesAltPattern(disp, entry) then return true end
		end
		return false
	end

	local function findPlayerMatching(predFn)
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and predFn(plr.Name) then
				return plr
			end
		end
		return nil
	end

	local function getTradeService()
		local cached = App.cachedTradeService
		if type(cached) == "table" then return cached end
		local ok, svc = pcall(function()
			local pkg = ReplicatedStorage:FindFirstChild("Packages")
			local knitMod = pkg and pkg:FindFirstChild("Knit")
			local Knit_m = App.cachedKnit or (knitMod and require(knitMod))
			return Knit_m and Knit_m.GetService("TradeService")
		end)
		if ok and type(svc) == "table" then
			App.cachedTradeService = svc
			return svc
		end
		return nil
	end

	local function getPetServiceForTrade()
		if type(App.cachedPetService) == "table" and type(App.cachedPetService.toggleLock) == "function" then
			return App.cachedPetService
		end
		local ok, svc = pcall(function()
			local pkg = ReplicatedStorage:FindFirstChild("Packages")
			local knitMod = pkg and pkg:FindFirstChild("Knit")
			local Knit_m = App.cachedKnit or (knitMod and require(knitMod))
			return Knit_m and Knit_m.GetService("PetService")
		end)
		if ok and type(svc) == "table" then
			App.cachedPetService = svc
			return svc
		end
		return nil
	end

	local function resetActiveTradeState()
		App.activeTradeSessionId = (App.activeTradeSessionId or 0) + 1
		App.activeTradePartner = nil
		App.activeTradeStage = nil
		App.activeTradeRole = nil
		App.activeTradeOfferedCount = 0
		App.activeTradeOfferedTokens = 0
		App.activeTradeOfferDone = false
		App.activeTradeStartedAt = nil
	end

	function App.getFrozenTicketCount(data)
		data = data or (App.getLiveGameData and App.getLiveGameData())
		if App.resolveInventoryGuid then
			local g, amt = App.resolveInventoryGuid({ label = "Frozen Ticket", itemName = "frozenTicket", itemClass = "exclusive" }, "exclusive")
			if g and type(amt) == "number" then return amt end
		end
		if type(data) == "table" and type(data.inventory) == "table" then
			local total = 0
			for bucketName, bucketTbl in pairs(data.inventory) do
				if bucketName ~= "pet" and type(bucketTbl) == "table" then
					for _, rec in pairs(bucketTbl) do
						if type(rec) == "table" and rec.nm == "frozenTicket" then
							total += (tonumber(rec.am) or 1)
						end
					end
				end
			end
			return total
		end
		return 0
	end

	local function isPercentPetCfg(cfg)
		if type(cfg) ~= "table" then return false end
		if cfg.special ~= nil and cfg.special ~= false then
			return true
		end
		if type(cfg.desc) == "string" and string.find(string.lower(cfg.desc), "average stats of your top", 1, true) ~= nil then
			return true
		end
		return false
	end

	function App.getAltReturnItemsForTrade(data)
		local items = {}
		if type(data) ~= "table" or type(data.inventory) ~= "table" then return items end
		local dirs = App.cachedTradeDirs
		if not dirs then
			dirs = {}
			pcall(function() dirs.pet = require(ReplicatedStorage.Shared.List.Pets.Pets) end)
			pcall(function() dirs.exclusiveEgg = require(ReplicatedStorage.Shared.List.Items.ExclusiveEggs) end)
			pcall(function() dirs.aura = require(ReplicatedStorage.Shared.List.Items.Auras) end)
			App.cachedTradeDirs = dirs
		end
		local archCfg = type(dirs.aura) == "table" and dirs.aura.archangelAura or nil
		local minAuraClicks = (type(archCfg) == "table" and type(archCfg.multipliers) == "table" and tonumber(archCfg.multipliers.clicks)) or 5.5
		local function collectBucket(bucketName)
			local tbl = data.inventory[bucketName]
			if type(tbl) ~= "table" then return end
			local dir = dirs[bucketName]
			for guid, rec in pairs(tbl) do
				if type(guid) == "string" and guid ~= "" and type(rec) == "table" and type(rec.nm) == "string" then
					local amt = math.floor(tonumber(rec.am) or 1)
					local cfg = type(dir) == "table" and dir[rec.nm] or nil
					local isUntradeable = (type(cfg) == "table" and cfg.untradeable == true)
					local isPctPet = (bucketName == "pet" and isPercentPetCfg(cfg))
					local isLocked = (bucketName == "pet" and rec.lk == true)
					local passLock = (not isLocked) or isPctPet
					local passAura = true
					if bucketName == "aura" then
						local auraClicks = (type(cfg) == "table" and type(cfg.multipliers) == "table" and tonumber(cfg.multipliers.clicks)) or 0
						passAura = (auraClicks >= minAuraClicks)
					end
					if amt > 0 and passLock and passAura and not isUntradeable then
						local priority = 4
						if isPctPet then
							priority = 1
						elseif bucketName == "exclusiveEgg" then
							priority = 2
						elseif bucketName == "aura" then
							priority = 3
						end
						table.insert(items, {
							guid = guid,
							class = bucketName,
							name = rec.nm,
							amount = amt,
							isPercent = isPctPet,
							needsUnlock = (isLocked and isPctPet) or false,
							priority = priority,
						})
					end
				end
			end
		end
		collectBucket("pet")
		collectBucket("exclusiveEgg")
		collectBucket("aura")
		table.sort(items, function(a, b)
			if a.priority ~= b.priority then
				return a.priority < b.priority
			end
			if a.name ~= b.name then
				return a.name < b.name
			end
			return a.guid < b.guid
		end)
		return items
	end

	function App.getAltTradeTokensCount(data)
		data = data or getLivePlayerDataForPets()
		if type(data) ~= "table" then return 0, nil end
		local amt = 0
		local tokenGuid = nil

		if type(data.tradeTokens) == "number" and isFiniteNum(data.tradeTokens) and data.tradeTokens > 0 then
			amt = math.floor(data.tradeTokens)
		elseif type(data.tokens) == "number" and isFiniteNum(data.tokens) and data.tokens > 0 then
			amt = math.floor(data.tokens)
		end

		if amt <= 0 then
			pcall(function()
				local utilMod = App.cachedUtilMod or require(ReplicatedStorage.Shared.Util)
				App.cachedUtilMod = utilMod
				if type(utilMod) == "table" and type(utilMod.itemUtils) == "table" and type(utilMod.itemUtils.getItemFromNameAndClass) == "function" then
					local okI, itemObj = pcall(utilMod.itemUtils.getItemFromNameAndClass, data, "tradeTokens", "currency")
					if okI and itemObj and type(itemObj.getAmount) == "function" then
						local okA, a = pcall(itemObj.getAmount, itemObj)
						if okA and type(a) == "number" and isFiniteNum(a) and a > 0 then
							amt = math.floor(a)
						end
					end
				end
			end)
		end

		if type(data.inventory) == "table" then
			local invAmt = 0
			for bucketName, bucketTbl in pairs(data.inventory) do
				if bucketName ~= "pet" and type(bucketTbl) == "table" then
					for guid, rec in pairs(bucketTbl) do
						if type(rec) == "table" and type(rec.nm) == "string" then
							local nmLow = string.lower(rec.nm)
							if nmLow == "tradetokens" or nmLow == "tradetoken" then
								local recAmt = math.floor(tonumber(rec.am) or 1)
								if recAmt > 0 then
									invAmt += recAmt
									if not tokenGuid and type(guid) == "string" then
										tokenGuid = guid
									end
								end
							end
						end
					end
				end
			end
			if amt <= 0 and invAmt > 0 then
				amt = invAmt
			end
		end

		return math.max(0, math.floor(amt)), tokenGuid
	end

	local TRADE_TOKEN_METHOD_CANDIDATES = {
		"setTradeTokens", "updateTradeTokens", "setTokens", "updateTokens",
		"addTradeTokens", "addTokens", "addTokensToTrade", "offerTradeTokens",
		"offerTokens", "setOfferedTokens", "changeTradeTokens", "changeTokens",
	}

	local function offerAltTradeTokens(svc, tokenAmt, tokenGuid)
		if type(svc) ~= "table" or tokenAmt <= 0 then return false end
		local tried = {}
		local function tryInvoke(key, member)
			if tried[key] then return false end
			tried[key] = true
			if type(member) == "function" then
				local ok, res = pcall(member, svc, tokenAmt)
				if ok and res ~= false and res ~= "error" and res ~= "failed" and res ~= "invalid" then
					return true
				end
			elseif type(member) == "table" and type(member.Fire) == "function" then
				local ok = pcall(member.Fire, member, tokenAmt)
				if ok then
					return true
				end
			end
			return false
		end

		for _, mName in ipairs(TRADE_TOKEN_METHOD_CANDIDATES) do
			if svc[mName] ~= nil and tryInvoke(mName, svc[mName]) then
				return true
			end
		end

		for k, v in pairs(svc) do
			local low = string.lower(tostring(k))
			if string.find(low, "token", 1, true)
				and not string.find(low, "remove", 1, true)
				and not string.find(low, "clear", 1, true)
				and not string.find(low, "reset", 1, true)
				and not string.find(low, "get", 1, true)
				and not string.find(low, "has", 1, true)
				and not string.find(low, "request", 1, true)
				and not string.find(low, "accept", 1, true)
				and not string.find(low, "cancel", 1, true)
				and not string.find(low, "confirm", 1, true)
				and not string.find(low, "ready", 1, true)
				and not string.find(low, "complete", 1, true)
				and not string.find(low, "process", 1, true)
			then
				if tryInvoke(tostring(k), v) then
					return true
				end
			end
		end

		if type(tokenGuid) == "string" and tokenGuid ~= "" and type(svc.addItemToTrade) == "function" then
			local okAdd, status = pcall(function()
				return svc:addItemToTrade(tokenGuid, tokenAmt)
			end)
			if okAdd and status == "success" then
				return true
			end
		end

		return false
	end

	function App.isAltReadyToReturn(data)
		local curReb = 0
		if type(data) == "table" and type(data.rebirths) == "number" and isFiniteNum(data.rebirths) then
			curReb = data.rebirths
		elseif App.fn and type(App.fn.getRebirthsCount) == "function" then
			curReb = tonumber(App.fn.getRebirthsCount()) or 0
		end
		if curReb < TRADING_REBIRTH_GOAL then
			App.trading50UdReachedAt = nil
			return false, string.format("Rebirths %s / 50Ud", formatNum(curReb))
		end
		if not App.trading50UdReachedAt then
			App.trading50UdReachedAt = os.clock()
		end
		local elapsed = os.clock() - App.trading50UdReachedAt
		if elapsed < TRADING_POST_50UD_WAIT then
			return false, string.format("50Ud reached, waiting %.1fs...", TRADING_POST_50UD_WAIT - elapsed)
		end
		local tickets = App.getFrozenTicketCount(data)
		if tickets >= TRADING_FROZEN_TICKET_LIMIT then
			return false, string.format("Frozen Tickets: %d (need < %d)", tickets, TRADING_FROZEN_TICKET_LIMIT)
		end
		return true, string.format("Ready (50Ud+, tickets: %d)", tickets)
	end

	local function shouldAcceptTradeFrom(senderName)
		if not App.State then return false end
		local name = trimStr(senderName)
		if name == "" then return false end
		local matchMain = App.isMainAccountName(name)
		local matchAlt = App.isAltAccountName(name)
		if App.State.AutoTradingMain and matchAlt then
			return true
		end
		if App.State.AutoTradingAlt and matchMain then
			return true
		end
		if App.State.AutoAcceptTrade then
			if App.State.AutoTradingMain then return matchAlt end
			if App.State.AutoTradingAlt then return matchMain end
			return matchMain or matchAlt
		end
		return false
	end

	local function fireAcceptTrade(svc, senderName)
		if type(svc) ~= "table" or not svc.acceptTrade or type(senderName) ~= "string" or senderName == "" then
			return false
		end
		local ok = pcall(function() svc.acceptTrade:Fire(senderName) end)
		if ok then
			setTradeStatus("Accepted trade from " .. senderName)
		end
		return ok
	end

	local function fireSendTradeRequest(svc, targetName)
		if type(svc) ~= "table" or not svc.sendTradeRequest or type(targetName) ~= "string" or targetName == "" then
			return false
		end
		return (pcall(function() svc.sendTradeRequest:Fire(targetName) end))
	end

	local function runActiveTradeOffer(partnerName, sessionId)
		local svc = getTradeService()
		if type(svc) ~= "table" then return end
		if not App.State or not App.State.Running then return end

		local itemsToOffer = {}
		local tokenOfferAmt, tokenOfferGuid = 0, nil
		local role = nil
		local lowPartner = string.lower(trimStr(partnerName))
		local data = getLivePlayerDataForPets()

		if App.State.AutoTradingMain and App.isAltAccountName(partnerName) then
			local cycle = App.tradingAltCycles[lowPartner] or 0
			if cycle == 0 then
				role = "main_lend"
				itemsToOffer = App.getBestPetGuidsForTrade(data, TRADING_MAIN_PET_COUNT)
				local plannedQty = 0
				for _, it in ipairs(itemsToOffer) do plannedQty += (tonumber(it.amount) or 1) end
				setTradeStatus(string.format("Main: adding %d best pets for %s...", plannedQty, partnerName))
			else
				role = "main_receive"
				setTradeStatus("Main: waiting to receive items from " .. partnerName)
			end
		elseif App.State.AutoTradingAlt and App.isMainAccountName(partnerName) then
			local ready = App.isAltReadyToReturn(data)
			if ready then
				role = "alt_return"
				itemsToOffer = App.getAltReturnItemsForTrade(data)
				tokenOfferAmt, tokenOfferGuid = App.getAltTradeTokensCount(data)
				setTradeStatus(string.format("Alt: adding %d return items%s for %s...",
					#itemsToOffer,
					tokenOfferAmt > 0 and (" + " .. formatNum(tokenOfferAmt) .. " tokens") or "",
					partnerName))
			else
				role = "alt_receive"
				setTradeStatus("Alt: receiving starter pets from " .. partnerName)
			end
		else
			return
		end

		App.activeTradeRole = role
		local addedSlots, addedQty = 0, 0
		if #itemsToOffer > 0 then
			for _, item in ipairs(itemsToOffer) do
				if not App.State.Running or App.activeTradeSessionId ~= sessionId or App.activeTradeStage ~= "items" then
					return
				end
				if addedSlots >= 100 then break end
				local qty = math.max(1, math.floor(tonumber(item.amount) or 1))
				local canAdd = true
				if item.needsUnlock == true then
					canAdd = false
					local petSvc = getPetServiceForTrade()
					if type(petSvc) == "table" and type(petSvc.toggleLock) == "function" then
						local okT, stT, isNowLocked = pcall(function()
							return petSvc:toggleLock(item.guid)
						end)
						task.wait(0.06)
						if okT and stT == "success" and isNowLocked == false then
							canAdd = true
						elseif okT and stT == "success" and isNowLocked == true then
							local okT2, stT2, isNowLocked2 = pcall(function()
								return petSvc:toggleLock(item.guid)
							end)
							task.wait(0.06)
							if okT2 and stT2 == "success" and isNowLocked2 == false then
								canAdd = true
							end
						end
					end
				end
				if canAdd then
					local okAdd, status = pcall(function()
						return svc:addItemToTrade(item.guid, qty)
					end)
					if okAdd and status == "success" then
						addedSlots += 1
						addedQty += qty
					elseif okAdd and status == "tooManyItems" then
						break
					end
					task.wait(0.06)
				end
			end
		end
		local offeredTokens = 0
		if role == "alt_return" and tokenOfferAmt > 0 then
			if not App.State.Running or App.activeTradeSessionId ~= sessionId or App.activeTradeStage ~= "items" then
				return
			end
			if offerAltTradeTokens(svc, tokenOfferAmt, tokenOfferGuid) then
				offeredTokens = tokenOfferAmt
			end
			task.wait(0.08)
		end
		App.activeTradeOfferedCount = addedQty
		App.activeTradeOfferedTokens = offeredTokens
		App.activeTradeOfferDone = true

		task.wait(0.15)
		if not App.State.Running or App.activeTradeSessionId ~= sessionId or App.activeTradeStage ~= "items" then
			return
		end
		if svc.readyTrade then
			pcall(function() svc.readyTrade:Fire() end)
			setTradeStatus(string.format("Ready with %s (%d items%s offered)",
				partnerName,
				addedQty,
				offeredTokens > 0 and (" + " .. formatNum(offeredTokens) .. " tokens") or ""))
		end
	end

	local function scheduleConfirmTrade(sessionId)
		task.spawn(function()
			task.wait(3.15)
			if not App.State or not App.State.Running then return end
			if App.activeTradeSessionId ~= sessionId or App.activeTradeStage ~= "confirm" then return end
			local svc = getTradeService()
			if type(svc) == "table" and svc.confirmTrade then
				pcall(function() svc.confirmTrade:Fire() end)
				setTradeStatus("Confirmed trade with " .. tostring(App.activeTradePartner or "partner"))
			end
		end)
	end

	function App.hookTradeRequests()
		if App.tradingHooked then return end
		local svc = getTradeService()
		if type(svc) ~= "table" or not svc.promptTradeRequest or type(svc.promptTradeRequest.Connect) ~= "function" then
			return
		end
		App.tradingHooked = true

		trackConn(svc.promptTradeRequest:Connect(function(senderName)
			if not App.State or not App.State.Running then return end
			if type(senderName) ~= "string" or senderName == "" then return end
			if _G.isTrading or App.activeTradePartner then return end
			if shouldAcceptTradeFrom(senderName) then
				task.spawn(function()
					task.wait(0.15)
					if not App.State or not App.State.Running then return end
					if _G.isTrading or App.activeTradePartner then return end
					fireAcceptTrade(svc, senderName)
				end)
			end
		end))

		if svc.tradeAccepted and type(svc.tradeAccepted.Connect) == "function" then
			trackConn(svc.tradeAccepted:Connect(function(partnerName)
				if not App.State or not App.State.Running then return end
				local name = trimStr(partnerName)
				if name == "" then return end
				App.activeTradeSessionId = (App.activeTradeSessionId or 0) + 1
				local sid = App.activeTradeSessionId
				App.activeTradePartner = name
				App.activeTradeStage = "items"
				App.activeTradeRole = nil
				App.activeTradeOfferedCount = 0
				App.activeTradeOfferedTokens = 0
				App.activeTradeOfferDone = false
				App.activeTradeStartedAt = os.clock()
				if App.tradingSentRequestAt then
					App.tradingSentRequestAt[string.lower(name)] = nil
				end
				if App.State.AutoTradingMain or App.State.AutoTradingAlt then
					task.spawn(function()
						task.wait(0.2)
						if App.activeTradeSessionId ~= sid or App.activeTradeStage ~= "items" then return end
						runActiveTradeOffer(name, sid)
					end)
				end
			end))
		end

		if svc.readyTrade and type(svc.readyTrade.Connect) == "function" then
			trackConn(svc.readyTrade:Connect(function(_, isReady)
				if isReady ~= false then return end
				if not App.State or not App.State.Running then return end
				if not (App.State.AutoTradingMain or App.State.AutoTradingAlt) then return end
				if not App.activeTradePartner or App.activeTradeStage ~= "items" or not App.activeTradeOfferDone then return end
				local sid = App.activeTradeSessionId
				task.spawn(function()
					task.wait(0.35)
					if not App.State or not App.State.Running then return end
					if App.activeTradeSessionId ~= sid or App.activeTradeStage ~= "items" or not App.activeTradeOfferDone then return end
					pcall(function() svc.readyTrade:Fire() end)
				end)
			end))
		end

		if svc.confirmStage and type(svc.confirmStage.Connect) == "function" then
			trackConn(svc.confirmStage:Connect(function()
				if not App.State or not App.State.Running then return end
				if not App.activeTradePartner then return end
				if not (App.State.AutoTradingMain or App.State.AutoTradingAlt) then return end
				App.activeTradeStage = "confirm"
				App.activeTradeSessionId = (App.activeTradeSessionId or 0) + 1
				setTradeStatus("Confirm countdown (3s) with " .. App.activeTradePartner)
				scheduleConfirmTrade(App.activeTradeSessionId)
			end))
		end

		if svc.unconfirmTrade and type(svc.unconfirmTrade.Connect) == "function" then
			trackConn(svc.unconfirmTrade:Connect(function()
				if App.activeTradePartner then
					App.activeTradeStage = "items"
					App.activeTradeSessionId = (App.activeTradeSessionId or 0) + 1
					setTradeStatus("Trade unconfirmed by partner, waiting...")
				end
			end))
		end

		if svc.processTrade and type(svc.processTrade.Connect) == "function" then
			trackConn(svc.processTrade:Connect(function()
				if App.activeTradePartner then
					App.activeTradeStage = "processing"
					setTradeStatus("Processing trade with " .. App.activeTradePartner .. "...")
				end
			end))
		end

		if svc.completedTrade and type(svc.completedTrade.Connect) == "function" then
			trackConn(svc.completedTrade:Connect(function(partnerName)
				local name = trimStr(partnerName ~= nil and partnerName or App.activeTradePartner)
				local low = string.lower(name)
				local role = App.activeTradeRole
				local count = App.activeTradeOfferedCount or 0
				local tokCount = App.activeTradeOfferedTokens or 0
				if App.State and App.State.AutoTradingMain and low ~= "" and App.isAltAccountName(name) then
					if role == "main_lend" or (App.tradingAltCycles[low] or 0) == 0 then
						App.tradingAltCycles[low] = 1
						setTradeStatus(string.format("Main: lent %d pets to %s", count, name))
					else
						App.tradingAltCycles[low] = 2
						setTradeStatus("Main: received return items from " .. name)
					end
				elseif App.State and App.State.AutoTradingAlt and name ~= "" then
					if role == "alt_return" then
						setTradeStatus(string.format("Alt: returned %d items%s to %s",
							count,
							tokCount > 0 and (" + " .. formatNum(tokCount) .. " tokens") or "",
							name))
					else
						setTradeStatus("Alt: received starter pets from " .. name)
					end
				elseif name ~= "" then
					setTradeStatus("Completed trade with " .. name)
				end
				if App.tradingSentRequestAt and low ~= "" then
					App.tradingSentRequestAt[low] = nil
				end
				if App.recordWebhookSource then
					App.recordWebhookSource("trade", name ~= "" and ("Trade (" .. name .. ")") or "Trade", 4.0)
				end
				App.petEquipDirty = true
				App.auraEquipDirty = true
				resetActiveTradeState()
				local isAltStarterReceive = (role == "alt_receive")
					or (App.State and App.State.AutoTradingAlt and role ~= "alt_return" and name ~= "" and App.isMainAccountName(name))
				if App.State and App.State.Running and isAltStarterReceive then
					App.maxV2RestartTok = (App.maxV2RestartTok or 0) + 1
					local myRestartTok = App.maxV2RestartTok
					App.maxV2Gen = (App.maxV2Gen or 0) + 1
					App.maxV2Idx = 3
					App.maxV2Done = false
					App.maxV2StepStarted = false
					App.maxV2StepNextAllowedClock = 0
					App.Ticks.Rebirth = 0
					App.Busy.Rebirth = false
					local curMode = App.RebirthPresets and App.RebirthPresets[App.State.RebirthModeIndex]
					local shouldRestartMaxV2 = (App.State.AutoRebirth == true) and curMode and curMode.isMax and curMode.sequential250De
					if shouldRestartMaxV2 then
						App.State.AutoRebirth = false
					end
					task.spawn(function()
						task.wait(0.6)
						if not App.State or not App.State.Running then return end
						if App.maxV2RestartTok ~= myRestartTok then
							if shouldRestartMaxV2 then App.State.AutoRebirth = true end
							return
						end
						if App.State.AutoEquipBestPets and not _G.isTrading and not App.activeTradePartner then
							pcall(executeAutoPetEquip)
							task.wait(0.25)
						end
						if not App.State or not App.State.Running then return end
						if shouldRestartMaxV2 then
							App.maxV2Gen = (App.maxV2Gen or 0) + 1
							App.maxV2Idx = 3
							App.maxV2Done = false
							App.maxV2StepStarted = false
							App.maxV2StepNextAllowedClock = 0
							App.Ticks.Rebirth = 0
							App.Busy.Rebirth = false
							App.State.AutoRebirth = true
							if not _G.isTrading and not App.activeTradePartner and App.fn and type(App.fn.tryFastRebirth) == "function" then
								pcall(App.fn.tryFastRebirth, true)
							end
						end
					end)
				end
			end))
		end

		if svc.cancelTrade and type(svc.cancelTrade.Connect) == "function" then
			trackConn(svc.cancelTrade:Connect(function(partnerName)
				local name = trimStr(partnerName ~= nil and partnerName or App.activeTradePartner)
				if App.tradingSentRequestAt and name ~= "" then
					App.tradingSentRequestAt[string.lower(name)] = nil
				end
				resetActiveTradeState()
				setTradeStatus("Trade canceled" .. (name ~= "" and (" with " .. name) or "") .. ".")
			end))
		end

		trackConn(Players.PlayerRemoving:Connect(function(plr)
			if not plr then return end
			local pName = trimStr(plr.Name)
			local pLow = string.lower(pName)
			if App.tradingSentRequestAt and pLow ~= "" then
				App.tradingSentRequestAt[pLow] = nil
			end
			if App.activeTradePartner and string.lower(trimStr(App.activeTradePartner)) == pLow then
				resetActiveTradeState()
				setTradeStatus("Partner " .. pName .. " left, reset trade state.")
			end
		end))
	end

	function App.resetTradingCycles()
		table.clear(App.tradingAltCycles)
		if App.tradingSentRequestAt then table.clear(App.tradingSentRequestAt) end
		App.trading50UdReachedAt = nil
		resetActiveTradeState()
		setTradeStatus("Trade history reset.")
	end

	function App.executeAutoTradingTick()
		if not App.State or not App.State.Running then return end
		if not (App.State.AutoAcceptTrade or App.State.AutoTradingMain or App.State.AutoTradingAlt) then return end
		App.hookTradeRequests()

		local now = os.clock()
		if (now - (App.tradingLastActionAt or 0)) < 1.5 then return end
		App.tradingLastActionAt = now

		if App.activeTradePartner then
			local partnerPlr = Players:FindFirstChild(App.activeTradePartner)
			local startedAt = App.activeTradeStartedAt or now
			if (not partnerPlr and (not _G.isTrading or (now - startedAt) > 6)) or (not _G.isTrading and (now - startedAt) > 10) then
				resetActiveTradeState()
			end
		end

		if _G.isTrading or App.activeTradePartner then return end

		local svc = getTradeService()
		if type(svc) ~= "table" then return end
		local data = getLivePlayerDataForPets()
		if type(data) ~= "table" then return end
		if data.tradesLocked == true then
			setTradeStatus("Trades are locked on this account.")
			return
		end

		local hasFrom = type(data.hasTradesFrom) == "table" and data.hasTradesFrom or nil
		local sentReqs = type(data.sentTradeRequests) == "table" and data.sentTradeRequests or nil

		if (App.State.AutoAcceptTrade or App.State.AutoTradingMain or App.State.AutoTradingAlt) and hasFrom then
			for senderName, pending in pairs(hasFrom) do
				if pending and type(senderName) == "string" and shouldAcceptTradeFrom(senderName) then
					fireAcceptTrade(svc, senderName)
					return
				end
			end
		end

		App.tradingSentRequestAt = App.tradingSentRequestAt or {}
		if App.State.AutoTradingMain then
			local matchedAlts = {}
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and App.isAltAccountName(plr.Name) then
					matchedAlts[#matchedAlts + 1] = plr
				end
			end
			if #matchedAlts == 0 then
				setTradeStatus("Main: waiting for matching Alt in server...")
				return
			end
			local pendingAlt, awaitingReturnAlt, doneAlt = nil, nil, nil
			for _, altPlr in ipairs(matchedAlts) do
				local key = string.lower(altPlr.Name)
				local cycle = App.tradingAltCycles[key] or 0
				if cycle == 0 then
					local lastSent = App.tradingSentRequestAt[key] or 0
					local isPending = ((sentReqs and sentReqs[altPlr.Name]) and (now - lastSent) < 12) or (hasFrom and hasFrom[altPlr.Name])
					if not isPending then
						if fireSendTradeRequest(svc, altPlr.Name) then
							App.tradingSentRequestAt[key] = now
							setTradeStatus("Main: sent trade request to " .. altPlr.Name)
						end
						return
					elseif not pendingAlt then
						pendingAlt = altPlr
					end
				elseif cycle == 1 then
					if not awaitingReturnAlt then awaitingReturnAlt = altPlr end
				else
					if not doneAlt then doneAlt = altPlr end
				end
			end
			if pendingAlt then
				setTradeStatus("Main: trade request pending with " .. pendingAlt.Name)
			elseif awaitingReturnAlt then
				setTradeStatus("Main: awaiting return trade from " .. awaitingReturnAlt.Name)
			elseif doneAlt then
				setTradeStatus("Main: all matching alts completed.")
			end
		elseif App.State.AutoTradingAlt then
			local mainPlr = findPlayerMatching(App.isMainAccountName)
			if not mainPlr then
				setTradeStatus("Alt: waiting for Main in server...")
				return
			end
			local ready, reason = App.isAltReadyToReturn(data)
			if not ready then
				setTradeStatus("Alt: " .. tostring(reason))
				return
			end
			if (sentReqs and sentReqs[mainPlr.Name]) or (hasFrom and hasFrom[mainPlr.Name]) then
				setTradeStatus("Alt: return trade request pending with " .. mainPlr.Name)
				return
			end
			local returnItems = App.getAltReturnItemsForTrade(data)
			local tokenAmt = App.getAltTradeTokensCount(data)
			if #returnItems == 0 and tokenAmt <= 0 then
				setTradeStatus("Alt: nothing tradeable left to return.")
				return
			end
			if fireSendTradeRequest(svc, mainPlr.Name) then
				setTradeStatus(string.format("Alt: sent return request (%d items%s) to %s",
					#returnItems,
					tokenAmt > 0 and (" + " .. formatNum(tokenAmt) .. " tokens") or "",
					mainPlr.Name))
			end
		end
	end

	local function setAuraEnchantStatus(msg)
		local s = tostring(msg or "Idle.")
		if App.auraEnchantStatus == s then return end
		App.auraEnchantStatus = s
		if App.fn.auraEnchantStatusUpdater then
			App.fn.auraEnchantStatusUpdater(s)
		end
	end

	local function getAuraEnchantService()
		if type(App.cachedAuraService) == "table" and type(App.cachedAuraService.rerollEnchant) == "function" then
			return App.cachedAuraService
		end
		local ok, svc = pcall(function()
			local pkg = ReplicatedStorage:FindFirstChild("Packages")
			local knitMod = pkg and pkg:FindFirstChild("Knit")
			local Knit_m = App.cachedKnit or (knitMod and require(knitMod))
			return Knit_m and Knit_m.GetService("AuraService")
		end)
		if ok and type(svc) == "table" then
			App.cachedAuraService = svc
			return svc
		end
		return nil
	end

	local function getAuraEnchantsList()
		if type(App.sharedAuraEnchants) == "table" then return App.sharedAuraEnchants end
		pcall(function()
			local sh = ReplicatedStorage:FindFirstChild("Shared")
			local list = sh and sh:FindFirstChild("List")
			local mod = list and list:FindFirstChild("AuraEnchants")
			if mod then App.sharedAuraEnchants = require(mod) end
		end)
		return App.sharedAuraEnchants
	end

	local function toRomanSimple(n)
		local num = math.floor(tonumber(n) or 0)
		if num == 1 then return "I" end
		if num == 2 then return "II" end
		if num == 3 then return "III" end
		if num == 4 then return "IV" end
		if num == 5 then return "V" end
		return tostring(num)
	end

	local function formatAuraEnchantTag(enTbl)
		if type(enTbl) ~= "table" then return "No Enchant" end
		local enId = enTbl.id
		local enTi = tonumber(enTbl.ti) or 1
		local list = getAuraEnchantsList()
		local cfg = (type(list) == "table" and enId ~= nil) and list[enId] or nil
		if type(cfg) == "table" and type(cfg.text) == "string" then
			local okFmt, txt = pcall(string.format, cfg.text, toRomanSimple(enTi))
			if okFmt and type(txt) == "string" then return txt end
		end
		return "Enchant " .. tostring(enId or "?") .. " " .. toRomanSimple(enTi)
	end

	local function getMysticShardCount(data)
		data = data or getLivePlayerDataForPets()
		if App.resolveInventoryGuid then
			local g, amt = App.resolveInventoryGuid({ label = "Mystic Shard", itemName = "mysticShard", itemClass = "exclusive" }, "exclusive")
			if g and type(amt) == "number" then return math.floor(amt) end
		end
		if type(data) == "table" and type(data.inventory) == "table" then
			local total = 0
			for bucketName, bucketTbl in pairs(data.inventory) do
				if bucketName ~= "pet" and bucketName ~= "aura" and type(bucketTbl) == "table" then
					for _, rec in pairs(bucketTbl) do
						if type(rec) == "table" and rec.nm == "mysticShard" then
							total += math.floor(tonumber(rec.am) or 1)
						end
					end
				end
			end
			return total
		end
		return 0
	end

	function App.getEnchantableInventoryAuras(data)
		local out = {}
		data = data or getLivePlayerDataForPets()
		if type(data) ~= "table" or type(data.inventory) ~= "table" or type(data.inventory.aura) ~= "table" then
			return out
		end
		local aurasDir = getSharedAurasTable()
		if type(aurasDir) ~= "table" then return out end
		local dmCfg = aurasDir.darkMatterAura
		local minDmClicks = (type(dmCfg) == "table" and type(dmCfg.multipliers) == "table" and tonumber(dmCfg.multipliers.clicks)) or 6

		for guid, rec in pairs(data.inventory.aura) do
			if type(guid) == "string" and guid ~= "" and type(rec) == "table" and type(rec.nm) == "string" then
				local amt = math.floor(tonumber(rec.am) or 1)
				local cfg = aurasDir[rec.nm]
				if amt > 0 and type(cfg) == "table" then
					local rar = cfg.rarity
					local reqShards = math.floor(tonumber(cfg.requiredShards) or 0)
					if (rar == "Secret" or rar == "Supreme" or rar == "Ultimate") and reqShards > 0 then
						local clicks = (type(cfg.multipliers) == "table" and tonumber(cfg.multipliers.clicks)) or 0
						local chance = tonumber(cfg.chance) or 1
						local layoutOrder = tonumber(cfg.layoutOrder) or 999999
						local enTbl = (type(rec.en) == "table" and rec.en.id ~= nil) and rec.en or nil
						out[#out + 1] = {
							guid = guid,
							name = rec.nm,
							displayName = tostring(cfg.name or rec.nm),
							amount = amt,
							rarity = rar,
							requiredShards = reqShards,
							clicks = clicks,
							chance = chance,
							layoutOrder = layoutOrder,
							enchant = enTbl,
							enchantText = formatAuraEnchantTag(enTbl),
							isDarkMatterPlus = (clicks >= minDmClicks),
						}
					end
				end
			end
		end

		table.sort(out, function(a, b)
			if a.clicks ~= b.clicks then return a.clicks > b.clicks end
			if a.chance ~= b.chance then return a.chance < b.chance end
			if a.layoutOrder ~= b.layoutOrder then return a.layoutOrder < b.layoutOrder end
			if (a.enchant == nil) ~= (b.enchant == nil) then return a.enchant == nil end
			return a.guid < b.guid
		end)

		local seenLabels = {}
		for _, entry in ipairs(out) do
			local base = string.format("%s [%s | %dsh]", entry.displayName, entry.enchantText, entry.requiredShards)
			if entry.amount > 1 then
				base = string.format("%s x%d [%s | %dsh]", entry.displayName, entry.amount, entry.enchantText, entry.requiredShards)
			end
			seenLabels[base] = (seenLabels[base] or 0) + 1
			if seenLabels[base] > 1 then
				entry.label = string.format("%s #%d", base, seenLabels[base])
			else
				entry.label = base
			end
		end
		return out
	end

	function App.getAuraEnchantOptions()
		local out = {}
		local list = getAuraEnchantsList()
		if type(list) == "table" then
			local ids = {}
			for id, cfg in pairs(list) do
				if type(id) == "number" and type(cfg) == "table" and type(cfg.text) == "string" then
					ids[#ids + 1] = id
				end
			end
			table.sort(ids)
			for _, id in ipairs(ids) do
				local cfg = list[id]
				local tiers = type(cfg.tiers) == "table" and cfg.tiers or {}
				local tierCount = #tiers
				if tierCount == 0 then tierCount = 1 end
				for ti = 1, tierCount do
					local okFmt, lbl = pcall(string.format, cfg.text, toRomanSimple(ti))
					if okFmt and type(lbl) == "string" and lbl ~= "" then
						out[#out + 1] = { label = lbl, id = id, tier = ti }
					end
				end
			end
		end
		if #out == 0 then
			local fallback = {
				{ 1, "Luck %s", 3 }, { 2, "Clicks %s", 3 }, { 3, "Gems %s", 3 },
				{ 4, "Secrets Luck %s", 3 }, { 5, "Space Coins %s", 3 }, { 6, "Golden Pets %s", 3 },
				{ 7, "Toxic Pets %s", 3 }, { 8, "Galaxy Pets %s", 3 }, { 9, "Shiny Pets %s", 3 },
				{ 10, "Egg Open %s", 1 }, { 11, "Pet Equip %s", 1 }, { 12, "Extra Egg %s", 3 },
			}
			for _, row in ipairs(fallback) do
				for ti = 1, row[3] do
					out[#out + 1] = { label = string.format(row[2], toRomanSimple(ti)), id = row[1], tier = ti }
				end
			end
		end
		local topOpts, bottomOpts = {}, {}
		for _, opt in ipairs(out) do
			local low = string.lower(tostring(opt.label or ""))
			if string.find(low, "egg open", 1, true) == 1 or string.find(low, "pet equip", 1, true) == 1 then
				bottomOpts[#bottomOpts + 1] = opt
			else
				topOpts[#topOpts + 1] = opt
			end
		end
		for _, opt in ipairs(bottomOpts) do
			topOpts[#topOpts + 1] = opt
		end
		return topOpts
	end

	local function hasAnySelectedEnchant(selMap)
		if type(selMap) ~= "table" then return false end
		for _, v in pairs(selMap) do
			if v == true then return true end
		end
		return false
	end

	function App.executeAutoAuraEnchant()
		if not App.State or not App.State.Running or not App.State.AutoAuraEnchant then return end
		local now = os.clock()
		if now < (App.auraEnchantNextAt or 0) then return end

		local selEnchants = App.State.SelectedAuraEnchants
		if not hasAnySelectedEnchant(selEnchants) then
			setAuraEnchantStatus("Select at least 1 target enchant first.")
			App.auraEnchantNextAt = now + 1.0
			return
		end

		local data = getLivePlayerDataForPets()
		if type(data) ~= "table" then return end

		local auras = App.getEnchantableInventoryAuras(data)
		local targetMode = tostring(App.State.SelectedAuraEnchantTarget or "Best")
		local targetGuid = tostring(App.State.SelectedAuraEnchantGuid or "")
		local target = nil

		if targetMode == "Best" or targetGuid == "" then
			for _, entry in ipairs(auras) do
				if entry.isDarkMatterPlus and not selEnchants[entry.enchantText] then
					target = entry
					break
				end
			end
			if not target then
				setAuraEnchantStatus("Done: all Dark Matter+ auras have target enchant!")
				App.auraEnchantNextAt = now + 1.0
				return
			end
		else
			for _, entry in ipairs(auras) do
				if entry.guid == targetGuid then
					target = entry
					break
				end
			end
			if not target then
				setAuraEnchantStatus("Selected aura not found in inventory.")
				App.auraEnchantNextAt = now + 1.0
				return
			end
			if selEnchants[target.enchantText] then
				setAuraEnchantStatus(string.format("Done: %s has [%s]!", target.displayName, target.enchantText))
				App.auraEnchantNextAt = now + 1.0
				return
			end
		end

		local shards = getMysticShardCount(data)
		if shards < target.requiredShards then
			setAuraEnchantStatus(string.format("Need Mystic Shards: %d / %d (%s)", shards, target.requiredShards, target.displayName))
			App.auraEnchantNextAt = now + 1.5
			return
		end

		local auraSvc = getAuraEnchantService()
		if not auraSvc then
			setAuraEnchantStatus("AuraService unavailable.")
			App.auraEnchantNextAt = now + 1.5
			return
		end

		local ok, status, updated = pcall(auraSvc.rerollEnchant, auraSvc, target.guid)
		if ok and status == "success" then
			local enTbl = (type(updated) == "table" and type(updated.en) == "table") and updated.en or nil
			local enTxt = formatAuraEnchantTag(enTbl)
			App.auraEquipDirty = true
			if selEnchants[enTxt] then
				setAuraEnchantStatus(string.format("HIT %s -> %s! Moving to next...", target.displayName, enTxt))
			else
				setAuraEnchantStatus(string.format("Rolled %s -> %s (retrying...)", target.displayName, enTxt))
			end
			App.auraEnchantNextAt = now + 0.35
		elseif ok and status == "notEnoughCurrency" then
			setAuraEnchantStatus(string.format("Not enough Mystic Shards (%d / %d).", shards, target.requiredShards))
			App.auraEnchantNextAt = now + 2.0
		else
			setAuraEnchantStatus("Enchant failed: " .. tostring(status or updated or "error"))
			App.auraEnchantNextAt = now + 1.5
		end
	end

	local function setMiscAuraEnchantStatus(msg)
		local s = tostring(msg or "Idle.")
		if App.miscAuraEnchantStatus == s then return end
		App.miscAuraEnchantStatus = s
		if App.fn.miscAuraEnchantStatusUpdater then
			App.fn.miscAuraEnchantStatusUpdater(s)
		end
	end

	function App.executeAutoMiscAuraEnchant()
		if not App.State or not App.State.Running or not App.State.AutoMiscAuraEnchant then return end
		local now = os.clock()
		if now < (App.miscAuraEnchantNextAt or 0) then return end

		local selEnchants = App.State.SelectedMiscAuraEnchants
		if not hasAnySelectedEnchant(selEnchants) then
			setMiscAuraEnchantStatus("Select at least 1 target enchant first.")
			App.miscAuraEnchantNextAt = now + 1.0
			return
		end

		local targetGuid = tostring(App.State.SelectedMiscAuraEnchantGuid or "")
		if targetGuid == "" then
			setMiscAuraEnchantStatus("Select an aura first.")
			App.miscAuraEnchantNextAt = now + 1.0
			return
		end

		local data = getLivePlayerDataForPets()
		if type(data) ~= "table" then return end

		local auras = App.getEnchantableInventoryAuras(data)
		local target = nil
		for _, entry in ipairs(auras) do
			if entry.guid == targetGuid then
				target = entry
				break
			end
		end
		if not target then
			setMiscAuraEnchantStatus("Selected aura not found in inventory.")
			App.miscAuraEnchantNextAt = now + 1.0
			return
		end
		if selEnchants[target.enchantText] then
			setMiscAuraEnchantStatus(string.format("Done: %s has [%s]!", target.displayName, target.enchantText))
			App.miscAuraEnchantNextAt = now + 1.0
			return
		end

		local shards = getMysticShardCount(data)
		if shards < target.requiredShards then
			setMiscAuraEnchantStatus(string.format("Need Mystic Shards: %d / %d (%s)", shards, target.requiredShards, target.displayName))
			App.miscAuraEnchantNextAt = now + 1.5
			return
		end

		local auraSvc = getAuraEnchantService()
		if not auraSvc then
			setMiscAuraEnchantStatus("AuraService unavailable.")
			App.miscAuraEnchantNextAt = now + 1.5
			return
		end

		local ok, status, updated = pcall(auraSvc.rerollEnchant, auraSvc, target.guid)
		if ok and status == "success" then
			local enTbl = (type(updated) == "table" and type(updated.en) == "table") and updated.en or nil
			local enTxt = formatAuraEnchantTag(enTbl)
			App.auraEquipDirty = true
			if selEnchants[enTxt] then
				setMiscAuraEnchantStatus(string.format("HIT %s -> %s!", target.displayName, enTxt))
			else
				setMiscAuraEnchantStatus(string.format("Rolled %s -> %s (retrying...)", target.displayName, enTxt))
			end
			App.miscAuraEnchantNextAt = now + 0.35
		elseif ok and status == "notEnoughCurrency" then
			setMiscAuraEnchantStatus(string.format("Not enough Mystic Shards (%d / %d).", shards, target.requiredShards))
			App.miscAuraEnchantNextAt = now + 2.0
		else
			setMiscAuraEnchantStatus("Enchant failed: " .. tostring(status or updated or "error"))
			App.miscAuraEnchantNextAt = now + 1.5
		end
	end
end

local function extractPartCf(obj, offsetNear)
	if not obj or not obj.Parent then return nil end
	local function applyNearOffset(cf, sizeVec)
		if not offsetNear then return cf end
		local horiz = 14
		if typeof(sizeVec) == "Vector3" then
			horiz = math.max(14, (math.max(sizeVec.X, sizeVec.Z) * 0.5) + 8)
		end
		local dir = cf.LookVector
		local flatDir = Vector3.new(dir.X, 0, dir.Z)
		if flatDir.Magnitude < 0.05 then flatDir = Vector3.new(0, 0, 1) else flatDir = flatDir.Unit end
		return CFrame.new(cf.Position + flatDir * horiz, cf.Position)
	end
	if obj:IsA("BasePart") then
		return applyNearOffset(obj.CFrame * CFrame.new(0, (obj.Size.Y * 0.5) + 4, 0), obj.Size)
	end
	if obj:IsA("Model") or obj:IsA("Folder") then
		local bestPart = nil
		if obj:IsA("Model") and obj.PrimaryPart and obj.PrimaryPart.Parent then
			bestPart = obj.PrimaryPart
		end
		if not bestPart then
			for _, desc in ipairs(obj:GetDescendants()) do
				if desc:IsA("BasePart") then
					local dLow = string.lower(desc.Name)
					if string.find(dLow, "touch", 1, true)
						or string.find(dLow, "hitbox", 1, true)
						or string.find(dLow, "pad", 1, true)
						or string.find(dLow, "root", 1, true)
						or string.find(dLow, "zone", 1, true) then
						bestPart = desc
						break
					elseif not bestPart then
						bestPart = desc
					end
				end
			end
		end
		if bestPart then
			local baseCf = bestPart.CFrame * CFrame.new(0, (bestPart.Size.Y * 0.5) + 4, 0)
			if offsetNear and obj:IsA("Model") then
				local okExt, ext = pcall(function() return obj:GetExtentsSize() end)
				return applyNearOffset(baseCf, (okExt and ext) or bestPart.Size)
			end
			return applyNearOffset(baseCf, bestPart.Size)
		end
		if obj:IsA("Model") then
			local okPiv, piv = pcall(function() return obj:GetPivot() end)
			if okPiv and typeof(piv) == "CFrame" then
				local okExt, ext = pcall(function() return obj:GetExtentsSize() end)
				return applyNearOffset(piv * CFrame.new(0, 4, 0), okExt and ext or nil)
			end
		end
	end
	return nil
end

local function resolveDirectCircusMinigame()
	local gameFolder = workspace:FindFirstChild("Game")
	local maps = gameFolder and gameFolder:FindFirstChild("Maps")
	if not maps then return nil, nil end
	local w1 = maps:FindFirstChild("W1")
	local searchWorlds = {}
	if w1 then table.insert(searchWorlds, w1) end
	for _, w in ipairs(maps:GetChildren()) do
		if w ~= w1 then table.insert(searchWorlds, w) end
	end
	local fallbackCircus = nil
	for _, worldFolder in ipairs(searchWorlds) do
		local circus = worldFolder:FindFirstChild("Circus")
		if circus then
			if not fallbackCircus then fallbackCircus = circus end
			local machines = circus:FindFirstChild("Machines")
			local direct = (machines and machines:FindFirstChild("CircusMinigame")) or circus:FindFirstChild("CircusMinigame", true)
			if direct then
				return direct, circus
			end
		end
	end
	return nil, fallbackCircus
end

local function scanCircusCFrameAsync(cb)
	if App.circusScanBusy then return end
	App.circusScanBusy = true
	task.spawn(function()
		local directObj, circusFolder = resolveDirectCircusMinigame()
		local bestCf = directObj and extractPartCf(directObj, true) or nil
		if not bestCf and circusFolder and type(LocalPlayer.RequestStreamAroundAsync) == "function" then
			local streamPos = nil
			local anyPart = circusFolder:FindFirstChildWhichIsA("BasePart", true)
			if anyPart then
				streamPos = anyPart.Position
			elseif circusFolder:IsA("Model") then
				local okP, piv = pcall(function() return circusFolder:GetPivot() end)
				if okP and typeof(piv) == "CFrame" then streamPos = piv.Position end
			end
			if streamPos then
				pcall(function() LocalPlayer:RequestStreamAroundAsync(streamPos, 2) end)
				for _ = 1, 4 do
					if not App.State.Running then break end
					directObj = select(1, resolveDirectCircusMinigame())
					bestCf = directObj and extractPartCf(directObj, true) or nil
					if bestCf then break end
					task.wait(0.15)
				end
			end
		end

		if not bestCf then
			local bestScore = -1
			for i, obj in ipairs(workspace:GetDescendants()) do
				if not App.State.Running then break end
				local nLow = string.lower(obj.Name)
				local isMinigame = (nLow == "circusminigame") or string.find(nLow, "circusminigame", 1, true)
				if isMinigame or (string.find(nLow, "circus", 1, true) and not (string.find(nLow, "chest", 1, true) or string.find(nLow, "egg", 1, true) or string.find(nLow, "hatch", 1, true) or string.find(nLow, "dice", 1, true) or string.find(nLow, "shop", 1, true) or string.find(nLow, "effect", 1, true))) then
					local pLow = obj.Parent and string.lower(obj.Parent.Name) or ""
					local sc = (nLow == "circusminigame" and 250 or 25)
						+ (string.find(nLow, "minigame", 1, true) and 120 or 0)
						+ (string.find(pLow, "machines", 1, true) and 40 or 0)
						+ (string.find(pLow, "circus", 1, true) and 15 or 0)
					local cf = extractPartCf(obj, true)
					if cf and sc > bestScore then bestScore = sc; bestCf = cf end
				end
				if i % 350 == 0 then task.wait() end
			end
		end

		App.circusScanBusy = false
		if bestCf then App.cachedCircusCf = bestCf end
		if cb then cb(bestCf) end
	end)
end

local function tpChar(cf)
	if not cf then return false end
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp then return false end
	pcall(function()
		if hum and hum.Sit then hum.Sit = false end
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		if char.PivotTo then char:PivotTo(cf) else hrp.CFrame = cf end
	end)
	return true
end

local function tpCircusOnce()
	if App.circusTeleOnce then return false end
	if not App.cachedCircusCf then
		local directObj = resolveDirectCircusMinigame()
		local directCf = directObj and extractPartCf(directObj, true) or nil
		if directCf then App.cachedCircusCf = directCf end
	end
	if App.cachedCircusCf then
		if tpChar(App.cachedCircusCf) then
			App.circusTeleOnce = true
			App.lastCircusRet = os.clock()
			return true
		end
		return false
	end
	scanCircusCFrameAsync(function(cf)
		if App.State.Running and App.State.AutoPlayCircus and not App.circusTeleOnce and cf and tpChar(cf) then
			App.circusTeleOnce = true
			App.lastCircusRet = os.clock()
		end
	end)
	return false
end

local function keepInCircus()
	if not App.State.Running or not App.State.AutoPlayCircus then return false end
	if (os.clock() - App.lastCircusRet) < 1.5 then return false end
	if not App.cachedCircusCf then scanCircusCFrameAsync(); return false end
	local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if hrp and (hrp.Position - App.cachedCircusCf.Position).Magnitude > 135 then
		App.lastCircusRet = os.clock()
		App.circusTeleOnce = true
		return tpChar(App.cachedCircusCf)
	end
	return false
end

local function setTutorialStatus(t) if App.fn.tutorialStatusUpdater then App.fn.tutorialStatusUpdater(t) end end
local function setCircusStatus(t) if App.fn.circusStatusUpdater then App.fn.circusStatusUpdater(t) end end
local function setFrozenStatus(t) if App.fn.frozenStatusUpdater then App.fn.frozenStatusUpdater(t) end end

local function restoreTutorialHud()
	pcall(function()
		local playerGui = LocalPlayer:WaitForChild("PlayerGui")
		local mainUi = playerGui:FindFirstChild("MainUI")
		local bars = mainUi and mainUi:FindFirstChild("HUD") and mainUi.HUD:FindFirstChild("Bars")
		if bars then
			if bars:FindFirstChild("Right") then bars.Right.Visible = true end
			if bars:FindFirstChild("Top") then
				if bars.Top:FindFirstChild("Rebirths") then bars.Top.Rebirths.Visible = true end
				if bars.Top:FindFirstChild("Gems") then bars.Top.Gems.Visible = true end
			end
			if bars:FindFirstChild("Bottom") then
				if bars.Bottom:FindFirstChild("Auto") then bars.Bottom.Auto.Visible = true end
				if bars.Bottom:FindFirstChild("Mounts") then bars.Bottom.Mounts.Visible = true end
			end
			local left = bars:FindFirstChild("Left")
			if left then
				if left:FindFirstChild("Row1") then left.Row1.Visible = true end
				if left:FindFirstChild("Row2") then
					for _, child in ipairs(left.Row2:GetChildren()) do
						if child:IsA("GuiObject") and child.Name ~= "Clans" then child.Visible = true end
					end
				end
			end
			if bars:FindFirstChild("Tutorial") then bars.Tutorial.Visible = false end
			if bars:FindFirstChild("TutorialArrow") then bars.TutorialArrow.Visible = false end
		end
	end)
end

local function runCompleteTutorialOnce(sourceLabel)
	if not App.State.Running or App.Busy.CompleteTutorial then return end
	App.Busy.CompleteTutorial = true
	local isAuto = (sourceLabel == "Auto Once")
	setTutorialStatus("Executing (" .. tostring(sourceLabel or "Manual") .. ")...")
	task.spawn(function()
		local function finish(statusMsg, markConsumed)
			if statusMsg and App.State.Running then setTutorialStatus(statusMsg) end
			if isAuto and markConsumed then
				App.tutorialAutoConsumed = true
			end
			App.Busy.CompleteTutorial = false
		end

		local deadline = os.clock() + 120
		if not game:IsLoaded() then
			setTutorialStatus("Waiting for game to load...")
			while App.State.Running and not game:IsLoaded() and os.clock() < deadline do
				task.wait(0.25)
			end
		end
		if not App.State.Running then return finish(nil, false) end

		local liveData = App.getLiveGameData and App.getLiveGameData()
		if type(liveData) ~= "table" or liveData.tutorialStage == nil then
			setTutorialStatus("Waiting for player data...")
			while App.State.Running and os.clock() < deadline do
				liveData = App.getLiveGameData and App.getLiveGameData()
				if type(liveData) == "table" and liveData.tutorialStage ~= nil then break end
				task.wait(0.25)
			end
		end
		if not App.State.Running then return finish(nil, false) end
		if type(liveData) ~= "table" then
			App.tutorialRetryAt = os.clock() + 3
			return finish("Player data timed out, will retry.", false)
		end

		if not App.getPlayerService() then
			setTutorialStatus("Waiting for PlayerService...")
			while App.State.Running and os.clock() < deadline do
				if App.getPlayerService() then break end
				task.wait(0.25)
			end
		end
		if not App.State.Running then return finish(nil, false) end
		if not App.getPlayerService() then
			App.tutorialRetryAt = os.clock() + 3
			return finish("PlayerService not found, will retry.", false)
		end

		local uiDeadline = os.clock() + 20
		while App.State.Running and os.clock() < uiDeadline do
			local pg = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
			if pg and pg:FindFirstChild("MainUI") then break end
			task.wait(0.25)
		end
		if not App.State.Running then return finish(nil, false) end

		local tutTbl, tutCtrl, soundCtrl = nil, nil, nil
		pcall(function()
			local sh = ReplicatedStorage:FindFirstChild("Shared")
			local ls = sh and sh:FindFirstChild("List")
			local tm = ls and ls:FindFirstChild("Tutorial")
			if tm then
				local r = require(tm)
				if type(r) == "table" then tutTbl = r end
			end
		end)
		pcall(function()
			local pkg = ReplicatedStorage:FindFirstChild("Packages")
			local km = pkg and pkg:FindFirstChild("Knit")
			local Knit_m = App.cachedKnit or (km and require(km))
			if type(Knit_m) == "table" and type(Knit_m.GetController) == "function" then
				tutCtrl = Knit_m.GetController("TutorialController")
				soundCtrl = Knit_m.GetController("SoundController")
			end
		end)

		local totalStages = (type(tutTbl) == "table" and #tutTbl > 0) and #tutTbl or 9
		local finalStep = totalStages + 1
		liveData = App.getLiveGameData and App.getLiveGameData() or liveData
		local curStage = (type(liveData) == "table" and tonumber(liveData.tutorialStage)) or 1

		local function cleanupTutorialState()
			if type(tutTbl) == "table" then
				for _, entry in ipairs(tutTbl) do
					if type(entry) == "table" and type(entry.onCompleted) == "function" then
						pcall(entry.onCompleted)
					end
				end
			end
			if type(tutCtrl) == "table" then
				if type(tutCtrl.toggleStuffInTutorial) == "function" then
					pcall(tutCtrl.toggleStuffInTutorial, tutCtrl, false)
				end
				if type(tutCtrl.removeBeam) == "function" then
					pcall(tutCtrl.removeBeam, tutCtrl)
				end
			end
			if type(soundCtrl) == "table" and type(soundCtrl.toggleMusic) == "function" and not App.State.MuteMusic then
				pcall(soundCtrl.toggleMusic, soundCtrl, true)
			end
			restoreTutorialHud()
		end

		if curStage > totalStages then
			cleanupTutorialState()
			return finish("Already completed (HUD restored).", true)
		end

		local startStep = math.clamp(math.floor(curStage) + 1, 2, finalStep)
		local totalCalls = math.max(1, finalStep - startStep + 1)
		local stepWait = isAuto and 0.22 or 0.15
		for step = startStep, finalStep do
			if not App.State.Running then break end
			local idx = step - startStep + 1
			setTutorialStatus(string.format("Stage %d/%d...", idx, totalCalls))
			App.fireTutorialStage(step)
			if step < finalStep then
				task.wait(stepWait)
			end
		end

		if not App.State.Running then return finish(nil, false) end
		task.wait(0.3)
		local afterData = App.getLiveGameData and App.getLiveGameData()
		local afterStage = (type(afterData) == "table" and tonumber(afterData.tutorialStage)) or 0
		if afterStage <= totalStages then
			App.fireTutorialStage(finalStep)
			task.wait(0.25)
			afterData = App.getLiveGameData and App.getLiveGameData()
			afterStage = (type(afterData) == "table" and tonumber(afterData.tutorialStage)) or afterStage
		end
		cleanupTutorialState()

		if afterStage > totalStages then
			App.tutorialAutoRetries = 0
			return finish("Completed once.", true)
		elseif isAuto then
			App.tutorialAutoRetries = (App.tutorialAutoRetries or 0) + 1
			if App.tutorialAutoRetries >= 6 then
				return finish("Tutorial did not confirm completion.", true)
			end
			App.tutorialRetryAt = os.clock() + 3
			return finish(string.format("Retrying tutorial (%d/6)...", App.tutorialAutoRetries), false)
		end
		return finish("Completed once.", false)
	end)
end

local function tryAutoCompleteTutorialOnce()
	if not App.State.Running or not App.State.AutoCompleteTutorial or App.tutorialAutoConsumed or App.Busy.CompleteTutorial then return end
	if os.clock() < (App.tutorialRetryAt or 0) then return end
	runCompleteTutorialOnce("Auto Once")
end

local function spawnLoopAction(key, delay, fn)
	if not App.State.Running or App.Busy[key] then return end
	local now = os.clock()
	if now - (App.Ticks[key] or 0) < delay then return end
	App.Busy[key] = true
	App.Ticks[key] = now
	task.spawn(function()
		pcall(fn)
		App.Ticks[key] = os.clock()
		App.Busy[key] = false
	end)
end

local function runSelectedCalls(opts, map, customFn, delay, lockKey, useAmount, stepDelay)
	if not App.State.Running or type(customFn) ~= "function" then return end
	local busyKey = lockKey or "CustomFn"
	if App.Busy[busyKey] then return end
	local now = os.clock()
	if now - (App.Ticks[busyKey] or 0) < delay then return end
	local amt = useAmount and normalizeAmount(useAmount) or nil
	local calls = {}
	for _, o in ipairs(opts) do
		if map[o.label] then
			if o.args then
				local copyArgs = { table.unpack(o.args) }
				if useAmount then table.insert(copyArgs, amt or 1) end
				table.insert(calls, copyArgs)
			else table.insert(calls, { o.arg }) end
		end
	end
	if #calls == 0 then return end
	App.Busy[busyKey] = true
	App.Ticks[busyKey] = now
	local waitSec = stepDelay or 0.08
	task.spawn(function()
		for _, a in ipairs(calls) do
			if not App.State.Running then break end
			customFn(table.unpack(a))
			task.wait(waitSec)
		end
		App.Ticks[busyKey] = os.clock()
		App.Busy[busyKey] = false
	end)
end

local function applyOptClientEffect(settingArg, targetState)
	local applied = false
	pcall(function()
		if settingArg == "disableBoostsList" then
			local pg = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
			local mainUi = pg and pg:FindFirstChild("MainUI")
			local menus = mainUi and mainUi:FindFirstChild("Menus")
			local blf = menus and menus:FindFirstChild("BoostsListFrame")
			if blf then
				blf.Visible = not targetState
				applied = true
			end
			return
		end
		local pkg = ReplicatedStorage:FindFirstChild("Packages")
		local knitMod = pkg and pkg:FindFirstChild("Knit")
		local Knit_m = App.cachedKnit or (knitMod and require(knitMod))
		if type(Knit_m) ~= "table" or type(Knit_m.GetController) ~= "function" then return end
		if settingArg == "hideAuras" then
			local ac = Knit_m.GetController("AuraController")
			if ac and type(ac.toggleAllAuras) == "function" then ac:toggleAllAuras(not targetState); applied = true end
		elseif settingArg == "muteMusic" then
			local sc = Knit_m.GetController("SoundController")
			if sc and type(sc.toggleMusic) == "function" then sc:toggleMusic(not targetState, true); applied = true end
		elseif settingArg == "muteSounds" then
			local sc = Knit_m.GetController("SoundController")
			if sc and type(sc.toggleSounds) == "function" then sc:toggleSounds(not targetState); applied = true end
		elseif settingArg == "disableWeatherParticles" then
			local wc = Knit_m.GetController("WeatherController")
			if wc and type(wc.toggleParticles) == "function" then wc:toggleParticles(not targetState); applied = true end
		elseif settingArg == "hideYourPets" then
			local pc = Knit_m.GetController("PetController")
			if pc and type(pc.togglePets) == "function" then pc:togglePets(true, not targetState); applied = true end
		elseif settingArg == "hideOtherPets" then
			local pc = Knit_m.GetController("PetController")
			if pc and type(pc.togglePets) == "function" then pc:togglePets(false, not targetState); applied = true end
		elseif settingArg == "hidePetsInfo" then
			local pc = Knit_m.GetController("PetController")
			if pc and type(pc.togglePetInfos) == "function" then pc:togglePetInfos(not targetState); applied = true end
		elseif settingArg == "customVisiblePets" then
			local pc = Knit_m.GetController("PetController")
			if pc and type(pc.togglePets) == "function" then pc:togglePets(true, not (App.State.HideYourPets == true)); applied = true end
		elseif settingArg == "disableChatChannels" then
			local cc = Knit_m.GetController("ChatController")
			if cc and type(cc.toggleChannelTabs) == "function" then cc:toggleChannelTabs(not targetState); applied = true end
		else
			applied = true
		end
	end)
	return applied
end

local function toggleGameSetting(settingArg, stateKey, desiredState)
	local key = tostring(stateKey or settingArg or "")
	local gen = (App.settingSyncGen[key] or 0) + 1
	App.settingSyncGen[key] = gen
	task.spawn(function()
		local deadline = os.clock() + 180
		if not game:IsLoaded() then
			while App.State.Running and App.settingSyncGen[key] == gen and not game:IsLoaded() and os.clock() < deadline do
				task.wait(0.25)
			end
		end
		local data = App.getLiveGameData and App.getLiveGameData()
		while App.State.Running and App.settingSyncGen[key] == gen
			and (type(data) ~= "table" or type(data.settings) ~= "table")
			and os.clock() < deadline do
			task.wait(0.25)
			data = App.getLiveGameData and App.getLiveGameData()
		end
		task.wait(0.08)
		if not App.State.Running or App.settingSyncGen[key] ~= gen then return end
		local targetState = (desiredState ~= nil) and (desiredState == true) or (App.State[key] == true)
		if App.State[key] ~= targetState then return end
		if type(data) ~= "table" or type(data.settings) ~= "table" then return end

		local curState = (data.settings[settingArg] == true)
		if curState ~= targetState then
			local svcDeadline = os.clock() + 20
			local sSvc = getExactKnitService("SettingsService")
			while (type(sSvc) ~= "table" or type(sSvc.changeSetting) ~= "function") and App.State.Running and App.settingSyncGen[key] == gen and os.clock() < svcDeadline do
				if App.cachedExactServices then App.cachedExactServices.SettingsService = nil end
				sSvc = getExactKnitService("SettingsService")
				if type(sSvc) ~= "table" or type(sSvc.changeSetting) ~= "function" then task.wait(0.3) end
			end
			if type(sSvc) == "table" and type(sSvc.changeSetting) == "function" then
				for attempt = 1, 3 do
					if not App.State.Running or App.settingSyncGen[key] ~= gen then return end
					pcall(function() return sSvc:changeSetting(settingArg) end)
					local matched = false
					local verifyDeadline = os.clock() + 1.5
					while App.State.Running and App.settingSyncGen[key] == gen do
						local afterData = App.getLiveGameData and App.getLiveGameData()
						if type(afterData) == "table" and type(afterData.settings) == "table" then
							if (afterData.settings[settingArg] == true) == targetState then
								matched = true
								break
							end
						end
						if os.clock() >= verifyDeadline then break end
						task.wait(0.2)
					end
					if matched then break end
					if attempt < 3 then task.wait(0.25) end
				end
			end
		end

		local ctrlDeadline = os.clock() + 15
		while App.State.Running and App.settingSyncGen[key] == gen do
			if applyOptClientEffect(settingArg, targetState) then break end
			if os.clock() >= ctrlDeadline then break end
			task.wait(0.5)
		end
	end)
end

do
	local OPT_SYNC_LIST = {
		{ arg = "potatoMode", key = "PotatoMode" },
		{ arg = "muteMusic", key = "MuteMusic" },
		{ arg = "muteSounds", key = "MuteSound" },
		{ arg = "hidePopups", key = "HidePopUps" },
		{ arg = "hideAuras", key = "HideAuras" },
		{ arg = "hideBoosts", key = "HideBoosts" },
		{ arg = "disableCameraShake", key = "DisableCameraShake" },
		{ arg = "disableWeatherParticles", key = "DisableWeatherParticles" },
		{ arg = "disableBoostsList", key = "DisableBoostsList" },
		{ arg = "ogPetsAnimations", key = "OgPetsAnimations" },
		{ arg = "hideTradingStats", key = "HideTradingStats" },
		{ arg = "hideYourNickname", key = "HideYourNickname" },
		{ arg = "hideYourPets", key = "HideYourPets" },
		{ arg = "hideOtherPets", key = "HideOtherPets" },
		{ arg = "hidePetsInfo", key = "HidePetsInfo" },
		{ arg = "customVisiblePets", key = "CustomVisiblePets" },
		{ arg = "disableChatChannels", key = "DisableChatChannels" },
		{ arg = "hideServerTips", key = "HideServerTips" },
		{ arg = "hideMythicalNotification", key = "HideMythicalNotification" },
		{ arg = "hideEternalNotification", key = "HideEternalNotification" },
		{ arg = "hideHatchGlobalNotification", key = "HideHatchGlobalNotification" },
		{ arg = "hideAurasGlobalNotification", key = "HideAurasGlobalNotification" },
		{ arg = "disableAutoArchive", key = "DisableAutoArchive" },
		{ arg = "disableShinyCrafting", key = "DisableShinyCrafting" },
		{ arg = "lockAutoClicker", key = "LockAutoClicker" },
	}
	function App.syncAllOptimizationSettings(explicitMap)
		if not App.State or not App.State.Running then return end
		for _, item in ipairs(OPT_SYNC_LIST) do
			if (type(explicitMap) == "table" and explicitMap[item.key] ~= nil) or App.State[item.key] == true then
				toggleGameSetting(item.arg, item.key, App.State[item.key] == true)
			end
		end
	end
end

local function triggerCircus()
	local mLbl = normalizeMode(App.State.CircusGamemode, App.Data.CircusModes, "Normal")
	setCircusStatus("Playing (" .. mLbl .. ")")
	if App.flushWebhookNow then App.flushWebhookNow() end
	if App.playCircusMinigame(10, string.lower(mLbl)) and App.flushWebhookSource then
		App.flushWebhookSource("minigame", "Circus Minigame (" .. mLbl .. ")", 2.0, nil, true)
	end
	task.delay(0.4, function() if App.State.Running and not App.State.AutoPlayCircus then setCircusStatus("Ready") end end)
end

local function triggerFrozen(mode)
	local mLbl = normalizeMode(mode or App.State.FrozenTreasureGamemode, App.Data.FrozenModes, "Normal")
	setFrozenStatus("Playing (" .. mLbl .. ")")
	local rewardSvc = App.getRewardService and App.getRewardService() or getExactKnitService("RewardService")
	if type(rewardSvc) == "table" and type(rewardSvc.playFrozenTreasureMinigame) == "function" then
		if App.flushWebhookNow then App.flushWebhookNow() end
		local okF = pcall(function() return rewardSvc:playFrozenTreasureMinigame(string.lower(mLbl)) end)
		if okF and App.flushWebhookSource then
			App.flushWebhookSource("minigame", "Frozen Treasure (" .. mLbl .. ")", 2.0, nil, true)
		end
	end
	task.delay(0.4, function() if App.State.Running and not App.State.AutoPlayFrozenTreasure then setFrozenStatus("Ready") end end)
end

do
	local function setCarnivalStatus(msg)
		local s = tostring(msg or "Ready")
		App.carnivalStatus = s
		if App.fn.carnivalStatusUpdater then App.fn.carnivalStatusUpdater(s) end
	end
	App.setCarnivalStatus = setCarnivalStatus

	function App.executePlayCarnival()
		local tierStr = normalizeMode(App.State.CarnivalClaimTier, App.Data.CarnivalClaimTiers, "16: Illusion Beast (Galaxy Shiny)")
		local targetTier = math.clamp(tonumber(string.match(tostring(tierStr), "^(%d+)")) or 16, 1, 16)
		local rewardSvc = App.getRewardService and App.getRewardService() or getExactKnitService("RewardService")
		if type(rewardSvc) ~= "table"
			or type(rewardSvc.playCarnivalMinigame) ~= "function"
			or type(rewardSvc.takeCarnivalMinigameTier) ~= "function" then
			setCarnivalStatus("RewardService unavailable")
			return false
		end

		App.carnivalCurrentTier = tonumber(App.carnivalCurrentTier) or 1
		if App.carnivalCurrentTier > targetTier then
			if App.flushWebhookNow then App.flushWebhookNow() end
			local okTake, takeOk = pcall(function() return rewardSvc:takeCarnivalMinigameTier() end)
			App.carnivalCurrentTier = 1
			if okTake and takeOk then
				if App.flushWebhookSource then
					App.flushWebhookSource("minigame", "Carnival Minigame", 2.0, nil, true)
				end
				setCarnivalStatus("Claimed Tier " .. tostring(targetTier))
			end
			return okTake and takeOk == true
		end

		App.carnivalCardFlip = not App.carnivalCardFlip
		local cardIdx = App.carnivalCardFlip and 1 or 2
		setCarnivalStatus("Playing Tier " .. tostring(App.carnivalCurrentTier) .. " / " .. tostring(targetTier))
		local okCall, okPlay, res = pcall(function() return rewardSvc:playCarnivalMinigame(cardIdx) end)
		local called = (okCall and okPlay == true)
		if called and type(res) == "table" then
			if res.correct then
				if App.carnivalCurrentTier >= targetTier then
					if App.flushWebhookNow then App.flushWebhookNow() end
					local okTake, takeOk = pcall(function() return rewardSvc:takeCarnivalMinigameTier() end)
					setCarnivalStatus((okTake and takeOk) and ("Claimed Tier " .. tostring(App.carnivalCurrentTier)) or "Take failed")
					if okTake and takeOk and App.flushWebhookSource then
						App.flushWebhookSource("minigame", "Carnival Minigame", 2.0, nil, true)
					end
					App.carnivalCurrentTier = 1
				else
					App.carnivalCurrentTier = App.carnivalCurrentTier + 1
					setCarnivalStatus("Advanced to Tier " .. tostring(App.carnivalCurrentTier) .. " / " .. tostring(targetTier))
				end
			else
				App.carnivalCurrentTier = 1
				setCarnivalStatus("Missed, resetting to Tier 1")
			end
		elseif not okCall or not okPlay then
			if App.carnivalCurrentTier > 1 then
				if App.flushWebhookNow then App.flushWebhookNow() end
				local okTake, takeOk = pcall(function() return rewardSvc:takeCarnivalMinigameTier() end)
				if okTake and takeOk and App.flushWebhookSource then
					App.flushWebhookSource("minigame", "Carnival Minigame", 2.0, nil, true)
				end
				App.carnivalCurrentTier = 1
			end
		end
		task.delay(0.4, function()
			if App.State.Running and not App.State.AutoPlayCarnival then setCarnivalStatus("Ready") end
		end)
		return called
	end

	function App.executeSpinAncientWheel()
		local mLbl = normalizeMode(App.State.AncientWheelMode, App.Data.AncientWheelModes, "Normal")
		local mLow = string.lower(mLbl)
		local rewardSvc = App.getRewardService and App.getRewardService() or getExactKnitService("RewardService")
		if type(rewardSvc) ~= "table" then return false end
		local fn = nil
		if mLow == "mega" then
			fn = rewardSvc.ancientMegaWheelSpin
		elseif mLow == "ultra" then
			fn = rewardSvc.ancientUltraWheelSpin
		else
			fn = rewardSvc.ancientWheelSpin
		end
		if type(fn) ~= "function" then return false end
		if App.flushWebhookNow then App.flushWebhookNow() end
		local ok, status = pcall(fn, rewardSvc)
		if ok and (status == "success" or status == true or type(status) == "table") and App.flushWebhookSource then
			App.flushWebhookSource("wheel", "Ancient Wheel (" .. mLbl .. ")", 2.0, nil, true)
		end
		return ok and status == "success"
	end
end

local function getHudStatValue(statName)
	local ok, val = pcall(function()
		local pg = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
		local top = pg and pg:FindFirstChild("MainUI") and pg.MainUI:FindFirstChild("HUD")
			and pg.MainUI.HUD:FindFirstChild("Bars") and pg.MainUI.HUD.Bars:FindFirstChild("Top")
		local box = top and top:FindFirstChild(statName)
		if box then
			for _, d in ipairs(box:GetDescendants()) do
				if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and d.Text:match("[%d]") then
					return parseNumberValue(d.Text)
				end
			end
		end
		return nil
	end)
	return (ok and val) or 0
end

local function getStat(kind)
	if kind == "clicks" and App.cachedClicks and App.cachedClicks.Parent then return App.cachedClicks end
	if kind == "rebirths" and App.cachedRebirths and App.cachedRebirths.Parent then return App.cachedRebirths end
	local ls = LocalPlayer:FindFirstChild("leaderstats")
	if not ls then return end
	for _, s in ipairs(ls:GetChildren()) do
		if s:IsA("ValueBase") then
			local low = string.lower(s.Name)
			if kind == "clicks" and (string.find(low, "click", 1, true) or string.find(low, "клик", 1, true) or string.find(low, "strength", 1, true) or string.find(low, "power", 1, true) or string.find(low, "energy", 1, true)) then
				App.cachedClicks = s; return s
			elseif kind == "rebirths" and (string.find(low, "rebirth", 1, true) or string.find(low, "перерож", 1, true) or string.find(low, "реберт", 1, true)) then
				App.cachedRebirths = s; return s
			end
		end
	end
end

do
	local function getKnit()
		if type(App.cachedKnit) == "table" and type(App.cachedKnit.GetController) == "function" then
			return App.cachedKnit
		end
		local okK, Knit_m = pcall(function()
			local pkg = ReplicatedStorage:FindFirstChild("Packages")
			local knitMod = pkg and pkg:FindFirstChild("Knit")
			return knitMod and require(knitMod)
		end)
		if okK and type(Knit_m) == "table" then
			App.cachedKnit = Knit_m
			return Knit_m
		end
		return nil
	end

	local function getClickController()
		local cached = App.cachedClickController
		if cached and type(cached.doClick) == "function" then
			return cached
		end
		local Knit_m = getKnit()
		if Knit_m and type(Knit_m.GetController) == "function" then
			local okC, ctrl = pcall(function()
				return Knit_m.GetController("ClickController")
			end)
			if okC and type(ctrl) == "table" and type(ctrl.doClick) == "function" then
				App.cachedClickController = ctrl
				return ctrl
			end
		end
		return nil
	end

	function App.executeAutoClick()
		if not App.State.Running or not App.State.AutoClick then return end
		local ctrl = getClickController()
		if not ctrl then return end
		local ok = pcall(function()
			if type(ctrl.setLastClickType) == "function" then
				ctrl:setLastClickType(1)
			end
			ctrl:doClick()
		end)
		if not ok then
			App.cachedClickController = nil
		end
	end

	function App.getRebirthService()
		local cached = App.cachedRebirthService
		if cached and type(cached.rebirth) == "function" then
			return cached
		end
		local Knit_m = getKnit()
		if Knit_m and type(Knit_m.GetService) == "function" then
			local okS, svc = pcall(function()
				return Knit_m.GetService("RebirthService")
			end)
			if okS and type(svc) == "table" and type(svc.rebirth) == "function" then
				App.cachedRebirthService = svc
				return svc
			end
		end
		return nil
	end

	function App.getLiveGameData()
		local cached = App.cachedLiveData
		if type(cached) == "table" and type(rawget(cached, "inventory")) == "table" then
			return cached
		end
		local dc = App.cachedDataController
		if type(dc) ~= "table" then
			local Knit_m = getKnit()
			if Knit_m and type(Knit_m.GetController) == "function" then
				local okDc, ctrl = pcall(function()
					return Knit_m.GetController("DataController")
				end)
				if okDc and type(ctrl) == "table" then
					App.cachedDataController = ctrl
					dc = ctrl
				end
			end
		end
		if type(dc) == "table" then
			if type(dc.data) == "table" then
				App.cachedLiveData = dc.data
				return dc.data
			end
			if type(dc.getData) == "function" then
				local okG, d = pcall(function() return dc:getData() end)
				if okG and type(d) == "table" then
					App.cachedLiveData = d
					return d
				end
			end
		end
		local now = os.clock()
		if type(getgc) == "function" and (not App.lastGcDataScanAt or now - App.lastGcDataScanAt >= 5) then
			App.lastGcDataScanAt = now
			local okGc, gcList = pcall(getgc, true)
			if okGc and type(gcList) == "table" then
				for i = 1, #gcList do
					local obj = gcList[i]
					if type(obj) == "table" then
						local d = rawget(obj, "Data") or rawget(obj, "data")
						if type(d) == "table" and type(rawget(d, "inventory")) == "table" and type(d.inventory.pet) == "table" then
							App.cachedLiveData = d
							return d
						end
					end
				end
			end
		end
		return nil
	end

	local function getSharedRebirthModules()
		if not App.sharedRebirthsList then
			pcall(function()
				local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
				local listFolder = sharedFolder and sharedFolder:FindFirstChild("List")
				local rebMod = listFolder and listFolder:FindFirstChild("Rebirths")
				if rebMod then
					local r = require(rebMod)
					if type(r) == "table" and #r > 0 then
						App.sharedRebirthsList = r
						if not App.rebirthPresetsFromLive then
							App.RebirthPresets = buildRebirthPresets(r)
							App.TARGET_1_UD_INDEX = nil
							if App.State and type(App.State.RebirthModeIndex) == "number" then
								App.State.RebirthModeIndex = math.clamp(math.floor(App.State.RebirthModeIndex), 1, math.max(1, #App.RebirthPresets))
							end
							if App.fn and App.fn.refreshOptionBtn then pcall(App.fn.refreshOptionBtn) end
						end
					end
				end
			end)
		end
		if not App.sharedVariables then
			pcall(function()
				local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
				local varMod = sharedFolder and sharedFolder:FindFirstChild("Variables")
				if varMod then
					local v = require(varMod)
					if type(v) == "table" then App.sharedVariables = v end
				end
			end)
		end
		if not App.sharedUpgrades then
			pcall(function()
				local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
				local listFolder = sharedFolder and sharedFolder:FindFirstChild("List")
				local upgMod = listFolder and listFolder:FindFirstChild("Upgrades")
				if upgMod then
					local u = require(upgMod)
					if type(u) == "table" then App.sharedUpgrades = u end
				end
			end)
		end
		if not App.sharedRebirthValuesFn then
			pcall(function()
				local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
				local valFolder = sharedFolder and sharedFolder:FindFirstChild("Values")
				if valFolder then
					local rebValMod = valFolder:FindFirstChild("Rebirths")
					if rebValMod then
						local fn = require(rebValMod)
						if type(fn) == "function" then App.sharedRebirthValuesFn = fn end
					end
				end
			end)
		end
		return App.sharedRebirthsList, App.sharedVariables, App.sharedUpgrades, App.sharedRebirthValuesFn
	end

	function App.getRebirthListCount()
		local rebList = getSharedRebirthModules()
		if type(rebList) == "table" and #rebList > 0 then
			return #rebList
		end
		local maxPresetTier = 0
		for _, p in ipairs(App.RebirthPresets or {}) do
			if not p.isMax and p.args and type(p.args[1]) == "number" and p.args[1] > maxPresetTier then
				maxPresetTier = p.args[1]
			end
		end
		return maxPresetTier > 0 and maxPresetTier or MAX_MAX_TIER
	end

	function App.getRebirthTierCost(tier, currentRebirths)
		local rebList, vars = getSharedRebirthModules()
		local val = (type(rebList) == "table" and rebList[tier]) or nil
		if type(val) ~= "number" then
			for _, p in ipairs(App.RebirthPresets or {}) do
				if not p.isMax and p.args and p.args[1] == tier and type(p.amount) == "number" then
					val = p.amount
					break
				end
			end
		end
		local reb = isFiniteNum(currentRebirths) and currentRebirths or 0
		if type(val) == "number" and type(vars) == "table"
			and type(vars.rebirthPrice) == "number"
			and type(vars.rebirthPriceMultiplier) == "number" then
			local cost = (vars.rebirthPrice + reb * vars.rebirthPriceMultiplier) * val
				+ vars.rebirthPriceMultiplier * (val * (val - 1) / 2)
			return isFiniteNum(cost) and cost or math.huge
		end
		return math.huge
	end

	function App.getUnlockedRebirthTierCap()
		local _, _, upgrades = getSharedRebirthModules()
		local data = App.getLiveGameData()
		if type(upgrades) == "table"
			and type(upgrades.rebirthButtons) == "table"
			and type(upgrades.rebirthButtons.upgrades) == "table"
			and type(data) == "table"
			and type(data.upgrades) == "table" then
			local lvl = data.upgrades.rebirthButtons or 0
			local entry = upgrades.rebirthButtons.upgrades[lvl]
			if type(entry) == "table" and type(entry.value) == "number" and entry.value >= 1 then
				return math.floor(entry.value)
			end
		end
		return nil
	end

	function App.getRebirthGainMultiplier()
		local _, _, _, rebValFn = getSharedRebirthModules()
		local data = App.getLiveGameData()
		if type(rebValFn) == "function" and type(data) == "table" then
			local ok, mult = pcall(rebValFn, LocalPlayer, data)
			if ok and type(mult) == "number" and isFiniteNum(mult) then
				return mult
			end
		end
		return 1
	end

	function App.executeRebirth(tier)
		local svc = App.getRebirthService()
		if svc then
			local beforeReb = nil
			local dBefore = App.getLiveGameData and App.getLiveGameData()
			if type(dBefore) == "table" and type(dBefore.rebirths) == "number" then
				beforeReb = dBefore.rebirths
			end
			local ok, res = pcall(function()
				return svc:rebirth(tier)
			end)
			if ok then
				if res == "success" or res == true then
					return true, res, true
				end
				if res ~= nil then
					return false, res, true
				end
				local dAfter = App.getLiveGameData and App.getLiveGameData()
				if type(dAfter) == "table" and type(dAfter.rebirths) == "number" and type(beforeReb) == "number" and dAfter.rebirths > beforeReb then
					return true, "success", true
				end
				return false, "Wait", true
			else
				App.cachedRebirthService = nil
			end
		end
		return nil, nil, false
	end

	local function getKnitService(cacheKey, serviceName, requiredKey)
		local cached = App[cacheKey]
		if type(cached) == "table" and cached[requiredKey] ~= nil then
			return cached
		end
		local Knit_m = getKnit()
		if Knit_m and type(Knit_m.GetService) == "function" then
			local okS, svc = pcall(function()
				return Knit_m.GetService(serviceName)
			end)
			if okS and type(svc) == "table" and svc[requiredKey] ~= nil then
				App[cacheKey] = svc
				return svc
			end
		end
		return nil
	end

	function App.getEggService()
		return getKnitService("cachedEggService", "EggService", "openEgg")
	end

	function App.fireOpenEgg(eggId, openType, openParams)
		local svc = App.getEggService()
		if not svc or not svc.openEgg or type(svc.openEgg.Fire) ~= "function" then
			return false
		end
		local ok = pcall(function()
			svc.openEgg:Fire(eggId, openType, openParams or {})
		end)
		if ok and App.recordWebhookSource and eggId ~= nil then
			local lbl = App.formatEggSourceName and App.formatEggSourceName(eggId) or tostring(eggId)
			if lbl and lbl ~= "" then
				App.recordWebhookSource("egg", lbl, 4.0, tostring(eggId))
			end
		end
		if not ok then
			App.cachedEggService = nil
		end
		return ok
	end

	function App.getSkillTreeService()
		return getKnitService("cachedSkillTreeService", "SkillTreeService", "buySkillTree")
	end

	function App.buySkillTree(categoryName, skillName, level)
		local svc = App.getSkillTreeService()
		if not svc or type(svc.buySkillTree) ~= "function" then return false end
		local ok, res = pcall(function()
			return svc:buySkillTree(categoryName, skillName, level)
		end)
		if not ok then
			App.cachedSkillTreeService = nil
			return false
		end
		return (res == "success" or res == true), res
	end

	function App.getCurrentMapId()
		local now = os.clock()
		if App.cachedMapId ~= nil and App.cachedMapIdAt and now - App.cachedMapIdAt < 2.0 then
			return App.cachedMapId
		end
		local mc = App.cachedMapController
		if type(mc) ~= "table" then
			local Knit_m = getKnit()
			if Knit_m and type(Knit_m.GetController) == "function" then
				local okM, ctrl = pcall(function()
					return Knit_m.GetController("MapController")
				end)
				if okM and type(ctrl) == "table" then
					App.cachedMapController = ctrl
					mc = ctrl
				end
			end
		end
		if type(mc) == "table" and type(mc.getCurrentMap) == "function" then
			local okId, mapId = pcall(function()
				return mc:getCurrentMap(true)
			end)
			if okId and mapId ~= nil then
				App.cachedMapId = mapId
				App.cachedMapIdAt = now
				return mapId
			end
		end
		return App.cachedMapId
	end

	local function safeRequireChildPath(root, ...)
		local cur = root
		for _, seg in ipairs({ ... }) do
			if not cur then return nil end
			cur = cur:FindFirstChild(seg) or cur:WaitForChild(seg, 3)
		end
		if not cur then return nil end
		local ok, res = pcall(require, cur)
		return ok and res or nil
	end

	local function isItemActiveAndUsable(cfg)
		if type(cfg) ~= "table" then return false end
		if cfg.unusable == true or cfg.expired == true then return false end
		if type(cfg.expiryTime) == "number" and cfg.expiryTime < os.time() then return false end
		return true
	end

	local function sortEntriesByOrder(list)
		table.sort(list, function(a, b)
			local oa = tonumber(a.order) or 999999
			local ob = tonumber(b.order) or 999999
			if oa ~= ob then return oa < ob end
			local ca = tonumber(a.cost) or 0
			local cb = tonumber(b.cost) or 0
			if ca ~= cb then return ca < cb end
			return tostring(a.label) < tostring(b.label)
		end)
		return list
	end

	local function buildDynamicItemList(tbl, itemClass, filterFn)
		if type(tbl) ~= "table" then return nil end
		local out = {}
		for k, cfg in pairs(tbl) do
			if isItemActiveAndUsable(cfg) and (not filterFn or filterFn(k, cfg)) then
				table.insert(out, {
					label = tostring(cfg.name or k),
					itemName = tostring(k),
					itemClass = itemClass,
					order = tonumber(cfg.layoutOrder) or 999999,
				})
			end
		end
		return #out > 0 and sortEntriesByOrder(out) or nil
	end

	function App.loadDynamicGameData()
		if App.dynamicGameDataLoaded then return end
		App.dynamicGameDataLoaded = true

		local shared = ReplicatedStorage:FindFirstChild("Shared") or ReplicatedStorage:WaitForChild("Shared", 5)
		local listFolder = shared and (shared:FindFirstChild("List") or shared:WaitForChild("List", 5))
		if not listFolder then return end

		local itemsFolder = listFolder:FindFirstChild("Items") or listFolder:WaitForChild("Items", 3)
		if itemsFolder then
			local potionsTbl = safeRequireChildPath(itemsFolder, "Potions")
			local dynPotions = buildDynamicItemList(potionsTbl, "potion")
			if dynPotions then App.Data.Potions = dynPotions end

			local fruitsTbl = safeRequireChildPath(itemsFolder, "Fruits")
			local dynFruits = buildDynamicItemList(fruitsTbl, "fruit")
			if dynFruits then App.Data.Fruits = dynFruits end

			local smoothiesTbl = safeRequireChildPath(itemsFolder, "Smoothies")
			local dynSmoothies = buildDynamicItemList(smoothiesTbl, "smoothie")
			if dynSmoothies then App.Data.Smoothie = dynSmoothies end

			local boxesTbl = safeRequireChildPath(itemsFolder, "Boxes")
			local dynBoxes = buildDynamicItemList(boxesTbl, "box")
			if dynBoxes then App.Data.Boxes = dynBoxes end

			local activeEventsTbl = safeRequireChildPath(itemsFolder, "ActiveEvents")
			local miscItemsTbl = safeRequireChildPath(itemsFolder, "MiscItems")
			local dynStars, seenStars = {}, {}
			local function collectStars(srcTbl, clsName)
				if type(srcTbl) ~= "table" then return end
				for k, cfg in pairs(srcTbl) do
					if isItemActiveAndUsable(cfg) then
						local dispName = tostring(cfg.name or k)
						local nameLow = string.lower(dispName)
						local keyLow = string.lower(tostring(k))
						if nameLow:match("%f[%a]stars?%f[%A]") or keyLow:match("star$") then
							if not seenStars[dispName] then
								seenStars[dispName] = true
								table.insert(dynStars, {
									label = dispName,
									itemName = tostring(k),
									itemClass = clsName,
									order = tonumber(cfg.layoutOrder) or 999999,
								})
							end
						end
					end
				end
			end
			collectStars(activeEventsTbl, "activeEvent")
			collectStars(miscItemsTbl, "misc")
			if #dynStars > 0 then
				App.Data.Stars = sortEntriesByOrder(dynStars)
			end

			local diceTbl = safeRequireChildPath(itemsFolder, "AuraDices")
			if type(diceTbl) == "table" then
				App.sharedAuraDices = diceTbl
				local machineDice, specialBottomDice, discDice = {}, {}, {}
				local nowUnix = os.time()
				local function sortDiceDesc(list)
					table.sort(list, function(a, b)
						local oa = tonumber(a.order) or -999999
						local ob = tonumber(b.order) or -999999
						if oa ~= ob then return oa > ob end
						return tostring(a.label) < tostring(b.label)
					end)
					return list
				end
				for k, cfg in pairs(diceTbl) do
					if type(cfg) == "table" then
						local kStr = tostring(k)
						local isExpired = (cfg.expired == true) or (type(cfg.expiryTime) == "number" and cfg.expiryTime < nowUnix)
						local fastArg = (kStr == "secretAuraDice") and nil or true
						local rec = {
							label = tostring(cfg.name or kStr),
							args = { kStr, fastArg },
							order = tonumber(cfg.layoutOrder) or 0,
						}
						if isExpired or kStr == "chocolateAuraDice" then
							table.insert(discDice, rec)
						elseif kStr == "honeyAuraDice" or kStr == "dungeonAuraDice" or cfg.canRoll == false then
							table.insert(specialBottomDice, rec)
						else
							table.insert(machineDice, rec)
						end
					end
				end
				sortDiceDesc(machineDice)
				sortDiceDesc(specialBottomDice)
				sortDiceDesc(discDice)
				for idx, rec in ipairs(specialBottomDice) do
					if idx == 1 then rec.separatorBefore = true end
					table.insert(machineDice, rec)
				end
				if #machineDice > 0 then App.Data.AuraDice = machineDice end
				if #discDice > 0 then App.Data.DiscontinuedDice = discDice end
			end
		end

		local eggsTbl = safeRequireChildPath(listFolder, "Pets", "Eggs")
		if type(eggsTbl) == "table" then
			local dynEggs = {}
			for eggId, cfg in pairs(eggsTbl) do
				if type(cfg) == "table" and cfg.disabled ~= true and cfg.hidden ~= true and cfg.expired ~= true then
					table.insert(dynEggs, {
						label = tostring(cfg.name or eggId),
						eggId = tostring(eggId),
						order = tonumber(cfg.layoutOrder) or 999999,
						cost = tonumber(cfg.cost) or 0,
					})
				end
			end
			if #dynEggs > 0 then
				App.Data.Eggs = sortEntriesByOrder(dynEggs)
			end
		end

		local skillTreeTbl = safeRequireChildPath(listFolder, "SkillTree")
		if type(skillTreeTbl) == "table" then
			local dynCats, dynSkills = {}, {}
			for catKey, catCfg in pairs(skillTreeTbl) do
				if type(catCfg) == "table" then
					local catLabel = tostring(catCfg.name or catKey)
					table.insert(dynCats, {
						label = catLabel,
						remoteCategory = tostring(catKey),
						order = tonumber(catCfg.layoutOrder or catCfg.order) or 999999,
					})
					local skList = {}
					if type(catCfg.list) == "table" then
						for skKey, skCfg in pairs(catCfg.list) do
							if type(skCfg) == "table" and type(skCfg.list) == "table" and #skCfg.list > 0 then
								table.insert(skList, {
									skill = tostring(skKey),
									maxLevel = #skCfg.list,
									order = tonumber(skCfg.layoutOrder or skCfg.order) or 999999,
								})
							end
						end
					end
					dynSkills[catLabel] = sortEntriesByOrder(skList)
				end
			end
			if #dynCats > 0 then
				App.Data.SkillCategories = sortEntriesByOrder(dynCats)
				App.Data.SkillTree = dynSkills
			end
		end

		local upgradesTbl = safeRequireChildPath(listFolder, "Upgrades")
		if type(upgradesTbl) == "table" then
			local knownLabels = {}
			for _, u in ipairs(App.Data.Upgrades or {}) do
				if u.arg then knownLabels[tostring(u.arg)] = u.label end
			end
			local dynUpgrades = {}
			for upgKey, upgCfg in pairs(upgradesTbl) do
				if type(upgCfg) == "table" and upgCfg.disabled ~= true and upgCfg.hidden ~= true then
					local kStr = tostring(upgKey)
					table.insert(dynUpgrades, {
						label = knownLabels[kStr] or tostring(upgCfg.name or kStr),
						arg = kStr,
						order = tonumber(upgCfg.layoutOrder or upgCfg.order) or 999999,
					})
				end
			end
			if #dynUpgrades > 0 then
				App.Data.Upgrades = sortEntriesByOrder(dynUpgrades)
			end
		end

		local aurasTbl = itemsFolder and safeRequireChildPath(itemsFolder, "Auras")
		if type(aurasTbl) == "table" then
			App.sharedAuras = aurasTbl
			local dynAuras = {}
			for k, cfg in pairs(aurasTbl) do
				if type(cfg) == "table" then
					local rarLow = string.lower(tostring(cfg.rarity or ""))
					local ch = tonumber(cfg.chance)
					if rarLow == "ultimate" or (ch and ch > 0 and ch <= 5e-8) then
						local kStr = tostring(k)
						local nm = tostring(cfg.name or kStr)
						local sortKey = (ch and ch > 0) and ch or 0
						table.insert(dynAuras, { label = nm, arg = kStr, sortKey = sortKey, layout = tonumber(cfg.layoutOrder) or 999999 })
					end
				end
			end
			if #dynAuras > 0 then
				table.sort(dynAuras, function(a, b)
					if a.sortKey ~= b.sortKey then return a.sortKey > b.sortKey end
					if a.layout ~= b.layout then return a.layout > b.layout end
					return a.label < b.label
				end)
				App.Data.AuraList = dynAuras
			end
		end

		local achTbl = safeRequireChildPath(listFolder, "Achievements")
		if type(achTbl) == "table" then
			App.sharedAchievements = achTbl
		end

		local presTbl = safeRequireChildPath(listFolder, "Prestige", "Prestiges") or safeRequireChildPath(listFolder, "Prestige")
		if type(presTbl) == "table" then
			App.sharedPrestiges = presTbl
		end

		local ancientShopTbl = safeRequireChildPath(listFolder, "AncientShop") or safeRequireChildPath(listFolder, "Shop", "AncientShop")
		if type(ancientShopTbl) == "table" then
			local seenGp, mergedGp = {}, {}
			local function formatPassLabel(rawKey)
				local s = tostring(rawKey or "")
				s = s:gsub("([a-z0-9])([A-Z])", "%1 %2")
				s = s:gsub("^%l", string.upper)
				return s
			end
			for idx, g in ipairs(App.Data.AncientGamepasses or {}) do
				if g.arg then seenGp[g.arg] = true end
				g.order = tonumber(g.order) or idx
				table.insert(mergedGp, g)
			end
			for k, cfg in pairs(ancientShopTbl) do
				if type(cfg) == "number" then
					local argStr = tostring(k)
					if not seenGp[argStr] then
						seenGp[argStr] = true
						table.insert(mergedGp, {
							label = formatPassLabel(argStr),
							arg = argStr,
							order = cfg,
						})
					end
				elseif type(cfg) == "table" and cfg.disabled ~= true and cfg.hidden ~= true then
					local argStr = tostring(cfg.passId or cfg.gamepassId or cfg.arg or k)
					local isPass = (cfg.type == "gamepass" or cfg.isGamepass == true or string.find(string.lower(argStr), "pass", 1, true) ~= nil)
					if isPass and not seenGp[argStr] then
						seenGp[argStr] = true
						table.insert(mergedGp, {
							label = tostring(cfg.name or formatPassLabel(argStr)),
							arg = argStr,
							order = tonumber(cfg.layoutOrder or cfg.order or cfg.price) or 999999,
						})
					end
				end
			end
			App.Data.AncientGamepasses = sortEntriesByOrder(mergedGp)
		end

		local petsListTbl = safeRequireChildPath(listFolder, "Pets", "Pets")
		if type(petsListTbl) == "table" then
			App.sharedPetsDir = petsListTbl
		end

		local function tryExtractDungeonModes(tbl)
			if type(tbl) ~= "table" then return nil end
			local candidates = {}
			local src = (type(tbl.modes) == "table" and tbl.modes) or (type(tbl.difficulties) == "table" and tbl.difficulties) or tbl
			for k, v in pairs(src) do
				if type(v) == "table" and (v.name or v.displayName or v.difficulty or v.layoutOrder or v.order or v.waves or v.enemies or v.healthMultiplier or v.rewardMultiplier) then
					local lbl = tostring(v.displayName or v.name or (type(k) == "string" and k or ""))
					if lbl ~= "" and #lbl <= 32 then
						table.insert(candidates, {
							label = lbl:sub(1, 1):upper() .. lbl:sub(2),
							order = tonumber(v.layoutOrder) or tonumber(v.order) or tonumber(v.difficulty) or tonumber(v.index) or 999,
						})
					end
				elseif type(k) == "number" and type(v) == "string" and #v > 0 and #v <= 32 then
					table.insert(candidates, { label = v, order = tonumber(k) or 999 })
				end
			end
			if #candidates >= 2 then
				table.sort(candidates, function(a, b)
					local oa = tonumber(a.order) or 999
					local ob = tonumber(b.order) or 999
					if oa ~= ob then return oa < ob end
					return tostring(a.label) < tostring(b.label)
				end)
				local out, seen = {}, {}
				for _, c in ipairs(candidates) do
					local low = string.lower(tostring(c.label))
					if not seen[low] then
						seen[low] = true
						table.insert(out, tostring(c.label))
					end
				end
				if #out >= 2 then return out end
			end
			return nil
		end

		for _, modPath in ipairs({
			{ "Dungeons" }, { "Dungeon" }, { "DungeonModes" }, { "DungeonConfig" },
			{ "Minigames", "Dungeon" }, { "Minigames", "Dungeons" },
		}) do
			local modTbl = safeRequireChildPath(listFolder, table.unpack(modPath))
			local okD, modes = pcall(tryExtractDungeonModes, modTbl)
			if okD and modes then
				App.Data.DungeonModes = modes
				break
			end
		end
	end

	local function getDirectoryItemDisplayName(itemClass, itemName)
		if type(itemName) ~= "string" then return nil end
		local cache = App.cachedItemDirs
		if not cache then
			cache = {}
			App.cachedItemDirs = cache
			local listFolder = ReplicatedStorage:FindFirstChild("Shared") and ReplicatedStorage.Shared:FindFirstChild("List")
			local itemsFolder = listFolder and listFolder:FindFirstChild("Items")
			if itemsFolder then
				cache.potion = safeRequireChildPath(itemsFolder, "Potions") or {}
				cache.fruit = safeRequireChildPath(itemsFolder, "Fruits") or {}
				cache.smoothie = safeRequireChildPath(itemsFolder, "Smoothies") or {}
				cache.box = safeRequireChildPath(itemsFolder, "Boxes") or {}
				cache.activeEvent = safeRequireChildPath(itemsFolder, "ActiveEvents") or {}
				cache.misc = safeRequireChildPath(itemsFolder, "MiscItems") or {}
			end
		end
		if itemClass and type(cache[itemClass]) == "table" and type(cache[itemClass][itemName]) == "table" then
			return cache[itemClass][itemName].name
		end
		for _, dir in pairs(cache) do
			if type(dir) == "table" and type(dir[itemName]) == "table" and dir[itemName].name ~= nil then
				return dir[itemName].name
			end
		end
		return nil
	end

	local function getNormalizedDirName(itemClass, itemName)
		local normCache = App.dirNameNormCache
		if not normCache then
			normCache = {}
			App.dirNameNormCache = normCache
		end
		local ck = tostring(itemClass or "") .. "\0" .. tostring(itemName or "")
		local hit = normCache[ck]
		if hit ~= nil then return hit ~= false and hit or nil end
		local dirName = getDirectoryItemDisplayName(itemClass, itemName)
		if dirName ~= nil then
			local low = string.lower(tostring(dirName))
			normCache[ck] = low
			return low
		end
		normCache[ck] = false
		return nil
	end

	local function getBucketIndex(data, bucketName)
		local inv = data.inventory
		local bucketTbl = inv and inv[bucketName]
		if type(bucketTbl) ~= "table" then return nil end
		local allIdx = App.invBucketIndex
		if not allIdx then
			allIdx = {}
			App.invBucketIndex = allIdx
		end
		local now = os.clock()
		local cached = allIdx[bucketName]
		if cached and now - cached.builtAt < 1.0 then
			return cached
		end
		local byName, byLabel, byCompact = {}, {}, {}
		for guid, rec in pairs(bucketTbl) do
			if type(guid) == "string" and guid ~= "" and type(rec) == "table" and type(rec.nm) == "string" then
				local avail = tonumber(rec.am) or 1
				if avail > 0 then
					local nm = rec.nm
					if not byName[nm] then
						byName[nm] = { guid = guid, am = avail, nm = nm }
					end
					local lowDir = getNormalizedDirName(rec.cl or bucketName, nm)
					if lowDir and not byLabel[lowDir] then
						byLabel[lowDir] = { guid = guid, am = avail, nm = nm }
					end
					local comp = (string.lower(nm):gsub("[%s%p]+", ""))
					if comp ~= "" and not byCompact[comp] then
						byCompact[comp] = { guid = guid, am = avail, nm = nm }
					end
				end
			end
		end
		local built = { builtAt = now, byName = byName, byLabel = byLabel, byCompact = byCompact }
		allIdx[bucketName] = built
		return built
	end

	function App.resolveInventoryGuid(entry, expectedClass)
		if type(entry) ~= "table" then return nil, 0 end
		local data = App.getLiveGameData()
		if type(data) ~= "table" or type(data.inventory) ~= "table" then
			return nil, 0
		end

		local itemName = entry.itemName or entry.potionId or entry.fruitId or entry.boxId
		local targetClass = expectedClass or entry.itemClass

		-- Fast-path 1: O(1) direct check of cached GUID in live inventory table
		local cg, cb = entry._cachedGuid, entry._cachedBucket
		if cg and cb then
			local bucketTbl = data.inventory[cb]
			local rec = type(bucketTbl) == "table" and bucketTbl[cg] or nil
			if type(rec) == "table" then
				local avail = tonumber(rec.am) or 1
				if avail > 0 and (not itemName or rec.nm == itemName) then
					return cg, avail
				end
			end
			entry._cachedGuid = nil
			entry._cachedBucket = nil
		end

		-- Fast-path 2: O(1) negative cache so missing items don't rescan every tick
		local now = os.clock()
		if entry._missUntil and now < entry._missUntil then
			return nil, 0
		end

		local labelLow = entry._labelLow
		if labelLow == nil then
			labelLow = string.lower(tostring(entry.label or ""))
			entry._labelLow = labelLow
		end
		local compactLabel = entry._compactLabel
		if compactLabel == nil then
			compactLabel = (labelLow:gsub("[%s%p]+", ""))
			entry._compactLabel = compactLabel
		end

		local function lookupInBucket(bucketName)
			local idx = getBucketIndex(data, bucketName)
			if not idx then return nil, 0 end
			local hit = (itemName and idx.byName[itemName])
				or (labelLow ~= "" and idx.byLabel[labelLow])
				or (compactLabel ~= "" and idx.byCompact[compactLabel])
			if hit then
				local bucketTbl = data.inventory[bucketName]
				local rec = bucketTbl and bucketTbl[hit.guid]
				local avail = type(rec) == "table" and (tonumber(rec.am) or 1) or 0
				if avail > 0 then
					entry.itemName = entry.itemName or hit.nm
					entry.itemClass = entry.itemClass or bucketName
					entry._cachedGuid = hit.guid
					entry._cachedBucket = bucketName
					entry._missUntil = nil
					return hit.guid, avail
				end
			end
			return nil, 0
		end

		if targetClass and type(data.inventory[targetClass]) == "table" then
			local g, a = lookupInBucket(targetClass)
			if g then return g, a end
		end

		local fallbackBuckets = targetClass and { "misc", "activeEvent", "exclusive", "box", "potion", "fruit", "smoothie" } or nil
		if fallbackBuckets then
			for _, bName in ipairs(fallbackBuckets) do
				if bName ~= targetClass and type(data.inventory[bName]) == "table" then
					local g, a = lookupInBucket(bName)
					if g then return g, a end
				end
			end
		else
			for bucketName in pairs(data.inventory) do
				if bucketName ~= "pet" and bucketName ~= "aura" and bucketName ~= "charm" and bucketName ~= "enchant" then
					local g, a = lookupInBucket(bucketName)
					if g then return g, a end
				end
			end
		end

		if type(itemName) == "string" and itemName ~= "" then
			if not App.cachedItemUtils then
				pcall(function()
					App.cachedItemUtils = require(ReplicatedStorage.Shared.Util.ItemUtils)
				end)
			end
			local itemUtils = App.cachedItemUtils
			if type(itemUtils) == "table" and type(itemUtils.getItemFromName) == "function" then
				local okFind, itemObj, guid = pcall(itemUtils.getItemFromName, data, itemName)
				if okFind and itemObj and type(guid) == "string" and guid ~= "" then
					local avail = 1
					if type(itemObj.getAmount) == "function" then
						local okA, a = pcall(function() return itemObj:getAmount() end)
						if okA and type(a) == "number" then avail = a end
					elseif type(rawget(itemObj, "am")) == "number" then
						avail = rawget(itemObj, "am")
					end
					if avail > 0 then
						entry._missUntil = nil
						if targetClass and type(data.inventory[targetClass]) == "table" and data.inventory[targetClass][guid] then
							entry._cachedGuid = guid
							entry._cachedBucket = targetClass
						end
						return guid, avail
					end
				end
			end
		end

		entry._missUntil = now + 2.0
		return nil, 0
	end

	function App.getInventoryService()
		return getKnitService("cachedInventoryService", "InventoryService", "useItem")
	end

	function App.useInventoryItem(guid, amtOrOpts)
		if type(guid) ~= "string" or guid == "" then return false, "no_guid" end
		local svc = App.getInventoryService()
		if not svc or type(svc.useItem) ~= "function" then return false, "no_service" end
		local amount = (type(amtOrOpts) == "table" and tonumber(amtOrOpts.use)) or tonumber(amtOrOpts) or 1
		amount = math.max(1, math.floor(amount))
		local mapId = (type(amtOrOpts) == "table" and amtOrOpts.mapId) or App.getCurrentMapId()
		local opts = { use = amount, mapId = mapId }
		local ok, res = pcall(function()
			return svc:useItem(guid, opts)
		end)
		if ok and (res == "success" or res == true or res == nil or type(res) == "table") then
			return true, res
		end
		if amount > 1 then
			local ok1, res1 = pcall(function()
				return svc:useItem(guid, { use = 1, mapId = mapId })
			end)
			if ok1 and (res1 == "success" or res1 == true or res1 == nil or type(res1) == "table") then
				return true, res1
			end
		end
		if not ok then
			App.cachedInventoryService = nil
		end
		return false, tostring(res)
	end

	function App.useEntryFromInventory(entry, requestedAmount, expectedClass)
		local guid, availAmt = App.resolveInventoryGuid(entry, expectedClass)
		if not guid or availAmt <= 0 then
			return false, "not_in_inventory"
		end
		local wanted = normalizeAmount(requestedAmount)
		local useAmt = math.max(1, math.min(wanted, math.floor(availAmt)))
		local shouldTrackInv = (expectedClass == "box" or expectedClass == "auraDice" or expectedClass == "exclusiveEgg")
		if shouldTrackInv and App.flushWebhookNow then App.flushWebhookNow() end
		local ok, res = App.useInventoryItem(guid, { use = useAmt, mapId = App.getCurrentMapId() })
		if ok and shouldTrackInv and (App.flushWebhookSource or App.recordWebhookSource) then
			local itemLbl = tostring((entry and (entry.label or entry.itemName)) or "Item")
			if expectedClass == "box" then
				if App.flushWebhookSource then App.flushWebhookSource("box", itemLbl, 2.0, nil, true)
				else App.recordWebhookSource("box", itemLbl, 2.0) end
			elseif expectedClass == "auraDice" then
				App.lastAuraDiceLabel = itemLbl
				App.lastAuraDiceAt = os.clock()
				if App.flushWebhookSource then App.flushWebhookSource("aura", itemLbl, 2.5, nil, true)
				else App.recordWebhookSource("aura", itemLbl, 2.5) end
			elseif expectedClass == "exclusiveEgg" then
				local eggLbl = App.formatEggSourceName and App.formatEggSourceName(itemLbl) or itemLbl
				if App.flushWebhookSource then App.flushWebhookSource("egg", eggLbl, 2.0, entry and entry.itemName, true)
				else App.recordWebhookSource("egg", eggLbl, 2.0, entry and entry.itemName) end
			end
		end
		if availAmt <= useAmt then
			entry._cachedGuid = nil
			entry._cachedBucket = nil
			entry._missUntil = nil
		end
		return ok, res
	end

	function App.getRewardService()
		return getKnitService("cachedRewardService", "RewardService", "claimPlaytimeReward")
	end

	function App.playCircusMinigame(scoreVal, modeStr)
		local svc = App.getRewardService()
		if not svc or type(svc.playCircusMinigameRiktig) ~= "function" then return false end
		local ok = pcall(function()
			svc:playCircusMinigameRiktig(scoreVal, modeStr)
		end)
		if not ok then
			App.cachedRewardService = nil
		end
		return ok
	end

	function App.claimPlaytimeReward(rewardIdx, silent)
		local svc = App.getRewardService()
		if not svc or type(svc.claimPlaytimeReward) ~= "function" then return false end
		if App.flushWebhookNow then App.flushWebhookNow() end
		local ok, res = pcall(function()
			return svc:claimPlaytimeReward(rewardIdx, silent ~= false)
		end)
		if ok and (res == true or res == "success" or type(res) == "table") and App.flushWebhookSource then
			App.flushWebhookSource("event", "Playtime Rewards (Tier " .. tostring(rewardIdx) .. ")", 2.0, nil, true)
		elseif not ok then
			App.cachedRewardService = nil
		end
		return ok
	end

	function App.getAuraService()
		return getKnitService("cachedAuraService", "AuraService", "roll")
	end

	function App.rollAuraDice(diceName, fastRoll)
		local cfg = type(App.sharedAuraDices) == "table" and App.sharedAuraDices[diceName] or nil
		local diceLabel = tostring((type(cfg) == "table" and cfg.name) or diceName or "Aura Dice")
		if (type(cfg) == "table" and cfg.canRoll == false)
			or diceName == "honeyAuraDice"
			or diceName == "dungeonAuraDice"
			or diceName == "chocolateAuraDice" then
			return App.useEntryFromInventory({
				label = diceLabel,
				itemName = diceName,
				itemClass = "auraDice",
			}, 1, "auraDice")
		end
		local svc = App.getAuraService()
		if not svc or type(svc.roll) ~= "function" then return false end
		if App.flushWebhookNow then App.flushWebhookNow() end
		local ok, res = pcall(function()
			return svc:roll(diceName, fastRoll)
		end)
		if not ok then
			App.cachedAuraService = nil
			return false
		end
		if res == "cannotRoll" or res == "canNotRoll" then
			return App.useEntryFromInventory({
				label = diceLabel,
				itemName = diceName,
				itemClass = "auraDice",
			}, 1, "auraDice")
		end
		App.lastAuraDiceLabel = diceLabel
		App.lastAuraDiceAt = os.clock()
		if App.flushWebhookSource then
			App.flushWebhookSource("aura", diceLabel, 2.5, nil, true)
		end
		return true, res
	end

	function App.executeAutoCollectItems()
		if not App.State.Running or not App.State.AutoCollectItems then return end
		local now = tonumber(os.clock()) or 0
		App.orbFailUntil = App.orbFailUntil or {}
		App.dropFailUntil = App.dropFailUntil or {}

		local function isStarName(nameStr)
			if type(nameStr) ~= "string" then return false end
			return string.find(string.lower(nameStr), "star", 1, true) ~= nil
		end

		local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

		-- 1. Collect all Orbs (excluding any star-named items)
		local orbCtrl = App.cachedOrbController
		if type(orbCtrl) ~= "table" then
			pcall(function()
				local k = getKnit()
				if k and type(k.GetController) == "function" then
					orbCtrl = k.GetController("OrbController")
					if type(orbCtrl) == "table" then App.cachedOrbController = orbCtrl end
				end
			end)
		end

		local orbIds, orbNodes, orbSeen = {}, {}, {}
		local function addOrbCandidate(oid, node)
			if type(oid) ~= "string" or oid == "" then return end
			if isStarName(oid) then return end
			if node and isStarName(node.Name) then return end
			if orbSeen[oid] then
				if node and not orbNodes[oid] then orbNodes[oid] = node end
				return
			end
			local failAt = tonumber(App.orbFailUntil[oid])
			if failAt and now < failAt then return end
			orbSeen[oid] = true
			table.insert(orbIds, oid)
			if node then orbNodes[oid] = node end
		end

		local debris = workspace:FindFirstChild("Debris")
		local orbFolders = {}
		local orbFolderSet = {}
		if debris then
			local mainOrbs = debris:FindFirstChild("Orbs")
			if mainOrbs then
				table.insert(orbFolders, mainOrbs)
				orbFolderSet[mainOrbs] = true
			end
			for _, ch in ipairs(debris:GetChildren()) do
				if ch ~= mainOrbs and (ch:IsA("Folder") or ch:IsA("Model")) then
					local nmLow = string.lower(ch.Name)
					if string.find(nmLow, "orb", 1, true) and not string.find(nmLow, "star", 1, true) then
						table.insert(orbFolders, ch)
						orbFolderSet[ch] = true
					end
				end
			end
		end
		local wsOrbs = workspace:FindFirstChild("Orbs")
		if wsOrbs and wsOrbs ~= debris then
			table.insert(orbFolders, wsOrbs)
			orbFolderSet[wsOrbs] = true
		end

		for _, folder in ipairs(orbFolders) do
			for _, child in ipairs(folder:GetChildren()) do
				if child and child.Name ~= "" then
					addOrbCandidate(child.Name, child)
				end
			end
		end

		if type(orbCtrl) == "table" and type(orbCtrl._orbStorage) == "table" then
			for oid, val in pairs(orbCtrl._orbStorage) do
				local idStr = tostring(oid)
				local nd = (typeof(val) == "Instance") and val or (type(val) == "table" and (val.model or val.part or val.instance or val.orb)) or nil
				addOrbCandidate(idStr, nd)
			end
		end

		if #orbIds > 0 then
			local orbSvc = getKnitService("cachedOrbService", "OrbService", "collectOrbs")
			local sentOk = false
			local collectedIds = {}

			if type(orbSvc) == "table" and orbSvc.collectOrbs and type(orbSvc.collectOrbs.Fire) == "function" then
				local ok = pcall(function() orbSvc.collectOrbs:Fire(orbIds) end)
				if ok then
					sentOk = true
					for _, oid in ipairs(orbIds) do collectedIds[oid] = true end
				else
					local anySingle = false
					for _, oid in ipairs(orbIds) do
						local ok1 = pcall(function() orbSvc.collectOrbs:Fire(oid) end)
						if ok1 then
							anySingle = true
							collectedIds[oid] = true
						else
							App.orbFailUntil[oid] = now + 1.5
						end
					end
					sentOk = anySingle
				end
			end

			if not sentOk and hrp and type(firetouchinterest) == "function" then
				for _, oid in ipairs(orbIds) do
					local nd = orbNodes[oid]
					if nd and nd.Parent then
						local part = nd:IsA("BasePart") and nd or nd:FindFirstChildWhichIsA("BasePart")
						if part and part:FindFirstChildOfClass("TouchTransmitter") then
							pcall(firetouchinterest, hrp, part, 0)
							pcall(firetouchinterest, hrp, part, 1)
							collectedIds[oid] = true
							sentOk = true
						end
					end
				end
			end

			if sentOk then
				for oid in pairs(collectedIds) do
					App.orbFailUntil[oid] = nil
					if hrp then
						local att = hrp:FindFirstChild("_orbAttachment" .. oid)
						if att then pcall(function() att:Destroy() end) end
					end
					if type(orbCtrl) == "table" and type(orbCtrl._orbStorage) == "table" then
						orbCtrl._orbStorage[oid] = nil
					end
					local nd = orbNodes[oid]
					if nd and nd.Parent then
						pcall(function() nd:Destroy() end)
					end
				end
			else
				for _, oid in ipairs(orbIds) do
					if not App.orbFailUntil[oid] then
						App.orbFailUntil[oid] = now + 1.0
					end
				end
			end
		end

		-- 2. Collect ALL other dropped items physically (explicitly skipping stars!)

		local skipNames = {
			"star", "egg", "pet", "aura", "effect", "vfx", "particle", "popup", "text",
			"damage", "beam", "sound", "hatch", "explosion", "smoke", "fire", "character",
			"player", "ui", "gui", "merchant", "shop", "npc", "vendor", "dealer", "stand",
			"booth", "portal", "door", "machine", "altar", "spin", "wheel", "chest", "trade",
			"store", "craft", "upgrade", "fuse", "dungeon", "delivery", "snowman", "class",
			"pass", "quest", "leaderboard", "statue", "board", "sign", "prompt", "dialog",
			"talk", "buy", "sell", "travel", "teleport", "arena", "boss", "pedestal", "pad",
			"button", "spawn", "zone", "circle", "teleporter",
		}
		local function isIgnoredDropName(nm)
			if type(nm) ~= "string" then return true end
			local low = string.lower(nm)
			if low == "" then return true end
			for _, bad in ipairs(skipNames) do
				if string.find(low, bad, 1, true) then return true end
			end
			return false
		end

		local badPromptWords = {
			"merchant", "shop", "open", "talk", "buy", "sell", "trade", "enter", "teleport",
			"menu", "craft", "upgrade", "spin", "dungeon", "fuse", "hatch", "view", "interact",
			"deliver", "rebirth", "prestige", "store", "dealer", "vendor", "npc",
		}
		local goodPromptWords = { "collect", "claim", "pickup", "pick up", "grab", "take" }
		local function isSafePickupPrompt(pp)
			if not pp or not pp.Enabled then return false end
			local txt = string.lower(tostring(pp.ActionText or "") .. " " .. tostring(pp.ObjectText or ""))
			for _, bad in ipairs(badPromptWords) do
				if string.find(txt, bad, 1, true) then return false end
			end
			for _, good in ipairs(goodPromptWords) do
				if string.find(txt, good, 1, true) then return true end
			end
			return false
		end

		local function isIgnoredDropInstance(inst)
			if not inst or not inst.Parent then return true end
			if isStarName(inst.Name) or isIgnoredDropName(inst.Name) then return true end
			local okTags, tags = pcall(function() return inst:GetTags() end)
			if okTags and type(tags) == "table" then
				for _, tag in ipairs(tags) do
					if isIgnoredDropName(tostring(tag)) then return true end
				end
			end
			if inst:IsA("Model") then
				if inst:FindFirstChildOfClass("Humanoid") then return true end
				for _, ch in ipairs(inst:GetChildren()) do
					if ch:IsA("BasePart") or ch:IsA("ProximityPrompt") or ch:IsA("ClickDetector") then
						local chLow = string.lower(ch.Name)
						if string.find(chLow, "merchant", 1, true) or string.find(chLow, "shop", 1, true)
							or string.find(chLow, "npc", 1, true) or string.find(chLow, "vendor", 1, true)
							or string.find(chLow, "dialog", 1, true) or string.find(chLow, "dealer", 1, true) then
							return true
						end
					end
				end
			end
			local pp = inst:FindFirstChildWhichIsA("ProximityPrompt", true)
			if pp and not isSafePickupPrompt(pp) then
				return true
			end
			return false
		end

		local function tryCollectDropInstance(inst)
			local touched = false
			if isIgnoredDropInstance(inst) then return false end
			if inst:IsA("BasePart") or inst:IsA("Model") then
				local part = inst:IsA("BasePart") and inst or inst:FindFirstChildWhichIsA("BasePart")
				if hrp and part and not isIgnoredDropName(part.Name) and type(firetouchinterest) == "function" and part:FindFirstChildOfClass("TouchTransmitter") then
					pcall(firetouchinterest, hrp, part, 0)
					pcall(firetouchinterest, hrp, part, 1)
					touched = true
				end
				if type(fireproximityprompt) == "function" then
					local pp = inst:FindFirstChildWhichIsA("ProximityPrompt", true)
					if isSafePickupPrompt(pp) then
						pcall(fireproximityprompt, pp)
						touched = true
					end
				end
			end
			return touched
		end

		local dropFolders = {}
		local dropFolderNames = { "Drops", "Items", "Collectibles", "Pickups", "Gifts", "Presents", "Loot", "Coins", "Gems", "Candy", "Candies", "Rewards", "Snowflakes", "Ornaments", "DroppedItems", "WorldDrops" }
		for _, fName in ipairs(dropFolderNames) do
			local f = workspace:FindFirstChild(fName)
			if f and not isStarName(f.Name) then
				table.insert(dropFolders, f)
			end
			if debris then
				local df = debris:FindFirstChild(fName)
				if df and not orbFolderSet[df] and not isStarName(df.Name) then
					table.insert(dropFolders, df)
				end
			end
		end
		if debris then
			for _, ch in ipairs(debris:GetChildren()) do
				if not orbFolderSet[ch] and not isStarName(ch.Name) then
					if ch:IsA("Folder") and not isIgnoredDropName(ch.Name) then
						local dup = false
						for _, existing in ipairs(dropFolders) do
							if existing == ch then dup = true; break end
						end
						if not dup then table.insert(dropFolders, ch) end
					elseif (ch:IsA("BasePart") or ch:IsA("Model")) and not isIgnoredDropInstance(ch) then
						local failAt = tonumber(App.dropFailUntil[ch])
						if not failAt or now >= failAt then
							local touched = tryCollectDropInstance(ch)
							App.dropFailUntil[ch] = now + (touched and 0.6 or 1.5)
						end
					end
				end
			end
		end

		for _, folder in ipairs(dropFolders) do
			for _, item in ipairs(folder:GetChildren()) do
				if item and not isIgnoredDropInstance(item) then
					local failAt = tonumber(App.dropFailUntil[item])
					if not failAt or now >= failAt then
						local touched = tryCollectDropInstance(item)
						App.dropFailUntil[item] = now + (touched and 0.6 or 1.2)
					end
				end
			end
		end

		-- Prune stale instance entries periodically
		if not App.lastDropPruneAt or now - App.lastDropPruneAt > 15 then
			App.lastDropPruneAt = now
			for k, v in pairs(App.dropFailUntil) do
				if (typeof(k) == "Instance" and not k.Parent) or (type(v) == "number" and now > v + 5) then
					App.dropFailUntil[k] = nil
				end
			end
			for k, v in pairs(App.orbFailUntil) do
				if type(v) == "number" and now > v + 5 then
					App.orbFailUntil[k] = nil
				end
			end
		end
	end

	function App.getPlayerService()
		return getKnitService("cachedPlayerService", "PlayerService", "setTutorialStage")
	end

	function App.fireTutorialStage(stageNum)
		local svc = App.getPlayerService()
		if not svc or not svc.setTutorialStage or type(svc.setTutorialStage.Fire) ~= "function" then return false end
		local ok = pcall(function()
			svc.setTutorialStage:Fire(stageNum)
		end)
		if not ok then
			App.cachedPlayerService = nil
		end
		return ok
	end
end

local function getClicksVal()
	local data = App.getLiveGameData and App.getLiveGameData()
	if type(data) == "table" and type(data.clicks) == "number" and isFiniteNum(data.clicks) then
		return data.clicks
	end
	local st = getStat("clicks")
	if st then return parseNumberValue(st.Value) end
	for _, a in ipairs({ "Clicks", "clicks", "Strength", "Power", "Energy" }) do
		local v = LocalPlayer:GetAttribute(a)
		if v ~= nil then return parseNumberValue(v) end
	end
	return getHudStatValue("Clicks")
end

local function getRebirthsCount()
	local data = App.getLiveGameData and App.getLiveGameData()
	if type(data) == "table" and type(data.rebirths) == "number" and isFiniteNum(data.rebirths) then
		return data.rebirths
	end
	local st = getStat("rebirths")
	if st then return parseNumberValue(st.Value) end
	for _, a in ipairs({ "Rebirths", "rebirths" }) do
		local v = LocalPlayer:GetAttribute(a)
		if v ~= nil then return parseNumberValue(v) end
	end
	return getHudStatValue("Rebirths")
end
App.fn.getRebirthsCount = getRebirthsCount

local function getRebirthDelaySec()
	return math.clamp(tonumber(App.State.RebirthDelay) or 0.1, 0.05, 60)
end

local function getForecastBudget()
	return getClicksVal() + math.max(0, App.clicksPerSec or 0) * math.max(0.05, getRebirthDelaySec())
end

local function getMaxV2DelayForPreset(preset, idx)
	local map = App.State.MaxV2DelaysAfter1N
	if type(map) == "table" then
		if idx and map[idx] ~= nil then return math.clamp(tonumber(map[idx]) or 0, 0, 60) end
		if preset and preset.label then
			if map[tostring(preset.label)] ~= nil then return math.clamp(tonumber(map[tostring(preset.label)]) or 0, 0, 60) end
			local targetLow = string.lower(tostring(preset.label))
			for k, v in pairs(map) do
				if string.lower(tostring(k)) == targetLow then return math.clamp(tonumber(v) or 0, 0, 60) end
			end
		end
	end
	return math.clamp(tonumber(App.State.MaxV2After1NDefaultDelay) or 0, 0, 60)
end

local function updatePerClickGain(curClicks, forceSample)
	local now = os.clock()
	local cur = tonumber(curClicks) or 0
	if not isFiniteNum(cur) or cur < 0 then cur = 0 end
	local curReb = getRebirthsCount()
	local rebGrew = (App.lastRebirthsSample ~= nil and isFiniteNum(curReb) and curReb > App.lastRebirthsSample)
	App.lastRebirthsSample = curReb

	if App.lastClicksSample == nil or App.lastSampleClock == nil then
		App.lastClicksSample = cur; App.lastSampleClock = now
		App.State.MaxGain01s = App.gainPerClick; App.State.MaxGain03s = App.gainPerClick
		return App.gainPerClick
	end
	local windowSec = math.max(0.15, math.min(0.5, getRebirthDelaySec()))
	local elapsed = now - App.lastSampleClock
	if not forceSample and elapsed < windowSec then return App.gainPerClick end
	local dt = math.max(0.05, elapsed)
	App.lastSampleClock = now
	if cur < App.lastClicksSample then App.lastClicksSample = cur; return App.gainPerClick end
	if cur > App.lastClicksSample then
		local delta = cur - App.lastClicksSample
		App.gainPerClick = delta
		local rate = delta / dt
		if App.clicksPerSec <= 0 then App.clicksPerSec = rate
		else
			local alpha = rebGrew and 0.8 or 0.55
			App.clicksPerSec = (App.clicksPerSec * (1 - alpha)) + (rate * alpha)
		end
	end
	App.lastClicksSample = cur
	App.State.MaxGain01s = App.gainPerClick; App.State.MaxGain03s = App.gainPerClick
	return App.gainPerClick
end

local function estimateTierCost(tier, currentRebirths)
	return App.getRebirthTierCost(tier, currentRebirths)
end

local function pickMaxAffordableTier(budget, currentRebirths)
	local maxTier = App.getRebirthListCount()
	local bestTier, bestCost = nil, 0
	for t = MAX_MIN_TIER, maxTier do
		local c = estimateTierCost(t, currentRebirths)
		if budget >= c then bestTier, bestCost = t, c else break end
	end
	return bestTier, bestCost
end

local function refreshRebirthInfo()
	if (os.clock() - App.lastInfoUi) >= 0.25 then
		App.lastInfoUi = os.clock()
		if App.fn.rebirthInfoUpdater then App.fn.rebirthInfoUpdater() end
		if App.fn.christmasProgressUpdater then App.fn.christmasProgressUpdater() end
	end
end

local function getMaxV2Cap()
	if App.TARGET_1_UD_INDEX and App.RebirthPresets[App.TARGET_1_UD_INDEX] then
		return App.RebirthPresets[App.TARGET_1_UD_INDEX], App.TARGET_1_UD_INDEX
	end
	for idx, p in ipairs(App.RebirthPresets) do
		if not p.isMax and type(p.amount) == "number" and p.amount >= (CAP_1_UD_AMOUNT * 0.999) then
			App.TARGET_1_UD_INDEX = idx; return p, idx
		end
	end
	return App.Data.Fallback1UdPreset, 78
end

local function invokePresetIdx(idx, trackMax, fallbackPreset)
	ensurePresetCapacity(idx)
	local p = App.RebirthPresets[idx] or fallbackPreset
	if not p or p.isMax or not p.args then return false, "invalid" end
	local okReb, res, callOk = App.executeRebirth(p.args[1])
	if not callOk or not okReb then return false, res end
	if trackMax ~= false then
		App.bestMaxIdx = idx
		App.State.MaxLastTier = tostring(p.label)
	end
	local afterClicks, afterReb = getClicksVal(), getRebirthsCount()
	if isFiniteNum(afterClicks) then App.lastClicksSample = afterClicks end
	if isFiniteNum(afterReb) then App.lastRebirthsSample = afterReb end
	App.lastSampleClock = os.clock()
	refreshRebirthInfo()
	return true, res
end

local function runMaxRebirth(preset)
	if not App.getRebirthService() then return end
	if preset and preset.sequential250De then
		local myGen = App.maxV2Gen or 0
		local capP, capIdx = getMaxV2Cap()
		local capAmt = (capP and capP.amount) or CAP_1_UD_AMOUNT
		if not App.maxV2Done and capIdx then
			local idx = math.max(3, App.maxV2Idx or 3)
			ensurePresetCapacity(math.max(idx, capIdx))
			while idx <= capIdx and App.State.Running and App.State.AutoRebirth and myGen == (App.maxV2Gen or 0) do
				local sp = App.RebirthPresets[idx]
				if not sp or sp.isMax or not sp.args then
					idx = idx + 1; App.maxV2Idx = idx; App.maxV2StepStarted = false; App.maxV2StepNextAllowedClock = 0
				else
					local amt = sp.amount or 0
					local lblLow = string.lower(tostring(sp.label or ""))
					if (amt >= capAmt * 0.999) or (idx >= capIdx) or (lblLow == "1ud") or (lblLow == "1 ud") then
						local okCap, resCap = invokePresetIdx(capIdx, true, capP)
						if myGen ~= (App.maxV2Gen or 0) then return end
						if okCap then
							App.maxV2Done = true; App.maxV2Idx = capIdx; App.maxV2StepStarted = false; App.maxV2StepNextAllowedClock = 0
						else
							App.State.MaxLastTier = tostring((capP and capP.label) or "1Ud")
							refreshRebirthInfo()
						end
						return
					end
					if amt >= MAX_V2_AFTER_1N_THRESHOLD * 0.999 then
						local stepDelay = getMaxV2DelayForPreset(sp, idx)
						if stepDelay > 0 then
							if not App.maxV2StepStarted then
								local okStep, resStep = invokePresetIdx(idx, true)
								if myGen ~= (App.maxV2Gen or 0) then return end
								if okStep then
									App.maxV2StepStarted = true; App.maxV2StepNextAllowedClock = os.clock() + stepDelay
								else
									App.State.MaxLastTier = tostring(sp.label)
									refreshRebirthInfo()
								end
								return
							elseif os.clock() < App.maxV2StepNextAllowedClock then
								invokePresetIdx(idx, true); return
							else
								App.maxV2StepStarted = false; App.maxV2StepNextAllowedClock = 0; idx = idx + 1; App.maxV2Idx = idx
							end
						else
							local okStep, resStep = invokePresetIdx(idx, true)
							if myGen ~= (App.maxV2Gen or 0) then return end
							if okStep then
								idx = idx + 1; App.maxV2Idx = idx; App.maxV2StepStarted = false; App.maxV2StepNextAllowedClock = 0
							else
								App.State.MaxLastTier = tostring(sp.label)
								refreshRebirthInfo()
							end
							return
						end
					else
						local stepIdx = idx
						local stepLabel = tostring(sp.label or stepIdx)
						idx = idx + 1; App.maxV2Idx = idx; App.maxV2StepStarted = false; App.maxV2StepNextAllowedClock = 0
						App.State.MaxLastTier = stepLabel .. " (Fast)"
						task.spawn(function()
							if myGen ~= (App.maxV2Gen or 0) then return end
							pcall(invokePresetIdx, stepIdx, true)
						end)
						return
					end
				end
			end
		end
		if myGen ~= (App.maxV2Gen or 0) then return end
		if capP and capP.args and capIdx then
			local okCap, resCap = invokePresetIdx(capIdx, true, capP)
			if myGen ~= (App.maxV2Gen or 0) then return end
			if okCap then
				App.maxV2Done = true; App.maxV2Idx = capIdx; App.maxV2StepStarted = false; App.maxV2StepNextAllowedClock = 0
			else
				App.State.MaxLastTier = tostring(capP.label or "1Ud")
				refreshRebirthInfo()
			end
		end
		return
	end
	local curReb = getRebirthsCount()
	local targetTier, targetCost = pickMaxAffordableTier(getForecastBudget(), curReb)
	if not targetTier then return end
	local unlockedCap = App.getUnlockedRebirthTierCap()
	local candidate = targetTier
	local triedExact = false
	while candidate >= MAX_MIN_TIER do
		if not App.State.Running or not App.State.AutoRebirth then return end
		local okReb, res = App.executeRebirth(candidate)
		if okReb then
			App.bestMaxIdx = candidate
			App.State.MaxLastTier = "T" .. tostring(candidate) .. " (" .. formatNum(estimateTierCost(candidate, curReb) or targetCost) .. ")"
			local afterClicks, afterReb = getClicksVal(), getRebirthsCount()
			if isFiniteNum(afterClicks) then App.lastClicksSample = afterClicks end
			if isFiniteNum(afterReb) then App.lastRebirthsSample = afterReb end
			App.lastSampleClock = os.clock()
			refreshRebirthInfo()
			return
		end
		local resLow = string.lower(tostring(res or ""))
		if unlockedCap and candidate > unlockedCap and (string.find(resLow, "lock", 1, true) or string.find(resLow, "button", 1, true) or string.find(resLow, "upgrade", 1, true)) then
			candidate = unlockedCap
		elseif not triedExact then
			triedExact = true
			local exactTier = pickMaxAffordableTier(getClicksVal(), curReb)
			if exactTier and exactTier < candidate then
				candidate = exactTier
			else
				candidate = candidate - 1
			end
		else
			candidate = candidate - 1
		end
	end
end

local function tryFastRebirth(ignoreDelay)
	if not App.State.Running or not App.State.AutoRebirth or App.Busy.Rebirth then return end
	ensurePresetCapacity(App.State.RebirthModeIndex)
	local p = App.RebirthPresets[App.State.RebirthModeIndex]
	if not p then return end
	local delaySec = getRebirthDelaySec()
	if p.isMax and p.sequential250De then
		local curSp = App.RebirthPresets[math.max(3, App.maxV2Idx or 3)]
		local curAmt = curSp and curSp.amount or 0
		if not App.maxV2Done and curAmt < MAX_V2_AFTER_1N_THRESHOLD * 0.999 then
			delaySec = 0.1
		else
			delaySec = 0.05
		end
	end
	local now = os.clock()
	if not ignoreDelay and (now - (App.Ticks.Rebirth or 0)) < delaySec then return end
	App.Busy.Rebirth = true; App.Ticks.Rebirth = now
	task.spawn(function()
		pcall(function()
			if p.isMax then runMaxRebirth(p)
			elseif p.args then
				App.executeRebirth(p.args[1])
			end
		end)
		App.Busy.Rebirth = false
	end)
end
App.fn.tryFastRebirth = tryFastRebirth

local function copyMap(src)
	local out = {}
	for k, v in pairs(src or {}) do if v then out[k] = true end end
	return out
end

local function cleanCfgName(n)
	local c = tostring(n or ""):match("^%s*(.-)%s*$"):gsub("[^%w%-%_ ]", "")
	return c == "" and "default" or c
end

local function cfgPath(c) return CONFIG_FOLDER .. "/" .. c .. ".json" end

local function writeCfg(c, payload)
	if not hasFileApi() then return end
	ensureHubFolder()
	pcall(function() writefile(cfgPath(c), HttpService:JSONEncode(payload)) end)
end

local function readCfg(c)
	if not hasFileApi() then return end
	local p = cfgPath(c)
	local ok, raw = pcall(function() return isfile(p) and readfile(p) or nil end)
	if ok and type(raw) == "string" and raw ~= "" then
		local dOk, dec = pcall(function() return HttpService:JSONDecode(raw) end)
		if dOk and type(dec) == "table" then return dec end
	end
end

local function saveAutoload(t)
	if not hasFileApi() then return end
	ensureHubFolder()
	pcall(function() writefile(AUTOLOAD_META_FILE, HttpService:JSONEncode({ autoload = t or "none" })) end)
end

local function loadAutoload()
	if not hasFileApi() then return "none" end
	local ok, raw = pcall(function() return isfile(AUTOLOAD_META_FILE) and readfile(AUTOLOAD_META_FILE) or nil end)
	if ok and type(raw) == "string" and raw ~= "" then
		local dOk, dec = pcall(function() return HttpService:JSONDecode(raw) end)
		if dOk and type(dec) == "table" and type(dec.autoload) == "string" and dec.autoload ~= "" then return dec.autoload end
	end
	return "none"
end

local function scanConfigs()
	if not hasFileApi() or type(listfiles) ~= "function" then return end
	ensureHubFolder()
	pcall(function()
		for _, fp in ipairs(listfiles(CONFIG_FOLDER)) do
			local fn = tostring(fp):match("([^/\\]+)%.json$")
			if fn and fn ~= "_autoload" then
				local d = readCfg(fn)
				if d then App.savedConfigs[fn] = d end
			end
		end
	end)
end

local function cfgNames()
	local out = {}
	for k in pairs(App.savedConfigs) do table.insert(out, k) end
	table.sort(out)
	return out
end

local function applyCfg(d)
	if type(d) ~= "table" then return end
	for _, k in ipairs({
		"AutoClick", "AutoRebirth", "AutoUpgradeRebirths", "AutoEquipBestPets", "AutoEquipBestAura", "AutoUpgradeSkills",
		"AutoRollAura", "AutoUsePotions", "AutoUseFruits", "AutoUseSmoothie", "AutoUseStars", "AutoOpenBoxes",
		"AutoBuyAncientGamepasses", "AutoSpinAncientWheel", "AutoCollectItems", "AutoSaveConfig", "AutoPlayCircus",
		"MaxCircusAutoClickLuck", "AutoPlayFrozenTreasure", "AutoPlayCarnival", "AutoClaimAchievements",
		"AutoClaimPlaytimeRewards", "AutoClaimPrestige", "AutoClaimItemSupplyBox", "AutoClaimAncientRewards", "AutoCompleteTutorial",
		"PotatoMode", "MuteMusic", "MuteSound", "HidePopUps", "HideAuras",
		"HideBoosts", "DisableCameraShake", "DisableWeatherParticles", "DisableBoostsList",
		"OgPetsAnimations", "HideTradingStats", "HideYourNickname",
		"HideYourPets", "HideOtherPets", "HidePetsInfo", "CustomVisiblePets",
		"DisableChatChannels", "HideServerTips", "HideMythicalNotification",
		"HideEternalNotification", "HideHatchGlobalNotification", "HideAurasGlobalNotification",
		"DisableAutoArchive", "DisableShinyCrafting", "LockAutoClicker",
		"HideHatchAnimation", "AutoWinterRewards", "AutoClaimDailyReward",
		"AutoPlayDungeon", "AutoEquipBestDungeonPets",
		"WebhookPetsEnabled", "WebhookAurasEnabled", "WebhookExclusiveEggsEnabled", "WebhookIgnoreF2PExclusiveEggs",
		"WebhookDropsEnabled", "WebhookTradesEnabled", "WebhookBoothBuyEnabled", "WebhookBoothSellEnabled",
		"AutoChristmasUpgrade", "AutoChristmasPrestige", "AutoChristmasTree",
		"AutoChristmasClasses", "AutoDeliveryGift", "AutoSnowman",
		"AutoSnowmanUpgrades", "AutoChristmasBackpackUpgrader", "AutoWinterShop",
		"AutoSnowballMachine", "AutoCompleteSantaPass", "AutoClaimSantaPass", "AutoCompleteElfTutel",
		"AutoAcceptTrade", "AutoTradingMain", "AutoTradingAlt", "AutoAuraEnchant", "AutoMiscAuraEnchant",
		"AutoFishing", "AutoUpgradeFishingRod", "AutoSellFish", "AutoFishingUpgrades",
		"AutoCompleteFishdex", "AutoCollectFishdexRewards",
		"AutoCollectChests", "AutoCollectMiniChests",
		"AutoGardenPlant", "AutoGardenCollect",
		"AutoFarmUpgrades", "AutoFarmerUpgrades", "AutoCollectFruits",
		"AutoOpenTapOrb", "AutoTapForge", "AutoEquipTapSkin",
		"AutoMine", "AutoUpgradePickaxe", "AutoEnchantPickaxe", "AutoMineUpgrades",
		"AutoOreProcessor", "AutoUndergroundMarket", "AutoClaimMinerQuests",
		"AutoBuildSelected", "AutoBuildAll", "AutoBuildClan",
		"AutoFarmTree", "AutoUpgradeAxe", "AutoForestUpgrades",
		"AutoLumberjackClaim", "AutoLumberjackUpgrade", "AutoLumberjackSend",
		"BoothSniperAutoBuy",
	}) do
		if type(d[k]) == "boolean" then App.State[k] = d[k] end
	end
	if not App.isPremium() then App.State.BoothSniperAutoBuy = false end
	if type(d.WebhookUrl) == "string" then App.State.WebhookUrl = d.WebhookUrl end
	if type(d.TradingMainUsername) == "string" then App.State.TradingMainUsername = d.TradingMainUsername end
	if type(d.TradingAltUsername) == "string" then App.State.TradingAltUsername = d.TradingAltUsername end
	if type(d.SelectedAuraEnchantTarget) == "string" and d.SelectedAuraEnchantTarget ~= "" then App.State.SelectedAuraEnchantTarget = d.SelectedAuraEnchantTarget end
	if type(d.SelectedAuraEnchantGuid) == "string" then App.State.SelectedAuraEnchantGuid = d.SelectedAuraEnchantGuid end
	if type(d.SelectedMiscAuraEnchantTarget) == "string" then App.State.SelectedMiscAuraEnchantTarget = d.SelectedMiscAuraEnchantTarget end
	if type(d.SelectedMiscAuraEnchantGuid) == "string" then App.State.SelectedMiscAuraEnchantGuid = d.SelectedMiscAuraEnchantGuid end
	if type(d.SelectedPetTeams) == "table" then
		local validTeams = {}
		for _, item in ipairs(PET_TEAM_OPTIONS) do
			if d.SelectedPetTeams[item.label] then
				validTeams[item.label] = true
			end
		end
		App.State.SelectedPetTeams = validTeams
	elseif type(d.SelectedPetTeam) == "string" then
		local norm = normalizeMode(d.SelectedPetTeam, PET_TEAM_LABELS, "Default")
		App.State.SelectedPetTeams = { [norm] = true }
	end
	for _, k in ipairs({
		"SelectedSkillCategories", "SelectedUpgrades", "SelectedAuraDice",
		"SelectedDiscontinuedAuraDice", "SelectedPotions", "SelectedFruits",
		"SelectedSmoothie", "SelectedStars", "SelectedBoxes", "SelectedAncientGamepasses",
		"SelectedAuraEnchants", "SelectedMiscAuraEnchants", "WebhookPetRarities", "WebhookAuras",
		"SelectedFishdexLocations", "SelectedFishdexMutations", "SelectedGardenSeeds",
		"SelectedFarmUpgrades", "SelectedTapForgeSkins",
		"SelectedChristmasUpgrades", "SelectedElfTutelQuests",
		"SelectedSnowmanUpgrades", "SelectedWinterShopItems",
		"SelectedMineUpgrades", "SelectedOreProcessorRecipes", "SelectedMarketSlots",
		"SelectedBuildings", "SelectedTreeGroups", "SelectedForestUpgrades",
	}) do
		if type(d[k]) == "table" then App.State[k] = copyMap(d[k]) end
	end
	if d.PotionsUseAmount ~= nil then App.State.PotionsUseAmount = normalizeAmount(d.PotionsUseAmount) end
	if d.FruitsUseAmount ~= nil then App.State.FruitsUseAmount = normalizeAmount(d.FruitsUseAmount) end
	if d.SmoothieUseAmount ~= nil then App.State.SmoothieUseAmount = normalizeAmount(d.SmoothieUseAmount) end
	if d.StarsUseAmount ~= nil then App.State.StarsUseAmount = normalizeAmount(d.StarsUseAmount) end
	if d.BoxesUseAmount ~= nil then App.State.BoxesUseAmount = normalizeAmount(d.BoxesUseAmount) end
	if type(d.RebirthDelay) == "number" and d.RebirthDelay > 0 then App.State.RebirthDelay = math.clamp(d.RebirthDelay, 0.05, 60) end
	if type(d.MaxV2After1NDefaultDelay) == "number" and d.MaxV2After1NDefaultDelay >= 0 then
		App.State.MaxV2After1NDefaultDelay = math.clamp(d.MaxV2After1NDefaultDelay, 0, 60)
	end
	if type(d.MaxV2DelaysAfter1N) == "table" then
		local merged = {}
		for k, v in pairs(App.State.MaxV2DelaysAfter1N) do
			local kl = string.lower(tostring(k))
			if kl ~= "1 ud" and kl ~= "1ud" then merged[k] = v end
		end
		for k, v in pairs(d.MaxV2DelaysAfter1N) do
			local kl = string.lower(tostring(k))
			if kl ~= "1 ud" and kl ~= "1ud" then
				local num = tonumber(v)
				if num and num >= 0 then merged[tostring(k)] = math.clamp(num, 0, 60) end
			end
		end
		App.State.MaxV2DelaysAfter1N = merged
	end
	if type(d.EquipPetsDelay) == "number" and d.EquipPetsDelay > 0 then
		App.State.EquipPetsDelay = math.max(PET_EQUIP_DEFAULT_DELAY, d.EquipPetsDelay)
	end
	if type(d.RebirthModeIndex) == "number" and d.RebirthModeIndex >= 1 then
		ensurePresetCapacity(d.RebirthModeIndex)
		App.State.RebirthModeIndex = math.clamp(math.floor(d.RebirthModeIndex), 1, math.max(1, #App.RebirthPresets))
		App.maxV2Idx = 3; App.maxV2Done = false; App.maxV2StepStarted = false; App.maxV2StepNextAllowedClock = 0
	end
	if type(d.TransparencyPercent) == "number" then App.State.TransparencyPercent = math.clamp(math.floor(d.TransparencyPercent + 0.5), 1, 100) end
	if type(d.ThemeName) == "string" then App.State.ThemeName = normalizeMode(d.ThemeName, App.Data.ThemeNames, "Default") end
	if type(d.CircusGamemode) == "string" then App.State.CircusGamemode = normalizeMode(d.CircusGamemode, App.Data.CircusModes, "Normal") end
	if type(d.FrozenTreasureGamemode) == "string" then App.State.FrozenTreasureGamemode = normalizeMode(d.FrozenTreasureGamemode, App.Data.FrozenModes, "Normal") end
	if type(d.CarnivalClaimTier) == "string" then App.State.CarnivalClaimTier = normalizeMode(d.CarnivalClaimTier, App.Data.CarnivalClaimTiers, "16: Illusion Beast (Galaxy Shiny)") end
	if type(d.AncientWheelMode) == "string" then App.State.AncientWheelMode = normalizeMode(d.AncientWheelMode, App.Data.AncientWheelModes, "Normal") end
	if type(d.FishingLocation) == "string" then App.State.FishingLocation = normalizeMode(d.FishingLocation, App.Data.FishingLocations, "Fishing Bay") end
	if type(d.FishingRodUpgradeMode) == "string" then App.State.FishingRodUpgradeMode = normalizeMode(d.FishingRodUpgradeMode, App.Data.FishingRodUpgradeModes, "Auto Upgrade") end
	if type(d.GardenSeedOrder) == "string" then App.State.GardenSeedOrder = normalizeMode(d.GardenSeedOrder, App.Data.GardenSeedOrderModes, "Worst First") end
	if type(d.SelectedTapOrb) == "string" then App.State.SelectedTapOrb = normalizeMode(d.SelectedTapOrb, App.Data.TapOrbLabels, "Basic Orb") end
	if type(d.TapOrbOpenAmount) == "string" then App.State.TapOrbOpenAmount = normalizeMode(d.TapOrbOpenAmount, App.Data.TapOrbOpenAmounts, "1") end
	if type(d.ChristmasClassTarget) == "string" then App.State.ChristmasClassTarget = normalizeMode(d.ChristmasClassTarget, App.Data.ChristmasClassLabels, "Toymaker (1.5%)") end
	if type(d.SnowmanFarmMode) == "string" then App.State.SnowmanFarmMode = normalizeMode(d.SnowmanFarmMode, App.Data.SnowmanFarmModes, "Legit Farm") end
	if type(d.SnowballCraftMode) == "string" then App.State.SnowballCraftMode = normalizeMode(d.SnowballCraftMode, App.Data.SnowballCraftModes, "All Owned") end
	if type(d.DungeonMode) == "string" then App.State.DungeonMode = normalizeMode(d.DungeonMode, App.Data.DungeonModes, App.Data.DungeonModes[1] or "Normal") end
	if type(d.MineMode) == "string" then App.State.MineMode = normalizeMode(d.MineMode, App.Data.MineModes, "Normal Ores") end
	if type(d.MineFarmMode) == "string" then App.State.MineFarmMode = normalizeMode(d.MineFarmMode, App.Data.MineFarmModes, "Teleport Farm") end
	if type(d.PickaxeRuneTier) == "string" then App.State.PickaxeRuneTier = normalizeMode(d.PickaxeRuneTier, App.Data.PickaxeRuneTiers, "Tier 1") end
	if type(d.TreeFarmMode) == "string" then App.State.TreeFarmMode = normalizeMode(d.TreeFarmMode, App.Data.TreeFarmModes, "Teleport Farm") end
	if type(d.LumberjackMapId) == "string" and d.LumberjackMapId ~= "" then App.State.LumberjackMapId = d.LumberjackMapId end
	if type(d.LumberjackHours) == "string" and d.LumberjackHours ~= "" then App.State.LumberjackHours = d.LumberjackHours end
	local validSniperCats = { All = true, Pet = true, ["Exclusive Egg"] = true, Aura = true, Hoverboard = true }
	if type(d.BoothSniperCategory) == "string" and validSniperCats[d.BoothSniperCategory] then
		App.State.BoothSniperCategory = d.BoothSniperCategory
	else
		App.State.BoothSniperCategory = "All"
	end
	if type(d.BoothSniperTargets) == "table" then
		local validTradeClasses = { pet = true, exclusiveEgg = true, aura = true, mount = true }
		local cleanTargets = {}
		for k, v in pairs(d.BoothSniperTargets) do
			if type(k) == "string" and k ~= "" and type(v) == "table" then
				local cls = tostring(v.itemClass or "")
				if validTradeClasses[cls] then
					local lbl = tostring(v.label or v.itemName or k)
					local mp = tonumber(v.maxPrice)
					if not mp or not isFiniteNum(mp) or mp < 0 then
						mp = parseNumberValue(v.maxPriceText)
					end
					if not isFiniteNum(mp) or mp < 0 then mp = 0 end
					local cat = (cls == "pet" and "Pet") or (cls == "exclusiveEgg" and "Exclusive Egg") or (cls == "aura" and "Aura") or "Hoverboard"
					local mut = (cls == "pet" and type(v.mutation) == "string" and v.mutation ~= "") and v.mutation or "Any"
					local mpTxt = tostring(v.maxPriceText or (mp > 0 and formatNum(mp) or ""))
					local entry = {
						key = tostring(v.key or k),
						itemClass = cls,
						itemName = tostring(v.itemName or lbl),
						label = lbl,
						category = cat,
						mutation = mut,
						maxPrice = mp,
						maxPriceText = mpTxt,
					}
					if cls == "pet" then
						local rules = {}
						if type(v.mutationRules) == "table" then
							for _, rv in ipairs(v.mutationRules) do
								if type(rv) == "table" then
									local rMut = (type(rv.mutation) == "string" and rv.mutation ~= "") and rv.mutation or "Any"
									local rMp = tonumber(rv.maxPrice)
									if not rMp or not isFiniteNum(rMp) or rMp < 0 then
										rMp = parseNumberValue(rv.maxPriceText)
									end
									if not isFiniteNum(rMp) or rMp < 0 then rMp = 0 end
									table.insert(rules, {
										mutation = rMut,
										maxPrice = rMp,
										maxPriceText = tostring(rv.maxPriceText or (rMp > 0 and formatNum(rMp) or "")),
									})
								end
							end
						end
						if #rules == 0 then
							table.insert(rules, { mutation = mut, maxPrice = mp, maxPriceText = mpTxt })
						end
						entry.mutationRules = rules
						entry.mutation = rules[1].mutation
						entry.maxPrice = rules[1].maxPrice
						entry.maxPriceText = rules[1].maxPriceText
					end
					cleanTargets[k] = entry
				end
			end
		end
		App.State.BoothSniperTargets = cleanTargets
	end
	if type(d.PlaytimeRewardsTimer) == "number" then App.State.PlaytimeRewardsTimer = math.clamp(d.PlaytimeRewardsTimer, 0.5, 10) end
	App.State.AncientRewardsDelay = ANCIENT_REWARDS_FIXED_DELAY
	if App.State.AutoUsePotions then ensureAutoPotionWorkers() end
	if App.State.AutoUseFruits then ensureAutoFruitWorkers() end
	if App.State.AutoOpenBoxes then ensureAutoBoxWorkers() end
	if App.State.AutoPlayCircus then App.cachedCircusCf = nil; App.circusTeleOnce = false; App.lastCircusRet = 0; task.spawn(tpCircusOnce); task.spawn(triggerCircus) else App.circusTeleOnce = false; setCircusStatus("Ready") end
	if App.State.AutoCompleteTutorial then App.tutorialAutoConsumed = false; App.tutorialAutoRetries = 0; App.tutorialRetryAt = 0; task.spawn(tryAutoCompleteTutorialOnce) else App.tutorialAutoConsumed = false; App.tutorialAutoRetries = 0; App.tutorialRetryAt = 0; setTutorialStatus("Idle (runs once on toggle).") end
	if type(d.AutoHatch) == "boolean" then App.State.AutoHatch = d.AutoHatch end
	if type(d.SelectedEgg) == "string" then
		local labels = {}
		for _, entry in ipairs(App.Data.Eggs or {}) do table.insert(labels, entry.label) end
		App.State.SelectedEgg = normalizeMode(d.SelectedEgg, labels, labels[1] or "Basic")
	end
	if type(d.EggHatchMode) == "string" then App.State.EggHatchMode = normalizeMode(d.EggHatchMode, App.Data.EggHatchModes, "Max") end
	if App.State.AutoTradingMain and App.State.AutoTradingAlt then
		App.State.AutoTradingAlt = false
	end
	if App.State.AutoTradingAlt then
		App.trading50UdReachedAt = nil
	end
	if App.State.AutoAcceptTrade or App.State.AutoTradingMain or App.State.AutoTradingAlt then
		if App.hookTradeRequests then App.hookTradeRequests() end
		App.Ticks.Trading = 0
	end
	if App.fn.applyTheme then App.fn.applyTheme() end
	if App.fn.refreshConfigUI then App.fn.refreshConfigUI() end
	if App.fn.refreshBoothSniperList then pcall(App.fn.refreshBoothSniperList) end
	if App.syncHatchAnimationHook then App.syncHatchAnimationHook() end
	if App.syncAllOptimizationSettings then App.syncAllOptimizationSettings(d) end
	if App.State.AutoRebirth then App.Ticks.Rebirth = 0; App.Busy.Rebirth = false; App.maxV2StepStarted = false; App.maxV2StepNextAllowedClock = 0; tryFastRebirth(false) end
end

local function saveCfg(name)
	local c = cleanCfgName(name)
	local payload = {
		AutoClick = App.State.AutoClick, AutoRebirth = App.State.AutoRebirth, RebirthDelay = App.State.RebirthDelay,
		MaxV2After1NDefaultDelay = App.State.MaxV2After1NDefaultDelay, MaxV2DelaysAfter1N = App.State.MaxV2DelaysAfter1N,
		AutoUpgradeRebirths = App.State.AutoUpgradeRebirths, AutoEquipBestPets = App.State.AutoEquipBestPets,
		SelectedPetTeams = copyMap(App.State.SelectedPetTeams), AutoEquipBestAura = App.State.AutoEquipBestAura, EquipPetsDelay = App.State.EquipPetsDelay,
		AutoUpgradeSkills = App.State.AutoUpgradeSkills, SelectedSkillCategories = copyMap(App.State.SelectedSkillCategories),
		RebirthModeIndex = App.State.RebirthModeIndex, SelectedUpgrades = copyMap(App.State.SelectedUpgrades),
		SelectedAuraDice = copyMap(App.State.SelectedAuraDice), SelectedDiscontinuedAuraDice = copyMap(App.State.SelectedDiscontinuedAuraDice),
		AutoRollAura = App.State.AutoRollAura, SelectedPotions = copyMap(App.State.SelectedPotions),
		PotionsUseAmount = App.State.PotionsUseAmount, AutoUsePotions = App.State.AutoUsePotions,
		SelectedFruits = copyMap(App.State.SelectedFruits), FruitsUseAmount = App.State.FruitsUseAmount, AutoUseFruits = App.State.AutoUseFruits,
		SelectedSmoothie = copyMap(App.State.SelectedSmoothie), SmoothieUseAmount = App.State.SmoothieUseAmount, AutoUseSmoothie = App.State.AutoUseSmoothie,
		SelectedStars = copyMap(App.State.SelectedStars), StarsUseAmount = App.State.StarsUseAmount, AutoUseStars = App.State.AutoUseStars,
		SelectedBoxes = copyMap(App.State.SelectedBoxes), BoxesUseAmount = App.State.BoxesUseAmount, AutoOpenBoxes = App.State.AutoOpenBoxes,
		SelectedAncientGamepasses = copyMap(App.State.SelectedAncientGamepasses),
		AutoBuyAncientGamepasses = App.State.AutoBuyAncientGamepasses, AutoSpinAncientWheel = App.State.AutoSpinAncientWheel, AncientWheelMode = App.State.AncientWheelMode,
		AutoCollectItems = App.State.AutoCollectItems, AutoCompleteTutorial = App.State.AutoCompleteTutorial,
		AutoSaveConfig = App.State.AutoSaveConfig, TransparencyPercent = App.State.TransparencyPercent, ThemeName = App.State.ThemeName,
		CircusGamemode = App.State.CircusGamemode, AutoPlayCircus = App.State.AutoPlayCircus,
		MaxCircusAutoClickLuck = App.State.MaxCircusAutoClickLuck, FrozenTreasureGamemode = App.State.FrozenTreasureGamemode,
		AutoPlayFrozenTreasure = App.State.AutoPlayFrozenTreasure, AutoPlayCarnival = App.State.AutoPlayCarnival, CarnivalClaimTier = App.State.CarnivalClaimTier, AutoClaimAchievements = App.State.AutoClaimAchievements,
		PlaytimeRewardsTimer = App.State.PlaytimeRewardsTimer, AutoClaimPlaytimeRewards = App.State.AutoClaimPlaytimeRewards,
		AutoClaimPrestige = App.State.AutoClaimPrestige, AutoClaimItemSupplyBox = App.State.AutoClaimItemSupplyBox,
		AutoClaimAncientRewards = App.State.AutoClaimAncientRewards, AncientRewardsDelay = ANCIENT_REWARDS_FIXED_DELAY,
		PotatoMode = App.State.PotatoMode, MuteMusic = App.State.MuteMusic, MuteSound = App.State.MuteSound,
		HidePopUps = App.State.HidePopUps, HideAuras = App.State.HideAuras,
		HideBoosts = App.State.HideBoosts, DisableCameraShake = App.State.DisableCameraShake,
		DisableWeatherParticles = App.State.DisableWeatherParticles, DisableBoostsList = App.State.DisableBoostsList,
		OgPetsAnimations = App.State.OgPetsAnimations, HideTradingStats = App.State.HideTradingStats,
		HideYourNickname = App.State.HideYourNickname, HideYourPets = App.State.HideYourPets,
		HideOtherPets = App.State.HideOtherPets, HidePetsInfo = App.State.HidePetsInfo,
		CustomVisiblePets = App.State.CustomVisiblePets, DisableChatChannels = App.State.DisableChatChannels,
		HideServerTips = App.State.HideServerTips, HideMythicalNotification = App.State.HideMythicalNotification,
		HideEternalNotification = App.State.HideEternalNotification, HideHatchGlobalNotification = App.State.HideHatchGlobalNotification,
		HideAurasGlobalNotification = App.State.HideAurasGlobalNotification, DisableAutoArchive = App.State.DisableAutoArchive,
		DisableShinyCrafting = App.State.DisableShinyCrafting, LockAutoClicker = App.State.LockAutoClicker,
		SelectedEgg = App.State.SelectedEgg, EggHatchMode = App.State.EggHatchMode, AutoHatch = App.State.AutoHatch,
		HideHatchAnimation = App.State.HideHatchAnimation, AutoWinterRewards = App.State.AutoWinterRewards,
		AutoClaimDailyReward = App.State.AutoClaimDailyReward,
		DungeonMode = App.State.DungeonMode, AutoPlayDungeon = App.State.AutoPlayDungeon,
		AutoEquipBestDungeonPets = App.State.AutoEquipBestDungeonPets,
		WebhookUrl = App.State.WebhookUrl,
		WebhookPetsEnabled = App.State.WebhookPetsEnabled,
		WebhookPetRarities = copyMap(App.State.WebhookPetRarities),
		WebhookAurasEnabled = App.State.WebhookAurasEnabled,
		WebhookAuras = copyMap(App.State.WebhookAuras),
		WebhookExclusiveEggsEnabled = App.State.WebhookExclusiveEggsEnabled,
		WebhookIgnoreF2PExclusiveEggs = App.State.WebhookIgnoreF2PExclusiveEggs,
		WebhookDropsEnabled = App.State.WebhookDropsEnabled,
		WebhookTradesEnabled = App.State.WebhookTradesEnabled,
		WebhookBoothBuyEnabled = App.State.WebhookBoothBuyEnabled,
		WebhookBoothSellEnabled = App.State.WebhookBoothSellEnabled,
		AutoChristmasUpgrade = App.State.AutoChristmasUpgrade,
		SelectedChristmasUpgrades = copyMap(App.State.SelectedChristmasUpgrades),
		AutoChristmasPrestige = App.State.AutoChristmasPrestige,
		AutoChristmasTree = App.State.AutoChristmasTree,
		AutoChristmasClasses = App.State.AutoChristmasClasses,
		ChristmasClassTarget = App.State.ChristmasClassTarget,
		AutoDeliveryGift = App.State.AutoDeliveryGift, AutoSnowman = App.State.AutoSnowman,
		SnowmanFarmMode = App.State.SnowmanFarmMode,
		AutoSnowmanUpgrades = App.State.AutoSnowmanUpgrades,
		SelectedSnowmanUpgrades = copyMap(App.State.SelectedSnowmanUpgrades),
		AutoChristmasBackpackUpgrader = App.State.AutoChristmasBackpackUpgrader,
		AutoWinterShop = App.State.AutoWinterShop,
		SelectedWinterShopItems = copyMap(App.State.SelectedWinterShopItems),
		AutoSnowballMachine = App.State.AutoSnowballMachine,
		SnowballCraftMode = App.State.SnowballCraftMode,
		AutoCompleteSantaPass = App.State.AutoCompleteSantaPass, AutoClaimSantaPass = App.State.AutoClaimSantaPass,
		AutoCompleteElfTutel = App.State.AutoCompleteElfTutel,
		SelectedElfTutelQuests = copyMap(App.State.SelectedElfTutelQuests),
		TradingMainUsername = App.State.TradingMainUsername, TradingAltUsername = App.State.TradingAltUsername,
		AutoAcceptTrade = App.State.AutoAcceptTrade, AutoTradingMain = App.State.AutoTradingMain, AutoTradingAlt = App.State.AutoTradingAlt,
		AutoAuraEnchant = App.State.AutoAuraEnchant, SelectedAuraEnchantTarget = App.State.SelectedAuraEnchantTarget, SelectedAuraEnchantGuid = App.State.SelectedAuraEnchantGuid,
		SelectedAuraEnchants = copyMap(App.State.SelectedAuraEnchants),
		AutoMiscAuraEnchant = App.State.AutoMiscAuraEnchant, SelectedMiscAuraEnchantTarget = App.State.SelectedMiscAuraEnchantTarget, SelectedMiscAuraEnchantGuid = App.State.SelectedMiscAuraEnchantGuid,
		SelectedMiscAuraEnchants = copyMap(App.State.SelectedMiscAuraEnchants),
		AutoFishing = App.State.AutoFishing, FishingLocation = App.State.FishingLocation,
		AutoUpgradeFishingRod = App.State.AutoUpgradeFishingRod, FishingRodUpgradeMode = App.State.FishingRodUpgradeMode,
		AutoSellFish = App.State.AutoSellFish, AutoFishingUpgrades = App.State.AutoFishingUpgrades,
		AutoCompleteFishdex = App.State.AutoCompleteFishdex, AutoCollectFishdexRewards = App.State.AutoCollectFishdexRewards,
		SelectedFishdexLocations = copyMap(App.State.SelectedFishdexLocations),
		SelectedFishdexMutations = copyMap(App.State.SelectedFishdexMutations),
		AutoCollectChests = App.State.AutoCollectChests, AutoCollectMiniChests = App.State.AutoCollectMiniChests,
		AutoGardenPlant = App.State.AutoGardenPlant,
		SelectedGardenSeeds = copyMap(App.State.SelectedGardenSeeds),
		GardenSeedOrder = App.State.GardenSeedOrder,
		AutoGardenCollect = App.State.AutoGardenCollect,
		SelectedFarmUpgrades = copyMap(App.State.SelectedFarmUpgrades),
		AutoFarmUpgrades = App.State.AutoFarmUpgrades, AutoFarmerUpgrades = App.State.AutoFarmerUpgrades,
		AutoCollectFruits = App.State.AutoCollectFruits,
		AutoOpenTapOrb = App.State.AutoOpenTapOrb, SelectedTapOrb = App.State.SelectedTapOrb,
		TapOrbOpenAmount = App.State.TapOrbOpenAmount, AutoTapForge = App.State.AutoTapForge,
		SelectedTapForgeSkins = copyMap(App.State.SelectedTapForgeSkins),
		AutoEquipTapSkin = App.State.AutoEquipTapSkin,
		AutoMine = App.State.AutoMine, MineMode = App.State.MineMode, MineFarmMode = App.State.MineFarmMode,
		AutoUpgradePickaxe = App.State.AutoUpgradePickaxe, AutoEnchantPickaxe = App.State.AutoEnchantPickaxe,
		PickaxeRuneTier = App.State.PickaxeRuneTier, AutoMineUpgrades = App.State.AutoMineUpgrades,
		SelectedMineUpgrades = copyMap(App.State.SelectedMineUpgrades),
		AutoOreProcessor = App.State.AutoOreProcessor,
		SelectedOreProcessorRecipes = copyMap(App.State.SelectedOreProcessorRecipes),
		AutoUndergroundMarket = App.State.AutoUndergroundMarket,
		SelectedMarketSlots = copyMap(App.State.SelectedMarketSlots),
		AutoClaimMinerQuests = App.State.AutoClaimMinerQuests,
		AutoBuildSelected = App.State.AutoBuildSelected, AutoBuildAll = App.State.AutoBuildAll,
		AutoBuildClan = App.State.AutoBuildClan, SelectedBuildings = copyMap(App.State.SelectedBuildings),
		AutoFarmTree = App.State.AutoFarmTree, TreeFarmMode = App.State.TreeFarmMode,
		SelectedTreeGroups = copyMap(App.State.SelectedTreeGroups),
		AutoUpgradeAxe = App.State.AutoUpgradeAxe, AutoForestUpgrades = App.State.AutoForestUpgrades,
		SelectedForestUpgrades = copyMap(App.State.SelectedForestUpgrades),
		AutoLumberjackClaim = App.State.AutoLumberjackClaim, AutoLumberjackUpgrade = App.State.AutoLumberjackUpgrade,
		AutoLumberjackSend = App.State.AutoLumberjackSend, LumberjackMapId = App.State.LumberjackMapId,
		LumberjackHours = App.State.LumberjackHours,
		BoothSniperAutoBuy = App.State.BoothSniperAutoBuy,
		BoothSniperCategory = App.State.BoothSniperCategory,
		BoothSniperTargets = (function()
			local copy = {}
			for k, v in pairs(App.State.BoothSniperTargets or {}) do
				if type(k) == "string" and type(v) == "table" then
					local cls = tostring(v.itemClass or "pet")
					local entryCopy = {
						key = tostring(v.key or k),
						itemClass = cls,
						itemName = tostring(v.itemName or ""),
						label = tostring(v.label or ""),
						category = tostring(v.category or "Pet"),
						mutation = tostring(v.mutation or "Any"),
						maxPrice = tonumber(v.maxPrice) or 0,
						maxPriceText = tostring(v.maxPriceText or ""),
					}
					if cls == "pet" and type(v.mutationRules) == "table" then
						local rulesCopy = {}
						for _, rv in ipairs(v.mutationRules) do
							if type(rv) == "table" then
								table.insert(rulesCopy, {
									mutation = tostring(rv.mutation or "Any"),
									maxPrice = tonumber(rv.maxPrice) or 0,
									maxPriceText = tostring(rv.maxPriceText or ""),
								})
							end
						end
						entryCopy.mutationRules = rulesCopy
					end
					copy[k] = entryCopy
				end
			end
			return copy
		end)(),
	}
	App.savedConfigs[c] = payload; writeCfg(c, payload)
	App.State.ConfigName = c; App.State.SelectedConfig = c
	if App.fn.refreshConfigUI then App.fn.refreshConfigUI() end
end

local function scheduleAutoSave()
	if not App.State.Running or not App.State.AutoSaveConfig then return end
	local t = App.State.SelectedConfig ~= "--" and App.State.SelectedConfig or App.State.ConfigName
	if cleanCfgName(t) == "" then return end
	App.autoSaveToken = App.autoSaveToken + 1
	local tok = App.autoSaveToken
	task.delay(1.5, function()
		if App.State.Running and tok == App.autoSaveToken and App.State.AutoSaveConfig then
			saveCfg(App.State.SelectedConfig ~= "--" and App.State.SelectedConfig or App.State.ConfigName)
		end
	end)
end

local function delCfg(c)
	App.savedConfigs[c] = nil
	if type(delfile) == "function" then
		local p = cfgPath(c)
		pcall(function() if type(isfile) ~= "function" or isfile(p) then delfile(p) end end)
	end
	if App.State.SelectedConfig == c then App.State.SelectedConfig = "--" end
	if App.State.AutoloadConfig == c then
		App.State.AutoloadConfig = "none"
		saveAutoload("none")
	end
	if App.fn.refreshConfigUI then App.fn.refreshConfigUI() end
end

local function winTransp()
	return math.clamp((100 - math.clamp(tonumber(App.State.TransparencyPercent) or DEFAULT_TRANSPARENCY, 1, 100)) / 100, 0, 0.92)
end

local function tween(inst, props, dur, style, dir)
	if not inst or not inst.Parent then return end
	local ok, tw = pcall(function()
		return TweenService:Create(inst, TweenInfo.new(dur or 0.22, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	end)
	if ok and tw then tw:Play(); return tw end
end

local function pressAnim(btn, sc, down)
	if not btn or not sc then return end
	trackConn(btn.InputBegan:Connect(function(i)
		if App.State.Running and isTouchOrMouse1(i) then tween(sc, { Scale = down or 0.965 }, 0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) end
	end))
	trackConn(btn.InputEnded:Connect(function(i)
		if App.State.Running and isTouchOrMouse1(i) then tween(sc, { Scale = 1 }, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) end
	end))
end

local function corner(inst, px) Instance.new("UICorner", inst).CornerRadius = UDim.new(0, px or 7) end
local function stroke(inst, tr, th)
	local s = Instance.new("UIStroke")
	s.Color = App.Theme.CardStroke; s.Thickness = th or 1; s.Transparency = tr or 0.55; s.Parent = inst; return s
end

local function label(parent, p)
	local l = Instance.new("TextLabel")
	l.Size = p.size or UDim2.new(1, -28, 1, 0); l.Position = p.pos or UDim2.new(0, 14, 0, 0)
	l.BackgroundTransparency = 1; l.Text = p.text or ""; l.TextColor3 = p.color or App.Theme.TextPrimary
	l.Font = p.font or Enum.Font.GothamBold; l.TextSize = p.textSize or 13
	l.TextXAlignment = p.align or Enum.TextXAlignment.Left; l.ZIndex = p.zindex or 5; l.Parent = parent; return l
end

local function closeDd()
	App.ddTok = App.ddTok + 1
	if App.ddPopup and App.ddPopup.Parent then App.ddPopup:Destroy() end
	App.ddPopup, App.ddAnchor = nil, nil
end

local function closeExit()
	App.exitTok = App.exitTok + 1; local tok = App.exitTok
	if App.exitOv and App.exitOv.Parent then
		local ov = App.exitOv; App.exitOv = nil
		local sc = ov:FindFirstChild("ExitDialog") and ov.ExitDialog:FindFirstChildOfClass("UIScale")
		if sc then tween(sc, { Scale = 0.92 }, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In) end
		local tw = tween(ov, { BackgroundTransparency = 1 }, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		if tw then tw.Completed:Connect(function() if tok == App.exitTok and ov and ov.Parent then ov:Destroy() end end) else ov:Destroy() end
	end
end

local function toggleVis()
	if not App.State.Running then return end
	App.visTok = App.visTok + 1; local tok = App.visTok; closeDd()
	if App.Window.Visible and App.windowScale.Scale > 0.9 then
		App.windowScale.Scale = 1
		local tw = tween(App.windowScale, { Scale = 0.93 }, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		if tw then tw.Completed:Connect(function()
			if tok == App.visTok and App.State.Running then
				App.Window.Visible = false; App.windowScale.Scale = 1
				if App.exitOv and App.exitOv.Parent then App.exitOv.Visible = false end
			end
		end) else App.Window.Visible = false end
	else
		App.Window.Visible = true; App.windowScale.Scale = 0.93
		if App.exitOv and App.exitOv.Parent then App.exitOv.Visible = true end
		tween(App.windowScale, { Scale = 1 }, 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end
end

local function unloadHub()
	if not App.State or not App.State.Running then return end
	App.State.Running = false
	App.visTok += 1; App.ddTok += 1; App.exitTok += 1; App.autoSaveToken += 1
	for k in pairs(App.State) do if type(App.State[k]) == "boolean" then App.State[k] = false end end
	if App.syncHatchAnimationHook then pcall(App.syncHatchAnimationHook, true) end
	if App.restoreSnowmanWalkSpeed then pcall(App.restoreSnowmanWalkSpeed) end
	if App.restoreMineWalkSpeed then pcall(App.restoreMineWalkSpeed) end
	if App.restoreTreeWalkSpeed then pcall(App.restoreTreeWalkSpeed) end
	closeDd(); closeExit()
	for _, c in ipairs(App.Connections) do pcall(function() c:Disconnect() end) end
	table.clear(App.Connections)
	if App.ScreenGui and App.ScreenGui.Parent then App.ScreenGui:Destroy() end
	if getgenv and getgenv().RCU_Unload == unloadHub then getgenv().RCU_Unload = nil end
	if getgenv then
		getgenv().ZyroHubKeyAttempts = nil
		getgenv().ZyroHubAuth = nil
	end
	_G.ZyroHubAuth = nil
end

local function openExitModal()
	if not App.State.Running then return end
	closeDd(); App.exitTok = App.exitTok + 1
	if App.exitOv and App.exitOv.Parent then
		App.exitOv.Visible = true; App.exitOv.BackgroundTransparency = 0.55
		local sc = App.exitOv:FindFirstChild("ExitDialog") and App.exitOv.ExitDialog:FindFirstChildOfClass("UIScale")
		if sc then tween(sc, { Scale = 1 }, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) end
		return
	end
	local ov = Instance.new("TextButton"); ov.Size = UDim2.new(1, 0, 1, 0); ov.BackgroundColor3 = Color3.new(0, 0, 0); ov.BackgroundTransparency = 1; ov.Text = ""; ov.AutoButtonColor = false; ov.ZIndex = 70; ov.Parent = App.Window; App.exitOv = ov
	tween(ov, { BackgroundTransparency = 0.55 }, 0.18)
	local dlg = Instance.new("Frame"); dlg.Name = "ExitDialog"; dlg.Size = UDim2.new(0, 348, 0, 168); dlg.Position = UDim2.new(0.5, -174, 0.5, -84); dlg.BackgroundColor3 = App.Theme.PopupBg; dlg.BorderSizePixel = 0; dlg.ClipsDescendants = true; dlg.ZIndex = 71; dlg.Parent = ov
	corner(dlg, 12); stroke(dlg, 0.08, 1.6).Color = App.Theme.AccentBlue
	local dSc = Instance.new("UIScale"); dSc.Scale = 0.9; dSc.Parent = dlg; tween(dSc, { Scale = 1 }, 0.24)
	label(dlg, { size = UDim2.new(1, -32, 0, 26), pos = UDim2.new(0, 16, 0, 16), text = "!  Close Zyro Hub?", font = Enum.Font.GothamBlack, textSize = 16, zindex = 72 })
	label(dlg, { size = UDim2.new(1, -32, 0, 42), pos = UDim2.new(0, 16, 0, 48), text = "All active auto-farm loops and background tasks will be stopped immediately.", color = App.Theme.TextSecondary, textSize = 12, zindex = 72 })
	local cBtn = Instance.new("TextButton"); cBtn.Size = UDim2.new(0, 152, 0, 36); cBtn.Position = UDim2.new(0, 16, 1, -52); cBtn.BackgroundColor3 = App.Theme.AccentBlue; cBtn.BorderSizePixel = 0; cBtn.Text = "Close Script"; cBtn.TextColor3 = Color3.new(1, 1, 1); cBtn.Font = Enum.Font.GothamBold; cBtn.TextSize = 12.5; cBtn.ZIndex = 72; cBtn.Parent = dlg; corner(cBtn, 8)
	local xBtn = Instance.new("TextButton"); xBtn.Size = UDim2.new(0, 152, 0, 36); xBtn.Position = UDim2.new(1, -168, 1, -52); xBtn.BackgroundColor3 = App.Theme.ControlBg; xBtn.BorderSizePixel = 0; xBtn.Text = "Cancel"; xBtn.TextColor3 = App.Theme.TextPrimary; xBtn.Font = Enum.Font.GothamBold; xBtn.TextSize = 12.5; xBtn.ZIndex = 72; xBtn.Parent = dlg; corner(xBtn, 8); stroke(xBtn, 0.25, 1.2)
	xBtn.MouseButton1Click:Connect(closeExit); cBtn.MouseButton1Click:Connect(unloadHub)
end

local function inside(pos, g)
	if not g or not g.Parent or not g.Visible then return false end
	local p, s = g.AbsolutePosition, g.AbsoluteSize
	return pos.X >= p.X and pos.X <= p.X + s.X and pos.Y >= p.Y and pos.Y <= p.Y + s.Y
end

local function popupRow(ls, ordIdx, txtVal, sel, hasInd, cb)
	local r = Instance.new("TextButton"); r.LayoutOrder = ordIdx; r.Size = UDim2.new(1, -6, 0, 32); r.BackgroundColor3 = sel and App.Theme.ActiveTabBg or App.Theme.CardBg; r.BorderSizePixel = 0; r.Text = ""; r.AutoButtonColor = false; r.ZIndex = 52; r.Parent = ls; corner(r, 6); stroke(r, sel and 0.25 or 0.65, 1)
	pressAnim(r, Instance.new("UIScale", r), 0.97)
	local bar
	if hasInd then bar = Instance.new("Frame"); bar.Size = UDim2.new(0, 3, 0, 16); bar.Position = UDim2.new(0, 5, 0.5, -8); bar.BackgroundColor3 = App.Theme.AccentBlue; bar.BorderSizePixel = 0; bar.Visible = sel; bar.ZIndex = 53; bar.Parent = r; corner(bar, 99) end
	local l = label(r, { size = UDim2.new(1, -18, 1, 0), pos = UDim2.new(0, hasInd and 13 or 10, 0, 0), text = txtVal, zindex = 53 })
	r.MouseButton1Click:Connect(function() if App.State.Running and cb then cb(r, bar, l) end end)
	return r, bar, l
end

local function openDd(anc, w, h, buildFn)
	local same = (App.ddPopup ~= nil and App.ddAnchor == anc)
	closeDd()
	if same then return end

	App.ddOpenedAt = os.clock()
	App.ddAnchor = anc
	App.ddTok = App.ddTok + 1

	local guiSize = (App.ScreenGui and App.ScreenGui.AbsoluteSize) or Vector2.new(1280, 720)
	local pad = 8
	local popW = math.max(120, math.min(w or 220, math.max(120, guiSize.X - pad * 2)))
	local popH = math.clamp(h or 260, 110, math.max(110, math.min(280, guiSize.Y - pad * 2)))

	local ap, asz = anc.AbsolutePosition, anc.AbsoluteSize
	local x = math.clamp(ap.X + asz.X - popW, pad, math.max(pad, guiSize.X - popW - pad))
	local y = math.clamp(ap.Y + asz.Y + 5, pad, math.max(pad, guiSize.Y - popH - pad))

	local pop = Instance.new("Frame")
	pop.Size = UDim2.new(0, popW, 0, popH)
	pop.Position = UDim2.new(0, x, 0, y - 10)
	pop.BackgroundColor3 = App.Theme.PopupBg
	pop.BackgroundTransparency = 0.25
	pop.BorderSizePixel = 0
	pop.ClipsDescendants = true
	pop.ZIndex = 50
	pop.Parent = App.ScreenGui
	App.ddPopup = pop
	corner(pop, 8)
	stroke(pop, 0.15, 1.4)
	tween(pop, { Position = UDim2.new(0, x, 0, y), BackgroundTransparency = 0 }, 0.22)

	local sf = Instance.new("Frame")
	sf.Size = UDim2.new(1, -14, 0, 30)
	sf.Position = UDim2.new(0, 7, 0, 7)
	sf.BackgroundColor3 = App.Theme.ControlBg
	sf.BorderSizePixel = 0
	sf.ZIndex = 54
	sf.Parent = pop
	corner(sf, 6)
	stroke(sf, 0.35, 1.1)

	local sb = Instance.new("TextBox")
	sb.Size = UDim2.new(1, -30, 1, 0)
	sb.Position = UDim2.new(0, 9, 0, 0)
	sb.BackgroundTransparency = 1
	sb.PlaceholderText = "Search..."
	sb.PlaceholderColor3 = App.Theme.TextMuted
	sb.Text = ""
	sb.TextColor3 = App.Theme.TextPrimary
	sb.Font = Enum.Font.GothamBold
	sb.TextSize = 12
	sb.TextXAlignment = Enum.TextXAlignment.Left
	sb.ClearTextOnFocus = false
	sb.ZIndex = 55
	sb.Parent = sf

	label(sf, { size = UDim2.new(0, 20, 1, 0), pos = UDim2.new(1, -22, 0, 0), text = "🔍", color = App.Theme.TextMuted, textSize = 11.5, align = Enum.TextXAlignment.Center, zindex = 55 })

	local ls = Instance.new("ScrollingFrame")
	ls.Size = UDim2.new(1, -10, 1, -50)
	ls.Position = UDim2.new(0, 5, 0, 43)
	ls.BackgroundTransparency = 1
	ls.BorderSizePixel = 0
	ls.ClipsDescendants = true
	ls.ScrollBarThickness = 3
	ls.ScrollBarImageColor3 = App.Theme.AccentBlue
	ls.CanvasSize = UDim2.new(0, 0, 0, 0)
	ls.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ls.ZIndex = 51
	ls.Parent = pop

	local lpad = Instance.new("UIPadding")
	lpad.PaddingTop = UDim.new(0, 2)
	lpad.PaddingBottom = UDim.new(0, 4)
	lpad.Parent = ls

	local ll = Instance.new("UIListLayout")
	ll.SortOrder = Enum.SortOrder.LayoutOrder
	ll.Padding = UDim.new(0, 4)
	ll.Parent = ls

	local items = buildFn(ls) or {}
	sb:GetPropertyChangedSignal("Text"):Connect(function()
		local q = string.lower(sb.Text)
		for _, it in ipairs(items) do
			local m = (q == "") or (string.find(it.label, q, 1, true) ~= nil)
			if it.isVisibleFn then
				it.row.Visible = m and it.isVisibleFn(q)
			else
				it.row.Visible = m
			end
			if it.sep then it.sep.Visible = m end
		end
	end)
end

local function makeDdBtn(parent, w, initTxt)
	local b = Instance.new("TextButton"); b.Size = UDim2.new(0, w or 176, 0, 28); b.Position = UDim2.new(1, -(w or 176) - 12, 0.5, -14); b.BackgroundColor3 = App.Theme.ControlBg; b.BackgroundTransparency = 0.12; b.BorderSizePixel = 0; b.Text = ""; b.AutoButtonColor = false; b.ZIndex = 5; b.Parent = parent; corner(b, 6); stroke(b, 0.45); table.insert(App.UI.boxes, b)
	pressAnim(b, Instance.new("UIScale", b), 0.96)
	local t = label(b, { size = UDim2.new(1, -28, 1, 0), pos = UDim2.new(0, 10, 0, 0), text = initTxt or "--", zindex = 6 })
	label(b, { size = UDim2.new(0, 20, 1, 0), pos = UDim2.new(1, -22, 0, 0), text = "∨", color = App.Theme.TextSecondary, textSize = 11, align = Enum.TextXAlignment.Center, zindex = 6 })
	trackConn(b.MouseEnter:Connect(function() if App.State.Running then tween(b, { BackgroundTransparency = 0 }, 0.15) end end))
	trackConn(b.MouseLeave:Connect(function() if App.State.Running then tween(b, { BackgroundTransparency = 0.12 }, 0.15) end end))
	return b, t
end

local function makeSwitch(parent, key, onTog)
	local hit = Instance.new("TextButton"); hit.Size = UDim2.new(1, 0, 1, 0); hit.BackgroundTransparency = 1; hit.Text = ""; hit.AutoButtonColor = false; hit.ZIndex = 5; hit.Parent = parent
	local tr = Instance.new("Frame"); tr.Size = UDim2.new(0, 40, 0, 22); tr.Position = UDim2.new(1, -52, 0.5, -11); tr.BorderSizePixel = 0; tr.ZIndex = 6; tr.Parent = parent; corner(tr, 99); stroke(tr, 0.35)
	local kb = Instance.new("Frame"); kb.Size = UDim2.new(0, 16, 0, 16); kb.Position = UDim2.new(0, 3, 0.5, -8); kb.BorderSizePixel = 0; kb.ZIndex = 7; kb.Parent = tr; corner(kb, 99)
	local kSc = Instance.new("UIScale", kb)
	trackConn(hit.InputBegan:Connect(function(i) if App.State.Running and isTouchOrMouse1(i) then tween(kSc, { Scale = 0.84 }, 0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) end end))
	trackConn(hit.InputEnded:Connect(function(i) if App.State.Running and isTouchOrMouse1(i) then tween(kSc, { Scale = 1 }, 0.18) end end))
	local function ref(inst)
		local act = App.State[key] == true
		local bg, kp, kc = act and App.Theme.SwitchOnBg or App.Theme.SwitchOffBg, act and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8), act and App.Theme.SwitchOnKnob or App.Theme.SwitchOffKnob
		if inst then tr.BackgroundColor3 = bg; kb.Position = kp; kb.BackgroundColor3 = kc
		else tween(tr, { BackgroundColor3 = bg }, 0.2); tween(kb, { Position = kp, BackgroundColor3 = kc }, 0.24) end
	end
	trackConn(hit.MouseButton1Click:Connect(function()
		if not App.State.Running then return end
		App.State[key] = not App.State[key]; ref(false)
		if onTog then onTog(App.State[key]) end
		if key ~= "AutoSaveConfig" then scheduleAutoSave() end
	end))
	local fn = function() ref(true) end
	table.insert(App.UI.switches, { refresh = fn }); ref(true)
	table.insert(App.UI.refreshers, fn); return fn
end

local function addSwitchRow(pg, cfg)
	local locked = (cfg.premium == true and not App.isPremium()) or App.isFeatureLocked(cfg.key)
	local titleText = locked and (tostring(cfg.title or "") .. "  [★ PREMIUM]") or cfg.title
	local c = pg.addRowCard(cfg.sub and 48 or 42, (cfg.title or "") .. " " .. (cfg.sub or ""))
	label(c, { size = UDim2.new(0.75, 0, 0, 18), pos = UDim2.new(0, 14, 0, cfg.sub and 7 or 12), text = titleText, color = locked and Color3.fromRGB(255, 214, 82) or nil, zindex = 5 })
	local subLbl = cfg.sub and label(c, { size = UDim2.new(0.75, 0, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = locked and "Requires Premium key" or cfg.sub, color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 }) or nil
	local ref
	ref = makeSwitch(c, cfg.key, function(a)
		if a and ((cfg.premium == true and not App.isPremium()) or App.isFeatureLocked(cfg.key)) then
			App.State[cfg.key] = false
			if ref then ref() end
			return
		end
		if cfg.onToggle then cfg.onToggle(a) end
	end)
	return ref, subLbl
end

local function makeMultiSelect(pg, cfg)
	local c = pg.addRowCard(42, cfg.label)
	label(c, { size = UDim2.new(0.55, 0, 1, 0), text = cfg.label, zindex = 5 })
	local b, t = makeDdBtn(c, 176, "--")
	local function ref()
		local ch = {}
		for _, o in ipairs(cfg.options) do if App.State[cfg.stateMap][o.label] then table.insert(ch, o.label) end end
		t.Text = (#ch == 0 and "--") or (#ch == 1 and ch[1]) or (tostring(#ch) .. " Selected")
		if cfg.onRefresh then cfg.onRefresh(ch) end
	end
	ref()
	trackConn(b.MouseButton1Click:Connect(function()
		if not App.State.Running then return end
		openDd(b, 250, cfg.popHeight or 300, function(ls)
			local items, ord = {}, 0
			for _, o in ipairs(cfg.options) do
				local sep
				if o.separatorBefore then
					ord = ord + 1; sep = Instance.new("Frame"); sep.LayoutOrder = ord; sep.Size = UDim2.new(1, -6, 0, 10); sep.BackgroundTransparency = 1; sep.ZIndex = 52; sep.Parent = ls
					local ln = Instance.new("Frame"); ln.Size = UDim2.new(1, -12, 0, 1); ln.Position = UDim2.new(0, 6, 0.5, 0); ln.BackgroundColor3 = App.Theme.CardStroke; ln.BackgroundTransparency = 0.35; ln.BorderSizePixel = 0; ln.ZIndex = 52; ln.Parent = sep
				end
				ord = ord + 1
				local row = popupRow(ls, ord, o.label, App.State[cfg.stateMap][o.label] == true, true, function(rb, bar)
					local sel = not (App.State[cfg.stateMap][o.label] == true)
					App.State[cfg.stateMap][o.label] = sel or nil
					if bar then bar.Visible = sel end
					tween(rb, { BackgroundColor3 = sel and App.Theme.ActiveTabBg or App.Theme.CardBg }, 0.18)
					ref(); scheduleAutoSave()
				end)
				table.insert(items, { row = row, sep = sep, label = string.lower(o.label) })
			end
			return items
		end)
	end))
	table.insert(App.UI.refreshers, ref); return ref
end

local function makeSelectAll(pg, title, stateMap, opts, refFn)
	local c = pg.addRowCard(42, title)
	local b = Instance.new("TextButton"); b.Size = UDim2.new(1, 0, 1, 0); b.BackgroundTransparency = 1; b.Text = ""; b.AutoButtonColor = false; b.ZIndex = 5; b.Parent = c
	label(b, { size = UDim2.new(0.8, 0, 1, 0), text = title, zindex = 6 })
	local ar = label(b, { size = UDim2.new(0, 22, 1, 0), pos = UDim2.new(1, -28, 0, 0), text = ">", color = App.Theme.TextSecondary, textSize = 14, align = Enum.TextXAlignment.Center, zindex = 6 })
	pressAnim(b, Instance.new("UIScale", ar), 0.85)
	trackConn(b.MouseEnter:Connect(function() if App.State.Running then tween(ar, { Position = UDim2.new(1, -24, 0, 0) }, 0.16) end end))
	trackConn(b.MouseLeave:Connect(function() if App.State.Running then tween(ar, { Position = UDim2.new(1, -28, 0, 0) }, 0.16) end end))
	trackConn(b.MouseButton1Click:Connect(function()
		if not App.State.Running then return end
		local m, add = App.State[stateMap], false
		for _, o in ipairs(opts) do if not m[o.label] then add = true; break end end
		local v = add or nil
		for _, o in ipairs(opts) do m[o.label] = v end
		if refFn then refFn() end; scheduleAutoSave()
	end))
end

local function makeAction(pg, title, sub, cb)
	local c = pg.addRowCard(sub and 48 or 42, (title or "") .. " " .. (sub or ""))
	local b = Instance.new("TextButton"); b.Size = UDim2.new(1, 0, 1, 0); b.BackgroundTransparency = 1; b.Text = ""; b.AutoButtonColor = false; b.ZIndex = 5; b.Parent = c
	label(b, { size = UDim2.new(1, -46, 0, 18), pos = UDim2.new(0, 14, 0, sub and 7 or 12), text = title, zindex = 6 })
	local sl = sub and label(b, { size = UDim2.new(1, -46, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = sub, color = App.Theme.TextMuted, textSize = 11.5, zindex = 6 }) or nil
	local ar = label(b, { size = UDim2.new(0, 22, 1, 0), pos = UDim2.new(1, -28, 0, 0), text = ">", color = App.Theme.TextSecondary, textSize = 14, align = Enum.TextXAlignment.Center, zindex = 6 })
	pressAnim(b, Instance.new("UIScale", ar), 0.85)
	trackConn(b.MouseEnter:Connect(function() if App.State.Running then tween(ar, { Position = UDim2.new(1, -24, 0, 0) }, 0.16) end end))
	trackConn(b.MouseLeave:Connect(function() if App.State.Running then tween(ar, { Position = UDim2.new(1, -28, 0, 0) }, 0.16) end end))
	trackConn(b.MouseButton1Click:Connect(function() if App.State.Running and cb then cb() end end))
	return sl
end

local function makeAmountInput(pg, lblTxt, getter, setter)
	local c = pg.addRowCard(42, lblTxt)
	label(c, { size = UDim2.new(0.55, 0, 1, 0), text = lblTxt, zindex = 5 })
	local bx = Instance.new("Frame"); bx.Size = UDim2.new(0, 176, 0, 28); bx.Position = UDim2.new(1, -188, 0.5, -14); bx.BackgroundColor3 = App.Theme.ControlBg; bx.BackgroundTransparency = 0.15; bx.BorderSizePixel = 0; bx.ZIndex = 5; bx.Parent = c; corner(bx, 6); stroke(bx, 0.55); table.insert(App.UI.boxes, bx)
	local inp = Instance.new("TextBox"); inp.Size = UDim2.new(1, -16, 1, 0); inp.Position = UDim2.new(0, 8, 0, 0); inp.BackgroundTransparency = 1; inp.PlaceholderText = "1"; inp.PlaceholderColor3 = App.Theme.TextMuted; inp.Text = tostring(getter()); inp.TextColor3 = App.Theme.TextPrimary; inp.Font = Enum.Font.GothamBold; inp.TextSize = 12; inp.TextXAlignment = Enum.TextXAlignment.Left; inp.ClearTextOnFocus = false; inp.ZIndex = 6; inp.Parent = bx
	table.insert(App.UI.refreshers, function() inp.Text = tostring(getter()) end)
	trackConn(inp.FocusLost:Connect(function()
		local val = normalizeAmount(inp.Text)
		setter(val)
		inp.Text = tostring(getter())
		scheduleAutoSave()
	end))
end

local function makeModeDd(pg, lblTxt, list, getter, setter)
	local c = pg.addRowCard(42, lblTxt)
	label(c, { size = UDim2.new(0.55, 0, 1, 0), text = lblTxt, zindex = 5 })
	local b, t = makeDdBtn(c, 176, tostring(getter()))
	trackConn(b.MouseButton1Click:Connect(function()
		if not App.State.Running then return end
		local desiredH = math.clamp(#list * 38 + 54, 120, 260)
		openDd(b, 220, desiredH, function(ls)
			local items = {}
			for i, m in ipairs(list) do
				local mStr = tostring(m)
				items[i] = {
					row = popupRow(ls, i, mStr, m == getter(), false, function()
						setter(m)
						t.Text = mStr
						scheduleAutoSave()
						closeDd()
					end),
					label = string.lower(mStr),
				}
			end
			return items
		end)
	end))
	table.insert(App.UI.refreshers, function() t.Text = tostring(getter()) end)
end

local function attachSectionBuilders(parentFrame, entryList)
	local ord = 0
	return {
		frame = parentFrame,
		nextOrder = function() ord = ord + 1; return ord end,
		addGroupTitle = function(t)
			ord = ord + 1; local l = label(parentFrame, { size = UDim2.new(1, 0, 0, 24), text = t, textSize = 14, zindex = 5 }); l.LayoutOrder = ord
			table.insert(entryList, { kind = "group", inst = l, text = string.lower(t) }); return l
		end,
		addDividerRow = function()
			ord = ord + 1; local f = Instance.new("Frame"); f.LayoutOrder = ord; f.Size = UDim2.new(1, 0, 0, 10); f.BackgroundTransparency = 1; f.ZIndex = 4; f.Parent = parentFrame
			local ln = Instance.new("Frame"); ln.Size = UDim2.new(1, -12, 0, 1); ln.Position = UDim2.new(0, 6, 0.5, 0); ln.BackgroundColor3 = App.Theme.CardStroke; ln.BackgroundTransparency = 0.35; ln.BorderSizePixel = 0; ln.ZIndex = 5; ln.Parent = f
			table.insert(entryList, { kind = "divider", inst = f, text = "" }); return f
		end,
		addRowCard = function(ht, hint)
			ord = ord + 1; local c = Instance.new("Frame"); c.LayoutOrder = ord; c.Size = UDim2.new(1, 0, 0, ht or 42); c.BackgroundColor3 = App.Theme.CardBg; c.BackgroundTransparency = 0.22; c.BorderSizePixel = 0; c.ZIndex = 4; c.Parent = parentFrame
			corner(c, 7); stroke(c, 0.52); table.insert(App.UI.cards, c)
			local en = { kind = "item", inst = c, text = string.lower(hint or "") }; table.insert(entryList, en)
			task.defer(function()
				if c and c.Parent then
					local buf = {}
					for _, d in ipairs(c:GetDescendants()) do
						if (d:IsA("TextLabel") or d:IsA("TextBox") or d:IsA("TextButton")) and d.Text ~= "" then table.insert(buf, d.Text) end
					end
					if #buf > 0 then en.text = (en.text ~= "" and (en.text .. " ") or "") .. string.lower(table.concat(buf, " ")) end
				end
			end)
			return c
		end,
	}
end

local function createPage(tabName)
	local p = Instance.new("Frame"); p.Name = "Page_" .. tabName:gsub("[%s/]", "_"); p.Size = UDim2.new(1, 0, 0, 0); p.AutomaticSize = Enum.AutomaticSize.Y; p.BackgroundTransparency = 1; p.Visible = false; p.ZIndex = 4; p.Parent = App.Pane
	local ll = Instance.new("UIListLayout"); ll.SortOrder = Enum.SortOrder.LayoutOrder; ll.Padding = UDim.new(0, 8); ll.Parent = p
	local es = {}; App.UI.entries[tabName] = es; App.UI.pages[tabName] = p
	local sec = attachSectionBuilders(p, es)
	local h = label(p, { size = UDim2.new(1, 0, 0, 30), text = tabName, textSize = 20, zindex = 5 })
	h.LayoutOrder = sec.nextOrder()
	table.insert(es, { kind = "header", inst = h, text = string.lower(tabName) })
	return sec
end

local function selectTab(name, skipReset)
	closeDd(); App.State.ActiveTab = name
	if not skipReset and App.State.SearchQuery == "" then App.prevTab = name end
	App.tabTok = App.tabTok + 1; local tok = App.tabTok
	for k, d in pairs(App.UI.navs) do
		local act = (k == name)
		tween(d.btn, { BackgroundColor3 = act and App.Theme.ActiveTabBg or App.Theme.CardBg, BackgroundTransparency = act and 0.1 or 0.45 }, 0.2)
		d.label.TextColor3 = act and App.Theme.TextPrimary or App.Theme.TextSecondary
		d.ind.Visible = act
		if act then d.ind.Size = UDim2.new(0, 3, 0, 6); d.ind.Position = UDim2.new(0, 4, 0.5, -3); tween(d.ind, { Size = UDim2.new(0, 3, 0, 18), Position = UDim2.new(0, 4, 0.5, -9) }, 0.24) end
	end
	for k, p in pairs(App.UI.pages) do
		if k == name then p.Visible = true; p.Position = UDim2.new(0, 0, 0, 0)
		elseif p.Visible and tok == App.tabTok then p.Visible = false end
	end
end

local function filterTab(name, q)
	local d, pData = App.UI.navs[name], App.UI.entries[name]
	local tMatch = string.find(string.lower(name), q, 1, true) ~= nil
	local cMatch, gVis, vCnt = false, false, 0
	if pData then
		for _, e in ipairs(pData) do
			if e.kind == "header" then e.inst.Visible = tMatch
			elseif e.kind == "group" then gVis = tMatch or (string.find(e.text, q, 1, true) ~= nil); e.inst.Visible = gVis; vCnt = 0
			elseif e.kind == "item" then local m = tMatch or gVis or (string.find(e.text, q, 1, true) ~= nil); e.inst.Visible = m; if m then cMatch = true; vCnt = vCnt + 1 end
			elseif e.kind == "divider" then e.inst.Visible = (not tMatch) and (vCnt > 0) end
		end
		if tMatch then for _, e in ipairs(pData) do e.inst.Visible = true end
		elseif not cMatch then for _, e in ipairs(pData) do if e.kind == "group" then e.inst.Visible = false end end end
	end
	local show = tMatch or cMatch
	if d then d.btn.Visible = show end
	return show
end

local function applyTheme()
	local ch = App.Data.Themes[App.State.ThemeName] or App.Data.Themes.Default
	for k, v in pairs(ch) do App.Theme[k] = v end
	App.WinterOverlay.Visible = (App.State.ThemeName == "Winter")
	local wt = winTransp()
	App.Window.BackgroundColor3 = App.Theme.WindowBg; tween(App.Window, { BackgroundTransparency = wt }, 0.22)
	App.mainStroke.Color = App.Theme.CardStroke
	if App.UI.topBar then App.UI.topBar.BackgroundColor3 = App.Theme.TopBarBg; tween(App.UI.topBar, { BackgroundTransparency = math.clamp(wt * 0.45 + 0.04, 0, 0.85) }, 0.22) end
	if App.UI.topGrad then App.UI.topGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, App.Theme.AccentBlue), ColorSequenceKeypoint.new(0.45, App.Theme.TopBarBg), ColorSequenceKeypoint.new(1, App.Theme.TopBarBg) }) end
	if App.UI.pill then App.UI.pill.BackgroundColor3 = App.Theme.AccentBlue end
	if App.UI.badge then
		local bw = App.UI.badgeWrap
		local bSt = App.UI.badgeStroke
		local bGr = App.UI.badgeGrad
		local bDot = App.UI.badgeDot
		if App.isOwner() then
			App.UI.badge.Text = "OWNER"
			App.UI.badge.Size = UDim2.new(1, -18, 1, 0)
			App.UI.badge.Position = UDim2.new(0, 14, 0, 0)
			App.UI.badge.TextColor3 = Color3.fromRGB(255, 246, 255)
			App.UI.badge.TextStrokeTransparency = 0.65
			App.UI.badge.TextStrokeColor3 = Color3.fromRGB(48, 12, 84)
			if bw then
				bw.Visible = true
				bw.Size = UDim2.new(0, 74, 0, 22)
				bw.Position = UDim2.new(0, 122, 0.5, -11)
				bw.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				bw.BackgroundTransparency = 0.08
			end
			if bDot then
				bDot.Visible = true
				bDot.BackgroundColor3 = Color3.fromRGB(246, 212, 255)
			end
			if bSt then
				bSt.Color = Color3.fromRGB(224, 158, 255)
				bSt.Thickness = 1.25
				bSt.Transparency = 0.08
			end
			if bGr then
				bGr.Enabled = true
				bGr.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(118, 42, 206)),
					ColorSequenceKeypoint.new(0.5, Color3.fromRGB(186, 92, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(98, 28, 180)),
				})
			end
		elseif App.isPremium() then
			App.UI.badge.Text = "PREMIUM"
			App.UI.badge.Size = UDim2.new(1, -18, 1, 0)
			App.UI.badge.Position = UDim2.new(0, 14, 0, 0)
			App.UI.badge.TextColor3 = Color3.fromRGB(255, 252, 232)
			App.UI.badge.TextStrokeTransparency = 0.62
			App.UI.badge.TextStrokeColor3 = Color3.fromRGB(76, 46, 0)
			if bw then
				bw.Visible = true
				bw.Size = UDim2.new(0, 86, 0, 22)
				bw.Position = UDim2.new(0, 122, 0.5, -11)
				bw.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				bw.BackgroundTransparency = 0.08
			end
			if bDot then
				bDot.Visible = true
				bDot.BackgroundColor3 = Color3.fromRGB(255, 242, 160)
			end
			if bSt then
				bSt.Color = Color3.fromRGB(255, 222, 92)
				bSt.Thickness = 1.25
				bSt.Transparency = 0.08
			end
			if bGr then
				bGr.Enabled = true
				bGr.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(188, 118, 10)),
					ColorSequenceKeypoint.new(0.5, Color3.fromRGB(246, 192, 24)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(174, 106, 8)),
				})
			end
		else
			App.UI.badge.Text = "FREE"
			App.UI.badge.Size = UDim2.new(1, -8, 1, 0)
			App.UI.badge.Position = UDim2.new(0, 4, 0, 0)
			App.UI.badge.TextColor3 = Color3.fromRGB(210, 222, 236)
			App.UI.badge.TextStrokeTransparency = 1
			if bw then
				bw.Visible = true
				bw.Size = UDim2.new(0, 58, 0, 20)
				bw.Position = UDim2.new(0, 122, 0.5, -10)
				bw.BackgroundColor3 = Color3.fromRGB(40, 48, 60)
				bw.BackgroundTransparency = 0.2
			end
			if bDot then
				bDot.Visible = false
			end
			if bSt then
				bSt.Color = Color3.fromRGB(108, 124, 146)
				bSt.Thickness = 1
				bSt.Transparency = 0.35
			end
			if bGr then bGr.Enabled = false end
		end
	end
	if App.UI.topDiv then App.UI.topDiv.BackgroundColor3 = App.Theme.AccentLine end
	for _, ic in ipairs(App.UI.winIcons) do
		if ic and ic.Parent then
			if ic:IsA("TextButton") then ic.TextColor3 = App.Theme.TextPrimary
			elseif ic:IsA("UIStroke") then ic.Color = App.Theme.TextPrimary
			elseif ic:IsA("Frame") then ic.BackgroundColor3 = App.Theme.TextPrimary end
		end
	end
	if App.UI.sidebar then App.UI.sidebar.BackgroundColor3 = App.Theme.SidebarBg; tween(App.UI.sidebar, { BackgroundTransparency = math.clamp(wt * 0.55 + 0.08, 0.05, 0.88) }, 0.22) end
	if App.UI.sideScroll then App.UI.sideScroll.ScrollBarImageColor3 = App.Theme.AccentBlue end
	if App.UI.sideDiv then App.UI.sideDiv.BackgroundColor3 = App.Theme.CardStroke end
	for name, d in pairs(App.UI.navs) do
		local act = (name == App.State.ActiveTab)
		tween(d.btn, { BackgroundColor3 = act and App.Theme.ActiveTabBg or App.Theme.CardBg, BackgroundTransparency = act and 0.1 or 0.45 }, 0.2)
		d.label.TextColor3 = act and App.Theme.TextPrimary or App.Theme.TextSecondary
	end
	for _, c in ipairs(App.UI.cards) do if c.Parent then c.BackgroundColor3 = App.Theme.CardBg; tween(c, { BackgroundTransparency = math.clamp(wt * 0.5 + 0.14, 0.12, 0.88) }, 0.22); local st = c:FindFirstChildOfClass("UIStroke"); if st then st.Color = App.Theme.CardStroke end end end
	for _, b in ipairs(App.UI.boxes) do if b.Parent then b.BackgroundColor3 = App.Theme.ControlBg; local st = b:FindFirstChildOfClass("UIStroke"); if st then st.Color = App.Theme.CardStroke end end end
	for _, ind in ipairs(App.UI.inds) do if ind.Parent then ind.BackgroundColor3 = App.Theme.AccentBlue end end
	for _, sw in ipairs(App.UI.switches) do if sw.refresh then sw.refresh() end end
	for _, rf in ipairs(App.UI.refreshers) do if rf then pcall(rf) end end
end
App.fn.applyTheme = applyTheme

local function buildRebirthsSection(pg)
	local oc = pg.addRowCard(42, "Select Rebirth Option")
	label(oc, { size = UDim2.new(0.55, 0, 1, 0), text = "Select Rebirth Option", zindex = 5 })
	ensurePresetCapacity(App.State.RebirthModeIndex)
	local b, t = makeDdBtn(oc, 176, App.RebirthPresets[App.State.RebirthModeIndex].label)
	App.fn.refreshOptionBtn = function()
		ensurePresetCapacity(App.State.RebirthModeIndex)
		t.Text = (App.RebirthPresets[App.State.RebirthModeIndex] and App.RebirthPresets[App.State.RebirthModeIndex].label) or "Max"
	end
	table.insert(App.UI.refreshers, App.fn.refreshOptionBtn)
	trackConn(b.MouseButton1Click:Connect(function()
		if not App.State.Running then return end
		openDd(b, 210, 265, function(ls)
			local items = {}
			for i, p in ipairs(App.RebirthPresets) do
				items[i] = { row = popupRow(ls, i, p.label, i == App.State.RebirthModeIndex, true, function()
					ensurePresetCapacity(i); App.State.RebirthModeIndex = i; App.maxV2Idx = 3; App.maxV2Done = false; App.maxV2StepStarted = false; App.maxV2StepNextAllowedClock = 0
					App.Ticks.Rebirth = 0; App.Busy.Rebirth = false
					App.fn.refreshOptionBtn(); refreshRebirthInfo(); scheduleAutoSave(); closeDd(); tryFastRebirth(false)
				end), label = string.lower(p.label) }
			end
			return items
		end)
	end))

	local dc = pg.addRowCard(42, "Rebirth Delay")
	label(dc, { size = UDim2.new(0.55, 0, 1, 0), text = "Rebirth Delay", zindex = 5 })
	local bx = Instance.new("Frame"); bx.Size = UDim2.new(0, 176, 0, 28); bx.Position = UDim2.new(1, -188, 0.5, -14); bx.BackgroundColor3 = App.Theme.ControlBg; bx.BackgroundTransparency = 0.15; bx.BorderSizePixel = 0; bx.ZIndex = 5; bx.Parent = dc; corner(bx, 6); stroke(bx, 0.55); table.insert(App.UI.boxes, bx)
	local inp = Instance.new("TextBox"); inp.Size = UDim2.new(1, -16, 1, 0); inp.Position = UDim2.new(0, 8, 0, 0); inp.BackgroundTransparency = 1; inp.PlaceholderText = "0.1"; inp.PlaceholderColor3 = App.Theme.TextMuted; inp.Text = tostring(App.State.RebirthDelay); inp.TextColor3 = App.Theme.TextPrimary; inp.Font = Enum.Font.GothamBold; inp.TextSize = 12; inp.TextXAlignment = Enum.TextXAlignment.Left; inp.ClearTextOnFocus = false; inp.ZIndex = 6; inp.Parent = bx
	table.insert(App.UI.refreshers, function() inp.Text = tostring(App.State.RebirthDelay) end)
	trackConn(inp.FocusLost:Connect(function()
		local n = tonumber((tostring(inp.Text or ""):gsub(",", ".")))
		App.State.RebirthDelay = (n and n > 0) and math.clamp(n, 0.05, 60) or 0.1
		inp.Text = tostring(App.State.RebirthDelay); App.Ticks.Rebirth = 0; App.Busy.Rebirth = false; scheduleAutoSave()
	end))

	local ic = pg.addRowCard(48, "Rebirth Info")
	label(ic, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Rebirth Info", zindex = 5 })
	local il = label(ic, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = "Rebirths: 0 | Max: None (+0/s)", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
	App.fn.rebirthInfoUpdater = function()
		if not App.Window.Visible or App.State.ActiveTab ~= "Auto Farm" then return end
		local rebCount = getRebirthsCount()
		local pr = App.RebirthPresets[App.State.RebirthModeIndex]
		local disp
		if pr and pr.isMax and not pr.sequential250De then
			local tier, estCost = pickMaxAffordableTier(getForecastBudget(), rebCount)
			disp = tier and string.format("T%d (%s)", tier, formatNum(estCost)) or "None"
		elseif pr and pr.isMax and App.State.MaxLastTier and App.State.MaxLastTier ~= "" and App.State.MaxLastTier ~= "-" then
			disp = tostring(App.State.MaxLastTier)
		else
			disp = tostring(pr and pr.label or "1")
		end
		il.Text = string.format("Rebirths: %s | %s (+%s/s)", formatNum(rebCount), disp, formatNum(App.clicksPerSec or 0))
	end

	addSwitchRow(pg, { title = "Auto Rebirth", key = "AutoRebirth", onToggle = function(a)
		if a then App.maxV2Idx = 3; App.maxV2Done = false; App.maxV2StepStarted = false; App.maxV2StepNextAllowedClock = 0; App.Ticks.Rebirth = 0; App.Busy.Rebirth = false; tryFastRebirth(false) end
	end })
end

local function buildAutoFarmPage()
	local pg = createPage("Auto Farm")
	pg.addGroupTitle("Auto Click")
	addSwitchRow(pg, { title = "Auto Click", key = "AutoClick", onToggle = function(a) if a then App.Ticks.AutoClick = 0 end end })
	pg.addGroupTitle("Rebirths")
	buildRebirthsSection(pg)
	pg.addGroupTitle("Player Upgrades")
	makeSelectAll(pg, "Select All Upgrades", "SelectedUpgrades", App.Data.Upgrades, makeMultiSelect(pg, { label = "Select Upgrades", stateMap = "SelectedUpgrades", options = App.Data.Upgrades }))
	addSwitchRow(pg, { title = "Auto Buy Selected Upgrades", key = "AutoUpgradeRebirths" })
	pg.addGroupTitle("Pets & Aura")
	makeSelectAll(pg, "Select All Pet Teams", "SelectedPetTeams", App.Data.PetTeams, makeMultiSelect(pg, {
		label = "Pet Teams",
		stateMap = "SelectedPetTeams",
		options = App.Data.PetTeams,
		popHeight = 200,
		onRefresh = function()
			App.Ticks.PetEquip = 0
			if App.State.AutoEquipBestPets then
				task.spawn(function() pcall(executeAutoPetEquip) end)
			end
		end,
	}))
	addSwitchRow(pg, { title = "Auto Pet Equip", key = "AutoEquipBestPets", onToggle = function(a)
		if a then
			App.Ticks.PetEquip = 0
			task.spawn(function() pcall(executeAutoPetEquip) end)
		end
	end })
	addSwitchRow(pg, { title = "Auto Equip Aura", key = "AutoEquipBestAura", onToggle = function(a)
		if a then
			App.Ticks.AuraEquip = 0
			task.spawn(function() if App.executeAutoEquipAura then pcall(App.executeAutoEquipAura) end end)
		end
	end })
	addSwitchRow(pg, { title = "Auto Equip Tap Skin", key = "AutoEquipTapSkin", onToggle = function(a)
		if a then
			App.Ticks.TapSkinEquip = 0
			task.spawn(function() if App.executeAutoEquipTapSkin then pcall(App.executeAutoEquipTapSkin) end end)
		end
	end })
	pg.addGroupTitle("Skill Tree")
	makeSelectAll(pg, "Select All Skill Categories", "SelectedSkillCategories", App.Data.SkillCategories, makeMultiSelect(pg, { label = "Select Skill Categories", stateMap = "SelectedSkillCategories", options = App.Data.SkillCategories, popHeight = 250 }))
	addSwitchRow(pg, { title = "Auto Upgrade Skills", key = "AutoUpgradeSkills", onToggle = function(a) if a then App.Ticks.SkillTree = 0 end end })
end

local function getEggSharedMaxSlot(data, eggId)
	local maxCount = 3
	if type(data) ~= "table" then
		return maxCount
	end

	pcall(function()
		local okMaxFn, maxFn = pcall(function() return require(ReplicatedStorage.Shared.Values.MaxEggs) end)
		if okMaxFn and type(maxFn) == "function" then
			local res = maxFn(LocalPlayer, data, eggId, nil)
			if type(res) == "number" and isFiniteNum(res) and res >= 1 then
				maxCount = math.max(maxCount, math.floor(res))
			end
		end
	end)

	pcall(function()
		local okUp, upMod = pcall(function() return require(ReplicatedStorage.Shared.Util.UpgradeUtils) end)
		if okUp and type(upMod) == "table" and type(upMod.getAllUpgradeMultipliers) == "function" then
			local bonus = tonumber(upMod.getAllUpgradeMultipliers(data, "eggsOpen")) or 0
			if bonus > 0 then
				maxCount = math.max(maxCount, 3 + math.floor(bonus))
			end
		end
	end)

	if type(data.passes) == "table" and data.passes.extraEgg then maxCount += 3 end
	if type(data.ancientShop) == "table" and data.ancientShop.extraEggOpen then maxCount += 1 end
	if type(data.activeBoosts) == "table" then
		if data.activeBoosts.hotCocoa then maxCount += 3 end
		if data.activeBoosts.fallApple then maxCount += 3 end
		if data.activeBoosts.watermelon then maxCount += 2 end
		for _, k in ipairs({
			"partyCake", "halloweenCandy", "gingerbread", "toadstool",
			"royalHoneyJar", "honeyEgg", "anniversaryCrown", "easterCupcake",
			"magicCore", "orange"
		}) do
			if data.activeBoosts[k] then maxCount += 1 end
		end
	end

	return math.clamp(maxCount, 1, 100)
end

local function getEggCostAndCurrency(data, eggId)
	local okEggs, eggsList = pcall(function() return require(ReplicatedStorage.Shared.List.Pets.Eggs) end)
	local eggCfg = (okEggs and type(eggsList) == "table") and eggsList[eggId] or nil
	local currency = (eggCfg and eggCfg.currency) or "clicks"
	local cost = (eggCfg and tonumber(eggCfg.cost)) or 0

	pcall(function()
		local okUtil, eggUtils = pcall(function() return require(ReplicatedStorage.Shared.Util.EggUtils) end)
		if okUtil and type(eggUtils) == "table" then
			if type(eggUtils.getCurrency) == "function" then
				local c = eggUtils.getCurrency(eggId, nil)
				if type(c) == "string" and c ~= "" then currency = c end
			end
			if type(eggUtils.getEggCost) == "function" then
				local v = eggUtils.getEggCost(LocalPlayer, data, eggId, nil)
				if type(v) == "number" and isFiniteNum(v) and v > 0 then cost = v end
			end
		end
	end)

	return cost, currency
end

local function getPlayerCurrencyAmount(data, currency)
	if type(data) ~= "table" then return 0 end
	local okItem, itemUtils = pcall(function() return require(ReplicatedStorage.Shared.Util.ItemUtils) end)
	if okItem and type(itemUtils) == "table" and type(itemUtils.getItemFromName) == "function" then
		local item = itemUtils.getItemFromName(data, currency)
		if item and type(item.getAmount) == "function" then
			local amt = tonumber(item:getAmount())
			if amt and isFiniteNum(amt) then return amt end
		end
	end
	if type(data[currency]) == "number" and isFiniteNum(data[currency]) then
		return data[currency]
	end
	if currency == "clicks" then
		return getClicksVal()
	end
	return 0
end

local function getMaxAvailableEggs(eggId)
	local data = getLivePlayerDataForPets()
	local maxSlot = getEggSharedMaxSlot(data, eggId)

	if type(data) == "table" and type(eggId) == "string" and eggId ~= "" then
		local okUtil, eggUtils = pcall(function() return require(ReplicatedStorage.Shared.Util.EggUtils) end)
		if okUtil and type(eggUtils) == "table" and type(eggUtils.getMaxAffordable) == "function" then
			local okAff, aff = pcall(eggUtils.getMaxAffordable, LocalPlayer, data, eggId, nil)
			if okAff and type(aff) == "number" and isFiniteNum(aff) and aff >= 1 then
				return math.clamp(math.floor(aff), 1, maxSlot)
			end
		end

		local cost, currency = getEggCostAndCurrency(data, eggId)
		if cost > 0 then
			local bal = getPlayerCurrencyAmount(data, currency)
			local affordable = math.floor(bal / cost)
			if affordable < 1 then
				return 0
			end
			return math.clamp(affordable, 1, maxSlot)
		end
	end

	return math.clamp(maxSlot, 1, 100)
end

local function resolveEggHatchMode(eggId)
	local mode = normalizeMode(App.State.EggHatchMode, App.Data.EggHatchModes, "Max")
	if mode == "1" then
		return 1, 1
	end
	return 2, getMaxAvailableEggs(eggId)
end

local function getSelectedEggEntry()
	local chosen = tostring(App.State.SelectedEgg or "")
	for _, entry in ipairs(App.Data.Eggs or {}) do
		if entry.label == chosen or entry.eggId == chosen then
			return entry
		end
	end
	return App.Data.Eggs and App.Data.Eggs[1]
end

do
	local function getHatchingCtrl()
		local ok, ctrl = pcall(function()
			local pkg = ReplicatedStorage:FindFirstChild("Packages")
			local knitMod = pkg and pkg:FindFirstChild("Knit")
			local Knit_m = App.cachedKnit or (knitMod and require(knitMod))
			return Knit_m and Knit_m.GetController("HatchingController")
		end)
		return (ok and type(ctrl) == "table") and ctrl or nil
	end

	function App.syncHatchAnimationHook(forceRestore)
		local ctrl = getHatchingCtrl()
		if not ctrl then return end
		if not App.origPlayEggAnimation and type(ctrl.playEggAnimation) == "function" then
			App.origPlayEggAnimation = ctrl.playEggAnimation
		end
		local wantHook = not forceRestore and App.State and App.State.Running and (
			App.State.HideHatchAnimation
			or (tostring(App.State.WebhookUrl or "") ~= "" and (App.State.WebhookPetsEnabled or App.State.WebhookExclusiveEggsEnabled))
		)
		if wantHook then
			if not App.hatchAnimHookFn then
				App.hatchAnimHookFn = function(self, ...)
					local firstArg = select(1, ...)
					if App.recordWebhookSource then
						local eggRef = nil
						if type(firstArg) == "string" and firstArg ~= "" then
							eggRef = firstArg
						elseif type(firstArg) == "table" then
							eggRef = firstArg.eggId or firstArg.eggName or firstArg.egg or firstArg.name
						end
						if (not eggRef or eggRef == "") and type(self) == "table" then
							eggRef = self._currentEgg or self.currentEgg or self._eggName or self.eggName or self._lastEgg
						end
						if type(eggRef) == "string" and eggRef ~= "" then
							local lbl = App.formatEggSourceName and App.formatEggSourceName(eggRef) or eggRef
							App.recordWebhookSource("egg", lbl, 4.0, eggRef)
						end
					end
					if not (App.State and App.State.Running and App.State.HideHatchAnimation) then
						if App.origPlayEggAnimation then
							return App.origPlayEggAnimation(self, ...)
						end
						return
					end
					self._isPlayingCutscene = false
					self._isHatching = false
					pcall(function()
						local pkg = ReplicatedStorage:FindFirstChild("Packages")
						local knitMod = pkg and pkg:FindFirstChild("Knit")
						local Knit_m = App.cachedKnit or (knitMod and require(knitMod))
						if not Knit_m then return end
						local uiCtrl = Knit_m.GetController("UIController")
						if uiCtrl and type(uiCtrl.hideHUD) == "function" then uiCtrl:hideHUD(false) end
						local dbgCtrl = Knit_m.GetController("DebugController")
						if dbgCtrl and type(dbgCtrl.setVisible) == "function" then dbgCtrl:setVisible(false) end
						local itemCtrl = Knit_m.GetController("ItemController")
						if itemCtrl and type(itemCtrl.setCanOverrideDisplay) == "function" then itemCtrl:setCanOverrideDisplay(true) end
						local lbCtrl = Knit_m.GetController("LeaderboardController")
						if lbCtrl and type(lbCtrl.toggleTopPlayer) == "function" then lbCtrl:toggleTopPlayer(true) end
					end)
				end
			end
			ctrl.playEggAnimation = App.hatchAnimHookFn
			if App.State.HideHatchAnimation then
				ctrl._isPlayingCutscene = false
				ctrl._isHatching = false
			end
		elseif App.origPlayEggAnimation then
			ctrl.playEggAnimation = App.origPlayEggAnimation
		end
	end
end

local function runAutoHatchTick()
	if not App.State.Running or not App.State.AutoHatch then return end
	if App.State.HideHatchAnimation and App.syncHatchAnimationHook then
		App.syncHatchAnimationHook()
	end
	local entry = getSelectedEggEntry()
	if not entry then return end
	local eggId = tostring(entry.eggId or entry.label)
	local openType, count = resolveEggHatchMode(eggId)
	if count <= 0 then return end
	App.fireOpenEgg(eggId, openType, {})
end

local function buildEggsPage()
	local pg = createPage("Eggs")
	pg.addGroupTitle("Auto Hatch")
	local eggLabels = {}
	for _, entry in ipairs(App.Data.Eggs or {}) do
		table.insert(eggLabels, entry.label)
	end

	makeModeDd(
		pg,
		"Select Eggs",
		eggLabels,
		function() return normalizeMode(App.State.SelectedEgg, eggLabels, eggLabels[1] or "Basic") end,
		function(v) App.State.SelectedEgg = normalizeMode(v, eggLabels, eggLabels[1] or "Basic") end
	)

	makeModeDd(
		pg,
		"Hatch Amount Mode",
		App.Data.EggHatchModes,
		function() return normalizeMode(App.State.EggHatchMode, App.Data.EggHatchModes, "Max") end,
		function(v) App.State.EggHatchMode = normalizeMode(v, App.Data.EggHatchModes, "Max") end
	)

	addSwitchRow(pg, {
		title = "Auto Hatch",
		key = "AutoHatch",
		onToggle = function(a)
			if a then
				App.Ticks.AutoHatch = 0
				task.spawn(function() pcall(runAutoHatchTick) end)
			end
		end,
	})
	addSwitchRow(pg, {
		title = "Hide Animation",
		key = "HideHatchAnimation",
		onToggle = function()
			if App.syncHatchAnimationHook then task.spawn(App.syncHatchAnimationHook) end
		end,
	})
end

local function buildMachinesPage()
	local pg = createPage("Machines/Minigames")
	pg.addGroupTitle("Circus Minigame")
	local cc = pg.addRowCard(48, "Circus")
	label(cc, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Circus", zindex = 5 })
	local cs = label(cc, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = "Ready", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
	App.fn.circusStatusUpdater = function(t) cs.Text = tostring(t or "Ready") end
	makeModeDd(pg, "Gamemode", App.Data.CircusModes, function() return App.State.CircusGamemode end, function(v) App.State.CircusGamemode = v end)
	addSwitchRow(pg, { title = "Auto Play", key = "AutoPlayCircus", onToggle = function(a)
		if a then App.cachedCircusCf = nil; App.circusTeleOnce = false; App.lastCircusRet = 0; App.Ticks.Circus = 0; task.spawn(tpCircusOnce); task.spawn(triggerCircus) else App.circusTeleOnce = false; setCircusStatus("Ready") end
	end })
	addSwitchRow(pg, { title = "Max AutoClick Luck", key = "MaxCircusAutoClickLuck" })

	pg.addGroupTitle("Frozen Treasure Minigame")
	local fc = pg.addRowCard(48, "Frozen Treasure")
	label(fc, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Frozen Treasure", zindex = 5 })
	local fs = label(fc, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = "Ready", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
	App.fn.frozenStatusUpdater = function(t) fs.Text = tostring(t or "Ready") end
	makeModeDd(pg, "Gamemode", App.Data.FrozenModes, function() return App.State.FrozenTreasureGamemode end, function(v) App.State.FrozenTreasureGamemode = v end)
	addSwitchRow(pg, { title = "Auto Play", key = "AutoPlayFrozenTreasure", onToggle = function(a)
		if a then App.Ticks.Frozen = 0; triggerFrozen(App.State.FrozenTreasureGamemode) else setFrozenStatus("Ready") end
	end })

	pg.addGroupTitle("Carnival Minigame")
	local cvc = pg.addRowCard(48, "Carnival")
	label(cvc, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Carnival", zindex = 5 })
	local cvs = label(cvc, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = App.carnivalStatus or "Ready", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
	App.fn.carnivalStatusUpdater = function(t) cvs.Text = tostring(t or "Ready") end
	makeModeDd(pg, "Claim Tier", App.Data.CarnivalClaimTiers, function() return App.State.CarnivalClaimTier end, function(v) App.State.CarnivalClaimTier = v end)
	addSwitchRow(pg, { title = "Auto Play", key = "AutoPlayCarnival", onToggle = function(a)
		if a then
			App.Ticks.Carnival = 0
			if App.executePlayCarnival then task.spawn(App.executePlayCarnival) end
		elseif App.setCarnivalStatus then
			App.setCarnivalStatus("Ready")
		end
	end })
end

local function makeSubSection(pg)
	local fr = Instance.new("Frame"); fr.LayoutOrder = pg.nextOrder(); fr.Size = UDim2.new(1, 0, 0, 0); fr.AutomaticSize = Enum.AutomaticSize.Y; fr.BackgroundTransparency = 1; fr.ZIndex = 4; fr.Parent = pg.frame
	local lay = Instance.new("UIListLayout"); lay.SortOrder = Enum.SortOrder.LayoutOrder; lay.Padding = UDim.new(0, 8); lay.Parent = fr
	return fr, attachSectionBuilders(fr, App.UI.entries["Auto Use"])
end

local function buildAutoUsePage()
	local pg = createPage("Auto Use")
	local swBar = Instance.new("Frame"); swBar.LayoutOrder = pg.nextOrder(); swBar.Size = UDim2.new(1, 0, 0, 36); swBar.BackgroundColor3 = App.Theme.ControlBg; swBar.BackgroundTransparency = 0.2; swBar.BorderSizePixel = 0; swBar.ZIndex = 4; swBar.Parent = pg.frame
	corner(swBar, 7); stroke(swBar, 0.5); table.insert(App.UI.boxes, swBar)

	local potionBtn = Instance.new("TextButton"); potionBtn.Size = UDim2.new(1 / 3, -5, 1, -6); potionBtn.Position = UDim2.new(0, 3, 0, 3); potionBtn.BorderSizePixel = 0; potionBtn.Text = "🧪 Potion"; potionBtn.Font = Enum.Font.GothamBold; potionBtn.TextSize = 12; potionBtn.AutoButtonColor = false; potionBtn.ZIndex = 5; potionBtn.Parent = swBar; corner(potionBtn, 6)
	local fruitsBtn = Instance.new("TextButton"); fruitsBtn.Size = UDim2.new(1 / 3, -4, 1, -6); fruitsBtn.Position = UDim2.new(1 / 3, 2, 0, 3); fruitsBtn.BorderSizePixel = 0; fruitsBtn.Text = "🍎 Fruits"; fruitsBtn.Font = Enum.Font.GothamBold; fruitsBtn.TextSize = 12; fruitsBtn.AutoButtonColor = false; potionBtn.ZIndex = 5; fruitsBtn.ZIndex = 5; fruitsBtn.Parent = swBar; corner(fruitsBtn, 6)
	local smoothieBtn = Instance.new("TextButton"); smoothieBtn.Size = UDim2.new(1 / 3, -5, 1, -6); smoothieBtn.Position = UDim2.new(2 / 3, 2, 0, 3); smoothieBtn.BorderSizePixel = 0; smoothieBtn.Text = "🥤 Smoothie"; smoothieBtn.Font = Enum.Font.GothamBold; smoothieBtn.TextSize = 12; smoothieBtn.AutoButtonColor = false; smoothieBtn.ZIndex = 5; smoothieBtn.Parent = swBar; corner(smoothieBtn, 6)

	local potionFrame, pSub = makeSubSection(pg)
	pSub.addGroupTitle("Potion")
	makeSelectAll(pSub, "Select All Potions", "SelectedPotions", App.Data.Potions, makeMultiSelect(pSub, { label = "Select Potions", stateMap = "SelectedPotions", options = App.Data.Potions, popHeight = 310 }))
	makeAmountInput(pSub, "Amount", function() return App.State.PotionsUseAmount end, function(v) App.State.PotionsUseAmount = normalizeAmount(v) end)
	addSwitchRow(pSub, { title = "Auto Potion", key = "AutoUsePotions", onToggle = function(a)
		if a then
			App.Ticks.UsePotions = 0
			task.spawn(function() ensureAutoPotionWorkers() end)
		end
	end })

	local fruitsFrame, fSub = makeSubSection(pg)
	fSub.addGroupTitle("Fruits")
	makeSelectAll(fSub, "Select All Fruits", "SelectedFruits", App.Data.Fruits, makeMultiSelect(fSub, { label = "Select Fruits", stateMap = "SelectedFruits", options = App.Data.Fruits, popHeight = 310 }))
	makeAmountInput(fSub, "Amount", function() return App.State.FruitsUseAmount end, function(v) App.State.FruitsUseAmount = normalizeAmount(v) end)
	addSwitchRow(fSub, { title = "Auto Fruits", key = "AutoUseFruits", onToggle = function(a)
		if a then
			App.Ticks.UseFruits = 0
			task.spawn(function() ensureAutoFruitWorkers() end)
		end
	end })

	local smoothieFrame, smSub = makeSubSection(pg)
	smSub.addGroupTitle("Smoothie")
	makeSelectAll(smSub, "Select All Smoothie", "SelectedSmoothie", App.Data.Smoothie, makeMultiSelect(smSub, { label = "Select Smoothie", stateMap = "SelectedSmoothie", options = App.Data.Smoothie, popHeight = 280 }))
	makeAmountInput(smSub, "Amount", function() return App.State.SmoothieUseAmount end, function(v) App.State.SmoothieUseAmount = normalizeAmount(v) end)
	addSwitchRow(smSub, { title = "Auto Smoothie", key = "AutoUseSmoothie", onToggle = function(a) if a then App.Ticks.UseSmoothie = 0 end end })

	local _, sSub = makeSubSection(pg)
	sSub.addDividerRow(); sSub.addGroupTitle("Stars")
	makeSelectAll(sSub, "Select All Stars", "SelectedStars", App.Data.Stars, makeMultiSelect(sSub, { label = "Select Stars", stateMap = "SelectedStars", options = App.Data.Stars, popHeight = 300 }))
	makeAmountInput(sSub, "Amount", function() return App.State.StarsUseAmount end, function(v) App.State.StarsUseAmount = normalizeAmount(v) end)
	addSwitchRow(sSub, { title = "Auto Stars", key = "AutoUseStars", onToggle = function(a) if a then App.Ticks.UseStars = 0 end end })

	local _, bSub = makeSubSection(pg)
	bSub.addDividerRow(); bSub.addGroupTitle("Auto Open Box")
	makeSelectAll(bSub, "Select All Boxes", "SelectedBoxes", App.Data.Boxes, makeMultiSelect(bSub, { label = "Select Boxes", stateMap = "SelectedBoxes", options = App.Data.Boxes, popHeight = 300 }))
	makeAmountInput(bSub, "Amount", function() return App.State.BoxesUseAmount end, function(v) App.State.BoxesUseAmount = normalizeAmount(v) end)
	makeAction(bSub, "Open Boxes", nil, function() openSelectedBoxesOnce(normalizeAmount(App.State.BoxesUseAmount)) end)
	addSwitchRow(bSub, { title = "Auto Open Box", key = "AutoOpenBoxes", onToggle = function(a) if a then ensureAutoBoxWorkers() end end })

	local function syncSubSection()
		local sec = App.State.AutoUseSection
		if sec ~= "Fruits" and sec ~= "Smoothie" then sec = "Potion" end
		App.State.AutoUseSection = sec
		potionFrame.Visible = (sec == "Potion")
		fruitsFrame.Visible = (sec == "Fruits")
		smoothieFrame.Visible = (sec == "Smoothie")
		potionBtn.BackgroundColor3 = (sec == "Potion") and App.Theme.ActiveTabBg or App.Theme.CardBg
		potionBtn.TextColor3 = (sec == "Potion") and App.Theme.TextPrimary or App.Theme.TextSecondary
		fruitsBtn.BackgroundColor3 = (sec == "Fruits") and App.Theme.ActiveTabBg or App.Theme.CardBg
		fruitsBtn.TextColor3 = (sec == "Fruits") and App.Theme.TextPrimary or App.Theme.TextSecondary
		smoothieBtn.BackgroundColor3 = (sec == "Smoothie") and App.Theme.ActiveTabBg or App.Theme.CardBg
		smoothieBtn.TextColor3 = (sec == "Smoothie") and App.Theme.TextPrimary or App.Theme.TextSecondary
	end

	potionBtn.MouseButton1Click:Connect(function() App.State.AutoUseSection = "Potion"; syncSubSection() end)
	fruitsBtn.MouseButton1Click:Connect(function() App.State.AutoUseSection = "Fruits"; syncSubSection() end)
	smoothieBtn.MouseButton1Click:Connect(function() App.State.AutoUseSection = "Smoothie"; syncSubSection() end)
	table.insert(App.UI.refreshers, syncSubSection)
	syncSubSection()
end

local function buildClaimPage()
	local pg = createPage("Auto Claim/Collect")
	pg.addGroupTitle("Auto Claim Rewards")
	addSwitchRow(pg, { title = "Auto Claim Achievements", key = "AutoClaimAchievements", onToggle = function(a) if a then App.Ticks.Achievement = 0 end end })
	addSwitchRow(pg, { title = "Auto Claim Prestige", key = "AutoClaimPrestige", onToggle = function(a) if a then App.Ticks.Prestige = 0 end end })
	addSwitchRow(pg, { title = "Auto Claim Playtime Rewards", key = "AutoClaimPlaytimeRewards", onToggle = function(a) if a then App.Ticks.Playtime = 0 end end })
	addSwitchRow(pg, { title = "Auto Claim Daily Reward", key = "AutoClaimDailyReward", onToggle = function(a) if a then App.Ticks.DailyReward = 0 end end })
	addSwitchRow(pg, { title = "Auto Collect Chest", key = "AutoCollectChests", onToggle = function(a) if a then App.Ticks.CollectChests = 0; if App.executeAutoCollectChests then task.spawn(App.executeAutoCollectChests) end end end })
	addSwitchRow(pg, { title = "Auto Collect Mini Chest", key = "AutoCollectMiniChests", onToggle = function(a) if a then App.Ticks.CollectMiniChests = 0; if App.executeAutoCollectMiniChests then task.spawn(App.executeAutoCollectMiniChests) end end end })
	addSwitchRow(pg, { title = "Auto Claim Item Supply Box", key = "AutoClaimItemSupplyBox", onToggle = function(a) if a then App.Ticks.ItemSupplyBox = 0; if App.hookSupplyDropEvents then App.hookSupplyDropEvents() end end end })
	pg.addGroupTitle("Ancient Rewards")
	addSwitchRow(pg, { title = "Auto Claim Ancient Rewards", key = "AutoClaimAncientRewards", onToggle = function(a) if a then App.Ticks.AncientRewards = 0 end end })
end

local function buildMiscPage()
	local pg = createPage("Misc")
	pg.addGroupTitle("Items")
	addSwitchRow(pg, { title = "Auto Collect Items", key = "AutoCollectItems", onToggle = function(a)
		if a then
			App.Ticks.CollectItems = 0
			if App.executeAutoCollectItems then task.spawn(function() pcall(App.executeAutoCollectItems) end) end
		end
	end })

	pg.addGroupTitle("Aura")
	local dc = pg.addRowCard(48, "Selected Dice")
	label(dc, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Selected Dice:", zindex = 5 })
	local ds = label(dc, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = "No dice selected", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
	local rSel, dSel = {}, {}
	local function updDice()
		local comb = {}
		for _, v in ipairs(rSel) do table.insert(comb, v) end
		for _, v in ipairs(dSel) do table.insert(comb, v) end
		ds.Text = (#comb == 0 and "No dice selected") or (#comb == 1 and comb[1]) or table.concat(comb, ", ")
	end
	makeMultiSelect(pg, { label = "Select Aura Dice", stateMap = "SelectedAuraDice", options = App.Data.AuraDice, popHeight = 330, onRefresh = function(c) rSel = c; updDice() end })
	makeMultiSelect(pg, { label = "Discontinued Aura Dices", stateMap = "SelectedDiscontinuedAuraDice", options = App.Data.DiscontinuedDice, popHeight = 270, onRefresh = function(c) dSel = c; updDice() end })
	addSwitchRow(pg, { title = "Auto Roll", key = "AutoRollAura", onToggle = function(a) if a then App.Ticks.AuraRoll = 0 end end })

	pg.addGroupTitle("Aura Enchanting")
	local mEnStCard = pg.addRowCard(48, "Enchant Status")
	label(mEnStCard, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Enchant Status", zindex = 5 })
	local mEnStLbl = label(mEnStCard, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = App.miscAuraEnchantStatus or "Idle.", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
	App.fn.miscAuraEnchantStatusUpdater = function(t) mEnStLbl.Text = tostring(t or "Idle.") end

	local mEnCard = pg.addRowCard(42, "Select Aura To Enchant")
	label(mEnCard, { size = UDim2.new(0.45, 0, 1, 0), text = "Select Aura", zindex = 5 })
	local mEnBtn, mEnTxt = makeDdBtn(mEnCard, 210, "Select aura...")
	local function refreshMiscEnchantDdText()
		local t = tostring(App.State.SelectedMiscAuraEnchantTarget or "")
		mEnTxt.Text = (t ~= "" and t) or "Select aura..."
	end
	refreshMiscEnchantDdText()
	table.insert(App.UI.refreshers, refreshMiscEnchantDdText)
	trackConn(mEnBtn.MouseButton1Click:Connect(function()
		if not App.State.Running then return end
		openDd(mEnBtn, 260, 250, function(ls)
			local items = {}
			local ord = 0
			local curGuid = tostring(App.State.SelectedMiscAuraEnchantGuid or "")
			local invAuras = App.getEnchantableInventoryAuras and App.getEnchantableInventoryAuras() or {}
			for _, a in ipairs(invAuras) do
				ord += 1
				local sel = (curGuid ~= "" and curGuid == a.guid)
				items[ord] = {
					row = popupRow(ls, ord, a.label, sel, false, function()
						App.State.SelectedMiscAuraEnchantTarget = a.label
						App.State.SelectedMiscAuraEnchantGuid = a.guid
						App.miscAuraEnchantNextAt = 0
						refreshMiscEnchantDdText()
						closeDd()
						scheduleAutoSave()
					end),
					label = string.lower(a.label),
				}
			end
			return items
		end)
	end))

	local mEnchantOpts = (App.getAuraEnchantOptions and App.getAuraEnchantOptions()) or {}
	makeMultiSelect(pg, { label = "Target Enchants", stateMap = "SelectedMiscAuraEnchants", options = mEnchantOpts, popHeight = 270 })

	addSwitchRow(pg, { title = "Auto Aura Enchant", sub = "Rerolls selected aura until target enchant hits", key = "AutoMiscAuraEnchant", onToggle = function(a)
		if a then
			App.miscAuraEnchantNextAt = 0
			App.Ticks.MiscAuraEnchant = 0
		end
	end })

	pg.addGroupTitle("Garden")
	local gCard = pg.addRowCard(48, "Garden Status")
	label(gCard, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Garden Status", zindex = 5 })
	local gLbl = label(gCard, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = App.gardenStatus or "Idle.", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
	App.fn.gardenStatusUpdater = function(t) gLbl.Text = tostring(t or "Idle.") end
	makeSelectAll(pg, "Select All Seeds", "SelectedGardenSeeds", App.Data.GardenSeeds, makeMultiSelect(pg, { label = "Select Seeds", stateMap = "SelectedGardenSeeds", options = App.Data.GardenSeeds, popHeight = 250 }))
	makeModeDd(pg, "Seed Priority", App.Data.GardenSeedOrderModes, function() return App.State.GardenSeedOrder end, function(v) App.State.GardenSeedOrder = v end)
	addSwitchRow(pg, { title = "Auto Plant", sub = "Plants selected seeds into empty garden plots", key = "AutoGardenPlant", onToggle = function(a)
		if a then
			App.Ticks.GardenPlant = 0
			if App.executeAutoGardenPlant then task.spawn(App.executeAutoGardenPlant) end
		else
			App.gardenStatus = "Idle."
			if App.fn.gardenStatusUpdater then App.fn.gardenStatusUpdater("Idle.") end
		end
	end })
	addSwitchRow(pg, { title = "Auto Collect", sub = "Collects grown plants from garden plots", key = "AutoGardenCollect", onToggle = function(a)
		if a then
			App.Ticks.GardenCollect = 0
			if App.executeAutoGardenCollect then task.spawn(App.executeAutoGardenCollect) end
		end
	end })

	pg.addGroupTitle("Ancient Gamepasses")
	makeSelectAll(pg, "Select All Gamepasses", "SelectedAncientGamepasses", App.Data.AncientGamepasses, makeMultiSelect(pg, { label = "Select Ancient Gamepasses", stateMap = "SelectedAncientGamepasses", options = App.Data.AncientGamepasses, popHeight = 260 }))
	addSwitchRow(pg, { title = "Auto Buy", key = "AutoBuyAncientGamepasses" })

	pg.addGroupTitle("Ancient Wheel")
	makeModeDd(pg, "Spin Mode", App.Data.AncientWheelModes, function() return App.State.AncientWheelMode end, function(v) App.State.AncientWheelMode = v end)
	addSwitchRow(pg, { title = "Auto Spin Ancient Wheel", key = "AutoSpinAncientWheel", onToggle = function(a) if a then App.Ticks.AncientWheel = 0 end end })

	pg.addGroupTitle("Tap Skins")
	local tsCard = pg.addRowCard(48, "Tap Skins Status")
	label(tsCard, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Tap Skins Status", zindex = 5 })
	local tsLbl = label(tsCard, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = App.tapSkinStatus or "Ready", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
	App.fn.tapSkinStatusUpdater = function(t) tsLbl.Text = tostring(t or "Ready") end
	addSwitchRow(pg, { title = "Auto Open Orb", key = "AutoOpenTapOrb", onToggle = function(a)
		if a then
			App.Ticks.OpenTapOrb = 0
			if App.executeAutoOpenTapOrb then task.spawn(App.executeAutoOpenTapOrb) end
		elseif not App.State.AutoTapForge and App.setTapSkinStatus then
			App.setTapSkinStatus("Ready")
		end
	end })
	makeModeDd(pg, "Select Orb", App.Data.TapOrbLabels, function() return App.State.SelectedTapOrb end, function(v) App.State.SelectedTapOrb = v end)
	makeModeDd(pg, "Open Amount", App.Data.TapOrbOpenAmounts, function() return App.State.TapOrbOpenAmount end, function(v) App.State.TapOrbOpenAmount = v end)
	pg.addDividerRow()
	addSwitchRow(pg, { title = "Auto Tap Forge", key = "AutoTapForge", onToggle = function(a)
		if a then
			App.Ticks.TapForge = 0
			if App.executeAutoTapForge then task.spawn(App.executeAutoTapForge) end
		elseif not App.State.AutoOpenTapOrb and App.setTapSkinStatus then
			App.setTapSkinStatus("Ready")
		end
	end })
	makeSelectAll(pg, "Select All Skins", "SelectedTapForgeSkins", App.Data.TapSkins, makeMultiSelect(pg, { label = "Select Skins to Craft", stateMap = "SelectedTapForgeSkins", options = App.Data.TapSkins, popHeight = 280 }))

	pg.addGroupTitle("Tutorial")
	local tc = pg.addRowCard(48, "Tutorial Status")
	label(tc, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Tutorial Status", zindex = 5 })
	local ts = label(tc, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = "Idle (runs once on toggle).", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
	App.fn.tutorialStatusUpdater = function(t) ts.Text = tostring(t or "Idle (runs once on toggle).") end
	makeAction(pg, "Complete Tutorial", nil, function() runCompleteTutorialOnce("Button") end)
	addSwitchRow(pg, { title = "Auto Complete Tutorial", key = "AutoCompleteTutorial", onToggle = function(a)
		App.tutorialAutoConsumed = false; App.tutorialAutoRetries = 0; App.tutorialRetryAt = 0
		if a then tryAutoCompleteTutorialOnce() elseif not App.Busy.CompleteTutorial then setTutorialStatus("Idle (runs once on toggle).") end
	end })
end

local function buildTransparency(pg)
	local tc = pg.addRowCard(48, "Script Transparency")
	label(tc, { size = UDim2.new(0.45, 0, 1, 0), pos = UDim2.new(0, 14, 0, 0), text = "Script Transparency", zindex = 5 })
	local vl = label(tc, { size = UDim2.new(0, 38, 1, 0), pos = UDim2.new(1, -234, 0, 0), text = tostring(App.State.TransparencyPercent), textSize = 12.5, align = Enum.TextXAlignment.Right, zindex = 6 })
	local tr = Instance.new("TextButton"); tr.Size = UDim2.new(0, 176, 0, 12); tr.Position = UDim2.new(1, -188, 0.5, -6); tr.BackgroundColor3 = App.Theme.ControlBg; tr.BorderSizePixel = 0; tr.Text = ""; tr.AutoButtonColor = false; tr.ZIndex = 5; tr.Parent = tc; corner(tr, 99); stroke(tr, 0.4, 1); table.insert(App.UI.boxes, tr)
	local fl = Instance.new("Frame"); fl.Size = UDim2.new(0, 0, 1, 0); fl.BackgroundColor3 = App.Theme.AccentBlue; fl.BorderSizePixel = 0; fl.ZIndex = 6; fl.Parent = tr; corner(fl, 99); table.insert(App.UI.inds, fl)
	local kn = Instance.new("Frame"); kn.Size = UDim2.new(0, 16, 0, 16); kn.Position = UDim2.new(0, 0, 0.5, -8); kn.BackgroundColor3 = Color3.new(1, 1, 1); kn.BorderSizePixel = 0; kn.ZIndex = 7; kn.Parent = tr; corner(kn, 99)
	local ks = stroke(kn, 0, 1.6); ks.Color = App.Theme.AccentBlue
	local dragS = false
	local function sync(inst)
		local pct = math.clamp(math.floor((tonumber(App.State.TransparencyPercent) or DEFAULT_TRANSPARENCY) + 0.5), 1, 100); App.State.TransparencyPercent = pct
		local tw = math.max(18, tr.AbsoluteSize.X); local trav = math.max(1, tw - 16)
		local kx = math.floor(((pct - 1) / 99) * trav + 0.5); local fw = math.clamp(kx + 8, 4, tw)
		vl.Text = tostring(pct); ks.Color = App.Theme.AccentBlue
		if inst or dragS then fl.Size = UDim2.new(0, fw, 1, 0); kn.Position = UDim2.new(0, kx, 0.5, -8)
		else tween(fl, { Size = UDim2.new(0, fw, 1, 0) }, 0.16); tween(kn, { Position = UDim2.new(0, kx, 0.5, -8) }, 0.16) end
	end
	local function setFromX(x)
		local trav = math.max(1, math.max(18, tr.AbsoluteSize.X) - 16)
		App.State.TransparencyPercent = math.clamp(math.floor(1 + (math.clamp(x - (tr.AbsolutePosition.X + 8), 0, trav) / trav) * 99 + 0.5), 1, 100)
		sync(true); applyTheme()
	end
	trackConn(tr:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() sync(true) end))
	trackConn(tr.InputBegan:Connect(function(i) if App.State.Running and isTouchOrMouse1(i) then dragS = true; setFromX(i.Position.X) end end))
	trackConn(UserInputService.InputChanged:Connect(function(i) if App.State.Running and dragS and isMoveInput(i) then setFromX(i.Position.X) end end))
	trackConn(UserInputService.InputEnded:Connect(function(i) if App.State.Running and isTouchOrMouse1(i) then dragS = false; scheduleAutoSave() end end))
	table.insert(App.UI.refreshers, function() sync(true) end)
end

local function buildSettingsPage()
	local pg = createPage("Settings")
	pg.addGroupTitle("⚙ Appearance"); buildTransparency(pg)
	makeModeDd(pg, "Theme", App.Data.ThemeNames, function() return App.State.ThemeName end, function(v) App.State.ThemeName = v; applyTheme() end)
	pg.addGroupTitle("⚙ Configuration")
	local nc = pg.addRowCard(42, "Config Name")
	label(nc, { size = UDim2.new(0.45, 0, 1, 0), text = "Config Name", zindex = 5 })
	local bx = Instance.new("Frame"); bx.Size = UDim2.new(0, 210, 0, 28); bx.Position = UDim2.new(1, -222, 0.5, -14); bx.BackgroundColor3 = App.Theme.ControlBg; bx.BackgroundTransparency = 0.15; bx.BorderSizePixel = 0; bx.ZIndex = 5; bx.Parent = nc; corner(bx, 6); stroke(bx, 0.55); table.insert(App.UI.boxes, bx)
	local ci = Instance.new("TextBox"); ci.Size = UDim2.new(1, -16, 1, 0); ci.Position = UDim2.new(0, 8, 0, 0); ci.BackgroundTransparency = 1; ci.PlaceholderText = "Enter config name..."; ci.PlaceholderColor3 = App.Theme.TextMuted; ci.Text = App.State.ConfigName; ci.TextColor3 = App.Theme.TextPrimary; ci.Font = Enum.Font.GothamBold; ci.TextSize = 12; ci.TextXAlignment = Enum.TextXAlignment.Left; ci.ClearTextOnFocus = false; ci.ZIndex = 6; ci.Parent = bx
	trackConn(ci:GetPropertyChangedSignal("Text"):Connect(function() App.State.ConfigName = ci.Text end))

	local lc = pg.addRowCard(42, "Config List")
	label(lc, { size = UDim2.new(0.45, 0, 1, 0), text = "Config List", zindex = 5 })
	local b, lt = makeDdBtn(lc, 176, App.State.SelectedConfig)
	trackConn(b.MouseButton1Click:Connect(function()
		if not App.State.Running then return end; scanConfigs()
		openDd(b, 210, 200, function(ls)
			local ns = cfgNames(); if #ns == 0 then ns = { "--" } end
			local items = {}
			for i, n in ipairs(ns) do
				items[i] = { row = popupRow(ls, i, n, n == App.State.SelectedConfig, false, function() App.State.SelectedConfig = n; if n ~= "--" then App.State.ConfigName = n; ci.Text = n end; lt.Text = App.State.SelectedConfig; closeDd() end), label = string.lower(n) }
			end
			return items
		end)
	end))

	makeAction(pg, "Refresh List", nil, function() scanConfigs(); if App.fn.refreshConfigUI then App.fn.refreshConfigUI() end end)
	makeAction(pg, "Load Config", nil, function()
		local raw = App.State.SelectedConfig ~= "--" and App.State.SelectedConfig or App.State.ConfigName
		local cl = cleanCfgName(raw)
		local d = App.savedConfigs[cl] or App.savedConfigs[raw] or readCfg(cl)
		if d then App.savedConfigs[cl] = d; App.State.SelectedConfig = cl; App.State.ConfigName = cl; ci.Text = cl; applyCfg(d) end
	end)
	pg.addDividerRow()
	makeAction(pg, "Create Config", nil, function() saveCfg(App.State.ConfigName) end)
	makeAction(pg, "Overwrite Config", nil, function() saveCfg(App.State.SelectedConfig ~= "--" and App.State.SelectedConfig or App.State.ConfigName) end)
	makeAction(pg, "Delete Config", nil, function() delCfg(cleanCfgName(App.State.SelectedConfig ~= "--" and App.State.SelectedConfig or App.State.ConfigName)) end)
	pg.addDividerRow()
	addSwitchRow(pg, { title = "Auto-Save Config", sub = "Automatically saves changes", key = "AutoSaveConfig", onToggle = function(a) if a then scheduleAutoSave() else App.autoSaveToken = App.autoSaveToken + 1 end end })
	local alSub = makeAction(pg, "Set As Autoload", "Current autoload config: none", function()
		local cl = cleanCfgName(App.State.SelectedConfig ~= "--" and App.State.SelectedConfig or App.State.ConfigName)
		if cl ~= "" then if not App.savedConfigs[cl] then saveCfg(cl) end; App.State.AutoloadConfig = cl; saveAutoload(cl); if App.fn.refreshConfigUI then App.fn.refreshConfigUI() end end
	end)
	makeAction(pg, "Reset Autoload Config", "Removes the autoload config", function() App.State.AutoloadConfig = "none"; saveAutoload("none"); if App.fn.refreshConfigUI then App.fn.refreshConfigUI() end end)
	pg.addDividerRow()
	makeAction(pg, "Reset Key", "Clears saved key & closes hub", function()
		local kf = CONFIG_FOLDER .. "/_key.txt"
		local af = CONFIG_FOLDER .. "/_key_auto.txt"
		local rf = CONFIG_FOLDER .. "/_key_reset.flag"
		pcall(function()
			if type(writefile) == "function" then
				ensureHubFolder()
				pcall(writefile, kf, "")
				pcall(writefile, af, "")
				pcall(writefile, rf, "1")
			end
			if type(delfile) == "function" then
				if type(isfile) ~= "function" or isfile(kf) then pcall(delfile, kf) end
				if type(isfile) ~= "function" or isfile(af) then pcall(delfile, af) end
			end
		end)
		if getgenv then
			local g = getgenv()
			g.ZyroHubAuth = nil
			g.script_key = nil
			g.ZyroHubKeyAttempts = nil
			g.ZyroHubSkipAutoKey = true
			g.ZyroHubUseEnvKey = nil
			g.PANDA_PREMIUM = nil
			g.isPremium = nil
			g.PANDA_AUTH = nil
			g.key_info = nil
			g.keyData = nil
		end
		_G.ZyroHubAuth = nil
		_G.script_key = nil
		_G.ZyroHubSkipAutoKey = true
		_G.ZyroHubUseEnvKey = nil
		_G.PANDA_PREMIUM = nil
		_G.isPremium = nil
		_G.PANDA_AUTH = nil
		script_key = nil
		unloadHub()
	end)
	App.fn.refreshConfigUI = function() ci.Text = App.State.ConfigName; lt.Text = App.State.SelectedConfig; if alSub then alSub.Text = "Current autoload config: " .. tostring(App.State.AutoloadConfig or "none") end end
	table.insert(App.UI.refreshers, App.fn.refreshConfigUI)
end

local function buildStubPage(t)
	local pg = createPage(t.name)
	pg.addGroupTitle(t.name)
	label(pg.addRowCard(42, t.name .. " module ready."), { text = t.name .. " module ready.", color = App.Theme.TextSecondary, zindex = 5 })
end

local function buildChristmasPage()
	local pg = createPage("Christmas")
	pg.addGroupTitle("Winter Rewards")
	addSwitchRow(pg, {
		title = "Auto Winter Rewards",
		key = "AutoWinterRewards",
		onToggle = function(a)
			if a then App.Ticks.WinterRewards = 0 end
		end,
	})

	pg.addGroupTitle("Christmas Upgrades")
	makeSelectAll(
		pg,
		"Select All Upgrades",
		"SelectedChristmasUpgrades",
		App.Data.ChristmasUpgrades,
		makeMultiSelect(pg, {
			label = "Select Upgrades",
			stateMap = "SelectedChristmasUpgrades",
			options = App.Data.ChristmasUpgrades,
			popHeight = 230,
		})
	)
	addSwitchRow(pg, {
		title = "Auto Christmas Upgrade",
		key = "AutoChristmasUpgrade",
		onToggle = function(a)
			if a then App.Ticks.ChristmasUpgrade = 0 end
		end,
	})

	pg.addGroupTitle("Christmas Progression")
	local _, prestigeSubLbl = addSwitchRow(pg, {
		title = "Auto Christmas Prestige",
		sub = "Prestige: 0",
		key = "AutoChristmasPrestige",
		onToggle = function(a)
			if a then App.Ticks.ChristmasPrestige = 0 end
		end,
	})
	local _, treeSubLbl = addSwitchRow(pg, {
		title = "Auto Christmas Tree",
		sub = "Tier: 0",
		key = "AutoChristmasTree",
		onToggle = function(a)
			if a then App.Ticks.ChristmasTree = 0 end
		end,
	})
	makeModeDd(
		pg,
		"Target Class",
		App.Data.ChristmasClassLabels,
		function() return App.State.ChristmasClassTarget end,
		function(v) App.State.ChristmasClassTarget = v end
	)
	addSwitchRow(pg, {
		title = "Auto Christmas Classes",
		key = "AutoChristmasClasses",
		onToggle = function(a)
			if a then App.Ticks.ChristmasClasses = 0 end
		end,
	})

	pg.addGroupTitle("Christmas Activities")
	addSwitchRow(pg, {
		title = "Auto Delivery Gift",
		key = "AutoDeliveryGift",
		onToggle = function(a)
			if a then App.Ticks.DeliveryGift = 0 end
		end,
	})

	pg.addGroupTitle("Snowman")
	makeModeDd(
		pg,
		"Snowman Mode",
		App.Data.SnowmanFarmModes,
		function() return App.State.SnowmanFarmMode end,
		function(v)
			App.State.SnowmanFarmMode = v
			if App.restoreSnowmanWalkSpeed then App.restoreSnowmanWalkSpeed() end
		end
	)
	addSwitchRow(pg, {
		title = "Auto Snowman",
		key = "AutoSnowman",
		onToggle = function(a)
			if a then
				App.Ticks.Snowman = 0
			else
				if App.restoreSnowmanWalkSpeed then App.restoreSnowmanWalkSpeed() end
			end
		end,
	})
	makeSelectAll(
		pg,
		"Select All Snowman Upgrades",
		"SelectedSnowmanUpgrades",
		App.Data.SnowmanUpgrades,
		makeMultiSelect(pg, {
			label = "Select Snowman Upgrades",
			stateMap = "SelectedSnowmanUpgrades",
			options = App.Data.SnowmanUpgrades,
			popHeight = 230,
		})
	)
	addSwitchRow(pg, {
		title = "Auto Snowman Upgrades",
		key = "AutoSnowmanUpgrades",
		onToggle = function(a)
			if a then App.Ticks.SnowmanUpgrades = 0 end
		end,
	})
	pg.addDividerRow()
	addSwitchRow(pg, {
		title = "Auto Backpack Upgrader",
		key = "AutoChristmasBackpackUpgrader",
		onToggle = function(a)
			if a then App.Ticks.ChristmasBackpackUpgrader = 0 end
		end,
	})
	makeSelectAll(
		pg,
		"Select All Winter Shop",
		"SelectedWinterShopItems",
		App.Data.WinterShopItems,
		makeMultiSelect(pg, {
			label = "Select Winter Shop",
			stateMap = "SelectedWinterShopItems",
			options = App.Data.WinterShopItems,
			popHeight = 250,
		})
	)
	addSwitchRow(pg, {
		title = "Auto Winter Shop",
		key = "AutoWinterShop",
		onToggle = function(a)
			if a then App.Ticks.WinterShop = 0 end
		end,
	})

	pg.addGroupTitle("Snowball Machine")
	makeModeDd(
		pg,
		"Select Snowball",
		App.Data.SnowballCraftModes,
		function() return App.State.SnowballCraftMode end,
		function(v) App.State.SnowballCraftMode = v end
	)
	addSwitchRow(pg, {
		title = "Auto Snowball Machine",
		key = "AutoSnowballMachine",
		onToggle = function(a)
			if a then App.Ticks.SnowballMachine = 0 end
		end,
	})

	pg.addGroupTitle("Santa Pass")
	local _, santaPassSubLbl = addSwitchRow(pg, {
		title = "Auto Complete Santa Pass",
		sub = "Stage: 0",
		key = "AutoCompleteSantaPass",
		onToggle = function(a)
			if a then App.Ticks.CompleteSantaPass = 0 end
		end,
	})
	addSwitchRow(pg, {
		title = "Auto Claim Santa Pass",
		key = "AutoClaimSantaPass",
		onToggle = function(a)
			if a then App.Ticks.ClaimSantaPass = 0 end
		end,
	})

	pg.addGroupTitle("Elf Tutel")
	do
		local questRowCard = pg.addRowCard(42, "Select Elf Tutel Tasks")
		label(questRowCard, { size = UDim2.new(0.5, 0, 1, 0), text = "Select Tasks", zindex = 5 })
		local qBtn, qTxt = makeDdBtn(questRowCard, 188, "--")
		local function refreshElfTutelDdText()
			local m = type(App.State.SelectedElfTutelQuests) == "table" and App.State.SelectedElfTutelQuests or {}
			local cnt = 0
			for _, v in pairs(m) do
				if v == true then cnt = cnt + 1 end
			end
			qTxt.Text = (cnt == 0 and "--") or (tostring(cnt) .. " Task" .. (cnt == 1 and "" or "s"))
		end
		refreshElfTutelDdText()
		table.insert(App.UI.refreshers, refreshElfTutelDdText)

		local expanded = { easy = true, medium = false, hard = false, impossible = false }
		trackConn(qBtn.MouseButton1Click:Connect(function()
			if not App.State.Running then return end
			local catalog = App.getElfTutelCatalog and App.getElfTutelCatalog() or {}
			local data = App.getLiveGameData and App.getLiveGameData() or nil
			local progressTbl = (type(data) == "table" and type(data.elfTutelQuests) == "table") and data.elfTutelQuests or {}

			openDd(qBtn, 324, 348, function(ls)
				local items = {}
				local ord = 0
				local sectionRefs = {}

				for _, diff in ipairs(App.Data.ElfTutelDifficulties or {}) do
					local qList = catalog[diff.key] or {}
					ord += 1
					local hdrBtn = Instance.new("TextButton")
					hdrBtn.LayoutOrder = ord
					hdrBtn.Size = UDim2.new(1, -6, 0, 32)
					hdrBtn.BackgroundColor3 = App.Theme.ControlBg
					hdrBtn.BackgroundTransparency = 0.08
					hdrBtn.BorderSizePixel = 0
					hdrBtn.Text = ""
					hdrBtn.AutoButtonColor = false
					hdrBtn.ZIndex = 53
					hdrBtn.Parent = ls
					corner(hdrBtn, 6)
					local hs = stroke(hdrBtn, 0.35, 1.1)
					hs.Color = diff.color

					local accBar = Instance.new("Frame")
					accBar.Size = UDim2.new(0, 4, 1, -8)
					accBar.Position = UDim2.new(0, 4, 0, 4)
					accBar.BackgroundColor3 = diff.color
					accBar.BorderSizePixel = 0
					accBar.ZIndex = 54
					accBar.Parent = hdrBtn
					corner(accBar, 99)

					local chev = label(hdrBtn, {
						size = UDim2.new(0, 16, 1, 0),
						pos = UDim2.new(0, 12, 0, 0),
						text = expanded[diff.key] and "v" or ">",
						color = diff.color,
						textSize = 12,
						zindex = 54,
					})
					local titleLbl = label(hdrBtn, {
						size = UDim2.new(1, -108, 1, 0),
						pos = UDim2.new(0, 28, 0, 0),
						text = diff.label,
						color = App.Theme.TextPrimary,
						textSize = 12,
						zindex = 54,
					})
					local toggleAllBtn = Instance.new("TextButton")
					toggleAllBtn.Size = UDim2.new(0, 68, 0, 20)
					toggleAllBtn.Position = UDim2.new(1, -74, 0.5, -10)
					toggleAllBtn.BackgroundColor3 = App.Theme.CardBg
					toggleAllBtn.BorderSizePixel = 0
					toggleAllBtn.Text = "All"
					toggleAllBtn.TextColor3 = diff.color
					toggleAllBtn.Font = Enum.Font.GothamBold
					toggleAllBtn.TextSize = 10
					toggleAllBtn.AutoButtonColor = false
					toggleAllBtn.ZIndex = 55
					toggleAllBtn.Parent = hdrBtn
					corner(toggleAllBtn, 5)
					stroke(toggleAllBtn, 0.4, 1)

					local secRows = {}
					sectionRefs[diff.key] = secRows
					local diffProg = type(progressTbl[diff.key]) == "table" and progressTbl[diff.key] or {}

					local function updateHeaderSummary()
						local selCnt, doneCnt, unfinishedCnt = 0, 0, 0
						for _, rowInfo in ipairs(secRows) do
							if rowInfo.done then
								doneCnt += 1
							else
								unfinishedCnt += 1
								if App.State.SelectedElfTutelQuests[rowInfo.mapKey] then selCnt += 1 end
							end
						end
						titleLbl.Text = diff.label .. "  (" .. tostring(selCnt) .. "/" .. tostring(unfinishedCnt) .. "  • " .. tostring(doneCnt) .. " ✓)"
						toggleAllBtn.Text = (unfinishedCnt == 0 and "Done") or ((selCnt >= unfinishedCnt) and "Clear" or "All")
					end

					for _, qEntry in ipairs(qList) do
						ord += 1
						local mapKey = diff.key .. ":" .. tostring(qEntry.idx)
						local curVal = tonumber(diffProg[qEntry.idx]) or 0
						local isDone = curVal >= (tonumber(qEntry.amount) or 1)
						if isDone and App.State.SelectedElfTutelQuests[mapKey] then
							App.State.SelectedElfTutelQuests[mapKey] = nil
						end
						local sel = (not isDone) and (App.State.SelectedElfTutelQuests[mapKey] == true)

						local row, barRef, rowLbl = popupRow(ls, ord, qEntry.text, sel, true, function(rb, bar)
							if isDone then return end
							local nextSel = not (App.State.SelectedElfTutelQuests[mapKey] == true)
							App.State.SelectedElfTutelQuests[mapKey] = nextSel or nil
							if bar then bar.Visible = nextSel end
							tween(rb, { BackgroundColor3 = nextSel and App.Theme.ActiveTabBg or App.Theme.CardBg }, 0.16)
							updateHeaderSummary()
							refreshElfTutelDdText()
							scheduleAutoSave()
						end)
						if isDone then
							row.BackgroundTransparency = 0.25
							if barRef then barRef.Visible = false end
							if rowLbl then
								rowLbl.Size = UDim2.new(1, -40, 1, 0)
								rowLbl.TextColor3 = App.Theme.TextMuted
							end
							label(row, {
								size = UDim2.new(0, 24, 1, 0),
								pos = UDim2.new(1, -28, 0, 0),
								text = "✓",
								color = Color3.fromRGB(110, 235, 145),
								textSize = 14,
								align = Enum.TextXAlignment.Center,
								zindex = 54,
							})
						end
						row.Visible = expanded[diff.key] == true
						local rowRecord = {
							row = row,
							bar = barRef,
							mapKey = mapKey,
							done = isDone,
							searchLabel = string.lower(diff.label .. " " .. qEntry.text),
						}
						table.insert(secRows, rowRecord)
						table.insert(items, {
							row = row,
							label = string.lower(diff.label .. " " .. qEntry.text),
							isVisibleFn = function(q)
								if q ~= "" then return true end
								return expanded[diff.key] == true
							end,
						})
					end

					updateHeaderSummary()
					refreshElfTutelDdText()

					hdrBtn.MouseButton1Click:Connect(function()
						expanded[diff.key] = not expanded[diff.key]
						chev.Text = expanded[diff.key] and "v" or ">"
						for _, rInfo in ipairs(secRows) do
							rInfo.row.Visible = expanded[diff.key] == true
						end
					end)

					toggleAllBtn.MouseButton1Click:Connect(function()
						local unfinishedCnt = 0
						local allSelected = true
						for _, rInfo in ipairs(secRows) do
							if not rInfo.done then
								unfinishedCnt += 1
								if not App.State.SelectedElfTutelQuests[rInfo.mapKey] then
									allSelected = false
								end
							end
						end
						if unfinishedCnt == 0 then return end
						local targetVal = (not allSelected) or nil
						for _, rInfo in ipairs(secRows) do
							if not rInfo.done then
								App.State.SelectedElfTutelQuests[rInfo.mapKey] = targetVal
								rInfo.row.BackgroundColor3 = targetVal and App.Theme.ActiveTabBg or App.Theme.CardBg
								if rInfo.bar then rInfo.bar.Visible = (targetVal == true) end
							end
						end
						updateHeaderSummary()
						refreshElfTutelDdText()
						scheduleAutoSave()
					end)
				end
				return items
			end)
		end))
	end
	addSwitchRow(pg, {
		title = "Auto Complete",
		key = "AutoCompleteElfTutel",
		onToggle = function(a)
			if a then App.Ticks.CompleteElfTutel = 0 end
		end,
	})

	App.fn.christmasProgressUpdater = function()
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		if type(data) ~= "table" then return end
		local maxPrestige = App.getChristmasPrestigeMax and App.getChristmasPrestigeMax() or 0
		local maxTree = App.getChristmasTreeMax and App.getChristmasTreeMax() or 0
		local maxSantaPass = App.getSantaPassMax and App.getSantaPassMax() or 0
		local curPrestige = tonumber(data.christmasPrestige) or 0
		local curTree = tonumber(data.christmasTreeTier2026) or 0
		local curPassDone = tonumber(data.santaPassCompleted) or 0
		if prestigeSubLbl then
			if maxPrestige > 0 and curPrestige >= maxPrestige then
				prestigeSubLbl.Text = "Prestige: " .. tostring(curPrestige) .. " / " .. tostring(maxPrestige) .. " (Max)"
			elseif maxPrestige > 0 then
				prestigeSubLbl.Text = "Prestige: " .. tostring(curPrestige) .. " / " .. tostring(maxPrestige)
			else
				prestigeSubLbl.Text = "Prestige: " .. tostring(curPrestige)
			end
		end
		if treeSubLbl then
			if maxTree > 0 and curTree >= maxTree then
				treeSubLbl.Text = "Tier: " .. tostring(curTree) .. " / " .. tostring(maxTree) .. " (Max)"
			elseif maxTree > 0 then
				treeSubLbl.Text = "Tier: " .. tostring(curTree) .. " / " .. tostring(maxTree)
			else
				treeSubLbl.Text = "Tier: " .. tostring(curTree)
			end
		end
		if santaPassSubLbl then
			if maxSantaPass > 0 and curPassDone >= maxSantaPass then
				santaPassSubLbl.Text = "Stage: " .. tostring(maxSantaPass) .. " / " .. tostring(maxSantaPass) .. " (Max)"
			else
				local nextIdx = maxSantaPass > 0 and math.min(curPassDone + 1, maxSantaPass) or (curPassDone + 1)
				local passList = App.cachedSantaPassList
				local tierCfg = (type(passList) == "table") and passList[nextIdx] or nil
				local baseTxt = maxSantaPass > 0 and ("Stage: " .. tostring(nextIdx) .. " / " .. tostring(maxSantaPass)) or ("Stage: " .. tostring(nextIdx))
				if type(tierCfg) == "table" and type(tierCfg.quest) == "table" then
					local taskTxt = App.formatQuestHumanText and App.formatQuestHumanText(tierCfg.quest) or tostring(tierCfg.quest.quest or "Task")
					local targetAmt = tonumber(tierCfg.quest.amount) or 1
					local curProg = math.min(tonumber(data.santaPassProgress) or 0, targetAmt)
					santaPassSubLbl.Text = baseTxt .. " • " .. taskTxt .. " (" .. formatNum(curProg) .. "/" .. formatNum(targetAmt) .. ")"
				else
					santaPassSubLbl.Text = baseTxt
				end
			end
		end
	end
	table.insert(App.UI.refreshers, App.fn.christmasProgressUpdater)
	pcall(App.fn.christmasProgressUpdater)
end

local function buildOwnerPage()
	local pg = createPage("Owner")
	pg.addGroupTitle("👑 Session Info")
	local infoCard = pg.addRowCard(62, "Owner Session")
	label(infoCard, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 8), text = "Role: 👑 OWNER  (Premium + Admin)", color = Color3.fromRGB(224, 174, 255), textSize = 12.5, zindex = 5 })
	label(infoCard, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 26), text = "User: " .. tostring(LocalPlayer and LocalPlayer.Name or "Unknown") .. "  |  Expires: " .. tostring(App.Auth and App.Auth.expires or "Unknown"), color = App.Theme.TextSecondary, textSize = 11.5, zindex = 5 })
	label(infoCard, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 42), text = "PlaceId: " .. tostring(game.PlaceId) .. "  |  JobId: " .. tostring(game.JobId):sub(1, 20) .. "...", color = App.Theme.TextMuted, textSize = 11, zindex = 5 })

	pg.addGroupTitle("👑 Admin Functions")
end

local function buildEggFarmPage()
	local pg = createPage("Egg Farm")
	pg.addGroupTitle("Status")
	local stCard = pg.addRowCard(48, "Trading Status")
	label(stCard, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Trading Status", zindex = 5 })
	local stLbl = label(stCard, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = App.tradingStatus or "Idle.", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
	App.fn.tradingStatusUpdater = function(t) stLbl.Text = tostring(t or "Idle.") end

	pg.addGroupTitle("Accounts")
	local function addTextInput(lblTxt, placeholder, getter, setter)
		local c = pg.addRowCard(42, lblTxt)
		label(c, { size = UDim2.new(0.45, 0, 1, 0), text = lblTxt, zindex = 5 })
		local bx = Instance.new("Frame"); bx.Size = UDim2.new(0, 210, 0, 28); bx.Position = UDim2.new(1, -222, 0.5, -14); bx.BackgroundColor3 = App.Theme.ControlBg; bx.BackgroundTransparency = 0.15; bx.BorderSizePixel = 0; bx.ZIndex = 5; bx.Parent = c; corner(bx, 6); stroke(bx, 0.55); table.insert(App.UI.boxes, bx)
		local inp = Instance.new("TextBox"); inp.Size = UDim2.new(1, -16, 1, 0); inp.Position = UDim2.new(0, 8, 0, 0); inp.BackgroundTransparency = 1; inp.PlaceholderText = placeholder; inp.PlaceholderColor3 = App.Theme.TextMuted; inp.Text = tostring(getter() or ""); inp.TextColor3 = App.Theme.TextPrimary; inp.Font = Enum.Font.GothamBold; inp.TextSize = 12; inp.TextXAlignment = Enum.TextXAlignment.Left; inp.ClearTextOnFocus = false; inp.ZIndex = 6; inp.Parent = bx
		table.insert(App.UI.refreshers, function() inp.Text = tostring(getter() or "") end)
		trackConn(inp:GetPropertyChangedSignal("Text"):Connect(function()
			setter(tostring(inp.Text or ""):match("^%s*@*(.-)%s*$"))
		end))
		trackConn(inp.FocusLost:Connect(function()
			setter(tostring(inp.Text or ""):match("^%s*@*(.-)%s*$"))
			inp.Text = tostring(getter() or "")
			scheduleAutoSave()
		end))
	end

	addTextInput("Main Account Nick", "Enter main username...", function() return App.State.TradingMainUsername end, function(v) App.State.TradingMainUsername = v end)
	addTextInput("Alt Account Nick", "e.g. Oborvanec222Alt1", function() return App.State.TradingAltUsername end, function(v) App.State.TradingAltUsername = v end)

	pg.addGroupTitle("Auto Trading")
	addSwitchRow(pg, { title = "Auto Accept Trade", key = "AutoAcceptTrade", onToggle = function(a)
		if a and App.hookTradeRequests then App.hookTradeRequests() end
	end })
	local refreshMainSw, refreshAltSw
	refreshMainSw = addSwitchRow(pg, { title = "Auto Trading Main", sub = "Lends 8 best pets once, then collects return items", key = "AutoTradingMain", onToggle = function(a)
		if a then
			App.State.AutoTradingAlt = false
			if refreshAltSw then refreshAltSw() end
			if App.hookTradeRequests then App.hookTradeRequests() end
			App.Ticks.Trading = 0
		end
	end })
	refreshAltSw = addSwitchRow(pg, { title = "Auto Trading Alt", sub = "Returns pets, exclusive eggs & auras at 50Ud + <25 tickets", key = "AutoTradingAlt", onToggle = function(a)
		if a then
			App.State.AutoTradingMain = false
			if refreshMainSw then refreshMainSw() end
			App.trading50UdReachedAt = nil
			if App.hookTradeRequests then App.hookTradeRequests() end
			App.Ticks.Trading = 0
		end
	end })
	makeAction(pg, "Reset Traded Alts", "Clears remembered trade cycle history", function()
		if App.resetTradingCycles then App.resetTradingCycles() end
	end)

	pg.addGroupTitle("Auto Aura Enchant")
	local enStCard = pg.addRowCard(48, "Enchant Status")
	label(enStCard, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Enchant Status", zindex = 5 })
	local enStLbl = label(enStCard, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = App.auraEnchantStatus or "Idle.", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
	App.fn.auraEnchantStatusUpdater = function(t) enStLbl.Text = tostring(t or "Idle.") end

	local enCard = pg.addRowCard(42, "Select Aura To Enchant")
	label(enCard, { size = UDim2.new(0.45, 0, 1, 0), text = "Select Aura", zindex = 5 })
	local enBtn, enTxt = makeDdBtn(enCard, 210, tostring(App.State.SelectedAuraEnchantTarget or "Best"))
	local function refreshEnchantDdText()
		local t = tostring(App.State.SelectedAuraEnchantTarget or "Best")
		enTxt.Text = (t == "Best" and "Best (Dark Matter+)") or t
	end
	refreshEnchantDdText()
	table.insert(App.UI.refreshers, refreshEnchantDdText)
	trackConn(enBtn.MouseButton1Click:Connect(function()
		if not App.State.Running then return end
		openDd(enBtn, 260, 250, function(ls)
			local items = {}
			local ord = 1
			local curMode = tostring(App.State.SelectedAuraEnchantTarget or "Best")
			local curGuid = tostring(App.State.SelectedAuraEnchantGuid or "")
			items[ord] = {
				row = popupRow(ls, ord, "Best (Dark Matter+)", curMode == "Best", false, function()
					App.State.SelectedAuraEnchantTarget = "Best"
					App.State.SelectedAuraEnchantGuid = ""
					App.auraEnchantNextAt = 0
					refreshEnchantDdText()
					closeDd()
					scheduleAutoSave()
				end),
				label = "best dark matter",
			}
			local invAuras = App.getEnchantableInventoryAuras and App.getEnchantableInventoryAuras() or {}
			for _, a in ipairs(invAuras) do
				ord += 1
				local sel = (curMode ~= "Best" and curGuid == a.guid)
				items[ord] = {
					row = popupRow(ls, ord, a.label, sel, false, function()
						App.State.SelectedAuraEnchantTarget = a.label
						App.State.SelectedAuraEnchantGuid = a.guid
						App.auraEnchantNextAt = 0
						refreshEnchantDdText()
						closeDd()
						scheduleAutoSave()
					end),
					label = string.lower(a.label),
				}
			end
			return items
		end)
	end))

	local enchantOpts = (App.getAuraEnchantOptions and App.getAuraEnchantOptions()) or {}
	makeMultiSelect(pg, { label = "Target Enchants", stateMap = "SelectedAuraEnchants", options = enchantOpts, popHeight = 270 })

	addSwitchRow(pg, { title = "Auto Aura Enchant", sub = "Rerolls until target enchant hits, then moves to next aura", key = "AutoAuraEnchant", onToggle = function(a)
		if a then
			App.auraEnchantNextAt = 0
			App.Ticks.AuraEnchant = 0
		end
	end })

	pg.addGroupTitle("Optimization")
	addSwitchRow(pg, { title = "Potato Mode", key = "PotatoMode", onToggle = function(a) toggleGameSetting("potatoMode", "PotatoMode", a) end })
	addSwitchRow(pg, { title = "Hide Pop Ups", key = "HidePopUps", onToggle = function(a) toggleGameSetting("hidePopups", "HidePopUps", a) end })
	addSwitchRow(pg, { title = "Hide Auras", key = "HideAuras", onToggle = function(a) toggleGameSetting("hideAuras", "HideAuras", a) end })
	addSwitchRow(pg, { title = "Disable Weather Particles", key = "DisableWeatherParticles", onToggle = function(a) toggleGameSetting("disableWeatherParticles", "DisableWeatherParticles", a) end })
	addSwitchRow(pg, { title = "Hide Your Nickname", key = "HideYourNickname", onToggle = function(a) toggleGameSetting("hideYourNickname", "HideYourNickname", a) end })
	addSwitchRow(pg, { title = "Hide Your Pets", key = "HideYourPets", onToggle = function(a) toggleGameSetting("hideYourPets", "HideYourPets", a) end })
	addSwitchRow(pg, { title = "Hide Other Pets", key = "HideOtherPets", onToggle = function(a) toggleGameSetting("hideOtherPets", "HideOtherPets", a) end })
end

local function createNavButton(parent, ord, t, isEvent)
	local btn = Instance.new("TextButton"); btn.LayoutOrder = ord; btn.Size = UDim2.new(1, 0, 0, 34); btn.BackgroundColor3 = App.Theme.CardBg; btn.BackgroundTransparency = 0.45; btn.BorderSizePixel = 0; btn.Text = ""; btn.AutoButtonColor = false; btn.ZIndex = 5; btn.Parent = parent; corner(btn, 6)
	pressAnim(btn, Instance.new("UIScale", btn), 0.97)
	local ind = Instance.new("Frame"); ind.Size = UDim2.new(0, 3, 0, 18); ind.Position = UDim2.new(0, 4, 0.5, -9); ind.BackgroundColor3 = App.Theme.AccentBlue; ind.BorderSizePixel = 0; ind.Visible = false; ind.ZIndex = 6; ind.Parent = btn; corner(ind, 99); table.insert(App.UI.inds, ind)
	label(btn, { size = UDim2.new(0, 20, 1, 0), pos = UDim2.new(0, 11, 0, 0), text = t.icon, align = Enum.TextXAlignment.Center, zindex = 6 })
	local lbl = label(btn, { size = UDim2.new(1, -36, 1, 0), pos = UDim2.new(0, 34, 0, 0), text = t.name, color = App.Theme.TextSecondary, zindex = 6 })
	App.UI.navs[t.name] = { btn = btn, label = lbl, ind = ind }
	local hoverAlpha = isEvent and 0.24 or 0.24
	trackConn(btn.InputBegan:Connect(function(i) if App.State.Running and isTouchOrMouse1(i) then App.sideDrag = true; selectTab(t.name, true) end end))
	trackConn(btn.MouseEnter:Connect(function() if App.State.Running then if App.sideDrag and App.State.ActiveTab ~= t.name then selectTab(t.name, true) elseif App.State.ActiveTab ~= t.name then tween(btn, { BackgroundTransparency = hoverAlpha }, 0.16) end end end))
	trackConn(btn.MouseLeave:Connect(function() if App.State.Running and App.State.ActiveTab ~= t.name then tween(btn, { BackgroundTransparency = 0.45 }, 0.16) end end))
	trackConn(btn.MouseButton1Click:Connect(function() if App.State.Running and App.State.ActiveTab ~= t.name then selectTab(t.name, true) end end))
end

local function initWindowAndShell()
	for k, v in pairs(App.Data.Themes.Default) do App.Theme[k] = v end
	local guiRoot = getGuiRoot()
	if guiRoot:FindFirstChild("Zyro_KeyGate") then guiRoot.Zyro_KeyGate:Destroy() end

	App.ScreenGui = Instance.new("ScreenGui"); App.ScreenGui.Name = "Zyro_Hub"; App.ScreenGui.ResetOnSpawn = false
	App.ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; App.ScreenGui.Parent = guiRoot

	App.Window = Instance.new("Frame"); App.Window.Name = "Window"; App.Window.Size = UDim2.new(0, 760, 0, 500); App.Window.Position = UDim2.new(0.5, -380, 0.5, -250)
	App.Window.BackgroundColor3 = App.Theme.WindowBg; App.Window.BackgroundTransparency = winTransp(); App.Window.BorderSizePixel = 0; App.Window.ClipsDescendants = true; App.Window.Parent = App.ScreenGui
	corner(App.Window, 14); App.mainStroke = stroke(App.Window, 0.25, 1.2)
	App.windowScale = Instance.new("UIScale"); App.windowScale.Parent = App.Window

	App.WinterOverlay = Instance.new("Frame"); App.WinterOverlay.Size = UDim2.new(1, 0, 1, 0); App.WinterOverlay.BackgroundTransparency = 1; App.WinterOverlay.BorderSizePixel = 0
	App.WinterOverlay.Active = false; App.WinterOverlay.Visible = false; App.WinterOverlay.ZIndex = 1; App.WinterOverlay.Parent = App.Window

	local rng, flakes = Random.new(20261225), {}
	for _ = 1, 20 do
		local f = Instance.new("Frame"); local sz = rng:NextInteger(3, 5)
		f.Size = UDim2.new(0, sz, 0, sz); f.BackgroundColor3 = Color3.fromRGB(242, 250, 255); f.BackgroundTransparency = rng:NextNumber(0.3, 0.68); f.BorderSizePixel = 0; f.Active = false; f.ZIndex = 1; f.Parent = App.WinterOverlay
		corner(f, 99)
		table.insert(flakes, { frame = f, x = rng:NextNumber(0.03, 0.97), y = rng:NextNumber(-0.1, 0.95), sp = rng:NextNumber(0.035, 0.08), amp = rng:NextNumber(0.005, 0.015), fr = rng:NextNumber(1.4, 3.0), ph = rng:NextNumber(0, math.pi * 2) })
	end
	trackConn(RunService.RenderStepped:Connect(function(dt)
		if not App.State.Running or not App.WinterOverlay.Visible or not App.Window.Visible then return end
		local t, sDt = os.clock(), math.min(dt, 0.1)
		for _, fl in ipairs(flakes) do
			fl.y = fl.y + fl.sp * sDt
			if fl.y > 0.98 then fl.y = -0.04; fl.x = (fl.x * 1.37 + 0.19) % 0.94 + 0.03 end
			fl.frame.Position = UDim2.new(math.clamp(fl.x + math.sin(t * fl.fr + fl.ph) * fl.amp, 0.02, 0.98), 0, fl.y, 0)
		end
	end))

	local tb = Instance.new("Frame"); tb.Size = UDim2.new(1, 0, 0, 42); tb.BackgroundColor3 = App.Theme.TopBarBg; tb.BackgroundTransparency = 0.06; tb.BorderSizePixel = 0; tb.ZIndex = 4; tb.Parent = App.Window; corner(tb, 14); App.UI.topBar = tb
	local grad = Instance.new("UIGradient"); grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, App.Theme.AccentBlue), ColorSequenceKeypoint.new(0.45, App.Theme.TopBarBg), ColorSequenceKeypoint.new(1, App.Theme.TopBarBg) }); grad.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.72), NumberSequenceKeypoint.new(0.35, 0.94), NumberSequenceKeypoint.new(1, 1) }); grad.Parent = tb; App.UI.topGrad = grad
	local pill = Instance.new("Frame"); pill.Size = UDim2.new(0, 4, 0, 18); pill.Position = UDim2.new(0, 12, 0.5, -9); pill.BackgroundColor3 = App.Theme.AccentBlue; pill.BorderSizePixel = 0; pill.ZIndex = 6; pill.Parent = tb; corner(pill, 99); App.UI.pill = pill
	label(tb, { size = UDim2.new(0, 94, 1, 0), pos = UDim2.new(0, 23, 0, 0), text = "ZYRO HUB", font = Enum.Font.GothamBlack, textSize = 14.5, zindex = 6 })
	local bw = Instance.new("Frame"); bw.Name = "TierBadge"; bw.Size = UDim2.new(0, 86, 0, 22); bw.Position = UDim2.new(0, 122, 0.5, -11); bw.BackgroundColor3 = Color3.fromRGB(255, 255, 255); bw.BackgroundTransparency = 0.08; bw.BorderSizePixel = 0; bw.Visible = false; bw.ZIndex = 6; bw.Parent = tb; corner(bw, 99)
	local bSt = Instance.new("UIStroke"); bSt.Thickness = 1.2; bSt.Transparency = 0.1; bSt.Parent = bw
	local bGr = Instance.new("UIGradient"); bGr.Rotation = 12; bGr.Enabled = false; bGr.Parent = bw
	local bDot = Instance.new("Frame"); bDot.Size = UDim2.new(0, 6, 0, 6); bDot.Position = UDim2.new(0, 9, 0.5, -3); bDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255); bDot.BorderSizePixel = 0; bDot.Visible = false; bDot.ZIndex = 7; bDot.Parent = bw; corner(bDot, 99)
	App.UI.badgeWrap = bw; App.UI.badgeStroke = bSt; App.UI.badgeGrad = bGr; App.UI.badgeDot = bDot
	App.UI.badge = label(bw, { size = UDim2.new(1, -18, 1, 0), pos = UDim2.new(0, 14, 0, 0), text = "", color = App.Theme.TextPrimary, font = Enum.Font.GothamBlack, textSize = 10, align = Enum.TextXAlignment.Center, zindex = 7 })
	trackConn(RunService.RenderStepped:Connect(function()
		if not App.State or not App.State.Running or not App.Window or not App.Window.Visible then return end
		if not bGr.Enabled then return end
		local wave = math.sin(os.clock() * 2.2) * 0.42
		bGr.Offset = Vector2.new(wave, 0)
	end))
	local div = Instance.new("Frame"); div.Size = UDim2.new(1, 0, 0, 1.5); div.Position = UDim2.new(0, 0, 1, -1.5); div.BackgroundColor3 = App.Theme.AccentLine; div.BackgroundTransparency = 0.15; div.BorderSizePixel = 0; div.ZIndex = 5; div.Parent = tb; App.UI.topDiv = div

	local drag, dStart, wStart = false
	trackConn(tb.InputBegan:Connect(function(i) if isTouchOrMouse1(i) then closeDd(); drag = true; dStart = i.Position; wStart = App.Window.Position end end))
	trackConn(UserInputService.InputChanged:Connect(function(i) if drag and isMoveInput(i) then local dl = i.Position - dStart; App.Window.Position = UDim2.new(wStart.X.Scale, wStart.X.Offset + dl.X, wStart.Y.Scale, wStart.Y.Offset + dl.Y) end end))
	trackConn(UserInputService.InputEnded:Connect(function(i) if isTouchOrMouse1(i) then drag = false end end))

	local h = Instance.new("Frame"); h.Size = UDim2.new(0, 114, 1, 0); h.Position = UDim2.new(1, -118, 0, 0); h.BackgroundTransparency = 1; h.ZIndex = 6; h.Parent = tb
	local ll = Instance.new("UIListLayout"); ll.FillDirection = Enum.FillDirection.Horizontal; ll.HorizontalAlignment = Enum.HorizontalAlignment.Right; ll.VerticalAlignment = Enum.VerticalAlignment.Center; ll.Padding = UDim.new(0, 12); ll.Parent = h
	local pd = Instance.new("UIPadding"); pd.PaddingRight = UDim.new(0, 8); pd.Parent = h

	local minB = Instance.new("TextButton"); minB.Size = UDim2.new(0, 26, 0, 26); minB.BackgroundTransparency = 1; minB.Text = "—"; minB.TextColor3 = App.Theme.TextPrimary; minB.Font = Enum.Font.GothamBold; minB.TextSize = 14; minB.ZIndex = 7; minB.Parent = h
	table.insert(App.UI.winIcons, minB); trackConn(minB.MouseButton1Click:Connect(toggleVis))

	local isMax, nSz, nPos = false, App.Window.Size, App.Window.Position
	local maxB = Instance.new("TextButton"); maxB.Size = UDim2.new(0, 26, 0, 26); maxB.BackgroundTransparency = 1; maxB.Text = ""; maxB.ZIndex = 7; maxB.Parent = h
	local box = Instance.new("Frame"); box.Size = UDim2.new(0, 12, 0, 12); box.Position = UDim2.new(0.5, -6, 0.5, -6); box.BackgroundTransparency = 1; box.ZIndex = 8; box.Parent = maxB; corner(box, 2)
	local bStroke = Instance.new("UIStroke"); bStroke.Color = App.Theme.TextPrimary; bStroke.Thickness = 1.6; bStroke.Parent = box
	table.insert(App.UI.winIcons, bStroke)
	trackConn(maxB.MouseButton1Click:Connect(function()
		if not App.State.Running then return end; closeDd(); isMax = not isMax
		if isMax then nSz, nPos = App.Window.Size, App.Window.Position; tween(App.Window, { Size = UDim2.new(0, 920, 0, 580), Position = UDim2.new(0.5, -460, 0.5, -290) }, 0.28)
		else tween(App.Window, { Size = nSz, Position = nPos }, 0.28) end
	end))

	local clsB = Instance.new("TextButton"); clsB.Size = UDim2.new(0, 26, 0, 26); clsB.BackgroundTransparency = 1; clsB.Text = ""; clsB.ZIndex = 7; clsB.Parent = h
	local xWrap = Instance.new("Frame"); xWrap.Size = UDim2.new(0, 14, 0, 14); xWrap.Position = UDim2.new(0.5, -7, 0.5, -7); xWrap.BackgroundTransparency = 1; xWrap.ZIndex = 8; xWrap.Parent = clsB
	for _, rot in ipairs({ 45, -45 }) do
		local bar = Instance.new("Frame"); bar.Size = UDim2.new(0, 16, 0, 1.5); bar.Position = UDim2.new(0.5, -8, 0.5, -0.75); bar.Rotation = rot; bar.BackgroundColor3 = App.Theme.TextPrimary; bar.BorderSizePixel = 0; bar.ZIndex = 9; bar.Parent = xWrap
		table.insert(App.UI.winIcons, bar)
	end
	trackConn(clsB.MouseButton1Click:Connect(openExitModal))

	trackConn(UserInputService.InputBegan:Connect(function(i, gp)
		if App.State.Running and i.KeyCode == Enum.KeyCode.LeftShift and not gp and not UserInputService:GetFocusedTextBox() then toggleVis() end
	end))
	trackConn(UserInputService.InputBegan:Connect(function(i)
		if App.State.Running and isTouchOrMouse1(i) and App.ddPopup and (os.clock() - App.ddOpenedAt) > 0.08 then
			if not inside(i.Position, App.ddPopup) and not inside(i.Position, App.ddAnchor) then closeDd() end
		end
	end))

	App.Body = Instance.new("Frame"); App.Body.Size = UDim2.new(1, 0, 1, -42); App.Body.Position = UDim2.new(0, 0, 0, 42); App.Body.BackgroundTransparency = 1; App.Body.ClipsDescendants = true; App.Body.ZIndex = 3; App.Body.Parent = App.Window; corner(App.Body, 14)

	local sidebar = Instance.new("Frame"); sidebar.Size = UDim2.new(0, 188, 1, 0); sidebar.BackgroundColor3 = App.Theme.SidebarBg; sidebar.BackgroundTransparency = 0.14; sidebar.BorderSizePixel = 0; sidebar.ClipsDescendants = true; sidebar.ZIndex = 3; sidebar.Parent = App.Body; corner(sidebar, 14); App.UI.sidebar = sidebar
	local sd = Instance.new("Frame"); sd.Size = UDim2.new(0, 1, 1, 0); sd.Position = UDim2.new(1, -1, 0, 0); sd.BackgroundColor3 = App.Theme.CardStroke; sd.BackgroundTransparency = 0.5; sd.BorderSizePixel = 0; sd.ZIndex = 4; sd.Parent = sidebar; App.UI.sideDiv = sd
	local sc = Instance.new("ScrollingFrame"); sc.Size = UDim2.new(1, -2, 1, 0); sc.BackgroundTransparency = 1; sc.BorderSizePixel = 0; sc.ScrollBarThickness = 5; sc.ScrollBarImageColor3 = App.Theme.AccentBlue; sc.ScrollBarImageTransparency = 0.25; sc.CanvasSize = UDim2.new(0, 0, 0, 0); sc.AutomaticCanvasSize = Enum.AutomaticSize.Y; sc.ZIndex = 4; sc.Parent = sidebar; App.UI.sideScroll = sc
	local sPad = Instance.new("UIPadding"); sPad.PaddingTop = UDim.new(0, 10); sPad.PaddingLeft = UDim.new(0, 10); sPad.PaddingRight = UDim.new(0, 10); sPad.PaddingBottom = UDim.new(0, 14); sPad.Parent = sc
	local sList = Instance.new("UIListLayout"); sList.SortOrder = Enum.SortOrder.LayoutOrder; sList.Padding = UDim.new(0, 5); sList.Parent = sc

	local ord = 0
	local sBox = Instance.new("Frame"); ord = ord + 1; sBox.LayoutOrder = ord; sBox.Size = UDim2.new(1, 0, 0, 32); sBox.BackgroundColor3 = App.Theme.ControlBg; sBox.BackgroundTransparency = 0.15; sBox.BorderSizePixel = 0; sBox.ZIndex = 5; sBox.Parent = sc; corner(sBox, 6); stroke(sBox, 0.45); table.insert(App.UI.boxes, sBox)
	local sIn = Instance.new("TextBox"); sIn.Size = UDim2.new(1, -30, 1, 0); sIn.Position = UDim2.new(0, 10, 0, 0); sIn.BackgroundTransparency = 1; sIn.PlaceholderText = "Search..."; sIn.PlaceholderColor3 = App.Theme.TextMuted; sIn.Text = ""; sIn.TextColor3 = App.Theme.TextPrimary; sIn.Font = Enum.Font.GothamBold; sIn.TextSize = 12.5; sIn.TextXAlignment = Enum.TextXAlignment.Left; sIn.ClearTextOnFocus = false; sIn.ZIndex = 6; sIn.Parent = sBox
	label(sBox, { size = UDim2.new(0, 22, 1, 0), pos = UDim2.new(1, -24, 0, 0), text = "🔍", color = App.Theme.TextMuted, textSize = 12, align = Enum.TextXAlignment.Center, zindex = 6 })
	trackConn(UserInputService.InputEnded:Connect(function(i) if isTouchOrMouse1(i) then App.sideDrag = false end end))

	if #(App.Data.DeveloperTabs or {}) > 0 then
		ord = ord + 1; label(sc, { size = UDim2.new(1, 0, 0, 20), text = "DEVELOPER", color = App.Theme.TextMuted, font = Enum.Font.GothamBold, textSize = 10, zindex = 5 }).LayoutOrder = ord
		for _, t in ipairs(App.Data.DeveloperTabs) do
			ord = ord + 1
			createNavButton(sc, ord, t, false)
		end
	end

	if #(App.Data.PremiumTabs or {}) > 0 then
		ord = ord + 1; label(sc, { size = UDim2.new(1, 0, 0, 20), text = "PREMIUM", color = Color3.fromRGB(255, 214, 82), font = Enum.Font.GothamBold, textSize = 10, zindex = 5 }).LayoutOrder = ord
		for _, t in ipairs(App.Data.PremiumTabs) do
			ord = ord + 1
			createNavButton(sc, ord, t, false)
		end
	end

	ord = ord + 1; label(sc, { size = UDim2.new(1, 0, 0, 20), text = "EVENT", color = App.Theme.TextMuted, font = Enum.Font.GothamBold, textSize = 10, zindex = 5 }).LayoutOrder = ord
	for _, t in ipairs(App.Data.EventTabs) do
		ord = ord + 1
		createNavButton(sc, ord, t, true)
	end

	ord = ord + 1; label(sc, { size = UDim2.new(1, 0, 0, 20), text = "MAIN", color = App.Theme.TextMuted, font = Enum.Font.GothamBold, textSize = 10, zindex = 5 }).LayoutOrder = ord
	for _, t in ipairs(App.Data.Tabs) do
		ord = ord + 1
		createNavButton(sc, ord, t, false)
	end

	trackConn(sIn:GetPropertyChangedSignal("Text"):Connect(function()
		if App.State.SearchQuery == "" and sIn.Text ~= "" then App.prevTab = App.State.ActiveTab end
		App.State.SearchQuery = string.lower(sIn.Text)
		local q = App.State.SearchQuery
		if q == "" then
			for _, d in pairs(App.UI.navs) do d.btn.Visible = true end
			for _, es in pairs(App.UI.entries) do for _, e in ipairs(es) do e.inst.Visible = true end end
			if App.UI.pages[App.prevTab] then selectTab(App.prevTab, true) end
			return
		end
		local first
		for _, t in ipairs(getAllTabs()) do if filterTab(t.name, q) and not first then first = t.name end end
		if first and App.State.ActiveTab ~= first then selectTab(first, true) end
	end))

	App.Pane = Instance.new("ScrollingFrame"); App.Pane.Size = UDim2.new(1, -188, 1, 0); App.Pane.Position = UDim2.new(0, 188, 0, 0); App.Pane.BackgroundTransparency = 1; App.Pane.BorderSizePixel = 0; App.Pane.ScrollBarThickness = 4; App.Pane.ScrollBarImageColor3 = App.Theme.CardStroke; App.Pane.ScrollBarImageTransparency = 0.25; App.Pane.CanvasSize = UDim2.new(0, 0, 0, 0); App.Pane.AutomaticCanvasSize = Enum.AutomaticSize.Y; App.Pane.ClipsDescendants = true; App.Pane.ZIndex = 3; App.Pane.Parent = App.Body; corner(App.Pane, 14)
	trackConn(App.Pane:GetPropertyChangedSignal("CanvasPosition"):Connect(closeDd))
	local pPad = Instance.new("UIPadding"); pPad.PaddingTop = UDim.new(0, 14); pPad.PaddingLeft = UDim.new(0, 18); pPad.PaddingRight = UDim.new(0, 18); pPad.PaddingBottom = UDim.new(0, 20); pPad.Parent = App.Pane
	local pList = Instance.new("UIListLayout"); pList.SortOrder = Enum.SortOrder.LayoutOrder; pList.Padding = UDim.new(0, 0); pList.Parent = App.Pane
end

local function hookStats()
	local function bind(s)
		if not s:IsA("ValueBase") then return end
		local low = string.lower(s.Name)
		if string.find(low, "click", 1, true) or string.find(low, "клик", 1, true) or string.find(low, "strength", 1, true) or string.find(low, "power", 1, true) or string.find(low, "energy", 1, true) then
			App.cachedClicks = s; updatePerClickGain(parseNumberValue(s.Value), true)
			trackConn(s.Changed:Connect(function(v)
				if not App.State.Running then return end
				local cur = parseNumberValue(v); local prev = App.lastClicksSample
				updatePerClickGain(cur, false); refreshRebirthInfo()
				if App.State.AutoRebirth and prev and cur > prev then tryFastRebirth(false) end
			end))
		elseif string.find(low, "rebirth", 1, true) or string.find(low, "перерож", 1, true) or string.find(low, "реберт", 1, true) then
			App.cachedRebirths = s; trackConn(s.Changed:Connect(function() if App.State.Running then refreshRebirthInfo() end end))
		end
	end
	local ls = LocalPlayer:FindFirstChild("leaderstats")
	if ls then for _, s in ipairs(ls:GetChildren()) do bind(s) end; trackConn(ls.ChildAdded:Connect(bind)) end
	trackConn(LocalPlayer.ChildAdded:Connect(function(ch) if ch.Name == "leaderstats" then for _, s in ipairs(ch:GetChildren()) do bind(s) end; trackConn(ch.ChildAdded:Connect(bind)) end end))
end

local function startLoops()
	trackConn(RunService.Heartbeat:Connect(function()
		if not App.State.Running then return end
		if App.State.AutoClick then spawnLoopAction("AutoClick", 0.03, App.executeAutoClick) end
		if App.State.AutoHatch then spawnLoopAction("AutoHatch", 0.1, runAutoHatchTick) end
		if App.State.AutoRebirth then tryFastRebirth(false) end
		if App.State.AutoUpgradeRebirths then spawnLoopAction("Upgrade", App.State.UpgradeDelay, function()
			local upgSvc = getExactKnitService("UpgradeService")
			if type(upgSvc) ~= "table" or type(upgSvc.upgrade) ~= "function" then return end
			for _, u in ipairs(App.Data.Upgrades) do
				if not App.State.Running or not App.State.AutoUpgradeRebirths then break end
				if App.State.SelectedUpgrades[u.label] then
					pcall(function() return upgSvc:upgrade(u.arg) end)
					task.wait(0.05)
				end
			end
		end) end
		if App.State.AutoEquipBestPets then spawnLoopAction("PetEquip", math.max(PET_EQUIP_DEFAULT_DELAY, tonumber(App.State.EquipPetsDelay) or PET_EQUIP_DEFAULT_DELAY), executeAutoPetEquip) end
		if App.State.AutoEquipBestAura and App.executeAutoEquipAura then spawnLoopAction("AuraEquip", 0.5, App.executeAutoEquipAura) end
		if App.State.AutoEquipTapSkin and App.executeAutoEquipTapSkin then spawnLoopAction("TapSkinEquip", 1.5, App.executeAutoEquipTapSkin) end
		if App.State.AutoUpgradeSkills then spawnLoopAction("SkillTree", 0.35, function()
			if not App.getSkillTreeService() then return end
			for _, cat in ipairs(App.Data.SkillCategories) do
				if not App.State.Running or not App.State.AutoUpgradeSkills then break end
				if App.State.SelectedSkillCategories[cat.label] then
					for _, sk in ipairs(App.Data.SkillTree[cat.label] or {}) do
						if not App.State.Running or not App.State.AutoUpgradeSkills then break end
						for lvl = 1, (sk.maxLevel or 1) do
							if not App.State.Running or not App.State.AutoUpgradeSkills then break end
							App.buySkillTree(cat.remoteCategory, sk.skill, lvl); task.wait(0.02)
						end
					end
				end
			end
		end) end
		if App.State.AutoPlayCircus then
			keepInCircus()
			spawnLoopAction("Circus", 0.5, function()
				if not App.getRewardService() then return end
				local mLbl = normalizeMode(App.State.CircusGamemode, App.Data.CircusModes, "Normal")
				setCircusStatus("Playing (" .. mLbl .. ")")
				if App.flushWebhookNow then App.flushWebhookNow() end
				if App.playCircusMinigame(10, string.lower(mLbl)) and App.flushWebhookSource then
					App.flushWebhookSource("minigame", "Circus Minigame (" .. mLbl .. ")", 2.0, nil, true)
				end
			end)
		end
		if App.State.AutoPlayFrozenTreasure then spawnLoopAction("Frozen", 0.1, function()
			local rewardSvc = App.getRewardService() or getExactKnitService("RewardService")
			if type(rewardSvc) ~= "table" or type(rewardSvc.playFrozenTreasureMinigame) ~= "function" then return end
			local mLbl = normalizeMode(App.State.FrozenTreasureGamemode, App.Data.FrozenModes, "Normal")
			setFrozenStatus("Playing (" .. mLbl .. ")")
			if App.flushWebhookNow then App.flushWebhookNow() end
			local okF = pcall(function() return rewardSvc:playFrozenTreasureMinigame(string.lower(mLbl)) end)
			if okF and App.flushWebhookSource then
				App.flushWebhookSource("minigame", "Frozen Treasure (" .. mLbl .. ")", 2.0, nil, true)
			end
		end) end
		if App.State.AutoPlayCarnival and App.executePlayCarnival then spawnLoopAction("Carnival", 0.5, App.executePlayCarnival) end
		if App.State.AutoClaimAchievements and App.executeAutoClaimAchievements then spawnLoopAction("Achievement", 0.1, App.executeAutoClaimAchievements) end
		if App.State.AutoClaimPlaytimeRewards then spawnLoopAction("Playtime", math.clamp(tonumber(App.State.PlaytimeRewardsTimer) or 0.5, 0.5, 10), function() if not App.getRewardService() then return end; for i = 1, PLAYTIME_REWARD_COUNT do if not App.State.Running or not App.State.AutoClaimPlaytimeRewards then break end; App.claimPlaytimeReward(i, true); task.wait(0.03) end end) end
		if App.State.AutoClaimDailyReward and App.executeAutoClaimDailyReward then spawnLoopAction("DailyReward", 2.0, App.executeAutoClaimDailyReward) end
		if App.State.AutoCollectChests and App.executeAutoCollectChests then spawnLoopAction("CollectChests", 2.0, App.executeAutoCollectChests) end
		if App.State.AutoCollectMiniChests and App.executeAutoCollectMiniChests then spawnLoopAction("CollectMiniChests", 2.0, App.executeAutoCollectMiniChests) end
		if App.State.AutoClaimPrestige and App.executeAutoPrestige then spawnLoopAction("Prestige", 0.5, App.executeAutoPrestige) end
		if App.State.AutoClaimItemSupplyBox and App.executeAutoClaimSupplyBox then
			if App.hookSupplyDropEvents then App.hookSupplyDropEvents() end
			spawnLoopAction("ItemSupplyBox", 1.5, App.executeAutoClaimSupplyBox)
		end
		if App.State.AutoClaimAncientRewards then spawnLoopAction("AncientRewards", ANCIENT_REWARDS_FIXED_DELAY, function()
			local rewardSvc = App.getRewardService() or getExactKnitService("RewardService")
			if type(rewardSvc) == "table" and type(rewardSvc.claimAncientReward) == "function" then
				if App.flushWebhookNow then App.flushWebhookNow() end
				local ok, res = pcall(function() return rewardSvc:claimAncientReward() end)
				if ok and (res == true or res == "success" or type(res) == "table") and App.flushWebhookSource then
					App.flushWebhookSource("event", "Ancient Rewards", 2.0, nil, true)
				end
			end
		end) end
		if App.State.AutoCollectItems and App.executeAutoCollectItems then spawnLoopAction("CollectItems", 0.1, App.executeAutoCollectItems) end
		if App.State.AutoGardenCollect and App.executeAutoGardenCollect then spawnLoopAction("GardenCollect", 0.8, App.executeAutoGardenCollect) end
		if App.State.AutoGardenPlant and App.executeAutoGardenPlant then spawnLoopAction("GardenPlant", 1.0, App.executeAutoGardenPlant) end
		if App.State.AutoCollectFruits and App.executeAutoCollectFruits then spawnLoopAction("CollectFruits", 1.5, App.executeAutoCollectFruits) end
		if App.State.AutoFarmUpgrades and App.executeAutoFarmUpgrades then spawnLoopAction("FarmUpgrades", 1.2, App.executeAutoFarmUpgrades) end
		if App.State.AutoFarmerUpgrades and App.executeAutoFarmerUpgrades then spawnLoopAction("FarmerUpgrades", 1.2, App.executeAutoFarmerUpgrades) end
		if App.State.AutoOpenTapOrb and App.executeAutoOpenTapOrb then spawnLoopAction("OpenTapOrb", 0.6, App.executeAutoOpenTapOrb) end
		if App.State.AutoTapForge and App.executeAutoTapForge then spawnLoopAction("TapForge", 1.2, App.executeAutoTapForge) end
		if App.State.AutoCompleteTutorial then tryAutoCompleteTutorialOnce() end
		if App.State.AutoRollAura then
			runSelectedCalls(App.Data.AuraDice, App.State.SelectedAuraDice, App.rollAuraDice, 0.15, "AuraRollDice", false, 0.05)
			runSelectedCalls(App.Data.DiscontinuedDice, App.State.SelectedDiscontinuedAuraDice, App.rollAuraDice, 0.15, "AuraRollDisc", false, 0.05)
		end
		if App.State.AutoUsePotions then ensureAutoPotionWorkers() end
		if App.State.AutoUseFruits then ensureAutoFruitWorkers() end
		if App.State.AutoUseSmoothie then
			spawnLoopAction("UseSmoothie", 0.1, function()
				local selected = getSelectedEntries(App.Data.Smoothie, App.State.SelectedSmoothie)
				local amt = normalizeAmount(App.State.SmoothieUseAmount)
				for _, entry in ipairs(selected) do
					if not App.State.Running or not App.State.AutoUseSmoothie then break end
					App.useEntryFromInventory(entry, amt, "smoothie")
					task.wait(0.04)
				end
			end)
		end
		if App.State.AutoUseStars then
			spawnLoopAction("UseStars", 0.1, function()
				local selected = getSelectedEntries(App.Data.Stars, App.State.SelectedStars)
				local amt = normalizeAmount(App.State.StarsUseAmount)
				for _, entry in ipairs(selected) do
					if not App.State.Running or not App.State.AutoUseStars then break end
					App.useEntryFromInventory(entry, amt)
					task.wait(0.04)
				end
			end)
		end
		if App.State.AutoOpenBoxes then ensureAutoBoxWorkers() end
		if App.State.AutoBuyAncientGamepasses and App.executeAutoBuyAncientGamepasses then spawnLoopAction("AncientGamepass", 0.5, App.executeAutoBuyAncientGamepasses) end
		if App.State.AutoSpinAncientWheel then spawnLoopAction("AncientWheel", 0.5, function()
			if App.executeSpinAncientWheel then App.executeSpinAncientWheel() end
		end) end
		if App.State.AutoFishing and App.executeAutoFishing then spawnLoopAction("AutoFishing", 0.25, App.executeAutoFishing) end
		if App.State.AutoCompleteFishdex and App.executeAutoCompleteFishdex then spawnLoopAction("AutoCompleteFishdex", 0.25, App.executeAutoCompleteFishdex) end
		if App.State.AutoCollectFishdexRewards and App.executeAutoCollectFishdexRewards then spawnLoopAction("FishdexRewards", 1.5, App.executeAutoCollectFishdexRewards) end
		if App.State.AutoUpgradeFishingRod and App.executeAutoUpgradeFishingRod then spawnLoopAction("FishingRodUpgrade", 0.3, App.executeAutoUpgradeFishingRod) end
		if App.State.AutoSellFish and App.executeAutoSellFish then spawnLoopAction("AutoSellFish", 1.5, App.executeAutoSellFish) end
		if App.State.AutoFishingUpgrades and App.executeAutoFishingUpgrades then spawnLoopAction("FishingUpgrades", 0.8, App.executeAutoFishingUpgrades) end
		if App.State.AutoWinterRewards and App.executeAutoWinterRewards then spawnLoopAction("WinterRewards", WINTER_REWARDS_DELAY, App.executeAutoWinterRewards) end
		if App.State.AutoChristmasUpgrade and App.executeAutoChristmasUpgrade then spawnLoopAction("ChristmasUpgrade", 0.8, App.executeAutoChristmasUpgrade) end
		if App.State.AutoChristmasPrestige and App.executeAutoChristmasPrestige then spawnLoopAction("ChristmasPrestige", 1.0, App.executeAutoChristmasPrestige) end
		if App.State.AutoChristmasTree and App.executeAutoChristmasTree then spawnLoopAction("ChristmasTree", 0.8, App.executeAutoChristmasTree) end
		if App.State.AutoChristmasClasses and App.executeAutoChristmasClasses then spawnLoopAction("ChristmasClasses", 1.0, App.executeAutoChristmasClasses) end
		if App.State.AutoDeliveryGift and App.executeAutoDeliveryGift then spawnLoopAction("DeliveryGift", 0.6, App.executeAutoDeliveryGift) end
		if App.State.AutoSnowman and App.executeAutoSnowman then spawnLoopAction("Snowman", 0.16, App.executeAutoSnowman) end
		if App.State.AutoSnowmanUpgrades and App.executeAutoSnowmanUpgrades then spawnLoopAction("SnowmanUpgrades", 0.9, App.executeAutoSnowmanUpgrades) end
		if App.State.AutoChristmasBackpackUpgrader and App.executeAutoChristmasBackpackUpgrader then spawnLoopAction("ChristmasBackpackUpgrader", 1.1, App.executeAutoChristmasBackpackUpgrader) end
		if App.State.AutoWinterShop and App.executeAutoWinterShop then spawnLoopAction("WinterShop", 1.0, App.executeAutoWinterShop) end
		if App.State.AutoSnowballMachine and App.executeAutoSnowballMachine then spawnLoopAction("SnowballMachine", 0.6, App.executeAutoSnowballMachine) end
		if App.State.AutoCompleteSantaPass and App.executeAutoCompleteSantaPass then spawnLoopAction("CompleteSantaPass", 0.8, App.executeAutoCompleteSantaPass) end
		if App.State.AutoClaimSantaPass and App.executeAutoClaimSantaPass then spawnLoopAction("ClaimSantaPass", 1.0, App.executeAutoClaimSantaPass) end
		if App.State.AutoCompleteElfTutel and App.executeAutoCompleteElfTutel then spawnLoopAction("CompleteElfTutel", 0.8, App.executeAutoCompleteElfTutel) end
		if App.State.AutoPlayDungeon and App.executeAutoPlayDungeon then spawnLoopAction("DungeonPlay", 0.18, App.executeAutoPlayDungeon) end
		if App.State.AutoEquipBestDungeonPets and App.executeAutoEquipBestDungeonPets then spawnLoopAction("DungeonPetEquip", 0.6, App.executeAutoEquipBestDungeonPets) end
		if App.State.WebhookUrl ~= "" and (App.State.WebhookPetsEnabled or App.State.WebhookAurasEnabled or App.State.WebhookExclusiveEggsEnabled or App.State.WebhookBoothBuyEnabled or App.State.WebhookBoothSellEnabled) and App.executeWebhookMonitorTick then
			spawnLoopAction("WebhookMonitor", 0.2, App.executeWebhookMonitorTick)
		end
		if (App.State.AutoAcceptTrade or App.State.AutoTradingMain or App.State.AutoTradingAlt) and App.executeAutoTradingTick then
			spawnLoopAction("Trading", 0.6, App.executeAutoTradingTick)
		end
		if App.State.AutoAuraEnchant and App.executeAutoAuraEnchant then
			spawnLoopAction("AuraEnchant", 0.35, App.executeAutoAuraEnchant)
		end
		if App.State.AutoMiscAuraEnchant and App.executeAutoMiscAuraEnchant then
			spawnLoopAction("MiscAuraEnchant", 0.35, App.executeAutoMiscAuraEnchant)
		end
		if App.State.AutoMine and App.executeAutoMine then spawnLoopAction("AutoMine", 0.18, App.executeAutoMine) end
		if App.State.AutoUpgradePickaxe and App.executeAutoUpgradePickaxe then spawnLoopAction("UpgradePickaxe", 1.0, App.executeAutoUpgradePickaxe) end
		if App.State.AutoEnchantPickaxe and App.executeAutoEnchantPickaxe then spawnLoopAction("EnchantPickaxe", 1.5, App.executeAutoEnchantPickaxe) end
		if App.State.AutoMineUpgrades and App.executeAutoMineUpgrades then spawnLoopAction("MineUpgrades", 1.0, App.executeAutoMineUpgrades) end
		if App.State.AutoOreProcessor and App.executeAutoOreProcessor then spawnLoopAction("OreProcessor", 1.2, App.executeAutoOreProcessor) end
		if App.State.AutoUndergroundMarket and App.executeAutoUndergroundMarket then spawnLoopAction("UndergroundMarket", 2.0, App.executeAutoUndergroundMarket) end
		if App.State.AutoClaimMinerQuests and App.executeAutoClaimMinerQuests then spawnLoopAction("MinerQuests", 1.0, App.executeAutoClaimMinerQuests) end
		if (App.State.AutoBuildSelected or App.State.AutoBuildAll) and App.executeAutoBuild then spawnLoopAction("AutoBuild", 1.0, App.executeAutoBuild) end
		if App.State.AutoBuildClan and App.executeAutoBuildClan then spawnLoopAction("AutoBuildClan", 1.5, App.executeAutoBuildClan) end
		if App.State.AutoFarmTree and App.executeAutoFarmTree then spawnLoopAction("AutoFarmTree", 0.18, App.executeAutoFarmTree) end
		if App.State.AutoUpgradeAxe and App.executeAutoUpgradeAxe then spawnLoopAction("UpgradeAxe", 1.0, App.executeAutoUpgradeAxe) end
		if App.State.AutoForestUpgrades and App.executeAutoForestUpgrades then spawnLoopAction("ForestUpgrades", 1.0, App.executeAutoForestUpgrades) end
		if App.State.AutoLumberjackClaim and App.executeAutoLumberjackClaim then spawnLoopAction("LumberjackClaim", 1.5, App.executeAutoLumberjackClaim) end
		if App.State.AutoLumberjackUpgrade and App.executeAutoLumberjackUpgrade then spawnLoopAction("LumberjackUpgrade", 1.5, App.executeAutoLumberjackUpgrade) end
		if App.State.AutoLumberjackSend and App.executeAutoLumberjackSend then spawnLoopAction("LumberjackSend", 2.0, App.executeAutoLumberjackSend) end
		if App.State.BoothSniperAutoBuy and App.isPremium() and App.executeBoothSniperTick then spawnLoopAction("BoothSniper", 0.1, App.executeBoothSniperTick) end
		updatePerClickGain(getClicksVal(), false); refreshRebirthInfo()
	end))
end

do
	-- ==================== DAILY REWARD ====================
	function App.executeAutoClaimDailyReward()
		if not App.State.Running or not App.State.AutoClaimDailyReward then return end
		local svc = App.getRewardService() or getExactKnitService("RewardService")
		if type(svc) ~= "table" or type(svc.claimDailyReward) ~= "function" then return end
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		if type(data) == "table" then
			local okDt, dt = pcall(function() return DateTime.now():ToLocalTime() end)
			if okDt and type(dt) == "table" then
				local todayId = tostring(dt.Year) .. tostring(dt.Month) .. tostring(dt.Day)
				if data.dailyRewardRequiredId ~= todayId and svc.setDailyRewardRequiredId and type(svc.setDailyRewardRequiredId.Fire) == "function" then
					pcall(function() svc.setDailyRewardRequiredId:Fire(todayId) end)
				end
				if (tonumber(data.dailyRewardRequiredTime) or 0) < 600 and svc.setDailyRewardRequiredTime and type(svc.setDailyRewardRequiredTime.Fire) == "function" then
					pcall(function() svc.setDailyRewardRequiredTime:Fire(600) end)
				end
			end
			local okSt, serverNow = pcall(function() return workspace:GetServerTimeNow() end)
			if okSt and type(serverNow) == "number" and type(data.dayReset) == "number" then
				if (serverNow - data.dayReset) < 86400 then
					return
				end
			end
		end
		if App.flushWebhookNow then App.flushWebhookNow() end
		local okD, resD = pcall(function() return svc:claimDailyReward() end)
		if okD and (resD == true or resD == "success" or type(resD) == "table") and App.flushWebhookSource then
			App.flushWebhookSource("event", "Daily Reward", 2.0, nil, true)
		end
	end

	-- ==================== DISCORD WEBHOOK ====================
	local function setWebhookStatus(msg)
		App.webhookStatus = tostring(msg or "Ready.")
		if App.fn.webhookStatusUpdater then
			pcall(App.fn.webhookStatusUpdater, App.webhookStatus)
		end
	end

	local function getHttpRequestFn()
		if type(syn) == "table" and type(syn.request) == "function" then return syn.request end
		if type(http) == "table" and type(http.request) == "function" then return http.request end
		if type(http_request) == "function" then return http_request end
		if type(fluxus) == "table" and type(fluxus.request) == "function" then return fluxus.request end
		if type(request) == "function" then return request end
		return nil
	end

	local function isValidWebhookUrl(url)
		if type(url) ~= "string" then return false end
		local u = url:match("^%s*(.-)%s*$")
		if u == "" then return false end
		return u:match("^https?://[%w%.%-]+/api/webhooks/") ~= nil
			or u:match("^https?://[%w%.%-]*discord[%w%.%-]*/webhooks/") ~= nil
	end

	local function rarityToColor(rarityStr)
		local r = string.lower(tostring(rarityStr or ""))
		if r == "ultimate" then return 0x47FF3D end
		if r == "supreme" then return 0xFF3798 end
		if r == "exclusive" then return 0xDF2AFF end
		if r == "mysterious" then return 0x9400FD end
		if r == "divine" then return 0xFDEC31 end
		if r == "secret" then return 0xFD4649 end
		if r == "eternal" then return 0x8861FD end
		if r == "mythical" then return 0xFF823A end
		if r == "legendary" then return 0x0EBFFF end
		if r == "epic" then return 0xB259FF end
		if r == "rare" then return 0xFF277D end
		if r == "uncommon" then return 0x2DFF29 end
		return 0xFFFFFF
	end

	local function rarityToEmoji(rarityStr)
		local r = string.lower(tostring(rarityStr or ""))
		if r == "ultimate" then return "🌈" end
		if r == "supreme" then return "👑" end
		if r == "exclusive" then return "💎" end
		if r == "mysterious" then return "🔮" end
		if r == "divine" then return "🌟" end
		if r == "secret" then return "🔥" end
		if r == "eternal" then return "⚡" end
		if r == "mythical" then return "🧡" end
		if r == "legendary" then return "💠" end
		if r == "epic" then return "💜" end
		if r == "rare" then return "💖" end
		if r == "uncommon" then return "💚" end
		return "⚪"
	end

	local function extractAssetId(raw)
		if raw == nil then return nil end
		local id = tostring(raw):match("(%d+)")
		if id and #id >= 4 then return id end
		return nil
	end

	local function getPetRawIcon(cfg, tierIdx)
		if type(cfg) ~= "table" then return nil end
		if type(cfg.images) == "table" then
			local ti = tonumber(tierIdx) or 1
			if cfg.images[ti] then return cfg.images[ti] end
			if ti >= 3 and cfg.images[3] then return cfg.images[3] end
			if ti == 2 and cfg.images[2] then return cfg.images[2] end
			if cfg.images[1] then return cfg.images[1] end
		end
		return cfg.icon or cfg.image
	end

	local function resolveAssetThumbnails(assetIds)
		App.robloxIconUrlCache = App.robloxIconUrlCache or {}
		local cache = App.robloxIconUrlCache
		local toFetch, seen = {}, {}
		for _, raw in ipairs(assetIds or {}) do
			local id = extractAssetId(raw)
			if id and not cache[id] and not seen[id] then
				seen[id] = true
				table.insert(toFetch, id)
			end
		end
		if #toFetch > 0 then
			local reqFn = getHttpRequestFn()
			if reqFn then
				for i = 1, #toFetch, 50 do
					local chunk = {}
					for j = i, math.min(i + 49, #toFetch) do
						table.insert(chunk, toFetch[j])
					end
					local apiUrl = "https://thumbnails.roblox.com/v1/assets?assetIds="
						.. table.concat(chunk, ",")
						.. "&returnPolicy=PlaceHolder&size=420x420&format=Png&isCircular=false"
					local okReq, resp = pcall(reqFn, { Url = apiUrl, Method = "GET" })
					if okReq and type(resp) == "table" then
						local code = tonumber(resp.StatusCode or resp.status) or 200
						local body = resp.Body or resp.body
						if code >= 200 and code < 300 and type(body) == "string" and body ~= "" then
							local okDec, parsed = pcall(function() return HttpService:JSONDecode(body) end)
							if okDec and type(parsed) == "table" and type(parsed.data) == "table" then
								for _, item in ipairs(parsed.data) do
									if type(item) == "table" and item.targetId ~= nil then
										local imgUrl = item.imageUrl
										if item.state == "Completed" and type(imgUrl) == "string" and imgUrl:match("^https://") then
											cache[tostring(item.targetId)] = imgUrl
										end
									end
								end
							end
						end
					end
				end
			end
		end
		return cache
	end

	local function getPlayerAvatarUrl()
		if type(App.cachedPlayerAvatarUrl) == "string" and App.cachedPlayerAvatarUrl:match("^https://") then
			return App.cachedPlayerAvatarUrl
		end
		local uid = LocalPlayer and tonumber(LocalPlayer.UserId)
		if not uid or uid <= 0 then return nil end
		local reqFn = getHttpRequestFn()
		if not reqFn then return nil end
		local apiUrl = "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds="
			.. tostring(math.floor(uid))
			.. "&size=150x150&format=Png&isCircular=true"
		local okReq, resp = pcall(reqFn, { Url = apiUrl, Method = "GET" })
		if okReq and type(resp) == "table" then
			local code = tonumber(resp.StatusCode or resp.status) or 200
			local body = resp.Body or resp.body
			if code >= 200 and code < 300 and type(body) == "string" and body ~= "" then
				local okDec, parsed = pcall(function() return HttpService:JSONDecode(body) end)
				local first = okDec and type(parsed) == "table" and type(parsed.data) == "table" and parsed.data[1]
				if type(first) == "table" and first.state == "Completed" and type(first.imageUrl) == "string" and first.imageUrl:match("^https://") then
					App.cachedPlayerAvatarUrl = first.imageUrl
					return first.imageUrl
				end
			end
		end
		return nil
	end

	local function formatRarityName(raw)
		if type(raw) ~= "string" or raw == "" then return "Unknown" end
		local s = raw:gsub("^%s+", ""):gsub("%s+$", "")
		if s == "" then return "Unknown" end
		return s:sub(1, 1):upper() .. s:sub(2)
	end

	local function findCfgInDir(dir, keyName)
		if type(dir) ~= "table" or type(keyName) ~= "string" then return nil end
		if type(dir[keyName]) == "table" then return dir[keyName] end
		local low = string.lower(keyName)
		for k, v in pairs(dir) do
			if type(v) == "table" and (string.lower(tostring(k)) == low or string.lower(tostring(v.name or "")) == low) then
				return v
			end
		end
		return nil
	end

	local function rarityMatchesFilter(rarityLbl, filterMap)
		if type(filterMap) ~= "table" then return false end
		local low = string.lower(tostring(rarityLbl or ""))
		for k, v in pairs(filterMap) do
			if v == true and string.lower(tostring(k)) == low then
				return true
			end
		end
		return false
	end

	local function auraMatchesFilter(rawKey, dispName, filterMap)
		if type(filterMap) ~= "table" then return false end
		local lowName = string.lower(tostring(dispName or ""))
		local lowKey = string.lower(tostring(rawKey or ""))
		for k, v in pairs(filterMap) do
			if v == true then
				local fk = string.lower(tostring(k))
				if fk == lowName or fk == lowKey then
					return true
				end
			end
		end
		return false
	end

	local function formatTierLabel(rec)
		local tags = {}
		local ti = tonumber(rec.ti) or 1
		if ti == 2 then table.insert(tags, "Golden")
		elseif ti == 3 then table.insert(tags, "Rainbow")
		elseif ti == 4 then table.insert(tags, "Toxic")
		elseif ti == 5 then table.insert(tags, "Dark Matter")
		elseif ti > 5 then table.insert(tags, "Tier " .. tostring(ti)) end
		if rec.sh == true then table.insert(tags, "Shiny") end
		return #tags > 0 and table.concat(tags, " ") or "Normal"
	end

	local function buildEmbedAuthorFooter(playerName, avatarUrl, sectionLabel)
		local author = { name = playerName .. " • Zyro Hub" }
		local footer = { text = "Zyro Hub • RCU  |  " .. tostring(sectionLabel or "Drops") }
		if avatarUrl then
			author.icon_url = avatarUrl
			footer.icon_url = avatarUrl
		end
		return author, footer
	end

	function App.sendDiscordWebhook(payload)
		local url = tostring(App.State.WebhookUrl or ""):match("^%s*(.-)%s*$")
		if not isValidWebhookUrl(url) then
			setWebhookStatus("Invalid webhook URL.")
			return false, "invalid_url"
		end
		local reqFn = getHttpRequestFn()
		if not reqFn then
			setWebhookStatus("Executor HTTP request unavailable.")
			return false, "no_http"
		end
		local okEnc, body = pcall(function() return HttpService:JSONEncode(payload) end)
		if not okEnc or not body then return false, "encode_error" end
		local okReq, resp = pcall(reqFn, {
			Url = url,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = body,
		})
		if not okReq then
			setWebhookStatus("Webhook error: " .. tostring(resp))
			return false, tostring(resp)
		end
		local code = type(resp) == "table" and tonumber(resp.StatusCode or resp.status) or 200
		if code and code >= 200 and code < 300 then
			return true, code
		end
		setWebhookStatus("HTTP " .. tostring(code or "error"))
		return false, code
	end

	function App.testDiscordWebhook()
		local url = tostring(App.State.WebhookUrl or ""):match("^%s*(.-)%s*$")
		if not isValidWebhookUrl(url) then
			setWebhookStatus("Enter a valid Discord webhook URL first.")
			return
		end
		setWebhookStatus("Sending test...")
		task.spawn(function()
			local playerName = tostring(LocalPlayer and LocalPlayer.Name or "Player")
			local avatarUrl = getPlayerAvatarUrl()
			local author, footer = buildEmbedAuthorFooter(playerName, avatarUrl, "Connection Test")
			local embed = {
				author = author,
				title = "📡 Webhook Connected!",
				description = "**Zyro Hub** notifications are active for **" .. playerName .. "**.\n> Drops will include item icons, rarity colors, source, and stats.",
				color = 0x38BDF8,
				fields = {
					{ name = "✨ Status", value = "`Online`", inline = true },
					{ name = "🖼️ Icons", value = "`Enabled`", inline = true },
					{ name = "👤 Player", value = "`" .. playerName .. "`", inline = true },
				},
				footer = footer,
				timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
			}
			if avatarUrl then
				embed.thumbnail = { url = avatarUrl }
			end
			local ok, res = App.sendDiscordWebhook({
				username = "Zyro Hub",
				embeds = { embed },
			})
			if ok then
				setWebhookStatus("Test sent! (HTTP " .. tostring(res) .. ")")
			end
		end)
	end

	function App.resetWebhookBaseline()
		App.webhookBaseline = { pet = nil, aura = nil, exclusiveEgg = nil, url = tostring(App.State.WebhookUrl or "") }
	end

	function App.formatEggSourceName(raw)
		local s = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if s == "" then return "" end
		local low = string.lower(s)
		if string.sub(low, -3) ~= "egg" and string.sub(low, -4) ~= "eggs" then
			s = s .. " Egg"
		end
		return s
	end

	function App.recordWebhookSource(kind, label, ttlSec, rawId)
		if type(label) ~= "string" or label == "" then return nil end
		App.webhookSources = App.webhookSources or {}
		local now = os.clock()
		local ttl = tonumber(ttlSec) or 2.5
		local kStr = tostring(kind or "other")
		local recKey = kStr .. ":" .. string.lower(label)
		local rec = {
			key = recKey,
			kind = kStr,
			label = label,
			rawId = rawId and tostring(rawId) or nil,
			at = now,
			expiresAt = now + ttl,
		}
		App.webhookSources[recKey] = rec
		return rec
	end

	function App.flushWebhookNow()
		if not App.State or not App.State.Running then return end
		if not App.executeWebhookMonitorTick or App._webhookTickBusy then return end
		local url = tostring(App.State.WebhookUrl or ""):match("^%s*(.-)%s*$")
		if not isValidWebhookUrl(url) then return end
		if not (App.State.WebhookPetsEnabled or App.State.WebhookAurasEnabled or App.State.WebhookExclusiveEggsEnabled) then return end
		pcall(App.executeWebhookMonitorTick)
	end

	function App.flushWebhookSource(kind, label, ttlSec, rawId, expireAfterFlush)
		local rec = App.recordWebhookSource(kind, label, ttlSec or 2.0, rawId)
		if not rec then return nil end
		task.delay(0.14, function()
			if App.State and App.State.Running and App.executeWebhookMonitorTick then
				pcall(App.executeWebhookMonitorTick)
			end
			if expireAfterFlush then
				local cur = App.webhookSources and App.webhookSources[rec.key]
				if cur == rec then
					rec.expiresAt = 0
				end
			end
		end)
		return rec
	end

	local function getRecentWebhookSource(kind, now)
		local srcs = App.webhookSources
		if type(srcs) ~= "table" then return nil end
		local t = now or os.clock()
		local best = nil
		for k, rec in pairs(srcs) do
			if type(rec) == "table" and rec.kind == kind and type(rec.label) == "string" and rec.label ~= "" and t <= (tonumber(rec.expiresAt) or 0) then
				if not best or (tonumber(rec.at) or 0) > (tonumber(best.at) or 0) then
					best = rec
				end
			end
		end
		return best
	end

	local function formatSourceIdentifier(raw)
		local s = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if s == "" then return nil end
		s = s:gsub("([a-z0-9])([A-Z])", "%1 %2"):gsub("_", " ")
		s = s:gsub("%s+", " ")
		s = s:gsub("(%a)([%w']*)", function(a, b) return string.upper(a) .. b end)
		return s
	end

	local function hasRobuxEggMeta(entry)
		if type(entry) ~= "table" then return false end
		if entry.productId ~= nil or entry.devProductId ~= nil or entry.gamepassId ~= nil or entry.passId ~= nil then
			return true
		end
		if (tonumber(entry.robux) or 0) > 0 or (tonumber(entry.robuxPrice) or 0) > 0 or (tonumber(entry.priceInRobux) or 0) > 0 then
			return true
		end
		if type(entry.products) == "table" and next(entry.products) ~= nil then
			return true
		end
		if type(entry.currency) == "string" and string.lower(entry.currency) == "robux" then
			return true
		end
		return false
	end

	local function isF2PExclusiveEgg(rawKey, cfg, dispName, dirs)
		local lowKey = string.lower(tostring(rawKey or ""))
		local lowName = string.lower(tostring(dispName or ""))
		if string.find(lowKey, "reindeer", 1, true) ~= nil or string.find(lowName, "reindeer", 1, true) ~= nil
			or string.find(lowKey, "f2p", 1, true) ~= nil or string.find(lowName, "f2p", 1, true) ~= nil then
			return true
		end
		if type(cfg) == "table" then
			if cfg.isFreeToPlay == true or cfg.isFreeToPlayEgg == true
				or cfg.f2p == true or cfg.isF2P == true or cfg.free == true or cfg.isFree == true then
				return true
			end
			if type(cfg.currency) == "string" and cfg.currency ~= "" and string.lower(cfg.currency) ~= "robux" then
				return true
			end
			if dirs and dirs.hasExclusiveRobuxMeta == true and not hasRobuxEggMeta(cfg) then
				return true
			end
		end
		return false
	end

	local function findCfgAndKeyInDir(dir, keyName)
		if type(dir) ~= "table" or type(keyName) ~= "string" or keyName == "" then return nil, nil end
		if type(dir[keyName]) == "table" then return dir[keyName], keyName end
		local low = string.lower(keyName)
		for k, v in pairs(dir) do
			if type(v) == "table" and (string.lower(tostring(k)) == low or string.lower(tostring(v.name or "")) == low) then
				return v, tostring(k)
			end
		end
		return nil, nil
	end

	local function normChanceMeta(dropAmt, dropTier, dropShiny)
		local amt = math.max(1, math.floor(tonumber(dropAmt) or 1))
		local tier = tonumber(dropTier)
		if tier ~= nil then tier = math.max(1, math.floor(tier)) end
		local shiny = (dropShiny == true)
		return amt, tier, shiny
	end

	local function isGuaranteedToken(v)
		return type(v) == "string" and string.lower(v) == "guaranteed"
	end

	local function addPetToSourceIndex(indexMap, petKey, sourceLabel, sourceKey, chanceVal, dropAmt, dropTier, dropShiny)
		if type(petKey) ~= "string" or petKey == "" or type(sourceLabel) ~= "string" or sourceLabel == "" then return end
		local amt, tier, shiny = normChanceMeta(dropAmt, dropTier, dropShiny)
		local keys = { petKey, string.lower(petKey) }
		for _, k in ipairs(keys) do
			indexMap[k] = indexMap[k] or {}
			local found = nil
			for _, existing in ipairs(indexMap[k]) do
				if existing.label == sourceLabel and (existing.amount or 1) == amt and existing.tier == tier and (existing.shiny == true) == shiny then
					found = existing
					break
				end
			end
			if found then
				if chanceVal ~= nil and (found.chance == nil or (isGuaranteedToken(found.chance) and not isGuaranteedToken(chanceVal))) then
					found.chance = chanceVal
				end
			else
				table.insert(indexMap[k], {
					label = sourceLabel,
					key = tostring(sourceKey or ""),
					chance = chanceVal,
					amount = amt,
					tier = tier,
					shiny = shiny,
				})
			end
		end
	end

	local function addSourceDropChance(sourceDrops, sourceLabel, itemKey, pctVal, dropAmt, dropTier, dropShiny)
		if type(sourceDrops) ~= "table" or type(sourceLabel) ~= "string" or sourceLabel == "" then return end
		if type(itemKey) ~= "string" or itemKey == "" or pctVal == nil then return end
		local amt, tier, shiny = normChanceMeta(dropAmt, dropTier, dropShiny)
		local sLow = string.lower(sourceLabel)
		sourceDrops[sLow] = sourceDrops[sLow] or {}
		local bucket = sourceDrops[sLow]
		local keys = { itemKey, string.lower(itemKey) }
		for _, k in ipairs(keys) do
			if type(bucket[k]) ~= "table" then
				bucket[k] = {}
			end
			local list = bucket[k]
			local found = nil
			for _, rec in ipairs(list) do
				if (rec.amount or 1) == amt and rec.tier == tier and (rec.shiny == true) == shiny then
					found = rec
					break
				end
			end
			if found then
				if found.chance == nil or (isGuaranteedToken(found.chance) and not isGuaranteedToken(pctVal)) then
					found.chance = pctVal
				end
			else
				table.insert(list, {
					chance = pctVal,
					amount = amt,
					tier = tier,
					shiny = shiny,
				})
			end
		end
	end

	local function isItemWrapperObj(tbl)
		if type(tbl) ~= "table" then return false end
		return type(tbl.getName) == "function" or type(tbl.getClass) == "function"
	end

	local function readItemWrapperMeta(obj)
		if type(obj) == "string" then
			return obj ~= "" and obj or nil, nil, 1, nil, false
		end
		if type(obj) ~= "table" then return nil, nil, 1, nil, false end
		local nm, cls, amt, tier, shiny = nil, nil, nil, nil, false
		if type(obj.getName) == "function" then
			local okN, n = pcall(obj.getName, obj)
			if okN and type(n) == "string" and n ~= "" then nm = n end
		end
		if type(obj.getClass) == "function" then
			local okC, c = pcall(obj.getClass, obj)
			if okC and type(c) == "string" and c ~= "" then cls = c end
		end
		if type(obj.getAmount) == "function" then
			local okA, a = pcall(obj.getAmount, obj)
			if okA and tonumber(a) and isFiniteNum(tonumber(a)) then amt = tonumber(a) end
		end
		if type(obj.getTier) == "function" then
			local okT, t = pcall(obj.getTier, obj)
			if okT and tonumber(t) and isFiniteNum(tonumber(t)) then tier = tonumber(t) end
		end
		if type(obj.isShiny) == "function" then
			local okS, s = pcall(obj.isShiny, obj)
			if okS and s == true then shiny = true end
		end
		if not nm then
			for _, f in ipairs({ "name", "nm", "id", "itemName", "petId", "pet", "aura", "egg" }) do
				local v = obj[f]
				if type(v) == "string" and v ~= "" then nm = v; break end
			end
			if not nm and type(obj[1]) == "string" and obj[1] ~= "" then
				nm = obj[1]
			end
		end
		if not cls then
			for _, f in ipairs({ "class", "cl", "itemClass", "rewardType", "itemType", "category", "kind", "type" }) do
				local v = obj[f]
				if type(v) == "string" and v ~= "" then cls = v; break end
			end
		end
		if amt == nil then
			local rawAm = tonumber(obj.am or obj.amount or obj.amt)
			if rawAm and isFiniteNum(rawAm) and rawAm > 0 then amt = rawAm end
		end
		if tier == nil then
			local rawTi = tonumber(obj.ti or obj.tier)
			if rawTi and isFiniteNum(rawTi) and rawTi >= 1 then tier = rawTi end
		end
		if not shiny and (obj.sh == true or obj.shiny == true) then
			shiny = true
		end
		return nm, cls, math.max(1, math.floor(amt or 1)), tier and math.max(1, math.floor(tier)) or nil, shiny
	end

	local SKIP_REWARD_META_KEYS = {
		cost = true, price = true, prices = true, currency = true, cooldown = true, resettime = true,
		pilereesettime = true, pileresettime = true, giftsinpile = true, layoutorder = true,
		order = true, icon = true, iconsize = true, image = true, imagesize = true, color = true,
		desc = true, description = true, title = true, name = true, names = true, required = true,
		requiredmap = true, requiredupgrade = true, level = true, max = true, min = true,
		amount = true, amt = true, tier = true, shiny = true, golden = true, rainbow = true,
		tickets = true, robux = true, robuxprice = true, priceinrobux = true, productid = true,
		devproductid = true, gamepassid = true, passid = true, world = true, map = true,
		mapid = true, hatchtime = true, hatchspeed = true, secretchance = true, mythicchance = true,
		luck = true, multi = true, multiplier = true, maxlevel = true, duration = true,
		requiredegg = true, exclusiveeggchance = true, exclusivechance = true, disabled = true,
		hidden = true, rotation = true, stock = true, perplayer = true, rewardamount = true,
		day = true, candypergift = true, itemspergift = true, giftsperdelivery = true,
		textgradient = true, backgroundgradient = true, getvalue = true, getdescription = true,
		getprogress = true, geteggs = true,
	}

	local function extractDropEntryInfo(entry, keyHint, siblingChancesTbl, allowKeyHintAsName)
		if allowKeyHintAsName == nil then allowKeyHintAsName = true end
		if type(entry) == "string" and entry ~= "" then
			local ch = siblingChancesTbl and (siblingChancesTbl[entry] or siblingChancesTbl[keyHint]) or nil
			local chNum = tonumber(ch)
			return entry, nil, chNum, false, false, 1, nil, false
		elseif type(entry) == "number" and type(keyHint) == "string" and keyHint ~= "" then
			if SKIP_REWARD_META_KEYS[string.lower(keyHint)] then return nil end
			return keyHint, nil, entry, false, false, 1, nil, false
		elseif type(entry) ~= "table" then
			return nil
		end

		local itemName, itemClass, itemAmt, itemTier, itemShiny = nil, nil, 1, nil, false
		if isItemWrapperObj(entry) then
			itemName, itemClass, itemAmt, itemTier, itemShiny = readItemWrapperMeta(entry)
		else
			local foundWrapped = false
			for _, f in ipairs({ "item", "reward", "drop", "prize", "pet", "aura", "egg", "exclusiveEgg", "value", "data" }) do
				if entry[f] ~= nil then
					local nm, cls, am, ti, sh = readItemWrapperMeta(entry[f])
					if nm then
						itemName = nm
						itemClass = itemClass or cls
						itemAmt = am or 1
						itemTier = ti
						itemShiny = (sh == true)
						foundWrapped = true
						if (f == "pet" or f == "aura" or f == "egg" or f == "exclusiveEgg") and not itemClass then
							itemClass = f
						end
						break
					end
				end
			end
			if not itemName then
				for _, f in ipairs({ "petId", "auraId", "eggId", "itemName", "rewardName", "name", "nm", "id" }) do
					local v = entry[f]
					if type(v) == "string" and v ~= "" then itemName = v; break end
				end
			end
			if not itemName and entry[1] ~= nil and (type(entry[1]) == "string" or isItemWrapperObj(entry[1])) then
				local nm, cls, am, ti, sh = readItemWrapperMeta(entry[1])
				if nm then
					itemName = nm
					itemClass = itemClass or cls
					itemAmt = am or 1
					itemTier = ti
					itemShiny = (sh == true)
					foundWrapped = true
				end
			end
			if not foundWrapped then
				local eAmt = tonumber(entry.amount or entry.amt or entry.am)
				if eAmt and isFiniteNum(eAmt) and eAmt > 0 then itemAmt = math.max(1, math.floor(eAmt)) end
				local eTier = tonumber(entry.tier or entry.ti)
				if eTier and isFiniteNum(eTier) and eTier >= 1 then itemTier = math.max(1, math.floor(eTier)) end
				if entry.shiny == true or entry.sh == true then itemShiny = true end
			else
				if entry.amount ~= nil or entry.amt ~= nil then
					local eAmt = tonumber(entry.amount or entry.amt)
					if eAmt and isFiniteNum(eAmt) and eAmt > 0 and itemAmt <= 1 then itemAmt = math.max(1, math.floor(eAmt)) end
				end
				if itemTier == nil and tonumber(entry.tier or entry.ti) then
					itemTier = math.max(1, math.floor(tonumber(entry.tier or entry.ti)))
				end
				if not itemShiny and (entry.shiny == true or entry.sh == true) then
					itemShiny = true
				end
			end
			if not itemClass then
				for _, f in ipairs({ "class", "cl", "itemClass", "rewardType", "itemType", "category", "kind", "type" }) do
					local v = entry[f]
					if type(v) == "string" and v ~= "" then itemClass = v; break end
				end
			end
			if not itemName and allowKeyHintAsName and type(keyHint) == "string" and keyHint ~= "" and not SKIP_REWARD_META_KEYS[string.lower(keyHint)] then
				itemName = keyHint
			end
		end

		if not itemName then return nil end

		local rawVal, isWeight, isOneIn = nil, false, false
		for _, f in ipairs({ "chance", "dropChance", "odds", "percent", "percentage", "probability", "prob", "rate", "hatchChance", "rarityChance", "winChance", "rollChance" }) do
			local n = tonumber(entry[f])
			if n and isFiniteNum(n) and n > 0 then
				rawVal = n
				break
			end
		end
		if rawVal == nil then
			for _, f in ipairs({ "oneIn", "rarityOneIn" }) do
				local n = tonumber(entry[f])
				if n and isFiniteNum(n) and n > 0 then
					rawVal = n
					isOneIn = true
					break
				end
			end
		end
		if rawVal == nil then
			for _, f in ipairs({ "weight", "w", "dropWeight", "tickets", "shares" }) do
				local n = tonumber(entry[f])
				if n and isFiniteNum(n) and n > 0 then
					rawVal = n
					isWeight = true
					break
				end
			end
		end
		if rawVal == nil and type(entry[2]) == "number" and isFiniteNum(entry[2]) and entry[2] > 0 then
			rawVal = entry[2]
		end
		if rawVal == nil and siblingChancesTbl and itemName then
			local sc = tonumber(siblingChancesTbl[itemName] or siblingChancesTbl[string.lower(itemName)] or (keyHint and siblingChancesTbl[keyHint]))
			if sc and isFiniteNum(sc) and sc > 0 then
				rawVal = sc
			end
		end

		return itemName, itemClass, rawVal, isWeight, isOneIn, itemAmt, itemTier, itemShiny
	end

	local function registerPoolEntry(dirs, sourceLabel, sourceKey, itemName, itemClass, pctVal, dropAmt, dropTier, dropShiny)
		if type(itemName) ~= "string" or itemName == "" then return end
		local clsLow = string.lower(tostring(itemClass or ""))
		addSourceDropChance(dirs.sourceDrops, sourceLabel, itemName, pctVal, dropAmt, dropTier, dropShiny)

		local isExplicitPet = (clsLow == "pet" or clsLow == "pets")
		local isExplicitAura = (clsLow == "aura" or clsLow == "auras")
		local isExplicitExEgg = (clsLow == "exclusiveegg" or clsLow == "exclusiveeggs" or clsLow == "egg")
		local isOtherNonDrop = (clsLow ~= "" and not isExplicitPet and not isExplicitAura and not isExplicitExEgg)
		if isOtherNonDrop then
			return
		end

		local petCfg, petKey = findCfgAndKeyInDir(dirs.pet, itemName)
		local auraCfg, auraKey = findCfgAndKeyInDir(dirs.aura, itemName)
		local exCfg, exKey = findCfgAndKeyInDir(dirs.exclusiveEgg, itemName)

		if isExplicitAura or (not isExplicitPet and not isExplicitExEgg and auraCfg and not petCfg) then
			local kUse = auraKey or itemName
			addSourceDropChance(dirs.sourceDrops, sourceLabel, kUse, pctVal, dropAmt, dropTier, dropShiny)
			if auraCfg and type(auraCfg.name) == "string" and auraCfg.name ~= "" then
				addSourceDropChance(dirs.sourceDrops, sourceLabel, auraCfg.name, pctVal, dropAmt, dropTier, dropShiny)
			end
			addPetToSourceIndex(dirs.auraToSources, kUse, sourceLabel, sourceKey, pctVal, dropAmt, dropTier, dropShiny)
			if auraCfg and type(auraCfg.name) == "string" and auraCfg.name ~= "" then
				addPetToSourceIndex(dirs.auraToSources, auraCfg.name, sourceLabel, sourceKey, pctVal, dropAmt, dropTier, dropShiny)
			end
		elseif isExplicitExEgg or (not isExplicitPet and not isExplicitAura and exCfg and not petCfg) then
			local kUse = exKey or itemName
			addSourceDropChance(dirs.sourceDrops, sourceLabel, kUse, pctVal, dropAmt, dropTier, dropShiny)
			if exCfg and type(exCfg.name) == "string" and exCfg.name ~= "" then
				addSourceDropChance(dirs.sourceDrops, sourceLabel, exCfg.name, pctVal, dropAmt, dropTier, dropShiny)
			end
			addPetToSourceIndex(dirs.itemToSources, kUse, sourceLabel, sourceKey, pctVal, dropAmt, dropTier, dropShiny)
			if exCfg and type(exCfg.name) == "string" and exCfg.name ~= "" then
				addPetToSourceIndex(dirs.itemToSources, exCfg.name, sourceLabel, sourceKey, pctVal, dropAmt, dropTier, dropShiny)
			end
		elseif isExplicitPet or petCfg then
			local kUse = petKey or itemName
			addSourceDropChance(dirs.sourceDrops, sourceLabel, kUse, pctVal, dropAmt, dropTier, dropShiny)
			if petCfg and type(petCfg.name) == "string" and petCfg.name ~= "" then
				addSourceDropChance(dirs.sourceDrops, sourceLabel, petCfg.name, pctVal, dropAmt, dropTier, dropShiny)
			end
			addPetToSourceIndex(dirs.petToSources, kUse, sourceLabel, sourceKey, pctVal, dropAmt, dropTier, dropShiny)
			if petCfg and type(petCfg.name) == "string" and petCfg.name ~= "" then
				addPetToSourceIndex(dirs.petToSources, petCfg.name, sourceLabel, sourceKey, pctVal, dropAmt, dropTier, dropShiny)
			end
		else
			addPetToSourceIndex(dirs.itemToSources, itemName, sourceLabel, sourceKey, pctVal, dropAmt, dropTier, dropShiny)
		end
	end

	local function indexRewardPool(dirs, poolTbl, sourceLabel, sourceKey, siblingChancesTbl, extraLabel)
		if type(poolTbl) ~= "table" or isItemWrapperObj(poolTbl) then return 0 end
		local parsed = {}
		local totalWeight = 0
		local totalChance = 0
		local hasWeight = false

		for k, v in pairs(poolTbl) do
			local itemName, itemClass, rawVal, isWeight, isOneIn, itemAmt, itemTier, itemShiny = extractDropEntryInfo(v, k, siblingChancesTbl, type(k) == "string")
			if itemName then
				table.insert(parsed, {
					name = itemName,
					class = itemClass,
					rawVal = rawVal,
					isWeight = isWeight,
					isOneIn = isOneIn,
					amount = itemAmt,
					tier = itemTier,
					shiny = itemShiny,
				})
				if rawVal and rawVal > 0 then
					if isWeight then
						hasWeight = true
						totalWeight = totalWeight + rawVal
					elseif not isOneIn then
						totalChance = totalChance + rawVal
					end
				end
			end
		end

		if #parsed == 0 then return 0 end
		for _, rec in ipairs(parsed) do
			local pct = nil
			if rec.rawVal and rec.rawVal > 0 then
				if rec.isOneIn then
					pct = 100 / rec.rawVal
				elseif rec.isWeight then
					if totalWeight > 0 then
						pct = (rec.rawVal / totalWeight) * 100
					end
				elseif hasWeight and totalWeight > 0 and rec.rawVal <= totalWeight then
					pct = (rec.rawVal / totalWeight) * 100
				elseif totalChance > 105 then
					pct = (rec.rawVal / totalChance) * 100
				else
					pct = rec.rawVal
				end
			end
			registerPoolEntry(dirs, sourceLabel, sourceKey, rec.name, rec.class, pct, rec.amount, rec.tier, rec.shiny)
			if extraLabel and extraLabel ~= "" and extraLabel ~= sourceLabel then
				registerPoolEntry(dirs, extraLabel, sourceKey, rec.name, rec.class, pct, rec.amount, rec.tier, rec.shiny)
			end
		end
		return #parsed
	end

	local POOL_CONTAINER_FIELDS = {
		"pets", "petList", "pool", "chances", "rewards", "items", "list", "drops",
		"slots", "slices", "segments", "prizes", "loot",
	}

	local TRANSPARENT_SUBKEYS = {
		rewards = true, drops = true, items = true, chances = true, pool = true,
		pets = true, petlist = true, list = true, tiers = true, levels = true,
		stages = true, free = true, paid = true, premium = true, slices = true,
		slots = true, segments = true, prizes = true, loot = true, data = true,
	}

	local function deriveChildSourceLabel(parentLabel, parentKey, childKey, childTbl)
		local pLbl = tostring(parentLabel or "")
		local pLow = string.lower(pLbl)
		if type(childKey) == "number" then
			if type(childTbl) == "table" and type(childTbl.name) == "string" and childTbl.name ~= "" then
				if pLow == "achievements" then
					return pLbl, tostring(parentKey or childKey)
				end
				return childTbl.name, tostring(childKey)
			end
			if pLow == "playtime rewards" then
				return "Playtime Rewards (Tier " .. tostring(childKey) .. ")", tostring(childKey)
			end
			return pLbl, tostring(parentKey or childKey)
		end
		local ck = tostring(childKey or "")
		local ckLow = string.lower(ck)
		if ckLow == "" or TRANSPARENT_SUBKEYS[ckLow] then
			return pLbl, tostring(parentKey or ck)
		end
		if ckLow == "normal" or ckLow == "regular" or ckLow == "default" or ckLow == "basic" or ckLow == "standard" then
			if pLbl ~= "" and not string.find(pLbl, "%(") then
				return pLbl .. " (Normal)", ck
			end
			return pLbl, ck
		elseif ckLow == "mega" or ckLow == "ultra" or ckLow == "easy" or ckLow == "medium" or ckLow == "hard" or ckLow == "extreme" or ckLow == "impossible" then
			local mCap = formatSourceIdentifier(ck) or ck
			if pLbl ~= "" and not string.find(pLbl, "%(") then
				return pLbl .. " (" .. mCap .. ")", ck
			end
			return pLbl, ck
		elseif string.find(ckLow, "ancient", 1, true) and (string.find(ckLow, "wheel", 1, true) or string.find(ckLow, "spin", 1, true) or string.find(pLow, "wheel", 1, true) or string.find(pLow, "spin", 1, true)) then
			if string.find(ckLow, "ultra", 1, true) then return "Ancient Wheel (Ultra)", ck end
			if string.find(ckLow, "mega", 1, true) then return "Ancient Wheel (Mega)", ck end
			return "Ancient Wheel (Normal)", ck
		elseif string.find(ckLow, "winter", 1, true) and string.find(ckLow, "reward", 1, true) then
			return "Winter Rewards", ck
		elseif string.find(ckLow, "delivery", 1, true) then
			return "Christmas Delivery", ck
		elseif string.find(pLow, "mini chest", 1, true) then
			return pLbl, ck
		elseif string.find(pLow, "chest", 1, true) then
			local nm = (type(childTbl) == "table" and type(childTbl.name) == "string" and childTbl.name ~= "") and childTbl.name or (formatSourceIdentifier(ck) or ck)
			if string.sub(string.lower(nm), -5) ~= "chest" then nm = nm .. " Chest" end
			return nm, ck
		elseif string.find(pLow, "box", 1, true) then
			local nm = (type(childTbl) == "table" and type(childTbl.name) == "string" and childTbl.name ~= "") and childTbl.name or (formatSourceIdentifier(ck) or ck)
			return nm, ck
		end
		if type(childTbl) == "table" and type(childTbl.name) == "string" and childTbl.name ~= "" then
			return childTbl.name, ck
		end
		return (pLbl ~= "" and pLbl or (formatSourceIdentifier(ck) or ck)), ck
	end

	local function indexRewardContainer(dirs, container, sourceLabel, sourceKey, depth, seenTables, extraLabel)
		if type(container) ~= "table" or isItemWrapperObj(container) then return end
		depth = depth or 1
		if depth > 4 then return end
		seenTables = seenTables or {}
		if seenTables[container] then return end
		seenTables[container] = true

		-- MiniChests.txt entries have { names = {...}, rewards = {...} }
		if string.lower(tostring(sourceLabel or "")) == "mini chest" and type(container.names) == "table" and type(container.rewards) == "table" then
			indexRewardPool(dirs, container.rewards, "Mini Chest", sourceKey, nil)
			for _, mcNm in ipairs(container.names) do
				if type(mcNm) == "string" and mcNm ~= "" then
					local mcLbl = mcNm
					if not string.find(string.lower(mcLbl), "chest", 1, true) then
						mcLbl = mcLbl .. " Mini Chest"
					end
					indexRewardPool(dirs, container.rewards, mcLbl, mcNm, nil)
				end
			end
			return
		end

		local chancesTbl = type(container.chances) == "table" and container.chances or nil
		local indexedField = {}
		for _, fieldName in ipairs(POOL_CONTAINER_FIELDS) do
			local sub = container[fieldName]
			if type(sub) == "table" and not isItemWrapperObj(sub) then
				indexedField[fieldName] = true
				local count = indexRewardPool(dirs, sub, sourceLabel, sourceKey, chancesTbl, extraLabel)
				if count == 0 then
					for k, v in pairs(sub) do
						if type(v) == "table" and not isItemWrapperObj(v) and (type(k) == "string" or type(k) == "number") then
							local cLbl, cKey = deriveChildSourceLabel(sourceLabel, sourceKey, k, v)
							local cExtra = (string.lower(sourceLabel) == "playtime rewards" and type(k) == "number") and "Playtime Rewards" or extraLabel
							indexRewardContainer(dirs, v, cLbl, cKey, depth + 1, seenTables, cExtra)
						end
					end
				end
			end
		end

		-- Only treat the container itself as a single reward entry if it actually has an item/reward field (never hallucinate from keyHint!)
		local selfName, selfCls, selfRaw, selfIsW, selfIsO, selfAmt, selfTier, selfShiny = extractDropEntryInfo(container, nil, chancesTbl, false)
		if selfName and not (container.rewards or container.items or container.pets or container.pool or container.list or container.drops) then
			local pct = nil
			if selfRaw and selfRaw > 0 then
				pct = selfIsO and (100 / selfRaw) or selfRaw
			end
			registerPoolEntry(dirs, sourceLabel, sourceKey, selfName, selfCls, pct, selfAmt, selfTier, selfShiny)
			if extraLabel and extraLabel ~= "" and extraLabel ~= sourceLabel then
				registerPoolEntry(dirs, extraLabel, sourceKey, selfName, selfCls, pct, selfAmt, selfTier, selfShiny)
			end
			return
		end

		local arrCount = indexRewardPool(dirs, container, sourceLabel, sourceKey, chancesTbl, extraLabel)
		if arrCount == 0 or depth <= 2 then
			for k, v in pairs(container) do
				local isValidKey = (type(k) == "string" and not indexedField[k] and not SKIP_REWARD_META_KEYS[string.lower(k)]) or type(k) == "number"
				if isValidKey and type(v) == "table" and not isItemWrapperObj(v) then
					local entryNm = extractDropEntryInfo(v, nil, chancesTbl, false)
					local hasSubPool = (type(v.rewards) == "table" or type(v.items) == "table" or type(v.list) == "table" or type(v.drops) == "table" or type(v.pool) == "table" or type(v.pets) == "table")
					if not entryNm or hasSubPool then
						local cLbl, cKey = deriveChildSourceLabel(sourceLabel, sourceKey, k, v)
						local cExtra = (string.lower(sourceLabel) == "playtime rewards" and type(k) == "number") and "Playtime Rewards" or extraLabel
						indexRewardContainer(dirs, v, cLbl, cKey, depth + 1, seenTables, cExtra)
					end
				end
			end
		end
	end

	local function indexContainerPets(indexMap, container, sourceLabel, sourceKey)
		if type(container) ~= "table" then return end
		local chancesTbl = type(container.chances) == "table" and container.chances or nil
		for _, fieldName in ipairs({ "pets", "petList", "pool", "chances", "rewards", "items", "list", "drops" }) do
			local sub = container[fieldName]
			if type(sub) == "table" then
				for k, v in pairs(sub) do
					if type(v) == "string" and v ~= "" then
						local ch = chancesTbl and (chancesTbl[v] or chancesTbl[k]) or nil
						addPetToSourceIndex(indexMap, v, sourceLabel, sourceKey, ch, 1, nil, false)
					elseif type(v) == "number" and type(k) == "string" and k ~= "" then
						addPetToSourceIndex(indexMap, k, sourceLabel, sourceKey, v, 1, nil, false)
					elseif type(v) == "table" then
						local pName, _, ch, _, _, am, ti, sh = extractDropEntryInfo(v, k, chancesTbl, type(k) == "string")
						if type(pName) == "string" and pName ~= "" then
							addPetToSourceIndex(indexMap, pName, sourceLabel, sourceKey, ch, am, ti, sh)
						end
					elseif type(k) == "string" and k ~= "" then
						local ch = chancesTbl and chancesTbl[k] or nil
						addPetToSourceIndex(indexMap, k, sourceLabel, sourceKey, ch, 1, nil, false)
					end
				end
			end
		end
	end

	local function classifySharedListModuleLabel(mod)
		local fullLow = string.lower(mod:GetFullName())
		local name = mod.Name
		local nameLow = string.lower(name)
		if string.find(fullLow, "ancient", 1, true) and (string.find(fullLow, "wheel", 1, true) or string.find(fullLow, "spin", 1, true)) then
			if string.find(fullLow, "ultra", 1, true) then return "Ancient Wheel (Ultra)" end
			if string.find(fullLow, "mega", 1, true) then return "Ancient Wheel (Mega)" end
			return "Ancient Wheel (Normal)"
		end
		if string.find(nameLow, "globalitemreward", 1, true) then return "Global Item Rewards" end
		if string.find(nameLow, "winterreward", 1, true) then return "Winter Rewards" end
		if string.find(nameLow, "deliveryreward", 1, true) then return "Christmas Delivery" end
		if string.find(nameLow, "snowmanlevelreward", 1, true) then return "Snowman Level Rewards" end
		if string.find(nameLow, "christmasclassesrandomreward", 1, true) then return "Christmas Classes" end
		if string.find(nameLow, "snowballmachine", 1, true) then return "Snowball Machine" end
		if string.find(nameLow, "stocking", 1, true) then return "Stocking" end
		if string.find(nameLow, "adventcalendar", 1, true) then return "Advent Calendar" end
		if string.find(nameLow, "christmasprestige", 1, true) then return "Christmas Prestige" end
		if string.find(nameLow, "christmastree", 1, true) then return "Christmas Tree" end
		if string.find(nameLow, "santapass", 1, true) then return "Santa Pass" end
		if string.find(nameLow, "wintersupremealtar", 1, true) then return "Winter Supreme Altar" end
		if string.find(nameLow, "playtimereward", 1, true) then return "Playtime Rewards" end
		if string.find(nameLow, "ancientreward", 1, true) then return "Ancient Rewards" end
		if string.find(nameLow, "achievement", 1, true) then return "Achievements" end
		if string.find(nameLow, "pinatareward", 1, true) then return "Pinata" end
		if string.find(fullLow, "dungeon", 1, true) then
			if string.find(nameLow, "chest", 1, true) then return "Dungeon Chest" end
			if string.find(nameLow, "merchant", 1, true) then return "Dungeon Merchant" end
			return "Dungeon"
		end
		if string.find(fullLow, "supply", 1, true) then return "Supply Drop" end
		if string.find(fullLow, "circus", 1, true) then return "Circus Minigame" end
		if string.find(fullLow, "frozen", 1, true) and (string.find(fullLow, "treasure", 1, true) or string.find(fullLow, "reward", 1, true) or string.find(fullLow, "minigame", 1, true)) then
			return "Frozen Treasure"
		end
		if string.find(fullLow, "carnival", 1, true) then return "Carnival Minigame" end
		if nameLow == "minichests" or string.find(nameLow, "minichest", 1, true) then
			return "Mini Chest"
		end
		if nameLow == "chests" or string.find(nameLow, "chest", 1, true) then
			return "Chest"
		end
		if nameLow == "boxes" or string.find(fullLow, "%.boxes", 1, true) then
			return "Box"
		end
		if string.find(fullLow, "wheel", 1, true) or string.find(fullLow, "spin", 1, true) then
			return formatSourceIdentifier(name) or "Spin Wheel"
		end
		return formatSourceIdentifier(name) or name
	end

	local function shouldScanSharedListModule(mod, coreSkippedMap)
		if not mod or not mod:IsA("ModuleScript") then return false end
		if coreSkippedMap and coreSkippedMap[mod] then return false end
		local fullLow = string.lower(mod:GetFullName())
		local nameLow = string.lower(mod.Name)
		if string.find(fullLow, "%.pets%.pets$") or string.find(fullLow, "%.pets%.eggs$")
			or string.find(fullLow, "%.items%.auras$") or string.find(fullLow, "%.items%.exclusiveeggs$") then
			return false
		end
		if string.find(fullLow, "foreverpack", 1, true) or string.find(fullLow, "leaderboard", 1, true)
			or string.find(fullLow, "event250m", 1, true) or string.find(fullLow, "%.135m%.", 1, true)
			or string.find(fullLow, "%.200m%.", 1, true) or string.find(fullLow, "anniversary", 1, true)
			or string.find(fullLow, "adminwheel", 1, true) or string.find(fullLow, "boostwheel", 1, true)
			or string.find(fullLow, "clanbattle", 1, true) or string.find(fullLow, "новая папка", 1, true)
			or string.find(fullLow, "upgrade", 1, true) or string.find(fullLow, "quest", 1, true)
			or string.find(fullLow, "wintershop", 1, true) or string.find(fullLow, "building", 1, true)
			or string.find(fullLow, "potion", 1, true) or string.find(fullLow, "fruit", 1, true)
			or string.find(fullLow, "smoothie", 1, true) or string.find(fullLow, "fishdex", 1, true)
			or string.find(fullLow, "hitbox", 1, true) or string.find(fullLow, "settings", 1, true)
			or string.find(fullLow, "badge", 1, true) or string.find(fullLow, "title", 1, true)
			or string.find(fullLow, "petadventure", 1, true) or string.find(fullLow, "explorer", 1, true)
			or string.find(fullLow, "likereward", 1, true) or string.find(fullLow, "indexreward", 1, true) then
			return false
		end
		if string.find(fullLow, "boost", 1, true) and not string.find(fullLow, "wheel", 1, true) and not string.find(fullLow, "spin", 1, true) then
			return false
		end
		for _, kw in ipairs({
			"globalitemreward", "winterreward", "deliveryreward", "snowmanlevelreward",
			"christmasclassesrandomreward", "snowballmachine", "stocking", "adventcalendar",
			"christmasprestige", "christmastree", "santapass", "wintersupremealtar",
			"playtimereward", "ancientreward", "ancientwheel", "ancientmegawheel",
			"ancientultrawheel", "achievement", "circus", "carnival", "frozen", "pinata",
			"chests", "minichests", "boxes", "dungeon", "supply",
		}) do
			if string.find(nameLow, kw, 1, true) or (kw == "dungeon" and string.find(fullLow, "dungeon", 1, true)) then
				return true
			end
		end
		return false
	end

	local function getWebhookDirs()
		if not App.cachedWebhookDirs then
			local dirs = {
				petToSources = {},
				auraToSources = {},
				itemToSources = {},
				sourceDrops = {},
				hasExclusiveRobuxMeta = false,
			}
			local coreSkipped = {}
			pcall(function()
				local m = ReplicatedStorage.Shared.List.Pets.Pets
				coreSkipped[m] = true
				dirs.pet = App.sharedPetsDir or require(m)
			end)
			pcall(function()
				local m = ReplicatedStorage.Shared.List.Items.Auras
				coreSkipped[m] = true
				dirs.aura = App.sharedAuras or require(m)
			end)
			pcall(function()
				local m = ReplicatedStorage.Shared.List.Items.ExclusiveEggs
				coreSkipped[m] = true
				dirs.exclusiveEgg = require(m)
			end)
			pcall(function()
				local m = ReplicatedStorage.Shared.List.Pets.Eggs
				coreSkipped[m] = true
				dirs.egg = require(m)
			end)

			local petToSources = dirs.petToSources
			local itemToSources = dirs.itemToSources
			local EGG_POOL_FIELDS = { "pets", "petList", "pool", "chances", "rewards", "items", "list", "drops", "exclusiveEggs", "bonusDrops", "auras" }
			if type(dirs.egg) == "table" then
				for eggKey, eggCfg in pairs(dirs.egg) do
					if type(eggCfg) == "table" then
						local eggLbl = App.formatEggSourceName(eggCfg.name or eggKey)
						local eggChances = type(eggCfg.chances) == "table" and eggCfg.chances or nil
						indexContainerPets(petToSources, eggCfg, eggLbl, eggKey)
						for _, ef in ipairs(EGG_POOL_FIELDS) do
							if type(eggCfg[ef]) == "table" then
								indexRewardPool(dirs, eggCfg[ef], eggLbl, eggKey, eggChances)
							end
						end
						if type(eggCfg.exclusiveEgg) == "string" and eggCfg.exclusiveEgg ~= "" then
							local exCh = eggCfg.exclusiveEggChance or eggCfg.exclusiveChance
							addPetToSourceIndex(itemToSources, eggCfg.exclusiveEgg, eggLbl, eggKey, exCh, 1, nil, false)
							registerPoolEntry(dirs, eggLbl, eggKey, eggCfg.exclusiveEgg, "exclusiveEgg", tonumber(exCh), 1, nil, false)
						end
						for _, exField in ipairs({ "exclusiveEggs", "bonusDrops", "drops", "rewards", "items" }) do
							if type(eggCfg[exField]) == "table" then
								indexContainerPets(itemToSources, { [exField] = eggCfg[exField] }, eggLbl, eggKey)
							end
						end
					end
				end
			end
			local hasRobuxMeta = false
			if type(dirs.exclusiveEgg) == "table" then
				for exKey, exCfg in pairs(dirs.exclusiveEgg) do
					if type(exCfg) == "table" then
						if hasRobuxEggMeta(exCfg) then hasRobuxMeta = true end
						local exLbl = App.formatEggSourceName(exCfg.name or exKey)
						local exChances = type(exCfg.chances) == "table" and exCfg.chances or nil
						indexContainerPets(petToSources, exCfg, exLbl, exKey)
						for _, ef in ipairs(EGG_POOL_FIELDS) do
							if type(exCfg[ef]) == "table" then
								indexRewardPool(dirs, exCfg[ef], exLbl, exKey, exChances)
							end
						end
					end
				end
			end
			dirs.hasExclusiveRobuxMeta = hasRobuxMeta

			pcall(function()
				local shared = ReplicatedStorage:FindFirstChild("Shared")
				local listFolder = shared and shared:FindFirstChild("List")
				if not listFolder then return end
				for _, desc in ipairs(listFolder:GetDescendants()) do
					if shouldScanSharedListModule(desc, coreSkipped) then
						local okM, modTbl = pcall(require, desc)
						if okM and type(modTbl) == "table" then
							local baseLbl = classifySharedListModuleLabel(desc)
							indexRewardContainer(dirs, modTbl, baseLbl, desc.Name, 1, {})
						end
					end
				end
				local c26 = listFolder:FindFirstChild("Christmas2026")
				local wsMod = c26 and c26:FindFirstChild("WinterShop")
				if wsMod then
					local okWs, wsTbl = pcall(require, wsMod)
					if okWs and type(wsTbl) == "table" then
						for _, secName in ipairs({ "player", "global" }) do
							if type(wsTbl[secName]) == "table" then
								for itemId in pairs(wsTbl[secName]) do
									if type(itemId) == "string" and itemId ~= "" then
										addSourceDropChance(dirs.sourceDrops, "Winter Shop", itemId, "Guaranteed", 1, nil, false)
									end
								end
							end
						end
					end
				end
			end)

			App.cachedWebhookDirs = dirs
		end
		return App.cachedWebhookDirs
	end

	local function formatDropChance(rawChance, isAura)
		if rawChance == nil then return nil end
		local chNum = tonumber(rawChance)
		if not chNum and type(rawChance) == "string" then
			local cleaned = rawChance:gsub("%%", ""):gsub("^%s+", ""):gsub("%s+$", "")
			chNum = tonumber(cleaned)
			if not chNum and rawChance ~= "" then
				return rawChance
			end
		end
		if not chNum or not isFiniteNum(chNum) or chNum <= 0 then
			return nil
		end
		if chNum >= 100 then
			return "100%"
		end
		local oneIn = 100 / chNum
		if not isFiniteNum(oneIn) or oneIn <= 0 then
			return nil
		end
		if oneIn < 1 then
			oneIn = 1
		elseif oneIn >= 2 then
			local rnd = math.max(1, math.floor(oneIn + 0.5))
			if math.abs(oneIn - rnd) / oneIn < 1e-4 then
				oneIn = rnd
			end
		end
		local numStr = tostring(formatNum(oneIn))
		if numStr == "0" or numStr == "" then
			numStr = string.format("%.2e", oneIn)
		end
		local oneInStr = "1 in " .. numStr
		if isAura or chNum < 0.01 then
			return oneInStr
		end
		local pctStr = string.format("%.2f", chNum):gsub("%.?0+$", "") .. "%"
		return pctStr .. " (" .. oneInStr .. ")"
	end

	local function extractCfgChance(cfg)
		if type(cfg) ~= "table" then return nil end
		return cfg.chance or cfg.dropChance or cfg.odds or cfg.percent or cfg.probability or cfg.hatchChance or cfg.rarityChance
	end

	local function getSourceLabelVariants(srcLow)
		local out = {}
		local seen = {}
		local function addV(s)
			if type(s) == "string" and s ~= "" and not seen[s] then
				seen[s] = true
				table.insert(out, s)
			end
		end
		addV(srcLow)
		local baseLow = string.gsub(srcLow, "%s*%b()$", "")
		addV(baseLow)
		for _, s in ipairs({ srcLow, baseLow }) do
			local t = s
			t = string.gsub(t, "%s+mini%s+chest$", "")
			t = string.gsub(t, "%s+minigame$", "")
			t = string.gsub(t, "%s+wheel$", "")
			addV(t)
		end
		return out
	end

	local function pickBestChanceRecord(records, kind, reqAmt, reqTier, reqShiny)
		if records == nil then return nil end
		if type(records) ~= "table" then return records end
		local rAmt = math.max(1, math.floor(tonumber(reqAmt) or 1))
		local rTier = tonumber(reqTier) or 1
		local rShiny = (reqShiny == true)
		local bestVal, bestScore = nil, -1
		for _, rec in ipairs(records) do
			if type(rec) == "table" and rec.chance ~= nil then
				local score = 0
				local cAmt = math.max(1, math.floor(tonumber(rec.amount) or 1))
				local cTier = tonumber(rec.tier) or 1
				local cShiny = (rec.shiny == true)
				if kind == "pet" then
					if cTier == rTier and cShiny == rShiny then
						score = 100
					elseif cTier == rTier then
						score = 60
					elseif cTier == 1 and not cShiny then
						score = 20
					else
						score = 1
					end
					if cAmt == rAmt then score = score + 10 end
				else
					if cAmt == rAmt then
						score = 100
					elseif cAmt == 1 then
						score = 40
					else
						score = math.max(1, 30 - math.min(29, math.abs(cAmt - rAmt)))
					end
				end
				if not isGuaranteedToken(rec.chance) then
					score = score + 5
				end
				if score > bestScore then
					bestScore = score
					bestVal = rec.chance
				end
			end
		end
		return bestVal
	end

	local function lookupSourceDropBucket(sourceDrops, srcLow, keys, kind, reqAmt, reqTier, reqShiny)
		if type(sourceDrops) ~= "table" or srcLow == "" then return nil end
		for _, v in ipairs(getSourceLabelVariants(srcLow)) do
			local bucket = sourceDrops[v]
			if type(bucket) == "table" then
				for _, k in ipairs(keys) do
					if k ~= "" and bucket[k] ~= nil then
						local picked = pickBestChanceRecord(bucket[k], kind, reqAmt, reqTier, reqShiny)
						if picked ~= nil then return picked end
					end
				end
			end
		end
		return nil
	end

	local function lookupIndexChance(indexMap, keys, srcLow, allowAnyFallback, kind, reqAmt, reqTier, reqShiny)
		if type(indexMap) ~= "table" then return nil end
		local list = nil
		for _, k in ipairs(keys) do
			if k ~= "" and type(indexMap[k]) == "table" then
				list = indexMap[k]
				break
			end
		end
		if type(list) ~= "table" then return nil end
		if srcLow ~= "" then
			for _, v in ipairs(getSourceLabelVariants(srcLow)) do
				local matched = {}
				for _, cand in ipairs(list) do
					local cLow = string.lower(tostring(cand.label or ""))
					if cand.chance ~= nil and (cLow == v or string.gsub(cLow, "%s*%b()$", "") == v) then
						table.insert(matched, cand)
					end
				end
				if #matched > 0 then
					return pickBestChanceRecord(matched, kind, reqAmt, reqTier, reqShiny)
				end
			end
		end
		if allowAnyFallback then
			return pickBestChanceRecord(list, kind, reqAmt, reqTier, reqShiny)
		end
		return nil
	end

	local FIXED_GUARANTEED_SOURCES = {
		["winter shop"] = true,
		["santa pass"] = true,
		["christmas prestige"] = true,
		["christmas tree"] = true,
		["fishdex rewards"] = true,
		["daily reward"] = true,
		["underground market"] = true,
		["miner quests"] = true,
		["prestige"] = true,
		["achievements"] = true,
		["advent calendar"] = true,
		["winter supreme altar"] = true,
		["carnival minigame"] = true,
		["mini chest"] = true,
	}

	local function isFixedGuaranteedSource(srcLow)
		if srcLow == "" then return false end
		for _, v in ipairs(getSourceLabelVariants(srcLow)) do
			if FIXED_GUARANTEED_SOURCES[v] then return true end
		end
		return false
	end

	local function resolveDropChance(kind, rawKey, cfg, dirs, sourceStr, reqAmt, reqTier, reqShiny)
		local rawChance = nil
		local srcLow = string.lower(tostring(sourceStr or ""))
		local keyStr = tostring(rawKey or "")
		local cfgName = (type(cfg) == "table" and type(cfg.name) == "string") and cfg.name or ""
		local keys = { keyStr, string.lower(keyStr), cfgName, string.lower(cfgName) }

		if dirs and dirs.sourceDrops and srcLow ~= "" then
			rawChance = lookupSourceDropBucket(dirs.sourceDrops, srcLow, keys, kind, reqAmt, reqTier, reqShiny)
		end

		if rawChance == nil and isFixedGuaranteedSource(srcLow) then
			return "Guaranteed"
		end

		local isGenericFallbackSource = (srcLow == "" or srcLow == "unknown" or string.sub(srcLow, 1, 5) == "trade")
		if rawChance == nil and dirs then
			if kind == "pet" and dirs.petToSources then
				local allowPetFallback = isGenericFallbackSource or (dirs.sourceDrops and dirs.sourceDrops[srcLow] == nil)
				rawChance = lookupIndexChance(dirs.petToSources, keys, srcLow, allowPetFallback, kind, reqAmt, reqTier, reqShiny)
			elseif kind == "aura" and dirs.auraToSources then
				rawChance = lookupIndexChance(dirs.auraToSources, keys, srcLow, isGenericFallbackSource, kind, reqAmt, reqTier, reqShiny)
			elseif dirs.itemToSources then
				rawChance = lookupIndexChance(dirs.itemToSources, keys, srcLow, isGenericFallbackSource, kind, reqAmt, reqTier, reqShiny)
			end
		end

		if rawChance == nil then
			rawChance = extractCfgChance(cfg)
		end
		local formatted = formatDropChance(rawChance, kind == "aura")
		if formatted then return formatted end
		return "Unknown"
	end

	local function getActiveWebhookSourcesSorted(now)
		local out = {}
		local srcs = App.webhookSources
		if type(srcs) ~= "table" then return out end
		local t = now or os.clock()
		for _, rec in pairs(srcs) do
			if type(rec) == "table" and rec.kind ~= nil and type(rec.label) == "string" and rec.label ~= "" and t <= (tonumber(rec.expiresAt) or 0) then
				table.insert(out, rec)
			end
		end
		table.sort(out, function(a, b)
			return (tonumber(a.at) or 0) > (tonumber(b.at) or 0)
		end)
		return out
	end

	local function matchSourceLabelInIndex(indexMap, sourceDrops, keys, targetLabel)
		local tLow = string.lower(tostring(targetLabel or ""))
		if tLow == "" then return nil end
		local variants = getSourceLabelVariants(tLow)
		if type(sourceDrops) == "table" then
			for _, v in ipairs(variants) do
				local b = sourceDrops[v]
				if type(b) == "table" then
					for _, k in ipairs(keys) do
						if k ~= "" and b[k] ~= nil then return targetLabel end
					end
				end
			end
		end
		if type(indexMap) == "table" then
			for _, k in ipairs(keys) do
				local list = k ~= "" and indexMap[k] or nil
				if type(list) == "table" then
					for _, v in ipairs(variants) do
						for _, cand in ipairs(list) do
							local cLow = string.lower(tostring(cand.label or ""))
							if cLow == v or string.gsub(cLow, "%s*%b()$", "") == v then
								return targetLabel
							end
						end
					end
				end
			end
		end
		return nil
	end

	local NOISY_BG_SOURCES = {
		["daily reward"] = true,
		["miner quests"] = true,
		["fishdex rewards"] = true,
		["achievements"] = true,
	}

	local function isNoisyBgSource(rec)
		if type(rec) ~= "table" then return true end
		local low = string.lower(tostring(rec.label or ""))
		local baseLow = string.gsub(low, "%s*%b()$", "")
		return NOISY_BG_SOURCES[low] == true or NOISY_BG_SOURCES[baseLow] == true or baseLow == "playtime rewards" or baseLow == "ancient rewards" or rec.kind == "chest"
	end

	local function pickBestFallbackActiveSource(activeSrcs, skipChestsAndTimers)
		if type(activeSrcs) ~= "table" then return nil end
		for _, rec in ipairs(activeSrcs) do
			if not isNoisyBgSource(rec) then
				return rec.label
			end
		end
		if not skipChestsAndTimers and #activeSrcs > 0 then
			return activeSrcs[1].label
		end
		return nil
	end

	local function resolveDropSource(kind, rawKey, cfg, dirs)
		local now = os.clock()
		if _G.isTrading or (App.activeTradePartner and tostring(App.activeTradePartner) ~= "") then
			local pName = tostring(App.activeTradePartner or "Player")
			return "Trade (" .. pName .. ")"
		end
		local tradeSrc = getRecentWebhookSource("trade", now)
		if tradeSrc then
			return tradeSrc.label
		end
		local boothSrc = getRecentWebhookSource("booth", now)
		if boothSrc then
			return boothSrc.label
		end

		local keyStr = tostring(rawKey or "")
		local cfgName = (type(cfg) == "table" and type(cfg.name) == "string") and cfg.name or ""
		local keys = { keyStr, string.lower(keyStr), cfgName, string.lower(cfgName) }
		local activeSrcs = getActiveWebhookSourcesSorted(now)
		local recentEgg = getRecentWebhookSource("egg", now)
		local autoEggLabel = nil
		if App.State.AutoHatch and tostring(App.State.SelectedEgg or "") ~= "" then
			autoEggLabel = App.formatEggSourceName(App.State.SelectedEgg)
		end

		if kind == "pet" then
			local list = dirs and dirs.petToSources and (dirs.petToSources[rawKey] or dirs.petToSources[string.lower(keyStr)])
			for _, src in ipairs(activeSrcs) do
				local matched = matchSourceLabelInIndex(dirs and dirs.petToSources, dirs and dirs.sourceDrops, keys, src.label)
				if matched then return matched end
			end
			if type(list) == "table" and #list > 0 then
				if autoEggLabel then
					local prefLow = string.lower(autoEggLabel)
					for _, cand in ipairs(list) do
						if string.lower(tostring(cand.label or "")) == prefLow then
							return cand.label
						end
					end
				end
				if #list == 1 then
					return list[1].label
				end
			end
			if type(cfg) == "table" then
				local directEgg = cfg.egg or cfg.fromEgg
				if type(directEgg) == "string" and directEgg ~= "" then
					return App.formatEggSourceName(directEgg)
				end
				local directSrc = cfg.source or cfg.obtainedFrom or cfg.from or cfg.world
				if type(directSrc) == "string" and directSrc ~= "" then
					return formatSourceIdentifier(directSrc) or directSrc
				end
			end
			if recentEgg then return recentEgg.label end
			if autoEggLabel then return autoEggLabel end
			if type(list) == "table" and #list > 0 then
				return list[1].label
			end
			local nonNoisy = pickBestFallbackActiveSource(activeSrcs, true)
			if nonNoisy then return nonNoisy end
			if #activeSrcs > 0 then return activeSrcs[1].label end
		elseif kind == "aura" then
			-- 1. Only trust non-aura active sources if they actually index this aura
			for _, src in ipairs(activeSrcs) do
				if src.kind ~= "box" and src.kind ~= "egg" then
					local matched = matchSourceLabelInIndex(dirs and dirs.auraToSources, dirs and dirs.sourceDrops, keys, src.label)
					if matched then return matched end
				end
			end
			-- 2. Active Aura Dice roll ALWAYS beats unrelated background actions (boxes, events, chests, wheels)
			local auraSrc = getRecentWebhookSource("aura", now)
			if auraSrc then return auraSrc.label end
			-- 3. Unique known source from index or explicit config metadata
			local aList = dirs and dirs.auraToSources and (dirs.auraToSources[rawKey] or dirs.auraToSources[string.lower(keyStr)])
			if type(aList) == "table" and #aList == 1 then
				return aList[1].label
			end
			if type(cfg) == "table" then
				local directSrc = cfg.source or cfg.dice or cfg.obtainedFrom or cfg.from or cfg.world
				if type(directSrc) == "string" and directSrc ~= "" then
					return formatSourceIdentifier(directSrc) or directSrc
				end
			end
			-- 4. Short grace window for recently rolled Aura Dice (handles delayed server replication)
			if App.lastAuraDiceLabel and (now - (tonumber(App.lastAuraDiceAt) or 0)) <= 6.0 then
				return App.lastAuraDiceLabel
			end
			-- 5. Infer exact aura origin from Auras.txt flags — NEVER fall through to Potions Box / unrelated sources
			if type(cfg) == "table" then
				if cfg.christmas == true then return "Christmas Event" end
				if cfg.easter == true then return "Easter Event" end
				if cfg.halloween == true then return "Halloween Event" end
				if cfg.summer == true then return "Summer Event" end
				if cfg.canRoll ~= false then return "Auras Machine" end
			end
			if App.State.AutoRollAura then
				return "Auras Machine"
			end
			return "Unknown"
		elseif kind == "exclusiveEgg" then
			-- 1. Active fresh non-egg source that genuinely drops this exclusive egg (e.g. Winter Rewards, Christmas Delivery, Ancient Wheel, Playtime Rewards right when claimed)
			for _, src in ipairs(activeSrcs) do
				if src.kind ~= "egg" then
					local matched = matchSourceLabelInIndex(dirs and dirs.itemToSources, dirs and dirs.sourceDrops, keys, src.label)
					if matched then return matched end
				end
			end
			-- 2. Active egg source ONLY if that egg's own pool contains this exclusive egg
			if recentEgg then
				local matchedEgg = matchSourceLabelInIndex(dirs and dirs.itemToSources, dirs and dirs.sourceDrops, keys, recentEgg.label)
				if matchedEgg then return matchedEgg end
			end
			if autoEggLabel then
				local matchedAutoEgg = matchSourceLabelInIndex(dirs and dirs.itemToSources, dirs and dirs.sourceDrops, keys, autoEggLabel)
				if matchedAutoEgg then return matchedAutoEgg end
			end
			-- 3. Global Item Rewards (exclusive eggs dropped while hatching/clicking normal eggs!)
			if matchSourceLabelInIndex(dirs and dirs.itemToSources, dirs and dirs.sourceDrops, keys, "Global Item Rewards") then
				return "Global Item Rewards"
			end
			-- 4. Direct config hints or unique source index
			if type(cfg) == "table" then
				local directEgg = cfg.egg or cfg.fromEgg
				if type(directEgg) == "string" and directEgg ~= "" then
					return App.formatEggSourceName(directEgg)
				end
				local directSrc = cfg.source or cfg.obtainedFrom or cfg.from or cfg.event or cfg.world
				if type(directSrc) == "string" and directSrc ~= "" then
					return formatSourceIdentifier(directSrc) or directSrc
				end
			end
			local exList = dirs and dirs.itemToSources and (dirs.itemToSources[rawKey] or dirs.itemToSources[string.lower(keyStr)])
			if type(exList) == "table" and #exList == 1 then
				return exList[1].label
			end
			if recentEgg then return recentEgg.label end
			if autoEggLabel then return autoEggLabel end
			local nonNoisy = pickBestFallbackActiveSource(activeSrcs, true)
			if nonNoisy then return nonNoisy end
		end

		local nonNoisy = pickBestFallbackActiveSource(activeSrcs, true)
		if nonNoisy then
			return nonNoisy
		end
		if App.State.AutoPlayDungeon then
			return "Dungeon (" .. tostring(App.State.DungeonMode or "Normal") .. ")"
		end
		local mapId = App.getCurrentMapId and App.getCurrentMapId()
		if type(mapId) == "string" and mapId ~= "" then
			return formatSourceIdentifier(mapId) or mapId
		end
		if #activeSrcs > 0 then
			return activeSrcs[1].label
		end
		return "Unknown"
	end

	local function snapshotBucket(tbl)
		local snap = {}
		if type(tbl) ~= "table" then return snap end
		for guid, rec in pairs(tbl) do
			if type(guid) == "string" and type(rec) == "table" then
				snap[guid] = math.floor(tonumber(rec.am) or 1)
			end
		end
		return snap
	end

	local function extractSerialNumber(rec)
		if type(rec) ~= "table" then return nil end
		local sl = rec.sl
		if type(sl) == "table" then
			local nr = sl.nr
			if type(nr) == "number" then
				return tostring(math.floor(nr))
			elseif type(nr) == "string" and nr ~= "" then
				return nr
			end
		elseif type(sl) == "number" then
			return tostring(math.floor(sl))
		elseif type(sl) == "string" and sl ~= "" then
			return sl
		end
		return nil
	end

	local SERIAL_PET_RARITIES = {
		Secret = true,
		Divine = true,
		Mysterious = true,
		Supreme = true,
		Ultimate = true,
	}

	local function getWbTradeTokenBalance()
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		if type(data) ~= "table" or type(data.inventory) ~= "table" or type(data.inventory.exclusive) ~= "table" then
			return nil
		end
		local total = 0
		for _, rec in pairs(data.inventory.exclusive) do
			if type(rec) == "table" and string.lower(tostring(rec.nm or rec.name or "")) == "tradetokens" then
				total = total + (tonumber(rec.am or rec.amount) or 1)
			end
		end
		return total
	end

	local function mergeWbOffer(prevRaw, nextRaw)
		local merged = {}
		if type(prevRaw) == "table" then
			for k, v in pairs(prevRaw) do merged[k] = v end
		end
		if type(nextRaw) == "table" then
			for k, v in pairs(nextRaw) do merged[k] = v end
		end
		return merged
	end

	local function resolveBoothItemMeta(rawItem, fallbackClass, fallbackName, fallbackTier, fallbackShiny)
		local dirs = getWebhookDirs()
		local cls = tostring((type(rawItem) == "table" and (rawItem.cl or rawItem.class)) or fallbackClass or "")
		local nm = tostring((type(rawItem) == "table" and (rawItem.nm or rawItem.name)) or fallbackName or "")
		local tierIdx = tonumber((type(rawItem) == "table" and (rawItem.ti or rawItem.tier)) or fallbackTier) or 1
		local isShiny = (type(rawItem) == "table" and (rawItem.sh == true or rawItem.shiny == true)) or (fallbackShiny == true)
		local serialNum = extractSerialNumber(rawItem)
		local cfg, dispName, rarity, assetId = nil, nm, "Unknown", nil

		if cls == "pet" then
			cfg = findCfgInDir(dirs.pet, nm)
			dispName = tostring((cfg and cfg.name) or nm)
			rarity = formatRarityName(cfg and cfg.rarity)
			assetId = extractAssetId(getPetRawIcon(cfg, tierIdx))
		elseif cls == "aura" then
			cfg = findCfgInDir(dirs.aura, nm)
			dispName = tostring((cfg and cfg.name) or nm)
			rarity = formatRarityName(cfg and cfg.rarity)
			assetId = extractAssetId(cfg and (cfg.icon or cfg.image))
		elseif cls == "exclusiveEgg" then
			cfg = findCfgInDir(dirs.exclusiveEgg, nm)
			dispName = tostring((cfg and cfg.name) or nm)
			rarity = "Exclusive"
			assetId = extractAssetId(cfg and (cfg.icon or cfg.image))
		else
			if type(dirs.mount) == "table" then
				cfg = findCfgInDir(dirs.mount, nm)
			end
			dispName = tostring((cfg and cfg.name) or nm)
			rarity = (cfg and cfg.rarity and formatRarityName(cfg.rarity)) or "Hoverboard"
			assetId = extractAssetId(cfg and (cfg.icon or cfg.image))
		end

		local tierLbl = (cls == "pet") and formatTierLabel({ ti = tierIdx, sh = isShiny }) or nil
		local typeLbl = (cls == "pet" and "Pet") or (cls == "aura" and "Aura") or (cls == "exclusiveEgg" and "Exclusive Egg") or "Hoverboard"
		return {
			itemClass = cls,
			typeLbl = typeLbl,
			name = dispName,
			rarity = rarity,
			tier = tierLbl,
			serial = serialNum,
			assetId = assetId,
		}
	end

	function App.sendBoothWebhook(action, info, qty, counterpartyName, boothId, offerId)
		local act = tostring(action or "bought")
		local url = tostring(App.State.WebhookUrl or ""):match("^%s*(.-)%s*$")
		if not isValidWebhookUrl(url) then return false end
		if act == "bought" then
			if not App.State.WebhookBoothBuyEnabled then return false end
		elseif act == "sold" then
			if not App.State.WebhookBoothSellEnabled then return false end
		else
			return false
		end

		App.webhookRecentBoothBuys = App.webhookRecentBoothBuys or {}
		local now = os.clock()
		local bKey = boothId and tostring(boothId) or (type(info) == "table" and info.boothId and tostring(info.boothId)) or nil
		local oKey = offerId and tostring(offerId) or (type(info) == "table" and info.offerId and tostring(info.offerId)) or nil
		local dedupeKey = (bKey and oKey) and (act .. ":" .. bKey .. ":" .. oKey .. ":" .. tostring(qty or 1)) or nil
		if dedupeKey then
			local prevAt = tonumber(App.webhookRecentBoothBuys[dedupeKey]) or 0
			if (now - prevAt) < 6.0 then return false end
			App.webhookRecentBoothBuys[dedupeKey] = now
		end

		if act == "bought" and App.recordWebhookSource then
			App.recordWebhookSource("booth", "Booth Purchase", 3.5)
		end

		local rawItem = type(info) == "table" and (info.rawItem or info.item) or nil
		local unitPrice = tonumber(type(info) == "table" and (info.price or info.tokens)) or 0
		local q = math.max(1, math.floor(tonumber(qty) or tonumber(type(info) == "table" and info.amount) or 1))
		local totalPrice = unitPrice * q
		local meta = resolveBoothItemMeta(
			rawItem,
			type(info) == "table" and info.itemClass or nil,
			type(info) == "table" and (info.itemName or info.displayName) or nil,
			type(info) == "table" and info.tier or nil,
			type(info) == "table" and info.shiny or nil
		)
		if type(info) == "table" and info.displayName and info.displayName ~= "" and meta.name == tostring(info.itemName or "") then
			meta.name = tostring(info.displayName)
		end

		local playerName = tostring(LocalPlayer and LocalPlayer.Name or "Player")
		local ts = os.date("!%Y-%m-%dT%H:%M:%SZ")
		local otherName = (type(counterpartyName) == "string" and counterpartyName ~= "") and counterpartyName or nil

		task.spawn(function()
			local iconMap = meta.assetId and resolveAssetThumbnails({ meta.assetId }) or {}
			local iconUrl = meta.assetId and iconMap[meta.assetId] or nil
			local avatarUrl = getPlayerAvatarUrl()
			local isBuy = (act == "bought")
			local author, footer = buildEmbedAuthorFooter(playerName, avatarUrl, isBuy and "Booth Purchase" or "Booth Sale")
			local fields = {
				{ name = "📦 Type", value = "`" .. meta.typeLbl .. "`", inline = true },
				{ name = "🏷️ Rarity", value = "`" .. meta.rarity .. "`", inline = true },
			}
			if meta.tier then table.insert(fields, { name = "✨ Tier", value = "`" .. meta.tier .. "`", inline = true }) end
			if meta.serial then table.insert(fields, { name = "🔢 Serial", value = "`#" .. meta.serial .. "`", inline = true }) end
			table.insert(fields, { name = "🧮 Amount", value = "`x" .. tostring(q) .. "`", inline = true })
			table.insert(fields, { name = "🪙 Unit Price", value = "`" .. formatNum(unitPrice) .. "`", inline = true })
			table.insert(fields, { name = isBuy and "💸 Total Paid" or "💰 Total Earned", value = "`" .. formatNum(totalPrice) .. " tok`", inline = true })
			if otherName then
				table.insert(fields, { name = isBuy and "🏪 Seller" or "🛍️ Buyer", value = "`" .. otherName .. "`", inline = true })
			end
			table.insert(fields, { name = "👤 Player", value = "`" .. playerName .. "`", inline = true })

			local serialSuffix = meta.serial and (" #" .. meta.serial) or ""
			local descLine = isBuy
				and ("**Bought from Booth!**\n> " .. meta.typeLbl .. " • **" .. meta.rarity .. "**" .. (meta.tier and (" • " .. meta.tier) or "") .. (meta.serial and (" • **#" .. meta.serial .. "**") or ""))
				or ("**Sold on Your Booth!**\n> " .. meta.typeLbl .. " • **" .. meta.rarity .. "**" .. (meta.tier and (" • " .. meta.tier) or "") .. (meta.serial and (" • **#" .. meta.serial .. "**") or ""))

			local embed = {
				author = author,
				title = (isBuy and "🛒 " or "💰 ") .. meta.name .. serialSuffix,
				description = descLine,
				color = isBuy and 0x38BDF8 or 0x22C55E,
				fields = fields,
				footer = footer,
				timestamp = ts,
			}
			if iconUrl then
				embed.thumbnail = { url = iconUrl }
			end
			local ok = App.sendDiscordWebhook({ username = "Zyro Hub", embeds = { embed } })
			if ok then
				setWebhookStatus(isBuy and ("Sent booth buy: " .. meta.name) or ("Sent booth sale: " .. meta.name))
			end
		end)
		return true
	end

	function App.hookWebhookTradeAndBoothSignals()
		-- 1. TradeService.completedTrade so trade drops never misclassify as normal drops
		pcall(function()
			local tSvc = getExactKnitService("TradeService")
			if type(tSvc) == "table" and App.wbTradeHookedFor ~= tSvc then
				App.wbTradeHookedFor = tSvc
				local sig = tSvc.completedTrade
				if sig and type(sig.Connect) == "function" then
					local conn = sig:Connect(function(partnerName)
						pcall(function()
							if App.recordWebhookSource then
								App.recordWebhookSource("trade", "Trade (" .. tostring(partnerName or "Player") .. ")", 5.0)
							end
						end)
					end)
					if conn then trackConn(conn) end
				end
			end
		end)

		-- 2. TradingPlazaService booth hooks for own sales & manual purchases
		if workspace:GetAttribute("isTradingPlaza") ~= true then return end
		pcall(function()
			local tpSvc = getExactKnitService("TradingPlazaService")
			if type(tpSvc) ~= "table" or App.wbBoothHookedFor == tpSvc then return end
			App.wbBoothHookedFor = tpSvc
			App.wbBoothOwners = App.wbBoothOwners or {}
			App.wbBoothOffers = App.wbBoothOffers or {}
			App.wbOwnBoothId = App.wbOwnBoothId or nil

			local function ingestBoothData(bId, bData)
				if bId == nil or type(bData) ~= "table" then return end
				local bKey = tostring(bId)
				local oid = tonumber(bData.ownerUserId)
				App.wbBoothOwners[bKey] = {
					ownerUserId = oid,
					ownerUsername = bData.ownerUsername,
				}
				if LocalPlayer and oid and oid == LocalPlayer.UserId then
					App.wbOwnBoothId = bKey
				end
				App.wbBoothOffers[bKey] = {}
				if type(bData.offers) == "table" then
					for oId, rawOffer in pairs(bData.offers) do
						if type(rawOffer) == "table" then
							App.wbBoothOffers[bKey][tostring(oId)] = mergeWbOffer(nil, rawOffer)
						end
					end
				end
			end

			if type(tpSvc.getAllBooths) == "function" then
				local okAll, allBooths = pcall(tpSvc.getAllBooths, tpSvc)
				if okAll and type(allBooths) == "table" then
					for bId, bData in pairs(allBooths) do
						ingestBoothData(bId, bData)
					end
				end
			end

			local function checkManualBuy(bKey, oKey, cachedOffer, qty, ownerName)
				if not App.State.WebhookBoothBuyEnabled then return end
				if not isValidWebhookUrl(tostring(App.State.WebhookUrl or ""):match("^%s*(.-)%s*$")) then return end
				local prevBal = App.wbLastTokenBal
				local expectedTotal = (tonumber(cachedOffer and cachedOffer.tokens) or 0) * math.max(1, tonumber(qty) or 1)
				local snapOffer = mergeWbOffer(nil, cachedOffer)
				task.delay(0.35, function()
					local sniperKey = "bought:" .. bKey .. ":" .. oKey .. ":" .. tostring(qty)
					local recent = App.webhookRecentBoothBuys and App.webhookRecentBoothBuys[sniperKey]
					if recent and (os.clock() - recent) < 6.0 then return end
					local curBal = getWbTradeTokenBalance()
					if prevBal ~= nil and curBal ~= nil and prevBal > curBal then
						local spent = prevBal - curBal
						if expectedTotal > 0 and math.abs(spent - expectedTotal) <= math.max(5, expectedTotal * 0.05) then
							App.wbLastTokenBal = curBal
							App.sendBoothWebhook("bought", {
								rawItem = snapOffer.item,
								price = snapOffer.tokens,
								amount = qty,
								boothId = bKey,
								offerId = oKey,
							}, qty, ownerName, bKey, oKey)
						end
					end
				end)
			end

			local function safeWbConnect(sigName, cb)
				pcall(function()
					local sig = tpSvc[sigName]
					if sig and type(sig.Connect) == "function" then
						local conn = sig:Connect(cb)
						if conn then trackConn(conn) end
					end
				end)
			end

			safeWbConnect("boothClaimed", function(boothId, boothData)
				pcall(function() ingestBoothData(boothId, boothData) end)
			end)

			safeWbConnect("boothRemoved", function(boothId)
				pcall(function()
					if boothId == nil then return end
					local bKey = tostring(boothId)
					if App.wbOwnBoothId == bKey then App.wbOwnBoothId = nil end
					App.wbBoothOwners[bKey] = nil
					App.wbBoothOffers[bKey] = nil
				end)
			end)

			safeWbConnect("offerCreated", function(plr, boothId, offerId, offerData)
				pcall(function()
					if boothId == nil or offerId == nil or type(offerData) ~= "table" then return end
					local bKey, oKey = tostring(boothId), tostring(offerId)
					if typeof(plr) == "Instance" and plr:IsA("Player") then
						App.wbBoothOwners[bKey] = { ownerUserId = plr.UserId, ownerUsername = plr.Name }
						if LocalPlayer and plr.UserId == LocalPlayer.UserId then
							App.wbOwnBoothId = bKey
						end
					end
					App.wbBoothOffers[bKey] = App.wbBoothOffers[bKey] or {}
					App.wbBoothOffers[bKey][oKey] = mergeWbOffer(nil, offerData)
				end)
			end)

			safeWbConnect("offerUpdated", function(boothId, offerId, offerData)
				pcall(function()
					if boothId == nil or offerId == nil or type(offerData) ~= "table" then return end
					local bKey, oKey = tostring(boothId), tostring(offerId)
					local offers = App.wbBoothOffers[bKey]
					local prev = offers and offers[oKey] or nil
					local prevAmt = prev and (tonumber(prev.amount) or 1) or nil
					local nextAmt = tonumber(offerData.amount)
					if prev and prevAmt and nextAmt and nextAmt < prevAmt then
						local soldQty = prevAmt - nextAmt
						local ownerInfo = App.wbBoothOwners[bKey]
						local isOwn = (App.wbOwnBoothId == bKey) or (LocalPlayer and ownerInfo and ownerInfo.ownerUserId == LocalPlayer.UserId)
						if isOwn then
							App.sendBoothWebhook("sold", { rawItem = prev.item, price = prev.tokens, amount = soldQty, boothId = bKey, offerId = oKey }, soldQty, nil, bKey, oKey)
						else
							checkManualBuy(bKey, oKey, prev, soldQty, ownerInfo and ownerInfo.ownerUsername or nil)
						end
					end
					App.wbBoothOffers[bKey] = offers or {}
					App.wbBoothOffers[bKey][oKey] = mergeWbOffer(prev, offerData)
				end)
			end)

			safeWbConnect("offerRemoved", function(boothId, offerId, wasPurchased)
				pcall(function()
					if boothId == nil or offerId == nil then return end
					local bKey, oKey = tostring(boothId), tostring(offerId)
					local offers = App.wbBoothOffers[bKey]
					local prev = offers and offers[oKey] or nil
					if offers then offers[oKey] = nil end
					if wasPurchased == true and prev then
						local qty = math.max(1, math.floor(tonumber(prev.amount) or 1))
						local ownerInfo = App.wbBoothOwners[bKey]
						local isOwn = (App.wbOwnBoothId == bKey) or (LocalPlayer and ownerInfo and ownerInfo.ownerUserId == LocalPlayer.UserId)
						if isOwn then
							App.sendBoothWebhook("sold", { rawItem = prev.item, price = prev.tokens, amount = qty, boothId = bKey, offerId = oKey }, qty, nil, bKey, oKey)
						else
							checkManualBuy(bKey, oKey, prev, qty, ownerInfo and ownerInfo.ownerUsername or nil)
						end
					end
				end)
			end)
		end)
	end

	function App.executeWebhookMonitorTick()
		if not App.State.Running or App._webhookTickBusy then return end
		local url = tostring(App.State.WebhookUrl or ""):match("^%s*(.-)%s*$")
		if not isValidWebhookUrl(url) then return end
		local wantInv = (App.State.WebhookPetsEnabled or App.State.WebhookAurasEnabled or App.State.WebhookExclusiveEggsEnabled)
		local wantBooth = (App.State.WebhookBoothBuyEnabled or App.State.WebhookBoothSellEnabled)
		if not wantInv and not wantBooth then return end
		App._webhookTickBusy = true
		local okTick = pcall(function()
			if not App.hatchAnimHookFn and App.syncHatchAnimationHook then
				pcall(App.syncHatchAnimationHook)
			end
			pcall(App.hookWebhookTradeAndBoothSignals)

			local data = App.getLiveGameData()
			if type(data) ~= "table" or type(data.inventory) ~= "table" then return end

			local liveTokens = getWbTradeTokenBalance()
			if liveTokens ~= nil then
				App.wbLastTokenBal = liveTokens
			end

			if not wantInv then return end

			if not App.webhookBaseline or App.webhookBaseline.url ~= url then
				App.resetWebhookBaseline()
			end
			local base = App.webhookBaseline
			local dirs = getWebhookDirs()
			local pending = {}
			local assetIds = {}
			local playerName = tostring(LocalPlayer and LocalPlayer.Name or "Player")
			local ts = os.date("!%Y-%m-%dT%H:%M:%SZ")
			local allowDrops = (App.State.WebhookDropsEnabled ~= false)
			local allowTrades = (App.State.WebhookTradesEnabled ~= false)

			local function sourceAllowed(srcStr)
				local low = string.lower(tostring(srcStr or ""))
				if string.sub(low, 1, 5) == "booth" then
					return false
				end
				if string.sub(low, 1, 5) == "trade" then
					return allowTrades
				end
				return allowDrops
			end

			-- Pets
			if App.State.WebhookPetsEnabled then
				local curTbl = data.inventory.pet
				local curSnap = snapshotBucket(curTbl)
				if not base.pet then
					base.pet = curSnap
				else
					local agg = {}
					for guid, amt in pairs(curSnap) do
						local prev = tonumber(base.pet[guid]) or 0
						local curAmt = tonumber(amt) or 0
						if curAmt > prev then
							local delta = curAmt - prev
							local rec = curTbl[guid]
							if type(rec) == "table" and type(rec.nm) == "string" then
								local cfg = findCfgInDir(dirs.pet, rec.nm)
								local dispName = tostring((cfg and cfg.name) or rec.nm)
								local rarity = formatRarityName(cfg and cfg.rarity)
								if rarityMatchesFilter(rarity, App.State.WebhookPetRarities) then
									local tierLbl = formatTierLabel(rec)
									local tierIdx = tonumber(rec.ti) or 1
									local isShiny = (rec.sh == true)
									local sourceStr = resolveDropSource("pet", rec.nm, cfg, dirs)
									if sourceAllowed(sourceStr) then
										local serialNum = extractSerialNumber(rec)
										local waitForSerial = (serialNum == nil) and ((SERIAL_PET_RARITIES[rarity] == true) or (cfg and cfg.serial == true))
										local gKey = dispName .. "|" .. rarity .. "|" .. tierLbl .. "|" .. sourceStr .. "|" .. tostring(serialNum or "") .. "|" .. (waitForSerial and guid or "")
										local row = agg[gKey]
										if not row then
											local chanceStr = resolveDropChance("pet", rec.nm, cfg, dirs, sourceStr, delta, tierIdx, isShiny)
											local multStr = nil
											local multNum = cfg and tonumber(cfg.multiplier)
											if multNum and multNum > 0 then
												multStr = "x" .. tostring(formatNum(multNum))
											end
											local assetId = extractAssetId(getPetRawIcon(cfg, tierIdx))
											row = {
												kind = "pet", name = dispName, rarity = rarity,
												tier = tierLbl, chance = chanceStr, power = multStr,
												source = sourceStr, serial = serialNum, itemGuid = guid,
												waitForSerial = waitForSerial, assetId = assetId, count = 0,
											}
											agg[gKey] = row
										end
										row.count = (tonumber(row.count) or 0) + (tonumber(delta) or 0)
									end
								end
							end
						end
					end
					base.pet = curSnap
					for _, row in pairs(agg) do
						table.insert(pending, row)
						if row.assetId then table.insert(assetIds, row.assetId) end
					end
				end
			else
				base.pet = nil
			end

			-- Auras
			if App.State.WebhookAurasEnabled then
				local curTbl = data.inventory.aura
				local curSnap = snapshotBucket(curTbl)
				if not base.aura then
					base.aura = curSnap
				else
					local agg = {}
					for guid, amt in pairs(curSnap) do
						local prev = tonumber(base.aura[guid]) or 0
						local curAmt = tonumber(amt) or 0
						if curAmt > prev then
							local delta = curAmt - prev
							local rec = curTbl[guid]
							if type(rec) == "table" and type(rec.nm) == "string" then
								local cfg = findCfgInDir(dirs.aura, rec.nm)
								local dispName = tostring((cfg and cfg.name) or rec.nm)
								local rarity = formatRarityName(cfg and cfg.rarity)
								if auraMatchesFilter(rec.nm, dispName, App.State.WebhookAuras) then
									local sourceStr = resolveDropSource("aura", rec.nm, cfg, dirs)
									if sourceAllowed(sourceStr) then
										local serialNum = extractSerialNumber(rec)
										local waitForSerial = (serialNum == nil)
										local gKey = dispName .. "|" .. rarity .. "|" .. sourceStr .. "|" .. tostring(serialNum or "") .. "|" .. (waitForSerial and guid or "")
										local row = agg[gKey]
										if not row then
											local chanceStr = resolveDropChance("aura", rec.nm, cfg, dirs, sourceStr, delta, 1, false)
											local assetId = extractAssetId(cfg and (cfg.icon or cfg.image))
											row = {
												kind = "aura", name = dispName, rarity = rarity,
												chance = chanceStr, source = sourceStr, serial = serialNum,
												itemGuid = guid, waitForSerial = waitForSerial, assetId = assetId, count = 0,
											}
											agg[gKey] = row
										end
										row.count = (tonumber(row.count) or 0) + (tonumber(delta) or 0)
									end
								end
							end
						end
					end
					base.aura = curSnap
					for _, row in pairs(agg) do
						table.insert(pending, row)
						if row.assetId then table.insert(assetIds, row.assetId) end
					end
				end
			else
				base.aura = nil
			end

			-- Exclusive Eggs
			if App.State.WebhookExclusiveEggsEnabled then
				local curTbl = data.inventory.exclusiveEgg
				local curSnap = snapshotBucket(curTbl)
				if not base.exclusiveEgg then
					base.exclusiveEgg = curSnap
				else
					local agg = {}
					for guid, amt in pairs(curSnap) do
						local prev = tonumber(base.exclusiveEgg[guid]) or 0
						local curAmt = tonumber(amt) or 0
						if curAmt > prev then
							local delta = curAmt - prev
							local rec = curTbl[guid]
							if type(rec) == "table" and type(rec.nm) == "string" then
								local cfg = findCfgInDir(dirs.exclusiveEgg, rec.nm)
								local dispName = tostring((cfg and cfg.name) or rec.nm)
								local skipEgg = (App.State.WebhookIgnoreF2PExclusiveEggs ~= false)
									and isF2PExclusiveEgg(rec.nm, cfg, dispName, dirs)
								if not skipEgg then
									local sourceStr = resolveDropSource("exclusiveEgg", rec.nm, cfg, dirs)
									if sourceAllowed(sourceStr) then
										local gKey = dispName .. "|" .. sourceStr .. "|" .. tostring(delta)
										local row = agg[gKey]
										if not row then
											local chanceStr = resolveDropChance("exclusiveEgg", rec.nm, cfg, dirs, sourceStr, delta, 1, false)
											local assetId = extractAssetId(cfg and (cfg.icon or cfg.image))
											row = {
												kind = "exclusiveEgg", name = dispName, rarity = "Exclusive",
												chance = chanceStr, source = sourceStr, assetId = assetId, count = 0,
											}
											agg[gKey] = row
										end
										row.count = (tonumber(row.count) or 0) + (tonumber(delta) or 0)
									end
								end
							end
						end
					end
					base.exclusiveEgg = curSnap
					for _, row in pairs(agg) do
						table.insert(pending, row)
						if row.assetId then table.insert(assetIds, row.assetId) end
					end
				end
			else
				base.exclusiveEgg = nil
			end

			if #pending > 0 then
				task.spawn(function()
					-- Briefly wait for delayed server-assigned serial numbers (sl.nr) on newly hatched pets/rolled auras
					local needsWait = false
					for _, row in ipairs(pending) do
						if not row.serial and row.waitForSerial and row.itemGuid and (row.kind == "pet" or row.kind == "aura") then
							needsWait = true
							break
						end
					end
					if needsWait then
						local deadline = os.clock() + 2.4
						while os.clock() < deadline do
							local stillMissing = false
							local liveData = App.getLiveGameData and App.getLiveGameData() or nil
							local inv = (type(liveData) == "table" and type(liveData.inventory) == "table") and liveData.inventory or nil
							for _, row in ipairs(pending) do
								if not row.serial and row.waitForSerial and row.itemGuid and (row.kind == "pet" or row.kind == "aura") then
									local bucket = inv and inv[row.kind]
									local liveRec = type(bucket) == "table" and bucket[row.itemGuid] or nil
									local sNum = extractSerialNumber(liveRec)
									if sNum then
										row.serial = sNum
									elseif liveRec ~= nil then
										stillMissing = true
									end
								end
							end
							if not stillMissing then break end
							task.wait(0.15)
						end
					end

					local iconMap = resolveAssetThumbnails(assetIds)
					local avatarUrl = getPlayerAvatarUrl()
					local embeds = {}
					for _, row in ipairs(pending) do
						local iconUrl = row.assetId and iconMap[row.assetId] or nil
						local emoji = rarityToEmoji(row.rarity)
						local embed = nil
						if row.kind == "pet" then
							local author, footer = buildEmbedAuthorFooter(playerName, avatarUrl, "Pets")
							local fields = {
								{ name = "🏷️ Rarity", value = "`" .. row.rarity .. "`", inline = true },
								{ name = "✨ Tier", value = "`" .. row.tier .. "`", inline = true },
								{ name = "📦 Amount", value = "`+" .. tostring(row.count) .. "`", inline = true },
							}
							if row.serial then table.insert(fields, { name = "🔢 Serial", value = "`#" .. row.serial .. "`", inline = true }) end
							table.insert(fields, { name = "🎲 Chance", value = "`" .. tostring(row.chance or "Unknown") .. "`", inline = true })
							if row.power then table.insert(fields, { name = "⚡ Power", value = "`" .. row.power .. "`", inline = true }) end
							table.insert(fields, { name = "📍 Source", value = "`" .. tostring(row.source or "Unknown") .. "`", inline = true })
							table.insert(fields, { name = "👤 Player", value = "`" .. playerName .. "`", inline = true })
							embed = {
								author = author,
								title = "🐾 " .. row.name .. (row.serial and (" #" .. row.serial) or ""),
								description = "**New Pet Hatched!**\n> " .. emoji .. " **" .. row.rarity .. "** • " .. row.tier .. (row.serial and (" • **#" .. row.serial .. "**") or ""),
								color = rarityToColor(row.rarity),
								fields = fields,
								footer = footer,
								timestamp = ts,
							}
						elseif row.kind == "aura" then
							local author, footer = buildEmbedAuthorFooter(playerName, avatarUrl, "Auras")
							local fields = {
								{ name = "🏷️ Rarity", value = "`" .. row.rarity .. "`", inline = true },
								{ name = "📦 Amount", value = "`+" .. tostring(row.count) .. "`", inline = true },
							}
							if row.serial then table.insert(fields, { name = "🔢 Serial", value = "`#" .. row.serial .. "`", inline = true }) end
							table.insert(fields, { name = "🎲 Chance", value = "`" .. tostring(row.chance or "Unknown") .. "`", inline = true })
							table.insert(fields, { name = "📍 Source", value = "`" .. tostring(row.source or "Unknown") .. "`", inline = true })
							table.insert(fields, { name = "👤 Player", value = "`" .. playerName .. "`", inline = true })
							embed = {
								author = author,
								title = "✨ " .. row.name .. (row.serial and (" #" .. row.serial) or ""),
								description = "**New Aura Obtained!**\n> " .. emoji .. " **" .. row.rarity .. "**" .. (row.serial and (" • **#" .. row.serial .. "**") or ""),
								color = rarityToColor(row.rarity),
								fields = fields,
								footer = footer,
								timestamp = ts,
							}
						else
							local author, footer = buildEmbedAuthorFooter(playerName, avatarUrl, "Exclusive Eggs")
							embed = {
								author = author,
								title = "🥚 " .. row.name,
								description = "**Exclusive Egg Obtained!**\n> 💎 **Exclusive**",
								color = rarityToColor("Exclusive"),
								fields = {
									{ name = "🏷️ Rarity", value = "`Exclusive`", inline = true },
									{ name = "📦 Amount", value = "`+" .. tostring(row.count) .. "`", inline = true },
									{ name = "🎲 Chance", value = "`" .. tostring(row.chance or "Unknown") .. "`", inline = true },
									{ name = "📍 Source", value = "`" .. tostring(row.source or "Unknown") .. "`", inline = true },
									{ name = "👤 Player", value = "`" .. playerName .. "`", inline = true },
								},
								footer = footer,
								timestamp = ts,
							}
						end
						if iconUrl then
							embed.thumbnail = { url = iconUrl }
						end
						table.insert(embeds, embed)
					end

					for i = 1, #embeds, 10 do
						local batch = {}
						for j = i, math.min(i + 9, #embeds) do
							table.insert(batch, embeds[j])
						end
						local ok = App.sendDiscordWebhook({ username = "Zyro Hub", embeds = batch })
						if ok then
							setWebhookStatus("Sent " .. tostring(#batch) .. " notification(s).")
						end
						if i + 10 <= #embeds then task.wait(0.6) end
					end
				end)
			end
		end)
		App._webhookTickBusy = false
		return okTick
	end

	function App.buildWebhookPage()
		local pg = createPage("Webhook")
		pg.addGroupTitle("Discord Webhook")
		local stCard = pg.addRowCard(48, "Webhook Status")
		label(stCard, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Webhook Status", zindex = 5 })
		local stLbl = label(stCard, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = App.webhookStatus or "Ready.", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
		App.fn.webhookStatusUpdater = function(t) stLbl.Text = tostring(t or "Ready.") end

		local uc = pg.addRowCard(42, "Webhook URL")
		label(uc, { size = UDim2.new(0.32, 0, 1, 0), text = "Webhook URL", zindex = 5 })
		local bx = Instance.new("Frame"); bx.Size = UDim2.new(0.64, -12, 0, 28); bx.Position = UDim2.new(0.36, 0, 0.5, -14); bx.BackgroundColor3 = App.Theme.ControlBg; bx.BackgroundTransparency = 0.15; bx.BorderSizePixel = 0; bx.ZIndex = 5; bx.Parent = uc; corner(bx, 6); stroke(bx, 0.55); table.insert(App.UI.boxes, bx)
		local inp = Instance.new("TextBox"); inp.Size = UDim2.new(1, -16, 1, 0); inp.Position = UDim2.new(0, 8, 0, 0); inp.BackgroundTransparency = 1; inp.PlaceholderText = "https://discord.com/api/webhooks/..."; inp.PlaceholderColor3 = App.Theme.TextMuted; inp.Text = tostring(App.State.WebhookUrl or ""); inp.TextColor3 = App.Theme.TextPrimary; inp.Font = Enum.Font.GothamBold; inp.TextSize = 11.5; inp.TextXAlignment = Enum.TextXAlignment.Left; inp.TextTruncate = Enum.TextTruncate.AtEnd; inp.ClearTextOnFocus = false; inp.ZIndex = 6; inp.Parent = bx
		table.insert(App.UI.refreshers, function() inp.Text = tostring(App.State.WebhookUrl or "") end)
		trackConn(inp.FocusLost:Connect(function()
			local v = tostring(inp.Text or ""):match("^%s*(.-)%s*$")
			App.State.WebhookUrl = v
			inp.Text = v
			App.resetWebhookBaseline()
			setWebhookStatus(isValidWebhookUrl(v) and "Webhook URL saved." or (v == "" and "Cleared." or "Invalid Discord webhook URL."))
			if App.syncHatchAnimationHook then task.spawn(App.syncHatchAnimationHook) end
			scheduleAutoSave()
		end))
		makeAction(pg, "Test Webhook", "Sends a test message to your Discord webhook", App.testDiscordWebhook)

		pg.addGroupTitle("Sources")
		addSwitchRow(pg, { title = "Notify Obtained Drops", sub = "Hatched pets, rolled auras & obtained eggs", key = "WebhookDropsEnabled", onToggle = function(a)
			if a then App.resetWebhookBaseline(); App.Ticks.WebhookMonitor = 0 end
		end })
		addSwitchRow(pg, { title = "Notify Received via Trade", sub = "Items received from player trades", key = "WebhookTradesEnabled", onToggle = function(a)
			if a then App.resetWebhookBaseline(); App.Ticks.WebhookMonitor = 0 end
			pcall(App.hookWebhookTradeAndBoothSignals)
		end })

		pg.addGroupTitle("Trading Plaza Booth")
		addSwitchRow(pg, { title = "Notify Booth Purchases", sub = "Sends webhook when you buy items on booths", key = "WebhookBoothBuyEnabled", onToggle = function(a)
			if a then pcall(App.hookWebhookTradeAndBoothSignals); App.Ticks.WebhookMonitor = 0 end
		end })
		addSwitchRow(pg, { title = "Notify Booth Sales", sub = "Sends webhook when someone buys from your booth", key = "WebhookBoothSellEnabled", onToggle = function(a)
			if a then pcall(App.hookWebhookTradeAndBoothSignals); App.Ticks.WebhookMonitor = 0 end
		end })

		pg.addGroupTitle("Pets")
		makeSelectAll(pg, "Select All Pet Rarities", "WebhookPetRarities", App.Data.PetRarities, makeMultiSelect(pg, {
			label = "Pet Rarities",
			stateMap = "WebhookPetRarities",
			options = App.Data.PetRarities,
			popHeight = 260,
		}))
		addSwitchRow(pg, { title = "Notify Hatched Pets", sub = "Only selected rarities are sent", key = "WebhookPetsEnabled", onToggle = function(a)
			if a then App.resetWebhookBaseline(); App.Ticks.WebhookMonitor = 0 end
			if App.syncHatchAnimationHook then task.spawn(App.syncHatchAnimationHook) end
		end })

		pg.addGroupTitle("Auras")
		makeSelectAll(pg, "Select All Auras", "WebhookAuras", App.Data.AuraList, makeMultiSelect(pg, {
			label = "Select Auras",
			stateMap = "WebhookAuras",
			options = App.Data.AuraList,
			popHeight = 320,
		}))
		addSwitchRow(pg, { title = "Notify Obtained Auras", sub = "Only selected auras are sent", key = "WebhookAurasEnabled", onToggle = function(a)
			if a then App.resetWebhookBaseline(); App.Ticks.WebhookMonitor = 0 end
		end })

		pg.addGroupTitle("Exclusive Eggs")
		addSwitchRow(pg, { title = "Notify Exclusive Eggs", sub = "Sends notification on new exclusive egg", key = "WebhookExclusiveEggsEnabled", onToggle = function(a)
			if a then App.resetWebhookBaseline(); App.Ticks.WebhookMonitor = 0 end
			if App.syncHatchAnimationHook then task.spawn(App.syncHatchAnimationHook) end
		end })
		addSwitchRow(pg, { title = "Ignore F2P Exclusive Eggs", sub = "Skips Reindeer Egg & other F2P exclusive eggs", key = "WebhookIgnoreF2PExclusiveEggs" })
	end

	-- ==================== DUNGEON ====================
	local function setDungeonStatus(msg)
		App.dungeonStatus = tostring(msg or "Ready.")
		if App.fn.dungeonStatusUpdater then
			pcall(App.fn.dungeonStatusUpdater, App.dungeonStatus)
		end
	end

	local function getExactKnitController(ctrlName)
		if type(App.cachedExactControllers) ~= "table" then
			App.cachedExactControllers = {}
		end
		local cached = App.cachedExactControllers[ctrlName]
		if type(cached) == "table" then return cached end
		local k = App.cachedKnit
		if type(k) ~= "table" then
			local okK, mod = pcall(function()
				local pkg = ReplicatedStorage:FindFirstChild("Packages")
				local km = pkg and pkg:FindFirstChild("Knit")
				return km and require(km)
			end)
			if okK and type(mod) == "table" then
				k = mod
				App.cachedKnit = mod
			end
		end
		if type(k) == "table" and type(k.GetController) == "function" then
			local okC, ctrl = pcall(k.GetController, ctrlName)
			if okC and type(ctrl) == "table" then
				App.cachedExactControllers[ctrlName] = ctrl
				return ctrl
			end
		end
		return nil
	end

	local function keepDungeonInterfaceVisible()
		pcall(function()
			local uiCtrl = getExactKnitController("UIController")
			if type(uiCtrl) == "table" and type(uiCtrl.hideHUD) == "function" then
				uiCtrl:hideHUD(false)
			end
			local pGui = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
			local mainUi = pGui and pGui:FindFirstChild("MainUI")
			local hud = mainUi and mainUi:FindFirstChild("HUD")
			if hud then hud.Visible = true end
			local bars = hud and hud:FindFirstChild("Bars")
			if bars then
				local dBar = bars:FindFirstChild("Dungeon")
				if dBar then dBar.Visible = true end
				local bottom = bars:FindFirstChild("Bottom")
				if bottom then
					bottom.Visible = true
					local dps = bottom:FindFirstChild("DungeonDPS")
					if dps then dps.Visible = true end
				end
				local dHud = bars:FindFirstChild("DungeonHUD")
				if dHud then
					dHud.Visible = true
					local leaveBtn = dHud:FindFirstChild("LeaveDungeon")
					if leaveBtn then leaveBtn.Visible = true end
				end
			end
		end)
	end

	local function ensureDungeonSignalsHooked(svc)
		if App.dungeonSignalsHooked or type(svc) ~= "table" then return end
		App.dungeonSignalsHooked = true
		if svc.criticalTap and type(svc.criticalTap.Connect) == "function" then
			pcall(function()
				trackConn(svc.criticalTap:Connect(function()
					if App.State.Running and App.State.AutoPlayDungeon and svc.criticalTap and type(svc.criticalTap.Fire) == "function" then
						pcall(function() svc.criticalTap:Fire() end)
					end
				end))
			end)
		end
		if svc.powerup and type(svc.powerup.Connect) == "function" then
			pcall(function()
				trackConn(svc.powerup:Connect(function(powerupId)
					if App.State.Running and App.State.AutoPlayDungeon and svc.powerup and type(svc.powerup.Fire) == "function" then
						pcall(function() svc.powerup:Fire(powerupId) end)
					end
				end))
			end)
		end
	end

	function App.getDungeonService()
		return getExactKnitService("DungeonService")
	end

	function App.executeAutoPlayDungeon()
		if not App.State.Running or not App.State.AutoPlayDungeon then return end
		local modeLbl = normalizeMode(App.State.DungeonMode, App.Data.DungeonModes, App.Data.DungeonModes[1] or "Basic")
		local modeIdx = 1
		for idx, lbl in ipairs(App.Data.DungeonModes or {}) do
			if lbl == modeLbl then
				modeIdx = idx
				break
			end
		end

		local svc = App.getDungeonService()
		if type(svc) ~= "table" then
			setDungeonStatus("Waiting for DungeonService...")
			return
		end
		ensureDungeonSignalsHooked(svc)

		local dc = getExactKnitController("DungeonController")
		local inDungeon = false
		if type(dc) == "table" and type(dc.isInDungeon) == "function" then
			local okD, resD = pcall(dc.isInDungeon, dc)
			if okD and resD == true then inDungeon = true end
		end
		if not inDungeon then
			local data = App.getLiveGameData and App.getLiveGameData() or nil
			if type(data) == "table" and data.isInDungeon == true then
				inDungeon = true
			end
		end
		if not inDungeon then
			local mapId = App.getCurrentMapId and App.getCurrentMapId() or nil
			if type(mapId) == "string" and string.find(string.lower(mapId), "dungeon", 1, true) then
				inDungeon = true
			end
		end

		if inDungeon then
			if App.recordWebhookSource then
				App.recordWebhookSource("minigame", "Dungeon (" .. modeLbl .. ")", 4.0)
			end
			keepDungeonInterfaceVisible()
			local room = nil
			pcall(function() room = game:GetService("CollectionService"):GetTagged("DungeonRoom")[1] end)
			if room then
				local spawnPart = room:FindFirstChild("PlayerSpawn")
				local char = LocalPlayer and LocalPlayer.Character
				local hrp = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
				if spawnPart and hrp and (hrp.Position - spawnPart.Position).Magnitude > 140 then
					pcall(function() hrp.CFrame = spawnPart.CFrame + Vector3.new(0, 3, 0) end)
				end
			end
			if svc.damage and type(svc.damage.Fire) == "function" then
				for _ = 1, 3 do
					if not App.State.Running or not App.State.AutoPlayDungeon then break end
					pcall(function() svc.damage:Fire() end)
					task.wait(0.04)
				end
			end
			setDungeonStatus("In dungeon (" .. modeLbl .. ")...")
			return
		end

		local now = os.clock()
		if (now - (App.lastDungeonStartAttemptAt or 0)) < 1.2 then
			return
		end
		App.lastDungeonStartAttemptAt = now

		if type(svc.startDungeon) ~= "function" then
			setDungeonStatus("Waiting for DungeonService:startDungeon...")
			return
		end

		pcall(function()
			if LocalPlayer and type(LocalPlayer.RequestStreamAroundAsync) == "function" then
				LocalPlayer:RequestStreamAroundAsync(Vector3.new(2926, -92, -1360), 4)
			end
		end)

		local ok, res = pcall(svc.startDungeon, svc, modeIdx)
		if ok and res == "success" then
			if App.recordWebhookSource then
				App.recordWebhookSource("minigame", "Dungeon (" .. modeLbl .. ")", 4.0)
			end
			setDungeonStatus("Starting (" .. modeLbl .. ")...")
			task.spawn(function()
				local CollectionService = game:GetService("CollectionService")
				for _ = 1, 25 do
					if not App.State.Running or not App.State.AutoPlayDungeon then break end
					local room = CollectionService:GetTagged("DungeonRoom")[1]
					local spawnPart = room and room:FindFirstChild("PlayerSpawn")
					if spawnPart then
						local char = LocalPlayer and LocalPlayer.Character
						local hrp = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
						if hrp then
							pcall(function() hrp.CFrame = spawnPart.CFrame + Vector3.new(0, 3, 0) end)
						end
						break
					end
					pcall(function()
						if LocalPlayer and type(LocalPlayer.RequestStreamAroundAsync) == "function" then
							LocalPlayer:RequestStreamAroundAsync(Vector3.new(2926, -92, -1360), 2)
						end
					end)
					task.wait(0.12)
				end
				keepDungeonInterfaceVisible()
				task.wait(0.5)
				keepDungeonInterfaceVisible()
			end)
			return
		end
		setDungeonStatus("Waiting (" .. tostring(res or "ticket/cooldown") .. ")")
	end

	function App.executeAutoEquipBestDungeonPets()
		if not App.State.Running or not App.State.AutoEquipBestDungeonPets then return end
		if _G.isTrading or App.activeTradePartner then return end
		local data = App.getLiveGameData()
		if type(data) ~= "table" or type(data.inventory) ~= "table" or type(data.inventory.pet) ~= "table" then return end

		local dSvc = App.getDungeonService()
		if type(dSvc) ~= "table" or type(dSvc.addPetToTeam) ~= "function" or type(dSvc.removePetFromTeam) ~= "function" then
			return
		end

		local petsDir = App.sharedPetsDir
		if not petsDir then
			pcall(function() petsDir = require(ReplicatedStorage.Shared.List.Pets.Pets) end)
			App.sharedPetsDir = petsDir
		end
		local utilMod = App.cachedUtilMod
		if not utilMod then
			pcall(function() utilMod = require(ReplicatedStorage.Shared.Util) end)
			App.cachedUtilMod = utilMod
		end
		local valuesTbl = App.valuesTableCache
		if not valuesTbl then
			pcall(function() valuesTbl = require(ReplicatedStorage.Shared.Values) end)
			App.valuesTableCache = valuesTbl
		end

		local itemUtils = (type(utilMod) == "table" and type(utilMod.itemUtils) == "table") and utilMod.itemUtils or nil
		local getItemFn = (itemUtils and type(itemUtils.getItemFromId) == "function") and itemUtils.getItemFromId or nil
		local createItemFn = (itemUtils and type(itemUtils.createItemFromData) == "function") and itemUtils.createItemFromData or nil

		local curTeam = type(data.dungeonTeam) == "table" and data.dungeonTeam or {}
		local curParts = {}
		for guid, cnt in pairs(curTeam) do
			curParts[#curParts + 1] = tostring(guid) .. ":" .. tostring(cnt)
		end
		table.sort(curParts)

		local stacks, totalAmt, rough = 0, 0, 0
		for _, rec in pairs(data.inventory.pet) do
			if type(rec) == "table" then
				stacks = stacks + 1
				totalAmt = totalAmt + (tonumber(rec.am) or 1)
				local nmLen = type(rec.nm) == "string" and #rec.nm or 0
				rough = rough + nmLen + (tonumber(rec.ti) or 0) * 7 + (rec.sh and 13 or 0)
			end
		end
		local sig = tostring(stacks) .. ":" .. tostring(totalAmt) .. ":" .. tostring(rough) .. "|" .. table.concat(curParts, ",")
		local now = os.clock()
		if App.lastDungeonPetInvSig == sig and (now - (App.lastDungeonPetCheckAt or 0)) < 8 then
			return
		end
		App.lastDungeonPetInvSig = sig
		App.lastDungeonPetCheckAt = now

		local limit = 8
		if type(valuesTbl) == "table" then
			local fn = valuesTbl.dungeonMaxEquip or valuesTbl.dungeonPetsEquipped or valuesTbl.petsEquipped
			if type(fn) == "function" then
				local okL, lim = pcall(fn, LocalPlayer, data)
				if okL and type(lim) == "number" and lim > 0 then limit = math.floor(lim) end
			end
		end

		local candidates = {}
		for guid, rec in pairs(data.inventory.pet) do
			if type(guid) == "string" and guid ~= "" and type(rec) == "table" and type(rec.nm) == "string" then
				local amt = math.floor(tonumber(rec.am) or 1)
				if amt > 0 then
					local cfg = type(petsDir) == "table" and petsDir[rec.nm] or nil
					local itemObj = nil
					if getItemFn then
						local okI, obj = pcall(getItemFn, data, guid)
						if okI and obj then itemObj = obj end
					end
					if not itemObj and createItemFn then
						local okI, obj = pcall(createItemFn, rec)
						if okI and obj then itemObj = obj end
					end
					local isDungeon = false
					local score = nil
					if itemObj and type(itemObj.getSpecialMultiplierName) == "function" then
						local okN, spName = pcall(itemObj.getSpecialMultiplierName, itemObj)
						if okN and spName == "dungeonDamage" then
							isDungeon = true
							if type(itemObj.getSpecialMultiplierAmount) == "function" then
								local okV, v = pcall(itemObj.getSpecialMultiplierAmount, itemObj)
								if okV and tonumber(v) then score = tonumber(v) end
							end
						elseif okN and type(spName) == "string" and string.find(string.lower(spName), "dungeon", 1, true) then
							isDungeon = true
							if type(itemObj.getSpecialMultiplierAmount) == "function" then
								local okV, v = pcall(itemObj.getSpecialMultiplierAmount, itemObj)
								if okV and tonumber(v) then score = tonumber(v) end
							end
						end
					end
					if not isDungeon and type(cfg) == "table" and (cfg.dungeon == true or cfg.isDungeon == true or cfg.dungeonDamage) then
						isDungeon = true
					end
					if isDungeon then
						if not score and type(cfg) == "table" then
							score = tonumber(cfg.dungeonDamage) or tonumber(cfg.dungeonPower) or tonumber(cfg.multiplier)
						end
						if not score and itemObj and type(itemObj.getMultiplier) == "function" then
							local okM, m = pcall(itemObj.getMultiplier, itemObj, data, { ignoreServer = true })
							if okM and tonumber(m) then score = tonumber(m) end
						end
						if not score then
							local tierMult = (tonumber(rec.ti) == 2 and 1.5) or (tonumber(rec.ti) == 3 and 2) or (tonumber(rec.ti) == 4 and 3) or (tonumber(rec.ti) == 5 and 5) or 1
							score = (tonumber(rec.mu) or 1) * tierMult
						end
						table.insert(candidates, { guid = guid, amt = amt, score = score })
					end
				end
			end
		end

		if #candidates == 0 then
			return
		end

		table.sort(candidates, function(a, b)
			if a.score ~= b.score then return a.score > b.score end
			if a.amt ~= b.amt then return a.amt > b.amt end
			return a.guid < b.guid
		end)

		local targetIds, targetCounts, parts = {}, {}, {}
		for _, row in ipairs(candidates) do
			if #targetIds >= limit then break end
			for _ = 1, row.amt do
				if #targetIds >= limit then break end
				targetIds[#targetIds + 1] = row.guid
				targetCounts[row.guid] = (targetCounts[row.guid] or 0) + 1
			end
		end
		for guid, cnt in pairs(targetCounts) do
			parts[#parts + 1] = guid .. ":" .. tostring(cnt)
		end
		table.sort(parts)
		local targetSig = table.concat(parts, "|")

		local needsUpdate = false
		for guid, cnt in pairs(curTeam) do
			if (tonumber(cnt) or 0) ~= (targetCounts[guid] or 0) then
				needsUpdate = true
				break
			end
		end
		if not needsUpdate then
			for guid, want in pairs(targetCounts) do
				if (tonumber(curTeam[guid]) or 0) ~= want then
					needsUpdate = true
					break
				end
			end
		end
		if not needsUpdate then
			App.lastDungeonEquippedSig = targetSig
			return
		end

		-- Sync team via DungeonService:removePetFromTeam / addPetToTeam (matches DungeonJoinFrame)
		local working = {}
		for guid, cnt in pairs(curTeam) do
			working[guid] = math.max(0, math.floor(tonumber(cnt) or 0))
		end

		for guid, curCnt in pairs(working) do
			local want = targetCounts[guid] or 0
			while curCnt > want and App.State.Running and App.State.AutoEquipBestDungeonPets do
				local okRm = pcall(dSvc.removePetFromTeam, dSvc, guid)
				curCnt = curCnt - 1
				working[guid] = curCnt
				if okRm then task.wait(0.03) else break end
			end
		end

		for _, guid in ipairs(targetIds) do
			if not App.State.Running or not App.State.AutoEquipBestDungeonPets then break end
			local cur = working[guid] or 0
			local want = targetCounts[guid] or 0
			if cur < want then
				local okAdd = pcall(dSvc.addPetToTeam, dSvc, guid)
				if okAdd then
					working[guid] = cur + 1
					task.wait(0.03)
				end
			end
		end

		App.lastDungeonEquippedSig = targetSig
		App.lastDungeonPetInvSig = nil
		setDungeonStatus("Equipped " .. tostring(#targetIds) .. " dungeon pet(s).")
	end

	function App.buildDungeonPage()
		local pg = createPage("Dungeon")
		pg.addGroupTitle("Dungeon Status")
		local stCard = pg.addRowCard(48, "Dungeon Status")
		label(stCard, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Dungeon Status", zindex = 5 })
		local stLbl = label(stCard, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = App.dungeonStatus or "Ready.", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
		App.fn.dungeonStatusUpdater = function(t) stLbl.Text = tostring(t or "Ready.") end

		pg.addGroupTitle("Dungeon Automation")
		makeModeDd(pg, "Game Mode", App.Data.DungeonModes, function() return App.State.DungeonMode end, function(v) App.State.DungeonMode = v end)
		addSwitchRow(pg, { title = "Auto Play", key = "AutoPlayDungeon", onToggle = function(a)
			if a then App.Ticks.DungeonPlay = 0 else setDungeonStatus("Ready.") end
		end })
		addSwitchRow(pg, { title = "Auto Equip Best Pet", sub = "Equips best dungeon pets into team slots", key = "AutoEquipBestDungeonPets", onToggle = function(a)
			if a then
				App.lastDungeonPetInvSig = nil
				App.lastDungeonEquippedSig = nil
				App.Ticks.DungeonPetEquip = 0
				task.spawn(function() pcall(App.executeAutoEquipBestDungeonPets) end)
			end
		end })
	end

	-- ==================== CHRISTMAS 2026 ====================
	local function getChristmasEventItemCount(itemName)
		local data = App.getLiveGameData()
		local inv = data and data.inventory and data.inventory.christmasEvent2026
		if type(inv) ~= "table" then return 0 end
		local total = 0
		for _, rec in pairs(inv) do
			if type(rec) == "table" and rec.nm == itemName then
				total = total + (tonumber(rec.am) or 1)
			end
		end
		return total
	end

	function App.getChristmasPrestigeMax()
		if App.cachedChristmasPrestigeMax then return App.cachedChristmasPrestigeMax end
		local n = 0
		pcall(function()
			local tbl = require(ReplicatedStorage.Shared.List.Christmas2026.ChristmasPrestige)
			if type(tbl) == "table" then n = #tbl end
		end)
		if n > 0 then App.cachedChristmasPrestigeMax = n end
		return n
	end

	function App.getChristmasTreeMax()
		if App.cachedChristmasTreeMax then return App.cachedChristmasTreeMax end
		local n = 0
		pcall(function()
			local tbl = require(ReplicatedStorage.Shared.List.Christmas2026.ChristmasTree)
			if type(tbl) == "table" then n = #tbl end
		end)
		if n > 0 then App.cachedChristmasTreeMax = n end
		return n
	end

	function App.getSantaPassMax()
		if App.cachedSantaPassMax then return App.cachedSantaPassMax end
		if not App.cachedSantaPassList then
			pcall(function()
				App.cachedSantaPassList = require(ReplicatedStorage.Shared.List.Christmas2026.SantaPass)
			end)
		end
		local tbl = App.cachedSantaPassList
		if type(tbl) == "table" and #tbl > 0 then
			App.cachedSantaPassMax = #tbl
			return #tbl
		end
		return 0
	end

	function App.formatQuestHumanText(qObj)
		if type(qObj) ~= "table" then return "Task" end
		local qId = tostring(qObj.quest or "")
		local amt = tonumber(qObj.amount) or 1
		local qTemplates = App.cachedQuestsTemplates
		if not qTemplates then
			pcall(function() qTemplates = require(ReplicatedStorage.Shared.List.Quests) end)
			App.cachedQuestsTemplates = qTemplates
		end
		local tmpl = type(qTemplates) == "table" and qTemplates[qId] or nil
		if type(tmpl) == "string" and tmpl ~= "" then
			local amtStr = formatNum(amt)
			local s = tmpl:gsub("%$a", amtStr)
			s = s:gsub("%$p", amt == 1 and "" or "s")
			s = s:gsub("%$s", tostring(qObj.name or ""))
			s = s:gsub("!$", "")
			return s
		end
		local spaced = qId:gsub("(%l)(%u)", "%1 %2")
		spaced = spaced:sub(1, 1):upper() .. spaced:sub(2)
		return spaced .. " (" .. formatNum(amt) .. ")"
	end

	function App.getElfTutelCatalog()
		if type(App.cachedElfTutelCatalog) == "table" then
			return App.cachedElfTutelCatalog
		end
		local out = { easy = {}, medium = {}, hard = {}, impossible = {} }
		local raw = nil
		pcall(function()
			raw = require(ReplicatedStorage.Shared.List.Christmas2026.ElfTutelQuests)
		end)
		if type(raw) == "table" then
			for _, diff in ipairs(App.Data.ElfTutelDifficulties or {}) do
				local bucket = raw[diff.key]
				if type(bucket) == "table" then
					for idx = 1, #bucket do
						local rec = bucket[idx]
						if type(rec) == "table" and type(rec.quest) == "table" then
							table.insert(out[diff.key], {
								idx = idx,
								quest = tostring(rec.quest.quest or ""),
								amount = tonumber(rec.quest.amount) or 1,
								text = App.formatQuestHumanText(rec.quest),
							})
						end
					end
				end
			end
			App.cachedElfTutelCatalog = out
		end
		return out
	end

	function App.executeAutoWinterRewards()
		if not App.State.Running or not App.State.AutoWinterRewards then return end
		local svc = getExactKnitService("ChristmasService")
		if type(svc) ~= "table" or type(svc.claimWinterReward) ~= "function" then return end
		for _ = 1, 12 do
			if not App.State.Running or not App.State.AutoWinterRewards then break end
			if App.flushWebhookNow then App.flushWebhookNow() end
			local ok, res = pcall(function() return svc:claimWinterReward() end)
			if not ok or not res then break end
			if App.flushWebhookSource then App.flushWebhookSource("event", "Winter Rewards", 2.0, nil, true) end
			task.wait(0.02)
		end
	end

	function App.executeAutoChristmasUpgrade()
		if not App.State.Running or not App.State.AutoChristmasUpgrade then return end
		local svc = getExactKnitService("ChristmasService")
		if type(svc) ~= "table" or type(svc.buyChristmasUpgrade) ~= "function" then return end
		if type(App.cachedChristmasUpgrades) ~= "table" then
			pcall(function()
				App.cachedChristmasUpgrades = require(ReplicatedStorage.Shared.List.Christmas2026.ChristmasUpgrades)
			end)
		end
		local list = App.cachedChristmasUpgrades
		if type(list) ~= "table" then return end
		local selMap = type(App.State.SelectedChristmasUpgrades) == "table" and App.State.SelectedChristmasUpgrades or {}
		local data = App.getLiveGameData()
		local curLevels = (type(data) == "table" and type(data.christmasUpgrades2026) == "table") and data.christmasUpgrades2026 or {}
		local candyBal = type(data) == "table" and tonumber(data.christmasCandy) or nil
		for _, entry in ipairs(App.Data.ChristmasUpgrades or {}) do
			if not App.State.Running or not App.State.AutoChristmasUpgrade then break end
			if selMap[entry.label] then
				local cfg = list[entry.id]
				if type(cfg) == "table" and type(cfg.upgrades) == "table" then
					local lvl = tonumber(curLevels[entry.id]) or 0
					local nextUpg = cfg.upgrades[lvl + 1]
					if type(nextUpg) == "table" then
						local cost = tonumber(nextUpg.cost)
						if not cost or not candyBal or candyBal >= cost then
							local ok, res = pcall(function() return svc:buyChristmasUpgrade(entry.id) end)
							if ok and res == true and cost and candyBal then
								candyBal = candyBal - cost
							end
							task.wait(0.04)
						end
					end
				end
			end
		end
	end

	function App.executeAutoChristmasPrestige()
		if not App.State.Running or not App.State.AutoChristmasPrestige then return end
		local svc = getExactKnitService("ChristmasService")
		if type(svc) ~= "table" or type(svc.claimChristmasPrestige) ~= "function" then return end
		if App.flushWebhookNow then App.flushWebhookNow() end
		local ok, res = pcall(function() return svc:claimChristmasPrestige() end)
		if ok and res then
			if App.flushWebhookSource then App.flushWebhookSource("event", "Christmas Prestige", 2.0, nil, true) end
			if App.fn.christmasProgressUpdater then
				pcall(App.fn.christmasProgressUpdater)
			end
		end
	end

	function App.executeAutoChristmasTree()
		if not App.State.Running or not App.State.AutoChristmasTree then return end
		local svc = getExactKnitService("ChristmasService")
		if type(svc) ~= "table" or type(svc.claimChristmasTree2026) ~= "function" then return end
		if App.flushWebhookNow then App.flushWebhookNow() end
		local ok, res = pcall(function() return svc:claimChristmasTree2026() end)
		if ok and res then
			if App.flushWebhookSource then App.flushWebhookSource("event", "Christmas Tree", 2.0, nil, true) end
			if App.fn.christmasProgressUpdater then
				pcall(App.fn.christmasProgressUpdater)
			end
		end
	end

	function App.executeAutoChristmasClasses()
		if not App.State.Running or not App.State.AutoChristmasClasses then return end
		local svc = getExactKnitService("ChristmasClassesService")
		if type(svc) ~= "table" or type(svc.roll) ~= "function" then return end
		local bags = getChristmasEventItemCount("santaBag")
		if bags <= 0 then return end

		local targetOdds = 1.5
		local targetLbl = tostring(App.State.ChristmasClassTarget or "Toymaker (1.5%)")
		for _, c in ipairs(App.Data.ChristmasClasses or {}) do
			if c.label == targetLbl then
				targetOdds = c.odds
				break
			end
		end

		local data = App.getLiveGameData()
		if type(data) == "table" and type(data.christmasClassSlots2026) == "table" and data.christmasClassEquippedSlot2026 then
			local curId = data.christmasClassSlots2026[data.christmasClassEquippedSlot2026]
			if curId then
				if not App.cachedChristmasClasses then
					pcall(function()
						App.cachedChristmasClasses = require(ReplicatedStorage.Shared.List.Christmas2026.ChristmasClasses)
					end)
				end
				local cfg = type(App.cachedChristmasClasses) == "table" and App.cachedChristmasClasses[curId]
				if type(cfg) == "table" and tonumber(cfg.odds) and tonumber(cfg.odds) <= targetOdds then
					return
				end
			end
		end
		if App.flushWebhookNow then App.flushWebhookNow() end
		local okR, resR = pcall(function() return svc:roll() end)
		if okR and resR ~= false and App.flushWebhookSource then
			App.flushWebhookSource("event", "Christmas Classes", 2.0, nil, true)
		end
	end

	local function getDeliveryPileRemaining(data)
		if type(data) ~= "table" then return 50 end
		local resetTime, giftsInPile = 3600, 50
		pcall(function()
			local dr = require(ReplicatedStorage.Shared.List.Christmas2026.DeliveryRewards)
			if type(dr) == "table" then
				resetTime = tonumber(dr.pileResetTime) or resetTime
				giftsInPile = tonumber(dr.giftsInPile) or giftsInPile
			end
		end)
		local curCycle = math.floor(os.time() / resetTime)
		if tonumber(data.christmasDeliveryCycle) == curCycle then
			return math.max(0, giftsInPile - (tonumber(data.christmasDeliveryTaken) or 0))
		end
		return giftsInPile
	end

	local function getChristmasCurrencyAmount(data, currencyName)
		if type(data) ~= "table" or type(currencyName) ~= "string" then return 0 end
		local okU, utilMod = pcall(function()
			return App.cachedUtilMod or require(ReplicatedStorage.Shared.Util)
		end)
		if okU and type(utilMod) == "table" then
			App.cachedUtilMod = utilMod
			if type(utilMod.itemUtils) == "table" and type(utilMod.itemUtils.getItemFromNameAndClass) == "function" then
				local okI, itemObj = pcall(utilMod.itemUtils.getItemFromNameAndClass, data, currencyName, "currency")
				if okI and itemObj and type(itemObj.getAmount) == "function" then
					local okA, amt = pcall(itemObj.getAmount, itemObj)
					if okA and type(amt) == "number" then return amt end
				end
			end
		end
		if type(data[currencyName]) == "number" then return data[currencyName] end
		local invCur = data.inventory and data.inventory.currency
		if type(invCur) == "table" then
			local total = 0
			for _, rec in pairs(invCur) do
				if type(rec) == "table" and rec.nm == currencyName then
					total = total + (tonumber(rec.am) or 0)
				end
			end
			return total
		end
		return 0
	end

	local function getCharacterHrp()
		local char = LocalPlayer and LocalPlayer.Character
		return char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart) or nil
	end

	local function getCharacterHum()
		local char = LocalPlayer and LocalPlayer.Character
		return char and char:FindFirstChildOfClass("Humanoid") or nil
	end

	function App.restoreSnowmanWalkSpeed()
		if App.savedSnowmanWalkSpeed then
			local hum = getCharacterHum()
			if hum then
				pcall(function() hum.WalkSpeed = App.savedSnowmanWalkSpeed end)
			end
			App.savedSnowmanWalkSpeed = nil
		end
	end

	local function cacheDeliveryTargets()
		local CollectionService = game:GetService("CollectionService")
		if type(App.christmasHouseCache) ~= "table" then
			App.christmasHouseCache = {}
		end
		for _, p in ipairs(CollectionService:GetTagged("christmasDeliveryPile")) do
			if p and p.Parent then
				App.christmasPileCf = p:IsA("BasePart") and p.CFrame or p:GetPivot()
				break
			end
		end
		local map = {}
		for _, hp in ipairs(CollectionService:GetTagged("christmasDelivery")) do
			if hp and hp.Parent then
				local hId = hp:GetAttribute("house")
				if hId ~= nil then
					local cf = hp:IsA("BasePart") and hp.CFrame or hp:GetPivot()
					App.christmasHouseCache[tostring(hId)] = { part = hp, cf = cf }
					map[tostring(hId)] = hp
				end
			end
		end
		return map
	end

	local function streamAndFindHouse(targetIds)
		local CollectionService = game:GetService("CollectionService")
		local map = cacheDeliveryTargets()
		for idKey in pairs(targetIds) do
			local hp = map[idKey]
			if hp and hp.Parent then return hp end
		end
		local anchors = {
			Vector3.new(1395, 11, 1959),
			Vector3.new(1150, 15, 1959),
			Vector3.new(1640, 15, 1959),
			Vector3.new(1395, 15, 1710),
			Vector3.new(1395, 15, 2210),
			Vector3.new(1150, 15, 1710),
			Vector3.new(1640, 15, 2210),
			Vector3.new(-935, 14, 1880),
			Vector3.new(-269, 10, 1),
			Vector3.new(0, 15, 0),
		}
		for _, pos in ipairs(anchors) do
			if not App.State.Running then break end
			pcall(function()
				if LocalPlayer and type(LocalPlayer.RequestStreamAroundAsync) == "function" then
					LocalPlayer:RequestStreamAroundAsync(pos, 2)
				end
			end)
			map = cacheDeliveryTargets()
			for idKey in pairs(targetIds) do
				local hp = map[idKey]
				if hp and hp.Parent then return hp end
			end
		end
		for _, desc in ipairs(workspace:GetDescendants()) do
			if desc:IsA("BasePart") or desc:IsA("Model") then
				local hId = desc:GetAttribute("house")
				if hId ~= nil and targetIds[tostring(hId)] then
					return desc
				end
			end
		end
		return nil
	end

	local function runChristmasDeliveryStep()
		local now = os.clock()
		if (now - (App.lastDeliveryRemoteAt or 0)) < 1.1 then
			return false
		end
		local svc = getExactKnitService("ChristmasDeliveryService")
		if type(svc) ~= "table" then return false end
		local CollectionService = game:GetService("CollectionService")
		local data = App.getLiveGameData()
		local gifts = type(data) == "table" and data.christmasDeliveryGifts
		local hrp = getCharacterHrp()

		if type(gifts) ~= "table" or #gifts == 0 then
			if getDeliveryPileRemaining(data) <= 0 then
				return false
			end
			if type(svc.takeGifts) ~= "function" then return false end
			-- Try remote take first without teleporting
			App.lastDeliveryRemoteAt = os.clock()
			local okT, resT = pcall(function() return svc:takeGifts() end)
			if okT and resT == true then
				return true
			end
			-- Fallback: server likely requires proximity to the gift pile (stay there, no snap-back)
			cacheDeliveryTargets()
			local pile = CollectionService:GetTagged("christmasDeliveryPile")[1]
			if not pile then
				for _, pos in ipairs({ Vector3.new(1395, 11, 1959), Vector3.new(-935, 14, 1880), Vector3.new(0, 15, 0) }) do
					pcall(function()
						if LocalPlayer and type(LocalPlayer.RequestStreamAroundAsync) == "function" then
							LocalPlayer:RequestStreamAroundAsync(pos, 2)
						end
					end)
					pile = CollectionService:GetTagged("christmasDeliveryPile")[1]
					if pile then break end
				end
			end
			local targetCf = (pile and (pile:IsA("BasePart") and pile.CFrame or pile:GetPivot())) or App.christmasPileCf
			if targetCf and hrp and (hrp.Position - targetCf.Position).Magnitude > 14 then
				hrp.CFrame = targetCf + Vector3.new(0, 7, 0)
				task.wait(0.22)
				if (os.clock() - (App.lastDeliveryRemoteAt or 0)) < 1.08 then
					task.wait(1.08 - (os.clock() - (App.lastDeliveryRemoteAt or 0)))
				end
				App.lastDeliveryRemoteAt = os.clock()
				okT, resT = pcall(function() return svc:takeGifts() end)
				return okT and resT == true
			end
			return false
		end

		if type(svc.deliverGifts) ~= "function" then
			return false
		end

		local wanted = {}
		for _, hId in ipairs(gifts) do
			wanted[tostring(hId)] = true
		end

		if svc.setIsInSnowmanZone and type(svc.setIsInSnowmanZone.Fire) == "function" then
			pcall(function() svc.setIsInSnowmanZone:Fire(false) end)
		end

		local housePart = streamAndFindHouse(wanted)
		if not housePart then
			for idKey in pairs(wanted) do
				local cached = App.christmasHouseCache and App.christmasHouseCache[idKey]
				if cached and cached.cf and hrp then
					hrp.CFrame = cached.cf + Vector3.new(0, 3, 0)
					task.wait(0.25)
					housePart = streamAndFindHouse(wanted)
					if housePart then break end
				end
			end
		end
		if not housePart then
			return false
		end

		-- Try remote deliver FIRST without moving
		App.lastDeliveryRemoteAt = os.clock()
		if App.flushWebhookNow then App.flushWebhookNow() end
		local okD, resD = pcall(function() return svc:deliverGifts(housePart) end)
		if okD and resD == true then
			if App.flushWebhookSource then App.flushWebhookSource("event", "Christmas Delivery", 2.0, nil, true) end
			return true
		end

		-- Fallback: move to the house and deliver (DO NOT snap back to previous position)
		if hrp then
			local cf = housePart:IsA("BasePart") and housePart.CFrame or housePart:GetPivot()
			if (hrp.Position - cf.Position).Magnitude > 12 then
				hrp.CFrame = cf + Vector3.new(0, 3, 0)
				task.wait(0.24)
			end
		end
		if (os.clock() - (App.lastDeliveryRemoteAt or 0)) < 1.08 then
			task.wait(1.08 - (os.clock() - (App.lastDeliveryRemoteAt or 0)))
		end
		App.lastDeliveryRemoteAt = os.clock()
		if App.flushWebhookNow then App.flushWebhookNow() end
		okD, resD = pcall(function() return svc:deliverGifts(housePart) end)
		if okD and resD == true and App.flushWebhookSource then
			App.flushWebhookSource("event", "Christmas Delivery", 2.0, nil, true)
		end
		return okD and resD == true
	end

	function App.executeAutoDeliveryGift()
		if not App.State.Running or not App.State.AutoDeliveryGift then return end
		runChristmasDeliveryStep()
	end

	local function runChristmasSnowmanStep(forcedMode)
		local smSvc = getExactKnitService("ChristmasSnowmanService")
		if type(smSvc) ~= "table" then return false end
		local CollectionService = game:GetService("CollectionService")
		local dSvc = getExactKnitService("ChristmasDeliveryService")

		local snowLayers, respawnTime = 7, 12
		local arenaPos = Vector3.new(-930.7, 8, 1925)
		local autoCf = CFrame.lookAt(arenaPos, Vector3.new(-930.7, 8, 1950.6))
		pcall(function()
			local cfg = require(ReplicatedStorage.Shared.List.Christmas2026.SnowmanConfig)
			if type(cfg) == "table" then
				snowLayers = tonumber(cfg.snowLayers) or snowLayers
				respawnTime = tonumber(cfg.snowRespawnTime) or respawnTime
				if typeof(cfg.autoCollectingCFrame) == "CFrame" then
					autoCf = cfg.autoCollectingCFrame
					arenaPos = autoCf.Position
				end
			end
		end)

		local hrp = getCharacterHrp()
		local hum = getCharacterHum()
		if not hrp then return false end

		local mode = tostring(forcedMode or App.State.SnowmanFarmMode or "Legit Farm")
		local tiles = CollectionService:GetTagged("christmasSnowTile")
		if #tiles == 0 then
			pcall(function()
				if LocalPlayer and type(LocalPlayer.RequestStreamAroundAsync) == "function" then
					LocalPlayer:RequestStreamAroundAsync(arenaPos, 4)
				end
			end)
			tiles = CollectionService:GetTagged("christmasSnowTile")
		end

		local nowClock = os.clock()
		if (nowClock - (App.lastSnowmanZonePing or 0)) >= 5 then
			App.lastSnowmanZonePing = nowClock
			if type(dSvc) == "table" and dSvc.setIsInSnowmanZone and type(dSvc.setIsInSnowmanZone.Fire) == "function" then
				pcall(function() dSvc.setIsInSnowmanZone:Fire(true) end)
			end
		end

		if type(App.snowmanTileCooldowns) ~= "table" then
			App.snowmanTileCooldowns = setmetatable({}, { __mode = "k" })
		end

		local data = App.getLiveGameData()
		local maxCap, collectRange = 25, 3
		pcall(function()
			local valuesTbl = App.valuesTableCache or require(ReplicatedStorage.Shared.Values)
			if type(valuesTbl) == "table" then
				if type(valuesTbl.christmasBackpackCapacity) == "function" then
					local c = valuesTbl.christmasBackpackCapacity(LocalPlayer, data)
					if type(c) == "number" and c == c and c > 0 then maxCap = c end
				end
				if type(valuesTbl.christmasCollectingRange) == "function" then
					local r = valuesTbl.christmasCollectingRange(LocalPlayer, data)
					if type(r) == "number" and r == r and r > 0 then collectRange = r end
				end
			end
		end)
		local isFiniteCap = (type(maxCap) == "number") and (maxCap == maxCap) and (maxCap < math.huge) and (maxCap <= 50000)
		local depositCap = isFiniteCap and maxCap or 5000

		local liveSnow = type(data) == "table" and tonumber(data.snowmanSnow2026) or nil
		if liveSnow ~= nil and (nowClock - (App.lastSnowCollectAt or 0)) > 0.7 then
			App.snowmanCarriedSnow = liveSnow
		end
		local curSnow = math.max(liveSnow or 0, tonumber(App.snowmanCarriedSnow) or 0)

		if type(smSvc.rebirth) == "function" and (nowClock - (App.lastSnowmanRebirthCheck or 0)) >= 3.0 and (nowClock - (App.lastSnowRemoteAt or 0)) >= 1.2 then
			App.lastSnowmanRebirthCheck = nowClock
			App.lastSnowRemoteAt = nowClock
			pcall(function() return smSvc:rebirth() end)
		end

		local depPart = CollectionService:GetTagged("christmasSnowmanDeposit")[1]

		local function buildSnowmanSweepList(tileList)
			local rows = {}
			local rowKeys = {}
			for _, tile in ipairs(tileList) do
				if tile and tile.Parent then
					local rk = math.floor(tile.Position.Z / 6)
					if not rows[rk] then
						rows[rk] = {}
						table.insert(rowKeys, rk)
					end
					table.insert(rows[rk], tile)
				end
			end
			table.sort(rowKeys)
			local ordered = {}
			for rIdx, rk in ipairs(rowKeys) do
				local rTiles = rows[rk]
				table.sort(rTiles, function(a, b)
					if rIdx % 2 == 1 then
						return a.Position.X < b.Position.X
					else
						return a.Position.X > b.Position.X
					end
				end)
				for _, t in ipairs(rTiles) do
					table.insert(ordered, t)
				end
			end
			return ordered
		end

		if mode == "Teleport Farm" then
			App.restoreSnowmanWalkSpeed()
			-- Deposit when backpack is full (respecting game's >= 1s deposit cooldown)
			if type(smSvc.depositSnow) == "function" and curSnow > 0 and curSnow >= depositCap then
				if (nowClock - (App.lastSnowDepositAt or 0)) >= 1.08 then
					if depPart then
						local depCf = depPart:IsA("BasePart") and depPart.CFrame or depPart:GetPivot()
						hrp.CFrame = depCf + Vector3.new(0, 6.5, 0)
						task.wait(0.03)
					end
					App.lastSnowDepositAt = os.clock()
					App.lastSnowRemoteAt = os.clock()
					if App.flushWebhookNow then App.flushWebhookNow() end
					local okDep, resDep = pcall(function() return smSvc:depositSnow() end)
					if okDep and resDep ~= false then
						App.snowmanCarriedSnow = 0
						if App.flushWebhookSource then App.flushWebhookSource("event", "Snowman Level Rewards", 2.0, nil, true) end
					end
					return okDep and resDep ~= false
				end
				return false
			end

			-- High-speed end-to-end snake sweep across ALL snow tiles
			if type(smSvc.collectSnowRIKTIG) == "function" and #tiles > 0 and curSnow < depositCap then
				if not App.snowmanSweepTiles or #App.snowmanSweepTiles ~= #tiles or (nowClock - (App.snowmanSweepBuiltAt or 0)) > 15 then
					App.snowmanSweepTiles = buildSnowmanSweepList(tiles)
					App.snowmanSweepBuiltAt = nowClock
					if not App.snowmanSweepIdx or App.snowmanSweepIdx > #App.snowmanSweepTiles then
						App.snowmanSweepIdx = 1
					end
				end
				local sweep = App.snowmanSweepTiles
				local total = #sweep
				if total == 0 then return false end

				local budget = math.min(math.max(1, collectRange), math.max(1, depositCap - curSnow))
				local batch = {}
				local addedLayers = 0
				local sweptAny = false
				local visited = 0
				while visited < total and addedLayers < budget and #batch < 12 do
					visited += 1
					local idx = App.snowmanSweepIdx or 1
					if idx > total then idx = 1 end
					local tile = sweep[idx]
					App.snowmanSweepIdx = (idx % total) + 1
					if tile and tile.Parent and (App.snowmanTileCooldowns[tile] or 0) <= nowClock then
						local take = math.min(snowLayers, budget - addedLayers)
						if take > 0 then
							hrp.CFrame = tile.CFrame + Vector3.new(0, 3.2, 0)
							table.insert(batch, { tile = tile, layers = take })
							addedLayers = addedLayers + take
							sweptAny = true
							if #batch % 3 == 0 then task.wait(0.01) end
						end
					end
				end
				if sweptAny and #batch > 0 and (os.clock() - (App.lastSnowCollectAt or 0)) >= 0.26 then
					App.lastSnowCollectAt = os.clock()
					App.lastSnowRemoteAt = os.clock()
					local okC, resC, newSnow = pcall(function() return smSvc:collectSnowRIKTIG(batch) end)
					if okC and resC then
						local tDone = os.clock()
						for _, item in ipairs(batch) do
							App.snowmanTileCooldowns[item.tile] = tDone + respawnTime + 0.3
						end
						if tonumber(newSnow) then
							App.snowmanCarriedSnow = tonumber(newSnow)
						else
							App.snowmanCarriedSnow = curSnow + addedLayers
						end
						-- Immediate deposit once full
						if App.snowmanCarriedSnow >= depositCap and type(smSvc.depositSnow) == "function" and (os.clock() - (App.lastSnowDepositAt or 0)) >= 1.08 then
							if depPart then
								local depCf = depPart:IsA("BasePart") and depPart.CFrame or depPart:GetPivot()
								hrp.CFrame = depCf + Vector3.new(0, 6.5, 0)
								task.wait(0.02)
							end
							App.lastSnowDepositAt = os.clock()
							if App.flushWebhookNow then App.flushWebhookNow() end
							local okDep, resDep = pcall(function() return smSvc:depositSnow() end)
							if okDep and resDep ~= false then
								App.snowmanCarriedSnow = 0
								if App.flushWebhookSource then App.flushWebhookSource("event", "Snowman Level Rewards", 2.0, nil, true) end
							end
						end
						return true
					end
				end
			end
			return false
		end

		-- Legit Farm / Fast Legit Farm (physical Humanoid movement across floor snow tiles + deposit pad)
		if hum then
			if mode == "Fast Legit Farm" then
				if not App.savedSnowmanWalkSpeed then
					App.savedSnowmanWalkSpeed = hum.WalkSpeed
				end
				if hum.WalkSpeed ~= 118 then
					hum.WalkSpeed = 118
				end
			else
				App.restoreSnowmanWalkSpeed()
			end
		end

		if (hrp.Position - arenaPos).Magnitude > 210 then
			hrp.CFrame = autoCf + Vector3.new(0, 2, 0)
			task.wait(0.1)
		end

		if curSnow >= depositCap and depPart then
			local depPos = depPart:IsA("BasePart") and depPart.Position or depPart:GetPivot().Position
			local flatDist = ((hrp.Position - depPos) * Vector3.new(1, 0, 1)).Magnitude
			if flatDist > 11 then
				if hum then hum:MoveTo(depPos) end
			else
				if hum then hum:MoveTo(hrp.Position) end
				if type(smSvc.depositSnow) == "function" and (liveSnow == nil or liveSnow > 0) and (nowClock - (App.lastSnowDepositAt or 0)) >= 1.15 then
					App.lastSnowDepositAt = nowClock
					App.lastSnowRemoteAt = nowClock
					if App.flushWebhookNow then App.flushWebhookNow() end
					local okDep, resDep = pcall(function() return smSvc:depositSnow() end)
					if okDep and resDep ~= false then
						App.snowmanCarriedSnow = 0
						if App.flushWebhookSource then App.flushWebhookSource("event", "Snowman Level Rewards", 2.0, nil, true) end
					end
				end
			end
			return false
		end

		if #tiles > 0 and hum then
			local curTgt = App.legitSnowTarget
			local timeoutSec = (mode == "Fast Legit Farm") and 4.0 or 2.8
			local reachDist = (mode == "Fast Legit Farm") and 6.0 or 4.5
			local needNew = (not curTgt) or (not curTgt.Parent)
				or ((nowClock - (App.legitSnowTargetAt or 0)) > timeoutSec)
				or (((curTgt.Position - hrp.Position) * Vector3.new(1, 0, 1)).Magnitude <= reachDist)
			if needNew then
				local bestTile = nil
				if mode == "Fast Legit Farm" then
					-- Long-distance crossing: sweep far opposite end of the entire snow field!
					local farCandidates = {}
					local allValid = {}
					for _, tile in ipairs(tiles) do
						if tile and tile.Parent and tile ~= curTgt then
							local d = ((tile.Position - hrp.Position) * Vector3.new(1, 0, 1)).Magnitude
							table.insert(allValid, { tile = tile, dist = d })
							if d >= 55 then
								table.insert(farCandidates, { tile = tile, dist = d })
							end
						end
					end
					local pool = (#farCandidates > 0) and farCandidates or allValid
					if #pool > 0 then
						table.sort(pool, function(a, b) return a.dist > b.dist end)
						local topN = math.max(1, math.min(#pool, math.floor(#pool * 0.25)))
						bestTile = pool[math.random(1, topN)].tile
					end
				else
					local candidates = {}
					for _, tile in ipairs(tiles) do
						if tile and tile.Parent and tile ~= curTgt then
							local d = ((tile.Position - hrp.Position) * Vector3.new(1, 0, 1)).Magnitude
							if d >= 14 and d <= 95 then
								table.insert(candidates, { tile = tile, dist = d })
							end
						end
					end
					if #candidates > 0 then
						bestTile = candidates[math.random(1, #candidates)].tile
					else
						bestTile = tiles[math.random(1, #tiles)]
					end
				end
				if bestTile then
					App.legitSnowTarget = bestTile
					App.legitSnowTargetAt = nowClock
					curTgt = bestTile
				end
			end
			if curTgt and curTgt.Parent then
				hum:MoveTo(curTgt.Position)
			end
		end
		return true
	end

	function App.executeAutoSnowman()
		if not App.State.Running or not App.State.AutoSnowman then
			App.restoreSnowmanWalkSpeed()
			return
		end
		runChristmasSnowmanStep(App.State.SnowmanFarmMode)
	end

	function App.executeAutoSnowmanUpgrades()
		if not App.State.Running or not App.State.AutoSnowmanUpgrades then return end
		local smSvc = getExactKnitService("ChristmasSnowmanService")
		if type(smSvc) ~= "table" or type(smSvc.buySnowmanUpgrade) ~= "function" then return end
		if type(App.cachedSnowmanUpgrades) ~= "table" then
			pcall(function()
				App.cachedSnowmanUpgrades = require(ReplicatedStorage.Shared.List.Christmas2026.SnowmanUpgrades)
			end)
		end
		local list = App.cachedSnowmanUpgrades
		if type(list) ~= "table" then return end
		local data = App.getLiveGameData()
		if type(data) ~= "table" then return end
		local selMap = type(App.State.SelectedSnowmanUpgrades) == "table" and App.State.SelectedSnowmanUpgrades or {}
		local levels = type(data.snowmanUpgrades2026) == "table" and data.snowmanUpgrades2026 or {}
		local snowballs = getChristmasCurrencyAmount(data, "snowball2026")

		for _, opt in ipairs(App.Data.SnowmanUpgrades or {}) do
			if not App.State.Running or not App.State.AutoSnowmanUpgrades then break end
			if selMap[opt.label] then
				local cfg = list[opt.id]
				if type(cfg) == "table" and type(cfg.upgrades) == "table" then
					local curLvl = tonumber(levels[opt.id]) or 0
					local nextUpg = cfg.upgrades[curLvl + 1]
					if type(nextUpg) == "table" then
						local cost = tonumber(nextUpg.cost) or 0
						if snowballs >= cost then
							local ok, res = pcall(function() return smSvc:buySnowmanUpgrade(opt.id) end)
							if ok and res ~= false then
								snowballs = snowballs - cost
								task.wait(0.05)
							end
						end
					end
				end
			end
		end
	end

	function App.executeAutoChristmasBackpackUpgrader()
		if not App.State.Running or not App.State.AutoChristmasBackpackUpgrader then return end
		local smSvc = getExactKnitService("ChristmasSnowmanService")
		if type(smSvc) ~= "table" or type(smSvc.upgradeBackpack) ~= "function" then return end
		local data = App.getLiveGameData()
		if type(data) ~= "table" then return end
		if not App.cachedChristmasEvent2026 then
			pcall(function() App.cachedChristmasEvent2026 = require(ReplicatedStorage.Shared.List.Items.ChristmasEvent2026) end)
		end
		if not App.cachedBackpackUpgrader then
			pcall(function() App.cachedBackpackUpgrader = require(ReplicatedStorage.Shared.List.Christmas2026.BackpackUpgrader) end)
		end
		local utilMod = App.cachedUtilMod
		if not utilMod then
			pcall(function() utilMod = require(ReplicatedStorage.Shared.Util) end)
			App.cachedUtilMod = utilMod
		end
		local smUtils = type(utilMod) == "table" and utilMod.snowmanUtils or nil
		local evList = App.cachedChristmasEvent2026
		local upgList = App.cachedBackpackUpgrader
		if type(smUtils) ~= "table" or type(smUtils.getCurrentBackpack) ~= "function" or type(smUtils.getBackpackFromIndex) ~= "function" then
			return
		end
		local curBp, _, curIdx = smUtils.getCurrentBackpack(data)
		if curBp and type(evList) == "table" and type(evList[curBp]) == "table" and evList[curBp].infinite == true then
			return
		end
		local nextBp = smUtils.getBackpackFromIndex((tonumber(curIdx) or 1) + 1)
		if not nextBp or type(upgList) ~= "table" or type(upgList[nextBp]) ~= "table" then return end
		local reqs = upgList[nextBp].required
		if type(reqs) == "table" and type(utilMod.itemUtils) == "table" then
			for _, reqItem in ipairs(reqs) do
				local nm = reqItem.getName and reqItem:getName()
				local cl = reqItem.getClass and reqItem:getClass()
				local reqAmt = reqItem.getAmount and reqItem:getAmount() or 0
				if nm and cl and reqAmt > 0 then
					local ownedObj = utilMod.itemUtils.getItemFromNameAndClass(data, nm, cl)
					local ownedAmt = ownedObj and ownedObj.getAmount and ownedObj:getAmount() or 0
					if ownedAmt < reqAmt then
						return
					end
				end
			end
		end
		pcall(function() return smSvc:upgradeBackpack() end)
	end

	function App.executeAutoWinterShop()
		if not App.State.Running or not App.State.AutoWinterShop then return end
		local svc = getExactKnitService("ChristmasService")
		if type(svc) ~= "table" or type(svc.buyWinterShop) ~= "function" then return end
		if type(App.cachedWinterShop) ~= "table" then
			pcall(function()
				App.cachedWinterShop = require(ReplicatedStorage.Shared.List.Christmas2026.WinterShop)
			end)
		end
		local ws = App.cachedWinterShop
		if type(ws) ~= "table" then return end
		local data = App.getLiveGameData()
		if type(data) ~= "table" then return end
		local selMap = type(App.State.SelectedWinterShopItems) == "table" and App.State.SelectedWinterShopItems or {}
		local boughtMap = type(data.winterShop) == "table" and data.winterShop or {}
		local snowballs = getChristmasCurrencyAmount(data, "snowball2026")
		local globalBoughtMap = {}
		pcall(function()
			if svc.winterShopStock and type(svc.winterShopStock.Get) == "function" then
				local g = svc.winterShopStock:Get()
				if type(g) == "table" then globalBoughtMap = g end
			end
		end)

		for _, opt in ipairs(App.Data.WinterShopItems or {}) do
			if not App.State.Running or not App.State.AutoWinterShop then break end
			if selMap[opt.label] then
				local curBought = tonumber(boughtMap[opt.id]) or 0
				if opt.kind == "player" and type(ws.player) == "table" and type(ws.player[opt.id]) == "table" then
					local cfg = ws.player[opt.id]
					local maxStock = tonumber(cfg.stock) or 1
					if curBought < maxStock and type(cfg.prices) == "table" then
						local price = tonumber(cfg.prices[curBought + 1])
						if price and snowballs >= price then
							if App.flushWebhookNow then App.flushWebhookNow() end
							local ok, res = pcall(function() return svc:buyWinterShop(opt.id) end)
							if ok and res ~= false then
								if App.flushWebhookSource then App.flushWebhookSource("shop", "Winter Shop", 2.0, nil, true) end
								snowballs = snowballs - price
								task.wait(0.06)
							end
						end
					end
				elseif opt.kind == "global" and type(ws.global) == "table" and type(ws.global[opt.id]) == "table" then
					local cfg = ws.global[opt.id]
					local perPlayer = tonumber(cfg.perPlayer) or 1
					local gBought = tonumber(globalBoughtMap[opt.id]) or 0
					local maxGlobal = tonumber(cfg.stock) or 0
					if curBought < perPlayer and gBought < maxGlobal and type(cfg.price) == "function" then
						local okP, price = pcall(cfg.price, gBought)
						if okP and type(price) == "number" and snowballs >= price then
							if App.flushWebhookNow then App.flushWebhookNow() end
							local ok, res = pcall(function() return svc:buyWinterShop(opt.id) end)
							if ok and res ~= false then
								if App.flushWebhookSource then App.flushWebhookSource("shop", "Winter Shop", 2.0, nil, true) end
								snowballs = snowballs - price
								task.wait(0.06)
							end
						end
					end
				end
			end
		end
	end

	local function runSnowballMachineStep(forcedMode)
		local svc = getExactKnitService("ChristmasService")
		if type(svc) ~= "table" or type(svc.snowballMachine) ~= "function" then return false end
		local data = App.getLiveGameData()
		if type(data) ~= "table" then return false end
		local mode = tostring(forcedMode or App.State.SnowballCraftMode or "All Owned")
		local craftedAny = false

		for _, opt in ipairs(App.Data.SnowballCraftOptions or {}) do
			if opt.slot >= 0 and (mode == "All Owned" or mode == opt.label) then
				local owned = 0
				if opt.currency then
					owned = getChristmasCurrencyAmount(data, opt.currency)
				elseif opt.itemName then
					owned = getChristmasEventItemCount(opt.itemName)
				end
				local amt = math.min(math.floor(owned / opt.cost), 500)
				if amt >= 1 then
					if App.flushWebhookNow then App.flushWebhookNow() end
					local ok, res = pcall(function() return svc:snowballMachine(opt.slot, amt) end)
					if ok and res ~= false then
						if App.flushWebhookSource then App.flushWebhookSource("event", "Snowball Machine", 2.0, nil, true) end
						craftedAny = true
						task.wait(0.06)
					end
				end
			end
		end
		return craftedAny
	end

	function App.executeAutoSnowballMachine()
		if not App.State.Running or not App.State.AutoSnowballMachine then return end
		runSnowballMachineStep(App.State.SnowballCraftMode)
	end

	local function runBakeryQuestStep()
		local bSvc = getExactKnitService("ChristmasBakeryService")
		if type(bSvc) ~= "table" then return false end
		if type(bSvc.setInZone) == "function" then
			pcall(function() bSvc:setInZone(true) end)
		end
		if type(bSvc.takeDough) == "function" then pcall(function() bSvc:takeDough() end) end
		if type(bSvc.cutCookie) == "function" then pcall(function() bSvc:cutCookie() end) end
		if type(bSvc.takeCut) == "function" then pcall(function() bSvc:takeCut() end) end
		if type(bSvc.startBaking) == "function" then pcall(function() bSvc:startBaking() end) end
		if type(bSvc.takeFromOven) == "function" then pcall(function() bSvc:takeFromOven("perfect") end) end
		if type(bSvc.startDecorating) == "function" then pcall(function() bSvc:startDecorating() end) end
		if type(bSvc.takeDecorated) == "function" then pcall(function() bSvc:takeDecorated() end) end
		if type(bSvc.putOnShelf) == "function" then pcall(function() bSvc:putOnShelf() end) end
		if type(bSvc.sellCookie) == "function" then
			local okS, resS = pcall(function() return bSvc:sellCookie() end)
			if okS and resS then return true end
		end
		return false
	end

	local SAFE_EVENT_CONSUMABLES = {
		"winterPotion", "megaWinterPotion", "ultraWinterPotion", "frostPepper",
		"christmasCupcake", "snowmanCookie", "elfCoffee", "santaSmoothie", "hotCocoa", "starCookie",
	}

	local function runChristmasQuestAction(questType)
		local q = tostring(questType or "")
		local data = App.getLiveGameData()
		if type(data) ~= "table" then return false end

		if q == "useWinterTickets" then
			local svc = getExactKnitService("ChristmasService")
			if svc and type(svc.claimWinterReward) == "function" then
				if App.flushWebhookNow then App.flushWebhookNow() end
				local ok, res = pcall(function() return svc:claimWinterReward() end)
				if ok and res and res ~= false and App.flushWebhookSource then
					App.flushWebhookSource("event", "Winter Rewards", 2.0, nil, true)
				end
				return ok and res ~= false
			end
			return false
		elseif q == "collectSnowballs" or q == "reachSnowmanLevel" then
			return runChristmasSnowmanStep()
		elseif q == "deliverGift" then
			return runChristmasDeliveryStep()
		elseif q == "useSnowballMachine" then
			return runSnowballMachineStep("All Owned")
		elseif q == "rollChristmasClasses" then
			if getChristmasEventItemCount("santaBag") > 0 then
				local cSvc = getExactKnitService("ChristmasClassesService")
				if cSvc and type(cSvc.roll) == "function" then
					if App.flushWebhookNow then App.flushWebhookNow() end
					local ok, res = pcall(function() return cSvc:roll() end)
					if ok and res ~= false and App.flushWebhookSource then
						App.flushWebhookSource("event", "Christmas Classes", 2.0, nil, true)
					end
					return ok and res ~= false
				end
			end
			return false
		elseif q == "reachChristmasTreeTier" then
			local svc = getExactKnitService("ChristmasService")
			if svc and type(svc.claimChristmasTree2026) == "function" then
				if App.flushWebhookNow then App.flushWebhookNow() end
				local ok, res = pcall(function() return svc:claimChristmasTree2026() end)
				if ok and res and res ~= false and App.flushWebhookSource then
					App.flushWebhookSource("event", "Christmas Tree", 2.0, nil, true)
				end
				if App.fn.christmasProgressUpdater then pcall(App.fn.christmasProgressUpdater) end
				return ok and res ~= false
			end
			return false
		elseif q == "reachChristmasPrestige" then
			local svc = getExactKnitService("ChristmasService")
			if svc and type(svc.claimChristmasPrestige) == "function" then
				if App.flushWebhookNow then App.flushWebhookNow() end
				local ok, res = pcall(function() return svc:claimChristmasPrestige() end)
				if ok and res and res ~= false and App.flushWebhookSource then
					App.flushWebhookSource("event", "Christmas Prestige", 2.0, nil, true)
				end
				if App.fn.christmasProgressUpdater then pcall(App.fn.christmasProgressUpdater) end
				return ok and res ~= false
			end
			return false
		elseif q == "openStockings" then
			local eSvc = getExactKnitService("ChristmasElfService")
			if type(eSvc) ~= "table" or type(eSvc.openStocking) ~= "function" then return false end
			local coins = tonumber(data.gingerbreadCoins) or 0
			local upgs = type(data.upgrades) == "table" and data.upgrades or {}
			local stockIdx = nil
			local stockLbl = "Basic Stocking"
			if upgs.unlockFrozenStocking and coins >= 50000 then
				stockIdx = 3
				stockLbl = "Frozen Stocking"
			elseif upgs.unlockChocolateStocking and coins >= 4000 then
				stockIdx = 2
				stockLbl = "Chocolate Stocking"
			elseif coins >= 500 then
				stockIdx = 1
				stockLbl = "Basic Stocking"
			end
			if stockIdx then
				if App.flushWebhookNow then App.flushWebhookNow() end
				local ok, res = pcall(function() return eSvc:openStocking(stockIdx, true) end)
				if ok and res ~= false and App.flushWebhookSource then
					App.flushWebhookSource("event", stockLbl, 2.0, nil, true)
				end
				return ok and res ~= false
			end
			return false
		elseif q == "sellCookies" or q == "collectGingerbreadCoins" or q == "collectCookiesIndex" then
			return runBakeryQuestStep()
		elseif q == "useEventItems" then
			local inv = type(data.inventory) == "table" and data.inventory.christmasEvent2026 or nil
			if type(inv) ~= "table" then return false end
			for _, nm in ipairs(SAFE_EVENT_CONSUMABLES) do
				for guid, rec in pairs(inv) do
					if type(guid) == "string" and type(rec) == "table" and rec.nm == nm and (tonumber(rec.am) or 1) >= 1 then
						local ok = App.useInventoryItem(guid, { use = 1, mapId = App.getCurrentMapId() })
						if ok then return true end
					end
				end
			end
			return false
		elseif q == "openChristmasEggs" or q == "hatchChristmasSecretPet" or q == "hatchChristmasDivinePet" then
			local upgs = type(data.upgrades) == "table" and data.upgrades or {}
			local eggName = "Snowman"
			if upgs.christmas2026UnlockHatchableUltimate or upgs.christmas2026UnlockHatchableTutel then
				eggName = "Christmas 2026"
			end
			return App.fireOpenEgg(eggName, 2, {})
		elseif q == "collectEventCurrency" then
			local cSvc = getExactKnitService("ClickService")
			if cSvc and cSvc.click and type(cSvc.click.Fire) == "function" then
				pcall(function() cSvc.click:Fire() end)
				return true
			end
			return false
		end
		return false
	end

	function App.executeAutoCompleteSantaPass()
		if not App.State.Running or not App.State.AutoCompleteSantaPass then return end
		local data = App.getLiveGameData()
		if type(data) ~= "table" then return end
		if not App.cachedSantaPassList then
			pcall(function()
				App.cachedSantaPassList = require(ReplicatedStorage.Shared.List.Christmas2026.SantaPass)
			end)
		end
		local list = App.cachedSantaPassList
		if type(list) ~= "table" then return end
		local nextTier = (tonumber(data.santaPassCompleted) or 0) + 1
		local tierCfg = list[nextTier]
		if type(tierCfg) ~= "table" or type(tierCfg.quest) ~= "table" then return end
		local targetAmt = tonumber(tierCfg.quest.amount) or 1
		local prog = tonumber(data.santaPassProgress) or 0
		if prog >= targetAmt then return end
		runChristmasQuestAction(tierCfg.quest.quest)
		if App.fn.christmasProgressUpdater then pcall(App.fn.christmasProgressUpdater) end
	end

	function App.executeAutoCompleteElfTutel()
		if not App.State.Running or not App.State.AutoCompleteElfTutel then return end
		local selMap = type(App.State.SelectedElfTutelQuests) == "table" and App.State.SelectedElfTutelQuests or {}
		local catalog = App.getElfTutelCatalog()
		local data = App.getLiveGameData()
		if type(data) ~= "table" then return end
		local progRoot = type(data.elfTutelQuests) == "table" and data.elfTutelQuests or {}

		for _, diff in ipairs(App.Data.ElfTutelDifficulties or {}) do
			local dProg = type(progRoot[diff.key]) == "table" and progRoot[diff.key] or {}
			for _, qEntry in ipairs(catalog[diff.key] or {}) do
				if not App.State.Running or not App.State.AutoCompleteElfTutel then return end
				local mapKey = diff.key .. ":" .. tostring(qEntry.idx)
				if selMap[mapKey] then
					local cur = tonumber(dProg[qEntry.idx]) or 0
					if cur >= (tonumber(qEntry.amount) or 1) then
						selMap[mapKey] = nil
					else
						runChristmasQuestAction(qEntry.quest)
						return
					end
				end
			end
		end
	end

	function App.executeAutoClaimSantaPass()
		if not App.State.Running or not App.State.AutoClaimSantaPass then return end
		local svc = getExactKnitService("ChristmasService")
		if type(svc) ~= "table" or type(svc.claimSantaPassReward) ~= "function" then return end
		local data = App.getLiveGameData()
		if type(data) ~= "table" then return end
		local completed = tonumber(data.santaPassCompleted) or 0
		if completed <= 0 then return end
		local claimedMap = {}
		if type(data.claimedSantaPassRewards) == "table" then
			for _, v in ipairs(data.claimedSantaPassRewards) do
				claimedMap[tonumber(v) or v] = true
			end
		end
		for tier = 1, completed do
			if not App.State.Running or not App.State.AutoClaimSantaPass then break end
			if not claimedMap[tier] then
				if App.flushWebhookNow then App.flushWebhookNow() end
				local okS, resS = pcall(function() return svc:claimSantaPassReward(tier) end)
				if okS and resS ~= false and App.flushWebhookSource then
					App.flushWebhookSource("event", "Santa Pass", 2.0, nil, true)
				end
				task.wait(0.05)
			end
		end
	end
end

do
	local function getFishingService()
		if type(App.cachedFishingService) == "table" then
			return App.cachedFishingService
		end
		local ok, svc = pcall(function()
			local pkg = ReplicatedStorage:FindFirstChild("Packages")
			local knitMod = pkg and pkg:FindFirstChild("Knit")
			local Knit_m = App.cachedKnit or (knitMod and require(knitMod))
			return Knit_m and Knit_m.GetService("FishingService")
		end)
		if ok and type(svc) == "table" then
			App.cachedFishingService = svc
			return svc
		end
		return nil
	end

	local function getFishingController()
		if type(App.cachedFishingController) == "table" then
			return App.cachedFishingController
		end
		local ok, ctrl = pcall(function()
			local pkg = ReplicatedStorage:FindFirstChild("Packages")
			local knitMod = pkg and pkg:FindFirstChild("Knit")
			local Knit_m = App.cachedKnit or (knitMod and require(knitMod))
			return Knit_m and Knit_m.GetController("FishingController")
		end)
		if ok and type(ctrl) == "table" then
			App.cachedFishingController = ctrl
			return ctrl
		end
		return nil
	end

	local function setFishingStatus(msg)
		local s = tostring(msg or "Idle.")
		if App.fishingStatus == s then return end
		App.fishingStatus = s
		if App.fn.fishingStatusUpdater then App.fn.fishingStatusUpdater(s) end
	end

	local function setFishdexStatus(msg)
		local s = tostring(msg or "Idle.")
		if App.fishdexStatus == s then return end
		App.fishdexStatus = s
		if App.fn.fishdexStatusUpdater then App.fn.fishdexStatusUpdater(s) end
	end

	local function getFishingProgressBar()
		local pg = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
		local main = pg and pg:FindFirstChild("MainUI")
		local hud = main and main:FindFirstChild("HUD")
		local bars = hud and hud:FindFirstChild("Bars")
		return bars and bars:FindFirstChild("FishingProgress") or nil
	end

	local function isFishingProgressVisible()
		local bar = getFishingProgressBar()
		return (bar ~= nil and bar.Visible == true)
	end

	local function getKnitController(name)
		local ok, ctrl = pcall(function()
			local pkg = ReplicatedStorage:FindFirstChild("Packages")
			local knitMod = pkg and pkg:FindFirstChild("Knit")
			local Knit_m = App.cachedKnit or (knitMod and require(knitMod))
			return Knit_m and Knit_m.GetController(name)
		end)
		return (ok and type(ctrl) == "table") and ctrl or nil
	end

	local function getKnitService(name)
		local ok, svc = pcall(function()
			local pkg = ReplicatedStorage:FindFirstChild("Packages")
			local knitMod = pkg and pkg:FindFirstChild("Knit")
			local Knit_m = App.cachedKnit or (knitMod and require(knitMod))
			return Knit_m and Knit_m.GetService(name)
		end)
		return (ok and type(svc) == "table") and svc or nil
	end

	local function hideFishingProgressBar()
		local bar = getFishingProgressBar()
		if bar and bar.Visible then
			pcall(function() bar.Visible = false end)
		end
		local uiCtrl = getKnitController("UIController")
		if uiCtrl and type(uiCtrl.hideHUD) == "function" then
			pcall(function() uiCtrl:hideHUD(false) end)
		end
	end

	local function getWorldLabelById(worldId)
		for lbl, id in pairs(App.Data.FishingLocationIds or {}) do
			if id == worldId then return lbl end
		end
		return "Fishing Bay"
	end

	function App.isFishingLocationUnlocked(worldIdOrLabel)
		local worldId = worldIdOrLabel
		if App.Data.FishingLocationIds and App.Data.FishingLocationIds[worldIdOrLabel] then
			worldId = App.Data.FishingLocationIds[worldIdOrLabel]
		end
		if not worldId or worldId == "" or worldId == "fishingBay" then
			return true
		end
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		if type(data) ~= "table" then
			return true
		end
		if data.currentFishingWorld == worldId then
			return true
		end
		local wl = string.lower(worldId)
		local knownKeys = {
			"unlockedFishingWorlds", "fishingWorlds", "unlockedFishingBays",
			"fishingBays", "unlockedBays", "unlockedWorlds",
		}
		local foundUnlockTable = false
		local function tableHasWorld(tbl)
			if type(tbl) ~= "table" then return false end
			if tbl[worldId] == true then return true end
			for k, v in pairs(tbl) do
				if type(k) == "string" and string.lower(k) == wl and v == true then
					return true
				end
				if type(v) == "string" and string.lower(v) == wl then
					return true
				end
			end
			return false
		end
		for _, key in ipairs(knownKeys) do
			local tbl = data[key]
			if type(tbl) == "table" then
				foundUnlockTable = true
				if tableHasWorld(tbl) then return true end
			end
		end
		for k, v in pairs(data) do
			if type(k) == "string" and type(v) == "table" then
				local kl = string.lower(k)
				if string.find(kl, "fishing", 1, true) and (string.find(kl, "world", 1, true) or string.find(kl, "bay", 1, true) or string.find(kl, "unlock", 1, true)) then
					foundUnlockTable = true
					if tableHasWorld(v) then return true end
				end
			end
		end
		if foundUnlockTable then
			local fishTbl = data.fishIndex or data.fishDex or data.caughtFish
			if type(fishTbl) == "table" then
				for _, f in ipairs(App.Data.FishList or {}) do
					if f.world == worldId and fishTbl[f.id] ~= nil then
						return true
					end
				end
			end
			return false
		end
		return true
	end

	function App.tryUnlockFishingLocation(worldIdOrLabel)
		local worldId = worldIdOrLabel
		if App.Data.FishingLocationIds and App.Data.FishingLocationIds[worldIdOrLabel] then
			worldId = App.Data.FishingLocationIds[worldIdOrLabel]
		end
		local lbl = getWorldLabelById(worldId)
		if App.isFishingLocationUnlocked(worldId) then
			return true
		end
		local svc = getFishingService()
		if type(svc) == "table" and type(svc.unlockFishingWorld) == "function" then
			local ok, res = pcall(svc.unlockFishingWorld, svc, worldId)
			if (ok and res == "success") or App.isFishingLocationUnlocked(worldId) then
				setFishingStatus("Unlocked: " .. lbl)
				return true
			end
		end
		setFishingStatus("🔒 Unlock Location: " .. lbl)
		return false
	end

	local function isAnyFishingActive()
		return App.State and App.State.Running and (
			App.State.AutoFishing
			or App.State.AutoCompleteFishdex
			or (App.State.AutoUpgradeFishingRod and App.State.FishingRodUpgradeMode == "Auto Farm")
		)
	end

	local function startCatchRetryLoop(svc)
		if App.fishingCatchLoopActive or not svc then return end
		App.fishingCatchLoopActive = true
		task.spawn(function()
			local startedAt = os.clock()
			while App.fishingCatchLoopActive and isAnyFishingActive() do
				if not App.fishingHooked and not isFishingProgressVisible() then
					break
				end
				if os.clock() - startedAt >= 3.0 then
					break
				end
				if svc.fishCatched and type(svc.fishCatched.Fire) == "function" then
					pcall(function() svc.fishCatched:Fire() end)
				end
				task.wait(0.08)
			end
			App.fishingCatchLoopActive = false
		end)
	end

	local function hookFishingEvents(svc)
		if not svc then return end
		if not App.fishingHookedConn and svc.fishHooked and type(svc.fishHooked.Connect) == "function" then
			App.fishingHookedConn = trackConn(svc.fishHooked:Connect(function()
				App.fishingHooked = true
				App.fishingHookedAt = os.clock()
				if isAnyFishingActive() then
					startCatchRetryLoop(svc)
				end
			end))
		end
		if not App.fishingCatchedConn and svc.fishCatched and type(svc.fishCatched.Connect) == "function" then
			App.fishingCatchedConn = trackConn(svc.fishCatched:Connect(function()
				App.fishingHooked = false
				App.fishingHookedAt = nil
				App.fishingLastCastAt = 0
				task.delay(0.15, function()
					if isAnyFishingActive() and not App.fishingHooked and isFishingProgressVisible() then
						hideFishingProgressBar()
					end
				end)
			end))
		end
	end

	local function forceResetFishing(svc)
		if svc and svc.stopFishing and type(svc.stopFishing.Fire) == "function" then
			pcall(function() svc.stopFishing:Fire() end)
		end
		local ctrl = getFishingController()
		if ctrl and type(ctrl.stopFishing) == "function" then
			pcall(function() ctrl:stopFishing() end)
		end
		hideFishingProgressBar()
		App.fishingHooked = false
		App.fishingHookedAt = nil
		App.fishingLastCastAt = 0
		App.fishingCatchLoopActive = false
	end

	function App.setFishingLocation(labelName, skipUnlockTry)
		local lbl = normalizeMode(labelName, App.Data.FishingLocations, "Fishing Bay")
		App.State.FishingLocation = lbl
		local worldId = (App.Data.FishingLocationIds and App.Data.FishingLocationIds[lbl]) or "fishingBay"
		if not App.isFishingLocationUnlocked(worldId) then
			if not skipUnlockTry then
				App.tryUnlockFishingLocation(worldId)
			end
			if not App.isFishingLocationUnlocked(worldId) then
				setFishingStatus("🔒 Unlock Location: " .. lbl)
				if App.fn.refreshFishingLocationUI then App.fn.refreshFishingLocationUI() end
				return false
			end
		end
		local svc = getFishingService()
		local switched = false
		if type(svc) == "table" and type(svc.setFishingWorld) == "function" then
			local ok, res = pcall(svc.setFishingWorld, svc, worldId)
			switched = (ok and (res == "success" or res == true))
		end
		local ctrl = getFishingController()
		if ctrl and type(ctrl.reloadFishingWorld) == "function" then
			pcall(function() ctrl:reloadFishingWorld() end)
		end
		setFishingStatus("Location: " .. lbl .. (switched and "" or " (sync pending)"))
		if App.fn.refreshFishingLocationUI then App.fn.refreshFishingLocationUI() end
		return switched
	end

	function App.stopAutoFishing(force)
		if not force and isAnyFishingActive() then
			return
		end
		local svc = getFishingService()
		forceResetFishing(svc)
		if svc and svc.setIsAutoFishing and type(svc.setIsAutoFishing.Fire) == "function" then
			pcall(function() svc.setIsAutoFishing:Fire(false) end)
		end
		setFishingStatus("Idle.")
	end

	function App.executeAutoFishing(forceFishdex)
		if not App.State or not App.State.Running then return end
		if not forceFishdex and not App.State.AutoFishing then return end
		local svc = getFishingService()
		if not svc then
			setFishingStatus("FishingService unavailable.")
			return
		end
		hookFishingEvents(svc)
		if svc.setIsAutoFishing and type(svc.setIsAutoFishing.Fire) == "function" then
			pcall(function() svc.setIsAutoFishing:Fire(true) end)
		end
		local curLbl = App.State.FishingLocation or "Fishing Bay"
		local curWorldId = (App.Data.FishingLocationIds and App.Data.FishingLocationIds[curLbl]) or "fishingBay"
		if not App.isFishingLocationUnlocked(curWorldId) then
			setFishingStatus("🔒 Unlock Location: " .. curLbl)
			return
		end
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		local fishCount = 0
		if type(data) == "table" and type(data.inventory) == "table" and type(data.inventory.fish) == "table" then
			for _ in pairs(data.inventory.fish) do fishCount += 1 end
		end
		if fishCount >= 500 then
			setFishingStatus("Fish inventory full (500)!")
			if App.State.AutoSellFish and App.executeAutoSellFish then
				App.executeAutoSellFish()
			end
			return
		end
		local barVisible = isFishingProgressVisible()
		if App.fishingHooked or barVisible then
			if not App.fishingHookedAt then
				App.fishingHookedAt = os.clock()
			end
			if os.clock() - App.fishingHookedAt >= 3.0 then
				forceResetFishing(svc)
				setFishingStatus("Reset stuck bar, recasting...")
				return
			end
			if svc.fishCatched and type(svc.fishCatched.Fire) == "function" then
				pcall(function() svc.fishCatched:Fire() end)
			end
			startCatchRetryLoop(svc)
			setFishingStatus("Reeling in (" .. curLbl .. ")...")
			return
		end
		App.fishingHookedAt = nil
		local now = os.clock()
		if App.fishingLastCastAt and (now - App.fishingLastCastAt) < 0.35 then
			return
		end
		App.fishingLastCastAt = now
		if svc.fishRequest and type(svc.fishRequest.Fire) == "function" then
			pcall(function() svc.fishRequest:Fire() end)
		end
		setFishingStatus("Fishing (" .. curLbl .. ")...")
	end

	local function getFishEntries()
		if App.Data.FishList and #App.Data.FishList > 0 then
			return App.Data.FishList
		end
		return {}
	end

	local function isFishIndexed(data, fishId, tier)
		if type(data) ~= "table" or not fishId then return false end
		local tNum = tonumber(tier) or 1
		if type(data.fishdex) == "table" then
			if not App.cachedFishItemsMod then
				pcall(function() App.cachedFishItemsMod = require(ReplicatedStorage.Shared.Items) end)
			end
			if not App.cachedFishUtilMod then
				pcall(function() App.cachedFishUtilMod = require(ReplicatedStorage.Shared.Util) end)
			end
			local itemsMod = App.cachedFishItemsMod
			local utilMod = App.cachedFishUtilMod
			if type(itemsMod) == "table" and type(itemsMod.fish) == "function"
				and type(utilMod) == "table" and type(utilMod.fishUtils) == "table" and type(utilMod.fishUtils.getFishDescriptor) == "function" then
				local okDesc, desc = pcall(function()
					return utilMod.fishUtils.getFishDescriptor(itemsMod.fish(fishId):setTier(tNum))
				end)
				if okDesc and desc ~= nil then
					return data.fishdex[desc] == true
				end
			end
			local tStr = tostring(tNum)
			if data.fishdex[fishId .. "_" .. tStr] == true or data.fishdex[fishId .. ":" .. tStr] == true then
				return true
			end
		end
		if type(data.inventory) == "table" and type(data.inventory.fish) == "table" then
			for _, rec in pairs(data.inventory.fish) do
				if type(rec) == "table" and rec.nm == fishId then
					local rt = tonumber(rec.t or rec.tier or 1) or 1
					if rt == tNum then return true end
				end
			end
		end
		return false
	end

	function App.executeAutoCompleteFishdex()
		if not App.State or not App.State.Running or not App.State.AutoCompleteFishdex then return end
		local selLocs = App.State.SelectedFishdexLocations or {}
		local selMuts = App.State.SelectedFishdexMutations or {}
		local allowedWorlds = {}
		local anyLoc = false
		for _, o in ipairs(App.Data.FishdexLocationOptions or {}) do
			if selLocs[o.label] then
				anyLoc = true
				local wid = App.Data.FishingLocationIds and App.Data.FishingLocationIds[o.label]
				if wid then allowedWorlds[wid] = o.label end
			end
		end
		if not anyLoc then
			setFishdexStatus("Select at least 1 location.")
			return
		end
		local activeMuts = {}
		for _, m in ipairs(App.Data.FishdexMutations or {}) do
			if selMuts[m.label] then table.insert(activeMuts, m) end
		end
		if #activeMuts == 0 then
			setFishdexStatus("Select at least 1 mutation.")
			return
		end
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		local rarityOrder = App.Data.FishRarityOrder or {}
		local missing = {}
		local totalCount, doneCount = 0, 0
		for _, fish in ipairs(getFishEntries()) do
			local wLabel = allowedWorlds[fish.world]
			if wLabel then
				for _, mut in ipairs(activeMuts) do
					totalCount += 1
					if isFishIndexed(data, fish.id, mut.tier) then
						doneCount += 1
					else
						table.insert(missing, {
							fish = fish,
							mut = mut,
							worldId = fish.world,
							worldLabel = wLabel,
							rarityRank = rarityOrder[fish.rarity] or 99,
						})
					end
				end
			end
		end
		if #missing == 0 then
			setFishdexStatus("Complete! (" .. tostring(doneCount) .. "/" .. tostring(totalCount) .. ")")
			return
		end
		table.sort(missing, function(a, b)
			if a.rarityRank ~= b.rarityRank then return a.rarityRank < b.rarityRank end
			if a.mut.tier ~= b.mut.tier then return a.mut.tier < b.mut.tier end
			return (a.fish.order or 999) < (b.fish.order or 999)
		end)
		local target, firstLocked = nil, nil
		for _, cand in ipairs(missing) do
			if App.isFishingLocationUnlocked(cand.worldId) then
				target = cand
				break
			elseif not firstLocked then
				firstLocked = cand
			end
		end
		if not target then
			local lName = firstLocked and firstLocked.worldLabel or "Location"
			setFishdexStatus("🔒 Unlock Location: " .. lName)
			return
		end
		if App.State.FishingLocation ~= target.worldLabel or (type(data) == "table" and data.currentFishingWorld and data.currentFishingWorld ~= target.worldId) then
			App.setFishingLocation(target.worldLabel, true)
		end
		setFishdexStatus("Target: " .. target.fish.name .. " (" .. target.mut.label .. ") [" .. tostring(doneCount) .. "/" .. tostring(totalCount) .. "]")
		App.executeAutoFishing(true)
	end

	function App.executeAutoCollectFishdexRewards()
		if not App.State or not App.State.Running or not App.State.AutoCollectFishdexRewards then return end
		local now = os.clock()
		if App.lastFishdexClaimAt and (now - App.lastFishdexClaimAt) < 1.2 then return end
		App.lastFishdexClaimAt = now
		local svc = getFishingService()
		if type(svc) ~= "table" or type(svc.claimFishdexdexReward) ~= "function" then return end
		if type(App.cachedFishdexRewards) ~= "table" then
			pcall(function()
				App.cachedFishdexRewards = require(ReplicatedStorage.Shared.List.Fishing.FishdexRewards)
			end)
		end
		local rewardsTbl = App.cachedFishdexRewards
		if type(rewardsTbl) ~= "table" then return end
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		local claimedMap = {}
		if type(data) == "table" and type(data.claimedFishdexRewards) == "table" then
			for _, k in ipairs(data.claimedFishdexRewards) do
				claimedMap[k] = true
			end
		end
		local worldCounts = {}
		if type(data) == "table" then
			for _, fish in ipairs(getFishEntries()) do
				for tier = 1, 4 do
					if isFishIndexed(data, fish.id, tier) then
						worldCounts[fish.world] = (worldCounts[fish.world] or 0) + 1
					end
				end
			end
		end
		for rewardKey, def in pairs(rewardsTbl) do
			if not App.State.Running or not App.State.AutoCollectFishdexRewards then break end
			if not claimedMap[rewardKey] and type(def) == "table" then
				local req = tonumber(def.required) or 0
				local have = (def.world and worldCounts[def.world]) or 0
				if have >= req then
					if App.flushWebhookNow then App.flushWebhookNow() end
					local okF, resF = pcall(svc.claimFishdexdexReward, svc, rewardKey)
					if okF and (resF == true or resF == "success" or type(resF) == "table") and App.flushWebhookSource then
						App.flushWebhookSource("event", "Fishdex Rewards", 2.0, nil, true)
					end
					task.wait(0.05)
				end
			end
		end
	end

	function App.executeAutoUpgradeFishingRod()
		if not App.State or not App.State.Running or not App.State.AutoUpgradeFishingRod then return end
		local mode = App.State.FishingRodUpgradeMode or "Auto Upgrade"
		local now = os.clock()
		local upgraded = false
		if not App.lastRodUpgradeTryAt or (now - App.lastRodUpgradeTryAt) >= 1.0 then
			App.lastRodUpgradeTryAt = now
			local rodSvc = getKnitService("FishingRodService")
			if type(rodSvc) == "table" and type(rodSvc.upgradeFishingRod) == "function" then
				local ok, res = pcall(rodSvc.upgradeFishingRod, rodSvc)
				upgraded = (ok and res == "success")
			end
		end
		if mode == "Auto Farm" then
			if App.executeAutoSellFish then
				App.executeAutoSellFish(true)
			end
			App.executeAutoFishing(true)
		end
		return upgraded
	end

	function App.executeAutoSellFish(forceSell)
		if not App.State or not App.State.Running then return end
		if not forceSell and not App.State.AutoSellFish then return end
		local svc = getFishingService()
		if not svc or type(svc.sellFish) ~= "function" then return false end
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		if type(data) ~= "table" or type(data.inventory) ~= "table" or type(data.inventory.fish) ~= "table" then
			return false
		end
		local toSell, count = {}, 0
		for id in pairs(data.inventory.fish) do
			toSell[id] = true
			count += 1
		end
		if count == 0 then return false end
		local ok, res = pcall(svc.sellFish, svc, toSell)
		return ok and res == "success"
	end

	function App.executeAutoFishingUpgrades()
		if not App.State or not App.State.Running or not App.State.AutoFishingUpgrades then return end
		local upgSvc = getKnitService("UpgradeService")
		if type(upgSvc) ~= "table" or type(upgSvc.upgradeFishing) ~= "function" then return end
		if type(App.cachedFishingUpgradesList) ~= "table" then
			pcall(function()
				App.cachedFishingUpgradesList = require(ReplicatedStorage.Shared.List.Fishing.FishingUpgrades)
			end)
		end
		local list = App.cachedFishingUpgradesList
		if type(list) ~= "table" then return end
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		local curLevels = (type(data) == "table" and type(data.fishingUpgrades) == "table") and data.fishingUpgrades or {}
		if not App.cachedFishUtilMod then
			pcall(function() App.cachedFishUtilMod = require(ReplicatedStorage.Shared.Util) end)
		end
		local itemUtils = (type(App.cachedFishUtilMod) == "table" and type(App.cachedFishUtilMod.itemUtils) == "table") and App.cachedFishUtilMod.itemUtils or nil
		for key, cfg in pairs(list) do
			if not App.State.Running or not App.State.AutoFishingUpgrades then break end
			if type(cfg) == "table" and type(cfg.upgrades) == "table" then
				local lvl = tonumber(curLevels[key]) or 0
				local nextUpg = cfg.upgrades[lvl + 1]
				if type(nextUpg) == "table" then
					local canBuy = true
					if nextUpg.cost and itemUtils and type(itemUtils.getItemFromName) == "function" and type(data) == "table" then
						local okC, itemObj = pcall(itemUtils.getItemFromName, data, nextUpg.cost:getName())
						if okC then
							local have = (itemObj and type(itemObj.getAmount) == "function") and (tonumber(itemObj:getAmount()) or 0) or 0
							local need = (type(nextUpg.cost.getAmount) == "function") and (tonumber(nextUpg.cost:getAmount()) or 0) or 0
							if have < need then canBuy = false end
						end
					end
					if canBuy then
						pcall(upgSvc.upgradeFishing, upgSvc, key)
						task.wait(0.05)
					end
				end
			end
		end
	end

	function App.buildFishingPage()
		local pg = createPage("Fishing")
		pg.addGroupTitle("Fishing")
		local stCard = pg.addRowCard(48, "Fishing Status")
		label(stCard, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Fishing Status", zindex = 5 })
		local stLbl = label(stCard, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = App.fishingStatus or "Idle.", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
		App.fn.fishingStatusUpdater = function(t) stLbl.Text = tostring(t or "Idle.") end

		local locCard = pg.addRowCard(42, "Fishing Location")
		label(locCard, { size = UDim2.new(0.52, 0, 1, 0), text = "Fishing Location", zindex = 5 })
		local locBtn, locTxt = makeDdBtn(locCard, 190, App.State.FishingLocation or "Fishing Bay")
		local function refreshLocBtn()
			local cur = App.State.FishingLocation or "Fishing Bay"
			local wid = (App.Data.FishingLocationIds and App.Data.FishingLocationIds[cur]) or "fishingBay"
			if App.isFishingLocationUnlocked(wid) then
				locTxt.Text = cur
				locTxt.TextColor3 = App.Theme.TextPrimary
			else
				locTxt.Text = "🔒 Unlock Location"
				locTxt.TextColor3 = Color3.fromRGB(255, 196, 102)
			end
		end
		App.fn.refreshFishingLocationUI = refreshLocBtn
		refreshLocBtn()
		table.insert(App.UI.refreshers, refreshLocBtn)
		trackConn(locBtn.MouseButton1Click:Connect(function()
			if not App.State.Running then return end
			local locs = App.Data.FishingLocations or {}
			local desiredH = math.clamp(#locs * 38 + 54, 120, 260)
			openDd(locBtn, 250, desiredH, function(ls)
				local items = {}
				for i, m in ipairs(locs) do
					local wid = (App.Data.FishingLocationIds and App.Data.FishingLocationIds[m]) or "fishingBay"
					local unlocked = App.isFishingLocationUnlocked(wid)
					local rowLabel = unlocked and m or ("🔒 " .. m .. " — Unlock Location")
					local row = popupRow(ls, i, rowLabel, m == App.State.FishingLocation, false, function()
						if not unlocked then
							App.tryUnlockFishingLocation(wid)
							if App.isFishingLocationUnlocked(wid) then
								App.setFishingLocation(m, true)
							else
								App.State.FishingLocation = m
								setFishingStatus("🔒 Unlock Location: " .. m)
							end
						else
							App.setFishingLocation(m, true)
						end
						refreshLocBtn()
						scheduleAutoSave()
						closeDd()
					end)
					items[i] = { row = row, label = string.lower(m .. " " .. rowLabel) }
				end
				return items
			end)
		end))

		addSwitchRow(pg, { title = "Auto Fishing", key = "AutoFishing", onToggle = function(a)
			if a then
				App.Ticks.AutoFishing = 0
				task.spawn(function() App.executeAutoFishing(false) end)
			else
				task.spawn(function() App.stopAutoFishing(false) end)
			end
		end })

		pg.addGroupTitle("Upgrades & Selling")
		addSwitchRow(pg, { title = "Fishing Rod Upgrader", sub = "Upgrades rod using selected mode below", key = "AutoUpgradeFishingRod", onToggle = function(a)
			if a then
				App.Ticks.FishingRodUpgrade = 0
				App.lastRodUpgradeTryAt = 0
			else
				task.spawn(function() App.stopAutoFishing(false) end)
			end
		end })
		makeModeDd(pg, "Rod Upgrade Mode", App.Data.FishingRodUpgradeModes, function() return App.State.FishingRodUpgradeMode end, function(v)
			App.State.FishingRodUpgradeMode = v
			if not (App.State.AutoUpgradeFishingRod and v == "Auto Farm") then
				task.spawn(function() App.stopAutoFishing(false) end)
			end
			scheduleAutoSave()
		end)
		addSwitchRow(pg, { title = "Auto Sell Fish", key = "AutoSellFish", onToggle = function(a)
			if a then App.Ticks.AutoSellFish = 0 end
		end })
		addSwitchRow(pg, { title = "Auto Fishing Upgrades", key = "AutoFishingUpgrades", onToggle = function(a)
			if a then App.Ticks.FishingUpgrades = 0 end
		end })

		pg.addGroupTitle("Fishdex")
		local fdCard = pg.addRowCard(48, "Fishdex Status")
		label(fdCard, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Fishdex Status", zindex = 5 })
		local fdLbl = label(fdCard, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = App.fishdexStatus or "Idle.", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
		App.fn.fishdexStatusUpdater = function(t) fdLbl.Text = tostring(t or "Idle.") end

		makeMultiSelect(pg, { label = "Locations", stateMap = "SelectedFishdexLocations", options = App.Data.FishdexLocationOptions, popHeight = 180 })
		makeMultiSelect(pg, { label = "Mutations", stateMap = "SelectedFishdexMutations", options = App.Data.FishdexMutations, popHeight = 220 })
		addSwitchRow(pg, { title = "Auto Complete", sub = "Catches missing fish easiest first", key = "AutoCompleteFishdex", onToggle = function(a)
			if a then
				App.Ticks.AutoCompleteFishdex = 0
				task.spawn(App.executeAutoCompleteFishdex)
			else
				setFishdexStatus("Idle.")
				task.spawn(function() App.stopAutoFishing(false) end)
			end
		end })
		addSwitchRow(pg, { title = "Auto Collect Rewards", key = "AutoCollectFishdexRewards", onToggle = function(a)
			if a then
				App.Ticks.FishdexRewards = 0
				task.spawn(App.executeAutoCollectFishdexRewards)
			end
		end })
	end

	local function setFarmingStatus(msg)
		local s = tostring(msg or "Idle")
		App.farmingStatus = s
		if App.fn.farmingStatusUpdater then App.fn.farmingStatusUpdater(s) end
	end
	App.setFarmingStatus = setFarmingStatus

	local function getFarmLiveData()
		local dc = getKnitController("DataController")
		if type(dc) == "table" and type(dc.data) == "table" then return dc.data end
		return getLivePlayerDataForPets()
	end

	local function getFarmsListModule()
		local ok, mod = pcall(function()
			local shared = ReplicatedStorage:FindFirstChild("Shared")
			local list = shared and shared:FindFirstChild("List")
			local m = list and list:FindFirstChild("Farms")
			return m and require(m) or nil
		end)
		return (ok and type(mod) == "table") and mod or nil
	end

	local function getFarmValuesModule()
		local ok, mod = pcall(function()
			local shared = ReplicatedStorage:FindFirstChild("Shared")
			local m = shared and shared:FindFirstChild("Values")
			return m and require(m) or nil
		end)
		return (ok and type(mod) == "table") and mod or nil
	end

	local function getFarmServerTimeNow()
		local knitMod = nil
		pcall(function()
			local pkg = ReplicatedStorage:FindFirstChild("Packages")
			local m = pkg and pkg:FindFirstChild("Knit")
			knitMod = App.cachedKnit or (m and require(m))
		end)
		if type(knitMod) == "table" and type(knitMod.serverTimeNow) == "number" then
			return knitMod.serverTimeNow
		end
		local ok, t = pcall(function() return workspace:GetServerTimeNow() end)
		return (ok and type(t) == "number") and t or os.time()
	end

	local function upgradeSingleFarmEntry(farmSvc, data, farmsMod, farmId, displayLabel)
		if type(farmSvc) ~= "table" then return false end
		local farmsTbl = (type(data) == "table" and type(data.farms) == "table") and data.farms or {}
		local farmDef = (type(farmsMod) == "table" and type(farmsMod[farmId]) == "table") and farmsMod[farmId] or nil
		local farmRec = farmsTbl[farmId]
		local gems = (type(data) == "table" and type(data.gems) == "number") and data.gems or nil
		local didAny = false

		-- Unlock/buy farm if not yet owned and not the farmer entry
		if farmId ~= "farmer" and farmRec == nil then
			local basePrice = farmDef and tonumber(farmDef.price) or nil
			if (not basePrice or not gems or gems >= basePrice) and type(farmSvc.buy) == "function" then
				local okUnlock, resUnlock = pcall(farmSvc.buy, farmSvc, farmId)
				if okUnlock and resUnlock == "success" then
					didAny = true
					setFarmingStatus("Unlocked " .. tostring(displayLabel))
					if gems and basePrice then gems = gems - basePrice end
				end
			end
			return didAny
		end

		local upgrades = farmDef and type(farmDef.upgrades) == "table" and farmDef.upgrades or nil
		if not upgrades or type(farmSvc.upgrade) ~= "function" then return didAny end
		local stage = (type(farmRec) == "table" and tonumber(farmRec.stage)) or 0
		while App.State.Running do
			if farmId == "farmer" then
				if not App.State.AutoFarmerUpgrades then break end
			else
				if not App.State.AutoFarmUpgrades then break end
			end
			local nextIdx = stage + 1
			local upgDef = upgrades[nextIdx]
			if type(upgDef) ~= "table" then break end
			local price = tonumber(upgDef.price)
			if price and gems and gems < price then
				break
			end
			local okUpg, resUpg = pcall(farmSvc.upgrade, farmSvc, farmId)
			if okUpg and resUpg == "success" then
				didAny = true
				stage = nextIdx
				setFarmingStatus("Upgraded " .. tostring(displayLabel) .. " (" .. tostring(nextIdx) .. ")")
				if gems and price then gems = gems - price end
				task.wait(0.08)
			else
				break
			end
		end
		return didAny
	end

	function App.executeAutoCollectFruits()
		if not App.State.Running or not App.State.AutoCollectFruits then return end
		local farmSvc = getKnitService("FarmService")
		if not farmSvc or type(farmSvc.claim) ~= "function" then
			setFarmingStatus("FarmService unavailable")
			return
		end
		local data = getFarmLiveData()
		if type(data) ~= "table" or type(data.farms) ~= "table" then return end
		local valuesMod = getFarmValuesModule()
		local nowServer = getFarmServerTimeNow()
		local claimed = 0
		for _, entry in ipairs(App.Data.FarmUpgrades or {}) do
			if not App.State.Running or not App.State.AutoCollectFruits then break end
			local farmRec = data.farms[entry.id]
			if type(farmRec) == "table" then
				local cd = 1800
				if type(valuesMod) == "table" and type(valuesMod.farmCooldown) == "function" then
					local okCd, cdVal = pcall(valuesMod.farmCooldown, LocalPlayer, data, entry.id)
					if okCd and type(cdVal) == "number" then cd = cdVal end
				end
				local lastClaim = tonumber(farmRec.lastClaim) or 0
				if nowServer >= lastClaim + cd then
					local ok, res = pcall(function() return farmSvc:claim(entry.id) end)
					if ok and (res == "success" or res == true) then
						claimed = claimed + 1
					end
					task.wait(0.08)
				end
			end
		end
		if claimed > 0 then
			setFarmingStatus("Collected " .. tostring(claimed) .. " farm(s)")
		end
	end

	function App.executeAutoFarmUpgrades()
		if not App.State.Running or not App.State.AutoFarmUpgrades then return end
		local farmSvc = getKnitService("FarmService")
		if not farmSvc then
			setFarmingStatus("FarmService unavailable")
			return
		end
		local data = getFarmLiveData()
		if type(data) ~= "table" then return end
		local farmsMod = getFarmsListModule()
		local selMap = type(App.State.SelectedFarmUpgrades) == "table" and App.State.SelectedFarmUpgrades or {}
		local didAny = false
		for _, entry in ipairs(App.Data.FarmUpgrades or {}) do
			if not App.State.Running or not App.State.AutoFarmUpgrades then break end
			if selMap[entry.label] then
				if upgradeSingleFarmEntry(farmSvc, data, farmsMod, entry.id, entry.label) then
					didAny = true
				end
			end
		end
		if not didAny then
			setFarmingStatus("Monitoring farms")
		end
	end

	function App.executeAutoFarmerUpgrades()
		if not App.State.Running or not App.State.AutoFarmerUpgrades then return end
		local farmSvc = getKnitService("FarmService")
		if not farmSvc then
			setFarmingStatus("FarmService unavailable")
			return
		end
		local data = getFarmLiveData()
		if type(data) ~= "table" then return end
		local farmsMod = getFarmsListModule()
		local didAny = upgradeSingleFarmEntry(farmSvc, data, farmsMod, "farmer", "Farmer")
		if not didAny then
			setFarmingStatus("Monitoring farmer")
		end
	end

	function App.buildFarmingPage()
		local pg = createPage("Farming")
		local stCard = pg.addRowCard(48, "Farming Status")
		label(stCard, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Farming Status", zindex = 5 })
		local stLbl = label(stCard, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = App.farmingStatus or "Idle", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
		App.fn.farmingStatusUpdater = function(t) stLbl.Text = tostring(t or "Idle") end

		pg.addGroupTitle("Farm Upgrades")
		makeSelectAll(pg, "Select All Farms", "SelectedFarmUpgrades", App.Data.FarmUpgrades, makeMultiSelect(pg, { label = "Select Farms", stateMap = "SelectedFarmUpgrades", options = App.Data.FarmUpgrades, popHeight = 250 }))
		addSwitchRow(pg, { title = "Farm Upgrades", key = "AutoFarmUpgrades", onToggle = function(a)
			if a then
				App.Ticks.FarmUpgrades = 0
				task.spawn(App.executeAutoFarmUpgrades)
			elseif not App.State.AutoFarmerUpgrades and not App.State.AutoCollectFruits then
				setFarmingStatus("Idle")
			end
		end })

		pg.addGroupTitle("Farmer Upgrades")
		addSwitchRow(pg, { title = "Farmer Upgrades", key = "AutoFarmerUpgrades", onToggle = function(a)
			if a then
				App.Ticks.FarmerUpgrades = 0
				task.spawn(App.executeAutoFarmerUpgrades)
			elseif not App.State.AutoFarmUpgrades and not App.State.AutoCollectFruits then
				setFarmingStatus("Idle")
			end
		end })

		pg.addGroupTitle("Collect Fruits")
		addSwitchRow(pg, { title = "Auto Collect Fruits", key = "AutoCollectFruits", onToggle = function(a)
			if a then
				App.Ticks.CollectFruits = 0
				task.spawn(App.executeAutoCollectFruits)
			elseif not App.State.AutoFarmUpgrades and not App.State.AutoFarmerUpgrades then
				setFarmingStatus("Idle")
			end
		end })
	end

	local function setTapSkinStatus(msg)
		local s = tostring(msg or "Ready")
		App.tapSkinStatus = s
		if App.fn.tapSkinStatusUpdater then App.fn.tapSkinStatusUpdater(s) end
	end
	App.setTapSkinStatus = setTapSkinStatus

	local function getTapSkinsMap()
		local mapById, mapByLabel = {}, {}
		for _, entry in ipairs(App.Data.TapSkins or {}) do
			mapById[entry.id] = entry
			mapByLabel[string.lower(entry.label)] = entry
		end
		return mapById, mapByLabel
	end

	local function getTapOrbEntry(labelOrId)
		local target = string.lower(tostring(labelOrId or ""))
		for _, entry in ipairs(App.Data.TapOrbs or {}) do
			if string.lower(entry.label) == target or string.lower(entry.id) == target then
				return entry
			end
		end
		return (App.Data.TapOrbs or {})[1]
	end

	local function collectOwnedTapSkins(data)
		local list = {}
		if type(data) ~= "table" or type(data.inventory) ~= "table" then return list end
		local byId, byLabel = getTapSkinsMap()
		local seen = {}
		local function scanBucket(bucketName, tbl)
			if type(tbl) ~= "table" then return end
			local bLow = string.lower(tostring(bucketName or ""))
			for guid, rec in pairs(tbl) do
				if type(guid) == "string" and guid ~= "" and not seen[guid] and type(rec) == "table" and type(rec.nm) == "string" then
					local clLow = string.lower(tostring(rec.cl or ""))
					local def = byId[rec.nm] or byLabel[string.lower(rec.nm)]
					local isSkin = (clLow == "tapskin" or bLow == "tapskin" or bLow == "tapskins") or (def ~= nil)
					local amt = tonumber(rec.am or rec.amount) or 1
					if isSkin and amt > 0 then
						seen[guid] = true
						local order = (def and def.layoutOrder) or 999
						local clicks = (def and def.clicks) or 0
						local luck = (def and def.luck) or 0
						local eggs = (def and def.eggs) or 0
						local epic = (def and def.epicClick) or 0
						local fp = (def and def.forgePoints) or 1
						local skinId = (def and def.id) or rec.nm
						local skinLbl = (def and def.label) or rec.nm
						table.insert(list, {
							guid = guid, id = skinId, label = skinLbl, amount = amt,
							layoutOrder = order, clicks = clicks, luck = luck,
							eggs = eggs, epicClick = epic, forgePoints = fp,
						})
					end
				end
			end
		end
		scanBucket("tapSkin", data.inventory.tapSkin)
		if #list == 0 then
			for bName, bTbl in pairs(data.inventory) do
				if bName ~= "pet" and bName ~= "tapSkin" then
					scanBucket(bName, bTbl)
				end
			end
		end
		return list
	end

	local function isBetterTapSkin(a, b)
		if not b then return true end
		if a.layoutOrder ~= b.layoutOrder then return a.layoutOrder < b.layoutOrder end
		if a.clicks ~= b.clicks then return a.clicks > b.clicks end
		if a.luck ~= b.luck then return a.luck > b.luck end
		if a.eggs ~= b.eggs then return a.eggs > b.eggs end
		if a.epicClick ~= b.epicClick then return a.epicClick > b.epicClick end
		return false
	end

	local function findOwnedTapOrb(data, orbEntry)
		if type(data) ~= "table" or type(data.inventory) ~= "table" or not orbEntry then return nil, 0 end
		local idLow = string.lower(orbEntry.id)
		local lblLow = string.lower(orbEntry.label)
		local bestGuid, bestAmt, totalAmt = nil, 0, 0
		local seen = {}
		local function scanBucket(bucketName, tbl)
			if type(tbl) ~= "table" then return end
			local bLow = string.lower(tostring(bucketName or ""))
			for guid, rec in pairs(tbl) do
				if type(guid) == "string" and guid ~= "" and not seen[guid] and type(rec) == "table" then
					local nm = rec.nm or rec.name
					if type(nm) == "string" then
						local clLow = string.lower(tostring(rec.cl or ""))
						local nmLow = string.lower(nm)
						if (nmLow == idLow or nmLow == lblLow) and (clLow == "taporb" or clLow == "" or bLow == "taporb" or bLow == "taporbs") then
							seen[guid] = true
							local amt = math.max(0, math.floor(tonumber(rec.am or rec.amount) or 1))
							if amt > 0 then
								totalAmt = totalAmt + amt
								if amt > bestAmt then
									bestGuid = guid
									bestAmt = amt
								end
							end
						end
					end
				end
			end
		end
		scanBucket("tapOrb", data.inventory.tapOrb)
		for bName, bTbl in pairs(data.inventory) do
			if bName ~= "pet" and bName ~= "tapOrb" then
				scanBucket(bName, bTbl)
			end
		end
		if not bestGuid then
			if not App.cachedItemUtils then
				pcall(function()
					App.cachedItemUtils = require(ReplicatedStorage.Shared.Util.ItemUtils)
				end)
			end
			local iu = App.cachedItemUtils
			if type(iu) == "table" and type(iu.getItemFromName) == "function" then
				local okFind, itemObj, guid = pcall(iu.getItemFromName, data, orbEntry.id)
				if okFind and itemObj and type(guid) == "string" and guid ~= "" then
					local avail = 1
					if type(itemObj.getAmount) == "function" then
						local okA, a = pcall(function() return itemObj:getAmount() end)
						if okA and type(a) == "number" then avail = a end
					elseif type(rawget(itemObj, "am")) == "number" then
						avail = rawget(itemObj, "am")
					end
					if avail > 0 then
						return guid, math.floor(avail)
					end
				end
			end
		end
		return bestGuid, (bestAmt > 0 and bestAmt or totalAmt)
	end

	local function isTapOrbOpenSuccess(ok, res)
		if not ok then return false end
		if res == true or res == "success" then return true end
		if type(res) == "table" then
			if res.success == false or res.ok == false or res.err or res.error then return false end
			return true
		end
		if type(res) == "string" then
			local rLow = string.lower(res)
			if rLow == "ok" or rLow == "done" or rLow == "opened" or rLow == "success" then
				return true
			end
		end
		return false
	end

	local function getSharedUtil()
		local ok, mod = pcall(function()
			local shared = ReplicatedStorage:FindFirstChild("Shared")
			local u = shared and shared:FindFirstChild("Util")
			return u and require(u) or nil
		end)
		return (ok and type(mod) == "table") and mod or nil
	end

	function App.executeAutoEquipTapSkin()
		if not App.State.Running or not App.State.AutoEquipTapSkin then return end
		local data = getFarmLiveData()
		if type(data) ~= "table" or type(data.inventory) ~= "table" then return end
		local owned = collectOwnedTapSkins(data)
		if #owned == 0 then return end
		local best = nil
		for _, entry in ipairs(owned) do
			if isBetterTapSkin(entry, best) then best = entry end
		end
		if not best then return end
		local curEq = data.equippedTapSkin
		if curEq and curEq == best.guid then return end

		local pSvc = getKnitService("PlayerService")
		if type(pSvc) == "table" and type(pSvc.profileEquip) == "function" then
			local ok, res = pcall(function() return pSvc:profileEquip(best.guid) end)
			if ok and res == "success" then
				setTapSkinStatus("Equipped " .. best.label)
			end
		end
	end

	function App.executeAutoOpenTapOrb()
		if not App.State.Running or not App.State.AutoOpenTapOrb then return end
		local tapSvc = getKnitService("TapSkinService")
		if type(tapSvc) ~= "table" or type(tapSvc.openTapOrb) ~= "function" then
			setTapSkinStatus("TapSkinService unavailable")
			return
		end
		local data = getFarmLiveData()
		if type(data) ~= "table" then return end
		local orbEntry = getTapOrbEntry(App.State.SelectedTapOrb)
		if not orbEntry then return end

		local util = getSharedUtil()
		local function getOwnedCount(d)
			if type(d) ~= "table" then return 0 end
			if util and type(util.itemUtils) == "table" and type(util.itemUtils.getItemFromNameAndClass) == "function" then
				local ok, itemObj = pcall(util.itemUtils.getItemFromNameAndClass, d, orbEntry.id, "tapOrb")
				if ok then
					if not itemObj then return 0 end
					if type(itemObj.getAmount) == "function" then
						local okA, amt = pcall(function() return itemObj:getAmount() end)
						if okA and type(amt) == "number" then return math.floor(amt) end
					end
				end
			end
			local _, fallbackAmt = findOwnedTapOrb(d, orbEntry)
			return math.floor(fallbackAmt or 0)
		end

		local ownedAmt = getOwnedCount(data)
		if ownedAmt <= 0 then
			setTapSkinStatus("No " .. orbEntry.label .. " owned")
			return
		end

		local isMax = (string.lower(tostring(App.State.TapOrbOpenAmount or "1")) == "max")
		if not isMax then
			setTapSkinStatus("Opening 1x " .. orbEntry.label)
			local ok, res = pcall(function() return tapSvc:openTapOrb(orbEntry.id) end)
			if ok and res then
				setTapSkinStatus("Opened 1x " .. orbEntry.label)
			end
			return
		end

		-- Max mode: mirrors Side.RollAll loop in TapSkinsFrame (open until out of orbs or disabled)
		local opens = 0
		while App.State.Running and App.State.AutoOpenTapOrb do
			local curData = getFarmLiveData()
			if getOwnedCount(curData) <= 0 then
				setTapSkinStatus("No " .. orbEntry.label .. " owned")
				break
			end
			local ok, res = pcall(function() return tapSvc:openTapOrb(orbEntry.id) end)
			if not ok or not res then
				break
			end
			opens = opens + 1
			setTapSkinStatus("Opening Max " .. orbEntry.label .. " (" .. tostring(opens) .. ")")
			task.wait(0.05)
		end
	end

	function App.executeAutoTapForge()
		if not App.State.Running or not App.State.AutoTapForge then return end
		local tapSvc = getKnitService("TapSkinService")
		if type(tapSvc) ~= "table" or type(tapSvc.forgeTapSkin) ~= "function" then
			setTapSkinStatus("TapSkinService unavailable")
			return
		end
		local selMap = type(App.State.SelectedTapForgeSkins) == "table" and App.State.SelectedTapForgeSkins or {}
		local targets = {}
		for _, entry in ipairs(App.Data.TapSkins or {}) do
			if selMap[entry.label] then
				table.insert(targets, entry)
			end
		end
		if #targets == 0 then
			setTapSkinStatus("No forge skins selected")
			return
		end
		local data = getFarmLiveData()
		if type(data) ~= "table" then return end
		local util = getSharedUtil()
		local eqName = nil
		if util and type(util.itemUtils) == "table" and type(util.itemUtils.getItemFromId) == "function" and data.equippedTapSkin then
			local okEq, eqObj = pcall(util.itemUtils.getItemFromId, data, data.equippedTapSkin)
			if okEq and eqObj and type(eqObj.getName) == "function" then
				local okN, n = pcall(function() return eqObj:getName() end)
				if okN and type(n) == "string" then eqName = n end
			end
		end
		local didAny = false
		local skippedEquipped = false
		for _, target in ipairs(targets) do
			if not App.State.Running or not App.State.AutoTapForge then break end
			-- Game blocks crafting your currently equipped tap skin (TapSkinsFrame.showPopupIfSelectedIsEquipped)
			if eqName and eqName == target.id then
				skippedEquipped = true
			else
				local ownedAmt = 0
				if util and type(util.itemUtils) == "table" and type(util.itemUtils.getItemFromName) == "function" then
					local okI, itemObj = pcall(util.itemUtils.getItemFromName, data, target.id)
					if okI and itemObj and type(itemObj.getAmount) == "function" then
						local okA, a = pcall(function() return itemObj:getAmount() end)
						if okA and type(a) == "number" then ownedAmt = math.floor(a) end
					end
				end
				if ownedAmt <= 0 then
					for _, s in ipairs(collectOwnedTapSkins(data)) do
						if s.id == target.id then
							ownedAmt = ownedAmt + (tonumber(s.amount) or 1)
						end
					end
				end
				-- Exact formula from TapSkinsFrame.getCraftAllAmount(): floor(owned * forgePoints / 10)
				local craftAmt = math.floor(ownedAmt * (target.forgePoints or 1) / 10)
				if craftAmt >= 1 then
					local ok, res = pcall(function() return tapSvc:forgeTapSkin(target.id, craftAmt) end)
					if ok and res then
						didAny = true
						setTapSkinStatus("Forged " .. target.label .. " -> x" .. tostring(craftAmt) .. " Basic Orb")
						task.wait(0.1)
					end
				end
			end
		end
		if not didAny then
			if skippedEquipped and #targets == 1 then
				setTapSkinStatus("Cannot forge equipped skin")
			else
				setTapSkinStatus("Waiting for forge skins")
			end
		end
	end
end

do
	-- ==================== MINING ====================
	local function setMiningStatus(msg)
		App.miningStatus = tostring(msg or "Ready.")
		if App.fn.miningStatusUpdater then pcall(App.fn.miningStatusUpdater, App.miningStatus) end
	end

	local function getMiningKnitServerTime()
		if type(App.cachedKnit) == "table" and type(App.cachedKnit.serverTimeNow) == "number" then
			return App.cachedKnit.serverTimeNow
		end
		local ok, t = pcall(function() return workspace:GetServerTimeNow() end)
		return (ok and type(t) == "number") and t or os.time()
	end

	local function ensurePickaxeEquipped(data)
		if type(data) ~= "table" or data.isPickaxeEquipped then return true end
		local inv = data.inventory and data.inventory.pickaxe
		if type(inv) ~= "table" then return false end
		local bestGuid = nil
		for guid, rec in pairs(inv) do
			if type(rec) == "table" then
				bestGuid = guid
				break
			end
		end
		if bestGuid then
			local invSvc = getExactKnitService("InventoryService")
			if invSvc and type(invSvc.useItem) == "function" then
				pcall(function() invSvc:useItem(bestGuid) end)
				return true
			end
		end
		return false
	end

	function App.restoreMineWalkSpeed()
		if App.savedMineWalkSpeed then
			local char = LocalPlayer and LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then pcall(function() hum.WalkSpeed = App.savedMineWalkSpeed end) end
			App.savedMineWalkSpeed = nil
		end
	end

	function App.getMineUpgradesCatalog()
		if type(App.cachedMineUpgradesCatalog) == "table" then return App.cachedMineUpgradesCatalog end
		local out = {}
		pcall(function()
			local mod = require(ReplicatedStorage.Shared.List.Mine.MineUpgrades)
			if type(mod) == "table" then
				for k, v in pairs(mod) do
					local nm = (type(v) == "table" and (v.name or v.title)) or tostring(k)
					table.insert(out, { id = tostring(k), label = tostring(nm) })
				end
			end
		end)
		table.sort(out, function(a, b) return a.label < b.label end)
		if #out > 0 then App.cachedMineUpgradesCatalog = out end
		return out
	end

	function App.getOreProcessorCatalog()
		if type(App.cachedOreProcessorCatalog) == "table" then return App.cachedOreProcessorCatalog end
		local out = {}
		pcall(function()
			local mod = require(ReplicatedStorage.Shared.List.Mine.OresProcessor)
			if type(mod) == "table" then
				for k, v in pairs(mod) do
					local nm = (type(v) == "table" and (v.name or v.title)) or tostring(k)
					table.insert(out, { id = tostring(k), label = tostring(nm) })
				end
			end
		end)
		table.sort(out, function(a, b) return a.label < b.label end)
		if #out > 0 then App.cachedOreProcessorCatalog = out end
		return out
	end

	function App.executeAutoMine()
		if not App.State.Running or not App.State.AutoMine then
			App.restoreMineWalkSpeed()
			return
		end
		local oreSvc = getExactKnitService("OreService")
		if type(oreSvc) ~= "table" then setMiningStatus("Waiting for OreService..."); return end
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		if type(data) ~= "table" then return end
		ensurePickaxeEquipped(data)

		local char = LocalPlayer and LocalPlayer.Character
		local hrp = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hrp then return end

		local farmMode = tostring(App.State.MineFarmMode or "Teleport Farm")
		if hum then
			if farmMode == "Fast Legit Farm" then
				if not App.savedMineWalkSpeed then App.savedMineWalkSpeed = hum.WalkSpeed end
				if hum.WalkSpeed ~= 110 then hum.WalkSpeed = 110 end
			else
				App.restoreMineWalkSpeed()
			end
		end

		local CollectionService = game:GetService("CollectionService")
		local mineMode = tostring(App.State.MineMode or "Normal Ores")
		local targetOre, isAfk = nil, false

		if mineMode == "AFK Ores" or mineMode == "Both" then
			local afkList = CollectionService:GetTagged("AfkOre")
			if #afkList == 0 then
				pcall(function()
					if LocalPlayer and type(LocalPlayer.RequestStreamAroundAsync) == "function" then
						LocalPlayer:RequestStreamAroundAsync(Vector3.new(-5115, -180, 2276), 2)
					end
				end)
				afkList = CollectionService:GetTagged("AfkOre")
			end
			local bestDist = math.huge
			for _, ore in ipairs(afkList) do
				local bId = ore:GetAttribute("buildingId")
				local oreName = ore:GetAttribute("ore")
				local unlocked = (not bId) or (type(data.buildings) == "table" and data.buildings[bId])
				local rec = type(data.afkOres) == "table" and oreName and data.afkOres[oreName]
				if unlocked and rec and not rec.nextSpawn then
					local p = ore.PrimaryPart or ore:FindFirstChildWhichIsA("BasePart")
					if p then
						local d = (p.Position - hrp.Position).Magnitude
						if d < bestDist then
							bestDist = d; targetOre = ore; isAfk = true
						end
					end
				end
			end
		end

		if not targetOre and (mineMode == "Normal Ores" or mineMode == "Both") then
			local bestDist = math.huge
			for _, ore in ipairs(CollectionService:GetTagged("Ore")) do
				local roomId = ore:GetAttribute("roomId")
				local id = ore:GetAttribute("id")
				if roomId and id and type(data.ores) == "table" and type(data.ores[roomId]) == "table" and data.ores[roomId][id] then
					local p = ore.PrimaryPart or ore:FindFirstChildWhichIsA("BasePart")
					if p then
						local d = (p.Position - hrp.Position).Magnitude
						if d < bestDist then
							bestDist = d; targetOre = ore; isAfk = false
						end
					end
				end
			end
		end

		if not targetOre then
			setMiningStatus("Searching for unlocked ores...")
			return
		end

		local primary = targetOre.PrimaryPart or targetOre:FindFirstChildWhichIsA("BasePart")
		if primary then
			local dist = (primary.Position - hrp.Position).Magnitude
			if farmMode == "Teleport Farm" then
				if dist > 8 then
					hrp.CFrame = primary.CFrame + Vector3.new(0, 3, 4)
				end
			elseif hum then
				if dist > 8 then hum:MoveTo(primary.Position) end
			end
		end

		if isAfk then
			local oreName = targetOre:GetAttribute("ore")
			if oreName then
				if App.lastAfkOreName ~= oreName and oreSvc.setAfkOre and type(oreSvc.setAfkOre.Fire) == "function" then
					App.lastAfkOreName = oreName
					pcall(function() oreSvc.setAfkOre:Fire(oreName) end)
				end
				if oreSvc.damageAfk and type(oreSvc.damageAfk.Fire) == "function" then
					pcall(function() oreSvc.damageAfk:Fire(oreName) end)
				end
				setMiningStatus("Mining AFK Ore: " .. tostring(oreName))
			end
		else
			local roomId = targetOre:GetAttribute("roomId")
			local id = targetOre:GetAttribute("id")
			if roomId and id and oreSvc.damage and type(oreSvc.damage.Fire) == "function" then
				pcall(function() oreSvc.damage:Fire(roomId, id) end)
				setMiningStatus("Mining Ore (" .. tostring(roomId) .. ")")
			end
		end
	end

	function App.executeAutoUpgradePickaxe()
		if not App.State.Running or not App.State.AutoUpgradePickaxe then return end
		local svc = getExactKnitService("PickaxeService")
		if svc and type(svc.upgradePickaxe) == "function" then
			local ok, res = pcall(function() return svc:upgradePickaxe() end)
			if ok and res == "success" then setMiningStatus("Upgraded pickaxe!") end
		end
	end

	function App.executeAutoEnchantPickaxe()
		if not App.State.Running or not App.State.AutoEnchantPickaxe then return end
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		if type(data) ~= "table" then return end
		local endsAt = (type(data.pickaxeRune) == "table" and tonumber(data.pickaxeRune.endsAt)) or 0
		if getMiningKnitServerTime() < endsAt then return end
		local tierStr = tostring(App.State.PickaxeRuneTier or "Tier 1")
		local tier = tonumber(tierStr:match("%d+")) or 1
		local svc = getExactKnitService("PickaxeService")
		if svc and type(svc.usePickaxeRune) == "function" then
			pcall(function() return svc:usePickaxeRune(tier) end)
		end
	end

	function App.executeAutoMineUpgrades()
		if not App.State.Running or not App.State.AutoMineUpgrades then return end
		local svc = getExactKnitService("UpgradeService")
		if not svc or type(svc.upgradeMine) ~= "function" then return end
		local sel = type(App.State.SelectedMineUpgrades) == "table" and App.State.SelectedMineUpgrades or {}
		local cat = App.getMineUpgradesCatalog()
		for _, entry in ipairs(cat) do
			if not App.State.Running or not App.State.AutoMineUpgrades then break end
			if sel[entry.label] or next(sel) == nil then
				pcall(function() return svc:upgradeMine(entry.id) end)
				task.wait(0.05)
			end
		end
	end

	function App.executeAutoOreProcessor()
		if not App.State.Running or not App.State.AutoOreProcessor then return end
		local svc = getExactKnitService("RewardService")
		if not svc or type(svc.oreProcessor) ~= "function" then return end
		local sel = type(App.State.SelectedOreProcessorRecipes) == "table" and App.State.SelectedOreProcessorRecipes or {}
		local cat = App.getOreProcessorCatalog()
		for _, entry in ipairs(cat) do
			if not App.State.Running or not App.State.AutoOreProcessor then break end
			if sel[entry.label] then
				pcall(function() return svc:oreProcessor(entry.id, 1) end)
				task.wait(0.06)
			end
		end
	end

	function App.executeAutoUndergroundMarket()
		if not App.State.Running or not App.State.AutoUndergroundMarket then return end
		local svc = getExactKnitService("RewardService")
		if not svc or type(svc.buyUndergroundMarket) ~= "function" then return end
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		if type(data) ~= "table" then return end
		local bought = type(data.undergroundMarketBought) == "table" and data.undergroundMarketBought or {}
		local sel = type(App.State.SelectedMarketSlots) == "table" and App.State.SelectedMarketSlots or {}
		local dt = DateTime.fromUnixTimestamp(getMiningKnitServerTime() + 3600):ToUniversalTime()
		for slot = 1, 5 do
			if not App.State.Running or not App.State.AutoUndergroundMarket then break end
			if sel["Slot " .. tostring(slot)] then
				local seed = dt.Year * 222 + dt.Month * 333 + dt.Day * 444444 + dt.Hour * 33333 + math.floor(dt.Minute / 10) * 555 + LocalPlayer.UserId + slot
				if not bought[tostring(seed)] then
					if App.flushWebhookNow then App.flushWebhookNow() end
					local okU, resU = pcall(function() return svc:buyUndergroundMarket(slot) end)
					if okU and (resU == true or resU == "success" or type(resU) == "table") and App.flushWebhookSource then
						App.flushWebhookSource("shop", "Underground Market", 2.0, nil, true)
					end
					task.wait(0.08)
				end
			end
		end
	end

	function App.executeAutoClaimMinerQuests()
		if not App.State.Running or not App.State.AutoClaimMinerQuests then return end
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		if type(data) ~= "table" then return end
		local tier = tonumber(data.minerQuestTier)
		local prog = tonumber(data.minerQuestProgress) or 0
		local okM, mod = pcall(function() return require(ReplicatedStorage.Shared.List.Mine.MinerQuests) end)
		if okM and type(mod) == "table" and tier and type(mod[tier]) == "table" then
			local req = type(mod[tier].quest) == "table" and tonumber(mod[tier].quest.amount) or math.huge
			if prog < req then return end
		end
		local svc = getExactKnitService("QuestService")
		if svc and type(svc.claimMinerQuest) == "function" then
			if App.flushWebhookNow then App.flushWebhookNow() end
			local okQ, resQ = pcall(function() return svc:claimMinerQuest() end)
			if okQ and (resQ == true or resQ == "success" or type(resQ) == "table") and App.flushWebhookSource then
				App.flushWebhookSource("event", "Miner Quests", 2.0, nil, true)
			end
		end
	end

	function App.buildMiningPage()
		local pg = createPage("Mining")
		pg.addGroupTitle("Mining Status")
		local stCard = pg.addRowCard(48, "Mining Status")
		label(stCard, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Mining Status", zindex = 5 })
		local stLbl = label(stCard, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = App.miningStatus or "Ready.", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
		App.fn.miningStatusUpdater = function(t) stLbl.Text = tostring(t or "Ready.") end

		pg.addGroupTitle("Auto Mine")
		makeModeDd(pg, "Ore Type", App.Data.MineModes, function() return App.State.MineMode end, function(v) App.State.MineMode = v end)
		makeModeDd(pg, "Farm Mode", App.Data.MineFarmModes, function() return App.State.MineFarmMode end, function(v)
			App.State.MineFarmMode = v
			App.restoreMineWalkSpeed()
		end)
		addSwitchRow(pg, { title = "Auto Mine", key = "AutoMine", onToggle = function(a)
			if a then App.Ticks.AutoMine = 0 else App.restoreMineWalkSpeed(); setMiningStatus("Ready.") end
		end })

		pg.addGroupTitle("Pickaxe")
		addSwitchRow(pg, { title = "Auto Upgrade Pickaxe", key = "AutoUpgradePickaxe", onToggle = function(a)
			if a then App.Ticks.UpgradePickaxe = 0 end
		end })
		makeModeDd(pg, "Rune Tier", App.Data.PickaxeRuneTiers, function() return App.State.PickaxeRuneTier end, function(v) App.State.PickaxeRuneTier = v end)
		addSwitchRow(pg, { title = "Auto Enchant Pickaxe", key = "AutoEnchantPickaxe", onToggle = function(a)
			if a then App.Ticks.EnchantPickaxe = 0 end
		end })

		pg.addGroupTitle("Mine Upgrades")
		local mUpOpts = App.getMineUpgradesCatalog()
		makeSelectAll(pg, "Select All Mine Upgrades", "SelectedMineUpgrades", mUpOpts,
			makeMultiSelect(pg, { label = "Select Upgrades", stateMap = "SelectedMineUpgrades", options = mUpOpts, popHeight = 220 })
		)
		addSwitchRow(pg, { title = "Auto Mine Upgrades", key = "AutoMineUpgrades", onToggle = function(a)
			if a then App.Ticks.MineUpgrades = 0 end
		end })

		pg.addGroupTitle("Ore Processor")
		local opOpts = App.getOreProcessorCatalog()
		makeSelectAll(pg, "Select All Recipes", "SelectedOreProcessorRecipes", opOpts,
			makeMultiSelect(pg, { label = "Select Recipes", stateMap = "SelectedOreProcessorRecipes", options = opOpts, popHeight = 220 })
		)
		addSwitchRow(pg, { title = "Auto Ore Processor", key = "AutoOreProcessor", onToggle = function(a)
			if a then App.Ticks.OreProcessor = 0 end
		end })

		pg.addGroupTitle("Underground Market & Quests")
		local mSlotOpts = {}
		for _, s in ipairs(App.Data.MarketSlotLabels) do table.insert(mSlotOpts, { label = s }) end
		makeMultiSelect(pg, { label = "Select Slots", stateMap = "SelectedMarketSlots", options = mSlotOpts, popHeight = 180 })
		addSwitchRow(pg, { title = "Auto Buy Underground Market", key = "AutoUndergroundMarket", onToggle = function(a)
			if a then App.Ticks.UndergroundMarket = 0 end
		end })
		addSwitchRow(pg, { title = "Auto Claim Miner Quests", key = "AutoClaimMinerQuests", onToggle = function(a)
			if a then App.Ticks.MinerQuests = 0 end
		end })
	end
end

do
	-- ==================== BUILDING ====================
	local function setBuildingStatus(msg)
		App.buildingStatus = tostring(msg or "Ready.")
		if App.fn.buildingStatusUpdater then pcall(App.fn.buildingStatusUpdater, App.buildingStatus) end
	end

	local function getAllBuildingGroupsLive()
		local groups = App.Data.BuildingGroups or {}
		for _, g in ipairs(groups) do
			if g.isClan and #g.items == 0 then
				pcall(function()
					local mod = require(ReplicatedStorage.Shared.List.Clans.Buildings)
					if type(mod) == "table" then
						for k, v in pairs(mod) do
							local nm = (type(v) == "table" and v.name) or tostring(k)
							table.insert(g.items, { id = tostring(k), name = tostring(nm), isClan = true })
						end
						table.sort(g.items, function(a, b) return a.name < b.name end)
					end
				end)
			end
		end
		return groups
	end

	function App.executeAutoBuild()
		if not App.State.Running or (not App.State.AutoBuildSelected and not App.State.AutoBuildAll) then return end
		local svc = getExactKnitService("BuildingService")
		if type(svc) ~= "table" or type(svc.build) ~= "function" then
			setBuildingStatus("Waiting for BuildingService...")
			return
		end
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		local built = (type(data) == "table" and type(data.buildings) == "table") and data.buildings or {}
		local sel = type(App.State.SelectedBuildings) == "table" and App.State.SelectedBuildings or {}
		local bList = nil
		pcall(function() bList = require(ReplicatedStorage.Shared.List.Buildings) end)
		local utilMod = App.cachedUtilMod
		if not utilMod then pcall(function() utilMod = require(ReplicatedStorage.Shared.Util) end); App.cachedUtilMod = utilMod end
		local getItemFromName = (type(utilMod) == "table" and type(utilMod.itemUtils) == "table" and type(utilMod.itemUtils.getItemFromName) == "function") and utilMod.itemUtils.getItemFromName or nil

		local buildAll = App.State.AutoBuildAll == true
		local builtCount = 0
		for _, grp in ipairs(getAllBuildingGroupsLive()) do
			if not grp.isClan then
				for _, item in ipairs(grp.items) do
					if not App.State.Running or (not App.State.AutoBuildSelected and not App.State.AutoBuildAll) then break end
					if (buildAll or sel[item.id]) and not built[item.id] then
						local canTry = true
						local cfg = (type(bList) == "table") and bList[item.id] or nil
						if type(cfg) == "table" then
							if cfg.previousBuilding and not built[cfg.previousBuilding] then canTry = false end
							if canTry and getItemFromName and type(data) == "table" and type(cfg.required) == "table" then
								for _, req in ipairs(cfg.required) do
									local okI, owned = pcall(getItemFromName, data, req:getName())
									if not okI or not owned or owned:getAmount() < req:getAmount() then
										canTry = false; break
									end
								end
							end
						end
						if canTry then
							local okB, resB = pcall(function() return svc:build(item.id) end)
							if okB and resB == "success" then
								builtCount += 1
								setBuildingStatus("Built: " .. item.name)
								task.wait(0.1)
							end
						end
					end
				end
			end
		end
		if builtCount == 0 then
			setBuildingStatus("Waiting for items / prerequisites...")
		end
	end

	function App.executeAutoBuildClan()
		if not App.State.Running or not App.State.AutoBuildClan then return end
		local svc = getExactKnitService("ClanService")
		if type(svc) ~= "table" or type(svc.build) ~= "function" then return end
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		local built = (type(data) == "table" and type(data.clanBuildings) == "table") and data.clanBuildings or {}
		local sel = type(App.State.SelectedBuildings) == "table" and App.State.SelectedBuildings or {}
		local buildAll = (next(sel) == nil)
		for _, grp in ipairs(getAllBuildingGroupsLive()) do
			if grp.isClan then
				for _, item in ipairs(grp.items) do
					if not App.State.Running or not App.State.AutoBuildClan then break end
					if (buildAll or sel[item.id]) and not built[item.id] then
						local okB, resB = pcall(function() return svc:build(item.id) end)
						if okB and resB == "success" then
							setBuildingStatus("Built clan: " .. item.name)
							task.wait(0.15)
						end
					end
				end
			end
		end
	end

	function App.buildBuildingPage()
		local pg = createPage("Building")
		pg.addGroupTitle("Building Status")
		local stCard = pg.addRowCard(48, "Building Status")
		label(stCard, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Building Status", zindex = 5 })
		local stLbl = label(stCard, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = App.buildingStatus or "Ready.", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
		App.fn.buildingStatusUpdater = function(t) stLbl.Text = tostring(t or "Ready.") end

		pg.addGroupTitle("Select Buildings by Group")
		local bRowCard = pg.addRowCard(42, "Select Buildings")
		label(bRowCard, { size = UDim2.new(0.48, 0, 1, 0), text = "Select Buildings", zindex = 5 })
		local bBtn, bTxt = makeDdBtn(bRowCard, 198, "--")
		local function refreshBuildingDdText()
			local m = type(App.State.SelectedBuildings) == "table" and App.State.SelectedBuildings or {}
			local cnt = 0
			for _, v in pairs(m) do if v == true then cnt += 1 end end
			bTxt.Text = (cnt == 0 and "--") or (tostring(cnt) .. " Selected")
		end
		refreshBuildingDdText()
		table.insert(App.UI.refreshers, refreshBuildingDdText)

		local expanded = { misc = true, train = false, mine = false, chests = false, secret = false, dungeon = false, explorer = false, minionVillage = false, clan = false }
		trackConn(bBtn.MouseButton1Click:Connect(function()
			if not App.State.Running then return end
			local groups = getAllBuildingGroupsLive()
			local data = App.getLiveGameData and App.getLiveGameData() or nil
			local builtMap = (type(data) == "table" and type(data.buildings) == "table") and data.buildings or {}
			local clanBuiltMap = (type(data) == "table" and type(data.clanBuildings) == "table") and data.clanBuildings or {}

			openDd(bBtn, 328, 360, function(ls)
				local items = {}
				local ord = 0
				for _, grp in ipairs(groups) do
					ord += 1
					local hdrBtn = Instance.new("TextButton")
					hdrBtn.LayoutOrder = ord
					hdrBtn.Size = UDim2.new(1, -6, 0, 32)
					hdrBtn.BackgroundColor3 = App.Theme.ControlBg
					hdrBtn.BackgroundTransparency = 0.08
					hdrBtn.BorderSizePixel = 0
					hdrBtn.Text = ""
					hdrBtn.AutoButtonColor = false
					hdrBtn.ZIndex = 53
					hdrBtn.Parent = ls
					corner(hdrBtn, 6)
					local hs = stroke(hdrBtn, 0.35, 1.1)
					hs.Color = grp.color or App.Theme.AccentBlue

					local accBar = Instance.new("Frame")
					accBar.Size = UDim2.new(0, 4, 1, -8)
					accBar.Position = UDim2.new(0, 4, 0, 4)
					accBar.BackgroundColor3 = grp.color or App.Theme.AccentBlue
					accBar.BorderSizePixel = 0
					accBar.ZIndex = 54
					accBar.Parent = hdrBtn
					corner(accBar, 99)

					local chev = label(hdrBtn, {
						size = UDim2.new(0, 16, 1, 0), pos = UDim2.new(0, 12, 0, 0),
						text = expanded[grp.key] and "v" or ">", color = grp.color or App.Theme.AccentBlue, textSize = 12, zindex = 54,
					})
					local titleLbl = label(hdrBtn, {
						size = UDim2.new(1, -108, 1, 0), pos = UDim2.new(0, 28, 0, 0),
						text = grp.label, color = App.Theme.TextPrimary, textSize = 11.5, zindex = 54,
					})
					local toggleAllBtn = Instance.new("TextButton")
					toggleAllBtn.Size = UDim2.new(0, 62, 0, 20)
					toggleAllBtn.Position = UDim2.new(1, -68, 0.5, -10)
					toggleAllBtn.BackgroundColor3 = App.Theme.CardBg
					toggleAllBtn.BorderSizePixel = 0
					toggleAllBtn.Text = "All"
					toggleAllBtn.TextColor3 = grp.color or App.Theme.AccentBlue
					toggleAllBtn.Font = Enum.Font.GothamBold
					toggleAllBtn.TextSize = 10
					toggleAllBtn.AutoButtonColor = false
					toggleAllBtn.ZIndex = 55
					toggleAllBtn.Parent = hdrBtn
					corner(toggleAllBtn, 5)
					stroke(toggleAllBtn, 0.4, 1)

					local secRows = {}
					local bSource = grp.isClan and clanBuiltMap or builtMap
					local function updateHdr()
						local selCnt, doneCnt, unbuiltCnt = 0, 0, 0
						for _, r in ipairs(secRows) do
							if r.done then doneCnt += 1 else unbuiltCnt += 1; if App.State.SelectedBuildings[r.id] then selCnt += 1 end end
						end
						titleLbl.Text = grp.label .. " (" .. tostring(doneCnt) .. "/" .. tostring(#secRows) .. ")"
						toggleAllBtn.Text = (unbuiltCnt == 0 and "Done") or ((selCnt >= unbuiltCnt) and "Clear" or "All")
					end

					for _, bEntry in ipairs(grp.items) do
						ord += 1
						local isDone = bSource[bEntry.id] ~= nil
						local sel = (not isDone) and (App.State.SelectedBuildings[bEntry.id] == true)
						local row, barRef, rowLbl = popupRow(ls, ord, bEntry.name, sel, true, function(rb, bar)
							if isDone then return end
							local nextSel = not (App.State.SelectedBuildings[bEntry.id] == true)
							App.State.SelectedBuildings[bEntry.id] = nextSel or nil
							if bar then bar.Visible = nextSel end
							tween(rb, { BackgroundColor3 = nextSel and App.Theme.ActiveTabBg or App.Theme.CardBg }, 0.16)
							updateHdr()
							refreshBuildingDdText()
							scheduleAutoSave()
						end)
						if isDone then
							row.BackgroundTransparency = 0.25
							if barRef then barRef.Visible = false end
							if rowLbl then rowLbl.Size = UDim2.new(1, -40, 1, 0); rowLbl.TextColor3 = App.Theme.TextMuted end
							label(row, {
								size = UDim2.new(0, 24, 1, 0), pos = UDim2.new(1, -28, 0, 0),
								text = "✓", color = Color3.fromRGB(110, 235, 145), textSize = 14, align = Enum.TextXAlignment.Center, zindex = 54,
							})
						end
						row.Visible = expanded[grp.key] == true
						local rec = { row = row, bar = barRef, id = bEntry.id, done = isDone }
						table.insert(secRows, rec)
						table.insert(items, {
							row = row,
							label = string.lower(grp.label .. " " .. bEntry.name .. " " .. bEntry.id),
							isVisibleFn = function(q) return (q ~= "") or (expanded[grp.key] == true) end,
						})
					end
					updateHdr()
					hdrBtn.MouseButton1Click:Connect(function()
						expanded[grp.key] = not expanded[grp.key]
						chev.Text = expanded[grp.key] and "v" or ">"
						for _, r in ipairs(secRows) do r.row.Visible = expanded[grp.key] == true end
					end)
					toggleAllBtn.MouseButton1Click:Connect(function()
						local unbuiltCnt, allSel = 0, true
						for _, r in ipairs(secRows) do
							if not r.done then
								unbuiltCnt += 1
								if not App.State.SelectedBuildings[r.id] then allSel = false end
							end
						end
						if unbuiltCnt == 0 then return end
						local tv = (not allSel) or nil
						for _, r in ipairs(secRows) do
							if not r.done then
								App.State.SelectedBuildings[r.id] = tv
								r.row.BackgroundColor3 = tv and App.Theme.ActiveTabBg or App.Theme.CardBg
								if r.bar then r.bar.Visible = (tv == true) end
							end
						end
						updateHdr()
						refreshBuildingDdText()
						scheduleAutoSave()
					end)
				end
				return items
			end)
		end))

		pg.addGroupTitle("Building Automation")
		addSwitchRow(pg, { title = "Auto Build Selected", key = "AutoBuildSelected", onToggle = function(a)
			if a then App.Ticks.AutoBuild = 0 else setBuildingStatus("Ready.") end
		end })
		addSwitchRow(pg, { title = "Auto Build All", sub = "Builds every unbuilt structure you can afford", key = "AutoBuildAll", onToggle = function(a)
			if a then App.Ticks.AutoBuild = 0 else setBuildingStatus("Ready.") end
		end })
		addSwitchRow(pg, { title = "Auto Build Clan Buildings", key = "AutoBuildClan", onToggle = function(a)
			if a then App.Ticks.AutoBuildClan = 0 end
		end })
	end
end

do
	-- ==================== AXE / TREE ====================
	local function setAxeTreeStatus(msg)
		App.axeTreeStatus = tostring(msg or "Ready.")
		if App.fn.axeTreeStatusUpdater then pcall(App.fn.axeTreeStatusUpdater, App.axeTreeStatus) end
	end

	local function getTreeKnitServerTime()
		if type(App.cachedKnit) == "table" and type(App.cachedKnit.serverTimeNow) == "number" then
			return App.cachedKnit.serverTimeNow
		end
		local ok, t = pcall(function() return workspace:GetServerTimeNow() end)
		return (ok and type(t) == "number") and t or os.time()
	end

	local function ensureAxeEquipped(data)
		if type(data) ~= "table" or data.isAxeEquipped then return true end
		local inv = data.inventory and data.inventory.axe
		if type(inv) ~= "table" then return false end
		local bestGuid = nil
		for guid, rec in pairs(inv) do
			if type(rec) == "table" then bestGuid = guid; break end
		end
		if bestGuid then
			local invSvc = getExactKnitService("InventoryService")
			if invSvc and type(invSvc.useItem) == "function" then
				pcall(function() invSvc:useItem(bestGuid) end)
				return true
			end
		end
		return false
	end

	function App.restoreTreeWalkSpeed()
		if App.savedTreeWalkSpeed then
			local char = LocalPlayer and LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then pcall(function() hum.WalkSpeed = App.savedTreeWalkSpeed end) end
			App.savedTreeWalkSpeed = nil
		end
	end

	function App.getForestUpgradesCatalog()
		if type(App.cachedForestUpgradesCatalog) == "table" then return App.cachedForestUpgradesCatalog end
		local out = {}
		pcall(function()
			local mod = require(ReplicatedStorage.Shared.List.Halloween.ForestUpgrades)
			if type(mod) == "table" then
				for k, v in pairs(mod) do
					local nm = (type(v) == "table" and (v.name or v.title)) or tostring(k)
					table.insert(out, { id = tostring(k), label = tostring(nm) })
				end
			end
		end)
		table.sort(out, function(a, b) return a.label < b.label end)
		if #out > 0 then App.cachedForestUpgradesCatalog = out end
		return out
	end

	function App.executeAutoFarmTree()
		if not App.State.Running or not App.State.AutoFarmTree then
			App.restoreTreeWalkSpeed()
			return
		end
		local treeSvc = getExactKnitService("TreeService")
		if type(treeSvc) ~= "table" or not treeSvc.damage2 or type(treeSvc.damage2.Fire) ~= "function" then
			setAxeTreeStatus("Waiting for TreeService...")
			return
		end
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		if type(data) ~= "table" then return end
		ensureAxeEquipped(data)

		if not App.cachedLumberId and type(treeSvc.getLumberId) == "function" then
			local okL, lid = pcall(function() return treeSvc:getLumberId() end)
			if okL and lid ~= nil then App.cachedLumberId = lid end
		end

		local char = LocalPlayer and LocalPlayer.Character
		local hrp = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hrp then return end

		local farmMode = tostring(App.State.TreeFarmMode or "Teleport Farm")
		if hum then
			if farmMode == "Fast Legit Farm" then
				if not App.savedTreeWalkSpeed then App.savedTreeWalkSpeed = hum.WalkSpeed end
				if hum.WalkSpeed ~= 110 then hum.WalkSpeed = 110 end
			else
				App.restoreTreeWalkSpeed()
			end
		end

		local sel = type(App.State.SelectedTreeGroups) == "table" and App.State.SelectedTreeGroups or {}
		local useAll = (next(sel) == nil)
		local CollectionService = game:GetService("CollectionService")
		local bestTree, bestPos, bestDist = nil, nil, math.huge
		for _, tree in ipairs(CollectionService:GetTagged("Tree")) do
			local gid = tree:GetAttribute("groupId")
			local tid = tree:GetAttribute("treeId")
			if gid and tid and (useAll or sel[gid] or sel[(gid:sub(1,1):upper() .. gid:sub(2))]) then
				local grpData = type(data.trees) == "table" and data.trees[gid]
				local tData = type(grpData) == "table" and grpData[tid]
				if type(tData) == "table" and (tonumber(tData.hp) or 0) > 0 and tData.respawn == nil then
					local mdl = tree:FindFirstChildWhichIsA("Model")
					local p = (mdl and mdl.PrimaryPart) or tree:FindFirstChildWhichIsA("BasePart", true)
					if p then
						local d = (p.Position - hrp.Position).Magnitude
						if d < bestDist then
							bestDist = d; bestTree = tree; bestPos = p.Position
						end
					end
				end
			end
		end

		if not bestTree then
			setAxeTreeStatus("No active trees in selected groups...")
			return
		end

		if farmMode == "Teleport Farm" then
			if bestDist > 9 then
				hrp.CFrame = CFrame.new(bestPos + Vector3.new(4, 2.5, 0), bestPos)
			end
		elseif hum then
			if bestDist > 9 then hum:MoveTo(bestPos) end
		end

		local gid = bestTree:GetAttribute("groupId")
		local tid = bestTree:GetAttribute("treeId")
		pcall(function() treeSvc.damage2:Fire(gid, tid, App.cachedLumberId) end)
		setAxeTreeStatus("Chopping " .. tostring(gid) .. " tree (" .. farmMode .. ")")
	end

	function App.executeAutoUpgradeAxe()
		if not App.State.Running or not App.State.AutoUpgradeAxe then return end
		local svc = getExactKnitService("AxeService")
		if svc and type(svc.upgradeAxe) == "function" then
			local ok, res = pcall(function() return svc:upgradeAxe() end)
			if ok and res == "success" then setAxeTreeStatus("Upgraded axe!") end
		end
	end

	function App.executeAutoForestUpgrades()
		if not App.State.Running or not App.State.AutoForestUpgrades then return end
		local svc = getExactKnitService("UpgradeService")
		if not svc or type(svc.upgradeForest) ~= "function" then return end
		local sel = type(App.State.SelectedForestUpgrades) == "table" and App.State.SelectedForestUpgrades or {}
		local useAll = (next(sel) == nil)
		for _, entry in ipairs(App.getForestUpgradesCatalog()) do
			if not App.State.Running or not App.State.AutoForestUpgrades then break end
			if useAll or sel[entry.label] then
				pcall(function() return svc:upgradeForest(entry.id) end)
				task.wait(0.05)
			end
		end
	end

	function App.executeAutoLumberjackClaim()
		if not App.State.Running or not App.State.AutoLumberjackClaim then return end
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		if type(data) ~= "table" then return end
		local rewards = type(data.lumberjackRewards) == "table" and data.lumberjackRewards or {}
		if #rewards == 0 or getTreeKnitServerTime() < (tonumber(data.lumberjackFinished) or 0) then return end
		local svc = getExactKnitService("LumberjackService")
		if svc and type(svc.claim) == "function" then
			local ok, res = pcall(function() return svc:claim() end)
			if ok and res == "success" then setAxeTreeStatus("Claimed Lumberjack rewards!") end
		end
	end

	function App.executeAutoLumberjackUpgrade()
		if not App.State.Running or not App.State.AutoLumberjackUpgrade then return end
		local svc = getExactKnitService("LumberjackService")
		if svc and type(svc.upgrade) == "function" then
			pcall(function() return svc:upgrade() end)
		end
	end

	function App.executeAutoLumberjackSend()
		if not App.State.Running or not App.State.AutoLumberjackSend then return end
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		if type(data) ~= "table" then return end
		local rewards = type(data.lumberjackRewards) == "table" and data.lumberjackRewards or {}
		if #rewards > 0 or getTreeKnitServerTime() < (tonumber(data.lumberjackFinished) or 0) then return end
		local svc = getExactKnitService("LumberjackService")
		if svc and type(svc.buyLumberjack) == "function" then
			local mapId = tostring(App.State.LumberjackMapId or "spawn")
			local hrIdx = tonumber(App.State.LumberjackHours) or 1
			pcall(function() return svc:buyLumberjack(mapId, hrIdx, {}) end)
		end
	end

	function App.buildAxeTreePage()
		local pg = createPage("Axe/Tree")
		pg.addGroupTitle("Axe/Tree Status")
		local stCard = pg.addRowCard(48, "Axe/Tree Status")
		label(stCard, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 7), text = "Axe/Tree Status", zindex = 5 })
		local stLbl = label(stCard, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 25), text = App.axeTreeStatus or "Ready.", color = App.Theme.TextMuted, textSize = 11.5, zindex = 5 })
		App.fn.axeTreeStatusUpdater = function(t) stLbl.Text = tostring(t or "Ready.") end

		pg.addGroupTitle("Auto Farm Tree")
		makeModeDd(pg, "Farm Mode", App.Data.TreeFarmModes, function() return App.State.TreeFarmMode end, function(v)
			App.State.TreeFarmMode = v
			App.restoreTreeWalkSpeed()
		end)
		local tgOpts = {}
		for _, g in ipairs(App.Data.TreeGroups or {}) do table.insert(tgOpts, { id = g.id, label = g.label }) end
		makeSelectAll(pg, "Select All Tree Groups", "SelectedTreeGroups", tgOpts,
			makeMultiSelect(pg, { label = "Tree Groups", stateMap = "SelectedTreeGroups", options = tgOpts, popHeight = 250 })
		)
		addSwitchRow(pg, { title = "Auto Farm Tree", key = "AutoFarmTree", onToggle = function(a)
			if a then App.Ticks.AutoFarmTree = 0 else App.restoreTreeWalkSpeed(); setAxeTreeStatus("Ready.") end
		end })

		pg.addGroupTitle("Axe & Forest Upgrades")
		addSwitchRow(pg, { title = "Auto Upgrade Axe", key = "AutoUpgradeAxe", onToggle = function(a)
			if a then App.Ticks.UpgradeAxe = 0 end
		end })
		local fUpOpts = App.getForestUpgradesCatalog()
		makeSelectAll(pg, "Select All Forest Upgrades", "SelectedForestUpgrades", fUpOpts,
			makeMultiSelect(pg, { label = "Forest Upgrades", stateMap = "SelectedForestUpgrades", options = fUpOpts, popHeight = 220 })
		)
		addSwitchRow(pg, { title = "Auto Forest Upgrades", key = "AutoForestUpgrades", onToggle = function(a)
			if a then App.Ticks.ForestUpgrades = 0 end
		end })

		pg.addGroupTitle("Lumberjack House")
		addSwitchRow(pg, { title = "Auto Claim Lumberjack", key = "AutoLumberjackClaim", onToggle = function(a)
			if a then App.Ticks.LumberjackClaim = 0 end
		end })
		addSwitchRow(pg, { title = "Auto Upgrade Lumberjack", key = "AutoLumberjackUpgrade", onToggle = function(a)
			if a then App.Ticks.LumberjackUpgrade = 0 end
		end })
		local mapList = {}
		for _, g in ipairs(App.Data.TreeGroups or {}) do table.insert(mapList, g.id) end
		makeModeDd(pg, "Lumberjack Map", mapList, function() return App.State.LumberjackMapId end, function(v) App.State.LumberjackMapId = v end)
		makeModeDd(pg, "Duration Index", { "1", "2", "3", "4" }, function() return App.State.LumberjackHours end, function(v) App.State.LumberjackHours = v end)
		addSwitchRow(pg, { title = "Auto Send Lumberjack", key = "AutoLumberjackSend", onToggle = function(a)
			if a then App.Ticks.LumberjackSend = 0 end
		end })
	end
end

do
	local TRADING_PLAZA_PLACE_ID = 121018716415471
	local TRADING_PLAZA_DEV_PLACE_ID = 109849716734887
	local MAIN_DEV_PLACE_ID = 77250050198520
	local SNIPER_HOP_FILE = CONFIG_FOLDER .. "/_booth_sniper_state.json"

	-- Strictly the 4 tradeable item categories in Rebirth Champions Ultimate
	local SNIPER_CATEGORIES = { "All", "Pet", "Exclusive Egg", "Aura", "Hoverboard" }

	local SNIPER_CLASS_DEFS = {
		{ module = "ExclusiveEggs", itemClass = "exclusiveEgg", category = "Exclusive Egg" },
		{ module = "Auras", itemClass = "aura", category = "Aura" },
		{ module = "Mounts", itemClass = "mount", category = "Hoverboard" },
	}

	-- Exact pet tiers & shiny flag from ReplicatedStorage.Shared.List.Pets.Tiers:
	-- 1 = Normal, 2 = Golden, 3 = Toxic, 4 = Galaxy, 5 = Rainbow (+ sh = Shiny)
	local PET_MUTATIONS = {
		{ id = "Any", label = "Any", tier = nil, shiny = nil, color = Color3.fromRGB(220, 228, 240) },
		{ id = "Normal", label = "Normal", tier = 1, shiny = false, color = Color3.fromRGB(210, 218, 230) },
		{ id = "Golden", label = "Golden", tier = 2, shiny = false, color = Color3.fromRGB(255, 214, 64) },
		{ id = "Toxic", label = "Toxic", tier = 3, shiny = false, color = Color3.fromRGB(98, 245, 72) },
		{ id = "Galaxy", label = "Galaxy", tier = 4, shiny = false, color = Color3.fromRGB(206, 128, 255) },
		{ id = "Rainbow", label = "Rainbow", tier = 5, shiny = false, color = Color3.fromRGB(255, 130, 210) },
		{ id = "Shiny", label = "Shiny", tier = 1, shiny = true, color = Color3.fromRGB(255, 246, 168) },
		{ id = "Golden Shiny", label = "Golden Shiny", tier = 2, shiny = true, color = Color3.fromRGB(255, 228, 108) },
		{ id = "Toxic Shiny", label = "Toxic Shiny", tier = 3, shiny = true, color = Color3.fromRGB(152, 255, 128) },
		{ id = "Galaxy Shiny", label = "Galaxy Shiny", tier = 4, shiny = true, color = Color3.fromRGB(228, 168, 255) },
		{ id = "Rainbow Shiny", label = "Rainbow Shiny", tier = 5, shiny = true, color = Color3.fromRGB(255, 174, 234) },
	}
	local PET_MUTATION_MAP = {}
	for _, m in ipairs(PET_MUTATIONS) do PET_MUTATION_MAP[m.id] = m end

	App.boothSniperStatus = "Idle."
	App.boothSniperBestDeal = "None"
	App.boothSniperBoughtCount = 0
	App.boothSniperCooldowns = {}
	App.boothSniperLastGlobalQueryAt = 0
	App.boothSniperLastGlobalOk = false
	App.boothSniperLastGlobalRawCount = 0
	App.boothSniperLastGlobalError = nil
	App.boothSniperGlobalBackoffUntil = 0
	App.boothSniperGlobalRetrying = false
	App.boothSniperGlobalInterval = 0.1
	App.boothSniperGlobalFetching = false
	App.boothSniperLastGlobalRaw = nil
	App.boothSniperLastFilterSig = ""
	App.boothSniperLastLocalQueryAt = 0
	App.boothSniperGlobalOffers = {}
	App.boothSniperLocalBooths = {}
	App.boothSniperBoothOwners = {}
	App.boothSniperRawLocalOffers = {}
	App.boothSniperLiveLocalOffers = {}
	App.boothSniperSignalsHookedFor = nil
	App.boothSniperPendingRescan = false
	App.boothSniperEmptyMainCount = 0
	App.boothSniperPendingDeal = nil
	App.boothSniperLastHopAt = 0
	App.boothSniperBusy = false

	local function setBoothSniperStatus(txt)
		App.boothSniperStatus = tostring(txt or "Idle.")
		if App.fn.boothSniperStatusUpdater then
			pcall(App.fn.boothSniperStatusUpdater, App.boothSniperStatus)
		end
	end

	local function setBoothSniperDealText(txt)
		App.boothSniperBestDeal = tostring(txt or "None")
		if App.fn.boothSniperDealUpdater then
			pcall(App.fn.boothSniperDealUpdater, App.boothSniperBestDeal)
		end
	end

	local function normalizeSniperText(s)
		return (string.lower(tostring(s or "")):gsub("[^%w]", ""))
	end

	local function getMutationDef(mutId)
		return PET_MUTATION_MAP[tostring(mutId or "Any")] or PET_MUTATIONS[1]
	end

	local function getPlazaPlaceIds()
		local plazaId, plazaDevId, mainDevId = TRADING_PLAZA_PLACE_ID, TRADING_PLAZA_DEV_PLACE_ID, MAIN_DEV_PLACE_ID
		pcall(function()
			local shared = ReplicatedStorage:FindFirstChild("Shared")
			local varsMod = shared and shared:FindFirstChild("Variables")
			if varsMod then
				local vars = require(varsMod)
				if type(vars) == "table" and type(vars.placeIds) == "table" then
					if tonumber(vars.placeIds.tradingPlaza) then plazaId = tonumber(vars.placeIds.tradingPlaza) end
					if tonumber(vars.placeIds.tradingPlazaDev) then plazaDevId = tonumber(vars.placeIds.tradingPlazaDev) end
					if tonumber(vars.placeIds.mainDev) then mainDevId = tonumber(vars.placeIds.mainDev) end
				end
			end
		end)
		return plazaId, plazaDevId, mainDevId
	end

	local function getTargetPlazaPlaceId()
		local plazaId, plazaDevId, mainDevId = getPlazaPlaceIds()
		return (tonumber(game.PlaceId) == mainDevId) and plazaDevId or plazaId
	end

	local function isInTradingPlaza()
		if workspace:GetAttribute("isTradingPlaza") == true or _G.isTradingPlaza == true then
			return true
		end
		local plazaId, plazaDevId = getPlazaPlaceIds()
		local pid = tonumber(game.PlaceId) or 0
		return (pid == plazaId or pid == plazaDevId)
	end

	local function getTradingPlazaService()
		return getExactKnitService("TradingPlazaService")
	end

	local function getTradingPlazaController()
		if type(App.cachedTradingPlazaCtrl) == "table" then return App.cachedTradingPlazaCtrl end
		local ctrl = nil
		pcall(function()
			local pkg = ReplicatedStorage:FindFirstChild("Packages")
			local km = pkg and pkg:FindFirstChild("Knit")
			local k = App.cachedKnit or (km and require(km))
			if k and type(k.GetController) == "function" then
				ctrl = k.GetController("TradingPlazaController")
			end
		end)
		if type(ctrl) == "table" then App.cachedTradingPlazaCtrl = ctrl end
		return ctrl
	end

	local function getSharedUtil()
		if type(App.cachedUtilMod) == "table" then return App.cachedUtilMod end
		local okU, mod = pcall(function()
			local shared = ReplicatedStorage:FindFirstChild("Shared")
			local um = shared and shared:FindFirstChild("Util")
			return um and require(um)
		end)
		if okU and type(mod) == "table" then
			App.cachedUtilMod = mod
			return mod
		end
		return nil
	end

	local function saveSniperHopState(active, pendingDeal)
		if not hasFileApi() then return end
		pcall(function()
			ensureHubFolder()
			if writefile then
				writefile(SNIPER_HOP_FILE, HttpService:JSONEncode({
					active = active == true,
					ts = os.time(),
					targets = App.State.BoothSniperTargets or {},
					category = App.State.BoothSniperCategory or "All",
					bought = tonumber(App.boothSniperBoughtCount) or 0,
					pending = (type(pendingDeal) == "table") and pendingDeal or nil,
				}))
			end
		end)
	end

	function App.restoreBoothSniperHopState()
		if not hasFileApi() or not App.isPremium() then return end
		pcall(function()
			if not (isfile and isfile(SNIPER_HOP_FILE) and readfile) then return end
			local raw = readfile(SNIPER_HOP_FILE)
			local data = HttpService:JSONDecode(raw)
			if type(data) ~= "table" then return end
			local nowTs = os.time()
			if data.active == true and (nowTs - (tonumber(data.ts) or 0)) <= 180 then
				if type(data.targets) == "table" and next(App.State.BoothSniperTargets or {}) == nil then
					local validTradeClasses = { pet = true, exclusiveEgg = true, aura = true, mount = true }
					local clean = {}
					for k, v in pairs(data.targets) do
						if type(k) == "string" and type(v) == "table" and validTradeClasses[tostring(v.itemClass or "")] then
							if tostring(v.itemClass or "") == "pet" then
								local rules = {}
								if type(v.mutationRules) == "table" then
									for _, rv in ipairs(v.mutationRules) do
										if type(rv) == "table" then
											local rMp = tonumber(rv.maxPrice) or 0
											table.insert(rules, {
												mutation = (type(rv.mutation) == "string" and rv.mutation ~= "") and rv.mutation or "Any",
												maxPrice = rMp,
												maxPriceText = tostring(rv.maxPriceText or (rMp > 0 and formatNum(rMp) or "")),
											})
										end
									end
								end
								if #rules == 0 then
									local mp = tonumber(v.maxPrice) or 0
									table.insert(rules, {
										mutation = (type(v.mutation) == "string" and v.mutation ~= "") and v.mutation or "Any",
										maxPrice = mp,
										maxPriceText = tostring(v.maxPriceText or (mp > 0 and formatNum(mp) or "")),
									})
								end
								v.mutationRules = rules
								v.mutation = rules[1].mutation
								v.maxPrice = rules[1].maxPrice
								v.maxPriceText = rules[1].maxPriceText
							end
							clean[k] = v
						end
					end
					App.State.BoothSniperTargets = clean
				end
				if type(data.category) == "string" and data.category ~= "" then
					App.State.BoothSniperCategory = data.category
				end
				App.boothSniperBoughtCount = tonumber(data.bought) or 0
				App.boothSniperPendingDeal = (type(data.pending) == "table") and data.pending or nil
				App.State.BoothSniperAutoBuy = true
				if App.fn.refreshBoothSniperList then pcall(App.fn.refreshBoothSniperList) end
				if App.boothSniperPendingDeal and App.boothSniperPendingDeal.label then
					setBoothSniperStatus("Arrived! Buying " .. tostring(App.boothSniperPendingDeal.label) .. "...")
				else
					setBoothSniperStatus("Resumed global Booth Sniper...")
				end
			end
		end)
	end

	local function isTradingPlazaUnlocked()
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		if type(data) == "table" and data.unlockedTradingPlaza == false then
			return false
		end
		return true
	end

	function App.teleportToTradingPlaza()
		if isInTradingPlaza() then
			setBoothSniperStatus("Already in Trading Plaza.")
			return true
		end
		if not isTradingPlazaUnlocked() then
			setBoothSniperStatus("Trading Plaza is locked on this account.")
			return false
		end
		local now = os.clock()
		if (now - (App.boothSniperLastHopAt or 0)) < 4.0 then return false end
		App.boothSniperLastHopAt = now
		saveSniperHopState(App.State.BoothSniperAutoBuy == true, App.boothSniperPendingDeal)

		local tpSvc = getTradingPlazaService()
		if tpSvc and type(tpSvc.teleportToPlace) == "function" then
			setBoothSniperStatus("Entering Trading Plaza...")
			local ok, res = pcall(tpSvc.teleportToPlace, tpSvc)
			if ok and (res == "success" or res == true) then
				return true
			end
		end

		local plazaId = getTargetPlazaPlaceId()
		setBoothSniperStatus("Teleporting to Trading Plaza...")
		local okT, errT = pcall(function()
			TeleportService:Teleport(plazaId, LocalPlayer)
		end)
		if not okT then
			setBoothSniperStatus("Teleport failed: " .. tostring(errT))
			return false
		end
		return true
	end

	local function getTradeTokenBalance()
		local data = App.getLiveGameData and App.getLiveGameData() or nil
		if type(data) ~= "table" then return 0 end
		local utilMod = getSharedUtil()
		if utilMod and type(utilMod.itemUtils) == "table" and type(utilMod.itemUtils.getItemFromName) == "function" then
			local okI, itemObj = pcall(utilMod.itemUtils.getItemFromName, data, "tradeTokens")
			if okI and itemObj and type(itemObj.getAmount) == "function" then
				local okA, amt = pcall(itemObj.getAmount, itemObj)
				if okA and tonumber(amt) then return math.max(0, math.floor(tonumber(amt))) end
			end
		end
		if type(App.getAltTradeTokensCount) == "function" then
			local ok, amt = pcall(App.getAltTradeTokensCount, data)
			if ok and tonumber(amt) then return math.max(0, math.floor(tonumber(amt))) end
		end
		if type(data.tradeTokens) == "number" and isFiniteNum(data.tradeTokens) then
			return math.max(0, math.floor(data.tradeTokens))
		end
		if type(data.tokens) == "number" and isFiniteNum(data.tokens) then
			return math.max(0, math.floor(data.tokens))
		end
		return 0
	end

	local function parseSniperPrice(raw)
		if type(raw) == "number" then
			return (isFiniteNum(raw) and raw > 0) and raw or 0
		end
		local s = tostring(raw or "")
		s = s:gsub("[Tt][Oo][Kk][Ee][Nn][Ss]?", ""):gsub("[Rr][Aa][Pp]", ""):gsub(",", ""):gsub("^%s+", ""):gsub("%s+$", "")
		local numToken = s:match("([%d%.]+%s*[A-Za-z]*)")
		if not numToken then return 0 end
		local v = parseNumberValue(numToken)
		return (isFiniteNum(v) and v > 0) and v or 0
	end

	function App.getBoothSniperCatalog(categoryFilter)
		if not App.boothSniperCatalog then
			local catalog, seen = {}, {}
			local function pushEntry(itemClass, itemName, label, category)
				local key = tostring(itemClass) .. ":" .. tostring(itemName)
				if key == ":" or seen[key] then return end
				seen[key] = true
				table.insert(catalog, {
					key = key,
					itemClass = tostring(itemClass),
					itemName = tostring(itemName),
					label = tostring(label),
					category = tostring(category),
					search = string.lower(tostring(label) .. " " .. tostring(itemName) .. " " .. tostring(category)),
				})
			end

			pcall(function()
				local shared = ReplicatedStorage:FindFirstChild("Shared")
				local listFolder = shared and shared:FindFirstChild("List")
				if not listFolder then return end

				-- 1. Tradeable Pets
				local petsFolder = listFolder:FindFirstChild("Pets")
				local petsMod = petsFolder and petsFolder:FindFirstChild("Pets")
				if petsMod then
					local okP, petsTbl = pcall(require, petsMod)
					if okP and type(petsTbl) == "table" then
						for k, cfg in pairs(petsTbl) do
							if type(cfg) == "table" and cfg.untradeable ~= true then
								pushEntry("pet", tostring(k), tostring(cfg.name or k), "Pet")
							end
						end
					end
				end

				-- 2. Tradeable Exclusive Eggs, Auras, and Hoverboards (Mounts)
				local itemsFolder = listFolder:FindFirstChild("Items")
				if itemsFolder then
					for _, def in ipairs(SNIPER_CLASS_DEFS) do
						local mod = itemsFolder:FindFirstChild(def.module)
						if mod then
							local okM, tbl = pcall(require, mod)
							if okM and type(tbl) == "table" then
								for k, cfg in pairs(tbl) do
									if type(cfg) == "table" and cfg.untradeable ~= true then
										pushEntry(def.itemClass, tostring(k), tostring(cfg.name or k), def.category)
									end
								end
							end
						end
					end
				end
			end)

			table.sort(catalog, function(a, b)
				if a.category ~= b.category then return a.category < b.category end
				return a.label < b.label
			end)
			App.boothSniperCatalog = catalog
			App.boothSniperCatalogSeen = seen
			local byKey = {}
			for _, e in ipairs(catalog) do byKey[e.key] = e end
			App.boothSniperCatalogByKey = byKey
		end

		local cat = tostring(categoryFilter or "All")
		if cat == "All" or cat == "" then
			return App.boothSniperCatalog
		end
		local out = {}
		for _, entry in ipairs(App.boothSniperCatalog) do
			if entry.category == cat then
				table.insert(out, entry)
			end
		end
		return out
	end

	local VALID_TRADE_CLASSES = { pet = true, exclusiveEgg = true, aura = true, mount = true }

	local function formatPetMutLabel(tier, shiny)
		local t = tonumber(tier) or 1
		local base = (t == 2 and "Golden") or (t == 3 and "Toxic") or (t == 4 and "Galaxy") or (t == 5 and "Rainbow") or "Normal"
		if shiny == true then
			return (base == "Normal") and "Shiny" or (base .. " Shiny")
		end
		return base
	end

	local function getDisplayNameFromCatalog(itemClass, itemName)
		if not App.boothSniperCatalogByKey and App.getBoothSniperCatalog then
			App.getBoothSniperCatalog("All")
		end
		local byKey = App.boothSniperCatalogByKey
		if byKey then
			local e = byKey[tostring(itemClass) .. ":" .. tostring(itemName)]
			if e and e.label then return e.label end
		end
		return tostring(itemName)
	end

	local function ensurePetMutationRules(target)
		if type(target) ~= "table" or tostring(target.itemClass or "") ~= "pet" then return nil end
		local rules = target.mutationRules
		if type(rules) ~= "table" or #rules == 0 then
			local mp = tonumber(target.maxPrice) or 0
			rules = {
				{
					mutation = (type(target.mutation) == "string" and target.mutation ~= "") and target.mutation or "Any",
					maxPrice = mp,
					maxPriceText = tostring(target.maxPriceText or (mp > 0 and formatNum(mp) or "")),
				},
			}
			target.mutationRules = rules
		end
		return rules
	end

	local function syncPetTargetSummary(target)
		if type(target) ~= "table" or tostring(target.itemClass or "") ~= "pet" then return end
		local rules = ensurePetMutationRules(target)
		if rules and rules[1] then
			target.mutation = tostring(rules[1].mutation or "Any")
			target.maxPrice = tonumber(rules[1].maxPrice) or 0
			target.maxPriceText = tostring(rules[1].maxPriceText or "")
		end
	end

	local function isTargetActive(target)
		if type(target) ~= "table" then return false end
		if tostring(target.itemClass or "") == "pet" then
			local rules = ensurePetMutationRules(target)
			for _, r in ipairs(rules or {}) do
				if type(r) == "table" and (tonumber(r.maxPrice) or 0) > 0 then
					return true
				end
			end
			return false
		end
		return (tonumber(target.maxPrice) or 0) > 0
	end

	local function nextUnusedPetMutation(target)
		local used = {}
		for _, r in ipairs(ensurePetMutationRules(target) or {}) do
			used[tostring(r.mutation or "Any")] = true
		end
		for _, mDef in ipairs(PET_MUTATIONS) do
			if mDef.id ~= "Any" and not used[mDef.id] then
				return mDef.id
			end
		end
		if not used["Any"] then return "Any" end
		return "Normal"
	end

	local function buildTargetFilterIndex(targets)
		local idx = {}
		local parts = {}
		for _, tgt in pairs(targets or {}) do
			if isTargetActive(tgt) then
				local cls = tostring(tgt.itemClass or "")
				local nm = normalizeSniperText(tgt.itemName)
				if cls ~= "" and nm ~= "" then
					local k = cls .. ":" .. nm
					if not idx[k] then
						idx[k] = true
						table.insert(parts, k)
					end
				end
			end
		end
		table.sort(parts)
		return idx, table.concat(parts, "|")
	end

	local function parseOfferEntry(rawOffer, meta, filterIndex)
		if type(rawOffer) ~= "table" then return nil end
		local price = tonumber(rawOffer.tokens or rawOffer.price or rawOffer.cost)
		if not price or price <= 0 then return nil end
		local amount = math.max(1, math.floor(tonumber(rawOffer.amount) or 1))
		local rawItem = type(rawOffer.item) == "table" and rawOffer.item or nil
		if not rawItem then return nil end

		-- Fast pre-filter on raw fields to skip costly createItemFromData allocations for non-target offers
		if filterIndex then
			local rawCls = rawItem.cl or rawItem.class
			local rawNm = rawItem.nm or rawItem.name
			if rawCls ~= nil and rawNm ~= nil then
				local rKey = tostring(rawCls) .. ":" .. normalizeSniperText(rawNm)
				if not filterIndex[rKey] then return nil end
			end
		end

		local itemClass, itemName, tier, shiny = nil, nil, 1, false
		local utilMod = getSharedUtil()
		if utilMod and type(utilMod.itemUtils) == "table" and type(utilMod.itemUtils.createItemFromData) == "function" then
			local okObj, itemObj = pcall(utilMod.itemUtils.createItemFromData, rawItem)
			if okObj and itemObj then
				pcall(function() itemClass = itemObj:getClass() end)
				pcall(function() itemName = itemObj:getName() end)
				if itemClass == "pet" then
					pcall(function() if type(itemObj.getTier) == "function" then tier = tonumber(itemObj:getTier()) or 1 end end)
					pcall(function() if type(itemObj.isShiny) == "function" then shiny = (itemObj:isShiny() == true) end end)
				end
			end
		end

		itemClass = tostring(itemClass or rawItem.cl or rawItem.class or "")
		itemName = tostring(itemName or rawItem.nm or rawItem.name or "")
		if not VALID_TRADE_CLASSES[itemClass] or itemName == "" then return nil end

		if itemClass == "pet" then
			if tier == 1 and tonumber(rawItem.ti or rawItem.tier) then
				tier = tonumber(rawItem.ti or rawItem.tier) or 1
			end
			if not shiny and (rawItem.sh == true or rawItem.shiny == true) then
				shiny = true
			end
		end

		local ownerId = tonumber(meta and meta.ownerUserId or rawOffer.ownerUserId or rawOffer.userId or rawOffer.sellerId)
		local ownerName = tostring((meta and meta.ownerUsername) or rawOffer.ownerUsername or rawOffer.sellerName or (ownerId and ("User " .. tostring(ownerId))) or "Seller")
		if LocalPlayer and ownerId and ownerId == LocalPlayer.UserId then return nil end

		local dispName = getDisplayNameFromCatalog(itemClass, itemName)
		local globalKey = meta and meta.globalKey or nil
		local boothId = meta and meta.boothId or nil
		local offerId = meta and meta.offerId or nil
		local uid = globalKey and ("G:" .. tostring(globalKey)) or ("L:" .. tostring(boothId or "") .. ":" .. tostring(offerId or "") .. ":" .. tostring(price))

		return {
			itemClass = itemClass,
			itemName = itemName,
			displayName = dispName,
			price = price,
			amount = amount,
			tier = tier,
			shiny = shiny,
			ownerId = ownerId,
			ownerName = ownerName,
			globalKey = globalKey,
			boothId = boothId,
			offerId = offerId,
			isLocal = (meta and meta.isLocal == true) or false,
			uid = uid,
			rawItem = rawItem,
		}
	end

	local function petMutationMatches(listing, targetMut)
		local mutDef = getMutationDef(targetMut)
		if not mutDef or mutDef.id == "Any" then return true end
		local lTier = tonumber(listing.tier) or 1
		local lShiny = (listing.shiny == true)
		if mutDef.tier ~= nil and lTier ~= mutDef.tier then return false end
		if mutDef.shiny ~= nil and lShiny ~= mutDef.shiny then return false end
		return true
	end

	local function pickPetRuleForListing(listing, target)
		local rules = ensurePetMutationRules(target)
		if not rules then return nil end
		local bestExact, bestAny = nil, nil
		for _, r in ipairs(rules) do
			if type(r) == "table" then
				local mp = tonumber(r.maxPrice) or 0
				if mp > 0 then
					local mDef = getMutationDef(r.mutation)
					if mDef.id == "Any" then
						if not bestAny or mp > (tonumber(bestAny.maxPrice) or 0) then
							bestAny = r
						end
					elseif petMutationMatches(listing, mDef.id) then
						if not bestExact or mp > (tonumber(bestExact.maxPrice) or 0) then
							bestExact = r
						end
					end
				end
			end
		end
		-- Specific mutation price always overrides "Any"
		return bestExact or bestAny
	end

	local function matchListingToTarget(listing, targets)
		local normItem = normalizeSniperText(listing.itemName)
		local normCls = tostring(listing.itemClass or "")
		local bestTarget, bestRule, bestMaxP = nil, nil, -1
		for _, tgt in pairs(targets) do
			if type(tgt) == "table" then
				local tName = normalizeSniperText(tgt.itemName)
				local tCls = tostring(tgt.itemClass or "")
				if normCls == tCls and normItem == tName then
					if tCls == "pet" then
						local rule = pickPetRuleForListing(listing, tgt)
						if rule then
							local maxP = tonumber(rule.maxPrice) or 0
							if maxP > 0 and listing.price > 0 and listing.price <= maxP and maxP > bestMaxP then
								bestTarget, bestRule, bestMaxP = tgt, rule, maxP
							end
						end
					else
						local maxP = tonumber(tgt.maxPrice) or 0
						if maxP > 0 and listing.price > 0 and listing.price <= maxP and maxP > bestMaxP then
							bestTarget, bestRule, bestMaxP = tgt, nil, maxP
						end
					end
				end
			end
		end
		return bestTarget, bestRule
	end

	local function teleportToLocalBooth(boothId)
		if not boothId then return false end
		local ctrl = getTradingPlazaController()
		if ctrl and type(ctrl.teleportToBooth) == "function" then
			local ok = pcall(ctrl.teleportToBooth, ctrl, boothId, false)
			if ok then return true end
		end
		local boothModel = nil
		pcall(function()
			local cs = game:GetService("CollectionService")
			for _, inst in ipairs(cs:GetTagged("Booth")) do
				if inst.Name == tostring(boothId) then
					boothModel = inst
					break
				end
			end
		end)
		if boothModel then
			local prim = boothModel:FindFirstChild("Primary") or boothModel.PrimaryPart or boothModel:FindFirstChildWhichIsA("BasePart", true)
			if prim and typeof(prim.CFrame) == "CFrame" then
				local cf = (prim.CFrame + prim.CFrame.RightVector * 5) * CFrame.Angles(0, math.rad(90), 0)
				tpChar(cf)
				return true
			end
		end
		return false
	end

	local function clearOfferCooldowns(boothId, offerId)
		local prefix = "L:" .. tostring(boothId) .. ":" .. tostring(offerId) .. ":"
		for k in pairs(App.boothSniperCooldowns or {}) do
			if type(k) == "string" and string.sub(k, 1, #prefix) == prefix then
				App.boothSniperCooldowns[k] = nil
			end
		end
	end

	local function mergeOfferFields(prevRaw, nextRaw)
		local merged = {}
		if type(prevRaw) == "table" then
			for k, v in pairs(prevRaw) do merged[k] = v end
		end
		if type(nextRaw) == "table" then
			for k, v in pairs(nextRaw) do merged[k] = v end
		end
		return merged
	end

	local function rebuildLiveLocalList()
		local out = {}
		for _, offersMap in pairs(App.boothSniperLiveLocalOffers or {}) do
			if type(offersMap) == "table" then
				for _, parsed in pairs(offersMap) do
					if type(parsed) == "table" then
						table.insert(out, parsed)
					end
				end
			end
		end
		App.boothSniperLocalBooths = out
		return out
	end

	local function triggerImmediateSniperScan()
		if not App.State.Running or not App.isPremium() or not App.State.BoothSniperAutoBuy then return end
		App.Ticks.BoothSniper = 0
		if App.boothSniperBusy then
			App.boothSniperPendingRescan = true
		elseif App.executeBoothSniperTick then
			task.spawn(App.executeBoothSniperTick)
		end
	end

	local function ingestLiveOffer(boothId, offerId, rawOffer, ownerUserId, ownerUsername, isUpdate, skipScan)
		if boothId == nil or offerId == nil or type(rawOffer) ~= "table" then return nil end
		local bKey = tostring(boothId)
		local oKey = tostring(offerId)
		if type(App.boothSniperBoothOwners) ~= "table" then App.boothSniperBoothOwners = {} end
		if type(App.boothSniperRawLocalOffers) ~= "table" then App.boothSniperRawLocalOffers = {} end
		if type(App.boothSniperLiveLocalOffers) ~= "table" then App.boothSniperLiveLocalOffers = {} end

		local ownerInfo = App.boothSniperBoothOwners[bKey]
		local oid = tonumber(ownerUserId) or (ownerInfo and ownerInfo.ownerUserId) or nil
		local onm = ownerUsername or (ownerInfo and ownerInfo.ownerUsername) or nil
		if oid or onm then
			App.boothSniperBoothOwners[bKey] = {
				ownerUserId = oid,
				ownerUsername = onm or (ownerInfo and ownerInfo.ownerUsername),
			}
		end

		App.boothSniperRawLocalOffers[bKey] = App.boothSniperRawLocalOffers[bKey] or {}
		App.boothSniperLiveLocalOffers[bKey] = App.boothSniperLiveLocalOffers[bKey] or {}
		local combined = isUpdate and mergeOfferFields(App.boothSniperRawLocalOffers[bKey][oKey], rawOffer) or rawOffer
		App.boothSniperRawLocalOffers[bKey][oKey] = combined

		local parsed = parseOfferEntry(combined, {
			boothId = bKey,
			offerId = oKey,
			ownerUserId = oid,
			ownerUsername = onm,
			isLocal = true,
		})
		if parsed then
			App.boothSniperLiveLocalOffers[bKey][oKey] = parsed
			clearOfferCooldowns(bKey, oKey)
			rebuildLiveLocalList()
			if not skipScan and App.State.BoothSniperAutoBuy and matchListingToTarget(parsed, App.State.BoothSniperTargets or {}) then
				triggerImmediateSniperScan()
			end
		end
		return parsed
	end

	local function hookBoothSniperSignals(tpSvc)
		if type(tpSvc) ~= "table" then return end
		if App.boothSniperSignalsHookedFor == tpSvc then return end
		App.boothSniperSignalsHookedFor = tpSvc

		local function safeConnect(sigName, cb)
			pcall(function()
				local sig = tpSvc[sigName]
				if sig and type(sig.Connect) == "function" then
					local conn = sig:Connect(cb)
					if conn then
						trackConn(conn)
					end
				end
			end)
		end

		safeConnect("boothClaimed", function(boothId, boothData)
			pcall(function()
				if boothId == nil or type(boothData) ~= "table" then return end
				local bKey = tostring(boothId)
				App.boothSniperBoothOwners[bKey] = {
					ownerUserId = tonumber(boothData.ownerUserId),
					ownerUsername = boothData.ownerUsername,
				}
				local matchedAny = false
				if type(boothData.offers) == "table" then
					for offerId, rawOffer in pairs(boothData.offers) do
						local parsed = ingestLiveOffer(bKey, offerId, rawOffer, boothData.ownerUserId, boothData.ownerUsername, false, true)
						if parsed and App.State.BoothSniperAutoBuy and matchListingToTarget(parsed, App.State.BoothSniperTargets or {}) then
							matchedAny = true
						end
					end
				end
				if matchedAny then
					triggerImmediateSniperScan()
				end
			end)
		end)

		safeConnect("boothRemoved", function(boothId)
			pcall(function()
				if boothId == nil then return end
				local bKey = tostring(boothId)
				App.boothSniperBoothOwners[bKey] = nil
				App.boothSniperRawLocalOffers[bKey] = nil
				App.boothSniperLiveLocalOffers[bKey] = nil
				rebuildLiveLocalList()
			end)
		end)

		safeConnect("offerCreated", function(plr, boothId, offerId, offerData)
			pcall(function()
				if boothId == nil or offerId == nil then return end
				local oid, onm = nil, nil
				if typeof(plr) == "Instance" and plr:IsA("Player") then
					oid = plr.UserId
					onm = plr.Name
				end
				ingestLiveOffer(boothId, offerId, offerData, oid, onm, false, false)
			end)
		end)

		safeConnect("offerUpdated", function(boothId, offerId, offerData)
			pcall(function()
				if boothId == nil or offerId == nil then return end
				ingestLiveOffer(boothId, offerId, offerData, nil, nil, true, false)
			end)
		end)

		safeConnect("offerRemoved", function(boothId, offerId)
			pcall(function()
				if boothId == nil or offerId == nil then return end
				local bKey = tostring(boothId)
				local oKey = tostring(offerId)
				if App.boothSniperRawLocalOffers[bKey] then App.boothSniperRawLocalOffers[bKey][oKey] = nil end
				if App.boothSniperLiveLocalOffers[bKey] then App.boothSniperLiveLocalOffers[bKey][oKey] = nil end
				clearOfferCooldowns(bKey, oKey)
				rebuildLiveLocalList()
			end)
		end)
	end

	local function parseGlobalSnapshot(raw, filterIndex)
		local out = {}
		local rawCnt = 0
		for globalKey, rawOffer in pairs(raw) do
			rawCnt += 1
			local parsed = parseOfferEntry(rawOffer, { globalKey = globalKey, isLocal = false }, filterIndex)
			if parsed then table.insert(out, parsed) end
		end
		return out, rawCnt
	end

	local function fetchGlobalOffersThrottled(tpSvc, filterIndex, filterSig)
		local now = os.clock()
		local sig = tostring(filterSig or "")

		-- Re-parse cached raw snapshot immediately in-memory if target list changed
		if sig ~= App.boothSniperLastFilterSig and type(App.boothSniperLastGlobalRaw) == "table" then
			local out, rawCnt = parseGlobalSnapshot(App.boothSniperLastGlobalRaw, filterIndex)
			App.boothSniperGlobalOffers = out
			App.boothSniperLastGlobalRawCount = rawCnt
			App.boothSniperLastFilterSig = sig
		end

		if App.boothSniperGlobalFetching then
			return App.boothSniperLastGlobalOk == true, App.boothSniperGlobalOffers or {}
		end
		if now < (App.boothSniperGlobalBackoffUntil or 0) then
			return App.boothSniperLastGlobalOk == true, App.boothSniperGlobalOffers or {}
		end
		local minInterval = math.clamp(tonumber(App.boothSniperGlobalInterval) or 0.1, 0.1, 5.0)
		if (App.boothSniperLastGlobalQueryAt or 0) > 0 and (now - App.boothSniperLastGlobalQueryAt) < minInterval then
			return App.boothSniperLastGlobalOk == true, App.boothSniperGlobalOffers or {}
		end
		App.boothSniperLastGlobalQueryAt = now

		if not tpSvc or type(tpSvc.getGlobalBooth) ~= "function" then
			App.boothSniperGlobalRetrying = true
			App.boothSniperLastGlobalError = "missing getGlobalBooth"
			local nextInt = math.min(5.0, minInterval + 0.8)
			App.boothSniperGlobalInterval = nextInt
			App.boothSniperGlobalBackoffUntil = now + nextInt
			return App.boothSniperLastGlobalOk == true, App.boothSniperGlobalOffers or {}
		end

		local function applyGlobalResult(ok, raw, reqSig, reqIdx)
			local doneAt = os.clock()
			if not ok then
				App.boothSniperGlobalRetrying = true
				App.boothSniperLastGlobalError = tostring(raw):sub(1, 48)
				local nextInt = math.min(5.0, (tonumber(App.boothSniperGlobalInterval) or 0.1) + 0.8)
				App.boothSniperGlobalInterval = nextInt
				App.boothSniperGlobalBackoffUntil = doneAt + nextInt
				return false
			end
			if type(raw) ~= "table" then
				App.boothSniperGlobalRetrying = true
				App.boothSniperLastGlobalError = "got " .. type(raw)
				local nextInt = math.min(5.0, (tonumber(App.boothSniperGlobalInterval) or 0.1) + 0.8)
				App.boothSniperGlobalInterval = nextInt
				App.boothSniperGlobalBackoffUntil = doneAt + nextInt
				return false
			end
			local activeIdx = reqIdx
			local activeSig = reqSig
			if App.State and App.State.BoothSniperTargets then
				activeIdx, activeSig = buildTargetFilterIndex(App.State.BoothSniperTargets)
			end
			local out, rawCnt = parseGlobalSnapshot(raw, activeIdx)
			App.boothSniperLastGlobalRaw = raw
			App.boothSniperLastFilterSig = tostring(activeSig or "")
			App.boothSniperLastGlobalRawCount = rawCnt
			App.boothSniperLastGlobalError = nil
			App.boothSniperGlobalOffers = out
			App.boothSniperLastGlobalOk = true
			App.boothSniperGlobalRetrying = false
			App.boothSniperGlobalBackoffUntil = 0
			App.boothSniperGlobalInterval = 0.1
			return true
		end

		-- First call runs synchronously so main-server checks know immediately whether global API is available
		if not App.boothSniperLastGlobalOk and not App.boothSniperGlobalRetrying then
			local ok, raw = pcall(tpSvc.getGlobalBooth, tpSvc)
			local good = applyGlobalResult(ok, raw, sig, filterIndex)
			return good or (App.boothSniperLastGlobalOk == true), App.boothSniperGlobalOffers or {}
		end

		-- Subsequent polls run non-blocking so local live snipes never wait on global RemoteFunction latency
		App.boothSniperGlobalFetching = true
		task.spawn(function()
			local ok, raw = pcall(tpSvc.getGlobalBooth, tpSvc)
			local good = applyGlobalResult(ok, raw, sig, filterIndex)
			App.boothSniperGlobalFetching = false
			if good and App.State.Running and App.isPremium() and App.State.BoothSniperAutoBuy and App.executeBoothSniperTick then
				App.Ticks.BoothSniper = 0
				if not App.boothSniperBusy then
					task.spawn(App.executeBoothSniperTick)
				else
					App.boothSniperPendingRescan = true
				end
			end
		end)
		return App.boothSniperLastGlobalOk == true, App.boothSniperGlobalOffers or {}
	end

	local function fetchLocalBoothOffersThrottled(tpSvc)
		local now = os.clock()
		if (App.boothSniperLastLocalQueryAt or 0) > 0 and (now - App.boothSniperLastLocalQueryAt) < 1.5 then
			return App.boothSniperLocalBooths or {}
		end
		App.boothSniperLastLocalQueryAt = now
		if not isInTradingPlaza() or not tpSvc or type(tpSvc.getAllBooths) ~= "function" then
			return rebuildLiveLocalList()
		end
		local ok, allBooths = pcall(tpSvc.getAllBooths, tpSvc)
		if not ok or type(allBooths) ~= "table" then
			return rebuildLiveLocalList()
		end
		local nextOwners, nextRaw, nextLive = {}, {}, {}
		for boothId, bData in pairs(allBooths) do
			if type(bData) == "table" then
				local bKey = tostring(boothId)
				nextOwners[bKey] = {
					ownerUserId = tonumber(bData.ownerUserId),
					ownerUsername = bData.ownerUsername,
				}
				if type(bData.offers) == "table" and not (LocalPlayer and tonumber(bData.ownerUserId) == LocalPlayer.UserId) then
					nextRaw[bKey] = {}
					nextLive[bKey] = {}
					for offerId, rawOffer in pairs(bData.offers) do
						local oKey = tostring(offerId)
						nextRaw[bKey][oKey] = rawOffer
						local parsed = parseOfferEntry(rawOffer, {
							boothId = bKey,
							offerId = oKey,
							ownerUserId = bData.ownerUserId,
							ownerUsername = bData.ownerUsername,
							isLocal = true,
						})
						if parsed then nextLive[bKey][oKey] = parsed end
					end
				end
			end
		end
		App.boothSniperBoothOwners = nextOwners
		App.boothSniperRawLocalOffers = nextRaw
		App.boothSniperLiveLocalOffers = nextLive
		return rebuildLiveLocalList()
	end

	local function buyFromLocalBooth(tpSvc, boothId, preferredOfferId, target, tokenBal, fastListing)
		if not tpSvc or type(tpSvc.purchaseOffer) ~= "function" then
			return false, "service_missing", nil
		end

		local liveBal = (tokenBal and tokenBal > 0) and tokenBal or getTradeTokenBalance()

		-- Fast path: when offer details are already known from live signal/cache, fire purchaseOffer immediately (1 round-trip)
		if preferredOfferId and type(fastListing) == "table" and tonumber(fastListing.price) and fastListing.price > 0 then
			if liveBal > 0 and fastListing.price > liveBal then
				return false, "notEnoughTokens", fastListing
			end
			if LocalPlayer and tonumber(fastListing.ownerId) == LocalPlayer.UserId then
				return false, "self_booth", fastListing
			end
			local fastQty = 1
			local fastAmt = math.max(1, math.floor(tonumber(fastListing.amount) or 1))
			if fastAmt > 1 and liveBal > 0 then
				fastQty = math.clamp(math.floor(liveBal / fastListing.price), 1, fastAmt)
			end
			task.spawn(teleportToLocalBooth, boothId)
			local okFast, fastRes, fastExtra = pcall(tpSvc.purchaseOffer, tpSvc, preferredOfferId, boothId, fastQty)
			if okFast and fastRes == "success" then
				return true, "success", {
					listing = fastListing,
					qty = fastQty,
					ownerName = tostring(fastListing.ownerName or "Seller"),
				}
			end
			if okFast and (fastRes == "notEnoughTokens" or fastRes == "isTrading" or fastRes == "self_booth") then
				return false, tostring(fastRes), { extra = fastExtra, listing = fastListing, ownerName = tostring(fastListing.ownerName or "Seller") }
			end
		end

		if type(tpSvc.getBoothData) ~= "function" then
			return false, "service_missing", nil
		end

		teleportToLocalBooth(boothId)
		task.wait(0.08)
		if not App.State.Running or not App.State.BoothSniperAutoBuy then
			return false, "stopped", nil
		end

		local okD, status, boothData = pcall(tpSvc.getBoothData, tpSvc, boothId)
		if not okD or status ~= "success" or type(boothData) ~= "table" or type(boothData.offers) ~= "table" then
			return false, tostring(status or "no_booth_data"), nil
		end
		if LocalPlayer and tonumber(boothData.ownerUserId) == LocalPlayer.UserId then
			return false, "self_booth", boothData
		end

		local chosenOfferId, chosenParsed = nil, nil
		if preferredOfferId and boothData.offers[preferredOfferId] then
			local p = parseOfferEntry(boothData.offers[preferredOfferId], {
				boothId = boothId,
				offerId = preferredOfferId,
				ownerUserId = boothData.ownerUserId,
				ownerUsername = boothData.ownerUsername,
				isLocal = true,
			})
			if p and matchListingToTarget(p, { _t = target }) then
				chosenOfferId, chosenParsed = preferredOfferId, p
			end
		end

		if not chosenOfferId then
			local candidates = {}
			for oid, rawOffer in pairs(boothData.offers) do
				local p = parseOfferEntry(rawOffer, {
					boothId = boothId,
					offerId = tostring(oid),
					ownerUserId = boothData.ownerUserId,
					ownerUsername = boothData.ownerUsername,
					isLocal = true,
				})
				if p and matchListingToTarget(p, { _t = target }) then
					table.insert(candidates, p)
				end
			end
			table.sort(candidates, function(a, b) return a.price < b.price end)
			if #candidates > 0 then
				chosenOfferId = candidates[1].offerId
				chosenParsed = candidates[1]
			end
		end

		if not chosenOfferId or not chosenParsed then
			return false, "gone", boothData
		end

		liveBal = (tokenBal and tokenBal > 0) and tokenBal or getTradeTokenBalance()
		if liveBal > 0 and chosenParsed.price > liveBal then
			return false, "notEnoughTokens", chosenParsed
		end

		local qty = 1
		if chosenParsed.amount > 1 and liveBal > 0 then
			qty = math.clamp(math.floor(liveBal / chosenParsed.price), 1, chosenParsed.amount)
		end

		local okB, buyRes, buyExtra = pcall(tpSvc.purchaseOffer, tpSvc, chosenOfferId, boothId, qty)
		if okB and buyRes == "success" then
			return true, "success", {
				listing = chosenParsed,
				qty = qty,
				ownerName = tostring(boothData.ownerUsername or chosenParsed.ownerName),
			}
		end
		return false, tostring(buyRes or "error"), { extra = buyExtra, listing = chosenParsed, ownerName = tostring(boothData.ownerUsername or chosenParsed.ownerName) }
	end

	function App.scanBoothListings()
		local tpSvc = getTradingPlazaService()
		local filterIdx, filterSig = buildTargetFilterIndex(App.State.BoothSniperTargets or {})
		local localRows = fetchLocalBoothOffersThrottled(tpSvc)
		local _, globalRows = fetchGlobalOffersThrottled(tpSvc, filterIdx, filterSig)
		local merged = {}
		for _, r in ipairs(localRows) do table.insert(merged, r) end
		for _, r in ipairs(globalRows) do table.insert(merged, r) end
		return localRows, merged
	end

	function App.executeBoothSniperTick()
		if not App.State.Running or not App.isPremium() or not App.State.BoothSniperAutoBuy then return end
		if App.boothSniperBusy then return end

		local targets = App.State.BoothSniperTargets or {}
		local activeCount = 0
		for _, t in pairs(targets) do
			if isTargetActive(t) then
				activeCount += 1
			end
		end
		if activeCount == 0 then
			setBoothSniperStatus("Add items and set Max Price > 0 to start.")
			setBoothSniperDealText("Waiting for targets...")
			return
		end

		App.boothSniperBusy = true
		local okTick, errTick = pcall(function()
			local tpSvc = getTradingPlazaService()
			if not tpSvc then
				setBoothSniperStatus("Waiting for TradingPlazaService...")
				return
			end

			local now = os.clock()
			local inPlaza = isInTradingPlaza()
			local tokenBal = getTradeTokenBalance()
			local filterIdx, filterSig = buildTargetFilterIndex(targets)

			-- Local-first instant path: buy matching cached/live-signal offers BEFORE waiting on global poll
			if inPlaza and type(App.boothSniperLocalBooths) == "table" and #App.boothSniperLocalBooths > 0 then
				local fastLocalMatches = {}
				for _, l in ipairs(App.boothSniperLocalBooths) do
					if now >= (App.boothSniperCooldowns[l.uid] or 0) then
						local tgt = matchListingToTarget(l, targets)
						if tgt and (tokenBal <= 0 or l.price <= tokenBal) then
							table.insert(fastLocalMatches, { listing = l, target = tgt })
						end
					end
				end
				if #fastLocalMatches > 0 then
					table.sort(fastLocalMatches, function(a, b) return a.listing.price < b.listing.price end)
					local best = fastLocalMatches[1].listing
					local bestTgt = fastLocalMatches[1].target
					local mutTag = (bestTgt.itemClass == "pet") and (" [" .. formatPetMutLabel(best.tier, best.shiny) .. "]") or ""
					setBoothSniperDealText(best.displayName .. mutTag .. " — " .. formatNum(best.price) .. " tok @ " .. best.ownerName)
					setBoothSniperStatus("Instant buy -> " .. best.ownerName .. " | " .. best.displayName .. mutTag .. " (" .. formatNum(best.price) .. " tok)...")
					local okBuy, resCode, info = buyFromLocalBooth(tpSvc, best.boothId, best.offerId, bestTgt, tokenBal, best)
					if okBuy and info then
						local qty = tonumber(info.qty) or 1
						App.boothSniperBoughtCount = (App.boothSniperBoughtCount or 0) + qty
						App.boothSniperPendingDeal = nil
						App.boothSniperCooldowns[best.uid] = os.clock() + 1.5
						App.boothSniperLastGlobalQueryAt = 0
						App.boothSniperLastLocalQueryAt = 0
						saveSniperHopState(true, nil)
						if App.sendBoothWebhook then
							pcall(App.sendBoothWebhook, "bought", info.listing or best, qty, info.ownerName, best.boothId, best.offerId)
						end
						setBoothSniperStatus("Bought x" .. tostring(qty) .. " " .. best.displayName .. mutTag .. " for " .. formatNum(best.price * qty) .. " tok @ " .. tostring(info.ownerName))
					else
						local cd = (resCode == "self_booth") and 60 or (resCode == "notEnoughTokens" and 10 or (resCode == "isTrading" and 4 or 5))
						App.boothSniperCooldowns[best.uid] = os.clock() + cd
						if resCode == "notEnoughTokens" then
							setBoothSniperStatus("Not enough tokens for " .. best.displayName .. mutTag .. " (" .. formatNum(best.price) .. " tok)")
						elseif resCode == "isTrading" then
							setBoothSniperStatus("Seller trading " .. best.displayName .. mutTag .. " — retrying later")
						elseif resCode == "self_booth" then
							setBoothSniperStatus("Skipped your own booth listing.")
						else
							setBoothSniperStatus("Buy status: " .. tostring(resCode) .. " (" .. best.displayName .. ")")
						end
					end
					pcall(hookBoothSniperSignals, tpSvc)
					return
				end
			end

			local okGlobal, globalRows = fetchGlobalOffersThrottled(tpSvc, filterIdx, filterSig)
			local localRows = inPlaza and fetchLocalBoothOffersThrottled(tpSvc) or {}
			pcall(hookBoothSniperSignals, tpSvc)

			-- If on normal server and global API isn't exposed (or returns empty twice), enter Trading Plaza ONCE so global search works with zero blind hopping
			if not inPlaza then
				if not okGlobal then
					setBoothSniperDealText("Global search requires Trading Plaza")
					App.teleportToTradingPlaza()
					return
				end
				if #globalRows == 0 then
					App.boothSniperEmptyMainCount = (App.boothSniperEmptyMainCount or 0) + 1
					if App.boothSniperEmptyMainCount >= 2 then
						App.boothSniperEmptyMainCount = 0
						setBoothSniperDealText("Entering Trading Plaza for global booth feed...")
						App.teleportToTradingPlaza()
					else
						setBoothSniperStatus("Checking global Trading Plaza listings...")
					end
					return
				end
				App.boothSniperEmptyMainCount = 0
			end

			-- Merge local server offers (instant buy, no teleport) + global cross-server offers
			local matches = {}
			local unaffordableBest = nil
			local closestOverMax = nil
			local function considerList(list)
				for _, l in ipairs(list) do
					local cdUntil = App.boothSniperCooldowns[l.uid] or 0
					if now >= cdUntil then
						local tgt, tgtRule = matchListingToTarget(l, targets)
						if tgt then
							if tokenBal <= 0 or l.price <= tokenBal then
								table.insert(matches, { listing = l, target = tgt, rule = tgtRule })
							elseif not unaffordableBest or l.price < unaffordableBest.listing.price then
								unaffordableBest = { listing = l, target = tgt, rule = tgtRule }
							end
						else
							-- Track lowest matching item/mutation priced above maxPrice for clear feedback
							local normItem = normalizeSniperText(l.itemName)
							local normCls = tostring(l.itemClass or "")
							for _, tCand in pairs(targets) do
								if isTargetActive(tCand) and normCls == tostring(tCand.itemClass or "") and normItem == normalizeSniperText(tCand.itemName) then
									local candMax = nil
									if normCls == "pet" then
										local pRule = pickPetRuleForListing(l, tCand)
										if pRule then candMax = tonumber(pRule.maxPrice) end
									else
										candMax = tonumber(tCand.maxPrice)
									end
									if candMax and candMax > 0 then
										if not closestOverMax or l.price < closestOverMax.listing.price then
											closestOverMax = { listing = l, target = tCand, maxPrice = candMax }
										end
									end
								end
							end
						end
					end
				end
			end
			considerList(localRows)
			considerList(globalRows)

			table.sort(matches, function(a, b)
				if a.listing.price ~= b.listing.price then
					return a.listing.price < b.listing.price
				end
				if a.listing.isLocal ~= b.listing.isLocal then
					return a.listing.isLocal == true
				end
				return false
			end)

			if #matches == 0 then
				if unaffordableBest then
					local ul = unaffordableBest.listing
					local mutTag = (unaffordableBest.target.itemClass == "pet") and (" [" .. formatPetMutLabel(ul.tier, ul.shiny) .. "]") or ""
					setBoothSniperDealText(ul.displayName .. mutTag .. " — " .. formatNum(ul.price) .. " tok (need more tokens)")
				elseif closestOverMax then
					local cl = closestOverMax.listing
					local ct = closestOverMax.target
					local cMax = tonumber(closestOverMax.maxPrice or ct.maxPrice) or 0
					local mutTag = (ct.itemClass == "pet") and (" [" .. formatPetMutLabel(cl.tier, cl.shiny) .. "]") or ""
					setBoothSniperDealText(cl.displayName .. mutTag .. " — " .. formatNum(cl.price) .. " tok (max " .. formatNum(cMax) .. ")")
				else
					setBoothSniperDealText("No deals under max price right now")
				end
				local rawCnt = tonumber(App.boothSniperLastGlobalRawCount) or 0
				local gCountTxt = (rawCnt > 0 and rawCnt ~= #globalRows) and (tostring(#globalRows) .. "/" .. tostring(rawCnt)) or tostring(#globalRows)
				local gTag = App.boothSniperGlobalRetrying and (" (retry" .. (App.boothSniperLastGlobalError and (": " .. tostring(App.boothSniperLastGlobalError)) or "") .. ")") or ""
				local scopeTxt = inPlaza and ("Global: " .. gCountTxt .. gTag .. " | Local: " .. tostring(#localRows)) or ("Global: " .. gCountTxt .. gTag .. " (main server)")
				setBoothSniperStatus("Scanning — " .. scopeTxt .. " | Tokens: " .. formatNum(tokenBal) .. " | Bought: " .. tostring(App.boothSniperBoughtCount))
				return
			end

			local best = matches[1].listing
			local bestTgt = matches[1].target
			local mutTag = (bestTgt.itemClass == "pet") and (" [" .. formatPetMutLabel(best.tier, best.shiny) .. "]") or ""
			setBoothSniperDealText(best.displayName .. mutTag .. " — " .. formatNum(best.price) .. " tok" .. (best.isLocal and (" @ " .. best.ownerName) or " (global)"))

			-- Case 1: Already a local booth offer on this server
			if best.isLocal and best.boothId then
				setBoothSniperStatus("TP -> " .. best.ownerName .. " | Buying " .. best.displayName .. mutTag .. " (" .. formatNum(best.price) .. " tok)...")
				local okBuy, resCode, info = buyFromLocalBooth(tpSvc, best.boothId, best.offerId, bestTgt, tokenBal, best)
				if okBuy and info then
					local qty = tonumber(info.qty) or 1
					App.boothSniperBoughtCount = (App.boothSniperBoughtCount or 0) + qty
					App.boothSniperPendingDeal = nil
					App.boothSniperCooldowns[best.uid] = os.clock() + 1.5
					App.boothSniperLastGlobalQueryAt = 0
					App.boothSniperLastLocalQueryAt = 0
					saveSniperHopState(true, nil)
					if App.sendBoothWebhook then
						pcall(App.sendBoothWebhook, "bought", info.listing or best, qty, info.ownerName, best.boothId, best.offerId)
					end
					setBoothSniperStatus("Bought x" .. tostring(qty) .. " " .. best.displayName .. mutTag .. " for " .. formatNum(best.price * qty) .. " tok @ " .. tostring(info.ownerName))
				else
					local cd = (resCode == "self_booth") and 60 or (resCode == "notEnoughTokens" and 10 or (resCode == "isTrading" and 4 or 5))
					App.boothSniperCooldowns[best.uid] = os.clock() + cd
					if resCode == "notEnoughTokens" then
						setBoothSniperStatus("Not enough tokens for " .. best.displayName .. mutTag .. " (" .. formatNum(best.price) .. " tok)")
					elseif resCode == "isTrading" then
						setBoothSniperStatus("Seller trading " .. best.displayName .. mutTag .. " — retrying later")
					elseif resCode == "self_booth" then
						setBoothSniperStatus("Skipped your own booth listing.")
					else
						setBoothSniperStatus("Buy status: " .. tostring(resCode) .. " (" .. best.displayName .. ")")
					end
				end
				return
			end

			-- Case 2: Global offer — check if it's on our current server via exact game API
			if best.globalKey ~= nil and type(tpSvc.isGlobalBoothOfferSameServer) == "function" then
				local okSame, sameServer, boothId = pcall(tpSvc.isGlobalBoothOfferSameServer, tpSvc, best.globalKey)
				if okSame and sameServer == true and boothId then
					setBoothSniperStatus("Found on current plaza! TP -> booth " .. tostring(boothId) .. "...")
					local okBuy, resCode, info = buyFromLocalBooth(tpSvc, tostring(boothId), nil, bestTgt, tokenBal)
					if okBuy and info then
						local qty = tonumber(info.qty) or 1
						App.boothSniperBoughtCount = (App.boothSniperBoughtCount or 0) + qty
						App.boothSniperPendingDeal = nil
						App.boothSniperCooldowns[best.uid] = os.clock() + 1.5
						App.boothSniperLastGlobalQueryAt = 0
						App.boothSniperLastLocalQueryAt = 0
						saveSniperHopState(true, nil)
						if App.sendBoothWebhook then
							pcall(App.sendBoothWebhook, "bought", info.listing or best, qty, info.ownerName, tostring(boothId), info.listing and info.listing.offerId or nil)
						end
						setBoothSniperStatus("Bought x" .. tostring(qty) .. " " .. best.displayName .. mutTag .. " for " .. formatNum(best.price * qty) .. " tok @ " .. tostring(info.ownerName))
					else
						local cd = (resCode == "self_booth") and 60 or (resCode == "notEnoughTokens" and 10 or (resCode == "isTrading" and 4 or 6))
						App.boothSniperCooldowns[best.uid] = os.clock() + cd
						if resCode == "self_booth" then
							setBoothSniperStatus("Skipped your own booth listing.")
						else
							setBoothSniperStatus("Buy status: " .. tostring(resCode) .. " (" .. best.displayName .. ")")
						end
					end
					return
				end

				-- Case 3: Offer is on another Trading Plaza server — teleport directly to that exact server!
				if (now - (App.boothSniperLastHopAt or 0)) < 4.5 then return end
				if type(tpSvc.teleportToGlobalBoothOffer) == "function" then
					if not isTradingPlazaUnlocked() then
						setBoothSniperStatus("Trading Plaza is locked on this account.")
						return
					end
					App.boothSniperLastHopAt = now
					App.boothSniperCooldowns[best.uid] = now + 8.0
					local pending = {
						globalKey = best.globalKey,
						itemClass = best.itemClass,
						itemName = best.itemName,
						label = best.displayName .. mutTag,
						price = best.price,
						mutation = (matches[1].rule and matches[1].rule.mutation) or bestTgt.mutation,
					}
					App.boothSniperPendingDeal = pending
					saveSniperHopState(true, pending)
					setBoothSniperStatus("Deal found! Teleporting directly to seller of " .. best.displayName .. mutTag .. " (" .. formatNum(best.price) .. " tok)...")
					local okTp, resTp = pcall(tpSvc.teleportToGlobalBoothOffer, tpSvc, best.globalKey)
					if not okTp or (resTp ~= nil and resTp ~= true and resTp ~= "success") then
						setBoothSniperStatus("Direct teleport result: " .. tostring(resTp))
					end
				end
			end
		end)
		if not okTick then
			setBoothSniperStatus("Sniper error: " .. tostring(errTick):sub(1, 70))
		end
		App.boothSniperBusy = false
		if App.boothSniperPendingRescan then
			App.boothSniperPendingRescan = false
			App.Ticks.BoothSniper = 0
		end
	end

	local function buildRemoveXIcon(parent)
		for _, rot in ipairs({ 45, -45 }) do
			local bar = Instance.new("Frame")
			bar.Size = UDim2.new(0, 12, 0, 2)
			bar.AnchorPoint = Vector2.new(0.5, 0.5)
			bar.Position = UDim2.new(0.5, 0, 0.5, 0)
			bar.Rotation = rot
			bar.BackgroundColor3 = Color3.fromRGB(255, 198, 202)
			bar.BorderSizePixel = 0
			bar.ZIndex = 8
			bar.Parent = parent
			corner(bar, 1)
		end
	end

	function App.buildBoothSniperPage()
		local pg = createPage("Booth Sniper")
		pg.addGroupTitle("🎯 Trading Plaza Status")
		local stCard = pg.addRowCard(64, "Booth Sniper Status")
		label(stCard, { size = UDim2.new(1, -28, 0, 18), pos = UDim2.new(0, 14, 0, 6), text = "Booth Sniper Status  [★ PREMIUM]", color = Color3.fromRGB(255, 214, 82), textSize = 12, zindex = 5 })
		local stLbl = label(stCard, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 24), text = App.boothSniperStatus or "Idle.", color = App.Theme.TextSecondary, textSize = 11.5, zindex = 5 })
		local dealLbl = label(stCard, { size = UDim2.new(1, -28, 0, 16), pos = UDim2.new(0, 14, 0, 41), text = "Cheapest Deal: " .. tostring(App.boothSniperBestDeal or "None"), color = App.Theme.TextMuted, textSize = 11, zindex = 5 })
		App.fn.boothSniperStatusUpdater = function(t) stLbl.Text = tostring(t or "Idle.") end
		App.fn.boothSniperDealUpdater = function(t) dealLbl.Text = "Cheapest Deal: " .. tostring(t or "None") end

		pg.addGroupTitle("Auto Buy")
		addSwitchRow(pg, {
			title = "Auto Buy",
			sub = "Global search across all Trading Plazas; teleports straight to seller & buys",
			key = "BoothSniperAutoBuy",
			premium = true,
			onToggle = function(a)
				App.boothSniperCooldowns = {}
				App.boothSniperEmptyMainCount = 0
				App.boothSniperPendingDeal = nil
				saveSniperHopState(a == true, nil)
				if a then
					local tpSvc = getTradingPlazaService()
					if tpSvc then hookBoothSniperSignals(tpSvc) end
					App.Ticks.BoothSniper = 0
					setBoothSniperStatus("Live-watching Trading Plaza booths & global market...")
					triggerImmediateSniperScan()
				else
					App.boothSniperPendingRescan = false
					setBoothSniperStatus("Stopped.")
				end
			end,
		})
		makeAction(pg, "Teleport to Trading Plaza", "Enters Trading Plaza using the game portal service", function()
			App.teleportToTradingPlaza()
		end)

		pg.addGroupTitle("Select Tradeable Items")
		makeModeDd(pg, "Category Filter", SNIPER_CATEGORIES, function()
			return App.State.BoothSniperCategory or "All"
		end, function(v)
			App.State.BoothSniperCategory = v
		end)

		local refreshListFn = nil
		local addCard = pg.addRowCard(42, "Add Item to Snipe List")
		label(addCard, { size = UDim2.new(0.45, 0, 1, 0), text = "Select Item to Buy", zindex = 5 })
		local addBtn, addTxt = makeDdBtn(addCard, 210, "Choose item...")
		local function refreshAddBtnText()
			local cnt = 0
			for _ in pairs(App.State.BoothSniperTargets or {}) do cnt += 1 end
			addTxt.Text = (cnt == 0 and "Choose item...") or (tostring(cnt) .. " item(s) added")
		end
		refreshAddBtnText()
		table.insert(App.UI.refreshers, refreshAddBtnText)

		trackConn(addBtn.MouseButton1Click:Connect(function()
			if not App.State.Running then return end
			local same = (App.ddPopup ~= nil and App.ddAnchor == addBtn)
			closeDd()
			if same then return end

			local catalog = App.getBoothSniperCatalog(App.State.BoothSniperCategory)
			App.ddOpenedAt = os.clock()
			App.ddAnchor = addBtn
			App.ddTok = App.ddTok + 1

			local guiSize = (App.ScreenGui and App.ScreenGui.AbsoluteSize) or Vector2.new(1280, 720)
			local pad = 8
			local popW = math.max(180, math.min(300, guiSize.X - pad * 2))
			local popH = math.clamp(280, 140, math.max(140, guiSize.Y - pad * 2))
			local ap, asz = addBtn.AbsolutePosition, addBtn.AbsoluteSize
			local x = math.clamp(ap.X + asz.X - popW, pad, math.max(pad, guiSize.X - popW - pad))
			local y = math.clamp(ap.Y + asz.Y + 5, pad, math.max(pad, guiSize.Y - popH - pad))

			local pop = Instance.new("Frame")
			pop.Size = UDim2.new(0, popW, 0, popH)
			pop.Position = UDim2.new(0, x, 0, y - 10)
			pop.BackgroundColor3 = App.Theme.PopupBg
			pop.BackgroundTransparency = 0.25
			pop.BorderSizePixel = 0
			pop.ClipsDescendants = true
			pop.ZIndex = 50
			pop.Parent = App.ScreenGui
			App.ddPopup = pop
			corner(pop, 8)
			stroke(pop, 0.15, 1.4)
			tween(pop, { Position = UDim2.new(0, x, 0, y), BackgroundTransparency = 0 }, 0.2)

			local sf = Instance.new("Frame")
			sf.Size = UDim2.new(1, -14, 0, 30)
			sf.Position = UDim2.new(0, 7, 0, 7)
			sf.BackgroundColor3 = App.Theme.ControlBg
			sf.BorderSizePixel = 0
			sf.ZIndex = 54
			sf.Parent = pop
			corner(sf, 6)
			stroke(sf, 0.35, 1.1)

			local sb = Instance.new("TextBox")
			sb.Size = UDim2.new(1, -30, 1, 0)
			sb.Position = UDim2.new(0, 9, 0, 0)
			sb.BackgroundTransparency = 1
			sb.PlaceholderText = "Search items (" .. tostring(#catalog) .. ")..."
			sb.PlaceholderColor3 = App.Theme.TextMuted
			sb.Text = ""
			sb.TextColor3 = App.Theme.TextPrimary
			sb.Font = Enum.Font.GothamBold
			sb.TextSize = 12
			sb.TextXAlignment = Enum.TextXAlignment.Left
			sb.ClearTextOnFocus = false
			sb.ZIndex = 55
			sb.Parent = sf
			label(sf, { size = UDim2.new(0, 20, 1, 0), pos = UDim2.new(1, -22, 0, 0), text = "🔍", color = App.Theme.TextMuted, textSize = 11.5, align = Enum.TextXAlignment.Center, zindex = 55 })

			local ls = Instance.new("ScrollingFrame")
			ls.Size = UDim2.new(1, -10, 1, -50)
			ls.Position = UDim2.new(0, 5, 0, 43)
			ls.BackgroundTransparency = 1
			ls.BorderSizePixel = 0
			ls.ClipsDescendants = true
			ls.ScrollBarThickness = 3
			ls.ScrollBarImageColor3 = App.Theme.AccentBlue
			ls.CanvasSize = UDim2.new(0, 0, 0, 0)
			ls.AutomaticCanvasSize = Enum.AutomaticSize.Y
			ls.ZIndex = 51
			ls.Parent = pop

			local lpad = Instance.new("UIPadding")
			lpad.PaddingTop = UDim.new(0, 2)
			lpad.PaddingBottom = UDim.new(0, 4)
			lpad.Parent = ls
			local ll = Instance.new("UIListLayout")
			ll.SortOrder = Enum.SortOrder.LayoutOrder
			ll.Padding = UDim.new(0, 4)
			ll.Parent = ls

			local MAX_RENDERED = 120
			local function renderMatches(queryRaw)
				for _, ch in ipairs(ls:GetChildren()) do
					if ch:IsA("TextButton") or ch:IsA("TextLabel") or ch:IsA("Frame") then
						ch:Destroy()
					end
				end
				local q = string.lower(tostring(queryRaw or "")):match("^%s*(.-)%s*$")
				local selectedFirst, unselected = {}, {}
				local totalMatched = 0
				for _, entry in ipairs(catalog) do
					if q == "" or string.find(entry.search, q, 1, true) ~= nil then
						totalMatched += 1
						if App.State.BoothSniperTargets[entry.key] ~= nil then
							table.insert(selectedFirst, entry)
						elseif #selectedFirst + #unselected < MAX_RENDERED then
							table.insert(unselected, entry)
						end
					end
				end
				local matched = {}
				for _, e in ipairs(selectedFirst) do
					if #matched < MAX_RENDERED then table.insert(matched, e) end
				end
				for _, e in ipairs(unselected) do
					if #matched < MAX_RENDERED then table.insert(matched, e) end
				end
				if #matched == 0 then
					label(ls, { size = UDim2.new(1, -12, 0, 34), text = "No matching items found.", color = App.Theme.TextMuted, textSize = 11.5, align = Enum.TextXAlignment.Center, zindex = 53 })
					return
				end
				for ord, entry in ipairs(matched) do
					local sel = (App.State.BoothSniperTargets[entry.key] ~= nil)
					local displayText = entry.label .. "  [" .. entry.category .. "]"
					popupRow(ls, ord, displayText, sel, true, function(rb, bar)
						local curTargets = App.State.BoothSniperTargets
						if curTargets[entry.key] ~= nil then
							curTargets[entry.key] = nil
							if bar then bar.Visible = false end
							tween(rb, { BackgroundColor3 = App.Theme.CardBg }, 0.16)
						else
							local newTarget = {
								key = entry.key,
								itemClass = entry.itemClass,
								itemName = entry.itemName,
								label = entry.label,
								category = entry.category,
								mutation = "Any",
								maxPrice = 0,
								maxPriceText = "",
							}
							if entry.itemClass == "pet" then
								newTarget.mutationRules = { { mutation = "Any", maxPrice = 0, maxPriceText = "" } }
							end
							curTargets[entry.key] = newTarget
							if bar then bar.Visible = true end
							tween(rb, { BackgroundColor3 = App.Theme.ActiveTabBg }, 0.16)
						end
						refreshAddBtnText()
						if refreshListFn then refreshListFn() end
						saveSniperHopState(App.State.BoothSniperAutoBuy == true)
						scheduleAutoSave()
					end)
				end
				if totalMatched > MAX_RENDERED then
					local hint = label(ls, { size = UDim2.new(1, -12, 0, 26), text = "Showing " .. tostring(MAX_RENDERED) .. " of " .. tostring(totalMatched) .. " — type to narrow search", color = App.Theme.TextMuted, textSize = 10.5, align = Enum.TextXAlignment.Center, zindex = 53 })
					hint.LayoutOrder = MAX_RENDERED + 1
				end
			end

			renderMatches("")
			sb:GetPropertyChangedSignal("Text"):Connect(function()
				if App.ddPopup == pop then renderMatches(sb.Text) end
			end)
		end))

		pg.addGroupTitle("Snipe List (Max Price & Mutations)")
		local listCard = pg.addRowCard(170, "Snipe List Max Prices")
		label(listCard, { size = UDim2.new(0.60, 0, 0, 20), pos = UDim2.new(0, 14, 0, 6), text = "Selected Items & Max Price (Tokens)", color = App.Theme.TextSecondary, textSize = 11.5, zindex = 5 })
		local countBadge = label(listCard, { size = UDim2.new(0.35, 0, 0, 20), pos = UDim2.new(0.65, -14, 0, 6), text = "0 items", color = App.Theme.TextMuted, textSize = 11, align = Enum.TextXAlignment.Right, zindex = 5 })
		local hDiv = Instance.new("Frame")
		hDiv.Size = UDim2.new(1, -24, 0, 1)
		hDiv.Position = UDim2.new(0, 12, 0, 28)
		hDiv.BackgroundColor3 = App.Theme.CardStroke
		hDiv.BackgroundTransparency = 0.4
		hDiv.BorderSizePixel = 0
		hDiv.ZIndex = 5
		hDiv.Parent = listCard

		local sc = Instance.new("ScrollingFrame")
		sc.Size = UDim2.new(1, -12, 1, -36)
		sc.Position = UDim2.new(0, 6, 0, 32)
		sc.BackgroundTransparency = 1
		sc.BorderSizePixel = 0
		sc.ClipsDescendants = true
		sc.ScrollBarThickness = 3
		sc.ScrollBarImageColor3 = App.Theme.AccentBlue
		sc.CanvasSize = UDim2.new(0, 0, 0, 0)
		sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
		sc.ZIndex = 5
		sc.Parent = listCard

		local sll = Instance.new("UIListLayout")
		sll.SortOrder = Enum.SortOrder.LayoutOrder
		sll.Padding = UDim.new(0, 6)
		sll.Parent = sc

		local spad = Instance.new("UIPadding")
		spad.PaddingTop = UDim.new(0, 3)
		spad.PaddingBottom = UDim.new(0, 5)
		spad.PaddingLeft = UDim.new(0, 4)
		spad.PaddingRight = UDim.new(0, 6)
		spad.Parent = sc

		refreshListFn = function()
			for _, ch in ipairs(sc:GetChildren()) do
				if ch:IsA("Frame") or ch:IsA("TextLabel") then
					ch:Destroy()
				end
			end
			local rows = {}
			for _, t in pairs(App.State.BoothSniperTargets or {}) do
				if type(t) == "table" then table.insert(rows, t) end
			end
			table.sort(rows, function(a, b)
				if tostring(a.category) ~= tostring(b.category) then
					return tostring(a.category) < tostring(b.category)
				end
				return tostring(a.label) < tostring(b.label)
			end)
			countBadge.Text = tostring(#rows) .. (#rows == 1 and " item" or " items")

			if #rows == 0 then
				listCard.Size = UDim2.new(1, 0, 0, 96)
				local empty = label(sc, {
					size = UDim2.new(1, -16, 0, 46),
					pos = UDim2.new(0, 8, 0, 4),
					text = "No items selected yet.\nPick Pets, Exclusive Eggs, Auras, or Hoverboards above.",
					color = App.Theme.TextMuted,
					textSize = 11.5,
					align = Enum.TextXAlignment.Center,
					zindex = 6,
				})
				empty.TextWrapped = true
				refreshAddBtnText()
				return
			end

			local totalInnerH = 0
			for _, t in ipairs(rows) do
				if t.itemClass == "pet" then
					local rules = ensurePetMutationRules(t)
					totalInnerH += (42 + #rules * 32 + 6)
				else
					totalInnerH += 52
				end
			end
			listCard.Size = UDim2.new(1, 0, 0, math.clamp(40 + totalInnerH, 100, 360))

			for idx, target in ipairs(rows) do
				local isPet = (target.itemClass == "pet")
				local petRules = isPet and ensurePetMutationRules(target) or nil
				local rowH = isPet and (40 + #petRules * 32) or 46
				local rFrame = Instance.new("Frame")
				rFrame.LayoutOrder = idx
				rFrame.Size = UDim2.new(1, 0, 0, rowH)
				rFrame.BackgroundColor3 = App.Theme.ControlBg
				rFrame.BackgroundTransparency = 0.24
				rFrame.BorderSizePixel = 0
				rFrame.ZIndex = 6
				rFrame.Parent = sc
				corner(rFrame, 7)
				stroke(rFrame, 0.5)

				-- Crisp geometric remove button (top-right on pets, centered right on non-pets)
				local rmBtn = Instance.new("TextButton")
				rmBtn.Size = UDim2.new(0, 26, 0, 26)
				rmBtn.Position = isPet and UDim2.new(1, -34, 0, 7) or UDim2.new(1, -34, 0.5, -13)
				rmBtn.BackgroundColor3 = Color3.fromRGB(148, 38, 48)
				rmBtn.BackgroundTransparency = 0.18
				rmBtn.BorderSizePixel = 0
				rmBtn.Text = ""
				rmBtn.AutoButtonColor = false
				rmBtn.ZIndex = 7
				rmBtn.Parent = rFrame
				corner(rmBtn, 6)
				local rmStroke = stroke(rmBtn, 0.35, 1)
				rmStroke.Color = Color3.fromRGB(238, 108, 120)
				buildRemoveXIcon(rmBtn)
				pressAnim(rmBtn, Instance.new("UIScale", rmBtn), 0.92)
				rmBtn.MouseEnter:Connect(function()
					tween(rmBtn, { BackgroundColor3 = Color3.fromRGB(196, 48, 60), BackgroundTransparency = 0.04 }, 0.14)
				end)
				rmBtn.MouseLeave:Connect(function()
					tween(rmBtn, { BackgroundColor3 = Color3.fromRGB(148, 38, 48), BackgroundTransparency = 0.18 }, 0.14)
				end)
				rmBtn.MouseButton1Click:Connect(function()
					if not App.State.Running then return end
					App.State.BoothSniperTargets[target.key] = nil
					refreshListFn()
					saveSniperHopState(App.State.BoothSniperAutoBuy == true)
					scheduleAutoSave()
				end)

				if isPet then
					local nmLbl = label(rFrame, {
						size = UDim2.new(1, -118, 0, 20),
						pos = UDim2.new(0, 10, 0, 10),
						text = tostring(target.label or target.itemName) .. "  •  Pet",
						color = App.Theme.TextPrimary,
						textSize = 12.5,
						zindex = 7,
					})
					nmLbl.TextTruncate = Enum.TextTruncate.AtEnd

					local addMutBtn = Instance.new("TextButton")
					addMutBtn.Size = UDim2.new(0, 58, 0, 24)
					addMutBtn.Position = UDim2.new(1, -98, 0, 8)
					addMutBtn.BackgroundColor3 = Color3.fromRGB(36, 98, 148)
					addMutBtn.BackgroundTransparency = 0.14
					addMutBtn.BorderSizePixel = 0
					addMutBtn.Text = "+ Mut"
					addMutBtn.TextColor3 = Color3.fromRGB(224, 242, 255)
					addMutBtn.Font = Enum.Font.GothamBold
					addMutBtn.TextSize = 11
					addMutBtn.AutoButtonColor = false
					addMutBtn.ZIndex = 7
					addMutBtn.Parent = rFrame
					corner(addMutBtn, 6)
					local amStroke = stroke(addMutBtn, 0.3, 1)
					amStroke.Color = Color3.fromRGB(96, 182, 255)
					pressAnim(addMutBtn, Instance.new("UIScale", addMutBtn), 0.93)
					addMutBtn.MouseEnter:Connect(function()
						tween(addMutBtn, { BackgroundColor3 = Color3.fromRGB(48, 124, 186), BackgroundTransparency = 0.04 }, 0.14)
					end)
					addMutBtn.MouseLeave:Connect(function()
						tween(addMutBtn, { BackgroundColor3 = Color3.fromRGB(36, 98, 148), BackgroundTransparency = 0.14 }, 0.14)
					end)
					addMutBtn.MouseButton1Click:Connect(function()
						if not App.State.Running then return end
						local newMut = nextUnusedPetMutation(target)
						table.insert(petRules, { mutation = newMut, maxPrice = 0, maxPriceText = "" })
						syncPetTargetSummary(target)
						refreshListFn()
						saveSniperHopState(App.State.BoothSniperAutoBuy == true)
						scheduleAutoSave()
					end)

					local canRemoveRule = (#petRules > 1)
					for rIdx, rule in ipairs(petRules) do
						local yOff = 38 + (rIdx - 1) * 32
						local hasPrice = (tonumber(rule.maxPrice) or 0) > 0
						local priceRightPad = canRemoveRule and 36 or 10

						local priceWrap = Instance.new("Frame")
						priceWrap.Size = UDim2.new(0, 122, 0, 26)
						priceWrap.Position = UDim2.new(1, -(122 + priceRightPad), 0, yOff)
						priceWrap.BackgroundColor3 = App.Theme.PopupBg
						priceWrap.BackgroundTransparency = 0.08
						priceWrap.BorderSizePixel = 0
						priceWrap.ZIndex = 7
						priceWrap.Parent = rFrame
						corner(priceWrap, 6)
						local pStroke = stroke(priceWrap, hasPrice and 0.18 or 0.45, 1.15)
						pStroke.Color = hasPrice and Color3.fromRGB(255, 214, 82) or App.Theme.CardStroke

						local priceBox = Instance.new("TextBox")
						priceBox.Size = UDim2.new(1, -14, 1, 0)
						priceBox.Position = UDim2.new(0, 7, 0, 0)
						priceBox.BackgroundTransparency = 1
						priceBox.PlaceholderText = "Max price"
						priceBox.PlaceholderColor3 = Color3.fromRGB(132, 144, 162)
						priceBox.Text = tostring((rule.maxPriceText and rule.maxPriceText ~= "") and rule.maxPriceText or (hasPrice and formatNum(rule.maxPrice) or ""))
						priceBox.TextColor3 = hasPrice and Color3.fromRGB(255, 230, 132) or Color3.fromRGB(240, 245, 252)
						priceBox.Font = Enum.Font.GothamBold
						priceBox.TextSize = 12
						priceBox.TextXAlignment = Enum.TextXAlignment.Center
						priceBox.ClearTextOnFocus = false
						priceBox.ZIndex = 8
						priceBox.Parent = priceWrap

						priceBox.FocusLost:Connect(function()
							local raw = tostring(priceBox.Text or ""):match("^%s*(.-)%s*$")
							local parsed = parseSniperPrice(raw)
							rule.maxPrice = parsed
							if parsed > 0 then
								rule.maxPriceText = formatNum(parsed)
								priceBox.Text = rule.maxPriceText
								priceBox.TextColor3 = Color3.fromRGB(255, 230, 132)
								pStroke.Color = Color3.fromRGB(255, 214, 82)
								pStroke.Transparency = 0.18
							else
								rule.maxPriceText = ""
								priceBox.Text = ""
								priceBox.TextColor3 = Color3.fromRGB(240, 245, 252)
								pStroke.Color = App.Theme.CardStroke
								pStroke.Transparency = 0.45
							end
							syncPetTargetSummary(target)
							App.boothSniperCooldowns = {}
							saveSniperHopState(App.State.BoothSniperAutoBuy == true)
							scheduleAutoSave()
							triggerImmediateSniperScan()
						end)

						local curMut = getMutationDef(rule.mutation)
						local mutBtn = Instance.new("TextButton")
						mutBtn.Size = UDim2.new(1, -(140 + priceRightPad), 0, 26)
						mutBtn.Position = UDim2.new(0, 10, 0, yOff)
						mutBtn.BackgroundColor3 = App.Theme.PopupBg
						mutBtn.BackgroundTransparency = 0.1
						mutBtn.BorderSizePixel = 0
						mutBtn.Text = ""
						mutBtn.AutoButtonColor = false
						mutBtn.ZIndex = 7
						mutBtn.Parent = rFrame
						corner(mutBtn, 6)
						local mStroke = stroke(mutBtn, 0.35, 1.1)
						mStroke.Color = curMut.id ~= "Any" and curMut.color or App.Theme.CardStroke

						local mutLbl = label(mutBtn, {
							size = UDim2.new(1, -24, 1, 0),
							pos = UDim2.new(0, 9, 0, 0),
							text = curMut.label,
							color = curMut.color,
							textSize = 11.5,
							zindex = 8,
						})
						mutLbl.TextTruncate = Enum.TextTruncate.AtEnd
						label(mutBtn, { size = UDim2.new(0, 18, 1, 0), pos = UDim2.new(1, -20, 0, 0), text = "∨", color = App.Theme.TextSecondary, textSize = 10, align = Enum.TextXAlignment.Center, zindex = 8 })

						mutBtn.MouseButton1Click:Connect(function()
							if not App.State.Running then return end
							openDd(mutBtn, 196, 260, function(ls)
								local items = {}
								for mIdx, mDef in ipairs(PET_MUTATIONS) do
									local row = popupRow(ls, mIdx, mDef.label, tostring(rule.mutation or "Any") == mDef.id, true, function()
										rule.mutation = mDef.id
										mutLbl.Text = mDef.label
										mutLbl.TextColor3 = mDef.color
										mStroke.Color = (mDef.id ~= "Any") and mDef.color or App.Theme.CardStroke
										syncPetTargetSummary(target)
										App.boothSniperCooldowns = {}
										closeDd()
										saveSniperHopState(App.State.BoothSniperAutoBuy == true)
										scheduleAutoSave()
										triggerImmediateSniperScan()
									end)
									table.insert(items, { row = row, label = string.lower(mDef.label) })
								end
								return items
							end)
						end)

						if canRemoveRule then
							local rmRuleBtn = Instance.new("TextButton")
							rmRuleBtn.Size = UDim2.new(0, 22, 0, 22)
							rmRuleBtn.Position = UDim2.new(1, -30, 0, yOff + 2)
							rmRuleBtn.BackgroundColor3 = Color3.fromRGB(118, 36, 44)
							rmRuleBtn.BackgroundTransparency = 0.25
							rmRuleBtn.BorderSizePixel = 0
							rmRuleBtn.Text = ""
							rmRuleBtn.AutoButtonColor = false
							rmRuleBtn.ZIndex = 7
							rmRuleBtn.Parent = rFrame
							corner(rmRuleBtn, 5)
							local rrStroke = stroke(rmRuleBtn, 0.45, 1)
							rrStroke.Color = Color3.fromRGB(220, 102, 114)
							buildRemoveXIcon(rmRuleBtn)
							rmRuleBtn.MouseButton1Click:Connect(function()
								if not App.State.Running then return end
								table.remove(petRules, rIdx)
								syncPetTargetSummary(target)
								App.boothSniperCooldowns = {}
								refreshListFn()
								saveSniperHopState(App.State.BoothSniperAutoBuy == true)
								scheduleAutoSave()
								triggerImmediateSniperScan()
							end)
						end
					end
				else
					local hasPrice = (tonumber(target.maxPrice) or 0) > 0
					local priceWrap = Instance.new("Frame")
					priceWrap.Size = UDim2.new(0, 128, 0, 26)
					priceWrap.Position = UDim2.new(1, -170, 0.5, -13)
					priceWrap.BackgroundColor3 = App.Theme.PopupBg
					priceWrap.BackgroundTransparency = 0.08
					priceWrap.BorderSizePixel = 0
					priceWrap.ZIndex = 7
					priceWrap.Parent = rFrame
					corner(priceWrap, 6)
					local pStroke = stroke(priceWrap, hasPrice and 0.18 or 0.45, 1.15)
					pStroke.Color = hasPrice and Color3.fromRGB(255, 214, 82) or App.Theme.CardStroke

					local priceBox = Instance.new("TextBox")
					priceBox.Size = UDim2.new(1, -16, 1, 0)
					priceBox.Position = UDim2.new(0, 8, 0, 0)
					priceBox.BackgroundTransparency = 1
					priceBox.PlaceholderText = "Max price"
					priceBox.PlaceholderColor3 = Color3.fromRGB(132, 144, 162)
					priceBox.Text = tostring((target.maxPriceText and target.maxPriceText ~= "") and target.maxPriceText or (hasPrice and formatNum(target.maxPrice) or ""))
					priceBox.TextColor3 = hasPrice and Color3.fromRGB(255, 230, 132) or Color3.fromRGB(240, 245, 252)
					priceBox.Font = Enum.Font.GothamBold
					priceBox.TextSize = 12
					priceBox.TextXAlignment = Enum.TextXAlignment.Center
					priceBox.ClearTextOnFocus = false
					priceBox.ZIndex = 8
					priceBox.Parent = priceWrap

					priceBox.FocusLost:Connect(function()
						local raw = tostring(priceBox.Text or ""):match("^%s*(.-)%s*$")
						local parsed = parseSniperPrice(raw)
						target.maxPrice = parsed
						if parsed > 0 then
							target.maxPriceText = formatNum(parsed)
							priceBox.Text = target.maxPriceText
							priceBox.TextColor3 = Color3.fromRGB(255, 230, 132)
							pStroke.Color = Color3.fromRGB(255, 214, 82)
							pStroke.Transparency = 0.18
						else
							target.maxPriceText = ""
							priceBox.Text = ""
							priceBox.TextColor3 = Color3.fromRGB(240, 245, 252)
							pStroke.Color = App.Theme.CardStroke
							pStroke.Transparency = 0.45
						end
						App.boothSniperCooldowns = {}
						saveSniperHopState(App.State.BoothSniperAutoBuy == true)
						scheduleAutoSave()
						triggerImmediateSniperScan()
					end)

					local nmLbl = label(rFrame, {
						size = UDim2.new(1, -188, 0, 19),
						pos = UDim2.new(0, 10, 0, 6),
						text = tostring(target.label or target.itemName),
						color = App.Theme.TextPrimary,
						textSize = 12.5,
						zindex = 7,
					})
					nmLbl.TextTruncate = Enum.TextTruncate.AtEnd

					local catLbl = label(rFrame, {
						size = UDim2.new(1, -188, 0, 14),
						pos = UDim2.new(0, 10, 0, 25),
						text = tostring(target.category or "Item"),
						color = App.Theme.TextMuted,
						textSize = 10.5,
						zindex = 7,
					})
					catLbl.TextTruncate = Enum.TextTruncate.AtEnd
				end
			end
			refreshAddBtnText()
		end

		App.fn.refreshBoothSniperList = refreshListFn
		refreshListFn()

		makeAction(pg, "Clear Snipe List", "Removes all selected items and max prices", function()
			App.State.BoothSniperTargets = {}
			App.boothSniperCooldowns = {}
			if refreshListFn then refreshListFn() end
			saveSniperHopState(false)
			scheduleAutoSave()
		end)
	end
end

local function main()
	if not App.initAuthSession() then return end
	App.Data = buildDataTable()
	if App.isOwner() then
		table.insert(App.Data.DeveloperTabs, { name = "Owner", icon = "👑" })
		table.insert(App.Data.DeveloperTabs, { name = "Egg Farm", icon = "🐣" })
	end
	if App.isPremium() then
		table.insert(App.Data.PremiumTabs, { name = "Booth Sniper", icon = "🎯" })
	end
	pcall(App.loadDynamicGameData)
	App.RebirthPresets = buildRebirthPresets()
	App.State = buildInitialState()
	initWindowAndShell()

	local builders = {
		["Auto Farm"] = buildAutoFarmPage, ["Eggs"] = buildEggsPage,
		["Machines/Minigames"] = buildMachinesPage, ["Auto Use"] = buildAutoUsePage,
		["Auto Claim/Collect"] = buildClaimPage, ["Misc"] = buildMiscPage,
		["Settings"] = buildSettingsPage, ["Christmas"] = buildChristmasPage,
		["Owner"] = buildOwnerPage, ["Egg Farm"] = buildEggFarmPage,
		["Booth Sniper"] = App.buildBoothSniperPage,
		["Dungeon"] = App.buildDungeonPage, ["Webhook"] = App.buildWebhookPage,
		["Fishing"] = App.buildFishingPage, ["Farming"] = App.buildFarmingPage,
		["Mining"] = App.buildMiningPage, ["Building"] = App.buildBuildingPage,
		["Axe/Tree"] = App.buildAxeTreePage,
	}
	for _, t in ipairs(getAllTabs()) do if builders[t.name] then pcall(builders[t.name], t) else pcall(buildStubPage, t) end end

	scanConfigs()
	local al = loadAutoload()
	App.State.AutoloadConfig = al
	local autoloadApplied = false
	if al and al ~= "none" then
		local d = App.savedConfigs[al] or readCfg(cleanCfgName(al))
		if d then autoloadApplied = true; App.State.SelectedConfig = al; App.State.ConfigName = al; applyCfg(d) end
	end

	if App.restoreBoothSniperHopState then pcall(App.restoreBoothSniperHopState) end
	if getgenv then getgenv().RCU_Unload = unloadHub end
	if App.syncHatchAnimationHook then App.syncHatchAnimationHook() end
	if not autoloadApplied and App.syncAllOptimizationSettings then App.syncAllOptimizationSettings() end
	applyTheme(); selectTab("Auto Farm", false); hookStats(); startLoops()

	App.windowScale.Scale = 0.94
	tween(App.windowScale, { Scale = 1 }, 0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
end

main()