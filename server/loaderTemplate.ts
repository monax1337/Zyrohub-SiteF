function escapeHtml(str: string): string {
  return str
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function escapeLuaString(str: string): string {
  return str.replace(/\\/g, '\\\\').replace(/"/g, '\\"').replace(/[\r\n]/g, '');
}

export function isBrowserUserAgent(userAgent: string | undefined): boolean {
  const ua = (userAgent || '').toLowerCase();
  if (!ua) return false;
  if (ua.includes('roblox') || ua.includes('synapse') || ua.includes('krnl') || ua.includes('fluxus') || ua.includes('solara') || ua.includes('wave') || ua.includes('curl') || ua.includes('wget')) {
    return false;
  }
  return ua.includes('mozilla') || ua.includes('chrome') || ua.includes('safari') || ua.includes('firefox') || ua.includes('edge');
}

export function renderExecHtml(origin: string): string {
  const safeOrigin = escapeHtml(origin);
  const cmd = `loadstring(game:HttpGet("${safeOrigin}/Exec"))()`;
  return `<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>ZyroHub Loader — /Exec</title>
  <style>
    :root { color-scheme: dark; }
    * { box-sizing: border-box; }
    body {
      margin: 0; min-height: 100vh; display: flex; align-items: center; justify-content: center;
      background: radial-gradient(ellipse 70% 50% at 50% 0%, rgba(139,92,246,.22), transparent 70%), #09070f;
      color: #f6f3ff; font-family: system-ui, -apple-system, sans-serif; padding: 24px;
    }
    .card {
      width: 100%; max-width: 620px; border: 1px solid rgba(167,139,250,.28);
      background: #120e1d; border-radius: 16px; padding: 28px; box-shadow: 0 24px 60px rgba(0,0,0,.55);
    }
    .eyebrow { font-size: 11px; font-weight: 700; letter-spacing: .16em; text-transform: uppercase; color: #a78bfa; margin: 0 0 8px; }
    h1 { margin: 0 0 10px; font-size: 24px; font-weight: 800; }
    p { margin: 0 0 18px; color: #a59ec0; font-size: 14px; line-height: 1.55; }
    pre {
      margin: 0 0 18px; padding: 14px 16px; border-radius: 10px;
      border: 1px solid rgba(167,139,250,.2); background: #09070f;
      color: #e9d5ff; font-family: ui-monospace, SFMono-Regular, monospace; font-size: 13px;
      overflow-x: auto; white-space: nowrap;
    }
    .row { display: flex; gap: 10px; flex-wrap: wrap; }
    button, a {
      display: inline-flex; align-items: center; justify-content: center;
      min-height: 40px; padding: 0 16px; border-radius: 8px; font-size: 13px; font-weight: 700;
      text-decoration: none; cursor: pointer; border: 1px solid transparent;
    }
    button { background: linear-gradient(90deg, #7c3aed, #c026d3); color: #fff; }
    a { border-color: rgba(167,139,250,.35); background: #181327; color: #e2e8f0; }
  </style>
</head>
<body>
  <main class="card">
    <p class="eyebrow">ZyroHub Protected Loader</p>
    <h1>Run inside your executor</h1>
    <p>This endpoint returns the protected Lua loader directly to Roblox executors and displays this page in browsers. Paste the line below into your executor:</p>
    <pre id="cmd">${cmd}</pre>
    <div class="row">
      <button type="button" id="copyBtn">Copy Loadstring</button>
      <a href="${safeOrigin}/">Open ZyroHub Store</a>
    </div>
  </main>
  <script>
    const btn = document.getElementById('copyBtn');
    const txt = document.getElementById('cmd').textContent;
    btn.addEventListener('click', async () => {
      try { await navigator.clipboard.writeText(txt); } catch {}
      btn.textContent = 'Copied!';
      setTimeout(() => { btn.textContent = 'Copy Loadstring'; }, 1600);
    });
  </script>
</body>
</html>`;
}

export function renderLuaLoader(origin: string): string {
  const safeOrigin = escapeLuaString(origin.replace(/\/+$/, ''));
  return `-- ZyroHub Protected Loader (/Exec)
local BASE_URL = "${safeOrigin}"
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local LocalPlayer = Players.LocalPlayer

local CONFIG_FOLDER = "ZyroHub_Configs"
local KEY_FILE = CONFIG_FOLDER .. "/_key.txt"

local httpReq = (syn and syn.request)
	or (http and http.request)
	or http_request
	or (fluxus and fluxus.request)
	or request

local function trim(s)
	return tostring(s or ""):match("^%s*(.-)%s*$") or ""
end

local function getHwid()
	if type(gethwid) == "function" then
		local ok, id = pcall(gethwid)
		if ok and type(id) == "string" and #id >= 4 then return id end
	end
	local ok, cid = pcall(function() return RbxAnalyticsService:GetClientId() end)
	if ok and type(cid) == "string" and #cid >= 4 then return cid end
	return "USER-" .. tostring(LocalPlayer and LocalPlayer.UserId or 0)
end

local function readSavedKey()
	if type(script_key) == "string" and #trim(script_key) >= 6 then return trim(script_key) end
	if getgenv and type(getgenv().script_key) == "string" and #trim(getgenv().script_key) >= 6 then
		return trim(getgenv().script_key)
	end
	if type(isfile) == "function" and type(readfile) == "function" then
		local ok, val = pcall(function() return isfile(KEY_FILE) and readfile(KEY_FILE) or nil end)
		if ok and type(val) == "string" and #trim(val) >= 6 then return trim(val) end
	end
	return nil
end

local function saveKey(k)
	pcall(function()
		if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder(CONFIG_FOLDER) then
			makefolder(CONFIG_FOLDER)
		end
		if type(writefile) == "function" then writefile(KEY_FILE, k) end
	end)
end

local function clearKey()
	pcall(function()
		if type(delfile) == "function" and type(isfile) == "function" and isfile(KEY_FILE) then
			delfile(KEY_FILE)
		end
	end)
end

local function makeNonce()
	return tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(math.floor(os.clock() * 1000))
end

local function postJson(path, bodyTbl)
	if type(httpReq) ~= "function" then
		return false, 0, { error = "Your executor does not support HTTP request()." }
	end
	local ok, res = pcall(httpReq, {
		Url = BASE_URL .. path,
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = HttpService:JSONEncode(bodyTbl),
	})
	if not ok or type(res) ~= "table" then
		return false, 0, { error = "Network error while contacting ZyroHub server." }
	end
	local code = tonumber(res.StatusCode or res.Status) or 0
	local decoded = nil
	pcall(function() decoded = HttpService:JSONDecode(res.Body or "") end)
	if type(decoded) ~= "table" then
		decoded = { raw = tostring(res.Body or "") }
	end
	return (code >= 200 and code < 300), code, decoded
end

local function runProtectedScript(key, verifyData)
	local ok, _, scriptRes = postJson("/api/script", { token = verifyData.token })
	local source = scriptRes and scriptRes.raw
	if not ok or type(source) ~= "string" or #source < 10 then
		return false, (scriptRes and scriptRes.error) or "Failed to fetch protected script."
	end
	local isOwn = (verifyData.isOwner == true) or (tostring(verifyData.tier) == "Owner")
	local isPrem = isOwn or (verifyData.isPremium == true) or (tostring(verifyData.tier) == "Premium")
	local authPayload = {
		verified = true,
		tier = isOwn and "Owner" or (isPrem and "Premium" or "Free"),
		isPremium = isPrem,
		isOwner = isOwn,
		expires = tostring(verifyData.expires or "Active"),
		key = isOwn and "" or key,
	}
	if getgenv then getgenv().ZyroHubAuth = authPayload end
	_G.ZyroHubAuth = authPayload
	local chunk, loadErr = loadstring(source)
	if type(chunk) ~= "function" then
		return false, "Loader compile error: " .. tostring(loadErr)
	end
	task.spawn(chunk)
	return true, nil
end

local function tryKey(key)
	local clean = trim(key)
	if #clean < 6 then return false, "Enter a valid license key." end
	local ok, _, data = postJson("/api/verify", {
		key = clean,
		hwid = getHwid(),
		nonce = makeNonce(),
	})
	if not ok or data.ok ~= true or type(data.token) ~= "string" then
		return false, (data and (data.message or data.error)) or "Invalid or expired key."
	end
	saveKey(clean)
	return runProtectedScript(clean, data)
end

local saved = readSavedKey()
if saved then
	local ok = tryKey(saved)
	if ok then return end
	clearKey()
end

-- Minimal dark-violet key prompt GUI
local guiParent = pcall(function() return CoreGui end) and CoreGui or LocalPlayer:WaitForChild("PlayerGui")
if guiParent:FindFirstChild("ZyroHub_LoaderUI") then guiParent.ZyroHub_LoaderUI:Destroy() end

local sg = Instance.new("ScreenGui")
sg.Name = "ZyroHub_LoaderUI"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.Parent = guiParent

local card = Instance.new("Frame")
card.Size = UDim2.new(0, 380, 0, 200)
card.Position = UDim2.new(0.5, -190, 0.5, -100)
card.BackgroundColor3 = Color3.fromRGB(18, 14, 29)
card.BorderSizePixel = 0
card.Parent = sg
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 14)

local st = Instance.new("UIStroke", card)
st.Color = Color3.fromRGB(139, 92, 246)
st.Thickness = 1.4
st.Transparency = 0.25

local title = Instance.new("TextLabel", card)
title.Size = UDim2.new(1, -32, 0, 26)
title.Position = UDim2.new(0, 16, 0, 16)
title.BackgroundTransparency = 1
title.Text = "ZyroHub Key System"
title.TextColor3 = Color3.fromRGB(246, 243, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left

local input = Instance.new("TextBox", card)
input.Size = UDim2.new(1, -32, 0, 40)
input.Position = UDim2.new(0, 16, 0, 58)
input.BackgroundColor3 = Color3.fromRGB(9, 7, 15)
input.TextColor3 = Color3.fromRGB(246, 243, 255)
input.PlaceholderText = "ZYRO-XXXX-XXXX-XXXX"
input.PlaceholderColor3 = Color3.fromRGB(120, 112, 148)
input.Text = ""
input.Font = Enum.Font.Code
input.TextSize = 13
input.ClearTextOnFocus = false
input.BorderSizePixel = 0
Instance.new("UICorner", input).CornerRadius = UDim.new(0, 8)

local status = Instance.new("TextLabel", card)
status.Size = UDim2.new(1, -32, 0, 22)
status.Position = UDim2.new(0, 16, 0, 106)
status.BackgroundTransparency = 1
status.Text = "Enter your key to unlock ZyroHub"
status.TextColor3 = Color3.fromRGB(165, 158, 192)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextTruncate = Enum.TextTruncate.AtEnd

local verifyBtn = Instance.new("TextButton", card)
verifyBtn.Size = UDim2.new(0.5, -20, 0, 38)
verifyBtn.Position = UDim2.new(0, 16, 1, -54)
verifyBtn.BackgroundColor3 = Color3.fromRGB(124, 58, 237)
verifyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
verifyBtn.Text = "Verify & Launch"
verifyBtn.Font = Enum.Font.GothamBold
verifyBtn.TextSize = 13
verifyBtn.BorderSizePixel = 0
Instance.new("UICorner", verifyBtn).CornerRadius = UDim.new(0, 8)

local shopBtn = Instance.new("TextButton", card)
shopBtn.Size = UDim2.new(0.5, -20, 0, 38)
shopBtn.Position = UDim2.new(0.5, 4, 1, -54)
shopBtn.BackgroundColor3 = Color3.fromRGB(30, 24, 48)
shopBtn.TextColor3 = Color3.fromRGB(216, 206, 248)
shopBtn.Text = "Copy Site Link"
shopBtn.Font = Enum.Font.GothamSemibold
shopBtn.TextSize = 13
shopBtn.BorderSizePixel = 0
Instance.new("UICorner", shopBtn).CornerRadius = UDim.new(0, 8)

shopBtn.MouseButton1Click:Connect(function()
	if type(setclipboard) == "function" then pcall(setclipboard, BASE_URL) end
	status.TextColor3 = Color3.fromRGB(167, 139, 250)
	status.Text = "Copied: " .. BASE_URL
end)

local busy = false
verifyBtn.MouseButton1Click:Connect(function()
	if busy then return end
	busy = true
	status.TextColor3 = Color3.fromRGB(165, 158, 192)
	status.Text = "Checking key..."
	local ok, err = tryKey(input.Text)
	if ok then
		sg:Destroy()
	else
		status.TextColor3 = Color3.fromRGB(251, 113, 133)
		status.Text = tostring(err or "Verification failed")
		busy = false
	end
end)
`;
}
