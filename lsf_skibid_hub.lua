local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local parentGui = player:WaitForChild("PlayerGui")

local existing = parentGui:FindFirstChild("SKIBIDI_Hub")
if existing then
	existing:Destroy()
end

local CONFIG = {
	ToggleText = "SKIBIDI",
	HubTitle = "SKIBIDI",
	SubTitle = "FAKE ROBUX PANEL",
	StartBalance = 1000,
	DefaultAmount = 5000000,
	DefaultDelay = 3,
	AnimationDuration = 1.1,
	SoundId = "rbxassetid://131961136"
}

local currentBalance = CONFIG.StartBalance
local displayedBalance = CONFIG.StartBalance
local buyDelay = CONFIG.DefaultDelay
local activeConnection = nil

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
screenGui.Name = "SKIBIDI_Hub"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 999999
screenGui.Parent = parentGui

local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "ToggleButton"
toggleBtn.Size = UDim2.new(0, 76, 0, 32)
toggleBtn.Position = UDim2.new(0, 14, 0.5, -16)
toggleBtn.BackgroundColor3 = Color3.fromRGB(16, 22, 32)
toggleBtn.Text = CONFIG.ToggleText
toggleBtn.TextColor3 = Color3.fromRGB(56, 189, 248)
toggleBtn.TextSize = 13
toggleBtn.Font = Enum.Font.GothamBlack
toggleBtn.Parent = screenGui

Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 8)
local toggleStroke = Instance.new("UIStroke", toggleBtn)
toggleStroke.Color = Color3.fromRGB(37, 99, 235)
toggleStroke.Thickness = 1.5

local mainPanel = Instance.new("Frame")
mainPanel.Name = "MainPanel"
mainPanel.Size = UDim2.new(0, 310, 0, 252)
mainPanel.Position = UDim2.new(0.5, -155, 0.5, -126)
mainPanel.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
mainPanel.BackgroundTransparency = 0.04
mainPanel.Parent = screenGui

Instance.new("UICorner", mainPanel).CornerRadius = UDim.new(0, 12)
local panelStroke = Instance.new("UIStroke", mainPanel)
panelStroke.Color = Color3.fromRGB(37, 99, 235)
panelStroke.Thickness = 1.8

-- Header bar
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, -16, 0, 36)
header.Position = UDim2.new(0, 8, 0, 8)
header.BackgroundColor3 = Color3.fromRGB(18, 25, 38)
header.Parent = mainPanel

Instance.new("UICorner", header).CornerRadius = UDim.new(0, 8)
local headerStroke = Instance.new("UIStroke", header)
headerStroke.Color = Color3.fromRGB(30, 64, 124)
headerStroke.Thickness = 1

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -46, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "⚡ " .. CONFIG.HubTitle .. " • " .. CONFIG.SubTitle
titleLabel.TextColor3 = Color3.fromRGB(125, 211, 252)
titleLabel.TextSize = 12
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -31, 0.5, -13)
closeBtn.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(56, 189, 248)
closeBtn.TextSize = 13
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = header

Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
local closeStroke = Instance.new("UIStroke", closeBtn)
closeStroke.Color = Color3.fromRGB(37, 99, 235)
closeStroke.Thickness = 1.2

makeDraggable(header, mainPanel)
makeDraggable(toggleBtn, toggleBtn)

-- Section 1: Fake Robux Balance
local balanceSection = Instance.new("Frame")
balanceSection.Size = UDim2.new(1, -16, 0, 98)
balanceSection.Position = UDim2.new(0, 8, 0, 50)
balanceSection.BackgroundColor3 = Color3.fromRGB(15, 20, 31)
balanceSection.Parent = mainPanel

Instance.new("UICorner", balanceSection).CornerRadius = UDim.new(0, 8)
local balSecStroke = Instance.new("UIStroke", balanceSection)
balSecStroke.Color = Color3.fromRGB(29, 53, 94)
balSecStroke.Thickness = 1

local balSectionTitle = Instance.new("TextLabel")
balSectionTitle.Size = UDim2.new(1, -16, 0, 20)
balSectionTitle.Position = UDim2.new(0, 10, 0, 4)
balSectionTitle.BackgroundTransparency = 1
balSectionTitle.Text = "FAKE ROBUX BALANCE"
balSectionTitle.TextColor3 = Color3.fromRGB(148, 163, 184)
balSectionTitle.TextSize = 11
balSectionTitle.Font = Enum.Font.GothamBold
balSectionTitle.TextXAlignment = Enum.TextXAlignment.Left
balSectionTitle.Parent = balanceSection

