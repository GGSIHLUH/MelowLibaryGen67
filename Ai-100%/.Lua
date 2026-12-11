--[[
	MELOW UI V2  -  Melow Hub
	Gaya: Roblox studs, font pixel, sidebar credit, menu tab di dekat tombol X,
	      floating icon (kotak ungu studs), notif warning merah, key system bawaan (tidak bisa diubah dari luar).

	Pakai:
		local Melow = loadstring(game:HttpGet("https://raw.githubusercontent.com/GGSIHLUH/Melow-Library-/refs/heads/main/V2.Lua"))()
		Melow:CreateKeySystem({ OnSuccess = function() ... Melow:CreateWindow({...}) ... end })
]]

local Players = game:GetService("Players")
local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local MPS = game:GetService("MarketplaceService")
local LP = Players.LocalPlayer

local Melow = { Version = "2.0" }

-- ================= ASSET (bisa diganti dari luar: Melow.Assets.Studs = "...") =================
Melow.Assets = {
	Icon = "rbxassetid://71806996756637",
	Background = "rbxassetid://72713522297073",
	Menu = "rbxassetid://4742175841",
	NotifRed = "rbxassetid://81034926923779",
	NotifGray = "rbxassetid://98148929648238",
	Studs = "rbxasset://textures/studs.png",
}
local A = Melow.Assets
local PIXEL = Enum.Font.Arcade
local DISCORD = "https://discord.gg/qEksRD44Sg"

-- ================= warna =================
local function C(r, g, b) return Color3.fromRGB(r, g, b) end
local WHITE = C(255, 255, 255)
local BLUE, PURPLE, PINK, CYAN = C(70, 140, 255), C(150, 80, 255), C(255, 90, 200), C(90, 220, 255)
local RED = C(235, 50, 50)
local ROW, OFF = C(20, 20, 44), C(60, 60, 96)
local TEXT, SUB = C(236, 236, 248), C(160, 164, 196)

