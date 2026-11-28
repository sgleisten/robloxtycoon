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
statusFrame.Size = UDim2.fromOffset(430, 255)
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
title.Text = "Holiday Craft Fair Tycoon"
title.Parent = statusFrame

local statusText = Instance.new("TextLabel")
statusText.BackgroundTransparency = 1
statusText.Size = UDim2.fromOffset(410, 140)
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
messageText.Position = UDim2.fromOffset(10, 186)
messageText.TextXAlignment = Enum.TextXAlignment.Left
messageText.TextWrapped = true
messageText.Font = Enum.Font.GothamSemibold
messageText.TextColor3 = Color3.fromRGB(176, 245, 196)
messageText.TextSize = 14
messageText.Text = "Tip: Stall signs are minimal; details are here in the manager panel."
messageText.Parent = statusFrame

local managerFrame = Instance.new("Frame")
managerFrame.Size = UDim2.fromOffset(370, 255)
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
managerTitle.Size = UDim2.fromOffset(350, 22)
managerTitle.Position = UDim2.fromOffset(10, 8)
managerTitle.TextXAlignment = Enum.TextXAlignment.Left
managerTitle.Font = Enum.Font.GothamBold
managerTitle.TextColor3 = Color3.fromRGB(246, 214, 255)
managerTitle.TextSize = 18
managerTitle.Text = "Stall Manager"
managerTitle.Parent = managerFrame

local function makeButton(text, x, y, color, width)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(width or 175, 30)
	b.Position = UDim2.fromOffset(x, y)
	b.BackgroundColor3 = color
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.Text = text
	b.Parent = managerFrame
	return b
end

local themeButton = makeButton("Switch Booth Theme", 10, 36, Color3.fromRGB(103, 108, 197))
local cycleButton = makeButton("Cycle Product", 185, 36, Color3.fromRGB(87, 88, 184))

local restockButton = makeButton("Restock", 10, 70, Color3.fromRGB(70, 145, 91))
local capButton = makeButton("Upgrade Stock", 185, 70, Color3.fromRGB(173, 106, 62))

local marketingButton = makeButton("Upgrade Marketing", 10, 104, Color3.fromRGB(187, 83, 112))
local qualityButton = makeButton("Upgrade Quality", 185, 104, Color3.fromRGB(124, 109, 193))

local unlockTierButton = makeButton("Unlock Next Booth Tier", 10, 138, Color3.fromRGB(58, 140, 193), 350)
local prestigeButton = makeButton("Prestige Reset", 10, 172, Color3.fromRGB(170, 70, 190), 350)

local priceBox = Instance.new("TextBox")
priceBox.Size = UDim2.fromOffset(110, 30)
priceBox.Position = UDim2.fromOffset(10, 208)
priceBox.BackgroundColor3 = Color3.fromRGB(38, 38, 56)
priceBox.TextColor3 = Color3.fromRGB(255, 255, 255)
priceBox.PlaceholderText = "Set Price"
priceBox.ClearTextOnFocus = false
priceBox.Font = Enum.Font.Gotham
priceBox.TextSize = 13
priceBox.Parent = managerFrame

local setPriceButton = makeButton("Apply Price", 128, 208, Color3.fromRGB(95, 145, 196), 232)

local managerInfo = Instance.new("TextLabel")
managerInfo.BackgroundTransparency = 1
managerInfo.Size = UDim2.fromOffset(410, 24)
managerInfo.Position = UDim2.fromOffset(0, 246)
managerInfo.TextXAlignment = Enum.TextXAlignment.Left
managerInfo.Font = Enum.Font.Gotham
managerInfo.TextSize = 12
managerInfo.TextColor3 = Color3.fromRGB(220, 220, 240)
managerInfo.Text = ""
managerInfo.Parent = statusFrame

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
	table.insert(lines, "Coins: " .. tostring(payload.coins or 0) .. "   Reputation: " .. tostring(math.floor(payload.reputation or 0)))
	table.insert(lines, "Prestige: " .. tostring(payload.prestigePoints or 0) .. "   Lifetime: " .. tostring(payload.totalEarnings or 0))
	table.insert(lines, "Festival: " .. tostring(payload.seasonName or "N/A"))
	table.insert(lines, "")
	table.insert(lines, "My Stall: " .. tostring(payload.stallName or "Unclaimed"))

	if payload.productName then
		table.insert(lines, "Theme: " .. tostring(payload.boothTheme or "All") .. "   Item: " .. payload.productName)
		table.insert(lines, "Price: " .. tostring(payload.price) .. " (base " .. tostring(payload.basePrice) .. ")")
		table.insert(lines, "Stock: " .. tostring(payload.stock) .. "/" .. tostring(payload.maxStock) .. "   Sales: " .. tostring(payload.salesCount))
		managerFrame.Visible = true
		priceBox.Text = tostring(payload.price or "")
	else
		table.insert(lines, "Claim a stall and open Manage Stall.")
		managerFrame.Visible = false
	end

	statusText.Text = table.concat(lines, "\n")

	local nextTierCost = payload.nextTierCost and tostring(payload.nextTierCost) or "MAX"
	managerInfo.Text = "Next booth tier cost: " .. nextTierCost .. " | Prestige requirement: " .. tostring(payload.prestigeMinEarnings or "?")

	if payload.message and payload.message ~= "" then
		messageText.Text = payload.message
	end

	if payload.openManager then
		managerFrame.Visible = true
	end
end

themeButton.MouseButton1Click:Connect(function() invokeAction("cycleBoothTheme") end)
cycleButton.MouseButton1Click:Connect(function() invokeAction("cycleProduct") end)
restockButton.MouseButton1Click:Connect(function() invokeAction("restock") end)
capButton.MouseButton1Click:Connect(function() invokeAction("upgradeCapacity") end)
marketingButton.MouseButton1Click:Connect(function() invokeAction("upgradeMarketing") end)
qualityButton.MouseButton1Click:Connect(function() invokeAction("upgradeQuality") end)
unlockTierButton.MouseButton1Click:Connect(function() invokeAction("unlockBoothTier") end)
prestigeButton.MouseButton1Click:Connect(function() invokeAction("prestige") end)
setPriceButton.MouseButton1Click:Connect(function() invokeAction("setPrice", { price = priceBox.Text }) end)

vendorStatusRemote.OnClientEvent:Connect(updateHud)
