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

local latestPayload = {}
local hasStall = false
local managerVisible = false
local selectedTab = "Supplier"
local selectedLotId = nil
local selectedRegionId = nil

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
title.Size = UDim2.fromOffset(250, 28)
title.Position = UDim2.fromOffset(10, 8)
title.BackgroundTransparency = 1
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextColor3 = Color3.fromRGB(255, 228, 173)
title.TextSize = 20
title.Text = "Holiday Craft Fair Tycoon"
title.Parent = statusFrame

local openManagerButton = Instance.new("TextButton")
openManagerButton.Size = UDim2.fromOffset(155, 28)
openManagerButton.Position = UDim2.fromOffset(265, 8)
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
messageText.Text = "Tip: use the setup flow to launch your craft business."
messageText.Parent = statusFrame

local managerFrame = Instance.new("Frame")
managerFrame.AnchorPoint = Vector2.new(1, 0)
managerFrame.Position = UDim2.new(1, -16, 0, 16)
managerFrame.Size = UDim2.fromOffset(520, 340)
managerFrame.BackgroundColor3 = Color3.fromRGB(31, 23, 16)
managerFrame.BackgroundTransparency = 0.08
managerFrame.Visible = false
managerFrame.Parent = screenGui

local managerCorner = Instance.new("UICorner")
managerCorner.CornerRadius = UDim.new(0, 10)
managerCorner.Parent = managerFrame

local managerTitle = Instance.new("TextLabel")
managerTitle.Size = UDim2.fromOffset(360, 30)
managerTitle.Position = UDim2.fromOffset(10, 8)
managerTitle.BackgroundTransparency = 1
managerTitle.TextXAlignment = Enum.TextXAlignment.Left
managerTitle.Font = Enum.Font.GothamBold
managerTitle.TextColor3 = Color3.fromRGB(255, 227, 181)
managerTitle.TextSize = 22
managerTitle.Text = "Lot Manager"
managerTitle.Parent = managerFrame

local closeManagerButton = Instance.new("TextButton")
closeManagerButton.Size = UDim2.fromOffset(80, 30)
closeManagerButton.Position = UDim2.fromOffset(430, 8)
closeManagerButton.BackgroundColor3 = Color3.fromRGB(121, 62, 76)
closeManagerButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeManagerButton.Font = Enum.Font.GothamBold
closeManagerButton.TextSize = 12
closeManagerButton.Text = "Close"
closeManagerButton.Parent = managerFrame

local navFrame = Instance.new("Frame")
navFrame.Size = UDim2.fromOffset(150, 286)
navFrame.Position = UDim2.fromOffset(10, 44)
navFrame.BackgroundColor3 = Color3.fromRGB(21, 66, 42)
navFrame.BackgroundTransparency = 0.12
navFrame.Parent = managerFrame

local navCorner = Instance.new("UICorner")
navCorner.CornerRadius = UDim.new(0, 8)
navCorner.Parent = navFrame

local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.fromOffset(348, 286)
contentFrame.Position = UDim2.fromOffset(168, 44)
contentFrame.BackgroundColor3 = Color3.fromRGB(245, 236, 219)
contentFrame.BackgroundTransparency = 0.04
contentFrame.Parent = managerFrame

local contentCorner = Instance.new("UICorner")
contentCorner.CornerRadius = UDim.new(0, 8)
contentCorner.Parent = contentFrame

local contentTitle = Instance.new("TextLabel")
contentTitle.Size = UDim2.fromOffset(330, 28)
contentTitle.Position = UDim2.fromOffset(10, 8)
contentTitle.BackgroundTransparency = 1
contentTitle.TextXAlignment = Enum.TextXAlignment.Left
contentTitle.Font = Enum.Font.GothamBold
contentTitle.TextColor3 = Color3.fromRGB(31, 69, 50)
contentTitle.TextSize = 28
contentTitle.TextScaled = true
contentTitle.Text = "Supplier"
contentTitle.Parent = contentFrame

local contentBody = Instance.new("Frame")
contentBody.Size = UDim2.fromOffset(330, 240)
contentBody.Position = UDim2.fromOffset(10, 36)
contentBody.BackgroundTransparency = 1
contentBody.Parent = contentFrame

local tabs = { "Supplier", "Catalog", "Pricing", "Employees", "Land", "Analytics" }
local tabButtons = {}

