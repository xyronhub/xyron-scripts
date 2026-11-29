-- PACKET LAGGER SUNBURN  (Black GUI style) + CFrame Walk
-- Black Hub GUI kept + fixed CFrame Walk toggle
-- Packet logic updated to Rosa style (payload created once)

local Players      = game:GetService("Players")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RS           = game:GetService("ReplicatedStorage")
local HttpService  = game:GetService("HttpService")
local RunService   = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local LP = Players.LocalPlayer
local pg = LP:WaitForChild("PlayerGui")
local player = LP

local CONFIG_FILE = "PacketLaggerSunburn_Black_Config.json"

-- ============================================================
-- SFX
-- ============================================================
local sfxFolder = Instance.new("Folder")
sfxFolder.Name = "PacketLaggerSunburnSFX"
sfxFolder.Parent = SoundService

local function makeSfx(name, id, vol, pitch)
	local s = Instance.new("Sound")
	s.Name = name
	s.SoundId = "rbxassetid://" .. tostring(id)
	s.Volume = vol or 0.5
	s.PlaybackSpeed = pitch or 1
	s.Parent = sfxFolder
	return s
end

local SFX = {
	Click   = makeSfx("Click",   9114282417, 0.35, 1.0),
	Hover   = makeSfx("Hover",   9114294822, 0.15, 1.4),
	Start   = makeSfx("Start",   9114300981, 0.55, 0.9),
	Stop    = makeSfx("Stop",    9114303932, 0.45, 0.75),
	Toggle  = makeSfx("Toggle",  9114307441, 0.40, 1.2),
	Keybind = makeSfx("Keybind", 9114310303, 0.40, 1.6),
	Saved   = makeSfx("Saved",   9114313755, 0.40, 1.3),
	Error   = makeSfx("Error",   9114316718, 0.40, 0.6),
}

local function playSfx(name)
	local s = SFX[name]
	if not s then return end
	s:Stop()
	s:Play()
end

local function tw(o, p, t, e)
	TweenService:Create(o, TweenInfo.new(t or 0.12, e or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p):Play()
end

-- ============================================================
-- FPS / PING
-- ============================================================
local fps, ping = 60, 0
local fF, lT = 0, tick()
RunService.RenderStepped:Connect(function()
	fF = fF + 1
	local n = tick()
	if n - lT >= 1 then
		fps = math.floor(fF / (n - lT))
		fF, lT = 0, n
		pcall(function()
			local p = LP:GetNetworkPing()
			if p and p > 0 then
				ping = math.floor(p * 1000)
			end
		end)
	end
end)

-- ============================================================
-- CONFIG
-- ============================================================
local SIZE_MIN, SIZE_MAX = 20, 80
local DRAG_SENS = 0.5

local def = {
	power = 10000,
	size = 70,
	kb = "G",
	solid = true,
	locked = false,
	wallpaper = "",
	hidePower = false,
	walkStuds = 8,
	walkDelay = 0.1,
}
local cfg = {}
for k, v in pairs(def) do cfg[k] = v end

pcall(function()
	if isfile and isfile(CONFIG_FILE) then
		for k, v in pairs(HttpService:JSONDecode(readfile(CONFIG_FILE))) do
			if cfg[k] ~= nil then cfg[k] = v end
		end
	end
end)
cfg.size = math.clamp(cfg.size, SIZE_MIN, SIZE_MAX)
cfg.walkStuds = math.clamp(math.floor(cfg.walkStuds or 8), 1, 500)
cfg.walkDelay = math.clamp(cfg.walkDelay or 0.1, 0.01, 2)

local function save()
	pcall(function()
		if writefile then
			writefile(CONFIG_FILE, HttpService:JSONEncode(cfg))
		end
	end)
end

-- ============================================================
-- STATE
-- ============================================================
local lagging = false
local lagThread
local listening = nil
local Event

-- CFrame Walk
local walking = false
local walkThread = nil

-- ============================================================
-- CFRAME WALK CONTROLLER (reliable)
-- ============================================================
local function setWalking(state)
	walking = state == true

	if walking then
		if not walkThread then
			walkThread = task.spawn(function()
				while walking do
					local char = player.Character
					local hrp  = char and char:FindFirstChild("HumanoidRootPart")
					local hum  = char and char:FindFirstChildOfClass("Humanoid")
					if hrp and hum then
						local dir = hum.MoveDirection
						if dir.Magnitude > 0.1 then
							pcall(function()
								hrp.CFrame = hrp.CFrame + dir * cfg.walkStuds
							end)
						end
					end
					task.wait(cfg.walkDelay)
				end
				walkThread = nil
			end)
		end
	else
		walking = false
	end
end

-- ============================================================
-- FIND EVENT
-- ============================================================
do
	local ok, net = pcall(function()
		local pkgs = RS:WaitForChild("Packages", 5)
		return pkgs and pkgs:WaitForChild("Net", 5)
	end)
	if ok and net then
		local kids = net:GetChildren()
		Event = kids[6]
	end
	if not Event then
		warn("[SUNBURN] Event not found – lagger will not work")
	end
end

-- ============================================================
-- PALETTE (Black Hub)
-- ============================================================
local C = {
	panel   = Color3.fromRGB(0, 0, 0),
	card    = Color3.fromRGB(4, 4, 6),
	row     = Color3.fromRGB(10, 10, 14),
	rowHov  = Color3.fromRGB(22, 22, 28),
	stroke  = Color3.fromRGB(36, 38, 48),
	text    = Color3.fromRGB(244, 246, 252),
	muted   = Color3.fromRGB(140, 145, 162),
	dim     = Color3.fromRGB(80, 84, 100),
	greyBg  = Color3.fromRGB(38, 40, 50),
	greyBgH = Color3.fromRGB(52, 54, 66),
	greyTxt = Color3.fromRGB(200, 204, 216),
	blue    = Color3.fromRGB(56, 132, 255),
	orange  = Color3.fromRGB(255, 140, 0),
	red     = Color3.fromRGB(248, 113, 113),
	redBg   = Color3.fromRGB(38, 12, 16),
	redBd   = Color3.fromRGB(120, 50, 60),
	green   = Color3.fromRGB(52, 211, 153),
	greenBg = Color3.fromRGB(6, 30, 22),
	greenBd = Color3.fromRGB(46, 140, 100),
	yellow  = Color3.fromRGB(250, 204, 21),
}
local ON_COLOR  = Color3.fromRGB(52, 199, 89)
local OFF_COLOR = Color3.fromRGB(44, 46, 58)
local BG_TRANSPARENT = 0.5

local function resolveKb(n)
	if not n or n == "" or n == "None" then return nil end
	local ok, v = pcall(function() return Enum.KeyCode[n] end)
	return (ok and v) or nil
end

local function isGp(kc)
	local n = kc.Name
	return n:sub(1, 6) == "Button" or n:sub(1, 10) == "Thumbstick"
		or n:sub(1, 4) == "DPad" or n == "ButtonSelect" or n == "ButtonStart"
end

local BL = {
	[Enum.KeyCode.Escape] = true,
	[Enum.KeyCode.LeftControl] = true,
	[Enum.KeyCode.Unknown] = true,
}

-- ============================================================
-- CLEAN OLD GUI
-- ============================================================
for _, k in pairs(pg:GetChildren()) do
	if k.Name == "PacketLaggerSunburn" or k.Name == "PacketLaggerFreezeHub" or k.Name == "BlackPingLaggerGui" or k.Name == "CFrameWalkGui" or k.Name == "VISIBLEPACKETLAGGER" then
		k:Destroy()
	end
end

local sg = Instance.new("ScreenGui")
sg.Name = "PacketLaggerSunburn"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 999
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.Parent = pg

-- ============================================================
-- MAIN FRAME
-- ============================================================
local MW = 300
local HDR_H = 46
local ACT_H = 32
local ACT_TOP = HDR_H + 5
local SF_TOP = HDR_H + ACT_H + 12
local FOOT_H = 16
local COL_H = SF_TOP + FOOT_H

local main = Instance.new("Frame", sg)
main.AnchorPoint = Vector2.new(0.5, 0)
main.Size = UDim2.new(0, MW, 0, COL_H)
main.Position = UDim2.new(0.5, 0, 0.15, 0)
main.BackgroundColor3 = C.panel
main.BackgroundTransparency = cfg.solid and 0 or BG_TRANSPARENT
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.ZIndex = 10
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 22)

