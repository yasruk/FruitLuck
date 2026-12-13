-- Fruit Luck v1.3 (Delta Executor Edition)
-- Fitur: cooldown timer manual, money tracker manual, gacha counter,
-- kalkulator budget, riwayat hasil, penanda buah sudah didapat & peringatan duplikat.
-- Catatan: murni alat bantu/pencatatan lokal; tidak mengubah saldo/gamepass,
-- tidak melewati cooldown, dan tidak mengirim RemoteEvent.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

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

	local localPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
	return localPlayer:WaitForChild("PlayerGui")
end

local parentTarget = getGuiParent()

for _, container in ipairs({ parentTarget, Players.LocalPlayer and Players.LocalPlayer:FindFirstChild("PlayerGui") }) do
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

local COMPACT_WIDTH = 340
local COMPACT_HEIGHT = 472
local HEADER_HEIGHT = 42

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.fromOffset(COMPACT_WIDTH, COMPACT_HEIGHT)
frame.Position = UDim2.new(0, 18, 0.5, -math.floor(COMPACT_HEIGHT / 2))
frame.BackgroundColor3 = Color3.fromRGB(25, 28, 38)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 11)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(90, 110, 155)
stroke.Thickness = 1
stroke.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -84, 0, HEADER_HEIGHT)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Text = "FRUIT LUCK"
title.TextColor3 = Color3.fromRGB(240, 245, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local contentHolder = Instance.new("Frame")
contentHolder.Name = "Content"
contentHolder.Size = UDim2.new(1, 0, 1, -HEADER_HEIGHT)
contentHolder.Position = UDim2.fromOffset(0, HEADER_HEIGHT)
contentHolder.BackgroundTransparency = 1
contentHolder.Parent = frame

local minimized = false
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.fromOffset(28, 28)
minimizeBtn.Position = UDim2.new(1, -68, 0, 7)
minimizeBtn.Text = "-"
minimizeBtn.TextSize = 19
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextColor3 = Color3.new(1, 1, 1)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(68, 95, 155)
minimizeBtn.Parent = frame
Instance.new("UICorner", minimizeBtn).CornerRadius = UDim.new(0, 7)

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(28, 28)
close.Position = UDim2.new(1, -36, 0, 7)
close.Text = "×"
close.TextSize = 20
close.Font = Enum.Font.GothamBold
close.TextColor3 = Color3.new(1, 1, 1)
close.BackgroundColor3 = Color3.fromRGB(170, 65, 75)
close.Parent = frame
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 7)
close.MouseButton1Click:Connect(function()
	gui:Destroy()
end)

minimizeBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	contentHolder.Visible = not minimized
	if minimized then
		frame.Size = UDim2.fromOffset(210, HEADER_HEIGHT)
		title.Text = "FRUIT LUCK"
		minimizeBtn.Text = "+"
	else
		frame.Size = UDim2.fromOffset(COMPACT_WIDTH, COMPACT_HEIGHT)
		minimizeBtn.Text = "-"
	end
end)

-- Drag window (mouse & touch)
local dragging, dragInput, dragStart, startPos
title.Active = true
title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = frame.Position
		dragInput = input

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				dragInput = nil
			end
		end)
	end
end)

title.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input == dragInput then
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

local function label(text, y, height)
	local obj = Instance.new("TextLabel")
	obj.Size = UDim2.new(1, -24, 0, height or 22)
	obj.Position = UDim2.fromOffset(12, y - HEADER_HEIGHT)
	obj.BackgroundTransparency = 1
	obj.Text = text
	obj.TextColor3 = Color3.fromRGB(215, 222, 238)
	obj.Font = Enum.Font.Gotham
	obj.TextSize = 12
	obj.TextXAlignment = Enum.TextXAlignment.Left
	obj.TextWrapped = true
	obj.Parent = contentHolder
	return obj
end

local function textbox(placeholder, y, width, x)
	local obj = Instance.new("TextBox")
	obj.Size = UDim2.fromOffset(width, 28)
	obj.Position = UDim2.fromOffset(x or 12, y - HEADER_HEIGHT)
	obj.BackgroundColor3 = Color3.fromRGB(42, 47, 62)
	obj.TextColor3 = Color3.new(1, 1, 1)
	obj.PlaceholderColor3 = Color3.fromRGB(155, 165, 185)
	obj.PlaceholderText = placeholder
	obj.Text = ""
	obj.ClearTextOnFocus = false
	obj.Font = Enum.Font.Gotham
	obj.TextSize = 12
	obj.Parent = contentHolder
	Instance.new("UICorner", obj).CornerRadius = UDim.new(0, 7)
	return obj
end

local function button(text, y, width, callback, x, bgColor)
	local obj = Instance.new("TextButton")
	obj.Size = UDim2.fromOffset(width, 28)
	obj.Position = UDim2.fromOffset(x or 12, y - HEADER_HEIGHT)
	obj.BackgroundColor3 = bgColor or Color3.fromRGB(68, 95, 155)
	obj.TextColor3 = Color3.new(1, 1, 1)
	obj.Text = text
	obj.Font = Enum.Font.GothamBold
	obj.TextSize = 11
	obj.Parent = contentHolder
	Instance.new("UICorner", obj).CornerRadius = UDim.new(0, 7)
	obj.MouseButton1Click:Connect(callback)
	return obj
