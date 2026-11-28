local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Products = require(Shared:WaitForChild("Products"))

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")

local function ensureRemote(name, className)
	local remote = remotesFolder:FindFirstChild(name)
	if remote and remote.ClassName == className then
		return remote
	end
	if remote then
		remote:Destroy()
	end
	local instance = Instance.new(className)
	instance.Name = name
	instance.Parent = remotesFolder
	return instance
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
	fairGround.Size = Vector3.new(260, 2, 260)
	fairGround.Position = Vector3.new(0, -1, 0)
	fairGround.Material = Enum.Material.Snow
	fairGround.Color = Color3.fromRGB(242, 242, 255)
	fairGround.Parent = workspace
end

local playerStates = {}
local stalls = {}

local dataStore
pcall(function()
	dataStore = DataStoreService:GetDataStore("HolidayCraftFairTycoonV2")
end)

local seasonStates = {
	{ name = "Tree Lighting", demandBonus = 0.18 },
	{ name = "Cookie Contest", demandBonus = 0.12 },
	{ name = "Snow Parade", demandBonus = 0.08 },
	{ name = "Gift Rush", demandBonus = 0.24 },
}
local activeSeasonIndex = 1
local seasonChangedAt = os.clock()

local function getStockCapacity(level)
	return 8 + ((level - 1) * 5)
end

local function getUpgradeCost(level, multiplier)
	return level * multiplier
end

local function getStallForPlayer(player)
	local state = playerStates[player]
	if not state or not state.stallId then
		return nil
	end
	return stalls[state.stallId]
end

local function getProductSummary()
	local summary = {}
	for index, product in ipairs(Products) do
		table.insert(summary, {
			index = index,
			name = product.name,
			basePrice = product.basePrice,
			restockCost = product.restockCost,
		})
	end
	return summary
end

local function setCoins(player, amount)
	local state = playerStates[player]
	if not state then
		return
	end
	state.coins = math.max(0, math.floor(amount))
	local leaderstats = player:FindFirstChild("leaderstats")
	local coinValue = leaderstats and leaderstats:FindFirstChild("Coins")
	if coinValue then
		coinValue.Value = state.coins
	end
end

local function setReputation(player, amount)
	local leaderstats = player:FindFirstChild("leaderstats")
	local repValue = leaderstats and leaderstats:FindFirstChild("Reputation")
	if repValue then
		repValue.Value = amount
	end
end

local function updateBillboard(stall)
	local ownerName = "Available"
	if stall.owner then
		ownerName = stall.owner.DisplayName
	end
	local product = Products[stall.productIndex]
	local season = seasonStates[activeSeasonIndex]
	stall.label.Text = string.format(
		"Stall %d (%s)\nOwner: %s\nItem: %s\nPrice: %d\nStock: %d/%d\nMkt Lv.%d | Qual Lv.%d\nSeason: %s",
		stall.id,
		stall.themeName,
		ownerName,
		product.name,
		stall.price,
		stall.stock,
		stall.maxStock,
		stall.marketingLevel,
		stall.qualityLevel,
		season.name
	)
end

local function sendStatus(player, message, openManager)
	local state = playerStates[player]
	if not state then
		return
	end

	local season = seasonStates[activeSeasonIndex]
	local payload = {
		coins = state.coins,
		totalEarnings = state.totalEarnings,
		reputation = state.reputation,
		seasonName = season.name,
		seasonDemandBonus = season.demandBonus,
		message = message or "",
		openManager = openManager == true,
		products = getProductSummary(),
	}

	local stall = getStallForPlayer(player)
	if stall then
		local product = Products[stall.productIndex]
		payload.stallName = "Stall " .. stall.id
		payload.stallId = stall.id
		payload.productName = product.name
		payload.productIndex = stall.productIndex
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
	stall.productIndex = stall.defaultProductIndex
	stall.price = Products[stall.productIndex].basePrice
	stall.stock = 0
	stall.capacityLevel = 1
	stall.maxStock = getStockCapacity(1)
	stall.marketingLevel = 1
	stall.qualityLevel = 1
	stall.salesCount = 0
	updateBillboard(stall)
end