local wpImg = Instance.new("ImageLabel", main)
wpImg.Size = UDim2.new(1, 0, 1, 0)
wpImg.BackgroundTransparency = 1
wpImg.BorderSizePixel = 0
wpImg.Image = ""
wpImg.ScaleType = Enum.ScaleType.Stretch
wpImg.Visible = false
wpImg.ZIndex = 0
Instance.new("UICorner", wpImg).CornerRadius = UDim.new(0, 22)

local wpDim = Instance.new("Frame", main)
wpDim.Size = UDim2.new(1, 0, 1, 0)
wpDim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
wpDim.BackgroundTransparency = 1
wpDim.BorderSizePixel = 0
wpDim.Visible = false
wpDim.ZIndex = 1
Instance.new("UICorner", wpDim).CornerRadius = UDim.new(0, 22)

local function applyWallpaper()
	if cfg.wallpaper and cfg.wallpaper ~= "" then
		wpImg.Image = "rbxthumb://type=Asset&id=" .. tostring(cfg.wallpaper) .. "&w=150&h=150"
		wpImg.Visible = true
		wpDim.Visible = true
	else
		wpImg.Image = ""
		wpImg.Visible = false
		wpDim.Visible = false
	end
end
applyWallpaper()

local uiScale = Instance.new("UIScale", main)
uiScale.Scale = math.clamp(cfg.size, SIZE_MIN, SIZE_MAX) / 100

-- ============================================================
-- DRAG
-- ============================================================
local dragBar = Instance.new("TextButton", main)
dragBar.Size = UDim2.new(1, 0, 0, HDR_H)
dragBar.BackgroundTransparency = 1
dragBar.Text = ""
dragBar.AutoButtonColor = false
dragBar.BorderSizePixel = 0
dragBar.ZIndex = 11
dragBar.Active = true

local dragging, dStart, sPos = false, nil, nil
dragBar.InputBegan:Connect(function(i)
	if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
	if cfg.locked then return end
	dragging = true
	dStart = i.Position
	sPos = main.Position
end)
UIS.InputChanged:Connect(function(i)
	if not dragging then return end
	if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
		local dx = (i.Position.X - dStart.X) / uiScale.Scale * DRAG_SENS
		local dy = (i.Position.Y - dStart.Y) / uiScale.Scale * DRAG_SENS
		main.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + dx, sPos.Y.Scale, sPos.Y.Offset + dy)
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragging = false
		save()
	end
end)

-- ============================================================
-- HEADER
-- ============================================================
local hdr = Instance.new("Frame", main)
hdr.Size = UDim2.new(1, 0, 0, HDR_H)
hdr.BackgroundTransparency = 1
hdr.ZIndex = 12

local title = Instance.new("TextLabel", hdr)
title.Size = UDim2.new(0, 160, 0, 13)
title.Position = UDim2.new(0, 12, 0, 3)
title.BackgroundTransparency = 1
title.Text = "PACKET LAGGER"
title.TextColor3 = C.text
title.Font = Enum.Font.GothamBlack
title.TextSize = 11
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 13

local subTitle = Instance.new("TextLabel", hdr)
subTitle.Size = UDim2.new(0, 160, 0, 14)
subTitle.Position = UDim2.new(0, 12, 0, 15)
subTitle.BackgroundTransparency = 1
subTitle.Text = "SUNBURN"
subTitle.TextColor3 = C.orange
subTitle.Font = Enum.Font.GothamBlack
subTitle.TextSize = 13
subTitle.TextXAlignment = Enum.TextXAlignment.Left
subTitle.ZIndex = 13

local statLbl = Instance.new("TextLabel", hdr)
statLbl.Size = UDim2.new(0, 160, 0, 11)
statLbl.Position = UDim2.new(0, 12, 0, 30)
statLbl.BackgroundTransparency = 1
statLbl.Text = "60 FPS · 0 ms"
statLbl.TextColor3 = C.green
statLbl.Font = Enum.Font.GothamBlack
statLbl.TextSize = 8
statLbl.TextXAlignment = Enum.TextXAlignment.Left
statLbl.ZIndex = 13