local function makeTabButton(tabName, index)
	local button = Instance.new("TextButton")
	button.Size = UDim2.fromOffset(136, 38)
	button.Position = UDim2.fromOffset(7, 8 + ((index - 1) * 45))
	button.BackgroundColor3 = Color3.fromRGB(27, 95, 62)
	button.TextColor3 = Color3.fromRGB(255, 248, 220)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 14
	button.Text = tabName
	button.Parent = navFrame
	tabButtons[tabName] = button
	return button
end

for index, tabName in ipairs(tabs) do
	makeTabButton(tabName, index)
end

local function makeActionButton(parent, text, x, y, color)
	local button = Instance.new("TextButton")
	button.Size = UDim2.fromOffset(155, 34)
	button.Position = UDim2.fromOffset(x, y)
	button.BackgroundColor3 = color
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 13
	button.Text = text
	button.Parent = parent
	return button
end

local supplierButtons = Instance.new("Frame")
supplierButtons.Size = UDim2.fromOffset(330, 240)
supplierButtons.Position = UDim2.fromOffset(0, 0)
supplierButtons.BackgroundTransparency = 1
supplierButtons.Parent = contentBody

local themeButton = makeActionButton(supplierButtons, "Switch Theme", 0, 4, Color3.fromRGB(98, 108, 188))
local cycleButton = makeActionButton(supplierButtons, "Cycle Product", 170, 4, Color3.fromRGB(87, 88, 184))
local restockButton = makeActionButton(supplierButtons, "Restock", 0, 46, Color3.fromRGB(70, 145, 91))
local setPriceButton = makeActionButton(supplierButtons, "Set Price", 170, 46, Color3.fromRGB(95, 145, 196))
local capButton = makeActionButton(supplierButtons, "Upgrade Stock", 0, 88, Color3.fromRGB(173, 106, 62))
local marketingButton = makeActionButton(supplierButtons, "Upgrade Marketing", 170, 88, Color3.fromRGB(187, 83, 112))
local qualityButton = makeActionButton(supplierButtons, "Upgrade Quality", 0, 130, Color3.fromRGB(124, 109, 193))

local priceBox = Instance.new("TextBox")
priceBox.Size = UDim2.fromOffset(155, 34)
priceBox.Position = UDim2.fromOffset(170, 130)
priceBox.BackgroundColor3 = Color3.fromRGB(38, 38, 56)
priceBox.TextColor3 = Color3.fromRGB(255, 255, 255)
priceBox.PlaceholderText = "Enter price"
priceBox.ClearTextOnFocus = false
priceBox.Font = Enum.Font.Gotham
priceBox.TextSize = 14
priceBox.Parent = supplierButtons

local managerInfo = Instance.new("TextLabel")
managerInfo.Size = UDim2.fromOffset(330, 70)
managerInfo.Position = UDim2.fromOffset(0, 170)
managerInfo.BackgroundTransparency = 1
managerInfo.TextXAlignment = Enum.TextXAlignment.Left
managerInfo.TextYAlignment = Enum.TextYAlignment.Top
managerInfo.TextWrapped = true
managerInfo.Font = Enum.Font.Gotham
managerInfo.TextSize = 13
managerInfo.TextColor3 = Color3.fromRGB(45, 52, 65)
managerInfo.Text = "Supplier actions appear when you own a booth."
managerInfo.Parent = supplierButtons

local placeholderLabel = Instance.new("TextLabel")
placeholderLabel.Size = UDim2.fromOffset(330, 200)
placeholderLabel.Position = UDim2.fromOffset(0, 30)
placeholderLabel.BackgroundTransparency = 1
placeholderLabel.TextXAlignment = Enum.TextXAlignment.Left
placeholderLabel.TextYAlignment = Enum.TextYAlignment.Top
placeholderLabel.TextWrapped = true
placeholderLabel.Font = Enum.Font.Gotham
placeholderLabel.TextSize = 17
placeholderLabel.TextColor3 = Color3.fromRGB(45, 52, 65)
placeholderLabel.Text = "This module is coming next.\n\nFor now, use Supplier to manage products, pricing, and stock."
placeholderLabel.Visible = false
placeholderLabel.Parent = contentBody

