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
statusFrame.Size = UDim2.fromOffset(400, 230)
statusFrame.BackgroundColor3 = Color3.fromRGB(18, 22, 36)
statusFrame.BackgroundTransparency = 0.18
statusFrame.Parent = screenGui

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 10)
statusCorner.Parent = statusFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.fromOffset(382, 28)
title.Position = UDim2.fromOffset(9, 8)
title.BackgroundTransparency = 1
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextColor3 = Color3.fromRGB(255, 228, 173)
title.TextSize = 20
title.Text = "Holiday Craft Fair Tycoon"
title.Parent = statusFrame

local statusText = Instance.new("TextLabel")
statusText.Size = UDim2.fromOffset(382, 132)
statusText.Position = UDim2.fromOffset(9, 38)
statusText.BackgroundTransparency = 1
statusText.TextXAlignment = Enum.TextXAlignment.Left
statusText.TextYAlignment = Enum.TextYAlignment.Top
statusText.TextWrapped = true
statusText.Font = Enum.Font.Gotham
statusText.TextColor3 = Color3.fromRGB(228, 233, 246)
statusText.TextSize = 15
statusText.Text = "Claim a stall to start your holiday business."
statusText.Parent = statusFrame

local messageText = Instance.new("TextLabel")
messageText.Size = UDim2.fromOffset(382, 50)
messageText.Position = UDim2.fromOffset(9, 172)
messageText.BackgroundTransparency = 1
messageText.TextXAlignment = Enum.TextXAlignment.Left
messageText.TextWrapped = true
messageText.Font = Enum.Font.GothamSemibold
messageText.TextColor3 = Color3.fromRGB(176, 245, 196)
messageText.TextSize = 14
messageText.Text = "Tip: Use Manage Stall when you claim a booth."
messageText.Parent = statusFrame

local managerFrame = Instance.new("Frame")
managerFrame.Name = "ManagerPanel"
managerFrame.Position = UDim2.new(1, 14, 0, 0)
managerFrame.Size = UDim2.fromOffset(320, 230)
managerFrame.BackgroundColor3 = Color3.fromRGB(28, 24, 40)
managerFrame.BackgroundTransparency = 0.12
managerFrame.Visible = false
managerFrame.Parent = statusFrame

local managerCorner = Instance.new("UICorner")
managerCorner.CornerRadius = UDim.new(0, 10)
managerCorner.Parent = managerFrame

local managerTitle = Instance.new("TextLabel")
managerTitle.Size = UDim2.fromOffset(300, 24)
managerTitle.Position = UDim2.fromOffset(10, 8)
managerTitle.BackgroundTransparency = 1
managerTitle.TextXAlignment = Enum.TextXAlignment.Left
managerTitle.Font = Enum.Font.GothamBold
managerTitle.TextColor3 = Color3.fromRGB(246, 214, 255)
managerTitle.TextSize = 18
managerTitle.Text = "Stall Manager"
managerTitle.Parent = managerFrame

local function makeButton(text, x, y, color)
	local button = Instance.new("TextButton")
	button.Size = UDim2.fromOffset(140, 32)
	button.Position = UDim2.fromOffset(x, y)
	button.BackgroundColor3 = color
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 14
	button.Text = text
	button.Parent = managerFrame
	return button
end

local cycleButton = makeButton("Cycle Product", 10, 40, Color3.fromRGB(87, 88, 184))
local restockButton = makeButton("Restock", 170, 40, Color3.fromRGB(70, 145, 91))
local capButton = makeButton("Upgrade Stock", 10, 80, Color3.fromRGB(173, 106, 62))
local marketingButton = makeButton("Upgrade Marketing", 170, 80, Color3.fromRGB(187, 83, 112))
local qualityButton = makeButton("Upgrade Quality", 10, 120, Color3.fromRGB(124, 109, 193))

