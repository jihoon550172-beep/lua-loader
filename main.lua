-- === [Combat & Control Suite - 프레임 부스트 + 투명 구조물 제외 + 0.01~5.00 강도] ===
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local playerAimbotEnabled = false
local aiAimbotEnabled = false
local autoFireEnabled = false
local noRecoilEnabled = false
local fastFireEnabled = false
local fpsBoostEnabled = false

local aimSensitivity = 0.50 -- 기본 강도 (최소 0.01 ~ 최대 5.00)
local isHoldingRightClick = false
local lockedTarget = nil
local lastShootTime = 0
local frameSkip = 0
local fpsBoostApplied = false

if CoreGui:FindFirstChild("CombatOnlyGui") then
	CoreGui.CombatOnlyGui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CombatOnlyGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = CoreGui

-- 컴뱃 패널
local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 240, 0, 360)
Frame.Position = UDim2.new(0.05, 0, 0.2, 0)
Frame.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
Frame.Active = true
Frame.Draggable = true
Frame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = Frame

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(70, 70, 90)
UIStroke.Thickness = 1.5
UIStroke.Parent = Frame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0.7, 0, 0, 25)
TitleLabel.Position = UDim2.new(0.075, 0, 0.018, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.TextColor3 = Color3.fromRGB(255, 165, 0)
TitleLabel.TextSize = 12
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = "⚔️ 컴뱃 & 강도 제어 패널"
TitleLabel.Parent = Frame

local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 22, 0, 22)
CloseButton.Position = UDim2.new(0.81, 0, 0.020, 0)
CloseButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.TextSize = 12
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Text = "X"
CloseButton.Parent = Frame

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 4)
CloseCorner.Parent = CloseButton

CloseButton.MouseButton1Click:Connect(function()
	ScreenGui:Destroy()
end)

local function createButton(posY, text)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.85, 0, 0, 26)
	btn.Position = UDim2.new(0.075, 0, posY, 0)
	btn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextSize = 11
	btn.Font = Enum.Font.GothamBold
	btn.Text = text .. ": OFF"
	btn.Parent = Frame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = btn
	return btn
end

local PlayerAimBtn = createButton(0.105, "플레이어 에임봇")
local AiAimBtn     = createButton(0.205, "AI 에임봇")
local AutoFireBtn  = createButton(0.305, "오토 파이어")
local NoRecoilBtn  = createButton(0.405, "반동 제거")
local FastFireBtn  = createButton(0.505, "초고속 연사")
local FpsBoostBtn  = createButton(0.605, "프레임 부스트")

-- 강도 조절 영역 (0.01 단위 미세 조절)
local SensContainer = Instance.new("Frame")
SensContainer.Size = UDim2.new(0.85, 0, 0, 56)
SensContainer.Position = UDim2.new(0.075, 0, 0.72, 0)
SensContainer.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
SensContainer.Parent = Frame

local SensCorner = Instance.new("UICorner")
SensCorner.CornerRadius = UDim.new(0, 6)
SensCorner.Parent = SensContainer

local SensLabel = Instance.new("TextLabel")
SensLabel.Size = UDim2.new(0.9, 0, 0, 20)
SensLabel.Position = UDim2.new(0.05, 0, 0.04, 0)
SensLabel.BackgroundTransparency = 1
SensLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
SensLabel.TextSize = 11
SensLabel.Font = Enum.Font.GothamBold
SensLabel.TextXAlignment = Enum.TextXAlignment.Left
SensLabel.Text = string.format("강도: %.2f (0.01~5.00)", aimSensitivity)
SensLabel.Parent = SensContainer

local function createStepBtn(text, posX, width)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, width, 0, 22)
	b.Position = UDim2.new(posX, 0, 0.50, 0)
	b.BackgroundColor3 = Color3.fromRGB(65, 65, 85)
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.TextSize = 10
	b.Font = Enum.Font.GothamBold
	b.Text = text
	b.Parent = SensContainer

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 4)
	c.Parent = b
	return b
end

local MinusFineBtn = createStepBtn("-0.01", 0.05, 42)
local MinusBigBtn  = createStepBtn("-0.5",  0.27, 36)
local PlusBigBtn   = createStepBtn("+0.5",  0.46, 36)
local PlusFineBtn  = createStepBtn("+0.01", 0.65, 42)
local ResetBtn     = createStepBtn("0.01",  0.85, 26)

local function refreshSensLabel()
	aimSensitivity = math.clamp(math.floor(aimSensitivity * 100 + 0.5) / 100, 0.01, 5.00)
	SensLabel.Text = string.format("강도: %.2f (0.01~5.00)", aimSensitivity)
end

MinusFineBtn.MouseButton1Click:Connect(function()
	aimSensitivity = aimSensitivity - 0.01
	refreshSensLabel()
end)