local onboardingFrame = Instance.new("Frame")
onboardingFrame.AnchorPoint = Vector2.new(0.5, 0.5)
onboardingFrame.Position = UDim2.fromScale(0.5, 0.55)
onboardingFrame.Size = UDim2.fromOffset(650, 420)
onboardingFrame.BackgroundColor3 = Color3.fromRGB(245, 236, 219)
onboardingFrame.BackgroundTransparency = 0.04
onboardingFrame.Visible = false
onboardingFrame.Parent = screenGui

local onboardingCorner = Instance.new("UICorner")
onboardingCorner.CornerRadius = UDim.new(0, 12)
onboardingCorner.Parent = onboardingFrame

local onboardingTitle = Instance.new("TextLabel")
onboardingTitle.Size = UDim2.fromOffset(620, 38)
onboardingTitle.Position = UDim2.fromOffset(15, 10)
onboardingTitle.BackgroundTransparency = 1
onboardingTitle.TextXAlignment = Enum.TextXAlignment.Left
onboardingTitle.Font = Enum.Font.GothamBlack
onboardingTitle.TextColor3 = Color3.fromRGB(33, 86, 60)
onboardingTitle.TextSize = 34
onboardingTitle.TextScaled = true
onboardingTitle.Text = "Choose Your Booth"
onboardingTitle.Parent = onboardingFrame

local onboardingSubtitle = Instance.new("TextLabel")
onboardingSubtitle.Size = UDim2.fromOffset(620, 32)
onboardingSubtitle.Position = UDim2.fromOffset(15, 52)
onboardingSubtitle.BackgroundTransparency = 1
onboardingSubtitle.TextXAlignment = Enum.TextXAlignment.Left
onboardingSubtitle.Font = Enum.Font.Gotham
onboardingSubtitle.TextColor3 = Color3.fromRGB(66, 76, 88)
onboardingSubtitle.TextSize = 17
onboardingSubtitle.Text = "Pick a lot for your holiday craft fair business."
onboardingSubtitle.Parent = onboardingFrame

local lotListFrame = Instance.new("ScrollingFrame")
lotListFrame.Size = UDim2.fromOffset(620, 170)
lotListFrame.Position = UDim2.fromOffset(15, 92)
lotListFrame.BackgroundColor3 = Color3.fromRGB(234, 221, 199)
lotListFrame.BorderSizePixel = 0
lotListFrame.ScrollBarThickness = 8
lotListFrame.CanvasSize = UDim2.fromOffset(0, 0)
lotListFrame.Parent = onboardingFrame

local lotListCorner = Instance.new("UICorner")
lotListCorner.CornerRadius = UDim.new(0, 10)
lotListCorner.Parent = lotListFrame

local lotLayout = Instance.new("UIListLayout")
lotLayout.Padding = UDim.new(0, 8)
lotLayout.FillDirection = Enum.FillDirection.Vertical
lotLayout.Parent = lotListFrame

local lotActionButton = Instance.new("TextButton")
lotActionButton.Size = UDim2.fromOffset(240, 44)
lotActionButton.Position = UDim2.fromOffset(15, 274)
lotActionButton.BackgroundColor3 = Color3.fromRGB(53, 138, 86)
lotActionButton.TextColor3 = Color3.fromRGB(255, 255, 255)
lotActionButton.Font = Enum.Font.GothamBold
lotActionButton.TextSize = 16
lotActionButton.Text = "Claim Selected Booth"
lotActionButton.Parent = onboardingFrame

local lotStatusText = Instance.new("TextLabel")
lotStatusText.Size = UDim2.fromOffset(360, 44)
lotStatusText.Position = UDim2.fromOffset(275, 274)
lotStatusText.BackgroundTransparency = 1
lotStatusText.TextXAlignment = Enum.TextXAlignment.Left
lotStatusText.TextYAlignment = Enum.TextYAlignment.Center
lotStatusText.Font = Enum.Font.Gotham
lotStatusText.TextSize = 14
lotStatusText.TextColor3 = Color3.fromRGB(66, 76, 88)
lotStatusText.Text = "Select a booth to continue."
lotStatusText.Parent = onboardingFrame

local businessSection = Instance.new("Frame")
businessSection.Size = UDim2.fromOffset(620, 126)
businessSection.Position = UDim2.fromOffset(15, 324)
businessSection.BackgroundColor3 = Color3.fromRGB(234, 221, 199)
businessSection.BorderSizePixel = 0
businessSection.Visible = false
businessSection.Parent = onboardingFrame