end

local function numberFrom(box)
	local n = tonumber(box.Text)
	if not n or n < 0 then
		return nil
	end
	return n
end

-- 1. Cooldown timer manual
label("COOLDOWN TIMER (hitung mundur manual)", 48)
local cooldownInput = textbox("Durasi detik", 72, 120)
local cooldownStatus = label("Status: belum dimulai", 103)
local cooldownEnd = 0
button("MULAI TIMER", 127, 120, function()
	local seconds = numberFrom(cooldownInput)
	if seconds then
		cooldownEnd = os.clock() + math.floor(seconds)
		cooldownStatus.Text = "Status: timer berjalan..."
	else
		cooldownStatus.Text = "Masukkan durasi angka yang valid."
	end
end)
button("RESET", 127, 76, function()
	cooldownEnd = 0
	cooldownStatus.Text = "Status: belum dimulai"
end, 140)

-- 2. Money tracker manual
label("MONEY TRACKER (isi saldo manual)", 164)
local moneyInput = textbox("Saldo saat ini", 188, 140)
local moneyStatus = label("Saldo tercatat: belum diisi", 219)
button("SIMPAN SALDO", 243, 140, function()
	local amount = numberFrom(moneyInput)
	if amount then
		moneyStatus.Text = "Saldo tercatat: " .. string.format("%.0f", amount)
	else
		moneyStatus.Text = "Masukkan angka saldo yang valid."
	end
end)

-- 3. Gacha counter & budget
label("GACHA COUNTER & BUDGET", 279)
local costInput = textbox("Biaya/gacha", 303, 148)
local budgetInput = textbox("Total budget", 303, 148, 168)
local budgetStatus = label("Isi biaya dan budget untuk menghitung.", 334, 24)
button("HITUNG BUDGET", 360, 140, function()
	local cost, budget = numberFrom(costInput), numberFrom(budgetInput)
	if cost and budget and cost > 0 then
		budgetStatus.Text = "Maksimal gacha: " .. math.floor(budget / cost) .. " kali"
	else
		budgetStatus.Text = "Masukkan biaya dan budget yang valid."
	end
end)

-- 4. Riwayat sesi + penanda buah sudah didapat & peringatan duplikat
local count = 0
local history = {}
local collected = {}
local collectedOrder = {}

label("HASIL GACHA & STATUS KOLEKSI", 395)
local fruitInput = textbox("Nama buah / hasil", 418, 178)
local dupStatus = label("Sudah didapat: -", 450, 18)
dupStatus.TextSize = 11
local stats = label("Total: 0 | Riwayat: -", 468, 18)
stats.TextSize = 11

local function refresh()
	if cooldownEnd > 0 then
		local remaining = math.max(0, math.ceil(cooldownEnd - os.clock()))
		if remaining > 0 then
			cooldownStatus.Text = "Sisa cooldown: " .. remaining .. " detik"
		else
			cooldownStatus.Text = "Timer selesai (pengingat saja)."
			cooldownEnd = 0
		end
	end
	local recent = #history > 0 and table.concat(history, ", ") or "-"
	stats.Text = "Total: " .. count .. " | " .. recent
	local seenList = #collectedOrder > 0 and table.concat(collectedOrder, ", ") or "-"
	if not string.find(dupStatus.Text, "DUPLIKAT", 1, true) then
		dupStatus.Text = "Sudah didapat: " .. seenList
	end
end

button("TAMBAH", 418, 72, function()
	local rawFruit = fruitInput.Text:gsub("^%s+", ""):gsub("%s+$", "")
	if rawFruit == "" then
		return
	end
	local key = string.lower(rawFruit)
	count += 1
	table.insert(history, 1, rawFruit)
	if #history > 6 then
		table.remove(history)
	end

	if collected[key] then
		dupStatus.TextColor3 = Color3.fromRGB(255, 195, 90)
		dupStatus.Text = "DUPLIKAT: " .. rawFruit .. " sudah didapat!"
	else
		collected[key] = true
		table.insert(collectedOrder, rawFruit)
		dupStatus.TextColor3 = Color3.fromRGB(145, 225, 165)
		dupStatus.Text = "BARU: " .. rawFruit .. " ditandai sudah didapat."
	end

	fruitInput.Text = ""
	refresh()
end, 196)

button("RESET", 418, 56, function()
	count = 0
	history = {}
	collected = {}
	collectedOrder = {}
	dupStatus.TextColor3 = Color3.fromRGB(215, 222, 238)
	dupStatus.Text = "Sudah didapat: -"
	refresh()
end, 272, Color3.fromRGB(115, 72, 82))

task.spawn(function()
	while gui.Parent do
		refresh()
		task.wait(1)
	end
end)
