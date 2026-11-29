local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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
title.Size = UDim2.fromOffset(410, 28)
title.Position = UDim2.fromOffset(10, 8)
title.BackgroundTransparency = 1
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextColor3 = Color3.fromRGB(255, 228, 173)
title.TextSize = 20
title.Text = "Holiday Craft Fair Tycoon"
title.Parent = statusFrame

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
managerFrame.Position = UDim2.new(1, 14, 0, 0)
managerFrame.Size = UDim2.fromOffset(340, 310)
managerFrame.BackgroundColor3 = Color3.fromRGB(28, 24, 40)
managerFrame.BackgroundTransparency = 0.12
managerFrame.Visible = false
managerFrame.Parent = statusFrame

local managerCorner = Instance.new("UICorner")
managerCorner.CornerRadius = UDim.new(0, 10)
managerCorner.Parent = managerFrame

local managerTitle = Instance.new("TextLabel")
managerTitle.Size = UDim2.fromOffset(320, 24)
managerTitle.Position = UDim2.fromOffset(10, 8)
managerTitle.BackgroundTransparency = 1
managerTitle.TextXAlignment = Enum.TextXAlignment.Left
managerTitle.Font = Enum.Font.GothamBold
managerTitle.TextColor3 = Color3.fromRGB(246, 214, 255)
managerTitle.TextSize = 18
managerTitle.Text = "Stall Manager"
managerTitle.Parent = managerFrame

local function makeButton(text, x, y, width, color)
	local button = Instance.new("TextButton")
	button.Size = UDim2.fromOffset(width or 155, 32)
	button.Position = UDim2.fromOffset(x, y)
	button.BackgroundColor3 = color
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.Font = Enum.Font.GothamBold
	button.Text = text
	button.TextSize = 13
	button.Parent = managerFrame
	return button
end

local themeButton = makeButton("Switch Theme", 10, 40, 155, Color3.fromRGB(98, 108, 188))
local cycleButton = makeButton("Cycle Product", 175, 40, 155, Color3.fromRGB(87, 88, 184))
local restockButton = makeButton("Restock", 10, 80, 155, Color3.fromRGB(70, 145, 91))
local setPriceButton = makeButton("Set Price", 175, 80, 155, Color3.fromRGB(95, 145, 196))
local capButton = makeButton("Upgrade Stock", 10, 120, 155, Color3.fromRGB(173, 106, 62))
local marketingButton = makeButton("Upgrade Marketing", 175, 120, 155, Color3.fromRGB(187, 83, 112))
local qualityButton = makeButton("Upgrade Quality", 10, 160, 155, Color3.fromRGB(124, 109, 193))

local priceBox = Instance.new("TextBox")
priceBox.Size = UDim2.fromOffset(155, 32)
priceBox.Position = UDim2.fromOffset(175, 160)
priceBox.BackgroundColor3 = Color3.fromRGB(38, 38, 56)
priceBox.TextColor3 = Color3.fromRGB(255, 255, 255)
priceBox.PlaceholderText = "Enter price"
priceBox.ClearTextOnFocus = false
priceBox.Font = Enum.Font.Gotham
priceBox.TextSize = 14
priceBox.Parent = managerFrame

local managerInfo = Instance.new("TextLabel")
managerInfo.Size = UDim2.fromOffset(320, 96)
managerInfo.Position = UDim2.fromOffset(10, 202)
managerInfo.BackgroundTransparency = 1
managerInfo.TextXAlignment = Enum.TextXAlignment.Left
managerInfo.TextYAlignment = Enum.TextYAlignment.Top
managerInfo.TextWrapped = true
managerInfo.Font = Enum.Font.Gotham
managerInfo.TextSize = 13
managerInfo.TextColor3 = Color3.fromRGB(220, 220, 240)
managerInfo.Text = "Claim a booth to start setup."
managerInfo.Parent = managerFrame

local function setButtonsEnabled(enabled)
	local alpha = enabled and 0 or 0.45
	local function apply(btn)
		btn.AutoButtonColor = enabled
		btn.Active = enabled
		btn.BackgroundTransparency = alpha
	end
	apply(themeButton)
	apply(cycleButton)
	apply(restockButton)
	apply(setPriceButton)
	apply(capButton)
	apply(marketingButton)
	apply(qualityButton)

	priceBox.Active = enabled
	priceBox.ClearTextOnFocus = false
	priceBox.BackgroundTransparency = enabled and 0 or 0.35
end

local function invokeAction(action, payload)
	local ok, result = pcall(function()
		return vendorActionRemote:InvokeServer(action, payload)
	end)
	if ok and type(result) == "table" then
		if result.message then
			messageText.Text = result.message
		end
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

	local hasStall = payload.productName ~= nil
	if hasStall then
		table.insert(lines, "Theme: " .. tostring(payload.themeName or "All"))
		table.insert(lines, "Product: " .. payload.productName)
		table.insert(lines, "Price: " .. tostring(payload.price) .. " | Stock: " .. tostring(payload.stock) .. "/" .. tostring(payload.maxStock))
		managerFrame.Visible = true
		priceBox.Text = tostring(payload.price or "")
		setButtonsEnabled(true)
		managerInfo.Text = string.format(
			"Setup progress: %d/%d\nStock upgrade: %s | Marketing: %s | Quality: %s\nEach checklist step rewards +%d coins.",
			tonumber(payload.setupCompleted or 0),
			tonumber(payload.setupTotal or 0),
			tostring(payload.stockUpgradeCost or "-"),
			tostring(payload.marketingUpgradeCost or "-"),
			tostring(payload.qualityUpgradeCost or "-"),
			tonumber(payload.setupReward or 35)
		)
	else
		managerFrame.Visible = true
		setButtonsEnabled(false)
		managerInfo.Text = "Claim a booth first. Then buttons unlock automatically."
	end

	statusText.Text = table.concat(lines, "\n")
	renderChecklist(payload)

	if payload.message and payload.message ~= "" then
		messageText.Text = payload.message
	end
	if payload.openManager then
		managerFrame.Visible = true
	end
end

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

vendorStatusRemote.OnClientEvent:Connect(updateHud)