local businessCorner = Instance.new("UICorner")
businessCorner.CornerRadius = UDim.new(0, 10)
businessCorner.Parent = businessSection

local businessNameBox = Instance.new("TextBox")
businessNameBox.Size = UDim2.fromOffset(240, 36)
businessNameBox.Position = UDim2.fromOffset(12, 10)
businessNameBox.BackgroundColor3 = Color3.fromRGB(255, 250, 240)
businessNameBox.TextColor3 = Color3.fromRGB(40, 40, 40)
businessNameBox.PlaceholderText = "Business name"
businessNameBox.ClearTextOnFocus = false
businessNameBox.Font = Enum.Font.Gotham
businessNameBox.TextSize = 14
businessNameBox.Parent = businessSection

local regionTitle = Instance.new("TextLabel")
regionTitle.Size = UDim2.fromOffset(350, 20)
regionTitle.Position = UDim2.fromOffset(264, 10)
regionTitle.BackgroundTransparency = 1
regionTitle.TextXAlignment = Enum.TextXAlignment.Left
regionTitle.Font = Enum.Font.GothamSemibold
regionTitle.TextColor3 = Color3.fromRGB(44, 56, 54)
regionTitle.TextSize = 14
regionTitle.Text = "Pick your regional craft style:"
regionTitle.Parent = businessSection

local regionButtonFrame = Instance.new("Frame")
regionButtonFrame.Size = UDim2.fromOffset(350, 68)
regionButtonFrame.Position = UDim2.fromOffset(260, 30)
regionButtonFrame.BackgroundTransparency = 1
regionButtonFrame.Parent = businessSection

local regionLayout = Instance.new("UIGridLayout")
regionLayout.CellSize = UDim2.fromOffset(110, 30)
regionLayout.CellPadding = UDim2.fromOffset(8, 6)
regionLayout.Parent = regionButtonFrame

local saveProfileButton = Instance.new("TextButton")
saveProfileButton.Size = UDim2.fromOffset(240, 36)
saveProfileButton.Position = UDim2.fromOffset(12, 56)
saveProfileButton.BackgroundColor3 = Color3.fromRGB(76, 123, 196)
saveProfileButton.TextColor3 = Color3.fromRGB(255, 255, 255)
saveProfileButton.Font = Enum.Font.GothamBold
saveProfileButton.TextSize = 15
saveProfileButton.Text = "Save Business Profile"
saveProfileButton.Parent = businessSection

local firstSaleBanner = Instance.new("TextLabel")
firstSaleBanner.AnchorPoint = Vector2.new(0.5, 0)
firstSaleBanner.Position = UDim2.fromScale(0.5, 0.02)
firstSaleBanner.Size = UDim2.fromOffset(540, 52)
firstSaleBanner.BackgroundColor3 = Color3.fromRGB(32, 95, 65)
firstSaleBanner.BackgroundTransparency = 0.12
firstSaleBanner.TextColor3 = Color3.fromRGB(255, 244, 219)
firstSaleBanner.Font = Enum.Font.GothamBold
firstSaleBanner.TextSize = 19
firstSaleBanner.Text = "YOUR FIRST SALE: Restock and set price to attract shoppers."
firstSaleBanner.Visible = false
firstSaleBanner.Parent = screenGui

local firstBannerCorner = Instance.new("UICorner")
firstBannerCorner.CornerRadius = UDim.new(0, 10)
firstBannerCorner.Parent = firstSaleBanner

local regionButtonsById = {}

local function invokeAction(action, payload)
	local ok, result = pcall(function()
		return vendorActionRemote:InvokeServer(action, payload)
	end)
	if ok and type(result) == "table" then
		if result.message then
			messageText.Text = result.message
		end
		return result.ok == true
	end
	messageText.Text = "Action failed. Try again."
	return false
end

local function setManagerVisible(visible)
	managerVisible = visible
	managerFrame.Visible = visible
	openManagerButton.Text = visible and "Hide Manager [M]" or "Open Manager [M]"
end

local function setButtonsEnabled(enabled)
	local alpha = enabled and 0 or 0.5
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