local priceBox = Instance.new("TextBox")
priceBox.Size = UDim2.fromOffset(90, 32)
priceBox.Position = UDim2.fromOffset(170, 120)
priceBox.BackgroundColor3 = Color3.fromRGB(38, 38, 56)
priceBox.TextColor3 = Color3.fromRGB(255, 255, 255)
priceBox.PlaceholderText = "Price"
priceBox.ClearTextOnFocus = false
priceBox.Font = Enum.Font.Gotham
priceBox.TextSize = 15
priceBox.Parent = managerFrame

local setPriceButton = Instance.new("TextButton")
setPriceButton.Size = UDim2.fromOffset(45, 32)
setPriceButton.Position = UDim2.fromOffset(265, 120)
setPriceButton.BackgroundColor3 = Color3.fromRGB(95, 145, 196)
setPriceButton.TextColor3 = Color3.fromRGB(255, 255, 255)
setPriceButton.Font = Enum.Font.GothamBold
setPriceButton.TextSize = 14
setPriceButton.Text = "Set"
setPriceButton.Parent = managerFrame

local managerInfo = Instance.new("TextLabel")
managerInfo.Size = UDim2.fromOffset(300, 68)
managerInfo.Position = UDim2.fromOffset(10, 158)
managerInfo.BackgroundTransparency = 1
managerInfo.TextXAlignment = Enum.TextXAlignment.Left
managerInfo.TextYAlignment = Enum.TextYAlignment.Top
managerInfo.TextWrapped = true
managerInfo.Font = Enum.Font.Gotham
managerInfo.TextSize = 13
managerInfo.TextColor3 = Color3.fromRGB(220, 220, 240)
managerInfo.Text = "Use upgrades to increase demand and revenue."
managerInfo.Parent = managerFrame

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

local function updateHud(payload)
	local lines = {}
	table.insert(lines, "Coins: " .. tostring(payload.coins or 0))
	table.insert(lines, "Reputation: " .. tostring(payload.reputation or 0))
	table.insert(lines, "Lifetime Earnings: " .. tostring(payload.totalEarnings or 0))
	table.insert(lines, "Festival Event: " .. tostring(payload.seasonName or "N/A"))
	table.insert(lines, "")
	table.insert(lines, "My Stall: " .. tostring(payload.stallName or "Unclaimed"))

	if payload.productName then
		table.insert(lines, "Product: " .. payload.productName)
		table.insert(lines, "Price: " .. tostring(payload.price) .. " coins (base " .. tostring(payload.basePrice) .. ")")
		table.insert(lines, "Stock: " .. tostring(payload.stock) .. "/" .. tostring(payload.maxStock))
		table.insert(lines, string.format("Upgrades - Stock %s | Mkt %s | Quality %s", tostring(payload.capacityLevel), tostring(payload.marketingLevel), tostring(payload.qualityLevel)))
		table.insert(lines, "Sales: " .. tostring(payload.salesCount))
		managerFrame.Visible = true
		priceBox.Text = tostring(payload.price or "")
		managerInfo.Text = string.format(
			"Stock upgrade: %s\nMarketing upgrade: %s\nQuality upgrade: %s",
			tostring(payload.stockUpgradeCost or "-"),
			tostring(payload.marketingUpgradeCost or "-"),
			tostring(payload.qualityUpgradeCost or "-")
		)
	else
		table.insert(lines, "Claim a stall, then use Manage Stall to open controls.")
		managerFrame.Visible = false
	end

	statusText.Text = table.concat(lines, "\n")

	if payload.message and payload.message ~= "" then
		messageText.Text = payload.message
	end

	if payload.openManager then
		managerFrame.Visible = true
	end
end

cycleButton.MouseButton1Click:Connect(function()
	invokeAction("cycleProduct")
end)

restockButton.MouseButton1Click:Connect(function()
	invokeAction("restock")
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

setPriceButton.MouseButton1Click:Connect(function()
	invokeAction("setPrice", { price = priceBox.Text })
end)

vendorStatusRemote.OnClientEvent:Connect(updateHud)
