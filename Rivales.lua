--- leaked by https://discord.gg/nN2v7GbjNu
print("By Z3k")

local Players, RunService, UserInputService, TweenService, HttpService, Debris, ReplicatedStorage,
	PathfindingService, LocalPlayer, tbl, v76, flag, flag1, flag2, v77, v78, tbl1, num, num1, flag3,
	flag4, num4, flag5, flag6, flag7, flag8, tbl2, vector3, vector31, vector32, vector33, v79,
	Character, v1, v2, color, color1, color2, color3, tbl4, func4, func5, func7, func8

do
	repeat
		task.wait()
	until game:IsLoaded()

	Players = game:GetService("Players")
	RunService = game:GetService("RunService")
	UserInputService = game:GetService("UserInputService")
	TweenService = game:GetService("TweenService")
	HttpService = game:GetService("HttpService")
	Debris = game:GetService("Debris")
	ReplicatedStorage = game:GetService("ReplicatedStorage")
	PathfindingService = game:GetService("PathfindingService")
	local Lighting = game:GetService("Lighting")
	LocalPlayer = Players.LocalPlayer

	tbl = {
		HubName = "XYRON ALL GEARS",
		SubTitle = "PREMIUM ALL GEARS",
		ConfigFile = "XYRON_ALL_GEARS_Config.json"
	}

	flag = false
	flag1 = false
	flag2 = false
	tbl1 = {"Fly Carpet", "Cupid's Wings", "Waverider", "Witch's Broom", "Santa's Sleigh"}
	num = 1
	num1 = 190
	flag3 = true
	flag4 = false
	flag5 = false
	flag6 = false
	flag7 = false
	flag8 = false

	tbl2 = {
		antiRagdollEnabled = false,
		antiGummyEnabled = false,
		antiPaintEnabled = false,
		antiBoogieEnabled = false,
		spamLaserEnabled = false,
		spamPaintEnabled = false,
		normalSpeedValue = 60,
		normalSpeedEnabled = true,
		carrySpeedValue = 30,
		carrySpeedEnabled = false,
		fovValue = 80,
		fovEnabled = false,
		destroySentry = false,
		infJumpEnabled = false,
		infJumpMode = "hold",
		mobBtnPos = {}
	}

	tbl2.hubPos = nil
	tbl2.instaRestEnabled = false
	tbl2.instaRestView = "button"
	tbl2.autoPotionEnabled = false
	tbl2.autoPotionView = "button"
	tbl2.dropEnabled = false
	tbl2.dropView = "button"
	tbl2.spamLaserViewEnabled = false
	tbl2.spamLaserView = "button"
	tbl2.spamPaitballEnabled = false
	tbl2.spamPaitballView = "button"
	tbl2.mobileButtonsEnabled = true
	tbl2.mobileButtonsLocked = false
	vector3 = Vector3.new(-485.99, -4, 98.26)
	vector31 = Vector3.new(-486.02, -4.1, 22.25)
	vector32 = Vector3.new(-466.77, -6.78, 114.61)
	vector33 = Vector3.new(-465.47, -6.96, 6.64)
	Character = LocalPlayer.Character
	v1 = Character and Character:FindFirstChildOfClass("Humanoid")
	v2 = Character and Character:FindFirstChild("HumanoidRootPart")
	color = Color3.fromRGB(2, 2, 2)
	color1 = Color3.fromRGB(28, 28, 28)
	color2 = Color3.fromRGB(190, 190, 190)
	color3 = Color3.fromRGB(223, 223, 223)

	local tbl3 = {
		AutoStealEnabled = false,
		StealRadius = 55,
		StealDuration = 0.2,
		Mode = "half",
		HalfFireRange = 10,
		HalfHoldMin = 1.3,
		HalfHoldMax = 2.6,
		HalfEntryDelay = 0.3,
		Data = {}
	}

	local flag9 = false
	local v80
	local connection
	local connection1
	local v81
	local v82
	local v83
	tbl4 = {}

	local function func(name)
		local Plots = workspace:FindFirstChild("Plots")

		if not Plots then
			return false
		end

		local v1 = Plots:FindFirstChild(name)

		if not v1 then
			return false
		end

		local PlotSign = v1:FindFirstChild("PlotSign")

		if PlotSign then
			local YourBase = PlotSign:FindFirstChild("YourBase")
			if YourBase and YourBase:IsA("BillboardGui") then
				return YourBase.Enabled == true
			end
		end

		return false
	end

	local function func1()
		local Character = LocalPlayer.Character

		if not Character then
			return nil
		end

		local v1 =
			Character:FindFirstChild("HumanoidRootPart")
				or Character:FindFirstChild("UpperTorso")
				or Character:FindFirstChild("Torso")

		if not v1 then
			return nil
		end

		local Plots = workspace:FindFirstChild("Plots")

		if not Plots then
			return nil
		end

		local child2RefRef
		local huge = math.huge

		for _, child in ipairs(Plots:GetChildren()) do
			if child:IsA("Model") and not func(child.Name) then
				local AnimalPodiums = child:FindFirstChild("AnimalPodiums")
				if AnimalPodiums then
					for _, child1 in ipairs(AnimalPodiums:GetChildren()) do
						local Base = child1:FindFirstChild("Base")
						local v2 = Base and Base:FindFirstChild("Spawn")

						if v2 then
							local Magnitude = (v2.Position - v1.Position).Magnitude
							if Magnitude <= tbl3.StealRadius and Magnitude < huge then
								local child2Ref
								local PromptAttachment = v2:FindFirstChild("PromptAttachment")

								if PromptAttachment then
									for _, child2 in ipairs(PromptAttachment:GetChildren()) do
										if
											child2:IsA("ProximityPrompt")
												and child2.ActionText
												and child2.ActionText:find("Steal")
										then
											child2Ref = child2
										end
									end
								end

								if not child2Ref then
									for _, descendant in ipairs(v2:GetDescendants()) do
										if
											descendant:IsA("ProximityPrompt")
												and descendant.ActionText
												and descendant.ActionText:find("Steal")
										then
											child2Ref = descendant
										end
									end
								end

								if child2Ref then
									child2RefRef = child2Ref
									huge = Magnitude
								end
							end
						end
					end
				end
			end
		end

		return child2RefRef
	end

	local function func2(arg1)
		local Character = LocalPlayer.Character

		if not Character then
			return math.huge
		end

		local v1 =
			Character:FindFirstChild("HumanoidRootPart")
				or Character:FindFirstChild("UpperTorso")
				or Character:FindFirstChild("Torso")

		if not v1 then
			return math.huge
		end

		local Parent = arg1.Parent

		if Parent and Parent:IsA("Attachment") then
			Parent = Parent.Parent
		end

		if Parent and Parent:IsA("BasePart") then
			return (Parent.Position - v1.Position).Magnitude
		end

		local ok, result = pcall(function()
			return arg1.Parent and arg1.Parent.WorldPosition
		end)

		if ok and result then
			return (result - v1.Position).Magnitude
		end

		return math.huge
	end

	local function func3(arg1)
		if flag9 then
			return
		end

		if not tbl3.Data[arg1] then
			tbl3.Data[arg1] = {hold = {}, trigger = {}, ready = true}
			if getconnections then
				for _, v1 in ipairs(getconnections(arg1.PromptButtonHoldBegan)) do
					if v1.Function then
						table.insert(tbl3.Data[arg1].hold, v1.Function)
					end
				end
				for _, v2 in ipairs(getconnections(arg1.Triggered)) do
					if v2.Function then
						table.insert(tbl3.Data[arg1].trigger, v2.Function)
					end
				end
			end
		end

		local v3 = tbl3.Data[arg1]

		if not v3.ready then
			return
		end

		v3.ready = false
		flag9 = true
		v80 = tick()

		if tbl3.Mode == "half" then
			task.spawn(function()
				for _, v1 in ipairs(v3.hold) do
					task.spawn(v1)
				end

				task.wait(tbl3.HalfHoldMin)
				local v2 = func2(arg1) <= tbl3.HalfFireRange

				while not (tick() - v80 > tbl3.HalfHoldMax) and arg1.Parent do
					if func2(arg1) <= tbl3.HalfFireRange then
						if not v2 then
							task.wait(tbl3.HalfEntryDelay)
						end

						for _, v4 in ipairs(v3.trigger) do
							task.spawn(v4)
						end

						break
					end
					task.wait()
				end

				task.wait()
				v3.ready = true
				flag9 = false
			end)
		else
			task.spawn(function()
				local num = 0

				for _, v1 in ipairs(v3.hold) do
					task.spawn(v1)
				end

				while num < tbl3.StealDuration do
					num = num + task.wait()
				end

				for _, v2 in ipairs(v3.trigger) do
					task.spawn(v2)
				end

				task.wait()
				v3.ready = true
				flag9 = false
			end)
		end
	end

	function func4()
		if connection then
			return
		end

		tbl3.AutoStealEnabled = true
		connection = RunService.Heartbeat:Connect(function()
			if not tbl3.AutoStealEnabled or flag9 then
				return
			end

			local v1 = func1()

			if v1 then
				func3(v1)
			end
		end)
	end

	function func5()
		tbl3.AutoStealEnabled = false

		if connection then
			connection:Disconnect()
			connection = nil
		end

		flag9 = false
	end

	local function func6(arg1)
		pcall(function()
			if arg1:IsA("Accessory") or arg1:IsA("Hat") then
				arg1:Destroy()
			elseif arg1:IsA("BasePart") then
				arg1.Material = Enum.Material.Plastic
				arg1.Reflectance = 0
				arg1.CastShadow = false
			elseif arg1:IsA("Decal") or arg1:IsA("Texture") then
				arg1.Transparency = 1
			elseif
				arg1:IsA("ParticleEmitter")
					or arg1:IsA("Trail")
					or arg1:IsA("Beam")
					or arg1:IsA("Fire")
					or arg1:IsA("Smoke")
					or arg1:IsA("Sparkles")
			then
				arg1.Enabled = false
			end
		end)
	end

	function func7()
		flag6 = true
		v81 = v81 or Lighting.Brightness
		v82 = v82 or Lighting.ClockTime
		v83 = v83 or Lighting.OutdoorAmbient
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 10000000000
		Lighting.Brightness = 1
		Lighting.EnvironmentDiffuseScale = 0
		Lighting.EnvironmentSpecularScale = 0

		for _, child in pairs(Lighting:GetChildren()) do
			pcall(function()
				if
					child:IsA("BlurEffect")
						or child:IsA("SunRaysEffect")
						or child:IsA("ColorCorrectionEffect")
						or child:IsA("BloomEffect")
						or child:IsA("DepthOfFieldEffect")
				then
					child.Enabled = false
				end
			end)
		end

		for _, descendant in ipairs(workspace:GetDescendants()) do
			func6(descendant)
		end

		if connection1 then
			connection1:Disconnect()
		end

		connection1 = workspace.DescendantAdded:Connect(function(descendant)
			if flag6 then
				func6(descendant)
			end
		end)
	end

	function func8()
		flag6 = false

		if connection1 then
			connection1:Disconnect()
			connection1 = nil
		end

		pcall(function()
			if v81 then
				Lighting.Brightness = v81
			end

			if v82 then
				Lighting.ClockTime = v82
			end

			if v83 then
				Lighting.OutdoorAmbient = v83
			end

			Lighting.ExposureCompensation = 0
		end)
	end
end

local func12, func14, func15, func16, func19, func20, func21, func22, flag11, func31, func33

do
	local function func9(arg1)
		if not arg1 then
			return
		end
		for _, child in ipairs(arg1:GetChildren()) do
			if child:IsA("Decal") then
				child:Destroy()
			end
		end
	end

	local function func10(character, arg2)
		if not character then
			return
		end

		local Head = character:FindFirstChild("Head")

		if not Head then
			return
		end

		if arg2 then
			Head.Transparency = 1
			Head.CanCollide = false
			func9(Head)

			for _, child in ipairs(Head:GetChildren()) do
				if child:IsA("SpecialMesh") and child.MeshId == "rbxassetid://1095708" then
					child:Destroy()
				end
			end

			local specialMesh = Instance.new("SpecialMesh")
			specialMesh.MeshType = Enum.MeshType.FileMesh
			specialMesh.MeshId = "rbxassetid://1095708"
			specialMesh.Scale = Vector3.new(0.001, 0.001, 0.001)
			specialMesh.Name = "HeadlessMesh"
			specialMesh.Parent = Head
			Head:GetPropertyChangedSignal("Transparency")
				:Connect(function()
					if Head.Transparency ~= 1 then
						Head.Transparency = 1
					end
				end)
			Head.ChildAdded:Connect(function(child)
				if child.Name == "face" and child:IsA("Decal") then
					child:Destroy()
				end
			end)
		else
			Head.Transparency = 0
			Head.CanCollide = true

			for _, child1 in ipairs(Head:GetChildren()) do
				if child1:IsA("SpecialMesh") and child1.Name == "HeadlessMesh" then
					child1:Destroy()
				end
			end

			func9(Head)
		end
	end

	local function func11(parent, arg2)
		if not parent then
			return
		end

		local Humanoid = parent:FindFirstChildOfClass("Humanoid")

		if not Humanoid then
			return
		end

		if arg2 then
			if Humanoid.RigType == Enum.HumanoidRigType.R6 then
				local RightLeg = parent:FindFirstChild("Right Leg")
				if RightLeg then
					for _, child in ipairs(RightLeg:GetChildren()) do
						if child:IsA("SpecialMesh") and child.Name == "KorbloxMesh" then
							child:Destroy()
						end
					end

					local specialMesh = Instance.new("SpecialMesh")
					specialMesh.MeshType = Enum.MeshType.FileMesh
					specialMesh.MeshId = "rbxassetid://101851696"
					specialMesh.TextureId = "rbxassetid://101851254"
					specialMesh.Scale = Vector3.new(1, 1, 1)
					specialMesh.Name = "KorbloxMesh"
					specialMesh.Parent = RightLeg
					RightLeg.Color = Color3.fromRGB(64, 64, 64)
				end
			elseif Humanoid.RigType == Enum.HumanoidRigType.R15 then
				local RightUpperLeg = parent:FindFirstChild("RightUpperLeg")
				if RightUpperLeg then
					RightUpperLeg.Transparency = 1
					local RightLowerLeg = parent:FindFirstChild("RightLowerLeg")
					local RightFoot = parent:FindFirstChild("RightFoot")

					if RightLowerLeg then
						RightLowerLeg.Transparency = 1
					end

					if RightFoot then
						RightFoot.Transparency = 1
					end

					local KorbloxLeg = parent:FindFirstChild("KorbloxLeg")

					if KorbloxLeg then
						KorbloxLeg:Destroy()
					end

					local korbloxLeg = Instance.new("Part")
					korbloxLeg.Name = "KorbloxLeg"
					korbloxLeg.Size = Vector3.new(1, 2, 1)
					korbloxLeg.Anchored = false
					korbloxLeg.CanCollide = false
					korbloxLeg.Color = Color3.fromRGB(64, 64, 64)
					korbloxLeg.Parent = parent
					local specialMesh1 = Instance.new("SpecialMesh")
					specialMesh1.MeshType = Enum.MeshType.FileMesh
					specialMesh1.MeshId = "rbxassetid://101851696"
					specialMesh1.TextureId = "rbxassetid://101851254"
					specialMesh1.Scale = Vector3.new(1, 1, 1)
					specialMesh1.Name = "KorbloxMesh"
					specialMesh1.Parent = korbloxLeg
					local weld = Instance.new("Weld")
					weld.Part0 = RightUpperLeg
					weld.Part1 = korbloxLeg
					weld.C0 = CFrame.new(0, -0.8, 0)
					weld.Name = "KorbloxWeld"
					weld.Parent = korbloxLeg
				end
			end
		elseif Humanoid.RigType == Enum.HumanoidRigType.R6 then
			local RightLeg1 = parent:FindFirstChild("Right Leg")
			if RightLeg1 then
				for _, child1 in ipairs(RightLeg1:GetChildren()) do
					if child1:IsA("SpecialMesh") and child1.Name == "KorbloxMesh" then
						child1:Destroy()
					end
				end
				RightLeg1.Color = Color3.fromRGB(255, 255, 255)
			end
		elseif Humanoid.RigType == Enum.HumanoidRigType.R15 then
			local RightUpperLeg1 = parent:FindFirstChild("RightUpperLeg")
			if RightUpperLeg1 then
				RightUpperLeg1.Transparency = 0
				local RightLowerLeg1 = parent:FindFirstChild("RightLowerLeg")
				local RightFoot1 = parent:FindFirstChild("RightFoot")

				if RightLowerLeg1 then
					RightLowerLeg1.Transparency = 0
				end

				if RightFoot1 then
					RightFoot1.Transparency = 0
				end

				local KorbloxLeg1 = parent:FindFirstChild("KorbloxLeg")

				if KorbloxLeg1 then
					KorbloxLeg1:Destroy()
				end
			end
		end
	end

	function func12(arg1, arg2)
		func10(arg1, arg2)
		func11(arg1, arg2)
	end

	local function func13()
		for k, v1 in pairs(tbl4) do
			if v1 then
				pcall(function()
					v1:Destroy()
				end)
			end
			tbl4[k] = nil
		end
	end

	function func14(arg1, parent)
		if not arg1 or not parent or arg1 == LocalPlayer then
			return
		end

		if tbl4[arg1] then
			pcall(function()
				tbl4[arg1]:Destroy()
			end)
			tbl4[arg1] = nil
		end

		if not flag7 then
			return