MinusBigBtn.MouseButton1Click:Connect(function()
	aimSensitivity = aimSensitivity - 0.50
	refreshSensLabel()
end)

PlusBigBtn.MouseButton1Click:Connect(function()
	aimSensitivity = aimSensitivity + 0.50
	refreshSensLabel()
end)

PlusFineBtn.MouseButton1Click:Connect(function()
	aimSensitivity = aimSensitivity + 0.01
	refreshSensLabel()
end)

ResetBtn.MouseButton1Click:Connect(function()
	aimSensitivity = 0.01
	refreshSensLabel()
end)

-- 캐릭터 소속 파츠인지 판별 (플레이어/NPC 모델 보호)
local function isCharacterPart(obj)
	local model = obj:FindFirstAncestorOfClass("Model")
	if model and model:FindFirstChildOfClass("Humanoid") then
		return true
	end
	return false
end

-- 안 보이는(거의/완전 투명한) 구조물 파츠 처리
local function cullInvisibleStructure(obj)
	if not obj:IsA("BasePart") then return end
	if isCharacterPart(obj) then return end

	if obj.Transparency >= 0.95 or obj.LocalTransparencyModifier >= 0.95 then
		pcall(function()
			obj.CastShadow = false
			obj.CanQuery = false
			obj.CanTouch = false
			if obj:IsA("MeshPart") then
				obj.RenderFidelity = Enum.RenderFidelity.Performance
			end
		end)
	end
end

-- 프레임 부스트 로직 (그림자·후처리·재질 부하 감소 + 투명 구조물 제외 + FPS 상한 해제)
local function applyFpsBoost()
	if fpsBoostApplied then return end
	fpsBoostApplied = true

	pcall(function()
		if setfpscap then
			setfpscap(999)
		end
	end)

	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 1e9
		for _, effect in ipairs(Lighting:GetChildren()) do
			if effect:IsA("PostEffect") then
				effect.Enabled = false
			end
		end
	end)

	pcall(function()
		for _, obj in ipairs(Workspace:GetDescendants()) do
			if obj:IsA("BasePart") then
				obj.CastShadow = false
				if obj:IsA("MeshPart") then
					obj.RenderFidelity = Enum.RenderFidelity.Performance
				end
				cullInvisibleStructure(obj)
			elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") then
				obj.Enabled = false
			elseif obj:IsA("Decal") or obj:IsA("Texture") then
				if obj.Transparency >= 0.95 then
					obj.Transparency = 1
				end
			end
		end
	end)

	-- 이후 새로 생성되는 투명 구조물도 자동 제외
	Workspace.DescendantAdded:Connect(function(desc)
		if fpsBoostEnabled then
			cullInvisibleStructure(desc)
		end
	end)
end

local function updateButtonState(btn, state, text)
	if state then
		btn.BackgroundColor3 = Color3.fromRGB(40, 180, 60)
		btn.Text = text .. ": ON"
	else
		btn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
		btn.Text = text .. ": OFF"
	end
end

PlayerAimBtn.MouseButton1Click:Connect(function()
	playerAimbotEnabled = not playerAimbotEnabled
	updateButtonState(PlayerAimBtn, playerAimbotEnabled, "플레이어 에임봇")
	if not playerAimbotEnabled and not aiAimbotEnabled then lockedTarget = nil end
end)

AiAimBtn.MouseButton1Click:Connect(function()
	aiAimbotEnabled = not aiAimbotEnabled
	updateButtonState(AiAimBtn, aiAimbotEnabled, "AI 에임봇")
	if not playerAimbotEnabled and not aiAimbotEnabled then lockedTarget = nil end
end)

AutoFireBtn.MouseButton1Click:Connect(function()
	autoFireEnabled = not autoFireEnabled
	updateButtonState(AutoFireBtn, autoFireEnabled, "오토 파이어")
end)

NoRecoilBtn.MouseButton1Click:Connect(function()
	noRecoilEnabled = not noRecoilEnabled
	updateButtonState(NoRecoilBtn, noRecoilEnabled, "반동 제거")
end)

FastFireBtn.MouseButton1Click:Connect(function()
	fastFireEnabled = not fastFireEnabled
	updateButtonState(FastFireBtn, fastFireEnabled, "초고속 연사")
end)

FpsBoostBtn.MouseButton1Click:Connect(function()
	fpsBoostEnabled = not fpsBoostEnabled
	updateButtonState(FpsBoostBtn, fpsBoostEnabled, "프레임 부스트")
	if fpsBoostEnabled then
		applyFpsBoost()
	end
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		isHoldingRightClick = true
	end
	if gp then return end
	if input.KeyCode == Enum.KeyCode.Insert then
		Frame.Visible = not Frame.Visible
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		isHoldingRightClick = false
		lockedTarget = nil
	end
end)