local kbBtn = Instance.new("TextButton", hdr)
kbBtn.Size = UDim2.new(0, 46, 0, 17)
kbBtn.Position = UDim2.new(1, -158, 0.5, -11)
kbBtn.BackgroundColor3 = C.greyBg
kbBtn.BorderSizePixel = 0
kbBtn.AutoButtonColor = false
kbBtn.Text = "Toggle"
kbBtn.TextColor3 = C.greyTxt
kbBtn.Font = Enum.Font.GothamBlack
kbBtn.TextSize = 8
kbBtn.ZIndex = 14
Instance.new("UICorner", kbBtn).CornerRadius = UDim.new(1, 0)
local kbSt = Instance.new("UIStroke", kbBtn)
kbSt.Color = C.stroke
kbSt.Thickness = 1
kbSt.Transparency = 0.4

local kbLbl = Instance.new("TextLabel", hdr)
kbLbl.Size = UDim2.new(0, 46, 0, 8)
kbLbl.Position = UDim2.new(1, -158, 0.5, 7)
kbLbl.BackgroundTransparency = 1
kbLbl.Text = cfg.kb
kbLbl.TextColor3 = C.dim
kbLbl.TextTransparency = 0.4
kbLbl.Font = Enum.Font.GothamBold
kbLbl.TextSize = 6
kbLbl.TextXAlignment = Enum.TextXAlignment.Center
kbLbl.ZIndex = 14

local lockBtn = Instance.new("TextButton", hdr)
lockBtn.Size = UDim2.new(0, 22, 0, 22)
lockBtn.Position = UDim2.new(1, -106, 0.5, -11)
lockBtn.BackgroundColor3 = C.row
lockBtn.BackgroundTransparency = 0.25
lockBtn.BorderSizePixel = 0
lockBtn.AutoButtonColor = false
lockBtn.Text = "🔓"
lockBtn.TextColor3 = C.muted
lockBtn.Font = Enum.Font.GothamBlack
lockBtn.TextSize = 11
lockBtn.ZIndex = 14
Instance.new("UICorner", lockBtn).CornerRadius = UDim.new(0, 7)
local lockSt = Instance.new("UIStroke", lockBtn)
lockSt.Color = C.stroke
lockSt.Thickness = 1
lockSt.Transparency = 0.15

local function applyLockUI()
	if cfg.locked then
		lockBtn.Text = "🔒"
		lockBtn.TextColor3 = C.text
		tw(lockBtn, {BackgroundColor3 = C.blue, BackgroundTransparency = 0.1}, 0.12)
		tw(lockSt, {Color = C.blue, Transparency = 0.2}, 0.12)
	else
		lockBtn.Text = "🔓"
		lockBtn.TextColor3 = C.muted
		tw(lockBtn, {BackgroundColor3 = C.row, BackgroundTransparency = 0.25}, 0.12)
		tw(lockSt, {Color = C.stroke, Transparency = 0.15}, 0.12)
	end
end
applyLockUI()
lockBtn.MouseButton1Click:Connect(function()
	cfg.locked = not cfg.locked
	applyLockUI()
	playSfx("Toggle")
	save()
end)

local stPill = Instance.new("TextButton", hdr)
stPill.Size = UDim2.new(0, 48, 0, 18)
stPill.Position = UDim2.new(1, -78, 0.5, -9)
stPill.BackgroundColor3 = C.redBg
stPill.BorderSizePixel = 0
stPill.AutoButtonColor = false
stPill.Text = ""
stPill.ZIndex = 14
Instance.new("UICorner", stPill).CornerRadius = UDim.new(1, 0)
local stSt = Instance.new("UIStroke", stPill)
stSt.Color = C.redBd
stSt.Thickness = 1
local stDot = Instance.new("Frame", stPill)
stDot.Size = UDim2.new(0, 5, 0, 5)
stDot.Position = UDim2.new(0, 8, 0.5, -2.5)
stDot.BackgroundColor3 = C.red
stDot.BorderSizePixel = 0
stDot.ZIndex = 15
Instance.new("UICorner", stDot).CornerRadius = UDim.new(1, 0)
local stTxt = Instance.new("TextLabel", stPill)
stTxt.Size = UDim2.new(1, -16, 1, 0)
stTxt.Position = UDim2.new(0, 16, 0, 0)
stTxt.BackgroundTransparency = 1
stTxt.Text = "OFF"
stTxt.TextColor3 = C.red
stTxt.Font = Enum.Font.GothamBlack
stTxt.TextSize = 8
stTxt.TextXAlignment = Enum.TextXAlignment.Left
stTxt.ZIndex = 15

local cornerBtn = Instance.new("TextButton", hdr)
cornerBtn.Size = UDim2.new(0, 22, 0, 22)
cornerBtn.Position = UDim2.new(1, -28, 0.5, -11)
cornerBtn.BackgroundColor3 = C.row
cornerBtn.BackgroundTransparency = 0.25
cornerBtn.BorderSizePixel = 0
cornerBtn.AutoButtonColor = false
cornerBtn.Text = "−"
cornerBtn.TextColor3 = C.text
cornerBtn.Font = Enum.Font.GothamBlack
cornerBtn.TextSize = 13
cornerBtn.ZIndex = 14
Instance.new("UICorner", cornerBtn).CornerRadius = UDim.new(0, 7)
local cornerSt = Instance.new("UIStroke", cornerBtn)
cornerSt.Color = C.stroke
cornerSt.Thickness = 1
cornerSt.Transparency = 0.15

-- ============================================================
-- ACTIVATE CARD
-- ============================================================
local actCard = Instance.new("TextButton", main)
actCard.Size = UDim2.new(1, -14, 0, ACT_H)
actCard.Position = UDim2.new(0, 7, 0, ACT_TOP)
actCard.BackgroundColor3 = C.card
actCard.BackgroundTransparency = 0.05
actCard.BorderSizePixel = 0
actCard.AutoButtonColor = false
actCard.Text = ""
actCard.ZIndex = 12
Instance.new("UICorner", actCard).CornerRadius = UDim.new(0, 9)
local actSt = Instance.new("UIStroke", actCard)
actSt.Color = C.stroke
actSt.Thickness = 1
actSt.Transparency = 0.15

local actTitle = Instance.new("TextLabel", actCard)
actTitle.Size = UDim2.new(1, 0, 0, 12)
actTitle.Position = UDim2.new(0, 0, 0.5, -11)
actTitle.BackgroundTransparency = 1
actTitle.Text = "ACTIVATE"
actTitle.TextColor3 = C.text
actTitle.Font = Enum.Font.GothamBlack
actTitle.TextSize = 10
actTitle.ZIndex = 13

