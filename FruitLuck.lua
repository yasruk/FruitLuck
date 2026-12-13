-- Fruit Luck v1.5 (Auto-Tracker Toggle Card - Delta Executor Edition)
-- Gaya kartu toggle ringkas yang bisa digeser & dikecilkan.
-- Fitur otomatis sisi klien:
-- 1) Luck Log Mode: otomatis mendeteksi item/buah baru di Backpack & Character,
--    menandai status sudah didapat / duplikat, serta menghitung jumlah gacha.
-- 2) Cooldown Reminder: otomatis memulai hitung mundur 60 detik saat terdeteksi
--    ada item baru masuk ke Backpack/Character (ketika toggle aktif).
-- 3) Session Spend Tracker: otomatis membaca saldo dari leaderstats/GUI jika
--    tersedia dan menghitung selisih pengeluaran sesi secara otomatis.
-- Catatan: murni alat bantu/pencatatan lokal; tidak mengubah saldo/uang,
-- tidak melewati cooldown server, dan tidak mengubah luck/RNG game.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()

local function getGuiParent()
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then
			return hui
		end
	end

	local okCore, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCore and coreGui then
		local testOk = pcall(function()
			local probe = Instance.new("Folder")
			probe.Name = "_FL_Probe"
			probe.Parent = coreGui
			probe:Destroy()
		end)
		if testOk then
			return coreGui
		end
	end

	return player:WaitForChild("PlayerGui")
end

local parentTarget = getGuiParent()

for _, container in ipairs({ parentTarget, player:FindFirstChild("PlayerGui") }) do
	if container then
		local old = container:FindFirstChild("FruitLuck")
		if old then
			old:Destroy()
		end
	end
end

local gui = Instance.new("ScreenGui")
gui.Name = "FruitLuck"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parentTarget

local CARD_WIDTH = 316
local CARD_HEIGHT = 278
local HEADER_HEIGHT = 44

local card = Instance.new("Frame")
card.Name = "MainCard"
card.Size = UDim2.fromOffset(CARD_WIDTH, CARD_HEIGHT)
card.Position = UDim2.new(0.5, -math.floor(CARD_WIDTH / 2), 0.5, -math.floor(CARD_HEIGHT / 2))
card.BackgroundColor3 = Color3.fromRGB(28, 30, 44)
card.BorderSizePixel = 0
card.Parent = gui
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

local cardStroke = Instance.new("UIStroke")
cardStroke.Color = Color3.fromRGB(78, 84, 115)
cardStroke.Thickness = 1
cardStroke.Parent = card

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, -78, 0, HEADER_HEIGHT)
header.Position = UDim2.fromOffset(14, 0)
header.BackgroundTransparency = 1
header.Text = "✨ Fruit Luck Auto"
header.TextColor3 = Color3.fromRGB(242, 245, 255)
header.Font = Enum.Font.GothamBold
header.TextSize = 15
header.TextXAlignment = Enum.TextXAlignment.Left
header.Active = true
header.Parent = card

local minimized = false
local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(26, 26)
minBtn.Position = UDim2.new(1, -64, 0, 9)
minBtn.Text = "-"
minBtn.TextSize = 16
minBtn.Font = Enum.Font.GothamBold
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.BackgroundColor3 = Color3.fromRGB(62, 68, 96)
minBtn.Parent = card
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 7)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(26, 26)
closeBtn.Position = UDim2.new(1, -34, 0, 9)
closeBtn.Text = "×"
closeBtn.TextSize = 18
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.BackgroundColor3 = Color3.fromRGB(165, 62, 74)
closeBtn.Parent = card
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 7)
closeBtn.MouseButton1Click:Connect(function()
	gui:Destroy()
end)

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -24, 1, -(HEADER_HEIGHT + 10))
body.Position = UDim2.fromOffset(12, HEADER_HEIGHT + 2)
body.BackgroundTransparency = 1
body.Parent = card

minBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	body.Visible = not minimized
	if minimized then
		card.Size = UDim2.fromOffset(220, HEADER_HEIGHT)
		minBtn.Text = "+"
	else
		card.Size = UDim2.fromOffset(CARD_WIDTH, CARD_HEIGHT)
		minBtn.Text = "-"
	end
end)

-- Drag kartu (mouse & touch)
local dragging, dragInput, dragStart, startPos
header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = card.Position
		dragInput = input

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				dragInput = nil
			end
		end)
	end
end)

header.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input == dragInput then
		local delta = input.Position - dragStart
		card.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

local function createToggleRow(iconText, titleText, yPos, defaultState, onChanged)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 44)
	row.Position = UDim2.fromOffset(0, yPos)
	row.BackgroundColor3 = Color3.fromRGB(39, 42, 60)
	row.BorderSizePixel = 0
	row.Parent = body
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 9)

	local rowStroke = Instance.new("UIStroke")
	rowStroke.Color = Color3.fromRGB(64, 69, 96)
	rowStroke.Thickness = 1
	rowStroke.Parent = row

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -68, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = iconText .. "  " .. titleText
	lbl.TextColor3 = Color3.fromRGB(232, 236, 248)
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local pill = Instance.new("TextButton")
	pill.Size = UDim2.fromOffset(44, 24)
	pill.Position = UDim2.new(1, -54, 0.5, -12)
	pill.Text = ""
	pill.AutoButtonColor = false
	pill.Parent = row
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(18, 18)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.Parent = pill
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local state = defaultState == true

	local function renderToggle()
		if state then
			pill.BackgroundColor3 = Color3.fromRGB(54, 196, 86)
			knob.Position = UDim2.fromOffset(23, 3)
		else
			pill.BackgroundColor3 = Color3.fromRGB(92, 97, 118)
			knob.Position = UDim2.fromOffset(3, 3)
		end
	end

	renderToggle()

	pill.MouseButton1Click:Connect(function()
		state = not state
		renderToggle()
		if onChanged then
			onChanged(state)
		end
	end)

	return row, function()
		return state
	end
end

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, 0, 0, 28)
statusLbl.Position = UDim2.fromOffset(0, 144)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "Auto mode aktif: memantau item & saldo otomatis."
statusLbl.TextColor3 = Color3.fromRGB(168, 176, 202)
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 11
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.TextWrapped = true
statusLbl.Parent = body

local logLbl = Instance.new("TextLabel")
logLbl.Size = UDim2.new(1, 0, 0, 34)
logLbl.Position = UDim2.fromOffset(0, 176)
logLbl.BackgroundTransparency = 1
logLbl.Text = "Total: 0 | Koleksi: -"
logLbl.TextColor3 = Color3.fromRGB(215, 222, 238)
logLbl.Font = Enum.Font.Gotham
logLbl.TextSize = 11
logLbl.TextXAlignment = Enum.TextXAlignment.Left
logLbl.TextWrapped = true
logLbl.Parent = body

local autoLogEnabled = true
local autoTimerEnabled = true
local autoSpendEnabled = true

local timerRunning = false
local timerEnd = 0

local totalCount = 0
local collectedSet = {}
local collectedList = {}
local knownTools = {}

local function getCurrentMoney()
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		for _, v in ipairs(ls:GetChildren()) do
			if v:IsA("NumberValue") or v:IsA("IntValue") then
				local n = string.lower(v.Name)
				if string.find(n, "beli", 1, true) or string.find(n, "money", 1, true) or string.find(n, "cash", 1, true) or string.find(n, "coin", 1, true) then
					return v.Value
				end
			end
		end
		local firstVal = ls:FindFirstChildOfClass("IntValue") or ls:FindFirstChildOfClass("NumberValue")
		if firstVal then
			return firstVal.Value
		end
	end
	return nil
end

local startMoney = getCurrentMoney()
local lastMoney = startMoney
local spentTotal = 0

