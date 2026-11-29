local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local vendorStatusRemote = remotes:WaitForChild("VendorStatus")
local vendorActionRemote = remotes:WaitForChild("VendorAction")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CraftFairHUD"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local statusFrame = Instance.new("Frame")
statusFrame.Name = "StatusPanel"
statusFrame.Position = UDim2.fromOffset(16, 16)
statusFrame.Size = UDim2.fromOffset(430, 310)
statusFrame.BackgroundColor3 = Color3.fromRGB(18, 22, 36)
statusFrame.BackgroundTransparency = 0.18
statusFrame.Parent = screenGui

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 10)
statusCorner.Parent = statusFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.fromOffset(260, 28)
title.Position = UDim2.fromOffset(10, 8)
title.BackgroundTransparency = 1
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextColor3 = Color3.fromRGB(255, 228, 173)
title.TextSize = 20
title.Text = "Holiday Craft Fair Tycoon"
title.Parent = statusFrame

local openManagerButton = Instance.new("TextButton")
openManagerButton.Size = UDim2.fromOffset(140, 28)
openManagerButton.Position = UDim2.fromOffset(280, 8)
openManagerButton.BackgroundColor3 = Color3.fromRGB(72, 92, 176)
openManagerButton.TextColor3 = Color3.fromRGB(255, 255, 255)
openManagerButton.Font = Enum.Font.GothamBold
openManagerButton.TextSize = 13
openManagerButton.Text = "Open Manager [M]"
openManagerButton.Parent = statusFrame

local statusText = Instance.new("TextLabel")
statusText.Size = UDim2.fromOffset(410, 90)
statusText.Position = UDim2.fromOffset(10, 38)
statusText.BackgroundTransparency = 1
statusText.TextXAlignment = Enum.TextXAlignment.Left
statusText.TextYAlignment = Enum.TextYAlignment.Top
statusText.TextWrapped = true
statusText.Font = Enum.Font.Gotham
statusText.TextColor3 = Color3.fromRGB(228, 233, 246)
statusText.TextSize = 15
statusText.Text = "Claim a stall to start your holiday business."
statusText.Parent = statusFrame

local checklistTitle = Instance.new("TextLabel")
checklistTitle.Size = UDim2.fromOffset(410, 20)
checklistTitle.Position = UDim2.fromOffset(10, 128)
checklistTitle.BackgroundTransparency = 1
checklistTitle.TextXAlignment = Enum.TextXAlignment.Left
checklistTitle.Font = Enum.Font.GothamBold
checklistTitle.TextColor3 = Color3.fromRGB(202, 235, 255)
checklistTitle.TextSize = 14
checklistTitle.Text = "Starter Checklist"
checklistTitle.Parent = statusFrame

local checklistText = Instance.new("TextLabel")
checklistText.Size = UDim2.fromOffset(410, 95)
checklistText.Position = UDim2.fromOffset(10, 150)
checklistText.BackgroundTransparency = 1
checklistText.TextXAlignment = Enum.TextXAlignment.Left
checklistText.TextYAlignment = Enum.TextYAlignment.Top
checklistText.TextWrapped = true
checklistText.Font = Enum.Font.Gotham
checklistText.TextColor3 = Color3.fromRGB(223, 228, 242)
checklistText.TextSize = 14
checklistText.Text = "- [ ] Claim a booth"
checklistText.Parent = statusFrame

local messageText = Instance.new("TextLabel")
messageText.Size = UDim2.fromOffset(410, 50)
messageText.Position = UDim2.fromOffset(10, 252)
messageText.BackgroundTransparency = 1
messageText.TextXAlignment = Enum.TextXAlignment.Left
messageText.TextWrapped = true
messageText.Font = Enum.Font.GothamSemibold
messageText.TextColor3 = Color3.fromRGB(176, 245, 196)
messageText.TextSize = 14
messageText.Text = "Tip: follow the starter checklist for bonus coins."
messageText.Parent = statusFrame

local managerFrame = Instance.new("Frame")
managerFrame.Name = "ManagerPanel"
managerFrame.AnchorPoint = Vector2.new(1, 0)
managerFrame.Position = UDim2.new(1, -16, 0, 16)
managerFrame.Size = UDim2.fromOffset(330, 300)
managerFrame.BackgroundColor3 = Color3.fromRGB(28, 24, 40)
managerFrame.BackgroundTransparency = 0.12
managerFrame.Visible = false
managerFrame.Parent = screenGui