local actSub = Instance.new("TextLabel", actCard)
actSub.Size = UDim2.new(1, 0, 0, 8)
actSub.Position = UDim2.new(0, 0, 0.5, 2)
actSub.BackgroundTransparency = 1
actSub.Text = "Toggle packet lagger"
actSub.TextColor3 = C.muted
actSub.Font = Enum.Font.GothamBold
actSub.TextSize = 5
actSub.ZIndex = 13

-- ============================================================
-- SETTINGS FRAME
-- ============================================================
local sf = Instance.new("Frame", main)
sf.Size = UDim2.new(1, 0, 0, 0)
sf.Position = UDim2.new(0, 0, 0, SF_TOP)
sf.BackgroundTransparency = 1
sf.BorderSizePixel = 0
sf.ClipsDescendants = true
sf.ZIndex = 11

local PAD = 6
local ROW_H = 20
local GAP = 2
local refreshers = {}
local y = PAD

local function makeRow(yy)
	local r = Instance.new("Frame", sf)
	r.Size = UDim2.new(1, -PAD * 2, 0, ROW_H)
	r.Position = UDim2.new(0, PAD, 0, yy)
	r.BackgroundColor3 = C.row
	r.BackgroundTransparency = 0.1
	r.BorderSizePixel = 0
	r.ZIndex = 12
	Instance.new("UICorner", r).CornerRadius = UDim.new(0, 6)
	local s = Instance.new("UIStroke", r)
	s.Color = C.stroke
	s.Thickness = 1
	s.Transparency = 0.7
	return r
end

local function rowLabel(r, text, w)
	local l = Instance.new("TextLabel", r)
	l.Size = UDim2.new(w or 0.5, 0, 1, 0)
	l.Position = UDim2.new(0, 7, 0, 0)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = C.text
	l.Font = Enum.Font.GothamBlack
	l.TextSize = 8
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.ZIndex = 13
	return l
end

local sec1 = Instance.new("TextLabel", sf)
sec1.Size = UDim2.new(0, 200, 0, 8)
sec1.Position = UDim2.new(0, PAD + 2, 0, y)
sec1.BackgroundTransparency = 1
sec1.Text = "PERFORMANCE"
sec1.TextColor3 = C.dim
sec1.Font = Enum.Font.GothamBlack
sec1.TextSize = 6
sec1.TextXAlignment = Enum.TextXAlignment.Left
sec1.ZIndex = 12
y = y + 10

local function inputRow(yy, label, getV, onV)
	local r = makeRow(yy)
	rowLabel(r, label, 0.5)
	local b = Instance.new("TextBox", r)
	b.Size = UDim2.new(0, 64, 0, 16)
	b.Position = UDim2.new(1, -6 - 64, 0.5, -8)
	b.BackgroundColor3 = C.card
	b.BackgroundTransparency = 0.15
	b.BorderSizePixel = 0
	b.Text = tostring(getV())
	b.TextColor3 = C.text
	b.Font = Enum.Font.GothamBlack
	b.TextSize = 8
	b.ClearTextOnFocus = false
	b.ZIndex = 13
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
	local st = Instance.new("UIStroke", b)
	st.Color = C.stroke
	st.Thickness = 1
	st.Transparency = 0.5
	b.Focused:Connect(function()
		tw(st, {Color = C.blue, Transparency = 0.1}, 0.1)
		tw(b, {BackgroundTransparency = 0}, 0.1)
	end)
	b.FocusLost:Connect(function()
		tw(st, {Color = C.stroke, Transparency = 0.5}, 0.1)
		tw(b, {BackgroundTransparency = 0.15}, 0.1)
		local n = tonumber(b.Text)
		if n then
			onV(n)
			b.Text = tostring(getV())
			playSfx("Click")
			save()
		else
			b.Text = tostring(getV())
		end
	end)
	return {refresh = function() b.Text = tostring(getV()) end}
end

local function sizeRow(yy, label, getV, onChange)
	local r = makeRow(yy)
	rowLabel(r, label, 0.5)
	local function mkBtn()
		local b = Instance.new("TextButton", r)
		b.Size = UDim2.new(0, 16, 0, 16)
		b.BackgroundColor3 = C.card
		b.BackgroundTransparency = 0.15
		b.BorderSizePixel = 0
		b.AutoButtonColor = false
		b.TextColor3 = C.text
		b.Font = Enum.Font.GothamBlack
		b.TextSize = 10
		b.ZIndex = 13
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
		local st = Instance.new("UIStroke", b)
		st.Color = C.stroke
		st.Thickness = 1
		st.Transparency = 0.5
		b.MouseEnter:Connect(function() tw(b, {BackgroundTransparency = 0, BackgroundColor3 = C.rowHov}, 0.1) end)
		b.MouseLeave:Connect(function() tw(b, {BackgroundTransparency = 0.15, BackgroundColor3 = C.card}, 0.1) end)
		return b
	end
	local mi = mkBtn()
	mi.Text = "−"
	local pl = mkBtn()
	pl.Text = "+"
	mi.Position = UDim2.new(1, -6 - 16, 0.5, -8)
	pl.Position = UDim2.new(1, -6 - 16 - 2 - 32 - 2 - 16, 0.5, -8)
	local v = Instance.new("TextLabel", r)
	v.Size = UDim2.new(0, 32, 0, 16)
	v.Position = UDim2.new(1, -6 - 16 - 2 - 32, 0.5, -8)
	v.BackgroundTransparency = 1
	v.Text = tostring(getV()) .. "%"
	v.TextColor3 = C.text
	v.Font = Enum.Font.GothamBlack
	v.TextSize = 8
	v.ZIndex = 13
	local function refresh()
		v.Text = tostring(getV()) .. "%"
	end
	table.insert(refreshers, refresh)
	mi.MouseButton1Click:Connect(function()
		onChange(math.clamp(getV() - 5, SIZE_MIN, SIZE_MAX))
		refresh()
		playSfx("Click")
		save()
	end)
	pl.MouseButton1Click:Connect(function()
		onChange(math.clamp(getV() + 5, SIZE_MIN, SIZE_MAX))
		refresh()
		playSfx("Click")
		save()
	end)
end