local function setSelectedTab(tabName)
	selectedTab = tabName
	for name, button in pairs(tabButtons) do
		if name == tabName then
			button.BackgroundColor3 = Color3.fromRGB(201, 165, 86)
			button.TextColor3 = Color3.fromRGB(34, 42, 36)
		else
			button.BackgroundColor3 = Color3.fromRGB(27, 95, 62)
			button.TextColor3 = Color3.fromRGB(255, 248, 220)
		end
	end
	contentTitle.Text = tabName
	local supplierTab = tabName == "Supplier"
	supplierButtons.Visible = supplierTab
	placeholderLabel.Visible = not supplierTab
	if not supplierTab then
		placeholderLabel.Text = tabName .. " module is coming next.\n\nFor now, use Supplier to manage your craft inventory, pricing, and upgrades."
	end
end

local function checklistMap(payload)
	local map = {}
	for _, item in ipairs(payload.setupChecklist or {}) do
		map[item.id] = item.done == true
	end
	return map
end

local function renderChecklist(payload)
	local lines = {}
	for _, item in ipairs(payload.setupChecklist or {}) do
		local marker = item.done and "[x]" or "[ ]"
		table.insert(lines, marker .. " " .. item.label)
	end
	if #lines == 0 then
		table.insert(lines, "[ ] Claim a booth")
	end
	checklistText.Text = table.concat(lines, "\n")
end

local function highlightSelectedRegion()
	for regionId, button in pairs(regionButtonsById) do
		if regionId == selectedRegionId then
			button.BackgroundColor3 = Color3.fromRGB(58, 131, 92)
		else
			button.BackgroundColor3 = Color3.fromRGB(81, 101, 110)
		end
	end
end