local function releaseStall(stall)
	if not stall.owner then
		return
	end
	local owner = stall.owner
	local state = playerStates[owner]
	if state then
		state.stallId = nil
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
		sendStatus(player, "You do not own this stall.")
		return nil
	end
	return stall
end

local function tryLoadPlayerData(player)
	if not dataStore then
		return nil
	end
	local ok, result = pcall(function()
		return dataStore:GetAsync("player_" .. player.UserId)
	end)
	if ok and type(result) == "table" then
		return result
	end
	return nil
end

local function savePlayerData(player)
	if not dataStore then
		return
	end
	local state = playerStates[player]
	if not state then
		return
	end
	local payload = {
		coins = state.coins,
		totalEarnings = state.totalEarnings,
		reputation = state.reputation,
	}
	pcall(function()
		dataStore:SetAsync("player_" .. player.UserId, payload)
	end)
end

local function buildStall(stallId, position, themeName, defaultProductIndex)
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
	roof.Color = Color3.fromRGB(220, 41, 64)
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
	billboard.Size = UDim2.fromOffset(260, 150)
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

	local title = Instance.new("TextLabel")
	title.Name = "ThemeLabel"
	title.BackgroundTransparency = 1
	title.Size = UDim2.fromOffset(250, 30)
	title.Position = UDim2.fromOffset(5, -30)
	title.Text = themeName
	title.TextColor3 = Color3.fromRGB(255, 213, 147)
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.Parent = billboard

	local function newPrompt(actionText)
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = actionText
		prompt.ObjectText = "Holiday Booth"
		prompt.HoldDuration = 0
		prompt.RequiresLineOfSight = false
		prompt.MaxActivationDistance = 10
		prompt.Parent = sign
		return prompt
	end

	local promptClaim = newPrompt("Claim Stall")
	local promptManage = newPrompt("Manage Stall")
	local promptLeave = newPrompt("Leave Stall")
	local promptBrowse = newPrompt("Browse Vendor")

	model.Parent = stallsFolder

	local stall = {
		id = stallId,
		model = model,
		label = label,
		owner = nil,
		themeName = themeName,
		defaultProductIndex = defaultProductIndex,
		productIndex = defaultProductIndex,
		price = Products[defaultProductIndex].basePrice,
		stock = 0,
		capacityLevel = 1,
		maxStock = getStockCapacity(1),
		marketingLevel = 1,
		qualityLevel = 1,
		salesCount = 0,
	}
	stalls[stallId] = stall
	updateBillboard(stall)

	promptClaim.Triggered:Connect(function(player)
		local state = playerStates[player]
		if not state then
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
			stall.price = Products[stall.productIndex].basePrice
			state.stallId = stall.id
			updateBillboard(stall)
		end

		sendStatus(player, "Stall claimed. Open Manage Stall to tune your business!", true)
	end)

	promptManage.Triggered:Connect(function(player)
		if stall.owner ~= player then
			sendStatus(player, "Only the owner can manage this stall.")
			return
		end
		sendStatus(player, "Management panel opened.", true)
	end)

	promptLeave.Triggered:Connect(function(player)
		if stall.owner ~= player then
			sendStatus(player, "You do not own this stall.")
			return
		end
		releaseStall(stall)
	end)

	promptBrowse.Triggered:Connect(function(player)
		if not stall.owner then
			sendStatus(player, "This stall is available for claiming.")
			return
		end
		if stall.owner == player then
			sendStatus(player, "That is your own stall.")
			return
		end

		local buyerState = playerStates[player]
		local sellerState = playerStates[stall.owner]
		if not buyerState or not sellerState then
			return
		end
		if stall.stock <= 0 then
			sendStatus(player, "This vendor is currently out of stock.")
			return
		end
		if buyerState.coins < stall.price then
			sendStatus(player, "Not enough coins to buy from this vendor.")
			return
		end

		setCoins(player, buyerState.coins - stall.price)
		setCoins(stall.owner, sellerState.coins + stall.price)
		stall.stock -= 1
		stall.salesCount += 1
		sellerState.totalEarnings += stall.price
		sellerState.reputation += 0.05
		setReputation(stall.owner, math.floor(sellerState.reputation))

		updateBillboard(stall)
		sendStatus(player, "Purchase complete! Enjoy your " .. Products[stall.productIndex].name .. ".")
		sendStatus(stall.owner, player.DisplayName .. " purchased from your stall.")
	end)