local managerCorner = Instance.new("UICorner")
managerCorner.CornerRadius = UDim.new(0, 10)
managerCorner.Parent = managerFrame

local managerTitle = Instance.new("TextLabel")
managerTitle.Size = UDim2.fromOffset(230, 24)
managerTitle.Position = UDim2.fromOffset(10, 8)
managerTitle.BackgroundTransparency = 1
managerTitle.TextXAlignment = Enum.TextXAlignment.Left
managerTitle.Font = Enum.Font.GothamBold
managerTitle.TextColor3 = Color3.fromRGB(246, 214, 255)
managerTitle.TextSize = 18
managerTitle.Text = "Stall Manager"
managerTitle.Parent = managerFrame

local closeManagerButton = Instance.new("TextButton")
closeManagerButton.Size = UDim2.fromOffset(80, 24)
closeManagerButton.Position = UDim2.fromOffset(240, 8)
closeManagerButton.BackgroundColor3 = Color3.fromRGB(121, 62, 76)
closeManagerButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeManagerButton.Font = Enum.Font.GothamBold
closeManagerButton.TextSize = 12
closeManagerButton.Text = "Close"
closeManagerButton.Parent = managerFrame

local function makeButton(text, x, y, width, color)
	local button = Instance.new("TextButton")
	button.Size = UDim2.fromOffset(width or 150, 32)
	button.Position = UDim2.fromOffset(x, y)
	button.BackgroundColor3 = color
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.Font = Enum.Font.GothamBold
	button.Text = text
	button.TextSize = 13
	button.Parent = managerFrame
	return button
end

local themeButton = makeButton("Switch Theme", 10, 40, 150, Color3.fromRGB(98, 108, 188))
local cycleButton = makeButton("Cycle Product", 170, 40, 150, Color3.fromRGB(87, 88, 184))
local restockButton = makeButton("Restock", 10, 80, 150, Color3.fromRGB(70, 145, 91))
local setPriceButton = makeButton("Set Price", 170, 80, 150, Color3.fromRGB(95, 145, 196))
local capButton = makeButton("Upgrade Stock", 10, 120, 150, Color3.fromRGB(173, 106, 62))
local marketingButton = makeButton("Upgrade Marketing", 170, 120, 150, Color3.fromRGB(187, 83, 112))
local qualityButton = makeButton("Upgrade Quality", 10, 160, 150, Color3.fromRGB(124, 109, 193))

local priceBox = Instance.new("TextBox")
priceBox.Size = UDim2.fromOffset(150, 32)
priceBox.Position = UDim2.fromOffset(170, 160)
priceBox.BackgroundColor3 = Color3.fromRGB(38, 38, 56)
priceBox.TextColor3 = Color3.fromRGB(255, 255, 255)
priceBox.PlaceholderText = "Enter price"
priceBox.ClearTextOnFocus = false
priceBox.Font = Enum.Font.Gotham
priceBox.TextSize = 14
priceBox.Parent = managerFrame

local managerInfo = Instance.new("TextLabel")
managerInfo.Size = UDim2.fromOffset(310, 96)
managerInfo.Position = UDim2.fromOffset(10, 198)
managerInfo.BackgroundTransparency = 1
managerInfo.TextXAlignment = Enum.TextXAlignment.Left
managerInfo.TextYAlignment = Enum.TextYAlignment.Top
managerInfo.TextWrapped = true
managerInfo.Font = Enum.Font.Gotham
managerInfo.TextSize = 13
managerInfo.TextColor3 = Color3.fromRGB(220, 220, 240)
managerInfo.Text = "Claim a booth to start setup."
managerInfo.Parent = managerFrame

local hasStall = false

local function setButtonsEnabled(enabled)
	local alpha = enabled and 0 or 0.45
	local function apply(button)
		button.Active = enabled
		button.AutoButtonColor = enabled
		button.BackgroundTransparency = alpha
	end
	apply(themeButton)
	apply(cycleButton)
	apply(restockButton)
	apply(setPriceButton)
	apply(capButton)
	apply(marketingButton)
	apply(qualityButton)
	priceBox.Active = enabled
	priceBox.BackgroundTransparency = enabled and 0 or 0.35