local function renderRegionButtons(payload)
	for _, child in ipairs(regionButtonFrame:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	regionButtonsById = {}
	for _, region in ipairs(payload.regions or {}) do
		local button = Instance.new("TextButton")
		button.Size = UDim2.fromOffset(110, 30)
		button.BackgroundColor3 = Color3.fromRGB(81, 101, 110)
		button.TextColor3 = Color3.fromRGB(255, 255, 255)
		button.Font = Enum.Font.GothamBold
		button.TextSize = 12
		button.Text = region.name
		button.Parent = regionButtonFrame
		button.MouseButton1Click:Connect(function()
			selectedRegionId = region.id
			highlightSelectedRegion()
		end)
		regionButtonsById[region.id] = button
	end
	if selectedRegionId == nil and payload.regions and payload.regions[1] then
		selectedRegionId = payload.regions[1].id
	end
	highlightSelectedRegion()
end

local function renderLotButtons(payload)
	for _, child in ipairs(lotListFrame:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	local stallsOverview = payload.stallsOverview or {}
	for _, stall in ipairs(stallsOverview) do
		local button = Instance.new("TextButton")
		button.Size = UDim2.fromOffset(600, 44)
		button.BackgroundColor3 = stall.available and Color3.fromRGB(54, 124, 78) or Color3.fromRGB(114, 65, 65)
		button.TextColor3 = Color3.fromRGB(255, 255, 255)
		button.Font = Enum.Font.GothamBold
		button.TextSize = 14
		button.TextXAlignment = Enum.TextXAlignment.Left
		button.Text = string.format("  Booth %d - %s  (%s)", stall.id, stall.name, stall.available and "Available" or ("Owned by " .. stall.ownerName))
		button.Parent = lotListFrame
		button.MouseButton1Click:Connect(function()
			if not stall.available and payload.stallId ~= stall.id then
				lotStatusText.Text = "That booth is already taken."
				return
			end
			selectedLotId = stall.id
			lotStatusText.Text = string.format("Selected Booth %d - %s", stall.id, stall.name)
		end)
	end
	lotListFrame.CanvasSize = UDim2.fromOffset(0, math.max(0, (#stallsOverview * 52)))
	if selectedLotId == nil and payload.stallId then
		selectedLotId = payload.stallId
	end
end

local function renderOnboarding(payload)
	local needsLot = payload.stallId == nil
	local needsBusiness = payload.businessName == nil or payload.businessName == ""
	onboardingFrame.Visible = needsLot or needsBusiness
	if not onboardingFrame.Visible then
		return
	end

	if needsLot then
		onboardingTitle.Text = "Choose Your Booth"
		onboardingSubtitle.Text = "Pick an available lot to start your holiday craft fair."
		lotListFrame.Visible = true
		lotActionButton.Visible = true
		lotStatusText.Visible = true
		businessSection.Visible = false
		renderLotButtons(payload)
	elseif needsBusiness then
		onboardingTitle.Text = "Create Your Craft Business"
		onboardingSubtitle.Text = "Set your business name and craft style region."
		lotListFrame.Visible = false
		lotActionButton.Visible = false
		lotStatusText.Visible = false
		businessSection.Visible = true
		if businessNameBox.Text == "" then
			businessNameBox.Text = "My Holiday Crafts"
		end
		renderRegionButtons(payload)
	end
end

local function updateHud(payload)
	latestPayload = payload
	hasStall = payload.productName ~= nil

	local lines = {}
	table.insert(lines, "Coins: " .. tostring(payload.coins or 0))
	table.insert(lines, "Reputation: " .. tostring(math.floor(payload.reputation or 0)))
	table.insert(lines, "Business: " .. ((payload.businessName and payload.businessName ~= "") and payload.businessName or "Not set"))
	table.insert(lines, "Region: " .. ((payload.selectedRegion and payload.selectedRegion ~= "") and payload.selectedRegion or "Not set"))
	table.insert(lines, "Season Event: " .. tostring(payload.seasonName or "N/A"))
	table.insert(lines, "Booth: " .. tostring(payload.stallName or "Unclaimed"))
	if hasStall then
		table.insert(lines, "Theme: " .. tostring(payload.themeName or "All"))
		table.insert(lines, "Product: " .. payload.productName)
		table.insert(lines, "Price: " .. tostring(payload.price) .. " | Stock: " .. tostring(payload.stock) .. "/" .. tostring(payload.maxStock))
		priceBox.Text = tostring(payload.price or "")
		managerTitle.Text = "Lot Manager - " .. tostring(payload.stallName or "My Booth")
		managerInfo.Text = string.format(
			"Progress: %d/%d\nStock: %s | Marketing: %s | Quality: %s\nStarter step reward: +%d coins.",
			tonumber(payload.setupCompleted or 0),
			tonumber(payload.setupTotal or 0),
			tostring(payload.stockUpgradeCost or "-"),
			tostring(payload.marketingUpgradeCost or "-"),
			tostring(payload.qualityUpgradeCost or "-"),
			tonumber(payload.setupReward or 35)
		)
		setButtonsEnabled(true)
	else
		managerTitle.Text = "Lot Manager"
		managerInfo.Text = "Claim a booth first to unlock supplier controls."
		setButtonsEnabled(false)
		if managerVisible then
			setManagerVisible(false)
		end
	end

	statusText.Text = table.concat(lines, "\n")
	renderChecklist(payload)
	renderOnboarding(payload)

	local checklist = checklistMap(payload)
	firstSaleBanner.Visible = hasStall and checklist.firstSale ~= true

	if payload.message and payload.message ~= "" then
		messageText.Text = payload.message
	end
	if payload.openManager and hasStall then
		setManagerVisible(true)
	end
end

for tabName, button in pairs(tabButtons) do
	button.MouseButton1Click:Connect(function()
		setSelectedTab(tabName)
	end)
end

openManagerButton.MouseButton1Click:Connect(function()
	if not hasStall then
		messageText.Text = "Claim a booth first, then open manager."
		return
	end
	setManagerVisible(not managerVisible)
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
			setManagerVisible(not managerVisible)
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

lotActionButton.MouseButton1Click:Connect(function()
	if selectedLotId == nil then
		lotStatusText.Text = "Pick a booth first."
		return
	end
	local ok = invokeAction("claimSpecificStall", { stallId = selectedLotId })
	if ok then
		lotStatusText.Text = "Booth claimed. Next: create business profile."
	end
end)

saveProfileButton.MouseButton1Click:Connect(function()
	local businessName = businessNameBox.Text
	if businessName == nil or businessName:gsub("%s+", "") == "" then
		messageText.Text = "Enter a business name."
		return
	end
	if not selectedRegionId then
		messageText.Text = "Select a region."
		return
	end
	invokeAction("setBusinessProfile", {
		businessName = businessName,
		regionId = selectedRegionId,
	})
end)

setSelectedTab("Supplier")
setManagerVisible(false)
setButtonsEnabled(false)
vendorStatusRemote.OnClientEvent:Connect(updateHud)
