local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Products = require(Shared:WaitForChild("Products"))

local STARTING_COINS = 200
local PRICE_STEP = 5
local MAX_PRICE_BONUS = 40
local RESTOCK_UNITS = 4

local stallsFolder = workspace:FindFirstChild("CraftFairStalls") or Instance.new("Folder")
stallsFolder.Name = "CraftFairStalls"
stallsFolder.Parent = workspace

local states = {}
local stalls = {}

local function leaderCoins(player)
	local ls = player:FindFirstChild("leaderstats")
	return ls and ls:FindFirstChild("Coins")
end

local function setCoins(player, amount)
	local state = states[player]
	if not state then return end
	state.coins = math.max(0, math.floor(amount))
	local cv = leaderCoins(player)
	if cv then cv.Value = state.coins end
end

local function updateSign(stall)
	local owner = stall.owner and stall.owner.DisplayName or "Available"
	local p = Products[stall.productIndex]
	stall.label.Text = ("Stall %d\nOwner: %s\nItem: %s\nPrice: %d\nStock: %d/%d")
		:format(stall.id, owner, p.name, stall.price, stall.stock, stall.maxStock)
end

local function ensurePlayerStall(player, stall)
	if stall.owner ~= player then return false end
	return true
end

local function claimStall(player, stall)
	local s = states[player]
	if not s then return end

	if stall.owner and stall.owner ~= player then return end

	if s.stall and s.stall ~= stall.id then
		local old = stalls[s.stall]
		old.owner = nil
		old.productIndex = 1
		old.price = Products[1].basePrice
		old.stock = 0
		updateSign(old)
	end

	stall.owner = player
	stall.productIndex = 1
	stall.price = Products[1].basePrice
	stall.stock = stall.maxStock
	s.stall = stall.id
	updateSign(stall)
end

local function cycleProduct(player, stall)
	if not ensurePlayerStall(player, stall) then return end
	stall.productIndex += 1
	if stall.productIndex > #Products then stall.productIndex = 1 end
	stall.price = Products[stall.productIndex].basePrice
	updateSign(stall)
end

local function adjustPrice(player, stall)
	if not ensurePlayerStall(player, stall) then return end
	local base = Products[stall.productIndex].basePrice
	stall.price += PRICE_STEP
	if stall.price > base + MAX_PRICE_BONUS then stall.price = base end
	updateSign(stall)
end

local function restock(player, stall)
	if not ensurePlayerStall(player, stall) then return end
	local state = states[player]
	if not state then return end
	if stall.stock >= stall.maxStock then return end

	local p = Products[stall.productIndex]
	local units = math.min(RESTOCK_UNITS, stall.maxStock - stall.stock)
	local cost = units * p.restockCost
	if state.coins < cost then return end

	setCoins(player, state.coins - cost)
	stall.stock += units
	updateSign(stall)
end

local function buyFromStall(buyer, stall)
	local bs = states[buyer]
	if not bs then return end
	if not stall.owner or stall.owner == buyer or stall.stock <= 0 then return end
	if bs.coins < stall.price then return end

	local seller = stall.owner
	local ss = states[seller]
	if not ss then return end

	setCoins(buyer, bs.coins - stall.price)
	setCoins(seller, ss.coins + stall.price)
	stall.stock -= 1
	updateSign(stall)
end

local function prompt(parent, action)
	local p = Instance.new("ProximityPrompt")
	p.ActionText = action
	p.ObjectText = "Holiday Booth"
	p.HoldDuration = 0
	p.MaxActivationDistance = 10
	p.RequiresLineOfSight = false
	p.Parent = parent
	return p
end

local function buildStall(id, pos)
	local m = Instance.new("Model")
	m.Name = "Stall_" .. id

	local base = Instance.new("Part")
	base.Anchored = true
	base.Size = Vector3.new(18, 1, 14)
	base.Position = pos
	base.Material = Enum.Material.WoodPlanks
	base.Color = Color3.fromRGB(181, 101, 29)
	base.Parent = m

	local sign = Instance.new("Part")
	sign.Anchored = true
	sign.Size = Vector3.new(8, 5, 1)
	sign.Position = pos + Vector3.new(0, 5, -6)
	sign.Material = Enum.Material.Wood
	sign.Color = Color3.fromRGB(126, 81, 48)
	sign.Parent = m

	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(240, 130)
	gui.StudsOffset = Vector3.new(0, 4, 0)
	gui.AlwaysOnTop = true
	gui.Parent = sign

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 0.25
	label.BackgroundColor3 = Color3.fromRGB(20,20,20)
	label.TextColor3 = Color3.fromRGB(255,240,214)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Parent = gui

	m.Parent = stallsFolder

	local stall = {
		id = id,
		owner = nil,
		productIndex = 1,
		price = Products[1].basePrice,
		stock = 0,
		maxStock = 12,
		label = label,
	}
	stalls[id] = stall
	updateSign(stall)

	prompt(sign, "Claim Stall").Triggered:Connect(function(plr) claimStall(plr, stall) end)
	prompt(sign, "Cycle Product").Triggered:Connect(function(plr) cycleProduct(plr, stall) end)
	prompt(sign, "Adjust Price").Triggered:Connect(function(plr) adjustPrice(plr, stall) end)
	prompt(sign, "Restock").Triggered:Connect(function(plr) restock(plr, stall) end)
	prompt(sign, "Browse Vendor").Triggered:Connect(function(plr) buyFromStall(plr, stall) end)
end

for i = 1, 6 do
	local a = ((i - 1) / 6) * math.pi * 2
	buildStall(i, Vector3.new(math.cos(a) * 60, 3, math.sin(a) * 60))
end

Players.PlayerAdded:Connect(function(player)
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	ls.Parent = player

	local c = Instance.new("IntValue")
	c.Name = "Coins"
	c.Value = STARTING_COINS
	c.Parent = ls

	states[player] = { coins = STARTING_COINS, stall = nil }
end)

Players.PlayerRemoving:Connect(function(player)
	local st = states[player]
	if st and st.stall then
		local stall = stalls[st.stall]
		if stall then
			stall.owner = nil
			stall.stock = 0
			stall.productIndex = 1
			stall.price = Products[1].basePrice
			updateSign(stall)
		end
	end
	states[player] = nil
end)