local balanceDisplay = Instance.new("TextLabel")
balanceDisplay.Size = UDim2.new(1, -16, 0, 18)
balanceDisplay.Position = UDim2.new(0, 10, 0, 20)
balanceDisplay.BackgroundTransparency = 1
balanceDisplay.Text = "Current: " .. formatNumber(currentBalance)
balanceDisplay.TextColor3 = Color3.fromRGB(74, 222, 128)
balanceDisplay.TextSize = 11
balanceDisplay.Font = Enum.Font.GothamSemibold
balanceDisplay.TextXAlignment = Enum.TextXAlignment.Left
balanceDisplay.Parent = balanceSection

local amountBox = Instance.new("TextBox")
amountBox.Size = UDim2.new(1, -20, 0, 26)
amountBox.Position = UDim2.new(0, 10, 0, 39)
amountBox.BackgroundColor3 = Color3.fromRGB(9, 13, 21)
amountBox.Text = tostring(CONFIG.DefaultAmount)
amountBox.PlaceholderText = "Enter amount..."
amountBox.TextColor3 = Color3.fromRGB(226, 232, 240)
amountBox.TextSize = 13
amountBox.Font = Enum.Font.GothamBold
amountBox.ClearTextOnFocus = false
amountBox.Parent = balanceSection

Instance.new("UICorner", amountBox).CornerRadius = UDim.new(0, 6)
local boxStroke = Instance.new("UIStroke", amountBox)
boxStroke.Color = Color3.fromRGB(30, 58, 110)
boxStroke.Thickness = 1

local applyBtn = Instance.new("TextButton")
applyBtn.Size = UDim2.new(1, -20, 0, 24)
applyBtn.Position = UDim2.new(0, 10, 0, 69)
applyBtn.BackgroundColor3 = Color3.fromRGB(29, 78, 216)
applyBtn.Text = "▸ APPLY BALANCE"
applyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applyBtn.TextSize = 12
applyBtn.Font = Enum.Font.GothamBold
applyBtn.Parent = balanceSection

Instance.new("UICorner", applyBtn).CornerRadius = UDim.new(0, 6)

-- Section 2: Buy Delay (seconds)
local delaySection = Instance.new("Frame")
delaySection.Size = UDim2.new(1, -16, 0, 90)
delaySection.Position = UDim2.new(0, 8, 0, 154)
delaySection.BackgroundColor3 = Color3.fromRGB(15, 20, 31)
delaySection.Parent = mainPanel

Instance.new("UICorner", delaySection).CornerRadius = UDim.new(0, 8)
local delSecStroke = Instance.new("UIStroke", delaySection)
delSecStroke.Color = Color3.fromRGB(29, 53, 94)
delSecStroke.Thickness = 1

local delayTitle = Instance.new("TextLabel")
delayTitle.Size = UDim2.new(1, -16, 0, 20)
delayTitle.Position = UDim2.new(0, 10, 0, 4)
delayTitle.BackgroundTransparency = 1
delayTitle.Text = "⏱ BUY DELAY (seconds)"
delayTitle.TextColor3 = Color3.fromRGB(148, 163, 184)
delayTitle.TextSize = 11
delayTitle.Font = Enum.Font.GothamBold
delayTitle.TextXAlignment = Enum.TextXAlignment.Left
delayTitle.Parent = delaySection

local minusBtn = Instance.new("TextButton")
minusBtn.Size = UDim2.new(0, 34, 0, 26)
minusBtn.Position = UDim2.new(0, 10, 0, 26)
minusBtn.BackgroundColor3 = Color3.fromRGB(24, 33, 52)
minusBtn.Text = "-"
minusBtn.TextColor3 = Color3.fromRGB(248, 113, 113)
minusBtn.TextSize = 16
minusBtn.Font = Enum.Font.GothamBlack
minusBtn.Parent = delaySection
Instance.new("UICorner", minusBtn).CornerRadius = UDim.new(0, 6)