local function isPlayer(model)
	return Players:GetPlayerFromCharacter(model) ~= nil
end

local function isVisible(targetPart, characterModel)
	local cameraPos = Camera.CFrame.Position
	local direction = targetPart.Position - cameraPos
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, characterModel}
	
	local raycastResult = Workspace:Raycast(cameraPos, direction, raycastParams)
	return not raycastResult or raycastResult.Instance:IsDescendantOf(characterModel)
end

local function isTargetValid(headPart)
	if not headPart or not headPart.Parent then return false end
	local model = headPart.Parent
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return false end
	
	if model == LocalPlayer.Character then return false end
	
	local targetIsPlayer = isPlayer(model)
	local isValidMode = (playerAimbotEnabled and targetIsPlayer) or (aiAimbotEnabled and not targetIsPlayer)
	if not isValidMode then return false end
	
	return isVisible(headPart, model)
end

local function getClosestVisibleHeadInFOV()
	local closestHead = nil
	local shortestDistance = math.huge
	local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

	local function scanFolder(parent)
		for _, obj in ipairs(parent:GetChildren()) do
			if obj:IsA("Model") then
				local head = obj:FindFirstChild("Head") or obj:FindFirstChild("UpperTorso") or obj:FindFirstChild("Torso")
				if head and isTargetValid(head) then
					local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
					if onScreen then
						local targetPos2D = Vector2.new(screenPos.X, screenPos.Y)
						local distance = (targetPos2D - screenCenter).Magnitude
						if distance < shortestDistance then
							shortestDistance = distance
							closestHead = head
						end
					end
				end
			end
			if obj:IsA("Folder") or obj:IsA("Model") then
				scanFolder(obj)
			end
		end
	end

	scanFolder(Workspace)
	return closestHead
end

local function triggerShoot(targetPart)
	local char = LocalPlayer.Character
	if char then
		local tool = char:FindFirstChildOfClass("Tool")
		if tool then
			tool:Activate()
			pcall(function()
				for _, remote in ipairs(tool:GetDescendants()) do
					if remote:IsA("RemoteEvent") then
						local name = remote.Name:lower()
						if name:find("fire") or name:find("shoot") or name:find("damage") or name:find("hit") then
							remote:FireServer(targetPart.Position)
						end
					end
				end
			end)
		end
	end
	pcall(function()
		local screenPos = Camera:WorldToViewportPoint(targetPart.Position)
		VirtualUser:Button1Down(Vector2.new(screenPos.X, screenPos.Y), Camera.CFrame)
		task.wait(0.001)
		VirtualUser:Button1Up(Vector2.new(screenPos.X, screenPos.Y), Camera.CFrame)
	end)
end

RunService.RenderStepped:Connect(function()
	frameSkip = frameSkip + 1
	if frameSkip % 2 == 0 then
		local char = LocalPlayer.Character
		if char then
			local tool = char:FindFirstChildOfClass("Tool")
			if tool then
				if noRecoilEnabled or fastFireEnabled then
					for _, desc in ipairs(tool:GetDescendants()) do
						if desc:IsA("NumberValue") or desc:IsA("IntValue") then
							local name = desc.Name:lower()
							if noRecoilEnabled and (name:find("recoil") or name:find("spread") or name:find("kick")) then
								desc.Value = 0
							end
							if fastFireEnabled and (name:find("cooldown") or name:find("firerate") or name:find("delay") or name:find("rate")) then
								desc.Value = 0.001
							end
						end
					end
				end
			end
		end
	end

	local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

	if (playerAimbotEnabled or aiAimbotEnabled) and isHoldingRightClick then
		if not isTargetValid(lockedTarget) then
			lockedTarget = getClosestVisibleHeadInFOV()
		end
		
		if lockedTarget then
			local screenPos, onScreen = Camera:WorldToViewportPoint(lockedTarget.Position)
			if onScreen then
				local targetVector = Vector2.new(screenPos.X, screenPos.Y) - screenCenter
				
				if mousemoverel then
					local fovScale = math.clamp(Camera.FieldOfView / 70, 0.15, 1.0)
					if targetVector.Magnitude > 0.5 then
						local smoothFactor = aimSensitivity * fovScale
						local moveX = math.clamp(targetVector.X * smoothFactor, -100, 100)
						local moveY = math.clamp(targetVector.Y * smoothFactor, -100, 100)
						mousemoverel(moveX, moveY)
					end
				end

				pcall(function()
					Mouse.Target = lockedTarget
					Mouse.Hit = lockedTarget.CFrame
				end)

				local shootInterval = fastFireEnabled and 0.005 or 0.08
				if autoFireEnabled and (tick() - lastShootTime >= shootInterval) then
					lastShootTime = tick()
					triggerShoot(lockedTarget)
				end
			end
		end
	else
		lockedTarget = nil
	end
end)