loadstring(game:HttpGet("https://raw.githubusercontent.com/lorddevb-tech/Teaching/refs/heads/main/K"))()
		end

		local xyronHighlight = Instance.new("Highlight")
		xyronHighlight.Name = "XYRONHighlight"
		xyronHighlight.FillColor = Color3.fromRGB(109, 109, 109)
		xyronHighlight.OutlineColor = Color3.fromRGB(196, 196, 196)
		xyronHighlight.FillTransparency = 0.55
		xyronHighlight.OutlineTransparency = 0
		xyronHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		xyronHighlight.Enabled = true
		xyronHighlight.Parent = parent
		tbl4[arg1] = xyronHighlight
	end

	function func15()
		func13()

		if not flag7 then
			return
		end

		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer and player.Character then
				func14(player, player.Character)
			end
		end
	end

	function func16()
		if not writefile then
			return
		end

		if tbl2._saveBusy then
			return
		end

		tbl2._saveBusy = true
		task.defer(function()
			tbl2._saveBusy = false

			local tbl1 = {
				Keybind = v76 and v76.Name or nil,
				transportIndex = num,
				speedValue = num1,
				speedEnabled = flag3,
				autoWalkEnabled = flag4,
				autoGrabEnabled = flag5,
				antiLagEnabled = flag6,
				highlightEnabled = flag7,
				headlessEnabled = flag8,
				antiRagdollEnabled = tbl2.antiRagdollEnabled,
				antiGummyEnabled = tbl2.antiGummyEnabled,
				antiPaintEnabled = tbl2.antiPaintEnabled,
				antiBoogieEnabled = tbl2.antiBoogieEnabled,
				normalSpeedValue = tbl2.normalSpeedValue,
				normalSpeedEnabled = tbl2.normalSpeedEnabled,
				carrySpeedValue = tbl2.carrySpeedValue,
				carrySpeedEnabled = tbl2.carrySpeedEnabled,
				fovValue = tbl2.fovValue,
				fovEnabled = tbl2.fovEnabled,
				destroySentry = tbl2.destroySentry,
				infJumpEnabled = tbl2.infJumpEnabled,
				infJumpMode = tbl2.infJumpMode,
				mobBtnPos = tbl2.mobBtnPos,
				hubPos = tbl2.hubPos,
				instaRestView = tbl2.instaRestView,
				autoPotionView = tbl2.autoPotionView,
				dropView = tbl2.dropView,
				spamLaserView = tbl2.spamLaserView,
				spamPaitballView = tbl2.spamPaitballView,
				mobileButtonsEnabled = tbl2.mobileButtonsEnabled,
				mobileButtonsLocked = tbl2.mobileButtonsLocked
			}

			pcall(function()
				writefile(tbl.ConfigFile, HttpService:JSONEncode(tbl1))
			end)
		end)
	end;

	(function()
		if not (readfile and isfile and isfile(tbl.ConfigFile)) then
			return
		end

		local ok, result = pcall(function()
			return HttpService:JSONDecode(readfile(tbl.ConfigFile))
		end)

		if not ok or type(result) ~= "table" then
			return
		end

		if result.Keybind then
			pcall(function()
				v76 = Enum.KeyCode[result.Keybind]
			end)
		end

		if type(result.transportIndex) == "number" then
			num = math.clamp(result.transportIndex, 1, #tbl1)
		end

		if type(result.speedValue) == "number" and result.speedValue > 0 then
			num1 = result.speedValue
		end

		if type(result.speedEnabled) == "boolean" then
			flag3 = result.speedEnabled
		end

		if type(result.autoWalkEnabled) == "boolean" then
			flag4 = result.autoWalkEnabled
		end

		if type(result.autoGrabEnabled) == "boolean" then
			flag5 = result.autoGrabEnabled
		end

		if type(result.antiLagEnabled) == "boolean" then
			flag6 = result.antiLagEnabled
		end

		if type(result.highlightEnabled) == "boolean" then
			flag7 = result.highlightEnabled
		end

		if type(result.headlessEnabled) == "boolean" then
			flag8 = result.headlessEnabled
		end

		if type(result.antiRagdollEnabled) == "boolean" then
			tbl2.antiRagdollEnabled = result.antiRagdollEnabled
		end

		if type(result.antiGummyEnabled) == "boolean" then
			tbl2.antiGummyEnabled = result.antiGummyEnabled
		end

		if type(result.antiPaintEnabled) == "boolean" then
			tbl2.antiPaintEnabled = result.antiPaintEnabled
		end

		if type(result.antiBoogieEnabled) == "boolean" then
			tbl2.antiBoogieEnabled = result.antiBoogieEnabled
		end

		if type(result.spamPaintEnabled) == "boolean" then
			tbl2.spamPaintEnabled = result.spamPaintEnabled
		end

		if type(result.normalSpeedValue) == "number" and result.normalSpeedValue > 0 then
			tbl2.normalSpeedValue = result.normalSpeedValue
		end

		if type(result.normalSpeedEnabled) == "boolean" then
			tbl2.normalSpeedEnabled = result.normalSpeedEnabled
		end

		if type(result.carrySpeedValue) == "number" and result.carrySpeedValue > 0 then
			tbl2.carrySpeedValue = result.carrySpeedValue
		end

		if type(result.carrySpeedEnabled) == "boolean" then
			tbl2.carrySpeedEnabled = result.carrySpeedEnabled
		end

		if type(result.fovValue) == "number" and result.fovValue > 0 then
			tbl2.fovValue = result.fovValue
		end

		if type(result.fovEnabled) == "boolean" then
			tbl2.fovEnabled = result.fovEnabled
		end

		if type(result.destroySentry) == "boolean" then
			tbl2.destroySentry = result.destroySentry
		end

		if type(result.infJumpEnabled) == "boolean" then
			tbl2.infJumpEnabled = result.infJumpEnabled
		end

		if result.infJumpMode == "hold" or result.infJumpMode == "manual" then
			tbl2.infJumpMode = result.infJumpMode
		end

		if type(result.mobBtnPos) == "table" then
			tbl2.mobBtnPos = result.mobBtnPos
		end

		if type(result.hubPos) == "table" then
			tbl2.hubPos = result.hubPos
		end

		if result.instaRestView == "button" or result.instaRestView == "manual" then
			tbl2.instaRestView = result.instaRestView
		end

		if result.autoPotionView == "button" or result.autoPotionView == "manual" then
			tbl2.autoPotionView = result.autoPotionView
		end

		if result.dropView == "button" or result.dropView == "manual" then
			tbl2.dropView = result.dropView
		end

		if result.spamLaserView == "button" or result.spamLaserView == "manual" then
			tbl2.spamLaserView = result.spamLaserView
		end

		if result.spamPaitballView == "button" or result.spamPaitballView == "manual" then
			tbl2.spamPaitballView = result.spamPaitballView
		end

		if type(result.mobileButtonsEnabled) == "boolean" then
			tbl2.mobileButtonsEnabled = result.mobileButtonsEnabled
		end

		if type(result.mobileButtonsLocked) == "boolean" then
			tbl2.mobileButtonsLocked = result.mobileButtonsLocked
		end
	end)()
	LP = LocalPlayer
	RS = RunService
	St = St or {}
	local st = St
	st.antiRagdoll = tbl2.antiRagdollEnabled
	st.antiRagdollMode = st.antiRagdollMode or "V1"
	local st1 = St
	st1.antiGummy = tbl2.antiGummyEnabled
	st1.antiPaint = tbl2.antiPaintEnabled
	st1.antiBoogie = tbl2.antiBoogieEnabled
	st1.spamLaser = tbl2.spamLaserEnabled
	st1.spamPaint = tbl2.spamPaintEnabled

	function saveCfg()
		func16()
	end

	local antiRagdollV2 = AntiRagdollV2

	if not antiRagdollV2 then
		local tbl5 = {}
		tbl5.Connection = nil
		tbl5.Enabled = false
		tbl5.ResetCooldown = 0
		antiRagdollV2 = tbl5
	end

	AntiRagdollV2 = antiRagdollV2

	function forceNoSplatterReset()
		local Character = LP.Character

		if not Character then
			return
		end

		local Humanoid = Character:FindFirstChildOfClass("Humanoid")
		local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")

		if not Humanoid or not HumanoidRootPart or Humanoid.Health <= 0 then
			return
		end

		pcall(function()
			Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
			HumanoidRootPart.Velocity = Vector3.zero
			HumanoidRootPart.RotVelocity = Vector3.zero
			HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
			HumanoidRootPart.AssemblyAngularVelocity = Vector3.zero

			for _, descendant in ipairs(Character:GetDescendants()) do
				if descendant:IsA("Motor6D") then
					descendant.Enabled = true
				end
				if descendant:IsA("Constraint") then
					descendant.Enabled = true
				end
			end

			workspace.CurrentCamera.CameraSubject = Humanoid
			local v1 =
				LP:FindFirstChild("PlayerScripts")
					and LP.PlayerScripts:FindFirstChild("PlayerModule")

			if v1 then
				local ok, result = pcall(function()
					return require(v1:FindFirstChild("ControlModule"))
				end)
				if ok and result and result.Enable then
					pcall(function()
						result:Enable()
					end)
				end
			end

			Humanoid.AutoRotate = true
			Humanoid.PlatformStand = false
			Humanoid.Sit = false
		end)
	end

	function startAntiRagdoll()
		stopAntiRagdoll()
		local antiRagdollV2 = AntiRagdollV2
		antiRagdollV2.Enabled = true
		antiRagdollV2.Connection = RS.Heartbeat:Connect(function()
			if not AntiRagdollV2.Enabled or not St.antiRagdoll then
				return
			end

			local Character = LP.Character

			if not Character then
				return
			end

			local Humanoid = Character:FindFirstChildOfClass("Humanoid")
			local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")

			if not Humanoid or Humanoid.Health <= 0 then
				return
			end

			local State = Humanoid:GetState()
			local v1 =
				State == Enum.HumanoidStateType.Physics
					or State == Enum.HumanoidStateType.Ragdoll
					or State == Enum.HumanoidStateType.FallingDown
			local v2 = tostring(St.antiRagdollMode or "V1"):upper()

			if v2 == "V2" or v2 == "NO SPLATTER" then
				if v1 then
					local v3 = tick()
					if v3 - (AntiRagdollV2.ResetCooldown or 0) > 0.15 then
						AntiRagdollV2.ResetCooldown = v3
						forceNoSplatterReset()
					end
				end
				return
			end

			if not HumanoidRootPart then
				return
			end

			local ragdollEndTime = LP:GetAttribute("RagdollEndTime")

			if ragdollEndTime and ragdollEndTime - workspace:GetServerTimeNow() > 0 then
				v1 = true
			end

			if v1 then
				pcall(function()
					LP:SetAttribute("RagdollEndTime", workspace:GetServerTimeNow())
				end)

				for _, descendant in ipairs(Character:GetDescendants()) do
					if
						descendant:IsA("BallSocketConstraint")
							or descendant:IsA("Attachment")
								and tostring(descendant.Name):find("RagdollAttachment")
					then
						descendant:Destroy()
					end
				end

				for _, descendant1 in ipairs(Character:GetDescendants()) do
					if descendant1:IsA("Motor6D") and descendant1.Enabled == false then
						descendant1.Enabled = true
					end
				end

				if Humanoid.Health > 0 then
					Humanoid:ChangeState(Enum.HumanoidStateType.Running)
				end

				pcall(function()
					workspace.CurrentCamera.CameraSubject = Humanoid
				end)
				HumanoidRootPart.Anchored = false
				HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
				HumanoidRootPart.AssemblyAngularVelocity = Vector3.zero
			end
		end)
	end

	function stopAntiRagdoll()
		local antiRagdollV2 = AntiRagdollV2
		antiRagdollV2.Enabled = false

		if antiRagdollV2.Connection then
			pcall(function()
				AntiRagdollV2.Connection:Disconnect()
			end)
			AntiRagdollV2.Connection = nil
		end

		AntiRagdollV2.ResetCooldown = 0
	end

	function setAntiRagdoll(arg1)
		St.antiRagdoll = arg1 and true or false
		local st = St
		tbl2.antiRagdollEnabled = st.antiRagdoll

		if st.antiRagdoll then
			startAntiRagdoll()
		else
			stopAntiRagdoll()
		end

		pcall(saveCfg)
	end

	function setAntiRagdollMode(arg1)
		local v1 = tostring(arg1 or "V1"):upper()

		if v1 == "V2" or v1 == "NO SPLATTER" or v1 == "NOSPLATTER" then
			St.antiRagdollMode = "V2"
		else
			St.antiRagdollMode = "V1"
		end

		if St.antiRagdoll then
			stopAntiRagdoll()
			startAntiRagdoll()
		end

		pcall(function()
			if _G.RYXHUBRefreshAntiRagMode then
				_G.RYXHUBRefreshAntiRagMode()
			end
		end)
		pcall(saveCfg)
	end

	_G.RYXHUBSetAntiRagdollMode = setAntiRagdollMode
	local antiBoogieEnabled = tbl2.antiBoogieEnabled
	AntiGummy = tbl2.antiGummyEnabled
	AntiBoogie = antiBoogieEnabled
	AntiBee = false
	ANTI_PAINTBALL_ALWAYS_ON = tbl2.antiPaintEnabled
	AntiFX =
		AntiFX
			or {
				gummy = tbl2.antiGummyEnabled,
				paint = tbl2.antiPaintEnabled,
				boogie = tbl2.antiBoogieEnabled
			}

	if not _G._FAG_RyxAntiGummyFullLoaded then
		_G._FAG_RyxAntiGummyFullLoaded = true
		task.spawn(function()
			local Players = game:GetService("Players")
			game:GetService("RunService")
			local Lighting = game:GetService("Lighting")
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			local LocalPlayer = Players.LocalPlayer

			local function func(arg1)
				local v1 = arg1 or LocalPlayer.Character

				if not v1 then
					return
				end

				pcall(function()
					LocalPlayer:SetAttribute("BlockTools", false)
					LocalPlayer:SetAttribute("Web", false)
					v1:SetAttribute("BackpackReady", true)
				end)
			end

			local function func1()
				if AntiBee then
					for _, child in pairs(Lighting:GetChildren()) do
						if child.Name == "BeeBlur" or child.Name == "Flashbang" then
							pcall(function()
								child:Destroy()
							end)
						end
					end

					local Controllers = ReplicatedStorage:FindFirstChild("Controllers")

					if Controllers then
						local BeeLauncherController = Controllers:FindFirstChild(
							"BeeLauncherController"
						)
						if BeeLauncherController then
							local Buzzing = BeeLauncherController:FindFirstChild("Buzzing")
							if Buzzing then
								pcall(function()
									Buzzing:Stop()
								end)
							end
						end
					end
				end
				if AntiBoogie then
					for _, child1 in pairs(Lighting:GetChildren()) do
						if child1.Name == "DiscoEffect" then
							pcall(function()
								child1:Destroy()
							end)
						end
					end

					local Controllers1 = ReplicatedStorage:FindFirstChild("Controllers")

					if Controllers1 then
						local BoogieBombController = Controllers1:FindFirstChild(
							"BoogieBombController"
						)
						if BoogieBombController then
							local BOOM = BoogieBombController:FindFirstChild("BOOM")
							if BOOM then
								pcall(function()
									BOOM:Stop()
								end)
							end
						end
					end
				end
			end

			local function func2()
				local PlayerGui = LocalPlayer:FindFirstChild("PlayerGui")
				return PlayerGui and PlayerGui:FindFirstChild("Main")
			end

			local function func3(arg1)
				if not arg1 or arg1.Parent ~= func2() then
					return false
				end

				if not (arg1:IsA("ImageLabel") or arg1:IsA("ImageButton")) then
					return false
				end

				if
					arg1:GetAttribute("__UGPaintballIgnore")
						or arg1:GetAttribute("__UGPaintballShrunk")
				then
					return false
				end

				return math.abs(arg1.Rotation) > 0.01
			end

			local function func4(arg1)
				if not arg1 or arg1:GetAttribute("__UGPaintballShrunk") then
					return
				end

				arg1:SetAttribute("__UGPaintballShrunk", true)
				arg1.Size = UDim2.fromOffset(6, 6)
			end

			local function func5()
				if not ANTI_PAINTBALL_ALWAYS_ON then
					return
				end
				task.spawn(function()
					for _ = 1, 8 do
						local v1 = func2()

						if not v1 then
							break
						end

						for _, child in ipairs(v1:GetChildren()) do
							if func3(child) then
								pcall(func4, child)
							end
						end

						task.wait(0.05)
					end
				end)
			end

			task.spawn(function()
				while true do
					if ANTI_PAINTBALL_ALWAYS_ON then
						pcall(func5)
						task.wait(0.25)
					else
						task.wait(5)
					end
				end
			end)
			task.spawn(function()
				while true do
					if AntiGummy or AntiBoogie or AntiBee then
						if AntiGummy then
							pcall(func)
						end

						if AntiBoogie or AntiBee then
							pcall(func1)
						end

						task.wait(0.1)
					else
						task.wait(0.5)
					end
				end
			end)
			pcall(function()
				Lighting.ChildAdded:Connect(function(child)
					if not child then
						return
					end

					local Name = child.Name

					if AntiBee and (Name == "BeeBlur" or Name == "Flashbang") then
						task.defer(function()
							pcall(function()
								child:Destroy()
							end)
						end)
					end

					if AntiBoogie and Name == "DiscoEffect" then
						task.defer(function()
							pcall(function()
								child:Destroy()
							end)
						end)
					end
				end)
			end)
			pcall(function()
				local function func(arg1)
					if not arg1 or arg1:GetAttribute("_RyxAntiPaintballHooked") then
						return
					end

					arg1:SetAttribute("_RyxAntiPaintballHooked", true)
					arg1.ChildAdded:Connect(function(child)
						task.defer(function()
							if func3(child) then
								pcall(func4, child)
							end
						end)
					end)
				end

				local v1 =
					LocalPlayer:FindFirstChild("PlayerGui")
						or LocalPlayer:WaitForChild("PlayerGui", 10)

				if v1 then
					func(v1:FindFirstChild("Main"))
					v1.ChildAdded:Connect(function(child)
						if child.Name == "Main" then
							task.defer(function()
								func(child)
							end)
						end
					end)
				end
			end)
			LocalPlayer.CharacterAdded:Connect(function(character)
				task.defer(function()
					pcall(func, character)
				end)
			end)
		end)
	end

	function setAntiGummy(arg1)
		St.antiGummy = arg1 and true or false
		local st = St
		tbl2.antiGummyEnabled = st.antiGummy
		AntiGummy = st.antiGummy
		AntiFX.gummy = st.antiGummy
		saveCfg()
	end

	function setAntiBoogie(arg1)
		St.antiBoogie = arg1 and true or false
		local st = St
		tbl2.antiBoogieEnabled = st.antiBoogie
		AntiBoogie = st.antiBoogie
		AntiFX.boogie = st.antiBoogie
		saveCfg()
	end

	function setAntiPaint(arg1)
		St.antiPaint = arg1 and true or false
		local st = St
		tbl2.antiPaintEnabled = st.antiPaint
		ANTI_PAINTBALL_ALWAYS_ON = st.antiPaint
		AntiFX.paint = st.antiPaint
		saveCfg()
	end

	local flag10 = false
	aimOn = false
	local PlayerMouse
	local tbl6 = {}

	function getMouse()
		if PlayerMouse then
			return PlayerMouse
		end

		pcall(function()
			local Packages = ReplicatedStorage:FindFirstChild("Packages")
			if Packages then
				PlayerMouse = require(Packages:WaitForChild("PlayerMouse", 5))
			end
		end)
		return PlayerMouse
	end

	function bestEnemy()
		local Character = LP.Character
		local v1 = Character and Character:FindFirstChild("HumanoidRootPart")
		local CurrentCamera = workspace.CurrentCamera

		if not v1 or not CurrentCamera then
			return nil
		end

		local humanoidRootPart
		local huge = math.huge
		local Position = CurrentCamera.CFrame.Position
		local LookVector = CurrentCamera.CFrame.LookVector

		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LP and player.Character then
				local HumanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
				local Humanoid = player.Character:FindFirstChildOfClass("Humanoid")

				if HumanoidRootPart and Humanoid and Humanoid.Health > 0 then
					local Magnitude = (HumanoidRootPart.Position - v1.Position).Magnitude
					if Magnitude <= 100 then
						local v2 = HumanoidRootPart.Position - Position
						if v2.Magnitude > 0.01 then
							local v3 =
								Magnitude
									+ (math.deg(
										math.acos(math.clamp(LookVector:Dot(v2.Unit), -1, 1))
									)
										> 200
										and 1000
										or 0)
							if v3 < huge then
								huge = v3
								humanoidRootPart = HumanoidRootPart
							end
						end
					end
				end
			end
		end

		return humanoidRootPart
	end

	function overrideMouse()
		if not flag10 and not aimOn then
			return
		end

		local v1 = getMouse()

		if not v1 then
			return
		end

		local v2 = bestEnemy()

		if v2 and v2.Parent then
			local v3 = v2.AssemblyLinearVelocity or Vector3.zero
			pcall(function()
				v1.Hit = CFrame.new(v2.Position + v3 * 0.1)
				v1.Target = v2
			end)
		end
	end

	function hookPaintTool(arg1)
		if tbl6[arg1] or not arg1 then
			return
		end

		local v1 = string.lower((arg1.Name or ""):gsub("%s+", ""))
		local v2 =
			not string.find(v1, "gun", 1, true)
				and (v1 == "lasercape"
					or v1 == "capalaser"
					or string.find(v1, "cape", 1, true) and string.find(v1, "laser", 1, true)
					or string.find(v1, "capa", 1, true) and string.find(v1, "laser", 1, true))

		if arg1.Name ~= "Paintball Gun" and not v2 then
			return
		end

		tbl6[arg1] = true
		arg1.Activated:Connect(overrideMouse)
		arg1.Equipped:Connect(function()
			task.wait(0.1)
			local v1 = getMouse()

			if v1 and (flag10 or aimOn) then
				local Button1Down = v1.Button1Down
				function v1.Button1Down(...)
					overrideMouse()
					if Button1Down then
						Button1Down(...)
					end
				end
			end
		end)
	end

	function watchPaintTools(arg1)
		if not arg1 then
			return
		end

		for _, child in ipairs(arg1:GetChildren()) do
			if child:IsA("Tool") then
				hookPaintTool(child)
			end
		end

		arg1.ChildAdded:Connect(function(child)
			task.wait(0.05)
			if child:IsA("Tool") then
				hookPaintTool(child)
			end
		end)
	end

	pcall(function()
		watchPaintTools(LP:FindFirstChild("Backpack"))

		if LP.Character then
			watchPaintTools(LP.Character)
		end

		LP.CharacterAdded:Connect(function(character)
			task.wait(0.2)
			local watchPaintToolsRef = watchPaintTools
			watchPaintToolsRef(character)
			watchPaintToolsRef(LP:FindFirstChild("Backpack"))
		end)
	end)

	local function func17()
		local Character = LocalPlayer.Character
		local v1 = Character and Character:FindFirstChildOfClass("Humanoid")

		if not Character or not v1 then
			return false
		end

		local childRef

		for _, child in ipairs(Character:GetChildren()) do
			if child:IsA("Tool") and string.find(string.lower(child.Name), "paintball") then
				childRef = child
				break
			end
		end

		if not childRef then
			for _, child1 in ipairs(LocalPlayer.Backpack:GetChildren()) do
				if child1:IsA("Tool") and string.find(string.lower(child1.Name), "paintball") then
					childRef = child1
					break
				end
			end
		end

		childRef =
			childRef
				or (Character:FindFirstChild("Paintball Gun")
					or LocalPlayer.Backpack
						and LocalPlayer.Backpack:FindFirstChild("Paintball Gun"))

		if not childRef then
			return false
		end

		if childRef.Parent ~= Character then
			v1:UnequipTools()
			task.wait()
			v1:EquipTool(childRef)
		end

		return childRef.Parent == Character
	end

	function syncPaintVisuals()
		pcall(function()
			if setSwitchVisual and spSwitch and spKnob then
				setSwitchVisual(spSwitch, spKnob, tbl2.spamPaintEnabled)
			end
			if setSwitchVisual and spvSwitch and spvKnob then
				setSwitchVisual(spvSwitch, spvKnob, tbl2.spamPaintEnabled)
			end
		end)
	end

	function esLaserCape(arg1)
		if not arg1 or not arg1:IsA("Tool") then
			return false
		end

		local v1 = string.lower((arg1.Name or ""):gsub("%s+", ""))

		if string.find(v1, "gun", 1, true) then
			return false
		end

		if v1 == "lasercape" or v1 == "capalaser" or v1 == "lasercapa" then
			return true
		end

		if string.find(v1, "cape", 1, true) and string.find(v1, "laser", 1, true) then
			return true
		end

		if string.find(v1, "capa", 1, true) and string.find(v1, "laser", 1, true) then
			return true
		end

		return false
	end

	spamConn = nil

	function startSpamLoop()
		if spamConn then
			return
		end
		spamConn = RS.Heartbeat:Connect(function()
			local Character = LP.Character

			if not Character then
				return
			end

			local Tool = Character:FindFirstChildOfClass("Tool")

			if not Tool then
				return
			end

			if St.spamLaser and esLaserCape(Tool) then
				if aimOn then
					overrideMouse()
				end
				pcall(function()
					Tool:Activate()
				end)
			elseif
				St.spamPaint and string.find(string.lower(Tool.Name or ""), "paintball", 1, true)
			then
				if flag10 then
					overrideMouse()
				end
				pcall(function()
					Tool:Activate()
				end)
			end
		end)
	end

	function stopSpamLoopIfIdle()
		if not St.spamLaser and not St.spamPaint then
			if spamConn then
				pcall(function()
					spamConn:Disconnect()
				end)
				spamConn = nil
			end
		end
	end

	local function func18()
		local Character = LocalPlayer.Character
		local v1 = Character and Character:FindFirstChildOfClass("Humanoid")

		if not Character or not v1 then
			return false
		end

		local function func(arg1)
			if not arg1 then
				return
			end
			for _, descendant in ipairs(arg1:GetDescendants()) do
				if esLaserCape(descendant) then
					return descendant
				end
			end
		end

		local v2 = func(Character) or func(LocalPlayer:FindFirstChild("Backpack"))

		if not v2 then
			return false
		end

		if v2.Parent ~= Character then
			pcall(function()
				v1:UnequipTools()
			end)
			task.wait()
			pcall(function()
				v1:EquipTool(v2)
			end)
		end

		return v2.Parent == Character
	end

	function syncLaserVisuals()
		pcall(function()
			if setSwitchVisual and slSwitch and slKnob then
				setSwitchVisual(slSwitch, slKnob, tbl2.spamLaserEnabled)
			end
			if setSwitchVisual and slvSwitch and slvKnob then
				setSwitchVisual(slvSwitch, slvKnob, tbl2.spamLaserEnabled)
			end
		end)
	end

	function setSpamLaser(arg1)
		St.spamLaser = arg1 and true or false
		local st = St
		tbl2.spamLaserEnabled = st.spamLaser
		tbl2.spamLaserViewEnabled = st.spamLaser
		aimOn = st.spamLaser and true or false

		if St.spamLaser then
			task.spawn(func18)
			startSpamLoop()
		else
			stopSpamLoopIfIdle()
		end

		syncLaserVisuals()
		saveCfg()
	end

	function setSpamPaint(arg1)
		St.spamPaint = arg1 and true or false
		local st = St
		tbl2.spamPaintEnabled = st.spamPaint
		tbl2.spamPaitballEnabled = st.spamPaint
		flag10 = st.spamPaint and true or false

		if St.spamPaint then
			task.spawn(func17)
			startSpamLoop()
		else
			stopSpamLoopIfIdle()
		end

		syncPaintVisuals()
		saveCfg()
	end

	function hookSpamUnequip(arg1)
		if not arg1 then
			return
		end
		arg1.ChildRemoved:Connect(function(child)
			if not child then
				return
			end

			if St.spamLaser and esLaserCape(child) then
				setSpamLaser(false)
			end

			if
				St.spamPaint and string.find(string.lower(child.Name or ""), "paintball", 1, true)
			then
				setSpamPaint(false)
			end
		end)
	end

	if LocalPlayer.Character then
		hookSpamUnequip(LocalPlayer.Character)
	end

	LocalPlayer.CharacterAdded:Connect(function(character)
		task.wait(0.1)
		hookSpamUnequip(character)
	end)
	fovConn = nil

	function applyFOV()
		if fovConn then
			pcall(function()
				fovConn:Disconnect()
			end)
			fovConn = nil
		end

		if not tbl2.fovEnabled then
			return
		end

		fovConn = RunService.RenderStepped:Connect(function()
			local CurrentCamera = workspace.CurrentCamera
			if CurrentCamera then
				CurrentCamera.FieldOfView = tbl2.fovValue
			end
		end)
	end

	function setNormalSpeedOn(arg1)
		tbl2.normalSpeedEnabled = arg1 and true or false
		func16()
	end

	function setCarrySpeedOn(arg1)
		tbl2.carrySpeedEnabled = arg1 and true or false
		func16()
	end

	function setFovOn(arg1)
		tbl2.fovEnabled = arg1 and true or false
		applyFOV()
		func16()
	end

	function applyVel(arg1, assemblyLinearVelocity)
		if not arg1 or not arg1.Parent then
			return
		end

		local AssemblyMass = arg1.AssemblyMass

		if AssemblyMass and AssemblyMass > 0 then
			arg1:ApplyImpulse((assemblyLinearVelocity - arg1.AssemblyLinearVelocity) * AssemblyMass)
		else
			arg1.AssemblyLinearVelocity = assemblyLinearVelocity
		end
	end

	function isCarryName(arg1)
		local v1 = tostring(arg1 or ""):lower()
		return
			v1:find("brainrot")
				or v1:find("animal")
				or v1:find("carry")
				or v1:find("grab")
				or v1:find("steal")
				or v1:find("hold")
	end

	function isIgnoredCarryTool(arg1)
		local v1 = tostring(arg1 or ""):lower()
		return
			v1:find("bat")
				or v1:find("slap")
				or v1:find("medusa")
				or v1:find("head")
				or v1:find("stone")
	end

	function isCarryingBrainrot(arg1)
		if not arg1 then
			return false
		end

		for _, v1 in
			ipairs({"Carrying", "IsCarrying", "Grabbed", "Holding", "StealHold", "HasGrab"})
		do
			local v2 = arg1:FindFirstChild(v1, true)
			if v2 then
				if v2:IsA("BoolValue") and v2.Value then
					return true
				end

				if v2:IsA("ObjectValue") and v2.Value then
					return true
				end

				if v2:IsA("StringValue") and v2.Value ~= "" then
					return true
				end
			end
		end

		for _, child in ipairs(arg1:GetChildren()) do
			if child:IsA("Model") and child:FindFirstChildWhichIsA("BasePart", true) then
				if
					child:FindFirstChildOfClass("Humanoid")
						and child:FindFirstChild("HumanoidRootPart")
				then
					return true
				end
				if isCarryName(child.Name) then
					return true
				end
			end
		end

		return false
	end

	_wasCarryingAnimal = nil
	_carryCache = false
	_carryCacheT = 0

	function speedSystemOn()
		return tbl2.normalSpeedEnabled == true or tbl2.carrySpeedEnabled == true
	end

	function syncCarryVisuals(arg1)
		local v1 = arg1 and true or false

		if v1 then
			if tbl2.normalSpeedEnabled then
				tbl2.carrySpeedEnabled = true
				tbl2.normalSpeedEnabled = false
				local setSwitchVisualRef = setSwitchVisual
				setSwitchVisualRef(nsSwitch, nsKnob, false)
				setSwitchVisualRef(carrySwitch, carryKnob, true)
			end
		elseif _wasCarryingAnimal then
			tbl2.carrySpeedEnabled = false
			tbl2.normalSpeedEnabled = true
			local setSwitchVisualRef1 = setSwitchVisual
			setSwitchVisualRef1(carrySwitch, carryKnob, false)
			setSwitchVisualRef1(nsSwitch, nsKnob, true)
		end

		_wasCarryingAnimal = v1
	end

	function getActiveMoveSpeed()
		if not speedSystemOn() then
			return nil
		end

		local v1 = tick()

		if v1 - _carryCacheT > 0.15 then
			_carryCacheT = v1
			_carryCache =
				isCarryingBrainrot(LocalPlayer.Character)
					or LocalPlayer:GetAttribute("Stealing") == true
		end

		if _carryCache then
			syncCarryVisuals(true)
			return tbl2.carrySpeedValue
		end

		syncCarryVisuals(false)

		if tbl2.carrySpeedEnabled then
			return tbl2.carrySpeedValue
		end

		return tbl2.normalSpeedValue
	end

	lastMoveDir = Vector3.new(0, 0, 0)
	local tbl7 = {}
	tbl7[Enum.KeyCode.W] = true
	tbl7[Enum.KeyCode.A] = true
	tbl7[Enum.KeyCode.S] = true
	tbl7[Enum.KeyCode.D] = true
	tbl7[Enum.KeyCode.Up] = true
	tbl7[Enum.KeyCode.Down] = true
	tbl7[Enum.KeyCode.Left] = true
	tbl7[Enum.KeyCode.Right] = true
	MOVE_KEYS = tbl7
	RunService.RenderStepped:Connect(function()
		local v1 = getActiveMoveSpeed()

		if not v1 then
			return
		end

		local Character = LocalPlayer.Character

		if not Character then
			return
		end

		local Humanoid = Character:FindFirstChildOfClass("Humanoid")
		local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")

		if not Humanoid or not HumanoidRootPart then
			return
		end

		local State = Humanoid:GetState()

		if
			State == Enum.HumanoidStateType.Physics
				or State == Enum.HumanoidStateType.Ragdoll
				or State == Enum.HumanoidStateType.FallingDown
		then
			lastMoveDir = Vector3.new(0, 0, 0)
			return
		end

		if Humanoid.WalkSpeed ~= v1 then
			Humanoid.WalkSpeed = v1
		end

		local MoveDirection = Humanoid.MoveDirection

		if MoveDirection.Magnitude > 0 then
			lastMoveDir = MoveDirection
			applyVel(
				HumanoidRootPart,
				Vector3.new(
					MoveDirection.X * v1,
					HumanoidRootPart.AssemblyLinearVelocity.Y,
					MoveDirection.Z * v1
				)
			)
		elseif lastMoveDir.Magnitude > 0 then
			local flag = false

			for k in pairs(MOVE_KEYS) do
				if UserInputService:IsKeyDown(k) then
					flag = true
					break
				end
			end

			if flag then
				applyVel(
					HumanoidRootPart,
					Vector3.new(
						lastMoveDir.X * v1,
						HumanoidRootPart.AssemblyLinearVelocity.Y,
						lastMoveDir.Z * v1
					)
				)
			end
		end
	end)
	InfJumpState = {enabled = false, mode = "hold", jumpHeld = false}
	_holdInfJumpConn = nil

	function stopHoldInfJump()
		if _holdInfJumpConn then
			pcall(function()
				_holdInfJumpConn:Disconnect()
			end)
			_holdInfJumpConn = nil
		end
	end

	function startHoldInfJump()
		stopHoldInfJump()
		_holdInfJumpConn = RunService.Heartbeat:Connect(function()
			if not InfJumpState.enabled then
				return
			end

			local Character = LocalPlayer.Character

			if not Character then
				return
			end

			local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")
			local Humanoid = Character:FindFirstChildOfClass("Humanoid")

			if not HumanoidRootPart or not Humanoid then
				return
			end

			local v1

			if InfJumpState.mode == "manual" then
				v1 = InfJumpState.jumpHeld == true
			else
				v1 = UserInputService:IsKeyDown(Enum.KeyCode.Space) or InfJumpState.jumpHeld == true
			end

			local Velocity = HumanoidRootPart.Velocity
			pcall(function()
				local AssemblyLinearVelocity = HumanoidRootPart.AssemblyLinearVelocity
				if AssemblyLinearVelocity then
					Velocity = AssemblyLinearVelocity
				end
			end)

			if v1 and Velocity.Y < 35 then
				local vector3 = Vector3.new(Velocity.X, 55, Velocity.Z)
				pcall(function()
					HumanoidRootPart.Velocity = vector3
				end)
				pcall(function()
					HumanoidRootPart.AssemblyLinearVelocity = vector3
				end)
			end

			if Velocity.Y < -120 then
				local vector31 = Vector3.new(Velocity.X, -120, Velocity.Z)
				pcall(function()
					HumanoidRootPart.Velocity = vector31
				end)
				pcall(function()
					HumanoidRootPart.AssemblyLinearVelocity = vector31
				end)
			end
		end)
	end

	function startInfJump()
		local infJumpState = InfJumpState
		infJumpState.enabled = true
		infJumpState.mode = tbl2.infJumpMode or "hold"
		startHoldInfJump()
	end

	function stopInfJump()
		local infJumpState = InfJumpState
		infJumpState.enabled = false
		infJumpState.jumpHeld = false
		stopHoldInfJump()
	end

	function setInfJump(arg1)
		tbl2.infJumpEnabled = arg1 and true or false

		if tbl2.infJumpEnabled then
			startInfJump()
		else
			stopInfJump()
		end

		func16()
	end

	function setInfJumpMode(infJumpMode)
		tbl2.infJumpMode = infJumpMode
		InfJumpState.mode = infJumpMode
		tbl2.infJumpEnabled = true
		startInfJump()
		pcall(updateJumpButtons)
		func16()
	end

	if not _G._XYRONJumpHook then
		_G._XYRONJumpHook = true
		task.spawn(function()
			local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 15)

			if not PlayerGui then
				return
			end

			local function func(arg1)
				if
					arg1:IsA("GuiButton")
						and arg1.Name == "JumpButton"
						and not arg1:GetAttribute("XYRONInfJumpHooked")
				then
					arg1:SetAttribute("XYRONInfJumpHooked", true)
					arg1.MouseButton1Down:Connect(function()
						if InfJumpState.enabled then
							InfJumpState.jumpHeld = true
						end
					end)
					arg1.MouseButton1Up:Connect(function()
						InfJumpState.jumpHeld = false
					end)
				end
			end

			for _, descendant in ipairs(PlayerGui:GetDescendants()) do
				func(descendant)
			end

			PlayerGui.DescendantAdded:Connect(func)
		end)
		UserInputService.JumpRequest:Connect(function()
			if not InfJumpState.enabled then
				return
			end

			if InfJumpState.mode ~= "manual" then
				return
			end

			InfJumpState.jumpHeld = true
			task.delay(
				0.12,
				function()
					InfJumpState.jumpHeld = false
				end
			)
		end)
		UserInputService.InputEnded:Connect(function(input)
			if input.KeyCode == Enum.KeyCode.Space then
				InfJumpState.jumpHeld = false
			end
		end)
	end

	GTurret = {AutoDestroyTurret = false}
	turretBusy = setmetatable({}, {__mode = "k"})
	turretQueued = setmetatable({}, {__mode = "k"})
	turretCD = setmetatable({}, {__mode = "k"})
	activeTurretAtk = 0

	function isEnemyTurret(arg1)
		if not arg1 or not arg1:IsA("BasePart") then
			return false
		end

		local Name = arg1.Name
		local v1 = arg1.Name:lower()
		local v2 =
			Name:match("^Sentry_(%d+)$")
				or Name:match("^sentry_(%d+)$")
				or (Name:match("^CandySentry_(%d+)$")
					or Name:match("^Candy_Sentry_(%d+)$")
					or Name:match("^candy_sentry_(%d+)$")
					or v1:match("^candy[_%-]?sentry_(%d+)$"))

		if not v2 and v1:find("candy") and v1:find("sentry") then
			v2 = Name:match("(%d+)$")
		end

		v2 = v2 or Name:match("^[Tt]urret_(%d+)$")

		if not v2 and v1:find("sentry") then
			v2 = Name:match("(%d+)$")
		end

		return v2 ~= nil and tostring(v2) ~= tostring(LocalPlayer.UserId)
	end

	function setTurretNoClip(arg1)
		if not isEnemyTurret(arg1) then
			return
		end
		pcall(function()
			arg1.CanCollide = false
			arg1.Anchored = true
			arg1.AssemblyLinearVelocity = Vector3.zero
			arg1.AssemblyAngularVelocity = Vector3.zero
		end)
	end

	function getTurretTimeLabel(arg1)
		if not arg1 or not arg1.Parent then
			return nil
		end

		local SetupFrame = arg1:FindFirstChild("SetupFrame")
		local v1 = SetupFrame and SetupFrame:FindFirstChild("MainFrame")
		local v2 = v1 and v1:FindFirstChild("Time")

		if v2 and v2:IsA("TextLabel") then
			return v2
		end

		for _, descendant in ipairs(arg1:GetDescendants()) do
			if descendant:IsA("TextLabel") then
				local v3 = descendant.Name:lower()
				if v3 == "time" or v3 == "timer" or v3 == "countdown" then
					return descendant
				end
			end
		end

		return nil
	end

	function shouldAttackTurret(arg1)
		if LocalPlayer:GetAttribute("Stealing") ~= nil then
			return false
		end

		if not isEnemyTurret(arg1) then
			return false
		end

		setTurretNoClip(arg1)
		local v1 = getTurretTimeLabel(arg1)

		if v1 then
			local ok, result = pcall(function()
				return v1.Text
			end)

			if not ok then
				return false
			end

			local v2 = tostring(result or ""):gsub("^%s+", ""):gsub("%s+$", "")

			if v2 == "" then
				return false
			end

			if string.find(v2, "^%d+%s*[sS]!?$") or string.find(v2, "^%d+$") then
				return true
			end

			return false
		end

		return true
	end

	function bringTurretInFront(arg1, arg2)
		if not arg1 or not arg2 then
			return
		end

		local LookVector = arg2.CFrame.LookVector
		local v1 = arg2.Position + LookVector * 2.8 + Vector3.new(0, 1.15, 0)
		pcall(function()
			arg1.AssemblyLinearVelocity = Vector3.zero
			arg1.CFrame = CFrame.lookAt(v1, v1 + LookVector)
		end)
	end

	function findBat()
		local Character = LocalPlayer.Character

		if not Character then
			return nil
		end

		local v1 = Character:FindFirstChild("Bat") or LocalPlayer.Backpack:FindFirstChild("Bat")

		if v1 then
			return v1
		end

		for _, child in ipairs(Character:GetChildren()) do
			if child:IsA("Tool") and child.Name:lower():find("bat") then
				return child
			end
		end

		for _, child1 in ipairs(LocalPlayer.Backpack:GetChildren()) do
			if child1:IsA("Tool") and child1.Name:lower():find("bat") then
				return child1
			end
		end

		return nil
	end

	function ensureBat(arg1, arg2)
		local Tool = arg2:FindFirstChildOfClass("Tool")

		if Tool and (Tool.Name == "Bat" or Tool.Name:lower():find("bat")) then
			return Tool
		end

		local v1 = findBat()

		if not v1 then
			return nil
		end

		pcall(function()
			arg1:EquipTool(v1)
		end)
		return arg2:FindFirstChild("Bat") or v1
	end

	function attackTurret(arg1)
		local v1 = os.clock()

		if turretBusy[arg1] or turretQueued[arg1] then
			return
		end

		if activeTurretAtk >= 2 then
			return
		end

		if not shouldAttackTurret(arg1) then
			return
		end

		if (turretCD[arg1] or 0) > v1 then
			return
		end

		turretQueued[arg1] = true
		turretCD[arg1] = v1 + 0.15
		task.spawn(function()
			turretQueued[arg1] = nil

			if activeTurretAtk >= 2 or turretBusy[arg1] or not shouldAttackTurret(arg1) then
				return
			end

			activeTurretAtk = activeTurretAtk + 1
			turretBusy[arg1] = true
			pcall(function()
				local num = 0
				local flag = false

				while num < 18 and GTurret.AutoDestroyTurret do
					if arg1 and arg1.Parent and shouldAttackTurret(arg1) then
						local Character = LocalPlayer.Character
						local v1 = Character and Character:FindFirstChild("HumanoidRootPart")
						local v2 = Character and Character:FindFirstChildOfClass("Humanoid")

						if v1 and v2 and not (v2.Health <= 0) then
							local ok, result = pcall(function()
								return (arg1.Position - v1.Position).Magnitude
							end)
							if not (ok and result > 250) then
								setTurretNoClip(arg1)
								bringTurretInFront(arg1, v1)
								local v3

								if flag then
									v3 = Character:FindFirstChild("Bat") or findBat()
									local Tool = Character:FindFirstChildOfClass("Tool")

									if
										Tool
											and Tool.Name ~= "Bat"
											and not Tool.Name:lower():find("bat")
									then
										break
									end
								else
									v3 = ensureBat(v2, Character)
									flag = v3 ~= nil
								end

								if v3 then
									pcall(function()
										v3:Activate()
									end)
								end

								num = num + 1
								task.wait(0.045)
								continue
							end
						end
					end
					break
				end
			end)
			turretBusy[arg1] = nil
			activeTurretAtk = math.max(0, activeTurretAtk - 1)
		end)
	end

	turretCache = {}
	turretAddedConn = nil
	turretRemovedConn = nil

	function isSentryName(arg1)
		if not arg1 or not arg1:IsA("BasePart") then
			return false
		end

		local v1 = arg1.Name:lower()
		return v1:find("sentry") ~= nil or v1:find("turret") ~= nil
	end

	function addTurretToCache(arg1)
		if not isEnemyTurret(arg1) then
			return
		end

		turretCache[arg1] = true
		setTurretNoClip(arg1)
	end

	function fillTurretCache()
		turretCache = {}
		for _, descendant in ipairs(workspace:GetDescendants()) do
			if isSentryName(descendant) then
				addTurretToCache(descendant)
			end
		end
	end

	function startTurretWatch()
		if turretAddedConn then
			return
		end

		fillTurretCache()
		turretAddedConn = workspace.DescendantAdded:Connect(function(descendant)
			if not isSentryName(descendant) then
				return
			end

			addTurretToCache(descendant)

			if GTurret.AutoDestroyTurret and shouldAttackTurret(descendant) then
				task.defer(attackTurret, descendant)
			end
		end)
		turretRemovedConn = workspace.DescendantRemoving:Connect(function(descendant)
			if turretCache[descendant] then
				turretCache[descendant] = nil
			end
		end)
	end

	function stopTurretWatch()
		if turretAddedConn then
			turretAddedConn:Disconnect()
			turretAddedConn = nil
		end

		if turretRemovedConn then
			turretRemovedConn:Disconnect()
			turretRemovedConn = nil
		end

		turretCache = {}
	end

	task.spawn(function()
		while true do
			if GTurret.AutoDestroyTurret then
				local tbl = {}
				local turretCacheRef = turretCache
				local v1, v2, v3 = pairs(turretCacheRef)
				turretCacheRef = v2
				local v4 = v1(turretCacheRef, v3)
				local v5 = v4

				if v4 ~= nil then
					repeat
						if not v4.Parent then
							turretCache[v4] = nil
						elseif shouldAttackTurret(v4) and not turretBusy[v4] then
							table.insert(tbl, v4)
						end

						v4 = v1(turretCacheRef, v5)
						v5 = v4
					until v4 == nil
				end

				turretCacheRef = LocalPlayer
				local Character = turretCacheRef.Character
				turretCacheRef = Character

				if turretCacheRef then
					turretCacheRef = Character.FindFirstChild
					turretCacheRef = turretCacheRef(Character, "HumanoidRootPart")
				end

				if turretCacheRef and #tbl > 0 then
					table.sort(
						tbl,
						function(a, b)
							return
								(a.Position - turretCacheRef.Position).Magnitude
									< (b.Position - turretCacheRef.Position).Magnitude
						end
					)
					for i = 1, math.min(2, #tbl) do
						attackTurret(tbl[i])
					end
				end

				task.wait(0.5)
			else
				task.wait(5)
			end
		end
	end)

	function setDestroySentry(arg1)
		tbl2.destroySentry = arg1 and true or false
		GTurret.AutoDestroyTurret = tbl2.destroySentry

		if tbl2.destroySentry then
			startTurretWatch()
		else
			stopTurretWatch()
		end

		func16()
	end

	function func19(anchored)
		local Character = LocalPlayer.Character

		if not Character then
			return
		end

		local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")

		if not HumanoidRootPart then
			return
		end

		HumanoidRootPart.Anchored = anchored
		HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
		HumanoidRootPart.AssemblyAngularVelocity = Vector3.zero
	end

	webRopeCache = {}

	function collectWebRopes()
		webRopeCache = {}

		local function func(arg1)
			if arg1 and arg1:IsA("RopeConstraint") then
				local v1 = arg1.Name:lower()
				if v1:find("web") or v1:find("slinger") or v1:find("hand") then
					webRopeCache[arg1] = true
				end
			end
		end

		local function func1(arg1)
			if not arg1 then
				return
			end
			for _, descendant in ipairs(arg1:GetDescendants()) do
				func(descendant)
			end
		end

		for _, child in ipairs(workspace:GetChildren()) do
			func(child)
		end

		func1(LocalPlayer.Character)
		local Backpack = LocalPlayer:FindFirstChild("Backpack")

		if Backpack then
			func1(Backpack:FindFirstChild("Web Slinger"))
		end

		if LocalPlayer.Character then
			func1(LocalPlayer.Character:FindFirstChild("Web Slinger"))
		end

		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer and player.Character then
				func1(player.Character)
			end
		end
	end

	function func20()
		v77 = nil

		for k in pairs(webRopeCache) do
			if not k.Parent then
				webRopeCache[k] = nil
			elseif
				k:IsA("RopeConstraint")
					and (k.Name:lower():find("web")
						or k.Name:find("slinger")
						or k.Name:find("hand"))
			then
				local Attachment0 = k.Attachment0
				local Attachment1 = k.Attachment1

				if Attachment0 and Attachment1 and Attachment0.Parent and Attachment1.Parent then
					local Parent = Attachment1.Parent.Parent

					if Attachment0.Parent.Parent == LocalPlayer.Character then
						v77 = Attachment1.Parent
						break
					end

					if Parent == LocalPlayer.Character then
						v77 = Attachment0.Parent
						break
					end
				end
			end
		end

		return v77
	end

	function func21()
		local Character = LocalPlayer.Character
		local Backpack = LocalPlayer:FindFirstChild("Backpack")

		if not Character or not Backpack then
			return
		end

		local WebSlinger = Character:FindFirstChild("Web Slinger")

		if WebSlinger then
			WebSlinger.Parent = Backpack
		end
	end

	function func22()
		local Character = LocalPlayer.Character
		local v1 = Character and Character:FindFirstChildOfClass("Humanoid")

		if not Character or not v1 then
			return false
		end

		local v2 = tbl1[num]
		local childRef

		for _, child in ipairs(Character:GetChildren()) do
			if child:IsA("Tool") and string.find(string.lower(child.Name), string.lower(v2)) then
				childRef = child
				break
			end
		end

		if not childRef then
			for _, child1 in ipairs(LocalPlayer.Backpack:GetChildren()) do
				if
					child1:IsA("Tool") and string.find(string.lower(child1.Name), string.lower(v2))
				then
					childRef = child1
					break
				end
			end
		end

		if not childRef then
			for _, v3 in
				ipairs(
					{
						"Flying Carpet",
						"Cupid's Wings",
						"Waverider",
						"Witch's Broom",
						"Santa's Sleigh"
					}
				)
			do
				local v4 = Character:FindFirstChild(v3) or LocalPlayer.Backpack:FindFirstChild(v3)
				childRef = v4

				if v4 then
					break
				end
			end
		end

		if not childRef then
			return false
		end

		if childRef.Parent ~= Character then
			v1:UnequipTools()
			task.wait()
			v1:EquipTool(childRef)
		end

		return childRef.Parent == Character
	end

	local tbl8 = {["structure base home"] = true, Wall = true, Floor = true, Roof = true}

	local tbl9 = {
		DeliveryHitbox = true,
		StealHitbox = true,
		LaserHitbox = true,
		AnimalTarget = true,
		Multiplier = true,
		Laser = true,
		Hitbox = true,
		Spawn = true,
		MainRoot = true,
		SecondFloor = true,
		ThirdFloor = true,
		Slope = true
	}

	local tbl10 = {
		Vector3.new(1, 0, 0),
		Vector3.new(-1, 0, 0),
		Vector3.new(0, 0, 1),
		Vector3.new(0, 0, -1)
	}

	local function func23(arg1)
		if not arg1 then
			return false
		end

		if tbl9[arg1.Name] then
			return false
		end

		if arg1.CanCollide then
			return true
		end

		if tbl8[arg1.Name] then
			return true
		end

		local Size = arg1.Size

		if Size and math.max(Size.X * Size.Y, Size.X * Size.Z, Size.Y * Size.Z) > 150 then
			return true
		end

		return false
	end

	local function func24(arg1, arg2)
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.IgnoreWater = true
		local tbl = {}

		for _, player in ipairs(Players:GetPlayers()) do
			if player.Character then
				tbl[#tbl + 1] = player.Character
			end
		end

		for _ = 1, 16 do
			raycastParams.FilterDescendantsInstances = tbl
			local v1 = arg2 - arg1

			if v1.Magnitude < 0.05 then
				return nil
			end

			local v2 = workspace:Raycast(arg1, v1, raycastParams)

			if not v2 then
				return nil
			end

			if func23(v2.Instance) then
				return v2
			end

			tbl[#tbl + 1] = v2.Instance
			arg1 = v2.Position + v1.Unit * 0.3
		end

		return nil
	end

	local function func25(arg1, arg2)
		return func24(arg1, arg2) == nil
	end

	local function func26(arg1, arg2)
		if not func25(arg1, arg2) then
			return false
		end

		local vector3 = Vector3.new(arg2.X - arg1.X, 0, arg2.Z - arg1.Z)

		if vector3.Magnitude < 0.1 then
			return true
		end

		local v1 = Vector3.new(-vector3.Z, 0, vector3.X).Unit * 12
		return func25(arg1 + v1, arg2 + v1) and func25(arg1 - v1, arg2 - v1)
	end

	local function func27(arg1)
		if #arg1 <= 2 then
			return arg1
		end

		local tbl = {arg1[1]}
		local num = 1

		while num < #arg1 do
			local v1 = #arg1

			while v1 > num + 1 and not func26(tbl[#tbl], arg1[v1]) do
				v1 = v1 - 1
			end

			tbl[#tbl + 1] = arg1[v1]
			num = v1
		end

		return tbl
	end

	local function func28(arg1, arg2)
		local tbl = {arg1}
		local v1 = arg1
		local num = 0

		while (v1 - arg2).Magnitude > 3 and num < 100 do
			num = num + 1
			local Unit = (arg2 - v1).Unit
			local v2 = arg2 - v1
			local v3 = v1 + Unit * math.min(v2.Magnitude, 20)

			if func26(v1, v3) then
				tbl[#tbl + 1] = v3
				v1 = v3
			else
				local flag = false

				for _, v4 in ipairs(tbl10) do
					local v5 = v1 + v4 * 20
					if func26(v1, v5) then
						tbl[#tbl + 1] = v5
						v1 = v5
						flag = true
						break
					end
				end

				if not flag then
					local v6 = v1 + Vector3.new(0, 6, 0)
					tbl[#tbl + 1] = v6
					v1 = v6
				end
			end
		end

		tbl[#tbl + 1] = arg2
		return tbl
	end

	local function func29(arg1, arg2)
		if func26(arg1, arg2) then
			return {arg2}
		end

		local vector3 = Vector3.new(arg2.X, arg1.Y, arg2.Z)
		local Path = PathfindingService:CreatePath(
			{
				AgentRadius = 12,
				AgentHeight = 5,
				AgentCanJump = true,
				AgentJumpHeight = 10,
				AgentMaxSlope = 89
			}
		)
		local tbl = {arg1}

		if
			pcall(function()
				Path:ComputeAsync(Vector3.new(arg1.X, arg1.Y, arg1.Z), vector3)
			end)
				and Path.Status == Enum.PathStatus.Success
		then
			local v1 = arg1

			for _, waypoint in ipairs(Path:GetWaypoints()) do
				if (waypoint.Position - v1).Magnitude >= 8 then
					tbl[#tbl + 1] = waypoint.Position + Vector3.new(0, 4, 0)
					v1 = waypoint.Position
				end
			end

			tbl[#tbl + 1] = arg2 + Vector3.new(0, 4, 0)
			local v2 = func27(tbl)
			v2[#v2 + 1] = arg2
			return v2
		end

		return (func28(arg1, arg2))
	end

	local function func30(arg1, arg2)
		if not arg1 or not arg2 then
			return {}
		end

		if (arg1 - arg2).Magnitude < 2 then
			return {arg2}
		end

		local v1 = func29(arg1, arg2)

		if #v1 < 2 then
			return {arg2}
		end

		return v1
	end

	local tbl11 = {}
	local num2 = 1
	flag11 = false
	local v84

	function func31()
		flag11 = false

		if v84 then
			v84:Disconnect()
			v84 = nil
		end

		tbl11 = {}
		num2 = 1
		v79 = nil
		func19(false)
		Character = LocalPlayer.Character
		v2 = Character and Character:FindFirstChild("HumanoidRootPart")

		if v2 then
			local v1 = v2
			v1.Anchored = false
			v1.Velocity = Vector3.new(0, v1.Velocity.Y, 0)
			v1.AssemblyLinearVelocity = Vector3.zero
			v1.AssemblyAngularVelocity = Vector3.zero
		end
	end

	local function func32(arg1)
		Character = LocalPlayer.Character
		v1 = Character and Character:FindFirstChildOfClass("Humanoid")
		v2 = Character and Character:FindFirstChild("HumanoidRootPart")

		if not v2 or not v1 or v1.Health <= 0 then
			return
		end

		func19(false)
		v2.Anchored = false
		local Position = v2.Position

		if (Position - arg1).Magnitude <= 3 then
			func31()
			return
		end

		local v3 = func30(Position, arg1)
		tbl11 = #v3 < 2 and {arg1} or v3
		num2 = 1
		flag11 = true
		v79 = arg1
		task.spawn(func22)

		if v84 then
			v84:Disconnect()
			v84 = nil
		end

		v84 = RunService.Heartbeat:Connect(function()
			if not flag11 then
				return
			end

			Character = LocalPlayer.Character
			v1 = Character and Character:FindFirstChildOfClass("Humanoid")
			v2 = Character and Character:FindFirstChild("HumanoidRootPart")

			if not v2 or not v1 or v1.Health <= 0 then
				func31()
				return
			end

			v2.Anchored = false

			if v79 and (v2.Position - v79).Magnitude <= 3 then
				local v3 = v2
				v3.Velocity = Vector3.new(0, v3.Velocity.Y, 0)
				func31()
				return
			end

			if num2 > #tbl11 then
				local v4 = v2
				v4.Velocity = Vector3.new(0, v4.Velocity.Y, 0)
				func31()
				return
			end

			local Position = v2.Position
			local v5 = tbl11[num2]

			if (v5 - Position).Magnitude < (num2 >= #tbl11 and 3 or 8) then
				num2 = num2 + 1
				return
			end

			local v6 = flag3 and num1 or 16
			local unit = (v5 - Position).unit
			local v7 = v2
			v7.Velocity = Vector3.new(unit.X * v6, v7.Velocity.Y, unit.Z * v6)
		end)
	end

	function func33(arg1)
		if arg1 then
			func32(arg1)
		end
	end
end

local func34, func35, func36, filthyHubInstaReset, func37, func39, squircleBorderWrap, textLabel,
	textLabel1, textButton, textButton1, textButton2, frame1, frame2, textButton3, textButton4,
	frame5, scrollingFrame, func40, func41, v4, v5, v6, func42

do
	function func34()
		if not flag4 then
			return
		end
		if num4 == 1 then
			func33(vector3)
		elseif num4 == 2 then
			func33(vector31)
		end
	end

	function func35()
		if not v77 then
			return
		end

		local v1 = v77.Parent and v77.Parent:FindFirstChild("Humanoid")

		if not v1 then
			return
		end

		v1.Died:Connect(function()
			func19(false)
			func21()

			if v78 then
				v78:Disconnect()
				v78 = nil
			end

			func34()
		end)
	end

	pcall(function()
		for _, child in ipairs(LocalPlayer:WaitForChild("PlayerGui"):GetChildren()) do
			if child.Name == "FilthyHubInstaReset" then
				child:Destroy()
			end
		end
	end)

	function func36(parent, arg2, arg3)
		for _, child in ipairs(parent:GetChildren()) do
			if child:IsA("UIGradient") then
				child:Destroy()
			end
		end

		local uiGradient = Instance.new("UIGradient")
		local tbl = {}

		for i, v1 in ipairs(arg2) do
			table.insert(tbl, ColorSequenceKeypoint.new((i - 1) / (#arg2 - 1), v1))
		end

		uiGradient.Color = ColorSequence.new(tbl)
		uiGradient.Rotation = arg3 or 150
		uiGradient.Parent = parent
		return uiGradient
	end

	filthyHubInstaReset = Instance.new("ScreenGui")
	filthyHubInstaReset.Name = "XYRON_ALL_GEARS"
	filthyHubInstaReset.ResetOnSpawn = false
	filthyHubInstaReset.DisplayOrder = 999999
	filthyHubInstaReset.IgnoreGuiInset = true
	filthyHubInstaReset.Parent = LocalPlayer:WaitForChild("PlayerGui")
	function func37(character)
		if not character then
			return
		end

		local Head = character:WaitForChild("Head", 5)

		if not Head then
			return
		end

		local YoSpeed = Head:FindFirstChild("YoSpeed")

		if YoSpeed then
			YoSpeed:Destroy()
		end

		local yoSpeed = Instance.new("BillboardGui")
		yoSpeed.Name = "YoSpeed"
		yoSpeed.Size = UDim2.new(0, 180, 0, 34)
		yoSpeed.StudsOffset = Vector3.new(0, 1.6, 0)
		yoSpeed.AlwaysOnTop = true
		yoSpeed.Parent = Head
		local textLabel = Instance.new("TextLabel", yoSpeed)
		textLabel.Size = UDim2.new(1, 0, 1, 0)
		textLabel.BackgroundTransparency = 1
		textLabel.Text = tbl.HubName
		textLabel.Font = Enum.Font.GothamBlack
		textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		textLabel.TextSize = 20
		textLabel.TextStrokeTransparency = 0.15
		textLabel.TextStrokeColor3 = Color3.fromRGB(5, 5, 5)
		func36(
			textLabel,
			{
				Color3.fromRGB(109, 109, 109),
				Color3.fromRGB(62, 62, 62),
				Color3.fromRGB(25, 25, 25),
				Color3.fromRGB(7, 7, 7)
			},
			90
		)
	end

	local function func38(name, text, position)
		local v1 = workspace:FindFirstChild(name)

		if v1 then
			v1:Destroy()
		end

		local part = Instance.new("Part")
		part.Name = name
		part.Size = Vector3.new(1, 1, 1)
		part.Position = position
		part.Anchored = true
		part.CanCollide = false
		part.Transparency = 1
		part.Parent = workspace
		local cartelGui = Instance.new("BillboardGui")
		cartelGui.Name = "CartelGui"
		cartelGui.Size = UDim2.new(0, 140, 0, 28)
		cartelGui.StudsOffset = Vector3.new(0, 2.2, 0)
		cartelGui.AlwaysOnTop = true
		cartelGui.Parent = part
		local textLabel = Instance.new("TextLabel", cartelGui)
		textLabel.Size = UDim2.new(1, 0, 1, 0)
		textLabel.BackgroundTransparency = 1
		textLabel.Text = text
		textLabel.Font = Enum.Font.GothamBlack
		textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		textLabel.TextSize = 18
		textLabel.TextStrokeTransparency = 0.15
		textLabel.TextStrokeColor3 = Color3.fromRGB(5, 5, 5)
		func36(
			textLabel,
			{
				Color3.fromRGB(109, 109, 109),
				Color3.fromRGB(62, 62, 62),
				Color3.fromRGB(25, 25, 25),
				Color3.fromRGB(7, 7, 7)
			},
			90
		)
	end

	func38("XYRONCartelPos1", "POS 1", vector32)
	func38("XYRONCartelPos2", "POS 2", vector33)

	function func39()
		if flag1 then
			return 36
		end

		if flag2 then
			return 210
		end

		return 115
	end

	squircleBorderWrap = Instance.new("Frame", filthyHubInstaReset)
	squircleBorderWrap.Name = "SquircleBorderWrap"
	squircleBorderWrap.Size = UDim2.new(0, 220, 0, 115)
	squircleBorderWrap.Position = UDim2.new(0.5, -110, 0.5, -57.5)

	if type(tbl2.hubPos) == "table" and tbl2.hubPos.xs ~= nil and tbl2.hubPos.xo ~= nil then
		squircleBorderWrap.Position = UDim2.new(
			tbl2.hubPos.xs,
			tbl2.hubPos.xo,
			tbl2.hubPos.ys or 0,
			tbl2.hubPos.yo or 0
		)
	end

	squircleBorderWrap.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	squircleBorderWrap.BorderSizePixel = 0
	squircleBorderWrap.Active = true
	squircleBorderWrap.Draggable = true
	squircleBorderWrap.ZIndex = 10
	local xyronMainShadow = Instance.new("Frame")
	xyronMainShadow.Name = "XYRON_MainShadow"
	xyronMainShadow.Size = squircleBorderWrap.Size
	xyronMainShadow.Position = UDim2.new(
		squircleBorderWrap.Position.X.Scale,
		squircleBorderWrap.Position.X.Offset + 5,
		squircleBorderWrap.Position.Y.Scale,
		squircleBorderWrap.Position.Y.Offset + 6
	)
	xyronMainShadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	xyronMainShadow.BackgroundTransparency = 0.38
	xyronMainShadow.BorderSizePixel = 0
	xyronMainShadow.ZIndex = 9
	xyronMainShadow.Parent = filthyHubInstaReset
	Instance.new("UICorner", xyronMainShadow).CornerRadius = UDim.new(0, 16)
	RunService.RenderStepped:Connect(function()
		if xyronMainShadow.Parent and squircleBorderWrap.Parent then
			xyronMainShadow.Size = squircleBorderWrap.Size
			xyronMainShadow.Position = UDim2.new(
				squircleBorderWrap.Position.X.Scale,
				squircleBorderWrap.Position.X.Offset + 5,
				squircleBorderWrap.Position.Y.Scale,
				squircleBorderWrap.Position.Y.Offset + 6
			)
		end
	end)
	Instance.new("UICorner", squircleBorderWrap).CornerRadius = UDim.new(0, 16)
	func36(
		squircleBorderWrap,
		{
			Color3.fromRGB(82, 82, 82),
			Color3.fromRGB(53, 53, 53),
			Color3.fromRGB(22, 22, 22),
			Color3.fromRGB(10, 10, 10)
		},
		150
	)
	local uiStroke = Instance.new("UIStroke", squircleBorderWrap)
	uiStroke.Color = Color3.fromRGB(73, 73, 73)
	uiStroke.Thickness = 1.5
	local squircleMainFrame = Instance.new("Frame", squircleBorderWrap)
	squircleMainFrame.Name = "SquircleMainFrame"
	squircleMainFrame.Size = UDim2.new(1, -2, 1, -2)
	squircleMainFrame.Position = UDim2.new(0, 1, 0, 1)
	squircleMainFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	squircleMainFrame.BorderSizePixel = 0
	squircleMainFrame.ClipsDescendants = true
	squircleMainFrame.Active = true
	squircleMainFrame.ZIndex = 11
	Instance.new("UICorner", squircleMainFrame).CornerRadius = UDim.new(0, 15)
	func36(
		squircleMainFrame,
		{
			Color3.fromRGB(9, 9, 9),
			Color3.fromRGB(7, 7, 7),
			Color3.fromRGB(4, 4, 4),
			Color3.fromRGB(2, 2, 2)
		},
		150
	)
	local frame = Instance.new("Frame", squircleMainFrame)
	frame.Size = UDim2.new(1, 0, 0, 36)
	frame.BackgroundTransparency = 1
	frame.Active = true
	frame.ZIndex = 13
	local flag12
	local Position
	local Position1
	frame.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
		then
			flag12 = true
			Position = input.Position
			Position1 = squircleBorderWrap.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not flag12 then
			return
		end
		if
			input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
		then
			local v1 = input.Position - Position
			squircleBorderWrap.Position = UDim2.new(
				Position1.X.Scale,
				Position1.X.Offset + v1.X,
				Position1.Y.Scale,
				Position1.Y.Offset + v1.Y
			)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
		then
			if flag12 then
				tbl2.hubPos = {
					xs = squircleBorderWrap.Position.X.Scale,
					xo = squircleBorderWrap.Position.X.Offset,
					ys = squircleBorderWrap.Position.Y.Scale,
					yo = squircleBorderWrap.Position.Y.Offset
				}
				func16()
			end
			flag12 = false
		end
	end)
	textLabel = Instance.new("TextLabel", frame)
	textLabel.Size = UDim2.new(1, -108, 0, 14)
	textLabel.Position = UDim2.new(0, 12, 0, 6)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = tbl.HubName
	textLabel.TextColor3 = Color3.fromRGB(190, 190, 190)
	textLabel.Font = Enum.Font.GothamBlack
	textLabel.TextSize = 12
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.ZIndex = 14
	textLabel1 = Instance.new("TextLabel", frame)
	textLabel1.Size = UDim2.new(1, -108, 0, 11)
	textLabel1.Position = UDim2.new(0, 12, 0, 20)
	textLabel1.BackgroundTransparency = 1
	textLabel1.Text = tbl.SubTitle
	textLabel1.TextColor3 = Color3.fromRGB(100, 100, 100)
	textLabel1.Font = Enum.Font.GothamBold
	textLabel1.TextSize = 8
	textLabel1.TextXAlignment = Enum.TextXAlignment.Left
	textLabel1.ZIndex = 14
	textButton = Instance.new("TextButton", frame)
	textButton.Size = UDim2.new(0, 24, 0, 20)
	textButton.Position = UDim2.new(1, -62, 0.5, -10)
	textButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	textButton.Text = "−"
	textButton.TextColor3 = Color3.fromRGB(226, 226, 226)
	textButton.Font = Enum.Font.GothamBlack
	textButton.TextSize = 14
	textButton.ZIndex = 14
	Instance.new("UICorner", textButton).CornerRadius = UDim.new(0, 6)
	func36(textButton, {Color3.fromRGB(85, 85, 85), Color3.fromRGB(43, 43, 43)}, 135)
	Instance.new("UIStroke", textButton).Color = Color3.fromRGB(81, 81, 81)
	textButton1 = Instance.new("TextButton", frame)
	textButton1.Size = UDim2.new(0, 24, 0, 20)
	textButton1.Position = UDim2.new(1, -90, 0.5, -10)
	textButton1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	textButton1.Text = "!"
	textButton1.TextColor3 = Color3.fromRGB(226, 226, 226)
	textButton1.Font = Enum.Font.GothamBlack
	textButton1.TextSize = 14
	textButton1.ZIndex = 14
	Instance.new("UICorner", textButton1).CornerRadius = UDim.new(0, 6)
	func36(textButton1, {Color3.fromRGB(85, 85, 85), Color3.fromRGB(43, 43, 43)}, 135)
	Instance.new("UIStroke", textButton1).Color = Color3.fromRGB(81, 81, 81)
	textButton2 = Instance.new("TextButton", frame)
	textButton2.Size = UDim2.new(0, 24, 0, 20)
	textButton2.Position = UDim2.new(1, -34, 0.5, -10)
	textButton2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	textButton2.Text = "x"
	textButton2.TextColor3 = Color3.fromRGB(226, 226, 226)
	textButton2.Font = Enum.Font.GothamBlack
	textButton2.TextSize = 14
	textButton2.ZIndex = 14
	Instance.new("UICorner", textButton2).CornerRadius = UDim.new(0, 6)
	func36(textButton2, {Color3.fromRGB(85, 85, 85), Color3.fromRGB(43, 43, 43)}, 135)
	Instance.new("UIStroke", textButton2).Color = Color3.fromRGB(81, 81, 81)
	frame1 = Instance.new("Frame", squircleMainFrame)
	frame1.Size = UDim2.new(1, -20, 1, -44)
	frame1.Position = UDim2.new(0, 10, 0, 38)
	frame1.BackgroundTransparency = 1
	frame1.ZIndex = 13
	frame2 = Instance.new("Frame", frame1)
	frame2.Size = UDim2.new(1, 0, 0, 62)
	frame2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	frame2.BorderSizePixel = 0
	frame2.ZIndex = 14
	Instance.new("UICorner", frame2).CornerRadius = UDim.new(0, 11)
	func36(
		frame2,
		{Color3.fromRGB(9, 9, 9), Color3.fromRGB(5, 5, 5), Color3.fromRGB(2, 2, 2)},
		110
	)
	Instance.new("UIStroke", frame2).Color = Color3.fromRGB(49, 49, 49)
	local frame3 = Instance.new("Frame", frame2)
	frame3.Size = UDim2.new(1, -16, 0, 24)
	frame3.Position = UDim2.new(0, 8, 0, 5)
	frame3.BackgroundTransparency = 1
	frame3.ZIndex = 15
	local textLabel2 = Instance.new("TextLabel", frame3)
	textLabel2.Size = UDim2.new(0.55, 0, 1, 0)
	textLabel2.BackgroundTransparency = 1
	textLabel2.Text = "RESET PLAYER"
	textLabel2.TextColor3 = Color3.fromRGB(190, 190, 190)
	textLabel2.Font = Enum.Font.GothamBlack
	textLabel2.TextSize = 11
	textLabel2.TextXAlignment = Enum.TextXAlignment.Left
	textLabel2.ZIndex = 15
	textButton3 = Instance.new("TextButton", frame3)
	textButton3.Size = UDim2.new(0, 58, 0, 18)
	textButton3.Position = UDim2.new(1, -58, 0.5, -9)
	textButton3.BackgroundColor3 = Color3.fromRGB(2, 2, 2)
	textButton3.Text = v76 and "[ " .. v76.Name .. " ]" or "[ NONE ]"
	textButton3.TextColor3 = Color3.fromRGB(85, 85, 85)
	textButton3.Font = Enum.Font.GothamBlack
	textButton3.TextSize = 9
	textButton3.ZIndex = 15
	Instance.new("UICorner", textButton3).CornerRadius = UDim.new(0, 5)
	Instance.new("UIStroke", textButton3).Color = Color3.fromRGB(49, 49, 49)
	local frame4 = Instance.new("Frame", frame2)
	frame4.Size = UDim2.new(1, -16, 0, 24)
	frame4.Position = UDim2.new(0, 8, 0, 32)
	frame4.BackgroundColor3 = Color3.fromRGB(2, 2, 2)
	frame4.ZIndex = 15
	Instance.new("UICorner", frame4).CornerRadius = UDim.new(0, 6)
	textButton4 = Instance.new("TextButton", frame4)
	textButton4.Size = UDim2.new(1, 0, 1, 0)
	textButton4.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	textButton4.Text = "GO! RESET"
	textButton4.TextColor3 = Color3.fromRGB(0, 0, 0)
	textButton4.Font = Enum.Font.GothamBlack
	textButton4.TextSize = 10
	textButton4.ZIndex = 16
	Instance.new("UICorner", textButton4).CornerRadius = UDim.new(0, 6)
	func36(textButton4, {Color3.fromRGB(149, 149, 149), Color3.fromRGB(106, 106, 106)}, 135)
	frame5 = Instance.new("Frame", frame1)
	frame5.Size = UDim2.new(1, 0, 1, 0)
	frame5.BackgroundTransparency = 1
	frame5.Visible = false
	frame5.ZIndex = 14
	scrollingFrame = Instance.new("ScrollingFrame", frame5)
	scrollingFrame.Size = UDim2.new(1, 0, 1, 0)
	scrollingFrame.BackgroundTransparency = 1
	scrollingFrame.BorderSizePixel = 0
	scrollingFrame.ScrollBarThickness = 2
	scrollingFrame.ScrollBarImageColor3 = Color3.fromRGB(57, 57, 57)
	scrollingFrame.ScrollBarImageTransparency = 0.35
	scrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	scrollingFrame.ZIndex = 15
	scrollingFrame.ScrollingDirection = Enum.ScrollingDirection.Y
	pcall(function()
		scrollingFrame.VerticalScrollBarInset = Enum.ScrollBarInset.None
		scrollingFrame.HorizontalScrollBarInset = Enum.ScrollBarInset.None
	end)
	local uiPadding = Instance.new("UIPadding", scrollingFrame)
	uiPadding.PaddingTop = UDim.new(0, 2)
	uiPadding.PaddingBottom = UDim.new(0, 2)

	function func40(arg1, arg2, arg3)
		local frame = Instance.new("Frame", arg1)
		frame.Size = UDim2.new(1, -10, 0, arg3)
		frame.Position = UDim2.new(0, 3, 0, arg2)
		frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		frame.BorderSizePixel = 0
		frame.ZIndex = 16
		Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
		func36(
			frame,
			{Color3.fromRGB(9, 9, 9), Color3.fromRGB(5, 5, 5), Color3.fromRGB(2, 2, 2)},
			110
		)
		local uiStroke = Instance.new("UIStroke", frame)
		uiStroke.Color = Color3.fromRGB(49, 49, 49)
		uiStroke.Thickness = 1.2
		return frame
	end

	function func41(arg1, position)
		local frame = Instance.new("Frame", arg1)
		frame.Size = UDim2.new(0, 36, 0, 18)
		frame.Position = position
		frame.BackgroundColor3 = Color3.fromRGB(2, 2, 2)
		frame.BorderSizePixel = 0
		frame.ZIndex = 17
		Instance.new("UICorner", frame).CornerRadius = UDim.new(1, 0)
		Instance.new("UIStroke", frame).Color = Color3.fromRGB(49, 49, 49)
		local frame1 = Instance.new("Frame", frame)
		frame1.Size = UDim2.new(0, 14, 0, 14)
		frame1.Position = UDim2.new(0, 2, 0.5, -7)
		frame1.BackgroundColor3 = Color3.fromRGB(85, 85, 85)
		frame1.BorderSizePixel = 0
		frame1.ZIndex = 18
		Instance.new("UICorner", frame1).CornerRadius = UDim.new(1, 0)
		local textButton = Instance.new("TextButton", frame)
		textButton.Size = UDim2.new(1, 0, 1, 0)
		textButton.BackgroundTransparency = 1
		textButton.Text = ""
		textButton.ZIndex = 19
		return frame, frame1, textButton
	end

	function setSwitchVisual(arg1, arg2, arg3, arg4)
		if not arg1 or not arg2 then
			return
		end

		local v1 = arg3 and Color3.fromRGB(16, 16, 16) or Color3.fromRGB(2, 2, 2)
		local v2 = arg3 and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)

		if arg4 then
			arg1.BackgroundColor3 = v1
			arg2.Position = v2
			return
		end

		TweenService:Create(
			arg1,
			TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{BackgroundColor3 = v1}
		)
			:Play()
		TweenService:Create(
			arg2,
			TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{Position = v2}
		)
			:Play()
	end

	local v3 = func40(scrollingFrame, 0, 56)
	local textLabel3 = Instance.new("TextLabel", v3)
	textLabel3.Size = UDim2.new(0, 90, 0, 20)
	textLabel3.Position = UDim2.new(0, 8, 0, 4)
	textLabel3.BackgroundTransparency = 1
	textLabel3.Text = "Auto Walk"
	textLabel3.TextColor3 = Color3.fromRGB(190, 190, 190)
	textLabel3.Font = Enum.Font.GothamBold
	textLabel3.TextSize = 12
	textLabel3.TextXAlignment = Enum.TextXAlignment.Left
	textLabel3.ZIndex = 17
	v4, v5, v6 = func41(v3, UDim2.new(1, -46, 0, 5))
	local textButton5 = Instance.new("TextButton", v3)
	textButton5.Size = UDim2.new(0.46, 0, 0, 22)
	textButton5.Position = UDim2.new(0, 8, 0, 28)
	textButton5.BackgroundColor3 = color
	textButton5.Text = "[ POS 1 ]"
	textButton5.TextColor3 = color2
	textButton5.Font = Enum.Font.GothamBlack
	textButton5.TextSize = 11
	textButton5.ZIndex = 17
	Instance.new("UICorner", textButton5).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", textButton5).Color = Color3.fromRGB(49, 49, 49)
	local textButton6 = Instance.new("TextButton", v3)
	textButton6.Size = UDim2.new(0.46, 0, 0, 22)
	textButton6.Position = UDim2.new(0.52, 0, 0, 28)
	textButton6.BackgroundColor3 = color
	textButton6.Text = "[ POS 2 ]"
	textButton6.TextColor3 = color2
	textButton6.Font = Enum.Font.GothamBlack
	textButton6.TextSize = 11
	textButton6.ZIndex = 17
	Instance.new("UICorner", textButton6).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", textButton6).Color = Color3.fromRGB(49, 49, 49)

	function func42()
		if num4 == 1 then
			textButton5.BackgroundColor3 = color1
			textButton5.TextColor3 = color3
			textButton6.BackgroundColor3 = color
			textButton6.TextColor3 = color2
		elseif num4 == 2 then
			textButton6.BackgroundColor3 = color1
			textButton6.TextColor3 = color3
			textButton5.BackgroundColor3 = color
			textButton5.TextColor3 = color2
		else
			textButton5.BackgroundColor3 = color
			textButton5.TextColor3 = color2
			textButton6.BackgroundColor3 = color
			textButton6.TextColor3 = color2
		end
	end

	v6.MouseButton1Click:Connect(function()
		flag4 = not flag4
		local v1 = flag4
		setSwitchVisual(v4, v5, v1)

		if not v1 then
			func31()
		end

		func16()
	end)
	textButton5.MouseButton1Click:Connect(function()
		num4 = 1
		func42()

		if flag4 and flag11 then
			func33(vector3)
		end
	end)
	textButton6.MouseButton1Click:Connect(function()
		num4 = 2
		func42()

		if flag4 and flag11 then
			func33(vector31)
		end
	end)
end

local v8, v9, v10, v13, v14, v15

do
	local v7 = func40(scrollingFrame, 62, 36)
	local textLabel4 = Instance.new("TextLabel", v7)
	textLabel4.Size = UDim2.new(0, 48, 1, 0)
	textLabel4.Position = UDim2.new(0, 8, 0, 0)
	textLabel4.BackgroundTransparency = 1
	textLabel4.Text = "Speed"
	textLabel4.TextColor3 = Color3.fromRGB(190, 190, 190)
	textLabel4.Font = Enum.Font.GothamBold
	textLabel4.TextSize = 12
	textLabel4.TextXAlignment = Enum.TextXAlignment.Left
	textLabel4.ZIndex = 17
	local textBox = Instance.new("TextBox", v7)
	textBox.Size = UDim2.new(0, 52, 0, 20)
	textBox.Position = UDim2.new(0, 56, 0.5, -10)
	textBox.BackgroundColor3 = Color3.fromRGB(2, 2, 2)
	textBox.Text = tostring(num1)
	textBox.TextColor3 = Color3.fromRGB(190, 190, 190)
	textBox.Font = Enum.Font.GothamBold
	textBox.TextSize = 11
	textBox.BorderSizePixel = 0
	textBox.ClearTextOnFocus = false
	textBox.ZIndex = 17
	Instance.new("UICorner", textBox).CornerRadius = UDim.new(0, 4)
	Instance.new("UIStroke", textBox).Color = Color3.fromRGB(49, 49, 49)
	v8, v9, v10 = func41(v7, UDim2.new(1, -46, 0.5, -9))
	v10.MouseButton1Click:Connect(function()
		flag3 = not flag3
		setSwitchVisual(v8, v9, flag3)
		func16()
	end)
	textBox.FocusLost:Connect(function()
		local num = tonumber(textBox.Text)
		if num and num > 0 then
			num1 = num
			func16()
		else
			textBox.Text = tostring(num1)
		end
	end)
	local v11 = func40(scrollingFrame, 104, 36)
	local textLabel5 = Instance.new("TextLabel", v11)
	textLabel5.Size = UDim2.new(0, 70, 1, 0)
	textLabel5.Position = UDim2.new(0, 8, 0, 0)
	textLabel5.BackgroundTransparency = 1
	textLabel5.Text = "Transporte"
	textLabel5.TextColor3 = Color3.fromRGB(190, 190, 190)
	textLabel5.Font = Enum.Font.GothamBold
	textLabel5.TextSize = 11
	textLabel5.TextXAlignment = Enum.TextXAlignment.Left
	textLabel5.ZIndex = 17
	local textButton7 = Instance.new("TextButton", v11)
	textButton7.Size = UDim2.new(0, 20, 0, 20)
	textButton7.Position = UDim2.new(0, 76, 0.5, -10)
	textButton7.BackgroundColor3 = Color3.fromRGB(2, 2, 2)
	textButton7.Text = "<"
	textButton7.TextColor3 = Color3.fromRGB(190, 190, 190)
	textButton7.Font = Enum.Font.GothamBlack
	textButton7.TextSize = 13
	textButton7.ZIndex = 17
	Instance.new("UICorner", textButton7).CornerRadius = UDim.new(0, 4)
	Instance.new("UIStroke", textButton7).Color = Color3.fromRGB(49, 49, 49)
	local textLabel6 = Instance.new("TextLabel", v11)
	textLabel6.Size = UDim2.new(0, 62, 1, 0)
	textLabel6.Position = UDim2.new(0, 98, 0, 0)
	textLabel6.BackgroundTransparency = 1
	textLabel6.Text = tbl1[num]
	textLabel6.TextColor3 = Color3.fromRGB(190, 190, 190)
	textLabel6.Font = Enum.Font.GothamBold
	textLabel6.TextSize = 10
	textLabel6.TextXAlignment = Enum.TextXAlignment.Center
	textLabel6.ZIndex = 17
	local textButton8 = Instance.new("TextButton", v11)
	textButton8.Size = UDim2.new(0, 20, 0, 20)
	textButton8.Position = UDim2.new(1, -28, 0.5, -10)
	textButton8.BackgroundColor3 = Color3.fromRGB(2, 2, 2)
	textButton8.Text = ">"
	textButton8.TextColor3 = Color3.fromRGB(190, 190, 190)
	textButton8.Font = Enum.Font.GothamBlack
	textButton8.TextSize = 13
	textButton8.ZIndex = 17
	Instance.new("UICorner", textButton8).CornerRadius = UDim.new(0, 4)
	Instance.new("UIStroke", textButton8).Color = Color3.fromRGB(49, 49, 49)
	textButton7.MouseButton1Click:Connect(function()
		num = num - 1

		if num < 1 then
			num = #tbl1
		end

		textLabel6.Text = tbl1[num]
		func16()

		if flag11 then
			task.spawn(func22)
		end
	end)
	textButton8.MouseButton1Click:Connect(function()
		num = num + 1

		if num > #tbl1 then
			num = 1
		end

		textLabel6.Text = tbl1[num]
		func16()

		if flag11 then
			task.spawn(func22)
		end
	end)
	local v12 = func40(scrollingFrame, 146, 56)
	local textLabel7 = Instance.new("TextLabel", v12)
	textLabel7.Size = UDim2.new(0, 90, 0, 20)
	textLabel7.Position = UDim2.new(0, 8, 0, 4)
	textLabel7.BackgroundTransparency = 1
	textLabel7.Text = "Fast Grab"
	textLabel7.TextColor3 = Color3.fromRGB(190, 190, 190)
	textLabel7.Font = Enum.Font.GothamBold
	textLabel7.TextSize = 12
	textLabel7.TextXAlignment = Enum.TextXAlignment.Left
	textLabel7.ZIndex = 17
	v13, v14, v15 = func41(v12, UDim2.new(1, -46, 0, 5))
	local textLabel8 = Instance.new("TextLabel", v12)
	textLabel8.Size = UDim2.new(0, 34, 0, 16)
	textLabel8.Position = UDim2.new(0, 8, 0, 30)
	textLabel8.BackgroundTransparency = 1
	textLabel8.Text = "0%"
	textLabel8.TextColor3 = Color3.fromRGB(190, 190, 190)
	textLabel8.Font = Enum.Font.GothamBold
	textLabel8.TextSize = 10
	textLabel8.TextXAlignment = Enum.TextXAlignment.Left
	textLabel8.ZIndex = 17
	local frame6 = Instance.new("Frame", v12)
	frame6.Size = UDim2.new(1, -54, 0, 12)
	frame6.Position = UDim2.new(0, 42, 0, 32)
	frame6.BackgroundColor3 = Color3.fromRGB(2, 2, 2)
	frame6.BorderSizePixel = 0
	frame6.ClipsDescendants = true
	frame6.ZIndex = 17
	Instance.new("UICorner", frame6).CornerRadius = UDim.new(1, 0)
	Instance.new("UIStroke", frame6).Color = Color3.fromRGB(49, 49, 49)
	local frame7 = Instance.new("Frame", frame6)
	frame7.Size = UDim2.new(0, 0, 1, 0)
	frame7.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	frame7.BorderSizePixel = 0
	frame7.ZIndex = 18
	Instance.new("UICorner", frame7).CornerRadius = UDim.new(1, 0)
	func36(
		frame7,
		{Color3.fromRGB(85, 85, 85), Color3.fromRGB(109, 109, 109), Color3.fromRGB(165, 165, 165)},
		90
	)
	v15.MouseButton1Click:Connect(function()
		flag5 = not flag5
		local v1 = flag5
		setSwitchVisual(v13, v14, v1)

		if v1 then
			func4()
		else
			func5()
			frame7.Size = UDim2.new(0, 0, 1, 0)
			textLabel8.Text = "0%"
		end

		func16()
	end)
	local num3 = 0
	RunService.RenderStepped:Connect(function(deltaTime)
		if not flag5 then
			return
		end

		num3 = num3 + deltaTime / 0.5

		if num3 >= 1 then
			num3 = 0
		end

		local v1 = math.clamp(num3, 0, 1)
		frame7.Size = UDim2.new(v1, 0, 1, 0)
		textLabel8.Text = math.floor(v1 * 100 + 0.5) .. "%"
	end)
	nsCard = func40(scrollingFrame, 208, 36)
	nsLbl = Instance.new("TextLabel", nsCard)
	local nsLblRef = nsLbl
	nsLblRef.Size = UDim2.new(0, 78, 1, 0)
	nsLblRef.Position = UDim2.new(0, 8, 0, 0)
	nsLblRef.BackgroundTransparency = 1
	nsLblRef.Text = "Speed Normal"
	nsLblRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	nsLblRef.Font = Enum.Font.GothamBold
	nsLblRef.TextSize = 11
	nsLblRef.TextXAlignment = Enum.TextXAlignment.Left
	nsLblRef.ZIndex = 17
	nsBox = Instance.new("TextBox", nsCard)
	local nsBoxRef = nsBox
	nsBoxRef.Size = UDim2.new(0, 40, 0, 20)
	nsBoxRef.Position = UDim2.new(0, 86, 0.5, -10)
	nsBoxRef.BackgroundColor3 = Color3.fromRGB(2, 2, 2)
	nsBoxRef.Text = tostring(tbl2.normalSpeedValue)
	nsBoxRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	nsBoxRef.Font = Enum.Font.GothamBold
	nsBoxRef.TextSize = 11
	nsBoxRef.BorderSizePixel = 0
	nsBoxRef.ClearTextOnFocus = false
	nsBoxRef.ZIndex = 17
	Instance.new("UICorner", nsBox).CornerRadius = UDim.new(0, 4)
	Instance.new("UIStroke", nsBox).Color = Color3.fromRGB(49, 49, 49)
	local v16, v17, v18 = func41(nsCard, UDim2.new(1, -46, 0.5, -9))
	nsSwitch = v16
	nsKnob = v17
	nsSwitchBtn = v18
	nsSwitchBtn.MouseButton1Click:Connect(function()
		tbl2.normalSpeedEnabled = true
		tbl2.carrySpeedEnabled = false
		_wasCarryingAnimal = nil
		local setSwitchVisualRef = setSwitchVisual
		setSwitchVisualRef(nsSwitch, nsKnob, true)
		setSwitchVisualRef(carrySwitch, carryKnob, false)
		func16()
	end)
	nsBox.FocusLost:Connect(function()
		local num = tonumber(nsBox.Text)
		if num and num > 0 then
			tbl2.normalSpeedValue = num
			func16()
		else
			nsBox.Text = tostring(tbl2.normalSpeedValue)
		end
	end)
	carryCard = func40(scrollingFrame, 250, 36)
	carryLbl = Instance.new("TextLabel", carryCard)
	local carryLblRef = carryLbl
	carryLblRef.Size = UDim2.new(0, 78, 1, 0)
	carryLblRef.Position = UDim2.new(0, 8, 0, 0)
	carryLblRef.BackgroundTransparency = 1
	carryLblRef.Text = "Carry Speed"
	carryLblRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	carryLblRef.Font = Enum.Font.GothamBold
	carryLblRef.TextSize = 11
	carryLblRef.TextXAlignment = Enum.TextXAlignment.Left
	carryLblRef.ZIndex = 17
	carryBox = Instance.new("TextBox", carryCard)
	local carryBoxRef = carryBox
	carryBoxRef.Size = UDim2.new(0, 40, 0, 20)
	carryBoxRef.Position = UDim2.new(0, 86, 0.5, -10)
	carryBoxRef.BackgroundColor3 = Color3.fromRGB(2, 2, 2)
	carryBoxRef.Text = tostring(tbl2.carrySpeedValue)
	carryBoxRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	carryBoxRef.Font = Enum.Font.GothamBold
	carryBoxRef.TextSize = 11
	carryBoxRef.BorderSizePixel = 0
	carryBoxRef.ClearTextOnFocus = false
	carryBoxRef.ZIndex = 17
	Instance.new("UICorner", carryBox).CornerRadius = UDim.new(0, 4)
	Instance.new("UIStroke", carryBox).Color = Color3.fromRGB(49, 49, 49)
	local v19, v20, v21 = func41(carryCard, UDim2.new(1, -46, 0.5, -9))
	carrySwitch = v19
	carryKnob = v20
	carrySwitchBtn = v21
	carrySwitchBtn.MouseButton1Click:Connect(function()
		tbl2.carrySpeedEnabled = true
		tbl2.normalSpeedEnabled = false
		_wasCarryingAnimal = nil
		local setSwitchVisualRef = setSwitchVisual
		setSwitchVisualRef(carrySwitch, carryKnob, true)
		setSwitchVisualRef(nsSwitch, nsKnob, false)
		func16()
	end)
	carryBox.FocusLost:Connect(function()
		local num = tonumber(carryBox.Text)
		if num and num > 0 then
			tbl2.carrySpeedValue = num
			func16()
		else
			carryBox.Text = tostring(tbl2.carrySpeedValue)
		end
	end)
	sentryCard = func40(scrollingFrame, 292, 28)
	sentryLbl = Instance.new("TextLabel", sentryCard)
	local sentryLblRef = sentryLbl
	sentryLblRef.Size = UDim2.new(0, 150, 1, 0)
	sentryLblRef.Position = UDim2.new(0, 8, 0, 0)
	sentryLblRef.BackgroundTransparency = 1
	sentryLblRef.Text = "Auto Destroy Sentry"
	sentryLblRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	sentryLblRef.Font = Enum.Font.GothamBold
	sentryLblRef.TextSize = 11
	sentryLblRef.TextXAlignment = Enum.TextXAlignment.Left
	sentryLblRef.ZIndex = 17
	local v22, v23, v24 = func41(sentryCard, UDim2.new(1, -46, 0.5, -9))
	sentrySwitch = v22
	sentryKnob = v23
	sentrySwitchBtn = v24
	sentrySwitchBtn.MouseButton1Click:Connect(function()
		setDestroySentry(not tbl2.destroySentry)
		setSwitchVisual(sentrySwitch, sentryKnob, tbl2.destroySentry)
	end)
	jumpCard = func40(scrollingFrame, 326, 56)
	jumpLbl = Instance.new("TextLabel", jumpCard)
	local jumpLblRef = jumpLbl
	jumpLblRef.Size = UDim2.new(0, 120, 0, 20)
	jumpLblRef.Position = UDim2.new(0, 8, 0, 4)
	jumpLblRef.BackgroundTransparency = 1
	jumpLblRef.Text = "JUMP MODE"
	jumpLblRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	jumpLblRef.Font = Enum.Font.GothamBold
	jumpLblRef.TextSize = 12
	jumpLblRef.TextXAlignment = Enum.TextXAlignment.Left
	jumpLblRef.ZIndex = 17
	local v25, v26, v27 = func41(jumpCard, UDim2.new(1, -46, 0, 5))
	jumpSwitch = v25
	jumpKnob = v26
	jumpSwitchBtn = v27
	jumpSwitchBtn.MouseButton1Click:Connect(function()
		setInfJump(not tbl2.infJumpEnabled)
		setSwitchVisual(jumpSwitch, jumpKnob, tbl2.infJumpEnabled)
		pcall(updateJumpButtons)
	end)
	holdBtn = Instance.new("TextButton", jumpCard)
	local holdBtnRef = holdBtn
	holdBtnRef.Size = UDim2.new(0.46, 0, 0, 22)
	holdBtnRef.Position = UDim2.new(0, 8, 0, 28)
	holdBtnRef.BackgroundColor3 = color
	holdBtnRef.Text = "[ HOLD ]"
	holdBtnRef.TextColor3 = color2
	holdBtnRef.Font = Enum.Font.GothamBlack
	holdBtnRef.TextSize = 11
	holdBtnRef.ZIndex = 17
	Instance.new("UICorner", holdBtn).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", holdBtn).Color = Color3.fromRGB(49, 49, 49)
	manualBtn = Instance.new("TextButton", jumpCard)
	local manualBtnRef = manualBtn
	manualBtnRef.Size = UDim2.new(0.46, 0, 0, 22)
	manualBtnRef.Position = UDim2.new(0.52, 0, 0, 28)
	manualBtnRef.BackgroundColor3 = color
	manualBtnRef.Text = "[ MANUAL ]"
	manualBtnRef.TextColor3 = color2
	manualBtnRef.Font = Enum.Font.GothamBlack
	manualBtnRef.TextSize = 11
	manualBtnRef.ZIndex = 17
end

local v35, v36, v37, v42, v43, v44, v49, v50, v51

do
	Instance.new("UICorner", manualBtn).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", manualBtn).Color = Color3.fromRGB(49, 49, 49)

	function updateJumpButtons()
		if tbl2.infJumpEnabled and tbl2.infJumpMode == "hold" then
			local holdBtnRef = holdBtn
			holdBtnRef.BackgroundColor3 = color1
			holdBtnRef.TextColor3 = color3
			local manualBtnRef = manualBtn
			manualBtnRef.BackgroundColor3 = color
			manualBtnRef.TextColor3 = color2
		elseif tbl2.infJumpEnabled and tbl2.infJumpMode == "manual" then
			local manualBtnRef1 = manualBtn
			manualBtnRef1.BackgroundColor3 = color1
			manualBtnRef1.TextColor3 = color3
			local holdBtnRef1 = holdBtn
			holdBtnRef1.BackgroundColor3 = color
			holdBtnRef1.TextColor3 = color2
		else
			local holdBtnRef2 = holdBtn
			holdBtnRef2.BackgroundColor3 = color
			holdBtnRef2.TextColor3 = color2
			local manualBtnRef2 = manualBtn
			manualBtnRef2.BackgroundColor3 = color
			manualBtnRef2.TextColor3 = color2
		end
	end

	holdBtn.MouseButton1Click:Connect(function()
		if tbl2.infJumpEnabled and tbl2.infJumpMode == "hold" then
			setInfJump(false)
		else
			setInfJumpMode("hold")
		end
		updateJumpButtons()
	end)
	manualBtn.MouseButton1Click:Connect(function()
		if tbl2.infJumpEnabled and tbl2.infJumpMode == "manual" then
			setInfJump(false)
		else
			setInfJumpMode("manual")
		end
		updateJumpButtons()
	end)
	fovCard = func40(scrollingFrame, 388, 36)
	fovLbl = Instance.new("TextLabel", fovCard)
	local fovLblRef = fovLbl
	fovLblRef.Size = UDim2.new(0, 40, 1, 0)
	fovLblRef.Position = UDim2.new(0, 8, 0, 0)
	fovLblRef.BackgroundTransparency = 1
	fovLblRef.Text = "Fov"
	fovLblRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	fovLblRef.Font = Enum.Font.GothamBold
	fovLblRef.TextSize = 12
	fovLblRef.TextXAlignment = Enum.TextXAlignment.Left
	fovLblRef.ZIndex = 17
	fovBox = Instance.new("TextBox", fovCard)
	local fovBoxRef = fovBox
	fovBoxRef.Size = UDim2.new(0, 40, 0, 20)
	fovBoxRef.Position = UDim2.new(0, 50, 0.5, -10)
	fovBoxRef.BackgroundColor3 = Color3.fromRGB(2, 2, 2)
	fovBoxRef.Text = tostring(tbl2.fovValue)
	fovBoxRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	fovBoxRef.Font = Enum.Font.GothamBold
	fovBoxRef.TextSize = 11
	fovBoxRef.BorderSizePixel = 0
	fovBoxRef.ClearTextOnFocus = false
	fovBoxRef.ZIndex = 17
	Instance.new("UICorner", fovBox).CornerRadius = UDim.new(0, 4)
	Instance.new("UIStroke", fovBox).Color = Color3.fromRGB(49, 49, 49)
	local v28, v29, v30 = func41(fovCard, UDim2.new(1, -46, 0.5, -9))
	fovSwitch = v28
	fovKnob = v29
	fovSwitchBtn = v30
	fovSwitchBtn.MouseButton1Click:Connect(function()
		setFovOn(not tbl2.fovEnabled)
		setSwitchVisual(fovSwitch, fovKnob, tbl2.fovEnabled)
	end)
	fovBox.FocusLost:Connect(function()
		local num = tonumber(fovBox.Text)
		if num and num > 0 then
			tbl2.fovValue = num

			if tbl2.fovEnabled then
				applyFOV()
			end

			func16()
		else
			fovBox.Text = tostring(tbl2.fovValue)
		end
	end)
	irCard = func40(scrollingFrame, 430, 56)
	irLbl = Instance.new("TextLabel", irCard)
	local irLblRef = irLbl
	irLblRef.Size = UDim2.new(0, 140, 0, 20)
	irLblRef.Position = UDim2.new(0, 8, 0, 4)
	irLblRef.BackgroundTransparency = 1
	irLblRef.Text = "INSTA REST"
	irLblRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	irLblRef.Font = Enum.Font.GothamBold
	irLblRef.TextSize = 12
	irLblRef.TextXAlignment = Enum.TextXAlignment.Left
	irLblRef.ZIndex = 17
	local v31, v32, v33 = func41(irCard, UDim2.new(1, -46, 0, 5))
	irSwitch = v31
	irKnob = v32
	irSwitchBtn = v33
	irBtnMode = Instance.new("TextButton", irCard)
	local irBtnModeRef = irBtnMode
	irBtnModeRef.Size = UDim2.new(0.46, 0, 0, 22)
	irBtnModeRef.Position = UDim2.new(0, 8, 0, 28)
	irBtnModeRef.BackgroundColor3 = color
	irBtnModeRef.Text = "[ BUTTON ]"
	irBtnModeRef.TextColor3 = color2
	irBtnModeRef.Font = Enum.Font.GothamBlack
	irBtnModeRef.TextSize = 11
	irBtnModeRef.ZIndex = 17
	Instance.new("UICorner", irBtnMode).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", irBtnMode).Color = Color3.fromRGB(49, 49, 49)
	irManMode = Instance.new("TextButton", irCard)
	local irManModeRef = irManMode
	irManModeRef.Size = UDim2.new(0.46, 0, 0, 22)
	irManModeRef.Position = UDim2.new(0.52, 0, 0, 28)
	irManModeRef.BackgroundColor3 = color
	irManModeRef.Text = "[ MANUAL ]"
	irManModeRef.TextColor3 = color2
	irManModeRef.Font = Enum.Font.GothamBlack
	irManModeRef.TextSize = 11
	irManModeRef.ZIndex = 17
	Instance.new("UICorner", irManMode).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", irManMode).Color = Color3.fromRGB(49, 49, 49)
	local v34 = func40(scrollingFrame, 492, 28)
	local textLabel9 = Instance.new("TextLabel", v34)
	textLabel9.Size = UDim2.new(0, 90, 1, 0)
	textLabel9.Position = UDim2.new(0, 8, 0, 0)
	textLabel9.BackgroundTransparency = 1
	textLabel9.Text = "Anti lag"
	textLabel9.TextColor3 = Color3.fromRGB(190, 190, 190)
	textLabel9.Font = Enum.Font.GothamBold
	textLabel9.TextSize = 12
	textLabel9.TextXAlignment = Enum.TextXAlignment.Left
	textLabel9.ZIndex = 17
	v35, v36, v37 = func41(v34, UDim2.new(1, -46, 0.5, -9))
	v37.MouseButton1Click:Connect(function()
		if flag6 then
			func8()
		else
			func7()
		end

		setSwitchVisual(v35, v36, flag6)
		func16()
	end)
	apCard = func40(scrollingFrame, 526, 56)
	apLbl = Instance.new("TextLabel", apCard)
	local apLblRef = apLbl
	apLblRef.Size = UDim2.new(0, 140, 0, 20)
	apLblRef.Position = UDim2.new(0, 8, 0, 4)
	apLblRef.BackgroundTransparency = 1
	apLblRef.Text = "AUTO POTION"
	apLblRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	apLblRef.Font = Enum.Font.GothamBold
	apLblRef.TextSize = 12
	apLblRef.TextXAlignment = Enum.TextXAlignment.Left
	apLblRef.ZIndex = 17
	local v38, v39, v40 = func41(apCard, UDim2.new(1, -46, 0, 5))
	apSwitch = v38
	apKnob = v39
	apSwitchBtn = v40
	apBtnMode = Instance.new("TextButton", apCard)
	local apBtnModeRef = apBtnMode
	apBtnModeRef.Size = UDim2.new(0.46, 0, 0, 22)
	apBtnModeRef.Position = UDim2.new(0, 8, 0, 28)
	apBtnModeRef.BackgroundColor3 = color
	apBtnModeRef.Text = "[ BUTTON ]"
	apBtnModeRef.TextColor3 = color2
	apBtnModeRef.Font = Enum.Font.GothamBlack
	apBtnModeRef.TextSize = 11
	apBtnModeRef.ZIndex = 17
	Instance.new("UICorner", apBtnMode).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", apBtnMode).Color = Color3.fromRGB(49, 49, 49)
	apManMode = Instance.new("TextButton", apCard)
	local apManModeRef = apManMode
	apManModeRef.Size = UDim2.new(0.46, 0, 0, 22)
	apManModeRef.Position = UDim2.new(0.52, 0, 0, 28)
	apManModeRef.BackgroundColor3 = color
	apManModeRef.Text = "[ MANUAL ]"
	apManModeRef.TextColor3 = color2
	apManModeRef.Font = Enum.Font.GothamBlack
	apManModeRef.TextSize = 11
	apManModeRef.ZIndex = 17
	Instance.new("UICorner", apManMode).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", apManMode).Color = Color3.fromRGB(49, 49, 49)
	local v41 = func40(scrollingFrame, 588, 28)
	local textLabel10 = Instance.new("TextLabel", v41)
	textLabel10.Size = UDim2.new(0, 110, 1, 0)
	textLabel10.Position = UDim2.new(0, 8, 0, 0)
	textLabel10.BackgroundTransparency = 1
	textLabel10.Text = "Highlight Skin"
	textLabel10.TextColor3 = Color3.fromRGB(190, 190, 190)
	textLabel10.Font = Enum.Font.GothamBold
	textLabel10.TextSize = 12
	textLabel10.TextXAlignment = Enum.TextXAlignment.Left
	textLabel10.ZIndex = 17
	v42, v43, v44 = func41(v41, UDim2.new(1, -46, 0.5, -9))
	v44.MouseButton1Click:Connect(function()
		flag7 = not flag7
		setSwitchVisual(v42, v43, flag7)
		func15()
		func16()
	end)
	drCard = func40(scrollingFrame, 622, 56)
	drLbl = Instance.new("TextLabel", drCard)
	local drLblRef = drLbl
	drLblRef.Size = UDim2.new(0, 140, 0, 20)
	drLblRef.Position = UDim2.new(0, 8, 0, 4)
	drLblRef.BackgroundTransparency = 1
	drLblRef.Text = "DROP"
	drLblRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	drLblRef.Font = Enum.Font.GothamBold
	drLblRef.TextSize = 12
	drLblRef.TextXAlignment = Enum.TextXAlignment.Left
	drLblRef.ZIndex = 17
	local v45, v46, v47 = func41(drCard, UDim2.new(1, -46, 0, 5))
	drSwitch = v45
	drKnob = v46
	drSwitchBtn = v47
	drBtnMode = Instance.new("TextButton", drCard)
	local drBtnModeRef = drBtnMode
	drBtnModeRef.Size = UDim2.new(0.46, 0, 0, 22)
	drBtnModeRef.Position = UDim2.new(0, 8, 0, 28)
	drBtnModeRef.BackgroundColor3 = color
	drBtnModeRef.Text = "[ BUTTON ]"
	drBtnModeRef.TextColor3 = color2
	drBtnModeRef.Font = Enum.Font.GothamBlack
	drBtnModeRef.TextSize = 11
	drBtnModeRef.ZIndex = 17
	Instance.new("UICorner", drBtnMode).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", drBtnMode).Color = Color3.fromRGB(49, 49, 49)
	drManMode = Instance.new("TextButton", drCard)
	local drManModeRef = drManMode
	drManModeRef.Size = UDim2.new(0.46, 0, 0, 22)
	drManModeRef.Position = UDim2.new(0.52, 0, 0, 28)
	drManModeRef.BackgroundColor3 = color
	drManModeRef.Text = "[ MANUAL ]"
	drManModeRef.TextColor3 = color2
	drManModeRef.Font = Enum.Font.GothamBlack
	drManModeRef.TextSize = 11
	drManModeRef.ZIndex = 17
	Instance.new("UICorner", drManMode).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", drManMode).Color = Color3.fromRGB(49, 49, 49)
	local v48 = func40(scrollingFrame, 684, 28)
	local textLabel11 = Instance.new("TextLabel", v48)
	textLabel11.Size = UDim2.new(0, 90, 1, 0)
	textLabel11.Position = UDim2.new(0, 8, 0, 0)
	textLabel11.BackgroundTransparency = 1
	textLabel11.Text = "Headless"
	textLabel11.TextColor3 = Color3.fromRGB(190, 190, 190)
	textLabel11.Font = Enum.Font.GothamBold
	textLabel11.TextSize = 12
	textLabel11.TextXAlignment = Enum.TextXAlignment.Left
	textLabel11.ZIndex = 17
	v49, v50, v51 = func41(v48, UDim2.new(1, -46, 0.5, -9))
	v51.MouseButton1Click:Connect(function()
		flag8 = not flag8
		local v1 = flag8
		setSwitchVisual(v49, v50, v1)
		func12(LocalPlayer.Character, v1)
		func16()
	end)
	slvCard = func40(scrollingFrame, 718, 56)
	slvLbl = Instance.new("TextLabel", slvCard)
	local slvLblRef = slvLbl
	slvLblRef.Size = UDim2.new(0, 140, 0, 20)
	slvLblRef.Position = UDim2.new(0, 8, 0, 4)
	slvLblRef.BackgroundTransparency = 1
	slvLblRef.Text = "SPAM LASER"
	slvLblRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	slvLblRef.Font = Enum.Font.GothamBold
	slvLblRef.TextSize = 12
	slvLblRef.TextXAlignment = Enum.TextXAlignment.Left
	slvLblRef.ZIndex = 17
	local v52, v53, v54 = func41(slvCard, UDim2.new(1, -46, 0, 5))
	slvSwitch = v52
	slvKnob = v53
	slvSwitchBtn = v54
end

local mobileButtons, func43

do
	slvBtnMode = Instance.new("TextButton", slvCard)
	local slvBtnModeRef = slvBtnMode
	slvBtnModeRef.Size = UDim2.new(0.46, 0, 0, 22)
	slvBtnModeRef.Position = UDim2.new(0, 8, 0, 28)
	slvBtnModeRef.BackgroundColor3 = color
	slvBtnModeRef.Text = "[ BUTTON ]"
	slvBtnModeRef.TextColor3 = color2
	slvBtnModeRef.Font = Enum.Font.GothamBlack
	slvBtnModeRef.TextSize = 11
	slvBtnModeRef.ZIndex = 17
	Instance.new("UICorner", slvBtnMode).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", slvBtnMode).Color = Color3.fromRGB(49, 49, 49)
	slvManMode = Instance.new("TextButton", slvCard)
	local slvManModeRef = slvManMode
	slvManModeRef.Size = UDim2.new(0.46, 0, 0, 22)
	slvManModeRef.Position = UDim2.new(0.52, 0, 0, 28)
	slvManModeRef.BackgroundColor3 = color
	slvManModeRef.Text = "[ MANUAL ]"
	slvManModeRef.TextColor3 = color2
	slvManModeRef.Font = Enum.Font.GothamBlack
	slvManModeRef.TextSize = 11
	slvManModeRef.ZIndex = 17
	Instance.new("UICorner", slvManMode).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", slvManMode).Color = Color3.fromRGB(49, 49, 49)
	ragCard = func40(scrollingFrame, 780, 28)
	ragLbl = Instance.new("TextLabel", ragCard)
	local ragLblRef = ragLbl
	ragLblRef.Size = UDim2.new(0, 120, 1, 0)
	ragLblRef.Position = UDim2.new(0, 8, 0, 0)
	ragLblRef.BackgroundTransparency = 1
	ragLblRef.Text = "Anti Ragdoll"
	ragLblRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	ragLblRef.Font = Enum.Font.GothamBold
	ragLblRef.TextSize = 12
	ragLblRef.TextXAlignment = Enum.TextXAlignment.Left
	ragLblRef.ZIndex = 17
	local v55, v56, v57 = func41(ragCard, UDim2.new(1, -46, 0.5, -9))
	ragSwitch = v55
	ragKnob = v56
	ragSwitchBtn = v57
	ragSwitchBtn.MouseButton1Click:Connect(function()
		setAntiRagdoll(not St.antiRagdoll)
		setSwitchVisual(ragSwitch, ragKnob, tbl2.antiRagdollEnabled)
	end)
	spvCard = func40(scrollingFrame, 814, 56)
	spvLbl = Instance.new("TextLabel", spvCard)
	local spvLblRef = spvLbl
	spvLblRef.Size = UDim2.new(0, 150, 0, 20)
	spvLblRef.Position = UDim2.new(0, 8, 0, 4)
	spvLblRef.BackgroundTransparency = 1
	spvLblRef.Text = "SPAM PAITBALL"
	spvLblRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	spvLblRef.Font = Enum.Font.GothamBold
	spvLblRef.TextSize = 12
	spvLblRef.TextXAlignment = Enum.TextXAlignment.Left
	spvLblRef.ZIndex = 17
	local v58, v59, v60 = func41(spvCard, UDim2.new(1, -46, 0, 5))
	spvSwitch = v58
	spvKnob = v59
	spvSwitchBtn = v60
	spvBtnMode = Instance.new("TextButton", spvCard)
	local spvBtnModeRef = spvBtnMode
	spvBtnModeRef.Size = UDim2.new(0.46, 0, 0, 22)
	spvBtnModeRef.Position = UDim2.new(0, 8, 0, 28)
	spvBtnModeRef.BackgroundColor3 = color
	spvBtnModeRef.Text = "[ BUTTON ]"
	spvBtnModeRef.TextColor3 = color2
	spvBtnModeRef.Font = Enum.Font.GothamBlack
	spvBtnModeRef.TextSize = 11
	spvBtnModeRef.ZIndex = 17
	Instance.new("UICorner", spvBtnMode).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", spvBtnMode).Color = Color3.fromRGB(49, 49, 49)
	spvManMode = Instance.new("TextButton", spvCard)
	local spvManModeRef = spvManMode
	spvManModeRef.Size = UDim2.new(0.46, 0, 0, 22)
	spvManModeRef.Position = UDim2.new(0.52, 0, 0, 28)
	spvManModeRef.BackgroundColor3 = color
	spvManModeRef.Text = "[ MANUAL ]"
	spvManModeRef.TextColor3 = color2
	spvManModeRef.Font = Enum.Font.GothamBlack
	spvManModeRef.TextSize = 11
	spvManModeRef.ZIndex = 17
	Instance.new("UICorner", spvManMode).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", spvManMode).Color = Color3.fromRGB(49, 49, 49)
	gumCard = func40(scrollingFrame, 876, 28)
	gumLbl = Instance.new("TextLabel", gumCard)
	local gumLblRef = gumLbl
	gumLblRef.Size = UDim2.new(0, 130, 1, 0)
	gumLblRef.Position = UDim2.new(0, 8, 0, 0)
	gumLblRef.BackgroundTransparency = 1
	gumLblRef.Text = "Anti Gummy Bear"
	gumLblRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	gumLblRef.Font = Enum.Font.GothamBold
	gumLblRef.TextSize = 12
	gumLblRef.TextXAlignment = Enum.TextXAlignment.Left
	gumLblRef.ZIndex = 17
	local v61, v62, v63 = func41(gumCard, UDim2.new(1, -46, 0.5, -9))
	gumSwitch = v61
	gumKnob = v62
	gumSwitchBtn = v63
	gumSwitchBtn.MouseButton1Click:Connect(function()
		setAntiGummy(not St.antiGummy)
		setSwitchVisual(gumSwitch, gumKnob, tbl2.antiGummyEnabled)
	end)
	paintCard = func40(scrollingFrame, 910, 28)
	paintLbl = Instance.new("TextLabel", paintCard)
	local paintLblRef = paintLbl
	paintLblRef.Size = UDim2.new(0, 150, 1, 0)
	paintLblRef.Position = UDim2.new(0, 8, 0, 0)
	paintLblRef.BackgroundTransparency = 1
	paintLblRef.Text = "Anti Paintball Gun"
	paintLblRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	paintLblRef.Font = Enum.Font.GothamBold
	paintLblRef.TextSize = 12
	paintLblRef.TextXAlignment = Enum.TextXAlignment.Left
	paintLblRef.ZIndex = 17
	local v64, v65, v66 = func41(paintCard, UDim2.new(1, -46, 0.5, -9))
	paintSwitch = v64
	paintKnob = v65
	paintSwitchBtn = v66
	paintSwitchBtn.MouseButton1Click:Connect(function()
		setAntiPaint(not St.antiPaint)
		setSwitchVisual(paintSwitch, paintKnob, tbl2.antiPaintEnabled)
	end)
	boogieCard = func40(scrollingFrame, 944, 28)
	boogieLbl = Instance.new("TextLabel", boogieCard)
	local boogieLblRef = boogieLbl
	boogieLblRef.Size = UDim2.new(0, 140, 1, 0)
	boogieLblRef.Position = UDim2.new(0, 8, 0, 0)
	boogieLblRef.BackgroundTransparency = 1
	boogieLblRef.Text = "Anti Boogie Bomb"
	boogieLblRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	boogieLblRef.Font = Enum.Font.GothamBold
	boogieLblRef.TextSize = 12
	boogieLblRef.TextXAlignment = Enum.TextXAlignment.Left
	boogieLblRef.ZIndex = 17
	local v67, v68, v69 = func41(boogieCard, UDim2.new(1, -46, 0.5, -9))
	boogieSwitch = v67
	boogieKnob = v68
	boogieSwitchBtn = v69
	boogieSwitchBtn.MouseButton1Click:Connect(function()
		setAntiBoogie(not St.antiBoogie)
		setSwitchVisual(boogieSwitch, boogieKnob, tbl2.antiBoogieEnabled)
	end)
	mbCard = func40(scrollingFrame, 978, 56)
	mbLbl = Instance.new("TextLabel", mbCard)
	local mbLblRef = mbLbl
	mbLblRef.Size = UDim2.new(0, 140, 0, 20)
	mbLblRef.Position = UDim2.new(0, 8, 0, 4)
	mbLblRef.BackgroundTransparency = 1
	mbLblRef.Text = "Mobile Buttons"
	mbLblRef.TextColor3 = Color3.fromRGB(190, 190, 190)
	mbLblRef.Font = Enum.Font.GothamBold
	mbLblRef.TextSize = 12
	mbLblRef.TextXAlignment = Enum.TextXAlignment.Left
	mbLblRef.ZIndex = 17
	local v70, v71, v72 = func41(mbCard, UDim2.new(1, -46, 0, 5))
	mbSwitch = v70
	mbKnob = v71
	mbSwitchBtn = v72
	mbLockBtn = Instance.new("TextButton", mbCard)
	local mbLockBtnRef = mbLockBtn
	mbLockBtnRef.Size = UDim2.new(0.46, 0, 0, 22)
	mbLockBtnRef.Position = UDim2.new(0, 8, 0, 28)
	mbLockBtnRef.BackgroundColor3 = color
	mbLockBtnRef.Text = "[ LOCK ]"
	mbLockBtnRef.TextColor3 = color2
	mbLockBtnRef.Font = Enum.Font.GothamBlack
	mbLockBtnRef.TextSize = 11
	mbLockBtnRef.ZIndex = 17
	Instance.new("UICorner", mbLockBtn).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", mbLockBtn).Color = Color3.fromRGB(49, 49, 49)
	mbUnlockBtn = Instance.new("TextButton", mbCard)
	local mbUnlockBtnRef = mbUnlockBtn
	mbUnlockBtnRef.Size = UDim2.new(0.46, 0, 0, 22)
	mbUnlockBtnRef.Position = UDim2.new(0.52, 0, 0, 28)
	mbUnlockBtnRef.BackgroundColor3 = color
	mbUnlockBtnRef.Text = "[ UNLOCK ]"
	mbUnlockBtnRef.TextColor3 = color2
	mbUnlockBtnRef.Font = Enum.Font.GothamBlack
	mbUnlockBtnRef.TextSize = 11
	mbUnlockBtnRef.ZIndex = 17
	Instance.new("UICorner", mbUnlockBtn).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", mbUnlockBtn).Color = Color3.fromRGB(49, 49, 49)

	function updateMobLockButtons()
		if tbl2.mobileButtonsLocked then
			local mbLockBtnRef = mbLockBtn
			mbLockBtnRef.BackgroundColor3 = color1
			mbLockBtnRef.TextColor3 = color3
			local mbUnlockBtnRef = mbUnlockBtn
			mbUnlockBtnRef.BackgroundColor3 = color
			mbUnlockBtnRef.TextColor3 = color2
		else
			local mbUnlockBtnRef1 = mbUnlockBtn
			mbUnlockBtnRef1.BackgroundColor3 = color1
			mbUnlockBtnRef1.TextColor3 = color3
			local mbLockBtnRef1 = mbLockBtn
			mbLockBtnRef1.BackgroundColor3 = color
			mbLockBtnRef1.TextColor3 = color2
		end
	end

	function refreshMobileButtonsVisible()
		local applyMobBtnVisibleRef = applyMobBtnVisible
		applyMobBtnVisibleRef("INSTAREST", tbl2.instaRestView)
		applyMobBtnVisibleRef("AUTOPOTION", tbl2.autoPotionView)
		applyMobBtnVisibleRef("DROP", tbl2.dropView)
		applyMobBtnVisibleRef("SPAMLASER", tbl2.spamLaserView)
		applyMobBtnVisibleRef("SPAMPAITBALL", tbl2.spamPaitballView)

		if mbGroup then
			mbGroup.Visible = tbl2.mobileButtonsEnabled == true
		end
	end

	mbSwitchBtn.MouseButton1Click:Connect(function()
		tbl2.mobileButtonsEnabled = not tbl2.mobileButtonsEnabled
		setSwitchVisual(mbSwitch, mbKnob, tbl2.mobileButtonsEnabled)
		refreshMobileButtonsVisible()
		func16()
	end)
	mbLockBtn.MouseButton1Click:Connect(function()
		tbl2.mobileButtonsLocked = true
		updateMobLockButtons()
		func16()
	end)
	mbUnlockBtn.MouseButton1Click:Connect(function()
		tbl2.mobileButtonsLocked = false
		updateMobLockButtons()
		func16()
	end)
	local slvKnobRef = slvKnob
	local slvSwitchBtnRef = slvSwitchBtn
	slSwitch = slvSwitch
	slKnob = slvKnobRef
	slSwitchBtn = slvSwitchBtnRef
	local spvKnobRef = spvKnob
	local spvSwitchBtnRef = spvSwitchBtn
	spSwitch = spvSwitch
	spKnob = spvKnobRef
	spSwitchBtn = spvSwitchBtnRef
	local color4 = Color3.fromRGB(49, 49, 49)
	local color5 = Color3.fromRGB(73, 73, 73)
	local color6 = Color3.fromRGB(0, 0, 0)
	local color7 = Color3.fromRGB(149, 149, 149)
	local color8 = Color3.fromRGB(106, 106, 106)
	local color9 = Color3.fromRGB(255, 255, 255)
	local color10 = Color3.fromRGB(220, 220, 220)
	mobileButtons = Instance.new("Frame", filthyHubInstaReset)
	mobileButtons.Name = "MobileButtons"
	mobileButtons.Size = UDim2.new(1, 0, 1, 0)
	mobileButtons.Position = UDim2.new(0, 0, 0, 0)
	mobileButtons.BackgroundTransparency = 1
	mobileButtons.BorderSizePixel = 0
	mobileButtons.Active = false
	mobileButtons.ZIndex = 100
	mobBtnRefs = {}

	function applyMobBtnVisible(arg1, arg2)
		local v1 = mobBtnRefs[arg1]
		if v1 then
			v1.Visible = tbl2.mobileButtonsEnabled == true and arg2 == "button"
		end
	end

	instaResetCooldown = false
	DROP_ACTIVE_TIME = 0.85
	dropFxEnabled = false
	dropConns = {}
	dropActiveTimer = nil
	dropBusy = false

	function stopDropEffect()
		dropFxEnabled = false
		tbl2.dropEnabled = false

		for _, dropConn in ipairs(dropConns) do
			if typeof(dropConn) == "RBXScriptConnection" then
				pcall(function()
					dropConn:Disconnect()
				end)
			end
		end

		dropConns = {}

		if dropActiveTimer then
			pcall(function()
				task.cancel(dropActiveTimer)
			end)
			dropActiveTimer = nil
		end

		pcall(function()
			local Character = LocalPlayer.Character
			if Character then
				local Humanoid = Character:FindFirstChildOfClass("Humanoid")
				local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")

				if Humanoid then
					Humanoid.PlatformStand = false
					Humanoid.Sit = false

					if
						Humanoid.Health > 0
							and Humanoid:GetState() ~= Enum.HumanoidStateType.Freefall
					then
						pcall(function()
							Humanoid:ChangeState(Enum.HumanoidStateType.Running)
						end)
					end
				end

				if HumanoidRootPart then
					HumanoidRootPart.Anchored = false
					HumanoidRootPart.AssemblyLinearVelocity = Vector3.new(
						HumanoidRootPart.AssemblyLinearVelocity.X,
						math.min(HumanoidRootPart.AssemblyLinearVelocity.Y, 50),
						HumanoidRootPart.AssemblyLinearVelocity.Z
					)
				end
			end
		end)
		pcall(function()
			if setSwitchVisual and drSwitch and drKnob then
				setSwitchVisual(drSwitch, drKnob, tbl2.dropEnabled)
			end
		end)
		dropBusy = false
	end

	function toggleDrop()
		if dropFxEnabled then
			stopDropEffect()
			return
		end

		if dropBusy then
			stopDropEffect()
			return
		end

		dropBusy = true
		dropFxEnabled = true
		tbl2.dropEnabled = true
		pcall(function()
			if setSwitchVisual and drSwitch and drKnob then
				setSwitchVisual(drSwitch, drKnob, tbl2.dropEnabled)
			end
		end)
		local connection = RunService.Stepped:Connect(function()
			if not dropFxEnabled then
				return
			end
			for _, player in ipairs(Players:GetPlayers()) do
				if player ~= LocalPlayer and player.Character then
					for _, child in ipairs(player.Character:GetChildren()) do
						if child:IsA("BasePart") then
							child.CanCollide = false
						end
					end
				end
			end
		end)
		table.insert(dropConns, connection)
		task.spawn(function()
			local v1 = tick() + (DROP_ACTIVE_TIME or 3)

			while dropFxEnabled and tick() < v1 do
				RunService.Heartbeat:Wait()
				local Character = LocalPlayer.Character
				local v2 = Character and Character:FindFirstChild("HumanoidRootPart")

				if v2 then
					local Velocity = v2.Velocity
					v2.Velocity = Velocity * 10000 + Vector3.new(0, 10000, 0)
					RunService.RenderStepped:Wait()

					if v2 and v2.Parent then
						v2.Velocity = Velocity
					end

					RunService.Stepped:Wait()

					if v2 and v2.Parent then
						v2.Velocity = Velocity + Vector3.new(0, 0.1, 0)
					end
				else
					RunService.Heartbeat:Wait()
				end
			end

			stopDropEffect()
		end)
	end

	function useGiantPotion()
		local Character = LocalPlayer.Character

		if not Character then
			return
		end

		if not Character:FindFirstChildOfClass("Humanoid") then
			return
		end

		local GiantPotion
		local Backpack = LocalPlayer:FindFirstChild("Backpack")

		if Backpack then
			GiantPotion = Backpack:FindFirstChild("Giant Potion")
		end

		GiantPotion = GiantPotion or Character:FindFirstChild("Giant Potion")

		if GiantPotion then
			if GiantPotion.Parent ~= Character then
				GiantPotion.Parent = Character
			end

			task.wait()
			GiantPotion:Activate()
			task.wait()

			if Backpack and GiantPotion.Parent == Character then
				GiantPotion.Parent = Backpack
			end
		end
	end

	function performReset()
		if instaResetCooldown then
			return
		end

		instaResetCooldown = true
		local Character = LocalPlayer.Character

		if not Character then
			instaResetCooldown = false
			return
		end

		local Humanoid = Character:FindFirstChildOfClass("Humanoid")
		local v1 =
			Character:FindFirstChild("HumanoidRootPart") or Character:FindFirstChild("UpperTorso")

		if not v1 then
			instaResetCooldown = false
			return
		end

		local CurrentCamera = workspace.CurrentCamera

		if CurrentCamera then
			CurrentCamera.CameraType = Enum.CameraType.Scriptable
			CurrentCamera.CFrame = CFrame.new(
				-337.938599,
				-0.585044861,
				106.739204,
				0.133411571,
				-0.379638135,
				0.915465117,
				0,
				0.923722506,
				0.383062422,
				-0.991060734,
				-0.0511049591,
				0.123235278
			)
			CurrentCamera.Focus = CFrame.new(
				-349.381927,
				-5.37332535,
				105.198761,
				1,
				0,
				0,
				0,
				1,
				0,
				0,
				0,
				1
			)
			task.delay(
				0.1,
				function()
					if CurrentCamera then
						CurrentCamera.CameraType = Enum.CameraType.Custom
						CurrentCamera.CameraSubject = Humanoid
					end
				end
			)
		end

		if Humanoid then
			Humanoid.BreakJointsOnDeath = true
			Humanoid.PlatformStand = true
			Humanoid:ChangeState(Enum.HumanoidStateType.Physics)
		end

		v1.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
		v1.AssemblyLinearVelocity = Vector3.new(0, 1000000, 0)
		task.delay(
			0.5,
			function()
				instaResetCooldown = false
			end
		)
	end

	function func43(text, arg2, arg3, arg4)
		local v1 = -232 + arg2 * 110
		local v2 = arg3 * 56
		local v3 = tostring(text):gsub("%s+", "")
		local frame = Instance.new("Frame", mobileButtons)
		frame.Name = v3
		frame.Size = UDim2.new(0, 102, 0, 48)
		frame.Position = UDim2.new(1, v1, 0.32, v2)
		frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		frame.BorderSizePixel = 0
		frame.Active = true
		frame.ZIndex = 200
		Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 11)
		func36(
			frame,
			{Color3.fromRGB(9, 9, 9), Color3.fromRGB(5, 5, 5), Color3.fromRGB(2, 2, 2)},
			110
		)
		local uiStroke = Instance.new("UIStroke", frame)
		uiStroke.Color = color4
		uiStroke.Thickness = 1.2
		local textButton = Instance.new("TextButton", frame)
		textButton.Size = UDim2.new(1, -4, 1, -4)
		textButton.Position = UDim2.new(0, 2, 0, 2)
		textButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		textButton.Text = text
		textButton.TextColor3 = color6
		textButton.Font = Enum.Font.GothamBlack
		textButton.TextSize = 9
		textButton.TextWrapped = true
		textButton.BorderSizePixel = 0
		textButton.AutoButtonColor = false
		textButton.ZIndex = 202
		Instance.new("UICorner", textButton).CornerRadius = UDim.new(0, 8)
		func36(textButton, {color7, color8}, 135)
		local uiScale = Instance.new("UIScale")
		uiScale.Scale = 1
		uiScale.Parent = frame

		local function func(arg1)
			TweenService:Create(
				uiScale,
				TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{Scale = arg1 or 0.92}
			)
				:Play()
			task.delay(
				0.1,
				function()
					TweenService:Create(
						uiScale,
						TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
						{Scale = 1}
					)
						:Play()
				end
			)
		end

		local v4 = tbl2.mobBtnPos and tbl2.mobBtnPos[v3]

		if type(v4) == "table" and v4.xs ~= nil and v4.xo ~= nil then
			frame.Position = UDim2.new(v4.xs, v4.xo, v4.ys or 0, v4.yo or 0)
		end

		local flag
		local Position
		local Position1
		local flag1
		local v5

		local function func1()
			if flag and flag1 then
				tbl2.mobBtnPos = tbl2.mobBtnPos or {}

				tbl2.mobBtnPos[v3] = {
					xs = frame.Position.X.Scale,
					xo = frame.Position.X.Offset,
					ys = frame.Position.Y.Scale,
					yo = frame.Position.Y.Offset
				}

				func16()
			end

			flag = false
			v5 = nil
		end

		local function func2(arg1)
			if not flag or not Position or not Position1 then
				return
			end

			local v1 = arg1 - Position

			if math.abs(v1.X) > 3 or math.abs(v1.Y) > 3 then
				flag1 = true
			end

			frame.Position = UDim2.new(
				Position1.X.Scale,
				Position1.X.Offset + v1.X,
				Position1.Y.Scale,
				Position1.Y.Offset + v1.Y
			)
		end

		local function func3(arg1)
			if tbl2.mobileButtonsLocked then
				return
			end

			if flag then
				return
			end

			if
				arg1.UserInputType == Enum.UserInputType.MouseButton1
					or arg1.UserInputType == Enum.UserInputType.Touch
			then
				flag = true
				flag1 = false
				v5 = arg1.UserInputType
				Position = arg1.Position
				Position1 = frame.Position

				if arg1.UserInputType == Enum.UserInputType.Touch then
					local connection
					connection = arg1.Changed:Connect(function()
						if arg1.UserInputState == Enum.UserInputState.Change then
							func2(arg1.Position)
						elseif
							arg1.UserInputState == Enum.UserInputState.End
								or arg1.UserInputState == Enum.UserInputState.Cancel
						then
							if connection then
								connection:Disconnect()
							end
							func1()
						end
					end)
				end
			end
		end

		frame.InputBegan:Connect(func3)
		textButton.InputBegan:Connect(func3)
		UserInputService.InputChanged:Connect(function(input)
			if not flag then
				return
			end

			if v5 ~= Enum.UserInputType.MouseButton1 then
				return
			end

			if input.UserInputType == Enum.UserInputType.MouseMovement then
				func2(input.Position)
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if not flag then
				return
			end
			if
				v5 == Enum.UserInputType.MouseButton1
					and input.UserInputType == Enum.UserInputType.MouseButton1
			then
				func1()
			end
		end)
		textButton.MouseButton1Click:Connect(function()
			if tbl2.mobileButtonsLocked then
				flag1 = false
				flag = false
			end

			if flag1 then
				return
			end

			func(0.88)
			func36(textButton, {color9, color10}, 135)
			TweenService:Create(uiStroke, TweenInfo.new(0.1), {Color = color5}):Play()
			task.delay(
				0.15,
				function()
					func36(textButton, {color7, color8}, 135)
					TweenService:Create(uiStroke, TweenInfo.new(0.2), {Color = color4}):Play()
				end
			)

			if arg4 then
				arg4()
			end
		end)
		mobBtnRefs[v3] = frame
		return frame
	end
end

func43(
	"INSTA REST",
	0,
	0,
	function()
		tbl2.instaRestEnabled = not tbl2.instaRestEnabled
		setSwitchVisual(irSwitch, irKnob, tbl2.instaRestEnabled)
		func16()
		performReset()
	end
)
func43(
	"AUTO POTION",
	1,
	0,
	function()
		tbl2.autoPotionEnabled = not tbl2.autoPotionEnabled
		setSwitchVisual(apSwitch, apKnob, tbl2.autoPotionEnabled)
		func16()
		task.spawn(useGiantPotion)
	end
)
func43(
	"DROP",
	0,
	1,
	function()
		toggleDrop()
	end
)
func43(
	"SPAM LASER",
	1,
	1,
	function()
		setSpamLaser(not St.spamLaser)
		local setSwitchVisualRef = setSwitchVisual
		setSwitchVisualRef(slvSwitch, slvKnob, tbl2.spamLaserEnabled)
		setSwitchVisualRef(slSwitch, slKnob, tbl2.spamLaserEnabled)
	end
)
func43(
	"SPAM PAITBALL",
	0,
	2,
	function()
		setSpamPaint(not St.spamPaint)
	end
)
local applyMobBtnVisibleRef = applyMobBtnVisible
applyMobBtnVisibleRef("INSTAREST", tbl2.instaRestView)
applyMobBtnVisibleRef("AUTOPOTION", tbl2.autoPotionView)
applyMobBtnVisibleRef("DROP", tbl2.dropView)
applyMobBtnVisibleRef("SPAMLASER", tbl2.spamLaserView)
applyMobBtnVisibleRef("SPAMPAITBALL", tbl2.spamPaitballView)

if mobileButtons then
	mobileButtons.Visible = tbl2.mobileButtonsEnabled == true
end

local function func44(arg1, arg2, arg3)
	if arg3 == "button" then
		arg1.BackgroundColor3 = color1
		arg1.TextColor3 = color3
		arg2.BackgroundColor3 = color
		arg2.TextColor3 = color2
	else
		arg2.BackgroundColor3 = color1
		arg2.TextColor3 = color3
		arg1.BackgroundColor3 = color
		arg1.TextColor3 = color2
	end
end

func44(irBtnMode, irManMode, tbl2.instaRestView)
func44(apBtnMode, apManMode, tbl2.autoPotionView)
func44(drBtnMode, drManMode, tbl2.dropView)
func44(slvBtnMode, slvManMode, tbl2.spamLaserView)
func44(spvBtnMode, spvManMode, tbl2.spamPaitballView)
local setSwitchVisualRef = setSwitchVisual
setSwitchVisualRef(irSwitch, irKnob, tbl2.instaRestEnabled, true)
setSwitchVisualRef(apSwitch, apKnob, tbl2.autoPotionEnabled, true)
setSwitchVisualRef(drSwitch, drKnob, tbl2.dropEnabled, true)
setSwitchVisualRef(slvSwitch, slvKnob, tbl2.spamLaserEnabled, true)
setSwitchVisualRef(spvSwitch, spvKnob, tbl2.spamPaintEnabled, true)
irSwitchBtn.MouseButton1Click:Connect(function()
	tbl2.instaRestEnabled = not tbl2.instaRestEnabled
	setSwitchVisual(irSwitch, irKnob, tbl2.instaRestEnabled)
	func16()
end)
apSwitchBtn.MouseButton1Click:Connect(function()
	tbl2.autoPotionEnabled = not tbl2.autoPotionEnabled
	setSwitchVisual(apSwitch, apKnob, tbl2.autoPotionEnabled)
	func16()
end)
drSwitchBtn.MouseButton1Click:Connect(function()
	toggleDrop()
end)
slvSwitchBtn.MouseButton1Click:Connect(function()
	setSpamLaser(not St.spamLaser)
	local setSwitchVisualRef = setSwitchVisual
	setSwitchVisualRef(slvSwitch, slvKnob, tbl2.spamLaserEnabled)
	setSwitchVisualRef(slSwitch, slKnob, tbl2.spamLaserEnabled)
end)
spvSwitchBtn.MouseButton1Click:Connect(function()
	setSpamPaint(not St.spamPaint)
end)
irBtnMode.MouseButton1Click:Connect(function()
	tbl2.instaRestView = "button"
	func44(irBtnMode, irManMode, tbl2.instaRestView)
	applyMobBtnVisible("INSTAREST", tbl2.instaRestView)
	func16()
end)
irManMode.MouseButton1Click:Connect(function()
	tbl2.instaRestView = "manual"
	func44(irBtnMode, irManMode, tbl2.instaRestView)
	applyMobBtnVisible("INSTAREST", tbl2.instaRestView)
	func16()
end)
apBtnMode.MouseButton1Click:Connect(function()
	tbl2.autoPotionView = "button"
	func44(apBtnMode, apManMode, tbl2.autoPotionView)
	applyMobBtnVisible("AUTOPOTION", tbl2.autoPotionView)
	func16()
end)
apManMode.MouseButton1Click:Connect(function()
	tbl2.autoPotionView = "manual"
	func44(apBtnMode, apManMode, tbl2.autoPotionView)
	applyMobBtnVisible("AUTOPOTION", tbl2.autoPotionView)
	func16()
end)
drBtnMode.MouseButton1Click:Connect(function()
	tbl2.dropView = "button"
	func44(drBtnMode, drManMode, tbl2.dropView)
	applyMobBtnVisible("DROP", tbl2.dropView)
	func16()
end)
drManMode.MouseButton1Click:Connect(function()
	tbl2.dropView = "manual"
	func44(drBtnMode, drManMode, tbl2.dropView)
	applyMobBtnVisible("DROP", tbl2.dropView)
	func16()
end)
slvBtnMode.MouseButton1Click:Connect(function()
	tbl2.spamLaserView = "button"
	func44(slvBtnMode, slvManMode, tbl2.spamLaserView)
	applyMobBtnVisible("SPAMLASER", tbl2.spamLaserView)
	func16()
end)
slvManMode.MouseButton1Click:Connect(function()
	tbl2.spamLaserView = "manual"
	func44(slvBtnMode, slvManMode, tbl2.spamLaserView)
	applyMobBtnVisible("SPAMLASER", tbl2.spamLaserView)
	func16()
end)
spvBtnMode.MouseButton1Click:Connect(function()
	tbl2.spamPaitballView = "button"
	func44(spvBtnMode, spvManMode, tbl2.spamPaitballView)
	applyMobBtnVisible("SPAMPAITBALL", tbl2.spamPaitballView)
	func16()
end)
spvManMode.MouseButton1Click:Connect(function()
	tbl2.spamPaitballView = "manual"
	func44(spvBtnMode, spvManMode, tbl2.spamPaitballView)
	applyMobBtnVisible("SPAMPAITBALL", tbl2.spamPaitballView)
	func16()
end)
local setSwitchVisualRef1 = setSwitchVisual
setSwitchVisualRef1(v4, v5, flag4, true)
setSwitchVisualRef1(v8, v9, flag3, true)
setSwitchVisualRef1(v13, v14, flag5, true)
setSwitchVisualRef1(v35, v36, flag6, true)
setSwitchVisualRef1(v42, v43, flag7, true)
setSwitchVisualRef1(v49, v50, flag8, true)
setSwitchVisualRef1(ragSwitch, ragKnob, tbl2.antiRagdollEnabled, true)
setSwitchVisualRef1(gumSwitch, gumKnob, tbl2.antiGummyEnabled, true)
setSwitchVisualRef1(paintSwitch, paintKnob, tbl2.antiPaintEnabled, true)
setSwitchVisualRef1(boogieSwitch, boogieKnob, tbl2.antiBoogieEnabled, true)
setSwitchVisualRef1(mbSwitch, mbKnob, tbl2.mobileButtonsEnabled, true)
pcall(updateMobLockButtons)
local setSwitchVisualRef2 = setSwitchVisual
setSwitchVisualRef2(slSwitch, slKnob, tbl2.spamLaserEnabled, true)
setSwitchVisualRef2(spSwitch, spKnob, tbl2.spamPaintEnabled, true)
setSwitchVisualRef2(nsSwitch, nsKnob, tbl2.normalSpeedEnabled, true)
setSwitchVisualRef2(carrySwitch, carryKnob, tbl2.carrySpeedEnabled, true)
setSwitchVisualRef2(fovSwitch, fovKnob, tbl2.fovEnabled, true)
setSwitchVisualRef2(sentrySwitch, sentryKnob, tbl2.destroySentry, true)
setSwitchVisualRef2(jumpSwitch, jumpKnob, tbl2.infJumpEnabled, true)
func42()
pcall(updateJumpButtons)

if flag5 then
	func4()
end

if flag6 then
	func7()
end

if flag7 then
	func15()
end

if flag8 then
	func12(LocalPlayer.Character, true)
end

if tbl2.antiRagdollEnabled then
	setAntiRagdoll(true)
end

if tbl2.antiGummyEnabled then
	setAntiGummy(true)
end

if tbl2.antiPaintEnabled then
	setAntiPaint(true)
end

if tbl2.antiBoogieEnabled then
	setAntiBoogie(true)
end

if tbl2.spamLaserEnabled then
	setSpamLaser(true)
end

if tbl2.spamPaintEnabled then
	setSpamPaint(true)
end

if tbl2.carrySpeedEnabled then
	tbl2.normalSpeedEnabled = false
	setCarrySpeedOn(true)
	setNormalSpeedOn(false)
else
	tbl2.normalSpeedEnabled = true
	tbl2.carrySpeedEnabled = false
	setNormalSpeedOn(true)
	setCarrySpeedOn(false)
end

local setSwitchVisualRef3 = setSwitchVisual
setSwitchVisualRef3(nsSwitch, nsKnob, tbl2.normalSpeedEnabled, true)
setSwitchVisualRef3(carrySwitch, carryKnob, tbl2.carrySpeedEnabled, true)

if tbl2.fovEnabled then
	setFovOn(true)
end

if tbl2.destroySentry then
	setDestroySentry(true)
end

if tbl2.infJumpEnabled then
	setInfJump(true)
end

pcall(updateJumpButtons)
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		task.wait(0.2)
		if flag7 then
			func14(player, character)
		end
	end)
end)

for _, player in ipairs(Players:GetPlayers()) do
	if player ~= LocalPlayer then
		player.CharacterAdded:Connect(function(character)
			task.wait(0.2)
			if flag7 then
				func14(player, character)
			end
		end)
	end
end

textButton1.MouseButton1Click:Connect(function()
	flag2 = not flag2

	if flag2 then
		frame2.Visible = false
		frame5.Visible = true
		textLabel.Text = tbl.HubName
		textLabel1.Text = "Configuración"
	else
		frame2.Visible = true
		frame5.Visible = false
		textLabel.Text = tbl.HubName
		textLabel1.Text = tbl.SubTitle
	end

	if not flag1 then
		TweenService:Create(
			squircleBorderWrap,
			TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{Size = UDim2.new(0, 220, 0, (func39()))}
		)
			:Play()
	end
end)
textButton4.Activated:Connect(function()
	func36(textButton4, {Color3.fromRGB(255, 255, 255), Color3.fromRGB(196, 196, 196)}, 135)
	task.delay(
		0.15,
		function()
			func36(textButton4, {Color3.fromRGB(149, 149, 149), Color3.fromRGB(106, 106, 106)}, 135)
		end
	)
	collectWebRopes()
	func20()
	func35()

	if not v77 or not v77.Parent then
		return
	end

	pcall(function()
		v77:SetNetworkOwner(LocalPlayer)
		local Humanoid = v77.Parent:FindFirstChild("Humanoid")

		if Humanoid then
			Humanoid.PlatformStand = true
			Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
		end
	end)

	if v78 then
		v78:Disconnect()
		v78 = nil
	end

	v78 = RunService.Heartbeat:Connect(function()
		func20()
		if v77 and v77.Parent then
			func19(true)
			local v1 = math.random() > 0.5 and 500 or -650
			local linearVelocity = Instance.new("LinearVelocity")
			linearVelocity.MaxForce = Vector3.new(0, math.huge, 0)
			linearVelocity.VectorVelocity = Vector3.new(0, v1, 0)
			linearVelocity.Attachment0 =
				v77:FindFirstChild("RootAttachment") or Instance.new("Attachment", v77)
			linearVelocity.Parent = v77
			Debris:AddItem(linearVelocity, 0.025)
			local v2 = v77
			v2.CFrame = v2.CFrame + Vector3.new(0, v1 * 0.015, 0)
		else
			func19(false)
			func21()

			if v78 then
				v78:Disconnect()
				v78 = nil
			end

			func34()
		end
	end)
end)
textButton3.MouseButton1Click:Connect(function()
	if flag then
		flag = false
		textButton3.Text = v76 and "[ " .. v76.Name .. " ]" or "[ NONE ]"
		return
	end

	flag = true
	textButton3.Text = "[ ... ]"
end)
local tbl12 = {}
tbl12[Enum.KeyCode.W] = true
tbl12[Enum.KeyCode.A] = true
tbl12[Enum.KeyCode.S] = true
tbl12[Enum.KeyCode.D] = true
tbl12[Enum.KeyCode.Space] = true
tbl12[Enum.KeyCode.Return] = true
tbl12[Enum.KeyCode.Slash] = true
tbl12[Enum.KeyCode.Escape] = true
tbl12[Enum.KeyCode.Unknown] = true
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if flag then
		if input.UserInputType == Enum.UserInputType.Keyboard then
			if input.KeyCode == Enum.KeyCode.Escape then
				flag = false
				textButton3.Text = v76 and "[ " .. v76.Name .. " ]" or "[ NONE ]"
				return
			end
			if not tbl12[input.KeyCode] then
				v76 = input.KeyCode
				flag = false
				textButton3.Text = "[ " .. v76.Name .. " ]"
				func16()
			end
		elseif
			input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1
		then
			task.delay(
				0.1,
				function()
					if flag then
						flag = false
						textButton3.Text = v76 and "[ " .. v76.Name .. " ]" or "[ NONE ]"
					end
				end
			)
		end
		return
	end
	if gameProcessed then
		return
	end
end)
textButton.MouseButton1Click:Connect(function()
	flag1 = not flag1
	TweenService:Create(
		squircleBorderWrap,
		TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{Size = UDim2.new(0, 220, 0, (func39()))}
	)
		:Play()
	frame1.Visible = not flag1
	textButton.Text = flag1 and "+" or "−"
end)
textButton2.MouseButton1Click:Connect(function()
	pcall(function()
		local XYRONCartelPos1 = workspace:FindFirstChild("XYRONCartelPos1")

		if XYRONCartelPos1 then
			XYRONCartelPos1:Destroy()
		end

		local XYRONCartelPos2 = workspace:FindFirstChild("XYRONCartelPos2")

		if XYRONCartelPos2 then
			XYRONCartelPos2:Destroy()
		end
	end)
	if filthyHubInstaReset then
		filthyHubInstaReset:Destroy()
	end
end)
LocalPlayer.CharacterAdded:Connect(function(character)
	Character = character
	v1 = character:WaitForChild("Humanoid")
	v2 = character:WaitForChild("HumanoidRootPart")
	func31()

	if v78 then
		v78:Disconnect()
		v78 = nil
	end

	task.spawn(function()
		local HumanoidRootPart = character:WaitForChild("HumanoidRootPart", 5)

		if HumanoidRootPart then
			HumanoidRootPart.Anchored = false
			HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
			HumanoidRootPart.AssemblyAngularVelocity = Vector3.zero
		end

		func21()

		if flag8 then
			task.wait(0.2)
			func12(character, true)
		end
	end)
	local Humanoid = character:WaitForChild("Humanoid", 5)

	if Humanoid then
		Humanoid.Died:Connect(function()
			if v78 then
				v78:Disconnect()
				v78 = nil
			end

			func19(false)
			func21()
			func31()
		end)
	end

	func37(character)
end)
func37(LocalPlayer.Character)
local LocalPlayer1 = Players.LocalPlayer
local v85
local v86
local connection2
local connection3
local v73 =
	cloneref
		or function(arg1)
			return arg1
		end
local v74 =
	clonefunction
		or function(arg1)
			return arg1
		end
local v75 = debug and debug.getconstants or getconstants

local function func45(arg1)
	local v1 = arg1 or 100

	if
		not LocalPlayer1.Character or not LocalPlayer1.Character:FindFirstChild("HumanoidRootPart")
	then
		return nil
	end

	local Position = LocalPlayer1.Character.HumanoidRootPart.Position
	local playerRef
	local v2 = v1

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer1 and player.Character then
			local Humanoid = player.Character:FindFirstChildOfClass("Humanoid")
			local HumanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")

			if HumanoidRootPart and Humanoid and Humanoid.Health > 0 then
				local Magnitude = (HumanoidRootPart.Position - Position).Magnitude
				if Magnitude < v2 then
					v2 = Magnitude
					playerRef = player
				end
			end
		end
	end

	return playerRef
end

local function func46(arg1)
	if not arg1 or not v85 or not v86 then
		return
	end
	pcall(function()
		v86(v85, arg1.Position, arg1)
	end)
end

local function func47(arg1)
	if not arg1 or not v85 or not v86 then
		return
	end

	local Character = LocalPlayer1.Character
	local Backpack = LocalPlayer1:FindFirstChild("Backpack")
	local v1 =
		Backpack and Backpack:FindFirstChild("Web Slinger")
			or Character and Character:FindFirstChild("Web Slinger")

	if v1 and v1:FindFirstChild("Handle") then
		pcall(function()
			local new = Vector3.new
			local X = arg1.Position.X
			v86(v85, new(X, arg1.Position.Y, arg1.Position.Z), arg1, v1.Handle)
		end)
	end
end

local function func48()
	local Character = LocalPlayer1.Character
	local Backpack = LocalPlayer1:FindFirstChild("Backpack")
	local v1 =
		Backpack and Backpack:FindFirstChild("Laser Cape")
			or Character and Character:FindFirstChild("Laser Cape")

	if not v1 then
		return
	end

	if connection2 then
		pcall(function()
			connection2:Disconnect()
		end)
	end

	connection2 = v1.Activated:Connect(function()
		local v1 = func45(100)
		if v1 and v1.Character then
			local HumanoidRootPart = v1.Character:FindFirstChild("HumanoidRootPart")
			if HumanoidRootPart then
				func46(HumanoidRootPart)
			end
		end
	end)
end

local function func49()
	local Character = LocalPlayer1.Character
	local Backpack = LocalPlayer1:FindFirstChild("Backpack")
	local v1 =
		Backpack and Backpack:FindFirstChild("Web Slinger")
			or Character and Character:FindFirstChild("Web Slinger")

	if not v1 then
		return
	end

	if connection3 then
		pcall(function()
			connection3:Disconnect()
		end)
	end

	connection3 = v1.Activated:Connect(function()
		local v1 = func45(100)
		if v1 and v1.Character then
			local HumanoidRootPart = v1.Character:FindFirstChild("HumanoidRootPart")
			if HumanoidRootPart then
				func47(HumanoidRootPart)
			end
		end
	end)
end

local function func50()
	pcall(func48)
	pcall(func49)
end

task.spawn(function()
	local Packages = ReplicatedStorage:FindFirstChild("Packages")

	if not Packages then
		return
	end

	local Net = Packages:FindFirstChild("Net")

	if not Net then
		return
	end

	local function func()
		if v85 then
			return true
		end

		if not (getconnections and v75) then
			return false
		end

		local flag = false

		for _, child in ipairs(Net:GetChildren()) do
			if child:IsA("RemoteEvent") then
				local ok, result = pcall(getconnections, child.OnClientEvent)
				if ok and type(result) == "table" then
					for _, v1 in ipairs(result) do
						if v1 and type(v1.Function) == "function" then
							local ok1, result1 = pcall(v75, v1.Function)
							if ok1 and type(result1) == "table" then
								for _, v2 in ipairs(result1) do
									if v2 == "PaintballHitted" then
										v85 = v73(child)
										v86 = v74(v85.FireServer)
										flag = true
										break
									end
								end
							end
						end
						if flag then
							if v85 then
								func50()
								return true
							end
							return false
						end
					end
				end
			end
			if flag then
				break
			end
		end

		if v85 then
			func50()
			return true
		end

		return false
	end

	if not func() then
		Net.ChildAdded:Connect(function()
			if not v85 then
				task.defer(func)
			end
		end)
	end
end)
LocalPlayer1.CharacterAdded:Connect(function(character)
	task.wait(0.3)
	func50()

	if character then
		character.ChildAdded:Connect(function()
			task.wait(0.1)
			func50()
		end)
	end
end)

if LocalPlayer1.Character then
	LocalPlayer1.Character.ChildAdded:Connect(function()
		task.wait(0.1)
		func50()
	end)
end

if LocalPlayer1.Backpack then
	LocalPlayer1.Backpack.ChildAdded:Connect(function()
		task.wait(0.1)
		func50()
	end)
end

-- =========================================================
-- XYRON ALL GEARS | BASE / BRAINROT TELEPORT MODULE
-- Integrated from TP BASE ALL GEARS XYRON
-- =========================================================
do

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

-- TP panel is attached to the shared XYRON ALL GEARS ScreenGui.
local gui = filthyHubInstaReset
if not gui or not gui.Parent then
    gui = PlayerGui:FindFirstChild("XYRON_ALL_GEARS")
end
if not gui then
    warn("XYRON ALL GEARS: main interface was not found; TP panel skipped.")
    return
end

local oldGui = gui:FindFirstChild("XYRON_TP_PANEL")
if oldGui then oldGui:Destroy() end

for _, v in pairs(workspace:GetChildren()) do
    if v:IsA("Part") and v.Name:match("TP_MARKER") then v:Destroy() end
end

local AutoPotion = false
local AutoPotionUsed = false

local PW, PH = 260, 290
local FULL_SIZE = UDim2.new(0, PW, 0, PH)
local MIN_SIZE = UDim2.new(0, PW, 0, 95)

local MainFrame = Instance.new("Frame", gui)
MainFrame.Name = "XYRON_TP_PANEL"
MainFrame.Size = FULL_SIZE
MainFrame.Position = UDim2.new(0.5, -PW/2, 0.5, 78)
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.ClipsDescendants = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 16)
local tpShadow = Instance.new("Frame")
tpShadow.Name = "TPShadow"
tpShadow.Size = MainFrame.Size
tpShadow.Position = UDim2.new(
    MainFrame.Position.X.Scale, MainFrame.Position.X.Offset + 5,
    MainFrame.Position.Y.Scale, MainFrame.Position.Y.Offset + 6
)
tpShadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
tpShadow.BackgroundTransparency = 0.35
tpShadow.BorderSizePixel = 0
tpShadow.ZIndex = MainFrame.ZIndex - 1
tpShadow.Parent = gui
Instance.new("UICorner", tpShadow).CornerRadius = UDim.new(0, 16)


local dpSt = Instance.new("UIStroke", MainFrame)
dpSt.Color = Color3.fromRGB(175, 175, 175)
dpSt.Thickness = 1.4

local dragging, dragStart, startPos
MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        local conn
        conn = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
                conn:Disconnect()
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

local title = Instance.new("TextLabel")
title.Parent = MainFrame
title.Size = UDim2.new(0, 130, 0, 30)
title.Position = UDim2.new(0, 12, 0, 14)
title.BackgroundTransparency = 1
title.Text = "XYRON TP"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextScaled = true
title.Font = Enum.Font.GothamBold

local pingLabel = Instance.new("TextLabel")
pingLabel.Parent = MainFrame
pingLabel.Size = UDim2.new(0, 65, 0, 20)
pingLabel.Position = UDim2.new(0, 150, 0, 18)
pingLabel.BackgroundTransparency = 1
pingLabel.Text = "Ping: ---"
pingLabel.TextColor3 = Color3.new(1, 1, 1)
pingLabel.TextScaled = false
pingLabel.TextSize = 12
pingLabel.Font = Enum.Font.GothamBold
pingLabel.TextXAlignment = Enum.TextXAlignment.Right

local function CreateButton(text, posY, color)
    local btn = Instance.new("TextButton")
    btn.Parent = MainFrame
    btn.Size = UDim2.new(0, 220, 0, 38)
    btn.Position = UDim2.new(0, 20, 0, posY)
    btn.BackgroundColor3 = color
    btn.BackgroundTransparency = 0.3
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamSemibold
    btn.Text = text
    btn.AutoLocalize = false
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
    Instance.new("UIStroke", btn).Color = Color3.fromRGB(255, 255, 255)
    return btn
end

local save1 = CreateButton("Base", 65, Color3.fromRGB(30, 30, 30))
local save2 = CreateButton("Brainrot", 113, Color3.fromRGB(30, 30, 30))
local autoPotionBtn = CreateButton("Auto Potion: OFF", 161, Color3.fromRGB(30, 30, 30))
local tpButton = CreateButton("TELEPORT", 209, Color3.fromRGB(50, 50, 50))

local hideBtn = Instance.new("TextButton")
hideBtn.Parent = MainFrame
hideBtn.Size = UDim2.new(0, 22, 0, 22)
hideBtn.Position = UDim2.new(0, 228, 0, 15)
hideBtn.Text = "v"
hideBtn.TextScaled = false
hideBtn.TextSize = 12
hideBtn.TextColor3 = Color3.new(1, 1, 1)
hideBtn.Font = Enum.Font.GothamBold
hideBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
hideBtn.BackgroundTransparency = 0
hideBtn.AutoLocalize = false
Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", hideBtn).Color = Color3.fromRGB(255, 255, 255)

local savesVisible = true
local shadowSync
shadowSync = RunService.RenderStepped:Connect(function()
    if not MainFrame.Parent or not tpShadow.Parent then
        if shadowSync then shadowSync:Disconnect() end
        return
    end
    tpShadow.Size = MainFrame.Size
    tpShadow.Position = UDim2.new(
        MainFrame.Position.X.Scale, MainFrame.Position.X.Offset + 5,
        MainFrame.Position.Y.Scale, MainFrame.Position.Y.Offset + 6
    )
end)
local function applyLayout()
    if savesVisible then
        MainFrame.Size = FULL_SIZE
        save1.Visible = true
        save2.Visible = true
        autoPotionBtn.Visible = true
    else
        MainFrame.Size = MIN_SIZE
        save1.Visible = false
        save2.Visible = false
        autoPotionBtn.Visible = false
    end
    tpButton.Position = savesVisible and UDim2.new(0,20,0,209) or UDim2.new(0,20,0,55)
end

hideBtn.MouseButton1Click:Connect(function()
    savesVisible = not savesVisible
    hideBtn.Text = savesVisible and "v" or "^"
    applyLayout()
end)

applyLayout()

task.spawn(function()
    while task.wait(0.3) do
        local ok, pingMs = pcall(function()
            return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
        end)
        pingMs = ok and pingMs or 0
        pingLabel.Text = "Ping: " .. pingMs
        
        if pingMs < 60 then
            pingLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        elseif pingMs < 120 then
            pingLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
        else
            pingLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
        end
    end
end)

local savedPositions = {}
local markers = {}
local saving = false
local teleporting = false

local function CreateMarker(index, position)
    if markers[index] then markers[index]:Destroy() end
    local part = Instance.new("Part")
    part.Name = "TP_MARKER_" .. index
    part.Shape = Enum.PartType.Ball
    part.Size = Vector3.new(2.5,2.5,2.5)
    part.Anchored = true
    part.CanCollide = false
    part.Material = Enum.Material.Neon
    part.Position = position
    part.Parent = workspace
    if index == 1 then
        part.Color = Color3.fromRGB(255, 255, 255)
    else
        part.Color = Color3.fromRGB(100, 100, 100)
    end
    
    local light = Instance.new("PointLight")
    light.Parent = part
    light.Brightness = 2
    light.Range = 10
    light.Color = part.Color
    markers[index] = part
end

local function SavePosition(index, button)
    if saving then return end
    saving = true
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local hrp = char:WaitForChild("HumanoidRootPart")
    savedPositions[index] = hrp.Position
    CreateMarker(index, hrp.Position)
    local msgs = {"Base guardada", "Brainrot guardado"}
    button.Text = msgs[index] or "Guardado"
    task.delay(2, function() 
        button.Text = (index == 1 and "Base") or "Brainrot"
    end)
    task.delay(0.2, function() saving = false end)
end

save1.MouseButton1Click:Connect(function() SavePosition(1, save1) end)
save2.MouseButton1Click:Connect(function() SavePosition(2, save2) end)

autoPotionBtn.MouseButton1Click:Connect(function()
    if AutoPotionUsed then
        autoPotionBtn.Text = "MUERE PARA REUSAR"
        task.wait(1.5)
        autoPotionBtn.Text = "USADO - MUERE PARA REUSAR"
        return
    end
    
    AutoPotion = not AutoPotion
    autoPotionBtn.Text = AutoPotion and "Auto Potion: ON" or "Auto Potion: OFF"
    autoPotionBtn.BackgroundColor3 = AutoPotion and Color3.fromRGB(50, 50, 50) or Color3.fromRGB(30, 30, 30)
    autoPotionBtn.BackgroundTransparency = 0.3
end)

local function EquipOnlyCarpet()
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not char or not backpack then return false end
    for _, tool in pairs(char:GetChildren()) do
        if tool:IsA("Tool") then tool.Parent = backpack end
    end
    for _, tool in pairs(backpack:GetChildren()) do
        if tool:IsA("Tool") and string.find(tool.Name:lower(), "carpet") then
            tool.Parent = char
            return true
        end
    end
    return false
end

local function SmoothTP(hrp, pos)
    if not hrp then return end
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    local tween = TweenService:Create(hrp, TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {CFrame = CFrame.new(pos)})
    tween:Play()
    tween.Completed:Wait()
end

tpButton.MouseButton1Click:Connect(function()
    if teleporting then return end
    if not savedPositions[1] or not savedPositions[2] then return end

    teleporting = true
    task.spawn(function()
        local char = LocalPlayer.Character
        if not char then teleporting = false return end
        local hrp = char:WaitForChild("HumanoidRootPart")
        local hum = char:WaitForChild("Humanoid")
        
        EquipOnlyCarpet()
        task.wait(0.001)

        SmoothTP(hrp, savedPositions[1])
        task.wait(0.01)

        SmoothTP(hrp, savedPositions[2])

        if AutoPotion and not AutoPotionUsed then
            AutoPotionUsed = true
            autoPotionBtn.Text = "USADO"
            autoPotionBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
            autoPotionBtn.BackgroundTransparency = 0.3
            
            task.wait(0.15)
            local backpack = LocalPlayer:FindFirstChild("Backpack")
            if backpack then
                for _, tool in pairs(char:GetChildren()) do
                    if tool:IsA("Tool") then tool.Parent = backpack end
                end
                task.wait(0.05)
                for _, tool in pairs(backpack:GetChildren()) do
                    if tool:IsA("Tool") then
                        local name = tool.Name:lower()
                        if name:find("giant") or name:find("huge") or name:find("gigant") then
                            tool.Parent = char
                            task.wait(0.03)
                            tool:Activate()
                            break
                        end
                    end
                end
            end
        end

        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        camera.CameraType = Enum.CameraType.Custom
        camera.CameraSubject = hum
        teleporting = false
    end)
end)

LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(1)
    AutoPotionUsed = false
    if AutoPotion then
        autoPotionBtn.Text = "Auto Potion: ON"
        autoPotionBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    else
        autoPotionBtn.Text = "Auto Potion: OFF"
        autoPotionBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    end
    autoPotionBtn.BackgroundTransparency = 0.3
end)

task.spawn(function()
    local toggle = false
    while true do
        toggle = not toggle
        tpButton.BackgroundColor3 = toggle and Color3.fromRGB(60, 60, 60) or Color3.fromRGB(40, 40, 40)
        tpButton.BackgroundTransparency = 0.3
        task.wait(0.4)
    end
end)

print("XYRON ALL GEARS loaded!")
end