-- ================= util =================
local function mk(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	o.Parent = parent
	return o
end
local function corner(o, r) return mk("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function stroke(o, color, th, tr)
	return mk("UIStroke", { Color = color, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function grad(o, c1, c2, rot)
	return mk("UIGradient", { Color = ColorSequence.new(c1, c2), Rotation = rot or 0 }, o)
end
local function studs(parent, color, trans, radius)
	local s = mk("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = A.Studs, ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(24, 24), ImageColor3 = color or WHITE, ImageTransparency = trans or 0.7, ZIndex = parent.ZIndex, Active = false }, parent)
	if radius then corner(s, radius) end
	return s
end
local function press(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function moveIn(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
local function rnd(n) local s = {} for i = 1, n do s[i] = string.char(math.random(97, 122)) end return table.concat(s) end
local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
local function commas(n) local s = tostring(math.floor(n)) while true do local r, k = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2") s = r if k == 0 then break end end return s end
local function fitScale(sc, w, h)
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	sc.Scale = math.clamp(math.min(vp.X / (w + 30), vp.Y / (h + 30)), 0.4, 1)
end
local function draggable(handle, target, scaleObj, track)
	local dragging, sm, sp
	handle.InputBegan:Connect(function(i) if press(i) then dragging, sm, sp = true, i.Position, target.Position end end)
	track(UIS.InputChanged:Connect(function(i)
		if dragging and moveIn(i) then
			local d = (i.Position - sm) / scaleObj.Scale
			target.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
		end
	end))
	track(UIS.InputEnded:Connect(function(i) if press(i) then dragging = false end end))
end

-- ================= root gui =================
local root
local function getRoot()
	if root and root.Parent then return root end
	local env = (getgenv and getgenv()) or _G
	if env.__MelowV2 then pcall(env.__MelowV2) end
	local gui = mk("ScreenGui", { Name = rnd(10), ResetOnSpawn = false, DisplayOrder = 999, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	local ok = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
	if not ok or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
	root = gui
	env.__MelowV2 = function() pcall(function() gui:Destroy() end) end
	return gui
end

-- ================= notifikasi (Warning = kotak merah + outline tebal + kotak abu) =================
local notifLayer, nOrder = nil, 0
local function getNotif()
	local r = getRoot()
	if notifLayer and notifLayer.Parent then return notifLayer end
	notifLayer = mk("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12), Size = UDim2.fromOffset(310, 600), BackgroundTransparency = 1, ZIndex = 500 }, r)
	mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Right }, notifLayer)
	return notifLayer
end
local function notify(c)
	c = type(c) == "string" and { Description = c } or c or {}
	local layer = getNotif()
	nOrder += 1
	local warn = (c.Type == "Warning")
	local h = c.Height or (warn and 92 or 66)
	local slot = mk("Frame", { LayoutOrder = nOrder, Size = UDim2.fromOffset(300, h), BackgroundTransparency = 1 }, layer)
	local card, box
	if warn then
		card = mk("ImageLabel", { Position = UDim2.fromOffset(330, 0), Size = UDim2.fromScale(1, 1), BackgroundColor3 = C(140, 20, 24), Image = A.NotifRed, ScaleType = Enum.ScaleType.Stretch }, slot)
		corner(card, 8)
		stroke(card, RED, 3, 0)
		box = mk("ImageLabel", { Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 1, -16), BackgroundColor3 = C(62, 62, 68), Image = A.NotifGray, ScaleType = Enum.ScaleType.Stretch }, card)
		corner(box, 6)
	else
		card = mk("Frame", { Position = UDim2.fromOffset(330, 0), Size = UDim2.fromScale(1, 1), BackgroundColor3 = C(14, 14, 32), BorderSizePixel = 0 }, slot)
		corner(card, 8)
		stroke(card, c.Color or BLUE, 2, 0)
		box = card
	end
	mk("TextLabel", { Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -20, 0, 20), BackgroundTransparency = 1, Text = tostring(c.Title or (warn and "Warning" or "Melow Hub")),
		Font = PIXEL, TextSize = 17, TextColor3 = warn and C(255, 95, 95) or CYAN, TextXAlignment = Enum.TextXAlignment.Left, TextStrokeTransparency = 0.5, ZIndex = 3 }, box)
	mk("TextLabel", { Position = UDim2.fromOffset(10, 27), Size = UDim2.new(1, -20, 1, -31), BackgroundTransparency = 1, Text = tostring(c.Description or c.Content or c.Text or ""),
		Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C(228, 228, 234), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true, ZIndex = 3 }, box)
	TS:Create(card, TweenInfo.new(0.45, Enum.EasingStyle.Quint), { Position = UDim2.fromOffset(0, 0) }):Play()
	task.delay(c.Duration or 4, function()
		if not card.Parent then return end
		TS:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Position = UDim2.fromOffset(340, 0) }):Play()
		task.wait(0.4)
		slot:Destroy()
	end)
end
function Melow:Notify(c) notify(c) end

-- ================= KEY SYSTEM (tetap, tidak bisa diubah dari luar) =================
local function keyValid(k)
	k = (tostring(k or ""):gsub("^%s*(.-)%s*$", "%1"))
	return k:sub(1, 10) == "MelowFree-" and #k >= 12
end

function Melow:CreateKeySystem(cfg)
	cfg = cfg or {}
	local r = getRoot()
	local KS, conns = {}, {}
	local function track(c) conns[#conns + 1] = c return c end
	local W, H = 640, 330
	local holder = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1 }, r)
	local fit = mk("UIScale", {}, holder)
	fitScale(fit, W, H)
	if workspace.CurrentCamera then track(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() fitScale(fit, W, H) end)) end

	local main = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, holder)
	corner(main, 16)
	grad(main, C(32, 24, 56), C(12, 14, 36), 45)
	mk("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = A.Background, ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.82 }, main)
	grad(stroke(main, WHITE, 2, 0.1), C(255, 150, 70), PURPLE, 45)
	draggable(main, holder, fit, track)

	mk("ImageLabel", { Position = UDim2.fromOffset(24, 20), Size = UDim2.fromOffset(60, 60), BackgroundTransparency = 1, Image = cfg.Icon or A.Icon, ScaleType = Enum.ScaleType.Fit }, main)
	local t1 = mk("TextLabel", { Position = UDim2.fromOffset(92, 24), Size = UDim2.fromOffset(280, 30), BackgroundTransparency = 1, Text = "MELOW HUB", Font = PIXEL, TextSize = 30,
		TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left }, main)
	grad(t1, CYAN, PINK, 0)
	mk("TextLabel", { Position = UDim2.fromOffset(92, 56), Size = UDim2.fromOffset(280, 20), BackgroundTransparency = 1, Text = cfg.Title or "Key System", Font = PIXEL, TextSize = 18,
		TextColor3 = CYAN, TextXAlignment = Enum.TextXAlignment.Left }, main)

	mk("TextLabel", { Position = UDim2.fromOffset(24, 104), Size = UDim2.fromOffset(200, 20), BackgroundTransparency = 1, Text = "License key", Font = Enum.Font.GothamMedium, TextSize = 14,
		TextColor3 = SUB, TextXAlignment = Enum.TextXAlignment.Left }, main)
	local inputF = mk("Frame", { Position = UDim2.fromOffset(24, 128), Size = UDim2.fromOffset(366, 46), BackgroundColor3 = C(12, 12, 30), BackgroundTransparency = 0.1, BorderSizePixel = 0 }, main)
	corner(inputF, 10)
	stroke(inputF, C(80, 96, 170), 2, 0.2)
	local box = mk("TextBox", { Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -32, 1, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = "[Enter Key Melow]",
		Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = TEXT, PlaceholderColor3 = SUB, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left }, inputF)

	local submit = mk("TextButton", { Position = UDim2.fromOffset(24, 186), Size = UDim2.fromOffset(176, 46), BackgroundColor3 = WHITE, BorderSizePixel = 0, Text = "Submit",
		Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = WHITE, AutoButtonColor = false }, main)
	corner(submit, 10)
	grad(submit, BLUE, PINK, 0)
	stroke(submit, C(200, 170, 255), 2, 0.3)
	local getkey = mk("TextButton", { Position = UDim2.fromOffset(214, 186), Size = UDim2.fromOffset(176, 46), BackgroundColor3 = C(26, 30, 56), BorderSizePixel = 0, Text = "Get a key",
		Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = TEXT, AutoButtonColor = false }, main)
	corner(getkey, 10)
	stroke(getkey, CYAN, 2, 0.35)

	-- welcome
	local av = mk("ImageLabel", { Position = UDim2.fromOffset(24, 258), Size = UDim2.fromOffset(52, 52), BackgroundColor3 = C(40, 40, 70), Image = "", BorderSizePixel = 0 }, main)
	corner(av, 26)
	stroke(av, C(120, 120, 160), 2, 0.3)
	task.spawn(function()
		local ok, img = pcall(function() return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
		if ok and img then av.Image = img end
	end)
	mk("TextLabel", { Position = UDim2.fromOffset(88, 262), Size = UDim2.fromOffset(280, 18), BackgroundTransparency = 1, Text = "Welcome Back", Font = Enum.Font.GothamMedium, TextSize = 14,
		TextColor3 = SUB, TextXAlignment = Enum.TextXAlignment.Left }, main)
	mk("TextLabel", { Position = UDim2.fromOffset(88, 282), Size = UDim2.fromOffset(290, 24), BackgroundTransparency = 1, Text = LP.DisplayName .. "!", Font = Enum.Font.GothamBold, TextSize = 19,
		TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, main)

	-- kanan
	mk("Frame", { Position = UDim2.fromOffset(410, 24), Size = UDim2.fromOffset(2, H - 48), BackgroundColor3 = C(90, 90, 130), BackgroundTransparency = 0.4, BorderSizePixel = 0 }, main)
	mk("TextLabel", { Position = UDim2.fromOffset(428, 24), Size = UDim2.fromOffset(120, 20), BackgroundTransparency = 1, Text = "Detected game", Font = Enum.Font.GothamMedium, TextSize = 14,
		TextColor3 = SUB, TextXAlignment = Enum.TextXAlignment.Left }, main)
	local function card(y, h)
		local f = mk("Frame", { Position = UDim2.fromOffset(428, y), Size = UDim2.fromOffset(188, h), BackgroundColor3 = WHITE, BackgroundTransparency = 0.92, BorderSizePixel = 0 }, main)
		corner(f, 10)
		stroke(f, C(130, 130, 190), 1, 0.55)
		return f
	end
	local gcard = card(48, 72)
	local gi = mk("ImageLabel", { Position = UDim2.fromOffset(10, 11), Size = UDim2.fromOffset(50, 50), BackgroundColor3 = C(30, 30, 40), Image = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=150&h=150", BorderSizePixel = 0 }, gcard)
	corner(gi, 8)
	local gname = "Unknown"
	task.spawn(function()
		local ok, info = pcall(function() return MPS:GetProductInfo(game.PlaceId) end)
		if ok and info and info.Name then gname = info.Name end
		if gcard.Parent then gcard.GameName.Text = gname end
	end)
	mk("TextLabel", { Name = "GameName", Position = UDim2.fromOffset(68, 10), Size = UDim2.fromOffset(112, 26), BackgroundTransparency = 1, Text = "...", Font = Enum.Font.GothamBold, TextSize = 14,
		TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, gcard)
	mk("TextLabel", { Position = UDim2.fromOffset(68, 38), Size = UDim2.fromOffset(112, 20), BackgroundTransparency = 1, Text = cfg.GameStatus or "Detected", Font = Enum.Font.GothamMedium, TextSize = 14,
		TextColor3 = C(130, 235, 170), TextXAlignment = Enum.TextXAlignment.Left }, gcard)

	local dcard = card(136, 108)
	mk("ImageLabel", { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(40, 40), BackgroundTransparency = 1, Image = A.Icon, ScaleType = Enum.ScaleType.Fit }, dcard)
	mk("TextLabel", { Position = UDim2.fromOffset(58, 8), Size = UDim2.fromOffset(124, 22), BackgroundTransparency = 1, Text = "Melow Hub", Font = Enum.Font.GothamBold, TextSize = 16,
		TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left }, dcard)
	mk("TextLabel", { Position = UDim2.fromOffset(58, 30), Size = UDim2.fromOffset(124, 18), BackgroundTransparency = 1, Text = "discord.gg/qEksRD44Sg", Font = Enum.Font.GothamMedium, TextSize = 10,
		TextColor3 = SUB, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, dcard)
	mk("Frame", { Position = UDim2.fromOffset(12, 58), Size = UDim2.fromOffset(164, 1), BackgroundColor3 = C(140, 140, 190), BackgroundTransparency = 0.5, BorderSizePixel = 0 }, dcard)
	local onl = mk("TextLabel", { Position = UDim2.fromOffset(12, 62), Size = UDim2.fromOffset(80, 22), BackgroundTransparency = 1, Text = "-", Font = Enum.Font.GothamBold, TextSize = 19,
		TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left }, dcard)
	local ofl = mk("TextLabel", { Position = UDim2.fromOffset(100, 62), Size = UDim2.fromOffset(80, 22), BackgroundTransparency = 1, Text = "-", Font = Enum.Font.GothamBold, TextSize = 19,
		TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left }, dcard)
	mk("TextLabel", { Position = UDim2.fromOffset(12, 84), Size = UDim2.fromOffset(80, 16), BackgroundTransparency = 1, Text = "● Online", Font = Enum.Font.GothamMedium, TextSize = 12,
		TextColor3 = C(90, 220, 120), TextXAlignment = Enum.TextXAlignment.Left }, dcard)
	mk("TextLabel", { Position = UDim2.fromOffset(100, 84), Size = UDim2.fromOffset(80, 16), BackgroundTransparency = 1, Text = "● Offline", Font = Enum.Font.GothamMedium, TextSize = 12,
		TextColor3 = C(150, 150, 165), TextXAlignment = Enum.TextXAlignment.Left }, dcard)
	task.spawn(function() -- hitung online/offline dari invite discord (gagal = tetap "-")
		local ok, data = pcall(function()
			return HttpService:JSONDecode(game:HttpGet("https://discord.com/api/v9/invites/qEksRD44Sg?with_counts=true"))
		end)
		if ok and type(data) == "table" and data.approximate_member_count and data.approximate_presence_count and onl.Parent then
			onl.Text = commas(data.approximate_presence_count)
			ofl.Text = commas(math.max(data.approximate_member_count - data.approximate_presence_count, 0))
		end
	end)

	local icard = mk("TextButton", { Position = UDim2.fromOffset(428, 258), Size = UDim2.fromOffset(188, 54), BackgroundColor3 = WHITE, BackgroundTransparency = 0.92, BorderSizePixel = 0,
		Text = "", AutoButtonColor = false }, main)
	corner(icard, 10)
	stroke(icard, C(130, 130, 190), 1, 0.55)
	mk("TextLabel", { Position = UDim2.fromOffset(14, 8), Size = UDim2.fromOffset(160, 20), BackgroundTransparency = 1, Text = "Information", Font = Enum.Font.GothamBold, TextSize = 16,
		TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left }, icard)
	mk("TextLabel", { Position = UDim2.fromOffset(14, 28), Size = UDim2.fromOffset(160, 18), BackgroundTransparency = 1, Text = "Tap to view", Font = Enum.Font.GothamMedium, TextSize = 13,
		TextColor3 = SUB, TextXAlignment = Enum.TextXAlignment.Left }, icard)

	local close = mk("TextButton", { Position = UDim2.fromOffset(W - 40, 14), Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 1, Text = "X", Font = PIXEL, TextSize = 20, TextColor3 = SUB, AutoButtonColor = false }, main)

	function KS:GetText() return box.Text end
	function KS:Notify(c) notify(c) end
	function KS:Destroy()
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		holder:Destroy()
	end

	close.Activated:Connect(function() KS:Destroy() end)
	icard.Activated:Connect(function()
		notify({ Title = "Information", Description = "Masuk Discord Melow Hub untuk mendapatkan key. Tombol Get a key menyalin link Discord.", Duration = 5 })
	end)
	getkey.Activated:Connect(function()
		local ok = false
		if setclipboard then ok = pcall(setclipboard, DISCORD) end
		notify({ Title = ok and "Link disalin" or "Discord", Description = DISCORD, Duration = 5 })
	end)
	local busy = false
	submit.Activated:Connect(function()
		if busy then return end
		if keyValid(box.Text) then
			busy = true
			notify({ Title = "Key valid", Description = "Selamat datang di Melow Hub!", Duration = 3, Color = C(90, 220, 120) })
			KS:Destroy()
			local cb = cfg.OnSuccess or cfg.Callback
			if cb then task.spawn(cb) end
		else
			notify({ Title = "Invalid key!", Description = "Key salah. Ambil key di Discord Melow Hub.", Duration = 3, Color = RED })
		end
	end)
	fit.Scale = fit.Scale * 0.92
	TS:Create(fit, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = fit.Scale / 0.92 }):Play()
	return KS
end

-- ================= WINDOW =================
function Melow:CreateWindow(cfg)
	cfg = cfg or {}
	local r = getRoot()
	local size = cfg.Size or Vector2.new(520, 320)
	if typeof(size) == "UDim2" then size = Vector2.new(size.X.Offset, size.Y.Offset) end
	local SW, GAP = 172, 8
	local totalW = SW + GAP + size.X
	local Win = { Flags = {}, Elements = {} }
	local conns = {}
	local function track(c) conns[#conns + 1] = c return c end
	local title = cfg.Title or "Melow Hub"
	local iconId = cfg.Icon or A.Icon

	local holder = mk("Frame", { Name = "MelowWindow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(totalW, size.Y), BackgroundTransparency = 1 }, r)
	local fit = mk("UIScale", {}, holder)
	fitScale(fit, totalW, size.Y)
	if workspace.CurrentCamera then track(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() fitScale(fit, totalW, size.Y) end)) end

	-- sidebar credit
	local side = mk("Frame", { Size = UDim2.fromOffset(SW, size.Y), BackgroundColor3 = C(10, 10, 24), BackgroundTransparency = 0.05, BorderSizePixel = 0, ZIndex = 1 }, holder)
	corner(side, 8)
	grad(stroke(side, WHITE, 3, 0), BLUE, PINK, 45)
	studs(side, PURPLE, 0.9, 8)
	mk("ImageLabel", { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(40, 40), BackgroundTransparency = 1, Image = iconId, ScaleType = Enum.ScaleType.Fit, ZIndex = 2 }, side)
	local st = mk("TextLabel", { Position = UDim2.fromOffset(54, 8), Size = UDim2.fromOffset(SW - 60, 40), BackgroundTransparency = 1, Text = "MELOW\nHUB", Font = PIXEL, TextSize = 17,
		TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2 }, side)
	grad(st, CYAN, PINK, 0)
	local gameName = cfg.Game
	if not gameName then
		local ok, info = pcall(function() return MPS:GetProductInfo(game.PlaceId) end)
		gameName = (ok and info and info.Name) or "Unknown"
	end
	local lab = '<font color="#7fb2ff">'
	local lines = {
		lab .. "Developer:</font> " .. esc(cfg.Developer or "Ardy Kurniawan"),
		lab .. "UI:</font> " .. esc(cfg.UI or "Make"),
		lab .. "Game:</font> " .. esc(gameName),
		lab .. "Version Script:</font> " .. esc(cfg.Version or "v1.0.0"),
		"",
		'<font color="#ff8de0">What News?:</font>',
	}
	local colors = { ["+"] = "#5aff82", ["-"] = "#ff5a5a", ["\\"] = "#ffd24f" }
	local news = cfg.News or { { "+", "Add Farming" }, { "-", "Script Detect" }, { "\\", "Fixed Farming Level" } }
	for _, n in ipairs(news) do
		lines[#lines + 1] = '<font color="' .. (colors[n[1]] or "#ffffff") .. '">[ ' .. esc(n[1]) .. " ]</font> " .. esc(n[2])
	end
	mk("TextLabel", { Position = UDim2.fromOffset(10, 58), Size = UDim2.new(1, -20, 1, -66), BackgroundTransparency = 1, Text = table.concat(lines, "\n"), RichText = true,
		Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = TEXT, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, ZIndex = 2 }, side)

	-- main
	local main = mk("Frame", { Position = UDim2.fromOffset(SW + GAP, 0), Size = UDim2.fromOffset(size.X, size.Y), BackgroundColor3 = C(8, 8, 20), BorderSizePixel = 0, ZIndex = 1 }, holder)
	corner(main, 8)
	grad(stroke(main, WHITE, 3, 0), BLUE, PURPLE, 45)
	local bg = mk("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = A.Background, ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.3, ZIndex = 1 }, main)
	corner(bg, 8)
	local shade = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C(0, 0, 0), BackgroundTransparency = 0.5, BorderSizePixel = 0, ZIndex = 1 }, main)
	corner(shade, 8)

	local bar = mk("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C(95, 50, 190), BorderSizePixel = 0, ZIndex = 5, Active = true }, main)
	corner(bar, 8)
	studs(bar, C(200, 160, 255), 0.72, 8)
	mk("Frame", { Position = UDim2.new(0, 0, 1, -2), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = BLUE, BorderSizePixel = 0, ZIndex = 6 }, bar)
	mk("ImageLabel", { Position = UDim2.fromOffset(8, 5), Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1, Image = iconId, ScaleType = Enum.ScaleType.Fit, ZIndex = 7 }, bar)
	local tl = mk("TextLabel", { Position = UDim2.fromOffset(38, 0), Size = UDim2.fromOffset(170, 34), BackgroundTransparency = 1, Text = title:upper(), Font = PIXEL, TextSize = 20,
		TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left, TextStrokeTransparency = 0.4, ZIndex = 7 }, bar)
	grad(tl, CYAN, PINK, 0)
	local tabLbl = mk("TextLabel", { Position = UDim2.fromOffset(190, 0), Size = UDim2.new(1, -270, 0, 34), BackgroundTransparency = 1, Text = "", Font = PIXEL, TextSize = 14,
		TextColor3 = C(220, 214, 255), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7 }, bar)
	local closeBtn = mk("TextButton", { Position = UDim2.new(1, -32, 0, 5), Size = UDim2.fromOffset(26, 24), BackgroundColor3 = RED, BorderSizePixel = 0, Text = "X", Font = PIXEL, TextSize = 16,
		TextColor3 = WHITE, AutoButtonColor = false, ZIndex = 7 }, bar)
	corner(closeBtn, 4)
	stroke(closeBtn, WHITE, 2, 0.3)
	local menuBtn = mk("TextButton", { Position = UDim2.new(1, -64, 0, 5), Size = UDim2.fromOffset(26, 24), BackgroundColor3 = BLUE, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 7 }, bar)
	corner(menuBtn, 4)
	stroke(menuBtn, WHITE, 2, 0.3)
	mk("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, Image = A.Menu, ZIndex = 8 }, menuBtn)

	local content = mk("Frame", { Position = UDim2.fromOffset(8, 42), Size = UDim2.new(1, -16, 1, -50), BackgroundTransparency = 1, ZIndex = 3 }, main)
	draggable(bar, holder, fit, track)

	-- popup layer
	local popLayer = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 100 }, main)
	local currentPop
	local function closePopup()
		if currentPop then
			local p = currentPop
			currentPop = nil
			p:Destroy()
		end
		popLayer.Visible = false
	end
	popLayer.Activated:Connect(closePopup)
	local function openPopup(anchor, w, h, build)
		closePopup()
		local ap = (anchor.AbsolutePosition - popLayer.AbsolutePosition) / fit.Scale
		local as = anchor.AbsoluteSize / fit.Scale
		local x = math.clamp(ap.X + as.X - w, 4, size.X - w - 4)
		local y = ap.Y + as.Y + 4
		if y + h > size.Y - 4 then y = math.max(4, ap.Y - h - 4) end
		popLayer.Visible = true
		local p = mk("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 0), BackgroundColor3 = C(12, 12, 30), BorderSizePixel = 0, ClipsDescendants = true }, popLayer)
		corner(p, 8)
		stroke(p, BLUE, 2, 0.1)
		TS:Create(p, TweenInfo.new(0.18, Enum.EasingStyle.Quint), { Size = UDim2.fromOffset(w, h) }):Play()
		currentPop = p
		build(p, w, h)
		return p
	end

	-- tabs
	local tabs, active = {}, nil
	local function selectTab(t)
		closePopup()
		active = t
		for _, x in ipairs(tabs) do
			local on = (x == t)
			x.on = on
			x.cols.Left.Visible = on
			x.cols.Right.Visible = on and x.rightCount > 0
		end
		tabLbl.Text = "> " .. t.name:upper()
	end
	local MENUCOL = { C(60, 120, 255), C(255, 130, 40), C(150, 70, 230), C(235, 195, 40) }
	menuBtn.Activated:Connect(function()
		if currentPop then closePopup() return end
		local n = #tabs
		if n == 0 then return end
		local h = math.min(n * 32 + 8, size.Y - 60)
		openPopup(menuBtn, 160, h, function(p)
			local sc = mk("ScrollingFrame", { Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
				AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new() }, p)
			mk("UIListLayout", { Padding = UDim.new(0, 4) }, sc)
			for i, t in ipairs(tabs) do
				local b = mk("TextButton", { Size = UDim2.new(1, -6, 0, 28), BackgroundColor3 = MENUCOL[(i - 1) % #MENUCOL + 1], BorderSizePixel = 0, Text = t.name, Font = PIXEL, TextSize = 16,
					TextColor3 = WHITE, TextStrokeTransparency = 0.3, AutoButtonColor = false, ZIndex = 2 }, sc)
				corner(b, 5)
				stroke(b, WHITE, 2, t == active and 0 or 0.6)
				studs(b, WHITE, 0.8, 5)
				b.Activated:Connect(function() selectTab(t) end)
			end
		end)
	end)

	-- ================= elemen =================
	local adders = {}
	adders.__index = adders

	local function colOf(self, cfg2)
		local tab = self.tab
		local sideName = (cfg2 and cfg2.Side) or self.Side or "Left"
		if sideName ~= "Right" then sideName = "Left" end
		if sideName == "Right" then tab.rightCount += 1 end
		tab.layout()
		local col = tab.cols[sideName]
		col:SetAttribute("n", (col:GetAttribute("n") or 0) + 1)
		return col, col:GetAttribute("n")
	end
	local function newRow(self, cfg2, h)
		local col, n = colOf(self, cfg2)
		local f = mk("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = ROW, BackgroundTransparency = 0.2, BorderSizePixel = 0, LayoutOrder = n }, col)
		corner(f, 6)
		stroke(f, C(70, 100, 220), 1, 0.55)
		return f, col
	end
	local function register(cfg2, obj)
		table.insert(Win.Elements, obj)
		if cfg2.Flag then Win.Flags[cfg2.Flag] = obj end
		return obj
	end
	local function ttl(cfg2, d) return cfg2.Title or cfg2.Name or cfg2.Text or d end
	local function txt(parent, props)
		local d = { BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = TEXT, TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0 }
		for k, v in pairs(props) do d[k] = v end
		return mk("TextLabel", d, parent)
	end

	function adders:CreateGroup(cfg2)
		cfg2 = type(cfg2) == "string" and { Title = cfg2 } or cfg2 or {}
		local g = setmetatable({ tab = self.tab, Side = cfg2.Side or self.Side or "Left" }, adders)
		local col, n = colOf(g, { Side = g.Side })
		local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = n }, col)
		local t = txt(f, { Size = UDim2.new(1, 0, 0, 22), Text = ttl(cfg2, "Group"):upper(), Font = PIXEL, TextSize = 17, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Center })
		grad(t, CYAN, PINK, 0)
		local line = mk("Frame", { Position = UDim2.new(0, 4, 1, -4), Size = UDim2.new(1, -8, 0, 2), BorderSizePixel = 0, BackgroundColor3 = WHITE }, f)
		grad(line, BLUE, PINK, 0)
		return g
	end
	adders.CreateSection = adders.CreateGroup

	function adders:CreateLabel(cfg2)
		cfg2 = type(cfg2) == "string" and { Text = cfg2 } or cfg2 or {}
		local f = newRow(self, cfg2, 28)
		local l = txt(f, { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), Text = ttl(cfg2, "Label"), TextTruncate = Enum.TextTruncate.AtEnd })
		local o = {}
		function o:Set(t) l.Text = tostring(t) end
		return o
	end
	function adders:CreateParagraph(cfg2)
		cfg2 = cfg2 or {}
		local col, n = colOf(self, cfg2)
		local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = ROW, BackgroundTransparency = 0.2, BorderSizePixel = 0, LayoutOrder = n }, col)
		corner(f, 6)
		stroke(f, C(70, 100, 220), 1, 0.55)
		mk("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, f)
		mk("UIListLayout", { Padding = UDim.new(0, 3) }, f)
		local a = txt(f, { Size = UDim2.new(1, 0, 0, 18), Text = cfg2.Title or "", Font = PIXEL, TextSize = 16, LayoutOrder = 1 })
		local b = txt(f, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = cfg2.Description or cfg2.Content or "", TextColor3 = SUB, TextSize = 12,
			TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2 })
		local o = {}
		function o:Set(x, y) if y ~= nil then a.Text, b.Text = tostring(x), tostring(y) else b.Text = tostring(x) end end
		return o
	end

	function adders:CreateButton(cfg2)
		cfg2 = cfg2 or {}
		local f = newRow(self, cfg2, 34)
		local b = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = ttl(cfg2, "Button"), Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = TEXT, AutoButtonColor = false }, f)
		local flash = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0 }, f)
		corner(flash, 6)
		b.Activated:Connect(function()
			flash.BackgroundTransparency = 0.8
			TS:Create(flash, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
			if cfg2.Callback then task.spawn(cfg2.Callback) end
		end)
		local o = {}
		function o:SetText(t) b.Text = tostring(t) end
		return register(cfg2, o)
	end

	function adders:CreateToggle(cfg2)
		cfg2 = cfg2 or {}
		local f = newRow(self, cfg2, 36)
		txt(f, { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -66, 1, 0), Text = ttl(cfg2, "Toggle"), TextTruncate = Enum.TextTruncate.AtEnd })
		local sw = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(40, 20), Text = "", AutoButtonColor = false, BackgroundColor3 = OFF, BorderSizePixel = 0 }, f)
		corner(sw, 10)
		local knob = mk("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, sw)
		corner(knob, 8)
		local o = { Value = cfg2.Default and true or false }
		local function paint()
			TS:Create(sw, TweenInfo.new(0.2), { BackgroundColor3 = o.Value and PURPLE or OFF }):Play()
			TS:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Quint), { Position = o.Value and UDim2.new(0, 22, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) }):Play()
		end
		paint()
		function o:Set(v, silent) v = v and true or false if v == o.Value then return end o.Value = v paint() if not silent and cfg2.Callback then task.spawn(cfg2.Callback, v) end end
		function o:Get() return o.Value end
		sw.Activated:Connect(function() o:Set(not o.Value) end)
		if o.Value and cfg2.Callback then task.spawn(cfg2.Callback, true) end
		return register(cfg2, o)
	end

	function adders:CreateSlider(cfg2)
		cfg2 = cfg2 or {}
		local min, max, inc = cfg2.Min or 0, cfg2.Max or 100, cfg2.Increment or 1
		local f, col = newRow(self, cfg2, 52)
		txt(f, { Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -86, 0, 22), Text = ttl(cfg2, "Slider"), TextTruncate = Enum.TextTruncate.AtEnd })
		local val = txt(f, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 4), Size = UDim2.fromOffset(70, 22), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = SUB })
		local hit = mk("TextButton", { Position = UDim2.fromOffset(10, 28), Size = UDim2.new(1, -20, 0, 20), BackgroundTransparency = 1, Text = "" }, f)
		local tr = mk("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = OFF, BorderSizePixel = 0 }, hit)
		corner(tr, 3)
		local fill = mk("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, tr)
		corner(fill, 3)
		grad(fill, BLUE, PINK, 0)
		local knob = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(12, 18), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, tr)
		corner(knob, 4)
		local o = { Value = math.clamp(cfg2.Default or min, min, max) }
		local dec = inc < 1 and (inc < 0.1 and 2 or 1) or 0
		local function render()
			local p = (o.Value - min) / math.max(max - min, 1e-9)
			fill.Size = UDim2.fromScale(p, 1)
			knob.Position = UDim2.fromScale(p, 0.5)
			val.Text = string.format("%." .. dec .. "f", o.Value) .. (cfg2.Suffix or "")
		end
		render()
		function o:Set(v, silent)
			v = math.clamp(min + math.floor((v - min) / inc + 0.5) * inc, min, max)
			if math.abs(v - o.Value) < 1e-9 then return end
			o.Value = v render()
			if not silent and cfg2.Callback then task.spawn(cfg2.Callback, v) end
		end
		function o:Get() return o.Value end
		local drag = false
		local function from(i) local w = tr.AbsoluteSize.X if w > 0 then o:Set(min + math.clamp((i.Position.X - tr.AbsolutePosition.X) / w, 0, 1) * (max - min)) end end
		hit.InputBegan:Connect(function(i) if press(i) then drag = true col.ScrollingEnabled = false from(i) end end)
		track(UIS.InputChanged:Connect(function(i) if drag and moveIn(i) then from(i) end end))
		track(UIS.InputEnded:Connect(function(i) if drag and press(i) then drag = false col.ScrollingEnabled = true end end))
		return register(cfg2, o)
	end

	local function boxFor(f)
		local b = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0.52, 0, 0, 26), BackgroundColor3 = C(10, 10, 26), BorderSizePixel = 0, Text = "", AutoButtonColor = false }, f)
		corner(b, 6)
		stroke(b, C(80, 110, 230), 1, 0.3)
		local shown = txt(b, { Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -26, 1, 0), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd })
		txt(b, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(14, 14), Text = "v", TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = SUB })
		return b, shown
	end
	local function listPopup(b, options, isSel, onPick, multi)
		local h = math.max(math.min(#options * 30 + 8, 190), 40)
		openPopup(b, math.max(b.AbsoluteSize.X / fit.Scale, 130), h, function(p)
			local sc = mk("ScrollingFrame", { Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
				AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new() }, p)
			mk("UIListLayout", { Padding = UDim.new(0, 4) }, sc)
			local items = {}
			local function mark() for o, it in pairs(items) do local on = isSel(o) it.b.BackgroundTransparency = on and 0.15 or 0.75 it.c.Visible = on end end
			for _, o in ipairs(options) do
				local ib = mk("TextButton", { Size = UDim2.new(1, -4, 0, 26), BackgroundColor3 = PURPLE, BackgroundTransparency = 0.75, BorderSizePixel = 0, Text = "", AutoButtonColor = false }, sc)
				corner(ib, 6)
				txt(ib, { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -32, 1, 0), Text = tostring(o), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd })
				local c = txt(ib, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(14, 14), Text = "*", Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Center })
				items[o] = { b = ib, c = c }
				ib.Activated:Connect(function() onPick(o) mark() if not multi then closePopup() end end)
			end
			mark()
		end)
	end

	function adders:CreateDropdown(cfg2)
		cfg2 = cfg2 or {}
		local f = newRow(self, cfg2, 38)
		txt(f, { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0.45, -10, 1, 0), Text = ttl(cfg2, "Dropdown"), TextTruncate = Enum.TextTruncate.AtEnd })
		local b, shown = boxFor(f)
		local o = { Value = cfg2.Default, Options = cfg2.Options or cfg2.Values or {} }
		local function label() shown.Text = o.Value ~= nil and tostring(o.Value) or (cfg2.Placeholder or "Pilih...") end
		label()
		function o:Set(v, silent) o.Value = v label() if not silent and cfg2.Callback then task.spawn(cfg2.Callback, v) end end
		function o:Get() return o.Value end
		function o:Refresh(list, keep) o.Options = list if not keep then o:Set(nil, true) end end
		b.Activated:Connect(function() listPopup(b, o.Options, function(x) return x == o.Value end, function(x) o:Set(x) end, false) end)
		return register(cfg2, o)
	end

	function adders:CreateMultiDropdown(cfg2)
		cfg2 = cfg2 or {}
		local f = newRow(self, cfg2, 38)
		txt(f, { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0.45, -10, 1, 0), Text = ttl(cfg2, "Multi Dropdown"), TextTruncate = Enum.TextTruncate.AtEnd })
		local b, shown = boxFor(f)
		local sel = {}
		for _, v in ipairs(cfg2.Default or {}) do sel[v] = true end
		local o = { Options = cfg2.Options or cfg2.Values or {} }
		local function list() local l = {} for _, op in ipairs(o.Options) do if sel[op] then l[#l + 1] = op end end return l end
		local function refresh()
			local l = list()
			o.Value = l
			shown.Text = #l == 0 and (cfg2.Placeholder or "Pilih...") or (#l <= 2 and table.concat(l, ", ") or (l[1] .. ", " .. l[2] .. " +" .. (#l - 2)))
		end
		refresh()
		function o:Get() return list() end
		function o:Set(l, silent) sel = {} for _, v in ipairs(l or {}) do sel[v] = true end refresh() if not silent and cfg2.Callback then task.spawn(cfg2.Callback, list()) end end
		function o:Refresh(nl) o.Options = nl refresh() end
		b.Activated:Connect(function()
			listPopup(b, o.Options, function(x) return sel[x] == true end, function(x) sel[x] = (not sel[x]) or nil refresh() if cfg2.Callback then task.spawn(cfg2.Callback, list()) end end, true)
		end)
		return register(cfg2, o)
	end

	function adders:CreateInput(cfg2)
		cfg2 = cfg2 or {}
		local f = newRow(self, cfg2, 38)
		txt(f, { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0.42, -10, 1, 0), Text = ttl(cfg2, "Input"), TextTruncate = Enum.TextTruncate.AtEnd })
		local tb = mk("TextBox", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0.55, 0, 0, 26), BackgroundColor3 = C(10, 10, 26), Text = tostring(cfg2.Default or ""),
			PlaceholderText = cfg2.Placeholder or "Ketik...", PlaceholderColor3 = SUB, TextColor3 = TEXT, Font = Enum.Font.GothamMedium, TextSize = 12, ClearTextOnFocus = false, ClipsDescendants = true,
			TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0 }, f)
		corner(tb, 6)
		stroke(tb, C(80, 110, 230), 1, 0.3)
		mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, tb)
		local o = { Value = tb.Text }
		function o:Set(v, silent) tb.Text = tostring(v) o.Value = tb.Text if not silent and cfg2.Callback then task.spawn(cfg2.Callback, tb.Text) end end
		function o:Get() return tb.Text end
		tb.FocusLost:Connect(function(enter)
			if cfg2.Numeric then local n = tonumber(tb.Text) tb.Text = n and tostring(n) or "" end
			o.Value = tb.Text
			if cfg2.Callback then task.spawn(cfg2.Callback, tb.Text, enter) end
		end)
		return register(cfg2, o)
	end

	function adders:CreateKeybind(cfg2)
		cfg2 = cfg2 or {}
		local f = newRow(self, cfg2, 38)
		txt(f, { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0.55, -10, 1, 0), Text = ttl(cfg2, "Keybind"), TextTruncate = Enum.TextTruncate.AtEnd })
		local b, shown = boxFor(f)
		b.Size = UDim2.fromOffset(90, 26)
		shown.TextXAlignment = Enum.TextXAlignment.Center
		shown.Size = UDim2.new(1, -10, 1, 0)
		local o, binding = { Value = cfg2.Default }, false
		local function label() shown.Text = binding and "..." or (o.Value and o.Value.Name or "None") end
		label()
		function o:Set(k) o.Value = k label() end
		function o:Get() return o.Value end
		b.Activated:Connect(function() binding = true label() end)
		track(UIS.InputBegan:Connect(function(i, gp)
			if binding and i.UserInputType == Enum.UserInputType.Keyboard then
				binding = false
				o.Value = (i.KeyCode ~= Enum.KeyCode.Escape) and i.KeyCode or nil
				label()
			elseif not gp and not binding and o.Value and i.KeyCode == o.Value then
				if cfg2.Callback then task.spawn(cfg2.Callback, o.Value) end
			end
		end))
		return register(cfg2, o)
	end

	function adders:CreateColorPicker(cfg2)
		cfg2 = cfg2 or {}
		local f = newRow(self, cfg2, 38)
		txt(f, { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -60, 1, 0), Text = ttl(cfg2, "Color"), TextTruncate = Enum.TextTruncate.AtEnd })
		local sw = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(34, 22), Text = "", AutoButtonColor = false, BorderSizePixel = 0 }, f)
		corner(sw, 6)
		stroke(sw, WHITE, 1, 0.4)
		local o = { Value = cfg2.Default or C(255, 255, 255) }
		local h, s, v = o.Value:ToHSV()
		sw.BackgroundColor3 = o.Value
		local function apply() o.Value = Color3.fromHSV(h, s, v) sw.BackgroundColor3 = o.Value if cfg2.Callback then task.spawn(cfg2.Callback, o.Value) end end
		function o:Set(c, silent) o.Value = c h, s, v = c:ToHSV() sw.BackgroundColor3 = c if not silent and cfg2.Callback then task.spawn(cfg2.Callback, c) end end
		function o:Get() return o.Value end
		sw.Activated:Connect(function()
			openPopup(sw, 190, 118, function(p)
				local names, vals = { "H", "S", "V" }, { h, s, v }
				for idx = 1, 3 do
					local y = 10 + (idx - 1) * 34
					txt(p, { Position = UDim2.fromOffset(10, y), Size = UDim2.fromOffset(14, 22), Text = names[idx], Font = Enum.Font.GothamBold })
					local tr = mk("TextButton", { Position = UDim2.fromOffset(30, y), Size = UDim2.new(1, -44, 0, 22), BackgroundColor3 = OFF, BorderSizePixel = 0, Text = "", AutoButtonColor = false }, p)
					corner(tr, 6)
					local kn = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(vals[idx], 0.5), Size = UDim2.fromOffset(10, 26), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, tr)
					corner(kn, 4)
					local function setv(i2)
						local p2 = math.clamp((i2.Position.X - tr.AbsolutePosition.X) / math.max(tr.AbsoluteSize.X, 1), 0, 1)
						kn.Position = UDim2.fromScale(p2, 0.5)
						if idx == 1 then h = p2 elseif idx == 2 then s = p2 else v = p2 end
						apply()
					end
					local dr = false
					tr.InputBegan:Connect(function(i2) if press(i2) then dr = true setv(i2) end end)
					track(UIS.InputChanged:Connect(function(i2) if dr and moveIn(i2) then setv(i2) end end))
					track(UIS.InputEnded:Connect(function(i2) if press(i2) then dr = false end end))
				end
			end)
		end)
		return register(cfg2, o)
	end

	-- ================= tab =================
	function Win:CreateTab(c)
		c = type(c) == "string" and { Title = c } or c or {}
		local tab = { name = c.Title or c.Name or "Tab", cols = {}, rightCount = 0, Side = "Left" }
		tab.tab = tab
		for _, sd in ipairs({ "Left", "Right" }) do
			local col = mk("ScrollingFrame", { BackgroundColor3 = C(0, 0, 0), BackgroundTransparency = 0.4, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = BLUE,
				AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false }, content)
			corner(col, 6)
			stroke(col, C(50, 70, 150), 1, 0.3)
			mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, col)
			mk("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 10) }, col)
			tab.cols[sd] = col
		end
		function tab.layout()
			local two = tab.rightCount > 0
			tab.cols.Left.Position = UDim2.fromOffset(0, 0)
			tab.cols.Left.Size = two and UDim2.new(0.5, -4, 1, 0) or UDim2.fromScale(1, 1)
			tab.cols.Right.Position = UDim2.new(0.5, 4, 0, 0)
			tab.cols.Right.Size = UDim2.new(0.5, -4, 1, 0)
			if tab.on then tab.cols.Right.Visible = two end
		end
		tab.layout()
		setmetatable(tab, adders)
		tabs[#tabs + 1] = tab
		if #tabs == 1 then selectTab(tab) end
		function tab:Select() selectTab(tab) end
		return tab
	end

	-- ================= floating icon (kotak ungu studs) =================
	local iconBtn = mk("TextButton", { Name = "MelowIcon", Position = UDim2.new(0, 16, 0.5, -30), Size = UDim2.fromOffset(cfg.IconSize or 60, cfg.IconSize or 60), BackgroundColor3 = C(120, 60, 220),
		BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 50 }, r)
	corner(iconBtn, 10)
	stroke(iconBtn, C(200, 160, 255), 2, 0.15)
	studs(iconBtn, C(210, 180, 255), 0.55, 10)
	local iconImg = mk("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.8, 0.8), BackgroundTransparency = 1, Image = iconId,
		ScaleType = Enum.ScaleType.Fit, ZIndex = 51 }, iconBtn)
	local iscale = mk("UIScale", {}, iconBtn)

	local visible = true
	function Win:Show() visible = true holder.Visible = true end
	function Win:Hide() visible = false closePopup() holder.Visible = false end
	function Win:Toggle() if visible then Win:Hide() else Win:Show() end end
	function Win:SetTitle(t) tl.Text = tostring(t):upper() end
	function Win:Notify(c) notify(c) end
	closeBtn.Activated:Connect(function() Win:Hide() end)

	do
		local dragging, moved, sm, sp
		iconBtn.InputBegan:Connect(function(i)
			if press(i) then dragging, moved, sm, sp = true, false, i.Position, iconBtn.Position TS:Create(iscale, TweenInfo.new(0.1), { Scale = 0.92 }):Play() end
		end)
		track(UIS.InputChanged:Connect(function(i)
			if dragging and moveIn(i) then
				local d = i.Position - sm
				if d.Magnitude > 6 then moved = true end
				if moved then iconBtn.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y) end
			end
		end))
		track(UIS.InputEnded:Connect(function(i)
			if dragging and press(i) then
				dragging = false
				TS:Create(iscale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
				if not moved then Win:Toggle() end
			end
		end))
	end
	local key = cfg.ToggleKey or Enum.KeyCode.RightShift
	track(UIS.InputBegan:Connect(function(i, gp) if not gp and i.KeyCode == key then Win:Toggle() end end))

	-- ================= config =================
	function Win:SaveConfig(name)
		name = (name or cfg.ConfigName or "MelowHub") .. ".json"
		local data = {}
		for flag, el in pairs(Win.Flags) do
			local v = el.Get and el:Get()
			if typeof(v) == "Color3" then v = { __c = { v.R, v.G, v.B } } elseif typeof(v) == "EnumItem" then v = { __k = v.Name } end
			if v ~= nil then data[flag] = v end
		end
		if writefile then pcall(writefile, name, HttpService:JSONEncode(data)) return true end
		return false
	end
	function Win:LoadConfig(name)
		name = (name or cfg.ConfigName or "MelowHub") .. ".json"
		if not (isfile and readfile and isfile(name)) then return false end
		local ok, data = pcall(function() return HttpService:JSONDecode(readfile(name)) end)
		if not ok or type(data) ~= "table" then return false end
		for flag, v in pairs(data) do
			local el = Win.Flags[flag]
			if el and el.Set then
				if type(v) == "table" and v.__c then v = Color3.new(v.__c[1], v.__c[2], v.__c[3]) elseif type(v) == "table" and v.__k then v = Enum.KeyCode[v.__k] end
				pcall(el.Set, el, v)
			end
		end
		return true
	end

	function Win:Destroy()
		closePopup()
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		holder:Destroy()
		iconBtn:Destroy()
	end

	-- peringatan otomatis
	if cfg.Warning ~= false then
		task.delay(0.6, function()
			notify({ Type = "Warning", Title = "Warning", Description = cfg.WarningText or "This Script 100% Using Ai And Not 100 Work", Duration = 7 })
		end)
	end
	return Win
end

return Melow
