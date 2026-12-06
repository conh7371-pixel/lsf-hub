local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local parentGui = player:WaitForChild("PlayerGui")

local existing = parentGui:FindFirstChild("LSF_Skibidi_Hub")
if existing then
	existing:Destroy()
end

local CONFIG = {
	HubTitle = "lsf skibidi hub",
	StartBalance = 1000,
	AnimationDuration = 1.2,
	RobuxIconId = "rbxassetid://10828098232",
	SoundId = "rbxassetid://131961136",
	DefaultWalkSpeed = 16,
	SprintWalkSpeed = 28
}

local currentBalance = CONFIG.StartBalance
local displayedBalance = CONFIG.StartBalance
local activeConnection = nil
local sprintEnabled = false

local function formatNumber(n)
	local formatted = tostring(math.floor(n))
	while true do
		local k
		formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", '%1,%2')
		if k == 0 then break end
	end
	return formatted
end

local function makeDraggable(dragHandle, targetFrame)
	local dragging = false
	local dragInput, dragStart, startPos

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType.Touch == input.UserInputType then
			dragging = true
			dragStart = input.Position
			startPos = targetFrame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType.Touch == input.UserInputType then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			targetFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LSF_Skibidi_Hub"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 999999
screenGui.Parent = parentGui

local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "ToggleButton"
toggleBtn.Size = UDim2.new(0, 64, 0, 34)
toggleBtn.Position = UDim2.new(0, 16, 0.5, -17)
toggleBtn.BackgroundColor3 = Color3.fromRGB(28, 30, 36)
toggleBtn.Text = "LSF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 215, 0)
toggleBtn.TextSize = 15
toggleBtn.Font = Enum.Font.GothamBlack
toggleBtn.Parent = screenGui

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 10)
toggleCorner.Parent = toggleBtn

local toggleStroke = Instance.new("UIStroke")
toggleStroke.Color = Color3.fromRGB(255, 215, 0)
toggleStroke.Thickness = 1.5
toggleStroke.Parent = toggleBtn

local hubFrame = Instance.new("Frame")
hubFrame.Name = "MainHub"
hubFrame.Size = UDim2.new(0, 300, 0, 235)
hubFrame.Position = UDim2.new(0.5, -150, 0.5, -117)
hubFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 26)
hubFrame.BackgroundTransparency = 0.05
hubFrame.Parent = screenGui

local hubCorner = Instance.new("UICorner")
hubCorner.CornerRadius = UDim.new(0, 14)
hubCorner.Parent = hubFrame

local hubStroke = Instance.new("UIStroke")
hubStroke.Color = Color3.fromRGB(255, 215, 0)
hubStroke.Thickness = 1.5
hubStroke.Parent = hubFrame

local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 38)
topBar.BackgroundColor3 = Color3.fromRGB(30, 33, 39)
topBar.Parent = hubFrame

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 14)
topCorner.Parent = topBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -80, 1, 0)
titleLabel.Position = UDim2.new(0, 14, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = CONFIG.HubTitle
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 16
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = topBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -36, 0.5, -14)
closeBtn.BackgroundColor3 = Color3.fromRGB(210, 55, 65)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 14
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = topBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeBtn

makeDraggable(topBar, hubFrame)
makeDraggable(toggleBtn, toggleBtn)

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -24, 0, 30)
tabBar.Position = UDim2.new(0, 12, 0, 44)
tabBar.BackgroundColor3 = Color3.fromRGB(27, 29, 34)
tabBar.Parent = hubFrame

local tabBarCorner = Instance.new("UICorner")
tabBarCorner.CornerRadius = UDim.new(0, 8)
tabBar.Parent = tabBar

local tabVisualBtn = Instance.new("TextButton")
tabVisualBtn.Size = UDim2.new(0.5, -4, 1, -4)
tabVisualBtn.Position = UDim2.new(0, 2, 0, 2)
tabVisualBtn.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
tabVisualBtn.Text = "Robux Visual"
tabVisualBtn.TextColor3 = Color3.fromRGB(20, 22, 26)
tabVisualBtn.TextSize = 13
tabVisualBtn.Font = Enum.Font.GothamBold
tabVisualBtn.Parent = tabBar

local tabVisualCorner = Instance.new("UICorner")
tabVisualCorner.CornerRadius = UDim.new(0, 6)
tabVisualCorner.Parent = tabVisualBtn

local tabPlayerBtn = Instance.new("TextButton")
tabPlayerBtn.Size = UDim2.new(0.5, -4, 1, -4)
tabPlayerBtn.Position = UDim2.new(0.5, 2, 0, 2)
tabPlayerBtn.BackgroundColor3 = Color3.fromRGB(38, 41, 48)
tabPlayerBtn.Text = "Player Mods"
tabPlayerBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
tabPlayerBtn.TextSize = 13
tabPlayerBtn.Font = Enum.Font.GothamBold
tabPlayerBtn.Parent = tabBar

