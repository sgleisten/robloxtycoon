local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Products = require(Shared:WaitForChild("Products"))

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")

local function ensureRemote(name, className)
	local existing = remotesFolder:FindFirstChild(name)
	if existing and existing.ClassName == className then
		return existing
	end
	if existing then
		existing:Destroy()
	end
	local remote = Instance.new(className)
	remote.Name = name
	remote.Parent = remotesFolder
	return remote
end

local vendorStatusRemote = ensureRemote("VendorStatus", "RemoteEvent")
local vendorActionRemote = ensureRemote("VendorAction", "RemoteFunction")

local stallsFolder = workspace:FindFirstChild("CraftFairStalls") or Instance.new("Folder")
stallsFolder.Name = "CraftFairStalls"
stallsFolder.Parent = workspace

local fairGround = workspace:FindFirstChild("CraftFairGround")
if not fairGround then
	fairGround = Instance.new("Part")
	fairGround.Name = "CraftFairGround"
	fairGround.Anchored = true
	fairGround.Size = Vector3.new(280, 2, 280)
	fairGround.Position = Vector3.new(0, -1, 0)
	fairGround.Material = Enum.Material.Snow
	fairGround.Color = Color3.fromRGB(242, 242, 255)
	fairGround.Parent = workspace
end

local npcFolder = workspace:FindFirstChild("CraftFairNPCs") or Instance.new("Folder")
npcFolder.Name = "CraftFairNPCs"
npcFolder.Parent = workspace

local playerStates = {}
local stalls = {}
local stallWaypoints = {}

local dataStore
pcall(function()
	dataStore = DataStoreService:GetDataStore("HolidayCraftFairTycoonV4")
end)

local seasonStates = {
	{ name = "Tree Lighting", demandBonus = 0.18 },
	{ name = "Cookie Contest", demandBonus = 0.12 },
	{ name = "Snow Parade", demandBonus = 0.08 },
	{ name = "Gift Rush", demandBonus = 0.24 },
}
local activeSeasonIndex = 1
local seasonChangedAt = os.clock()

local stallTierRequired = { 1, 1, 2, 2, 3, 3 }
local themeOrder = { "All", "Candles", "Bakery", "Knits", "Decor", "Premium" }

local function getStockCapacity(level)
	return 8 + ((level - 1) * 5)
end

local function getUpgradeCost(level, multiplier)
	return level * multiplier
end

