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
statusFrame.Size = UDim2.fromOffset(430, 260)
statusFrame.Position = UDim2.fromOffset(16, 16)
statusFrame.BackgroundColor3 = Color3.fromRGB(18, 22, 36)
statusFrame.BackgroundTransparency = 0.15
statusFrame.Parent = screenGui
local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 10)
statusCorner.Parent = statusFrame

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Size = UDim2.fromOffset(410, 28)
title.Position = UDim2.fromOffset(10, 8)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextColor3 = Color3.fromRGB(255, 228, 173)
title.TextSize = 20
title.Text = "Holiday Craft Fair Tycoon - Phase 3"
title.Parent = statusFrame

local statusText = Instance.new("TextLabel")
statusText.BackgroundTransparency = 1
statusText.Size = UDim2.fromOffset(410, 150)
statusText.Position = UDim2.fromOffset(10, 38)
statusText.TextXAlignment = Enum.TextXAlignment.Left
statusText.TextYAlignment = Enum.TextYAlignment.Top
statusText.TextWrapped = true
statusText.Font = Enum.Font.Gotham
statusText.TextColor3 = Color3.fromRGB(228, 233, 246)
statusText.TextSize = 15
statusText.Text = "Claim a stall to begin."
statusText.Parent = statusFrame

local messageText = Instance.new("TextLabel")
messageText.BackgroundTransparency = 1
messageText.Size = UDim2.fromOffset(410, 58)
messageText.Position = UDim2.fromOffset(10, 192)
messageText.TextXAlignment = Enum.TextXAlignment.Left
messageText.TextWrapped = true
messageText.Font = Enum.Font.GothamSemibold
messageText.TextColor3 = Color3.fromRGB(176, 245, 196)
messageText.TextSize = 14
messageText.Text = "Tip: Use Manage Stall at your booth."
messageText.Parent = statusFrame

local managerFrame = Instance.new("Frame")
managerFrame.Size = UDim2.fromOffset(355, 260)
managerFrame.Position = UDim2.new(1, 14, 0, 0)
managerFrame.BackgroundColor3 = Color3.fromRGB(28, 24, 40)
managerFrame.BackgroundTransparency = 0.10
managerFrame.Visible = false
managerFrame.Parent = statusFrame
local managerCorner = Instance.new("UICorner")
managerCorner.CornerRadius = UDim.new(0, 10)
managerCorner.Parent = managerFrame

local managerTitle = Instance.new("TextLabel")
managerTitle.BackgroundTransparency = 1
managerTitle.Size = UDim2.fromOffset(335, 24)
managerTitle.Position = UDim2.fromOffset(10, 8)
managerTitle.TextXAlignment = Enum.TextXAlignment.Left
managerTitle.Font = Enum.Font.GothamBold
managerTitle.TextColor3 = Color3.fromRGB(246, 214, 255)
managerTitle.TextSize = 18
managerTitle.Text = "Stall Manager"
managerTitle.Parent = managerFrame

local function makeButton(text, x, y, color, width)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(width or 165, 32)
	b.Position = UDim2.fromOffset(x, y)
	b.BackgroundColor3 = color
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.Text = text
	b.Parent = managerFrame
	return b
end

local cycleButton = makeButton("Cycle Product", 10, 40, Color3.fromRGB(87, 88, 184))
local restockButton = makeButton("Restock", 180, 40, Color3.fromRGB(70, 145, 91))
local capButton = makeButton("Upgrade Stock", 10, 80, Color3.fromRGB(173, 106, 62))
local marketingButton = makeButton("Upgrade Marketing", 180, 80, Color3.fromRGB(187, 83, 112))
local qualityButton = makeButton("Upgrade Quality", 10, 120, Color3.fromRGB(124, 109, 193))
local unlockTierButton = makeButton("Unlock Next Booth Tier", 180, 120, Color3.fromRGB(58, 140, 193))
local prestigeButton = makeButton("Prestige Reset", 10, 160, Color3.fromRGB(170, 70, 190), 335)