local tabPlayerCorner = Instance.new("UICorner")
tabPlayerCorner.CornerRadius = UDim.new(0, 6)
tabPlayerCorner.Parent = tabPlayerBtn

local visualPage = Instance.new("Frame")
visualPage.Size = UDim2.new(1, -24, 1, -86)
visualPage.Position = UDim2.new(0, 12, 0, 80)
visualPage.BackgroundTransparency = 1
visualPage.Visible = true
visualPage.Parent = hubFrame

local balanceCard = Instance.new("Frame")
balanceCard.Size = UDim2.new(1, 0, 0, 52)
balanceCard.Position = UDim2.new(0, 0, 0, 4)
balanceCard.BackgroundColor3 = Color3.fromRGB(30, 33, 39)
balanceCard.Parent = visualPage

local cardCorner = Instance.new("UICorner")
cardCorner.CornerRadius = UDim.new(0, 10)
cardCorner.Parent = balanceCard

local icon = Instance.new("ImageLabel")
icon.Size = UDim2.new(0, 30, 0, 30)
icon.Position = UDim2.new(0, 12, 0.5, -15)
icon.BackgroundTransparency = 1
icon.Image = CONFIG.RobuxIconId
icon.ImageColor3 = Color3.fromRGB(255, 215, 0)
icon.Parent = balanceCard

local balanceLabel = Instance.new("TextLabel")
balanceLabel.Size = UDim2.new(1, -54, 1, 0)
balanceLabel.Position = UDim2.new(0, 50, 0, 0)
balanceLabel.BackgroundTransparency = 1
balanceLabel.Text = formatNumber(currentBalance)
balanceLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
balanceLabel.TextSize = 22
balanceLabel.Font = Enum.Font.GothamBold
balanceLabel.TextXAlignment = Enum.TextXAlignment.Left
balanceLabel.Parent = balanceCard

local amountBox = Instance.new("TextBox")
amountBox.Size = UDim2.new(0.62, -6, 0, 38)
amountBox.Position = UDim2.new(0, 0, 0, 68)
amountBox.BackgroundColor3 = Color3.fromRGB(42, 46, 54)
amountBox.Text = "5000"
amountBox.PlaceholderText = "Enter amount..."
amountBox.TextColor3 = Color3.fromRGB(255, 255, 255)
amountBox.TextSize = 15
amountBox.Font = Enum.Font.GothamSemibold
amountBox.ClearTextOnFocus = false
amountBox.Parent = visualPage

local boxCorner = Instance.new("UICorner")
boxCorner.CornerRadius = UDim.new(0, 8)
boxCorner.Parent = amountBox

local addBtn = Instance.new("TextButton")
addBtn.Size = UDim2.new(0.38, -6, 0, 38)
addBtn.Position = UDim2.new(0.62, 6, 0, 68)
addBtn.BackgroundColor3 = Color3.fromRGB(0, 176, 111)
addBtn.Text = "+ Add"
addBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
addBtn.TextSize = 15
addBtn.Font = Enum.Font.GothamBold
addBtn.Parent = visualPage

local addCorner = Instance.new("UICorner")
addCorner.CornerRadius = UDim.new(0, 8)
addCorner.Parent = addBtn

local resetBtn = Instance.new("TextButton")
resetBtn.Size = UDim2.new(1, 0, 0, 32)
resetBtn.Position = UDim2.new(0, 0, 0, 114)
resetBtn.BackgroundColor3 = Color3.fromRGB(52, 56, 65)
resetBtn.Text = "Reset Balance"
resetBtn.TextColor3 = Color3.fromRGB(235, 235, 235)
resetBtn.TextSize = 13
resetBtn.Font = Enum.Font.GothamBold
resetBtn.Parent = visualPage

local resetCorner = Instance.new("UICorner")
resetCorner.CornerRadius = UDim.new(0, 8)
resetCorner.Parent = resetBtn

local playerPage = Instance.new("Frame")
playerPage.Size = UDim2.new(1, -24, 1, -86)
playerPage.Position = UDim2.new(0, 12, 0, 80)
playerPage.BackgroundTransparency = 1
playerPage.Visible = false
playerPage.Parent = hubFrame

local speedBtn = Instance.new("TextButton")
speedBtn.Size = UDim2.new(1, 0, 0, 42)
speedBtn.Position = UDim2.new(0, 0, 0, 8)
speedBtn.BackgroundColor3 = Color3.fromRGB(42, 46, 54)
speedBtn.Text = "Sprint Boost: OFF"
speedBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
speedBtn.TextSize = 14
speedBtn.Font = Enum.Font.GothamBold
speedBtn.Parent = playerPage

local speedCorner = Instance.new("UICorner")
speedCorner.CornerRadius = UDim.new(0, 8)
speedCorner.Parent = speedBtn

