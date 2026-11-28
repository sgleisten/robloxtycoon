local Players = game:GetService("Players")
local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "CraftFairHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(340, 90)
frame.Position = UDim2.fromOffset(16, 16)
frame.BackgroundColor3 = Color3.fromRGB(21, 21, 30)
frame.BackgroundTransparency = 0.2
frame.Parent = gui

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Size = UDim2.fromOffset(320, 70)
title.Position = UDim2.fromOffset(10, 10)
title.Font = Enum.Font.GothamBold
title.TextColor3 = Color3.fromRGB(255, 236, 186)
title.TextWrapped = true
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "Holiday Craft Fair Tycoon\nUse stall prompts to claim, set prices, and sell!"
title.Parent = frame