local function toggleRow(yy, label, getV, onV)
	local r = makeRow(yy)
	rowLabel(r, label, 0.65)
	local tr = Instance.new("TextButton", r)
	tr.Size = UDim2.new(0, 28, 0, 16)
	tr.Position = UDim2.new(1, -6 - 28, 0.5, -8)
	tr.BackgroundColor3 = OFF_COLOR
	tr.BorderSizePixel = 0
	tr.AutoButtonColor = false
	tr.Text = ""
	tr.ZIndex = 13
	Instance.new("UICorner", tr).CornerRadius = UDim.new(1, 0)
	local kn = Instance.new("Frame", tr)
	kn.Size = UDim2.new(0, 12, 0, 12)
	kn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	kn.BorderSizePixel = 0
	kn.ZIndex = 14
	Instance.new("UICorner", kn).CornerRadius = UDim.new(1, 0)
	local ON = UDim2.new(1, -14, 0.5, -6)
	local OFF = UDim2.new(0, 2, 0.5, -6)
	local function refresh()
		local o = getV()
		tr.BackgroundColor3 = o and ON_COLOR or OFF_COLOR
		kn.Position = o and ON or OFF
	end
	refresh()
	table.insert(refreshers, refresh)
	tr.MouseButton1Click:Connect(function()
		local nv = not getV()
		pcall(function() onV(nv) end)
		tw(tr, {BackgroundColor3 = nv and ON_COLOR or OFF_COLOR}, 0.15)
		tw(kn, {Position = nv and ON or OFF}, 0.15)
		playSfx("Toggle")
		pcall(save)
	end)
	return {refresh = refresh}
end

local powerBox = inputRow(y, "Power", function() return cfg.power end, function(v)
	cfg.power = math.clamp(math.floor(v), 1, 100000)
end)
y = y + ROW_H + GAP

sizeRow(y, "GUI Size", function() return cfg.size end, function(v)
	cfg.size = v
	uiScale.Scale = v / 100
end)
y = y + ROW_H + GAP

toggleRow(y, "Transparent BG", function() return not cfg.solid end, function(v)
	cfg.solid = not v
	main.BackgroundTransparency = cfg.solid and 0 or BG_TRANSPARENT
end)
y = y + ROW_H + 6

-- ============================================================
-- CFRAME WALK SECTION (Black Hub style)
-- ============================================================
local secCF = Instance.new("TextLabel", sf)
secCF.Size = UDim2.new(0, 200, 0, 8)
secCF.Position = UDim2.new(0, PAD + 2, 0, y)
secCF.BackgroundTransparency = 1
secCF.Text = "CFRAME WALK"
secCF.TextColor3 = C.dim
secCF.Font = Enum.Font.GothamBlack
secCF.TextSize = 6
secCF.TextXAlignment = Enum.TextXAlignment.Left
secCF.ZIndex = 12
y = y + 10

local walkToggle = toggleRow(y, "CFrame Walk", function() return walking end, function(v)
	setWalking(v)
end)
y = y + ROW_H + GAP

local studsBox = inputRow(y, "Studs", function() return cfg.walkStuds end, function(v)
	cfg.walkStuds = math.clamp(math.floor(v), 1, 500)
end)
y = y + ROW_H + GAP

local delayBox = inputRow(y, "Delay", function() return cfg.walkDelay end, function(v)
	cfg.walkDelay = math.clamp(v, 0.01, 2)
end)
y = y + ROW_H + 6

-- ============================================================
-- UTILITIES
-- ============================================================
local secU = Instance.new("TextLabel", sf)
secU.Size = UDim2.new(0, 200, 0, 8)
secU.Position = UDim2.new(0, PAD + 2, 0, y)
secU.BackgroundTransparency = 1
secU.Text = "UTILITIES"
secU.TextColor3 = C.dim
secU.Font = Enum.Font.GothamBlack
secU.TextSize = 6
secU.TextXAlignment = Enum.TextXAlignment.Left
secU.ZIndex = 12
y = y + 10

local wpBtn = Instance.new("TextButton", sf)
wpBtn.Size = UDim2.new(1, -PAD * 2, 0, 20)
wpBtn.Position = UDim2.new(0, PAD, 0, y)
wpBtn.BackgroundColor3 = Color3.fromRGB(18, 30, 52)
wpBtn.BackgroundTransparency = 0.1
wpBtn.BorderSizePixel = 0
wpBtn.AutoButtonColor = false
wpBtn.Text = "Wallpaper"
wpBtn.TextColor3 = C.text
wpBtn.Font = Enum.Font.GothamBlack
wpBtn.TextSize = 8
wpBtn.ZIndex = 12
Instance.new("UICorner", wpBtn).CornerRadius = UDim.new(0, 5)
local wpBtnSt = Instance.new("UIStroke", wpBtn)
wpBtnSt.Color = Color3.fromRGB(48, 86, 150)
wpBtnSt.Thickness = 1
wpBtnSt.Transparency = 0.5
wpBtn.MouseEnter:Connect(function() tw(wpBtn, {BackgroundTransparency = 0}, 0.1) end)
wpBtn.MouseLeave:Connect(function() tw(wpBtn, {BackgroundTransparency = 0.1}, 0.1) end)
y = y + 20 + GAP

local resetBtn = Instance.new("TextButton", sf)
resetBtn.Size = UDim2.new(1, -PAD * 2, 0, 20)
resetBtn.Position = UDim2.new(0, PAD, 0, y)
resetBtn.BackgroundColor3 = Color3.fromRGB(50, 16, 22)
resetBtn.BackgroundTransparency = 0.1
resetBtn.BorderSizePixel = 0
resetBtn.AutoButtonColor = false
resetBtn.Text = "Reset Defaults"
resetBtn.TextColor3 = C.text
resetBtn.Font = Enum.Font.GothamBlack
resetBtn.TextSize = 8
resetBtn.ZIndex = 12
Instance.new("UICorner", resetBtn).CornerRadius = UDim.new(0, 5)
local rstSt = Instance.new("UIStroke", resetBtn)
rstSt.Color = Color3.fromRGB(120, 45, 55)
rstSt.Thickness = 1
rstSt.Transparency = 0.5
resetBtn.MouseEnter:Connect(function() tw(resetBtn, {BackgroundTransparency = 0}, 0.1) end)
resetBtn.MouseLeave:Connect(function() tw(resetBtn, {BackgroundTransparency = 0.1}, 0.1) end)
y = y + 20 + PAD

local SF_H = y
sf.Size = UDim2.new(1, 0, 0, SF_H)
main.Size = UDim2.new(0, MW, 0, SF_TOP + SF_H + FOOT_H)