local priceBox = Instance.new("TextBox")
priceBox.Size = UDim2.fromOffset(100, 32)
priceBox.Position = UDim2.fromOffset(10, 200)
priceBox.BackgroundColor3 = Color3.fromRGB(38, 38, 56)
priceBox.TextColor3 = Color3.fromRGB(255, 255, 255)
priceBox.PlaceholderText = "Set Price"
priceBox.ClearTextOnFocus = false
priceBox.Font = Enum.Font.Gotham
priceBox.TextSize = 14
priceBox.Parent = managerFrame

local setPriceButton = makeButton("Apply Price", 120, 200, Color3.fromRGB(95, 145, 196), 225)

local managerInfo = Instance.new("TextLabel")
managerInfo.BackgroundTransparency = 1
managerInfo.Size = UDim2.fromOffset(335, 24)
managerInfo.Position = UDim2.fromOffset(10, 235)
managerInfo.TextXAlignment = Enum.TextXAlignment.Left
managerInfo.Font = Enum.Font.Gotham
managerInfo.TextSize = 12
managerInfo.TextColor3 = Color3.fromRGB(220, 220, 240)
managerInfo.Text = "..."
managerInfo.Parent = managerFrame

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

local function updateHud(payload)
	local lines = {}
	table.insert(lines, "Coins: " .. tostring(payload.coins or 0))
	table.insert(lines, "Reputation: " .. tostring(math.floor(payload.reputation or 0)))
	table.insert(lines, "Prestige: " .. tostring(payload.prestigePoints or 0))
	table.insert(lines, "Lifetime Earnings: " .. tostring(payload.totalEarnings or 0))
	table.insert(lines, "Festival Event: " .. tostring(payload.seasonName or "N/A"))
	table.insert(lines, "Unlocked Booth Tier: " .. tostring(payload.unlockedBoothTier or 1))
	table.insert(lines, "")
	table.insert(lines, "My Stall: " .. tostring(payload.stallName or "Unclaimed"))

	if payload.productName then
		table.insert(lines, "Product: " .. payload.productName)
		table.insert(lines, "Price: " .. tostring(payload.price) .. " (base " .. tostring(payload.basePrice) .. ")")
		table.insert(lines, "Stock: " .. tostring(payload.stock) .. "/" .. tostring(payload.maxStock))
		table.insert(lines, "Sales: " .. tostring(payload.salesCount))
		managerFrame.Visible = true
		priceBox.Text = tostring(payload.price or "")
	else
		table.insert(lines, "Claim a stall and use Manage Stall.")
		managerFrame.Visible = false
	end

	statusText.Text = table.concat(lines, "\n")
	if payload.message and payload.message ~= "" then
		messageText.Text = payload.message
	end

	local nextTierCost = payload.nextTierCost and tostring(payload.nextTierCost) or "MAX"
	managerInfo.Text = "Next tier unlock cost: " .. nextTierCost ..
		" | Prestige at earnings: " .. tostring(payload.prestigeMinEarnings or "?")

	if payload.openManager then
		managerFrame.Visible = true
	end
end

cycleButton.MouseButton1Click:Connect(function() invokeAction("cycleProduct") end)
restockButton.MouseButton1Click:Connect(function() invokeAction("restock") end)
capButton.MouseButton1Click:Connect(function() invokeAction("upgradeCapacity") end)
marketingButton.MouseButton1Click:Connect(function() invokeAction("upgradeMarketing") end)
qualityButton.MouseButton1Click:Connect(function() invokeAction("upgradeQuality") end)
unlockTierButton.MouseButton1Click:Connect(function() invokeAction("unlockBoothTier") end)
prestigeButton.MouseButton1Click:Connect(function() invokeAction("prestige") end)
setPriceButton.MouseButton1Click:Connect(function() invokeAction("setPrice", { price = priceBox.Text }) end)

vendorStatusRemote.OnClientEvent:Connect(updateHud)