local jumpBtn = Instance.new("TextButton")
jumpBtn.Size = UDim2.new(1, 0, 0, 42)
jumpBtn.Position = UDim2.new(0, 0, 0, 60)
jumpBtn.BackgroundColor3 = Color3.fromRGB(42, 46, 54)
jumpBtn.Text = "Super Jump (+15)"
jumpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
jumpBtn.TextSize = 14
jumpBtn.Font = Enum.Font.GothamBold
jumpBtn.Parent = playerPage

local jumpCorner = Instance.new("UICorner")
jumpCorner.CornerRadius = UDim.new(0, 8)
jumpCorner.Parent = jumpBtn

local sound = Instance.new("Sound")
sound.SoundId = CONFIG.SoundId
sound.Volume = 0.5
sound.Parent = screenGui

local function createFloatingText(amount)
	local floatLabel = Instance.new("TextLabel")
	floatLabel.Size = UDim2.new(0, 180, 0, 26)
	floatLabel.Position = UDim2.new(0.5, -90, 0, -28)
	floatLabel.BackgroundTransparency = 1
	floatLabel.Text = "+" .. formatNumber(amount)
	floatLabel.TextColor3 = Color3.fromRGB(85, 255, 127)
	floatLabel.TextSize = 19
	floatLabel.Font = Enum.Font.GothamBlack
	floatLabel.Parent = balanceCard

	local tween = TweenService:Create(floatLabel, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, -90, 0, -56),
		TextTransparency = 1
	})
	tween:Play()
	tween.Completed:Connect(function()
		floatLabel:Destroy()
	end)
end

local function addRobuxVisual(amount)
	if not amount or amount <= 0 then return end

	if activeConnection then
		activeConnection:Disconnect()
		activeConnection = nil
	end

	local startValue = displayedBalance
	local targetValue = currentBalance + amount
	currentBalance = targetValue

	pcall(function()
		sound:Play()
	end)
	createFloatingText(amount)

	local popTween = TweenService:Create(balanceCard, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.new(1, 6, 0, 56)
	})
	popTween:Play()
	popTween.Completed:Connect(function()
		TweenService:Create(balanceCard, TweenInfo.new(0.12), {Size = UDim2.new(1, 0, 0, 52)}):Play()
	end)

	local elapsed = 0
	activeConnection = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		local alpha = math.clamp(elapsed / CONFIG.AnimationDuration, 0, 1)
		local easedAlpha = 1 - math.pow(1 - alpha, 4)

		displayedBalance = startValue + (targetValue - startValue) * easedAlpha
		balanceLabel.Text = formatNumber(displayedBalance)
		balanceLabel.TextColor3 = Color3.fromRGB(85, 255, 127)

		if alpha >= 1 then
			displayedBalance = targetValue
			balanceLabel.Text = formatNumber(targetValue)
			balanceLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
			activeConnection:Disconnect()
			activeConnection = nil
		end
	end)
end

addBtn.MouseButton1Click:Connect(function()
	local inputNum = tonumber(amountBox.Text)
	if inputNum then
		addRobuxVisual(inputNum)
	end
end)

resetBtn.MouseButton1Click:Connect(function()
	if activeConnection then
		activeConnection:Disconnect()
		activeConnection = nil
	end
	currentBalance = CONFIG.StartBalance
	displayedBalance = CONFIG.StartBalance
	balanceLabel.Text = formatNumber(currentBalance)
	balanceLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
end)

speedBtn.MouseButton1Click:Connect(function()
	sprintEnabled = not sprintEnabled
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = sprintEnabled and CONFIG.SprintWalkSpeed or CONFIG.DefaultWalkSpeed
	end
	speedBtn.Text = sprintEnabled and "Sprint Boost: ON" or "Sprint Boost: OFF"
	speedBtn.BackgroundColor3 = sprintEnabled and Color3.fromRGB(0, 176, 111) or Color3.fromRGB(42, 46, 54)
end)

jumpBtn.MouseButton1Click:Connect(function()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.UseJumpPower = true
		hum.JumpPower = (hum.JumpPower or 50) + 15
	end
end)

tabVisualBtn.MouseButton1Click:Connect(function()
	visualPage.Visible = true
	playerPage.Visible = false
	tabVisualBtn.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
	tabVisualBtn.TextColor3 = Color3.fromRGB(20, 22, 26)
	tabPlayerBtn.BackgroundColor3 = Color3.fromRGB(38, 41, 48)
	tabPlayerBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
end)

tabPlayerBtn.MouseButton1Click:Connect(function()
	visualPage.Visible = false
	playerPage.Visible = true
	tabPlayerBtn.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
	tabPlayerBtn.TextColor3 = Color3.fromRGB(20, 22, 26)
	tabVisualBtn.BackgroundColor3 = Color3.fromRGB(38, 41, 48)
	tabVisualBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
end)

closeBtn.MouseButton1Click:Connect(function()
	hubFrame.Visible = false
end)

toggleBtn.MouseButton1Click:Connect(function()
	hubFrame.Visible = not hubFrame.Visible
end)