-- ============================================================
-- FOOTER
-- ============================================================
local DISCORD = "https://discord.gg/ERE38yp54"
local dcLbl = Instance.new("TextButton", main)
dcLbl.Size = UDim2.new(1, 0, 0, FOOT_H)
dcLbl.Position = UDim2.new(0, 0, 1, -FOOT_H)
dcLbl.BackgroundTransparency = 1
dcLbl.Text = DISCORD
dcLbl.TextColor3 = C.dim
dcLbl.Font = Enum.Font.GothamBold
dcLbl.TextSize = 7
dcLbl.TextXAlignment = Enum.TextXAlignment.Center
dcLbl.AutoButtonColor = false
dcLbl.ZIndex = 25
dcLbl.MouseEnter:Connect(function() tw(dcLbl, {TextColor3 = C.muted}, 0.1) end)
dcLbl.MouseLeave:Connect(function() tw(dcLbl, {TextColor3 = C.dim}, 0.1) end)

local cpTok = 0
dcLbl.MouseButton1Click:Connect(function()
	local ok = false
	if setclipboard then if pcall(function() setclipboard(DISCORD) end) then ok = true end end
	if not ok and toclipboard then if pcall(function() toclipboard(DISCORD) end) then ok = true end end
	if not ok and set_clipboard then if pcall(function() set_clipboard(DISCORD) end) then ok = true end end
	cpTok = cpTok + 1
	local my = cpTok
	dcLbl.Text = ok and "Copied!" or "Copy failed"
	tw(dcLbl, {TextColor3 = ok and C.green or C.red}, 0.1)
	task.delay(1, function()
		if cpTok == my then
			dcLbl.Text = DISCORD
			tw(dcLbl, {TextColor3 = C.dim}, 0.15)
		end
	end)
end)

-- ============================================================
-- CONFIRM DIALOG
-- ============================================================
local cBk = Instance.new("Frame", sg)
cBk.Size = UDim2.new(1, 0, 1, 0)
cBk.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
cBk.BackgroundTransparency = 0.55
cBk.BorderSizePixel = 0
cBk.Visible = false
cBk.ZIndex = 50

local cBx = Instance.new("Frame", cBk)
cBx.AnchorPoint = Vector2.new(0.5, 0.5)
cBx.Size = UDim2.new(0, 200, 0, 105)
cBx.Position = UDim2.new(0.5, 0, 0.5, 0)
cBx.BackgroundColor3 = C.panel
cBx.BorderSizePixel = 0
cBx.ZIndex = 51
Instance.new("UICorner", cBx).CornerRadius = UDim.new(0, 12)
local cSt = Instance.new("UIStroke", cBx)
cSt.Color = C.stroke
cSt.Thickness = 1
cSt.Transparency = 0.3

local cT = Instance.new("TextLabel", cBx)
cT.Size = UDim2.new(1, -24, 0, 16)
cT.Position = UDim2.new(0, 12, 0, 10)
cT.BackgroundTransparency = 1
cT.Text = "Reset Settings"
cT.TextColor3 = C.text
cT.Font = Enum.Font.GothamBlack
cT.TextSize = 10
cT.TextXAlignment = Enum.TextXAlignment.Left
cT.ZIndex = 52

local cL = Instance.new("TextLabel", cBx)
cL.Size = UDim2.new(1, -24, 0, 30)
cL.Position = UDim2.new(0, 12, 0, 32)
cL.BackgroundTransparency = 1
cL.Text = "Restore all options to their defaults?"
cL.TextWrapped = true
cL.TextColor3 = C.muted
cL.Font = Enum.Font.GothamBold
cL.TextSize = 8
cL.TextXAlignment = Enum.TextXAlignment.Left
cL.TextYAlignment = Enum.TextYAlignment.Top
cL.ZIndex = 52

local function mkDB(t, b, h)
	local x = Instance.new("TextButton", cBx)
	x.Size = UDim2.new(0, 84, 0, 24)
	x.BackgroundColor3 = b
	x.BorderSizePixel = 0
	x.AutoButtonColor = false
	x.Text = t
	x.TextColor3 = C.text
	x.Font = Enum.Font.GothamBlack
	x.TextSize = 8
	x.ZIndex = 52
	Instance.new("UICorner", x).CornerRadius = UDim.new(0, 7)
	x.MouseEnter:Connect(function() tw(x, {BackgroundColor3 = h}, 0.1) end)
	x.MouseLeave:Connect(function() tw(x, {BackgroundColor3 = b}, 0.1) end)
	return x
end

local cNo = mkDB("Cancel", C.row, C.rowHov)
cNo.Position = UDim2.new(0, 12, 1, -34)
local cYes = mkDB("Reset", Color3.fromRGB(50, 16, 22), Color3.fromRGB(76, 24, 32))
cYes.Position = UDim2.new(1, -96, 1, -34)

cNo.MouseButton1Click:Connect(function() cBk.Visible = false end)
cYes.MouseButton1Click:Connect(function()
	for k, v in pairs(def) do cfg[k] = v end
	cfg.size = math.clamp(cfg.size, SIZE_MIN, SIZE_MAX)
	cfg.walkStuds = 8
	cfg.walkDelay = 0.1
	setWalking(false)
	powerBox.refresh()
	studsBox.refresh()
	delayBox.refresh()
	walkToggle.refresh()
	for _, f in ipairs(refreshers) do f() end
	updKb()
	applyLockUI()
	uiScale.Scale = cfg.size / 100
	main.BackgroundTransparency = cfg.solid and 0 or BG_TRANSPARENT
	applyWallpaper()
	if refreshWp then refreshWp() end
	save()
	cBk.Visible = false
	playSfx("Saved")
end)
resetBtn.MouseButton1Click:Connect(function()
	cBk.Visible = true
	playSfx("Click")
end)

-- ============================================================
-- WALLPAPER PICKER
-- ============================================================
local WP_IDS = {"115997107023620", "90495275002597", "100210446662676"}
local wpBk = Instance.new("Frame", sg)
wpBk.Size = UDim2.new(1, 0, 1, 0)
wpBk.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
wpBk.BackgroundTransparency = 0.55
wpBk.BorderSizePixel = 0
wpBk.Visible = false
wpBk.ZIndex = 60

local wpBx = Instance.new("Frame", wpBk)
wpBx.AnchorPoint = Vector2.new(0.5, 0.5)
wpBx.Size = UDim2.new(0, 208, 0, 122)
wpBx.Position = UDim2.new(0.5, 0, 0.5, 0)
wpBx.BackgroundColor3 = C.panel
wpBx.BorderSizePixel = 0
wpBx.ZIndex = 61
Instance.new("UICorner", wpBx).CornerRadius = UDim.new(0, 12)
local wpBxSt = Instance.new("UIStroke", wpBx)
wpBxSt.Color = C.stroke
wpBxSt.Thickness = 1
wpBxSt.Transparency = 0.3