local delayValueLabel = Instance.new("TextLabel")
delayValueLabel.Size = UDim2.new(1, -108, 0, 26)
delayValueLabel.Position = UDim2.new(0, 54, 0, 26)
delayValueLabel.BackgroundTransparency = 1
delayValueLabel.Text = tostring(buyDelay) .. "s"
delayValueLabel.TextColor3 = Color3.fromRGB(244, 114, 182)
delayValueLabel.TextSize = 16
delayValueLabel.Font = Enum.Font.GothamBlack
delayValueLabel.Parent = delaySection

local plusBtn = Instance.new("TextButton")
plusBtn.Size = UDim2.new(0, 34, 0, 26)
plusBtn.Position = UDim2.new(1, -44, 0, 26)
plusBtn.BackgroundColor3 = Color3.fromRGB(24, 33, 52)
plusBtn.Text = "+"
plusBtn.TextColor3 = Color3.fromRGB(74, 222, 128)
plusBtn.TextSize = 16
plusBtn.Font = Enum.Font.GothamBlack
plusBtn.Parent = delaySection
Instance.new("UICorner", plusBtn).CornerRadius = UDim.new(0, 6)

-- Quick delay presets: 1s, 3s, 5s, 10s
local presets = {1, 3, 5, 10}
local presetButtons = {}

for i, sec in ipairs(presets) do
	local pBtn = Instance.new("TextButton")
	pBtn.Size = UDim2.new(0.25, -9, 0, 22)
	pBtn.Position = UDim2.new((i - 1) * 0.25, 10 + (i - 1) * 2, 0, 58)
	pBtn.BackgroundColor3 = (sec == buyDelay) and Color3.fromRGB(37, 99, 235) or Color3.fromRGB(20, 27, 42)
	pBtn.Text = tostring(sec) .. "s"
	pBtn.TextColor3 = Color3.fromRGB(226, 232, 240)
	pBtn.TextSize = 11
	pBtn.Font = Enum.Font.GothamBold
	pBtn.Parent = delaySection
	Instance.new("UICorner", pBtn).CornerRadius = UDim.new(0, 5)
	presetButtons[sec] = pBtn
end

local sound = Instance.new("Sound")
sound.SoundId = CONFIG.SoundId
sound.Volume = 0.5
sound.Parent = screenGui

local function refreshDelayUI()
	delayValueLabel.Text = tostring(buyDelay) .. "s"
	for sec, btn in pairs(presetButtons) do
		btn.BackgroundColor3 = (sec == buyDelay) and Color3.fromRGB(37, 99, 235) or Color3.fromRGB(20, 27, 42)
	end
end

local function setDelay(val)
	buyDelay = math.clamp(val, 0, 60)
	refreshDelayUI()
end

local function applyBalanceVisual(targetVal)
	if activeConnection then
		activeConnection:Disconnect()
		activeConnection = nil
	end

	local startVal = displayedBalance
	currentBalance = targetVal

	pcall(function()
		sound:Play()
	end)

	local elapsed = 0
	activeConnection = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		local alpha = math.clamp(elapsed / CONFIG.AnimationDuration, 0, 1)
		local eased = 1 - math.pow(1 - alpha, 4)

		displayedBalance = startVal + (targetVal - startVal) * eased
		balanceDisplay.Text = "Current: " .. formatNumber(displayedBalance)

		if alpha >= 1 then
			displayedBalance = targetVal
			balanceDisplay.Text = "Current: " .. formatNumber(targetVal)
			activeConnection:Disconnect()
			activeConnection = nil
		end
	end)
end

applyBtn.MouseButton1Click:Connect(function()
	local num = tonumber(amountBox.Text)
	if not num then return end
	if buyDelay > 0 then
		applyBtn.Text = "⏳ WAITING " .. tostring(buyDelay) .. "s..."
		task.delay(buyDelay, function()
			applyBalanceVisual(num)
			applyBtn.Text = "▸ APPLY BALANCE"
		end)
	else
		applyBalanceVisual(num)
	end
end)

minusBtn.MouseButton1Click:Connect(function()
	setDelay(buyDelay - 1)
end)

plusBtn.MouseButton1Click:Connect(function()
	setDelay(buyDelay + 1)
end)

for sec, btn in pairs(presetButtons) do
	btn.MouseButton1Click:Connect(function()
		setDelay(sec)
	end)
end

closeBtn.MouseButton1Click:Connect(function()
	mainPanel.Visible = false
end)

toggleBtn.MouseButton1Click:Connect(function()
	mainPanel.Visible = not mainPanel.Visible
end)
