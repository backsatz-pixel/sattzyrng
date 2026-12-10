-- COLOR RNG PREDICTOR V1
-- Manual tracker: records six colors and estimates historical transitions.
-- This does NOT predict truly random outcomes or guarantee win rates.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("ColorRNGPredictor")
if old then old:Destroy() end

local colors = {
    {name="KUNING", color=Color3.fromRGB(235,190,20)},
    {name="MERAH",  color=Color3.fromRGB(230,55,55)},
    {name="BIRU",   color=Color3.fromRGB(45,120,240)},
    {name="UNGU",   color=Color3.fromRGB(160,70,220)},
    {name="ORANYE", color=Color3.fromRGB(245,125,30)},
    {name="HIJAU",  color=Color3.fromRGB(40,190,75)}
}

local history = {}
local gui = Instance.new("ScreenGui")
gui.Name = "ColorRNGPredictor"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(320, 440)
frame.Position = UDim2.new(0.5, -160, 0.5, -220)
frame.BackgroundColor3 = Color3.fromRGB(25,27,35)
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0,12)

local function makeLabel(text, y, h, color, parent)
    local obj = Instance.new("TextLabel")
    obj.Size = UDim2.new(1,-20,0,h)
    obj.Position = UDim2.fromOffset(10,y)
    obj.BackgroundTransparency = 1
    obj.Text = text
    obj.TextColor3 = color or Color3.new(1,1,1)
    obj.TextScaled = true
    obj.Font = Enum.Font.GothamBold
    obj.Parent = parent or frame
    return obj
end

makeLabel("COLOR RNG PREDICTOR V1", 8, 30)

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(28,28)
close.Position = UDim2.new(1,-36,0,8)
close.Text = "X"
close.TextColor3 = Color3.new(1,1,1)
close.BackgroundColor3 = Color3.fromRGB(190,45,45)
close.Parent = frame
close.MouseButton1Click:Connect(function() gui:Destroy() end)

makeLabel("PILIH WARNA YANG KELUAR SETIAP PUTARAN", 43, 28,
    Color3.fromRGB(190,200,215))

local status = makeLabel("Belum ada hasil", 178, 28,
    Color3.fromRGB(255,210,90))

makeLabel("FREKUENSI SETELAH WARNA TERAKHIR", 210, 25,
    Color3.fromRGB(190,200,215))

local resultLabels = {}
for i, item in ipairs(colors) do
    local btn = Instance.new("TextButton")
    local col = (i-1)%3
    local row = math.floor((i-1)/3)
    btn.Size = UDim2.fromOffset(94,40)
    btn.Position = UDim2.fromOffset(10+col*101,78+row*46)
    btn.BackgroundColor3 = item.color
    btn.Text = item.name
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.Parent = frame
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,7)

    local line = Instance.new("TextLabel")
    line.Size = UDim2.new(1,-20,0,23)
    line.Position = UDim2.fromOffset(10,238+(i-1)*27)
    line.BackgroundTransparency = 1
    line.TextXAlignment = Enum.TextXAlignment.Left
    line.TextColor3 = item.color
    line.TextScaled = true
    line.Font = Enum.Font.GothamBold
    line.Parent = frame
    resultLabels[i] = line

    btn.MouseButton1Click:Connect(function()
        table.insert(history, item.name)
        updateResults()
    end)
end

local function updateResults()
    local counts = {}
    for _, item in ipairs(colors) do counts[item.name] = 0 end

    local transitions = 0
    if #history >= 2 then
        local last = history[#history]
        for i = 1, #history - 1 do
            if history[i] == last then
                counts[history[i+1]] = counts[history[i+1]] + 1
                transitions = transitions + 1
            end
        end
        status.Text = "Terakhir: "..last.." | Sampel: "..transitions
    else
        status.Text = "Masukkan minimal 2 hasil"
    end

    for i, item in ipairs(colors) do
        if transitions > 0 then
            local pct = counts[item.name] / transitions * 100
            resultLabels[i].Text = item.name.."  -  "..string.format("%.1f%%",pct)
        else
            resultLabels[i].Text = item.name.."  -  menunggu data"
        end
    end
end

local reset = Instance.new("TextButton")
reset.Size = UDim2.new(1,-20,0,27)
reset.Position = UDim2.new(0,10,1,-34)
reset.Text = "RESET RIWAYAT"
reset.TextScaled = true
reset.Font = Enum.Font.GothamBold
reset.BackgroundColor3 = Color3.fromRGB(65,70,85)
reset.TextColor3 = Color3.new(1,1,1)
reset.Parent = frame
reset.MouseButton1Click:Connect(function()
    table.clear(history)
    updateResults()
end)

updateResults()