local wpTitle = Instance.new("TextLabel", wpBx)
wpTitle.Size = UDim2.new(1, -60, 0, 14)
wpTitle.Position = UDim2.new(0, 12, 0, 9)
wpTitle.BackgroundTransparency = 1
wpTitle.Text = "Wallpaper"
wpTitle.TextColor3 = C.text
wpTitle.Font = Enum.Font.GothamBlack
wpTitle.TextSize = 10
wpTitle.TextXAlignment = Enum.TextXAlignment.Left
wpTitle.ZIndex = 62

local wpClose = Instance.new("TextButton", wpBx)
wpClose.Size = UDim2.new(0, 16, 0, 16)
wpClose.Position = UDim2.new(1, -28, 0, 8)
wpClose.BackgroundColor3 = C.row
wpClose.BackgroundTransparency = 0.25
wpClose.BorderSizePixel = 0
wpClose.AutoButtonColor = false
wpClose.Text = "×"
wpClose.TextColor3 = C.muted
wpClose.Font = Enum.Font.GothamBlack
wpClose.TextSize = 11
wpClose.ZIndex = 62
Instance.new("UICorner", wpClose).CornerRadius = UDim.new(0, 5)
wpClose.MouseEnter:Connect(function() tw(wpClose, {BackgroundTransparency = 0}, 0.1) end)
wpClose.MouseLeave:Connect(function() tw(wpClose, {BackgroundTransparency = 0.25}, 0.1) end)
wpClose.MouseButton1Click:Connect(function() wpBk.Visible = false end)

local wpCards = {}
local refreshWp

refreshWp = function()
	for _, d in ipairs(wpCards) do
		local sel = (cfg.wallpaper == d.id)
		d.chk.Visible = sel
		tw(d.stroke, {Color = sel and C.blue or C.stroke, Transparency = sel and 0.05 or 0.55}, 0.12)
	end
end

for i, id in ipairs(WP_IDS) do
	local b = Instance.new("TextButton", wpBx)
	b.Size = UDim2.new(0, 56, 0, 56)
	b.Position = UDim2.new(0, 12 + (i - 1) * 64, 0, 30)
	b.BackgroundColor3 = C.card
	b.BorderSizePixel = 0
	b.AutoButtonColor = false
	b.Text = ""
	b.ClipsDescendants = true
	b.ZIndex = 62
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	local st = Instance.new("UIStroke", b)
	st.Color = C.stroke
	st.Thickness = 1
	st.Transparency = 0.55
	local img = Instance.new("ImageLabel", b)
	img.Size = UDim2.new(1, -4, 1, -4)
	img.Position = UDim2.new(0, 2, 0, 2)
	img.BackgroundTransparency = 1
	img.BorderSizePixel = 0
	img.Image = "rbxthumb://type=Asset&id=" .. id .. "&w=100&h=100"
	img.ScaleType = Enum.ScaleType.Stretch
	img.ZIndex = 63
	Instance.new("UICorner", img).CornerRadius = UDim.new(0, 6)
	local chk = Instance.new("TextLabel", b)
	chk.Size = UDim2.new(0, 14, 0, 14)
	chk.Position = UDim2.new(1, -17, 1, -17)
	chk.BackgroundColor3 = C.blue
	chk.BorderSizePixel = 0
	chk.Text = "✓"
	chk.TextColor3 = Color3.fromRGB(255, 255, 255)
	chk.Font = Enum.Font.GothamBlack
	chk.TextSize = 9
	chk.Visible = false
	chk.ZIndex = 64
	Instance.new("UICorner", chk).CornerRadius = UDim.new(1, 0)
	b.MouseEnter:Connect(function()
		if cfg.wallpaper ~= id then tw(st, {Transparency = 0.2}, 0.1) end
	end)
	b.MouseLeave:Connect(function()
		if cfg.wallpaper ~= id then tw(st, {Transparency = 0.55}, 0.1) end
	end)
	b.MouseButton1Click:Connect(function()
		cfg.wallpaper = id
		applyWallpaper()
		refreshWp()
		playSfx("Click")
		save()
	end)
	table.insert(wpCards, {id = id, stroke = st, chk = chk})
end

local wpClear = Instance.new("TextButton", wpBx)
wpClear.Size = UDim2.new(1, -24, 0, 18)
wpClear.Position = UDim2.new(0, 12, 0, 92)
wpClear.BackgroundColor3 = Color3.fromRGB(50, 16, 22)
wpClear.BackgroundTransparency = 0.1
wpClear.BorderSizePixel = 0
wpClear.AutoButtonColor = false
wpClear.Text = "Clear Wallpaper"
wpClear.TextColor3 = C.text
wpClear.Font = Enum.Font.GothamBlack
wpClear.TextSize = 8
wpClear.ZIndex = 62
Instance.new("UICorner", wpClear).CornerRadius = UDim.new(0, 5)
local wpClSt = Instance.new("UIStroke", wpClear)
wpClSt.Color = Color3.fromRGB(120, 45, 55)
wpClSt.Thickness = 1
wpClSt.Transparency = 0.5
wpClear.MouseEnter:Connect(function() tw(wpClear, {BackgroundTransparency = 0}, 0.1) end)
wpClear.MouseLeave:Connect(function() tw(wpClear, {BackgroundTransparency = 0.1}, 0.1) end)
wpClear.MouseButton1Click:Connect(function()
	cfg.wallpaper = ""
	applyWallpaper()
	refreshWp()
	playSfx("Click")
	save()
end)

refreshWp()
wpBtn.MouseButton1Click:Connect(function()
	refreshWp()
	wpBk.Visible = true
	playSfx("Click")
end)