end

local function createMap()
	local themes = {
		"Candle Corner",
		"Cozy Knits",
		"Gingerbread Goods",
		"Ornament Art",
		"Snowglobe Studio",
		"Wreath Works",
	}

	for i = 1, Config.STALL_COUNT do
		local angle = ((i - 1) / Config.STALL_COUNT) * math.pi * 2
		local x = math.cos(angle) * Config.STALL_RADIUS
		local z = math.sin(angle) * Config.STALL_RADIUS
		local defaultProductIndex = ((i - 1) % #Products) + 1
		buildStall(i, Vector3.new(x, 3, z), themes[i] or ("Booth " .. i), defaultProductIndex)
	end

	local center = Instance.new("Part")
	center.Name = "FairPlaza"
	center.Anchored = true
	center.Size = Vector3.new(28, 1, 28)
	center.Position = Vector3.new(0, 0.5, 0)
	center.Material = Enum.Material.Brick
	center.Color = Color3.fromRGB(224, 214, 204)
	center.Parent = stallsFolder
end

createMap()

vendorActionRemote.OnServerInvoke = function(player, action, params)
	params = params or {}
	local stall = requireOwnership(player)
	if not stall then
		return { ok = false, message = "You need to claim a stall first." }
	end

	local state = playerStates[player]
	if not state then
		return { ok = false, message = "Player state unavailable." }
	end

	if action == "cycleProduct" then
		stall.productIndex += 1
		if stall.productIndex > #Products then
			stall.productIndex = 1
		end
		stall.price = Products[stall.productIndex].basePrice
		updateBillboard(stall)
		sendStatus(player, "Now selling " .. Products[stall.productIndex].name .. ".")
		return { ok = true, message = "Product changed." }

	elseif action == "setPrice" then
		local product = Products[stall.productIndex]
		local requestedPrice = tonumber(params.price)
		if not requestedPrice then
			return { ok = false, message = "Enter a valid numeric price." }
		end
		local minPrice = math.max(1, product.basePrice - Config.PRICE_DISCOUNT_CAP)
		local maxPrice = product.basePrice + Config.PRICE_BONUS_CAP
		requestedPrice = math.floor(requestedPrice)

		if requestedPrice < minPrice or requestedPrice > maxPrice then
			return { ok = false, message = string.format("Price must be between %d and %d.", minPrice, maxPrice) }
		end

		stall.price = requestedPrice
		updateBillboard(stall)
		sendStatus(player, "Price updated to " .. requestedPrice .. " coins.")
		return { ok = true, message = "Price updated." }

	elseif action == "restock" then
		if stall.stock >= stall.maxStock then
			return { ok = false, message = "Stock is already full." }
		end
		local product = Products[stall.productIndex]
		local units = math.min(Config.RESTOCK_BATCH, stall.maxStock - stall.stock)
		local totalCost = units * product.restockCost

		if state.coins < totalCost then
			return { ok = false, message = "Not enough coins to restock." }
		end

		setCoins(player, state.coins - totalCost)
		stall.stock += units
		updateBillboard(stall)
		sendStatus(player, string.format("Restocked %d units for %d coins.", units, totalCost))
		return { ok = true, message = "Restocked." }

	elseif action == "upgradeCapacity" then
		if stall.capacityLevel >= Config.MAX_STOCK_LEVEL then
			return { ok = false, message = "Capacity is already max level." }
		end

		local cost = getUpgradeCost(stall.capacityLevel, Config.STOCK_LEVEL_COST_MULTIPLIER)
		if state.coins < cost then
			return { ok = false, message = "Not enough coins for this upgrade." }
		end

		setCoins(player, state.coins - cost)
		stall.capacityLevel += 1
		stall.maxStock = getStockCapacity(stall.capacityLevel)
		updateBillboard(stall)
		sendStatus(player, "Capacity upgraded to level " .. stall.capacityLevel .. ".")
		return { ok = true, message = "Capacity upgraded." }

	elseif action == "upgradeMarketing" then
		if stall.marketingLevel >= Config.MAX_MARKETING_LEVEL then
			return { ok = false, message = "Marketing is already max level." }
		end

		local cost = getUpgradeCost(stall.marketingLevel, Config.MARKETING_LEVEL_COST_MULTIPLIER)
		if state.coins < cost then
			return { ok = false, message = "Not enough coins for this upgrade." }
		end

		setCoins(player, state.coins - cost)
		stall.marketingLevel += 1
		updateBillboard(stall)
		sendStatus(player, "Marketing upgraded to level " .. stall.marketingLevel .. ".")
		return { ok = true, message = "Marketing upgraded." }

	elseif action == "upgradeQuality" then
		if stall.qualityLevel >= Config.MAX_QUALITY_LEVEL then
			return { ok = false, message = "Product quality is already max level." }
		end

		local cost = getUpgradeCost(stall.qualityLevel, Config.QUALITY_LEVEL_COST_MULTIPLIER)
		if state.coins < cost then
			return { ok = false, message = "Not enough coins for this upgrade." }
		end

		setCoins(player, state.coins - cost)
		stall.qualityLevel += 1
		updateBillboard(stall)
		sendStatus(player, "Quality upgraded to level " .. stall.qualityLevel .. ".")
		return { ok = true, message = "Quality upgraded." }
	end

	return { ok = false, message = "Unknown action." }
end

task.spawn(function()
	while true do
		task.wait(Config.SHOPPER_TICK_SECONDS)

		if os.clock() - seasonChangedAt > Config.SEASON_LENGTH_SECONDS then
			activeSeasonIndex += 1
			if activeSeasonIndex > #seasonStates then
				activeSeasonIndex = 1
			end
			seasonChangedAt = os.clock()
		end

		for _, stall in pairs(stalls) do
			if stall.owner and stall.stock > 0 then
				local product = Products[stall.productIndex]
				local state = playerStates[stall.owner]

				if state then
					local seasonBonus = seasonStates[activeSeasonIndex].demandBonus
					local pricePressure = (stall.price - product.basePrice) / math.max(1, product.basePrice)
					local demandScore = product.baseDemand
						+ (stall.marketingLevel * 0.08)
						+ (stall.qualityLevel * 0.06)
						+ seasonBonus
						- (pricePressure * 0.72)
						+ math.random() * 0.26

					if demandScore > 0.68 then
						local unitsSold = math.min(stall.stock, math.max(1, math.floor(demandScore * 2)))
						local revenue = unitsSold * stall.price
						stall.stock -= unitsSold
						stall.salesCount += unitsSold
						state.totalEarnings += revenue
						state.reputation += (0.03 * unitsSold)
						setCoins(stall.owner, state.coins + revenue)
						setReputation(stall.owner, math.floor(state.reputation))

						updateBillboard(stall)
						sendStatus(stall.owner, string.format("%d shoppers bought %d %s for %d coins.", unitsSold, unitsSold, product.name, revenue))
					end
				end
			end
		end
	end
end)

Players.PlayerAdded:Connect(function(player)
	local loadedData = tryLoadPlayerData(player)
	local startingCoins = Config.STARTING_COINS
	local totalEarnings = 0
	local startingReputation = Config.STARTING_REPUTATION

	if loadedData then
		startingCoins = tonumber(loadedData.coins) or startingCoins
		totalEarnings = tonumber(loadedData.totalEarnings) or totalEarnings
		startingReputation = tonumber(loadedData.reputation) or startingReputation
	end

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local coinsValue = Instance.new("IntValue")
	coinsValue.Name = "Coins"
	coinsValue.Value = math.floor(startingCoins)
	coinsValue.Parent = leaderstats

	local reputationValue = Instance.new("IntValue")
	reputationValue.Name = "Reputation"
	reputationValue.Value = math.floor(startingReputation)
	reputationValue.Parent = leaderstats

	playerStates[player] = {
		coins = math.floor(startingCoins),
		stallId = nil,
		totalEarnings = math.floor(totalEarnings),
		reputation = startingReputation,
	}

	sendStatus(player, "Welcome to the craft fair! Claim a stall to begin.")
end)

Players.PlayerRemoving:Connect(function(player)
	local stall = getStallForPlayer(player)
	if stall then
		releaseStall(stall)
	end
	savePlayerData(player)
	playerStates[player] = nil
end)

game:BindToClose(function()
	for player, _ in pairs(playerStates) do
		savePlayerData(player)
	end
end)