local function refreshCollectionText()
	local seenStr = #collectedList > 0 and table.concat(collectedList, ", ") or "-"
	local spendStr = ""
	if autoSpendEnabled then
		local curMoney = getCurrentMoney()
		if curMoney and lastMoney then
			if curMoney < lastMoney then
				spentTotal += (lastMoney - curMoney)
			end
			lastMoney = curMoney
			spendStr = " | Terpakai: " .. tostring(spentTotal)
		end
	end
	logLbl.Text = "Total: " .. tostring(totalCount) .. spendStr .. " | Koleksi: " .. seenStr
end

local function handleDetectedTool(tool)
	if not tool or not tool:IsA("Tool") then
		return
	end
	if knownTools[tool] then
		return
	end
	knownTools[tool] = true

	if not autoLogEnabled then
		return
	end

	local name = tool.Name
	if not name or name == "" then
		return
	end

	local key = string.lower(name)
	totalCount += 1

	if collectedSet[key] then
		statusLbl.TextColor3 = Color3.fromRGB(255, 195, 90)
		statusLbl.Text = "Auto-Detect: DUPLIKAT '" .. name .. "' terdeteksi!"
	else
		collectedSet[key] = true
		table.insert(collectedList, name)
		statusLbl.TextColor3 = Color3.fromRGB(145, 225, 165)
		statusLbl.Text = "Auto-Detect: BARU '" .. name .. "' tercatat!"
	end

	if autoTimerEnabled then
		timerRunning = true
		timerEnd = os.clock() + 60
	end

	refreshCollectionText()
end

local function hookContainer(container)
	if not container then
		return
	end
	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("Tool") then
			knownTools[child] = true
		end
	end
	container.ChildAdded:Connect(function(child)
		if child:IsA("Tool") then
			handleDetectedTool(child)
		end
	end)
end

local backpack = player:FindFirstChildOfClass("Backpack") or player:WaitForChild("Backpack", 10)
hookContainer(backpack)

if player.Character then
	hookContainer(player.Character)
end
player.CharacterAdded:Connect(function(char)
	hookContainer(char)
end)

createToggleRow("✳", "Auto Fruit Log", 0, true, function(isOn)
	autoLogEnabled = isOn
	statusLbl.TextColor3 = Color3.fromRGB(168, 176, 202)
	statusLbl.Text = isOn and "Auto Fruit Log: ON (otomatis catat item baru)" or "Auto Fruit Log: OFF (deteksi item dijeda)"
end)

createToggleRow("⏰", "Auto Cooldown (60s)", 48, true, function(isOn)
	autoTimerEnabled = isOn
	if not isOn then
		timerRunning = false
		timerEnd = 0
	end
	statusLbl.TextColor3 = Color3.fromRGB(168, 176, 202)
	statusLbl.Text = isOn and "Auto Cooldown: ON (mulai 60s saat item masuk)" or "Auto Cooldown: OFF"
end)

createToggleRow("💰", "Auto Spend Track", 96, true, function(isOn)
	autoSpendEnabled = isOn
	lastMoney = getCurrentMoney()
	statusLbl.TextColor3 = Color3.fromRGB(168, 176, 202)
	statusLbl.Text = isOn and "Auto Spend Track: ON (pantau saldo otomatis)" or "Auto Spend Track: OFF"
	refreshCollectionText()
end)

task.spawn(function()
	while gui.Parent do
		if timerRunning and timerEnd > 0 then
			local rem = math.max(0, math.ceil(timerEnd - os.clock()))
			if rem > 0 then
				statusLbl.TextColor3 = Color3.fromRGB(185, 205, 255)
				statusLbl.Text = "Auto Cooldown: sisa " .. rem .. " detik"
			else
				timerRunning = false
				timerEnd = 0
				statusLbl.TextColor3 = Color3.fromRGB(145, 225, 165)
				statusLbl.Text = "Auto Cooldown: waktu 60s selesai!"
			end
		end
		refreshCollectionText()
		task.wait(1)
	end
end)