-- ============================================================
-- LAGGING LOGIC (Rosa style - payload created once)
-- ============================================================
local function updateStatusUI(on)
	if on then
		stTxt.Text = "ON"
		tw(stPill, {BackgroundColor3 = C.greenBg}, 0.12)
		tw(stSt, {Color = C.greenBd}, 0.12)
		tw(stDot, {BackgroundColor3 = C.green}, 0.12)
		tw(stTxt, {TextColor3 = C.green}, 0.12)
		tw(actCard, {BackgroundColor3 = C.greenBg}, 0.15)
		tw(actSt, {Color = C.greenBd, Transparency = 0.05}, 0.15)
		tw(actTitle, {TextColor3 = C.green}, 0.15)
		actSub.Text = "Currently active"
		actSub.TextColor3 = C.green
	else
		stTxt.Text = "OFF"
		tw(stPill, {BackgroundColor3 = C.redBg}, 0.12)
		tw(stSt, {Color = C.redBd}, 0.12)
		tw(stDot, {BackgroundColor3 = C.red}, 0.12)
		tw(stTxt, {TextColor3 = C.red}, 0.12)
		tw(actCard, {BackgroundColor3 = C.card}, 0.15)
		tw(actSt, {Color = C.stroke, Transparency = 0.15}, 0.15)
		tw(actTitle, {TextColor3 = C.text}, 0.15)
		actSub.Text = "Toggle packet lagger"
		actSub.TextColor3 = C.muted
	end
end

local function startLagging()
	if lagging then return end
	if not Event then
		playSfx("Error")
		return
	end
	lagging = true
	updateStatusUI(true)
	playSfx("Start")

	local power = math.clamp(math.floor(cfg.power), 1, 100000)
	local payload = table.create(power, function() end)  -- Rosa style: create once

	lagThread = task.spawn(function()
		while lagging do
			for _ = 1, 3 do
				pcall(function() Event:FireServer(payload) end)
			end
			task.wait(0.01)
		end
	end)
end

local function stopLagging()
	if not lagging then return end
	lagging = false
	if lagThread then
		pcall(task.cancel, lagThread)
		lagThread = nil
	end

	-- Force CFrame Walk OFF when main is turned off
	setWalking(false)
	if walkToggle and walkToggle.refresh then
		walkToggle.refresh()
	end

	updateStatusUI(false)
	playSfx("Stop")
end

local function userToggle()
	if lagging then
		stopLagging()
	else
		startLagging()
	end
end

actCard.MouseButton1Click:Connect(function()
	playSfx("Click")
	userToggle()
end)
stPill.MouseButton1Click:Connect(function()
	playSfx("Click")
	userToggle()
end)

-- ============================================================
-- KEYBIND UI
-- ============================================================
function updKb()
	if listening == "key" then
		kbBtn.Text = "Press…"
		kbBtn.TextColor3 = C.yellow
		tw(kbBtn, {BackgroundColor3 = Color3.fromRGB(72, 58, 16)}, 0.1)
		tw(kbSt, {Color = C.yellow, Transparency = 0.3}, 0.1)
		kbLbl.Text = "Kb or Pad"
	else
		kbBtn.Text = "Toggle"
		kbBtn.TextColor3 = C.greyTxt
		tw(kbBtn, {BackgroundColor3 = C.greyBg}, 0.1)
		tw(kbSt, {Color = C.stroke, Transparency = 0.4}, 0.1)
		kbLbl.Text = (cfg.kb ~= "" and cfg.kb) or "None"
	end
end
updKb()

kbBtn.MouseEnter:Connect(function()
	if listening ~= "key" then
		tw(kbBtn, {BackgroundColor3 = C.greyBgH}, 0.1)
		tw(kbSt, {Transparency = 0.15}, 0.1)
	end
end)
kbBtn.MouseLeave:Connect(function()
	if listening ~= "key" then
		tw(kbBtn, {BackgroundColor3 = C.greyBg}, 0.1)
		tw(kbSt, {Transparency = 0.4}, 0.1)
	end
end)
kbBtn.MouseButton1Click:Connect(function()
	listening = (listening == "key") and nil or "key"
	updKb()
	playSfx("Keybind")
end)

-- ============================================================
-- OPEN / CLOSE SETTINGS
-- ============================================================
local sOpen = true
local O_TIME = 0.14

local function setOpen(open)
	sOpen = open
	sf.Visible = open
	local th = open and (SF_TOP + SF_H + FOOT_H) or COL_H
	TweenService:Create(main, TweenInfo.new(O_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, MW, 0, th)
	}):Play()
	cornerBtn.Text = open and "−" or "+"
end

local function openSet()
	if sOpen then return end
	powerBox.refresh()
	studsBox.refresh()
	delayBox.refresh()
	walkToggle.refresh()
	for _, f in ipairs(refreshers) do f() end
	updKb()
	setOpen(true)
end

local function closeSet()
	if not sOpen then return end
	listening = nil
	updKb()
	cBk.Visible = false
	wpBk.Visible = false
	setOpen(false)
end

cornerBtn.MouseButton1Click:Connect(function()
	playSfx("Click")
	if sOpen then closeSet() else openSet() end
end)
cornerBtn.MouseEnter:Connect(function() tw(cornerBtn, {BackgroundTransparency = 0}, 0.1) end)
cornerBtn.MouseLeave:Connect(function() tw(cornerBtn, {BackgroundTransparency = 0.25}, 0.1) end)

-- ============================================================
-- INPUT
-- ============================================================
UIS.InputBegan:Connect(function(i, gp)
	local kc = i.KeyCode
	if kc == Enum.KeyCode.Unknown then return end

	local isKb = i.UserInputType == Enum.UserInputType.Keyboard
	local isGpInput = isGp(kc)

	if listening == "key" then
		if kc == Enum.KeyCode.Escape then
			listening = nil
			updKb()
			return
		end
		if isKb and not BL[kc] then
			cfg.kb = kc.Name
			listening = nil
			updKb()
			playSfx("Keybind")
			save()
			return
		end
		if isGpInput then
			cfg.kb = kc.Name
			listening = nil
			updKb()
			playSfx("Keybind")
			save()
			return
		end
		return
	end

	if gp then return end

	if kc == Enum.KeyCode.LeftControl then
		main.Visible = not main.Visible
		return
	end

	local kbE = resolveKb(cfg.kb)
	if kbE and kc == kbE then
		playSfx("Toggle")
		userToggle()
	end
end)

-- ============================================================
-- FPS / PING UPDATE
-- ============================================================
task.spawn(function()
	while true do
		task.wait(0.5)
		statLbl.Text = fps .. " FPS · " .. ping .. " ms"
		if ping > 200 or fps < 30 then
			statLbl.TextColor3 = C.red
		elseif ping > 100 or fps < 50 then
			statLbl.TextColor3 = C.yellow
		else
			statLbl.TextColor3 = C.green
		end
	end
end)

-- ============================================================
-- INIT
-- ============================================================
updateStatusUI(false)
print("[Packet Lagger Sunburn] Black Hub GUI + fixed CFrame Walk + Rosa packet logic loaded")