end

local function setManagerVisible(visible)
	managerFrame.Visible = visible
	openManagerButton.Text = visible and "Hide Manager [M]" or "Open Manager [M]"
end

local function invokeAction(action, payload)
	local ok, result = pcall(function()
		return vendorActionRemote:InvokeServer(action, payload)
	end)
	if ok and type(result) == "table" and result.message then
		messageText.Text = result.message
	else
		messageText.Text = "Action failed. Try again."
	end
end

local function renderChecklist(payload)
	local entries = payload.setupChecklist or {}
	local lines = {}
	for _, item in ipairs(entries) do
		local marker = item.done and "[x]" or "[ ]"
		table.insert(lines, marker .. " " .. item.label)
	end
	if #lines == 0 then
		table.insert(lines, "[ ] Claim a booth")
	end
	checklistText.Text = table.concat(lines, "\n")
end

local function updateHud(payload)
	local lines = {}
	table.insert(lines, "Coins: " .. tostring(payload.coins or 0))
	table.insert(lines, "Reputation: " .. tostring(math.floor(payload.reputation or 0)))
	table.insert(lines, "Season Event: " .. tostring(payload.seasonName or "N/A"))
	table.insert(lines, "Stall: " .. tostring(payload.stallName or "Unclaimed"))

	hasStall = payload.productName ~= nil
	if hasStall then
		table.insert(lines, "Theme: " .. tostring(payload.themeName or "All"))
		table.insert(lines, "Product: " .. payload.productName)
		table.insert(lines, "Price: " .. tostring(payload.price) .. " | Stock: " .. tostring(payload.stock) .. "/" .. tostring(payload.maxStock))
		priceBox.Text = tostring(payload.price or "")
		managerTitle.Text = "Stall Manager - " .. tostring(payload.stallName or "My Stall")
		managerInfo.Text = string.format(
			"Setup progress: %d/%d\nStock upgrade: %s | Marketing: %s | Quality: %s\nEach checklist step rewards +%d coins.",
			tonumber(payload.setupCompleted or 0),
			tonumber(payload.setupTotal or 0),
			tostring(payload.stockUpgradeCost or "-"),
			tostring(payload.marketingUpgradeCost or "-"),
			tostring(payload.qualityUpgradeCost or "-"),
			tonumber(payload.setupReward or 35)
		)
		setButtonsEnabled(true)
	else
		managerTitle.Text = "Stall Manager"
		managerInfo.Text = "Claim a booth first. Manager actions unlock after claiming."
		setButtonsEnabled(false)
	end

	statusText.Text = table.concat(lines, "\n")
	renderChecklist(payload)

	if payload.message and payload.message ~= "" then
		messageText.Text = payload.message
	end
	if payload.openManager then
		setManagerVisible(true)
	end
end

openManagerButton.MouseButton1Click:Connect(function()
	if not hasStall then
		messageText.Text = "Claim a booth first, then open manager."
		return
	end
	setManagerVisible(not managerFrame.Visible)
end)

closeManagerButton.MouseButton1Click:Connect(function()
	setManagerVisible(false)
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.M then
		if hasStall then
			setManagerVisible(not managerFrame.Visible)
		else
			messageText.Text = "Claim a booth first, then open manager."
		end
	end
end)

themeButton.MouseButton1Click:Connect(function()
	invokeAction("cycleTheme")
end)
cycleButton.MouseButton1Click:Connect(function()
	invokeAction("cycleProduct")
end)
restockButton.MouseButton1Click:Connect(function()
	invokeAction("restock")
end)
setPriceButton.MouseButton1Click:Connect(function()
	invokeAction("setPrice", { price = priceBox.Text })
end)
capButton.MouseButton1Click:Connect(function()
	invokeAction("upgradeCapacity")
end)
marketingButton.MouseButton1Click:Connect(function()
	invokeAction("upgradeMarketing")
end)
qualityButton.MouseButton1Click:Connect(function()
	invokeAction("upgradeQuality")
end)

setManagerVisible(false)
setButtonsEnabled(false)
vendorStatusRemote.OnClientEvent:Connect(updateHud)