local function getProductByIndex(index)
	return Products[math.clamp(index, 1, #Products)]
end

local function getStallForPlayer(player)
	local state = playerStates[player]
	if not state or not state.stallId then
		return nil
	end
	return stalls[state.stallId]
end

local function setCoins(player, amount)
	local state = playerStates[player]
	if not state then return end
	state.coins = math.max(0, math.floor(amount))
	local ls = player:FindFirstChild("leaderstats")
	local coinValue = ls and ls:FindFirstChild("Coins")
	if coinValue then coinValue.Value = state.coins end
end

local function setReputation(player, amount)
	local state = playerStates[player]
	if not state then return end
	state.reputation = amount
	local ls = player:FindFirstChild("leaderstats")
	local repValue = ls and ls:FindFirstChild("Reputation")
	if repValue then repValue.Value = math.floor(state.reputation) end
end

local function setPrestige(player, points)
	local state = playerStates[player]
	if not state then return end
	state.prestigePoints = points
	local ls = player:FindFirstChild("leaderstats")
	local pValue = ls and ls:FindFirstChild("Prestige")
	if pValue then pValue.Value = points end
end

local function themeHasUnlockedProduct(themeName, unlockedTier)
	for _, product in ipairs(Products) do
		local tier = product.tierRequired or 1
		if tier <= unlockedTier and (themeName == "All" or product.theme == themeName) then
			return true
		end
	end
	return false
end

local function firstUnlockedProductIndex(themeName, unlockedTier)
	for index, product in ipairs(Products) do
		local tier = product.tierRequired or 1
		if tier <= unlockedTier and (themeName == "All" or product.theme == themeName) then
			return index
		end
	end
	return 1
end

local function nextProductIndex(currentIndex, unlockedTier, themeName)
	local attempts = #Products
	local idx = currentIndex
	while attempts > 0 do
		idx += 1
		if idx > #Products then idx = 1 end
		local p = Products[idx]
		local tier = p.tierRequired or 1
		if tier <= unlockedTier and (themeName == "All" or p.theme == themeName) then
			return idx
		end
		attempts -= 1
	end
	return currentIndex
end

local function nextTheme(currentTheme, unlockedTier)
	local start = 1
	for i, name in ipairs(themeOrder) do
		if name == currentTheme then
			start = i
			break
		end
	end
	for shift = 1, #themeOrder do
		local idx = start + shift
		while idx > #themeOrder do idx -= #themeOrder end
		local candidate = themeOrder[idx]
		if themeHasUnlockedProduct(candidate, unlockedTier) then
			return candidate
		end
	end
	return "All"
end

local function productSummaryForTier(unlockedTier)
	local out = {}
	for index, p in ipairs(Products) do
		table.insert(out, {
			index = index,
			name = p.name,
			basePrice = p.basePrice,
			restockCost = p.restockCost,
			tierRequired = p.tierRequired or 1,
			theme = p.theme or "All",
			locked = (p.tierRequired or 1) > unlockedTier,
		})
	end
	return out
end

local function updateBillboard(stall)
	local ownerName = "Available"
	if stall.owner then ownerName = stall.owner.DisplayName end
	local product = getProductByIndex(stall.productIndex)

	-- Keep world signs short and readable; details live in HUD manager.
	stall.label.Text = string.format(
		"%s (Tier %d)\n%s\n$%d  |  %d/%d\nOwner: %s",
		stall.themeName,
		stall.requiredTier,
		product.name,
		stall.price,
		stall.stock,
		stall.maxStock,
		ownerName
	)
end

local function sendStatus(player, message, openManager)
	local state = playerStates[player]
	if not state then return end
	local stall = getStallForPlayer(player)
	local season = seasonStates[activeSeasonIndex]

	local payload = {
		coins = state.coins,
		totalEarnings = state.totalEarnings,
		reputation = state.reputation,
		prestigePoints = state.prestigePoints,
		unlockedBoothTier = state.unlockedBoothTier,
		seasonName = season.name,
		message = message or "",
		openManager = openManager == true,
		products = productSummaryForTier(state.unlockedBoothTier),
		nextTierCost = Config.BOOTH_TIER_UNLOCK_COSTS[state.unlockedBoothTier + 1],
		prestigeMinEarnings = Config.PRESTIGE_MIN_EARNINGS,
	}

	if stall then
		local product = getProductByIndex(stall.productIndex)
		payload.stallName = "Stall " .. stall.id
		payload.requiredTier = stall.requiredTier
		payload.boothTheme = stall.boothTheme
		payload.productName = product.name
		payload.price = stall.price
		payload.basePrice = product.basePrice
		payload.stock = stall.stock
		payload.maxStock = stall.maxStock
		payload.capacityLevel = stall.capacityLevel
		payload.marketingLevel = stall.marketingLevel
		payload.qualityLevel = stall.qualityLevel
		payload.salesCount = stall.salesCount
		payload.stockUpgradeCost = getUpgradeCost(stall.capacityLevel, Config.STOCK_LEVEL_COST_MULTIPLIER)
		payload.marketingUpgradeCost = getUpgradeCost(stall.marketingLevel, Config.MARKETING_LEVEL_COST_MULTIPLIER)
		payload.qualityUpgradeCost = getUpgradeCost(stall.qualityLevel, Config.QUALITY_LEVEL_COST_MULTIPLIER)
	else
		payload.stallName = "Unclaimed"
	end

	vendorStatusRemote:FireClient(player, payload)
end

local function resetStall(stall)
	stall.owner = nil
	stall.capacityLevel = 1
	stall.maxStock = getStockCapacity(1)
	stall.marketingLevel = 1
	stall.qualityLevel = 1
	stall.salesCount = 0
	stall.stock = 0
	stall.boothTheme = stall.themeName
	stall.productIndex = firstUnlockedProductIndex(stall.boothTheme, 3)
	stall.price = getProductByIndex(stall.productIndex).basePrice
	updateBillboard(stall)
end

local function releaseStall(stall)
	if not stall.owner then return end
	local owner = stall.owner
	local ownerState = playerStates[owner]
	if ownerState then
		ownerState.stallId = nil
		sendStatus(owner, "You released your stall.")
	end
	resetStall(stall)
end

local function requireOwnership(player)
	local stall = getStallForPlayer(player)
	if not stall then
		sendStatus(player, "Claim a stall first.")
		return nil
	end
	if stall.owner ~= player then
		sendStatus(player, "Only the owner can do that.")
		return nil
	end
	return stall
end

local function tryLoadPlayerData(player)
	if not dataStore then return nil end
	local ok, result = pcall(function()
		return dataStore:GetAsync("player_" .. player.UserId)
	end)
	if ok and type(result) == "table" then return result end
	return nil
end

local function savePlayerData(player)
	if not dataStore then return end
	local state = playerStates[player]
	if not state then return end
	local payload = {
		coins = state.coins,
		totalEarnings = state.totalEarnings,
		reputation = state.reputation,
		prestigePoints = state.prestigePoints,
		unlockedBoothTier = state.unlockedBoothTier,
	}
	pcall(function()
		dataStore:SetAsync("player_" .. player.UserId, payload)
	end)
end

local function makePrompt(parent, actionText)
	local p = Instance.new("ProximityPrompt")
	p.ActionText = actionText
	p.ObjectText = "Holiday Booth"
	p.HoldDuration = 0
	p.RequiresLineOfSight = false
	p.MaxActivationDistance = 10
	p.Parent = parent
	return p
end

local function buildStall(stallId, position, themeName, requiredTier)
	local model = Instance.new("Model")
	model.Name = "Stall_" .. stallId

	local base = Instance.new("Part")
	base.Name = "Base"
	base.Anchored = true
	base.Size = Vector3.new(18, 1, 14)
	base.Position = position
	base.Material = Enum.Material.WoodPlanks
	base.Color = Color3.fromRGB(171, 105, 66)
	base.Parent = model

	local roof = Instance.new("Part")
	roof.Name = "Roof"
	roof.Anchored = true
	roof.Size = Vector3.new(19, 1, 15)
	roof.Position = position + Vector3.new(0, 8, 0)
	roof.Material = Enum.Material.Fabric
	roof.Color = (requiredTier == 1 and Color3.fromRGB(220, 41, 64))
		or (requiredTier == 2 and Color3.fromRGB(52, 131, 212))
		or Color3.fromRGB(140, 89, 212)
	roof.Parent = model

	local sign = Instance.new("Part")
	sign.Name = "Sign"
	sign.Anchored = true
	sign.Size = Vector3.new(10, 6, 1)
	sign.Position = position + Vector3.new(0, 5, -6.5)
	sign.Material = Enum.Material.Wood
	sign.Color = Color3.fromRGB(122, 76, 45)
	sign.Parent = model

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "StatusGui"
	billboard.Size = UDim2.fromOffset(260, 130)
	billboard.StudsOffset = Vector3.new(0, 5, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = sign

	local label = Instance.new("TextLabel")
	label.Name = "StatusLabel"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 0.2
	label.BackgroundColor3 = Color3.fromRGB(18, 20, 30)
	label.TextColor3 = Color3.fromRGB(255, 245, 221)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextWrapped = true
	label.Text = "Loading..."
	label.Parent = billboard

	local claimPrompt = makePrompt(sign, "Claim Stall")
	local managePrompt = makePrompt(sign, "Manage Stall")
	local leavePrompt = makePrompt(sign, "Leave Stall")
	local browsePrompt = makePrompt(sign, "Browse Vendor")

	model.Parent = stallsFolder

	local stall = {
		id = stallId,
		model = model,
		label = label,
		owner = nil,
		themeName = themeName,
		requiredTier = requiredTier,
		boothTheme = themeName,
		productIndex = firstUnlockedProductIndex(themeName, 3),
		price = 20,
		stock = 0,
		capacityLevel = 1,
		maxStock = getStockCapacity(1),
		marketingLevel = 1,
		qualityLevel = 1,
		salesCount = 0,
	}
	stall.price = getProductByIndex(stall.productIndex).basePrice
	stalls[stallId] = stall
	table.insert(stallWaypoints, position + Vector3.new(0, 2, 0))
	updateBillboard(stall)

	claimPrompt.Triggered:Connect(function(player)
		local state = playerStates[player]
		if not state then return end
		if state.unlockedBoothTier < stall.requiredTier then
			sendStatus(player, "Unlock booth tier " .. stall.requiredTier .. " to claim this stall.")
			return
		end

		if stall.owner and stall.owner ~= player then
			sendStatus(player, "This stall is already taken.")
			return
		end

		local oldStall = getStallForPlayer(player)
		if oldStall and oldStall ~= stall then
			releaseStall(oldStall)
		end

		if stall.owner ~= player then
			stall.owner = player
			stall.stock = stall.maxStock
			stall.boothTheme = stall.themeName
			stall.productIndex = firstUnlockedProductIndex(stall.boothTheme, state.unlockedBoothTier)
			stall.price = getProductByIndex(stall.productIndex).basePrice
			state.stallId = stall.id
			updateBillboard(stall)
		end

		sendStatus(player, "Stall claimed. Use Manage Stall for upgrades and product control.", true)
	end)

	managePrompt.Triggered:Connect(function(player)
		if stall.owner ~= player then
			sendStatus(player, "Only the owner can manage this stall.")
			return
		end
		sendStatus(player, "Manager opened.", true)
	end)

	leavePrompt.Triggered:Connect(function(player)
		if stall.owner ~= player then
			sendStatus(player, "You do not own this stall.")
			return
		end
		releaseStall(stall)
	end)

	browsePrompt.Triggered:Connect(function(player)
		if not stall.owner then
			sendStatus(player, "This stall is available.")
			return
		end
		if stall.owner == player then
			sendStatus(player, "That's your own stall.")
			return
		end

		local buyerState = playerStates[player]
		local sellerState = playerStates[stall.owner]
		if not buyerState or not sellerState then return end
		if stall.stock <= 0 then
			sendStatus(player, "Vendor is out of stock.")
			return
		end
		if buyerState.coins < stall.price then
			sendStatus(player, "Not enough coins.")
			return
		end

		setCoins(player, buyerState.coins - stall.price)
		setCoins(stall.owner, sellerState.coins + stall.price)
		stall.stock -= 1
		stall.salesCount += 1
		sellerState.totalEarnings += stall.price
		setReputation(stall.owner, sellerState.reputation + 0.05)

		updateBillboard(stall)
		sendStatus(player, "Purchased: " .. getProductByIndex(stall.productIndex).name)
		sendStatus(stall.owner, player.DisplayName .. " bought from your stall.")
	end)
end

local function createMap()
	local themes = {
		"Candles",
		"Bakery",
		"Knits",
		"Decor",
		"Premium",
		"All",
	}

	for i = 1, Config.STALL_COUNT do
		local angle = ((i - 1) / Config.STALL_COUNT) * math.pi * 2
		local x = math.cos(angle) * Config.STALL_RADIUS
		local z = math.sin(angle) * Config.STALL_RADIUS
		buildStall(i, Vector3.new(x, 3, z), themes[i] or "All", stallTierRequired[i] or 1)
	end

	local center = Instance.new("Part")
	center.Name = "FairPlaza"
	center.Anchored = true
	center.Size = Vector3.new(28, 1, 28)
	center.Position = Vector3.new(0, 0.5, 0)
	center.Material = Enum.Material.Brick
	center.Color = Color3.fromRGB(224, 214, 204)
	center.Parent = stallsFolder

	local spawn = workspace:FindFirstChild("SpawnLocation") or Instance.new("SpawnLocation")
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.Position = Vector3.new(0, 3, 0)
	spawn.Anchored = true
	spawn.Parent = workspace
end

local function spawnNPCShoppers()
	for i = 1, Config.NPC_COUNT do
		local npc = Instance.new("Part")
		npc.Name = "Shopper_" .. i
		npc.Shape = Enum.PartType.Ball
		npc.Anchored = true
		npc.CanCollide = false
		npc.Size = Vector3.new(2, 2, 2)
		npc.Color = Color3.fromRGB(math.random(80, 255), math.random(80, 255), math.random(80, 255))
		npc.Position = stallWaypoints[((i - 1) % #stallWaypoints) + 1]
		npc.Parent = npcFolder

		task.spawn(function()
			local idx = ((i - 1) % #stallWaypoints) + 1
			while npc.Parent do
				idx += 1
				if idx > #stallWaypoints then idx = 1 end
				local tween = TweenService:Create(npc, TweenInfo.new(Config.NPC_MOVE_SECONDS, Enum.EasingStyle.Linear), {
					Position = stallWaypoints[idx],
				})
				tween:Play()
				tween.Completed:Wait()
				task.wait(math.random() * 1.3)
			end
		end)
	end
end

createMap()
spawnNPCShoppers()

vendorActionRemote.OnServerInvoke = function(player, action, params)
	params = params or {}
	local state = playerStates[player]
	if not state then
		return { ok = false, message = "State unavailable." }
	end

	if action == "unlockBoothTier" then
		local nextTier = state.unlockedBoothTier + 1
		local unlockCost = Config.BOOTH_TIER_UNLOCK_COSTS[nextTier]
		if not unlockCost then
			return { ok = false, message = "Booth tiers are maxed." }
		end
		if state.coins < unlockCost then
			return { ok = false, message = "Need " .. unlockCost .. " coins for tier " .. nextTier .. "." }
		end
		setCoins(player, state.coins - unlockCost)
		state.unlockedBoothTier = nextTier
		sendStatus(player, "Unlocked booth tier " .. nextTier .. "!")
		return { ok = true, message = "Booth tier unlocked." }
	end

	if action == "prestige" then
		if state.totalEarnings < Config.PRESTIGE_MIN_EARNINGS then
			return { ok = false, message = "Need lifetime earnings of " .. Config.PRESTIGE_MIN_EARNINGS .. "." }
		end
		local stall = getStallForPlayer(player)
		if stall then releaseStall(stall) end
		local newPrestige = state.prestigePoints + Config.PRESTIGE_REWARD_POINTS
		setPrestige(player, newPrestige)
		state.totalEarnings = 0
		state.unlockedBoothTier = 1
		setReputation(player, Config.STARTING_REPUTATION)
		setCoins(player, Config.STARTING_COINS + math.floor(Config.STARTING_COINS * newPrestige * Config.PRESTIGE_COIN_BONUS_PER_POINT))
		sendStatus(player, "Prestige complete! You now earn a permanent coin bonus.")
		return { ok = true, message = "Prestige complete." }
	end

	local stall = requireOwnership(player)
	if not stall then
		return { ok = false, message = "Claim a stall first." }
	end

	if action == "cycleBoothTheme" then
		stall.boothTheme = nextTheme(stall.boothTheme, state.unlockedBoothTier)
		stall.productIndex = firstUnlockedProductIndex(stall.boothTheme, state.unlockedBoothTier)
		stall.price = getProductByIndex(stall.productIndex).basePrice
		updateBillboard(stall)
		sendStatus(player, "Booth theme set to " .. stall.boothTheme .. ".")
		return { ok = true, message = "Theme switched." }

	elseif action == "cycleProduct" then
		stall.productIndex = nextProductIndex(stall.productIndex, state.unlockedBoothTier, stall.boothTheme)
		stall.price = getProductByIndex(stall.productIndex).basePrice
		updateBillboard(stall)
		sendStatus(player, "Now selling " .. getProductByIndex(stall.productIndex).name .. ".")
		return { ok = true, message = "Product changed." }

	elseif action == "setPrice" then
		local p = getProductByIndex(stall.productIndex)
		local requested = tonumber(params.price)
		if not requested then return { ok = false, message = "Enter a valid number." } end
		requested = math.floor(requested)
		local minPrice = math.max(1, p.basePrice - Config.PRICE_DISCOUNT_CAP)
		local maxPrice = p.basePrice + Config.PRICE_BONUS_CAP
		if requested < minPrice or requested > maxPrice then
			return { ok = false, message = "Price must be between " .. minPrice .. " and " .. maxPrice .. "." }
		end
		stall.price = requested
		updateBillboard(stall)
		sendStatus(player, "Price updated.")
		return { ok = true, message = "Price updated." }

	elseif action == "restock" then
		if stall.stock >= stall.maxStock then return { ok = false, message = "Stock is already full." } end
		local p = getProductByIndex(stall.productIndex)
		local units = math.min(Config.RESTOCK_BATCH, stall.maxStock - stall.stock)
		local cost = units * p.restockCost
		if state.coins < cost then return { ok = false, message = "Not enough coins." } end
		setCoins(player, state.coins - cost)
		stall.stock += units
		updateBillboard(stall)
		sendStatus(player, "Restocked " .. units .. " units.")
		return { ok = true, message = "Restocked." }

	elseif action == "upgradeCapacity" then
		if stall.capacityLevel >= Config.MAX_STOCK_LEVEL then return { ok = false, message = "Stock capacity maxed." } end
		local cost = getUpgradeCost(stall.capacityLevel, Config.STOCK_LEVEL_COST_MULTIPLIER)
		if state.coins < cost then return { ok = false, message = "Not enough coins." } end
		setCoins(player, state.coins - cost)
		stall.capacityLevel += 1
		stall.maxStock = getStockCapacity(stall.capacityLevel)
		updateBillboard(stall)
		sendStatus(player, "Capacity upgraded.")
		return { ok = true, message = "Capacity upgraded." }

	elseif action == "upgradeMarketing" then
		if stall.marketingLevel >= Config.MAX_MARKETING_LEVEL then return { ok = false, message = "Marketing maxed." } end
		local cost = getUpgradeCost(stall.marketingLevel, Config.MARKETING_LEVEL_COST_MULTIPLIER)
		if state.coins < cost then return { ok = false, message = "Not enough coins." } end
		setCoins(player, state.coins - cost)
		stall.marketingLevel += 1
		updateBillboard(stall)
		sendStatus(player, "Marketing upgraded.")
		return { ok = true, message = "Marketing upgraded." }

	elseif action == "upgradeQuality" then
		if stall.qualityLevel >= Config.MAX_QUALITY_LEVEL then return { ok = false, message = "Quality maxed." } end
		local cost = getUpgradeCost(stall.qualityLevel, Config.QUALITY_LEVEL_COST_MULTIPLIER)
		if state.coins < cost then return { ok = false, message = "Not enough coins." } end
		setCoins(player, state.coins - cost)
		stall.qualityLevel += 1
		updateBillboard(stall)
		sendStatus(player, "Quality upgraded.")
		return { ok = true, message = "Quality upgraded." }
	end

	return { ok = false, message = "Unknown action." }
end

task.spawn(function()
	while true do
		task.wait(Config.SHOPPER_TICK_SECONDS)

		if os.clock() - seasonChangedAt > Config.SEASON_LENGTH_SECONDS then
			activeSeasonIndex += 1
			if activeSeasonIndex > #seasonStates then activeSeasonIndex = 1 end
			seasonChangedAt = os.clock()
		end

		for _, stall in pairs(stalls) do
			if stall.owner and stall.stock > 0 then
				local state = playerStates[stall.owner]
				local p = getProductByIndex(stall.productIndex)
				if state then
					local seasonBonus = seasonStates[activeSeasonIndex].demandBonus
					local pricePressure = (stall.price - p.basePrice) / math.max(1, p.basePrice)
					local demandScore = p.baseDemand + (stall.marketingLevel * 0.08) + (stall.qualityLevel * 0.06) + seasonBonus - (pricePressure * 0.72) + math.random() * 0.26

					if demandScore > 0.68 then
						local unitsSold = math.min(stall.stock, math.max(1, math.floor(demandScore * 2)))
						local prestigeMultiplier = 1 + (state.prestigePoints * Config.PRESTIGE_COIN_BONUS_PER_POINT)
						local revenue = math.floor(unitsSold * stall.price * prestigeMultiplier)
						stall.stock -= unitsSold
						stall.salesCount += unitsSold
						state.totalEarnings += revenue
						setReputation(stall.owner, state.reputation + (0.03 * unitsSold))
						setCoins(stall.owner, state.coins + revenue)

						updateBillboard(stall)
						sendStatus(stall.owner, string.format("%d shoppers bought %d %s (+%d coins).", unitsSold, unitsSold, p.name, revenue))
					end
				end
			end
		end
	end
end)

Players.PlayerAdded:Connect(function(player)
	local saved = tryLoadPlayerData(player)

	local coins = Config.STARTING_COINS
	local totalEarnings = 0
	local reputation = Config.STARTING_REPUTATION
	local prestigePoints = 0
	local unlockedBoothTier = 1

	if saved then
		coins = tonumber(saved.coins) or coins
		totalEarnings = tonumber(saved.totalEarnings) or totalEarnings
		reputation = tonumber(saved.reputation) or reputation
		prestigePoints = tonumber(saved.prestigePoints) or prestigePoints
		unlockedBoothTier = tonumber(saved.unlockedBoothTier) or unlockedBoothTier
	end

	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	ls.Parent = player

	local c = Instance.new("IntValue")
	c.Name = "Coins"
	c.Value = math.floor(coins)
	c.Parent = ls

	local r = Instance.new("IntValue")
	r.Name = "Reputation"
	r.Value = math.floor(reputation)
	r.Parent = ls

	local p = Instance.new("IntValue")
	p.Name = "Prestige"
	p.Value = math.floor(prestigePoints)
	p.Parent = ls

	playerStates[player] = {
		coins = math.floor(coins),
		stallId = nil,
		totalEarnings = math.floor(totalEarnings),
		reputation = reputation,
		prestigePoints = math.floor(prestigePoints),
		unlockedBoothTier = math.floor(unlockedBoothTier),
	}

	sendStatus(player, "Welcome! Claim a Tier 1 stall and open Manage Stall.")
end)

Players.PlayerRemoving:Connect(function(player)
	local stall = getStallForPlayer(player)
	if stall then releaseStall(stall) end
	savePlayerData(player)
	playerStates[player] = nil
end)

game:BindToClose(function()
	for player, _ in pairs(playerStates) do
		savePlayerData(player)
	end
end)
