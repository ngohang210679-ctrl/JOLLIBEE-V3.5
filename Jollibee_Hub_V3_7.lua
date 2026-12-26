-- JOLLIBEE HUB V3 - Blox Fruits companion UI
-- UI-only companion interface. No Auto Farm, attacks, teleport exploits,
-- remote-event abuse, or game automation are included.
-- Supports a normal LocalScript parent and executor-style UI containers when available.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Prefer an executor-provided private UI container when present.
-- Fall back to CoreGui, then PlayerGui for ordinary Studio use.
local uiParent
if typeof(gethui) == "function" then
    local ok, result = pcall(gethui)
    if ok and result then uiParent = result end
end
if not uiParent then
    local ok, result = pcall(function()
        return game:GetService("CoreGui")
    end)
    if ok and result then uiParent = result end
end
if not uiParent then uiParent = playerGui end

local old = uiParent:FindFirstChild("JollibeeHubV36")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "JollibeeHubV36"
gui.ResetOnSpawn = false
gui.Parent = uiParent

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local red = Color3.fromRGB(220, 30, 45)
local dark = Color3.fromRGB(22, 22, 25)
local panel = Color3.fromRGB(31, 31, 36)
local white = Color3.fromRGB(245, 245, 245)
local muted = Color3.fromRGB(175, 175, 180)

local main = make("Frame", {
    Name = "Main", Size = UDim2.fromOffset(590, 390),
    Position = UDim2.new(0.5, -295, 0.5, -195),
    BackgroundColor3 = dark, BorderSizePixel = 0
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, main)
make("UIStroke", {Color = red, Thickness = 2}, main)

local top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = red,
    BorderSizePixel = 0
}, main)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, top)
make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 0),
    Size = UDim2.new(1, -100, 1, 0), Font = Enum.Font.GothamBold,
    Text = "🐝 JOLLIBEE HUB V3", TextColor3 = white,
    TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left
}, top)

local close = make("TextButton", {
    Size = UDim2.fromOffset(34, 30), Position = UDim2.new(1, -42, 0, 9),
    BackgroundColor3 = Color3.fromRGB(160, 15, 30), Text = "×",
    TextColor3 = white, TextSize = 24, Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
}, top)
make("UICorner", {CornerRadius = UDim.new(0, 7)}, close)

local sidebar = make("Frame", {
    Position = UDim2.fromOffset(12, 60), Size = UDim2.fromOffset(155, 316),
    BackgroundColor3 = panel, BorderSizePixel = 0
}, main)
make("UICorner", {CornerRadius = UDim.new(0, 9)}, sidebar)

local content = make("Frame", {
    Position = UDim2.fromOffset(178, 60), Size = UDim2.fromOffset(400, 316),
    BackgroundColor3 = panel, BorderSizePixel = 0
}, main)
make("UICorner", {CornerRadius = UDim.new(0, 9)}, content)

local pageTitle = make("TextLabel", {
    Position = UDim2.fromOffset(15, 10), Size = UDim2.new(1, -30, 0, 30),
    BackgroundTransparency = 1, Text = "Player Status", TextColor3 = white,
    Font = Enum.Font.GothamBold, TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left
}, content)

local pageBody = make("TextLabel", {
    Position = UDim2.fromOffset(15, 48), Size = UDim2.new(1, -30, 1, -60),
    BackgroundTransparency = 1, Text = "", TextColor3 = muted,
    Font = Enum.Font.Gotham, TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true
}, content)

local pages = {
    ["Player Status"] = "Live local information from your character and leaderstats.\n\nLevel: reading...\nBeli: reading...\nFragments: reading...\nHealth: reading...\n\nThis panel only reads values visible to your client.",
    ["Fruit Notes"] = "Fruit tracker\n\nFruit equipped: not available from standard player stats.\nUse this page as a personal note panel; it does not scan or manipulate game data.",
    ["Island Guide"] = "Island / Quest checklist\n\n• Choose the island that matches your level.\n• Read the NPC quest requirements in-game.\n• Save your own route notes here.\n\nNo automatic teleporting is performed.",
    ["Raid Timer"] = "Raid / Event timer\n\nUse the button below to start a local stopwatch.\nThis timer is only a reminder and does not detect server events.",
    ["Settings"] = "Interface settings\n\n• Drag the title bar to move the window.\n• Use the red button to hide or show the hub.\n• Close the window with ×."
}

local function readStat(name)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then return "—" end
    local value = leaderstats:FindFirstChild(name)
    return value and tostring(value.Value) or "—"
end

local function updateStatus()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local health = hum and (math.floor(hum.Health) .. " / " .. math.floor(hum.MaxHealth)) or "—"
    pageBody.Text = "Player: " .. player.Name ..
        "\nLevel: " .. readStat("Level") ..
        "\nBeli: " .. readStat("Beli") ..
        "\nFragments: " .. readStat("Fragments") ..
        "\nHealth: " .. health ..
        "\n\nValues depend on what the game exposes to the client."
end

local function showPage(name)
    pageTitle.Text = name
    pageBody.Text = pages[name] or ""
    local isRaidPage = (name == "Raid Timer")
    timerButton.Visible = isRaidPage
    timerLabel.Visible = isRaidPage
    if name == "Player Status" then updateStatus() end
end

local y = 12
for name in pairs(pages) do
    local button = make("TextButton", {
        Position = UDim2.fromOffset(9, y), Size = UDim2.new(1, -18, 0, 42),
        BackgroundColor3 = dark, Text = name, TextColor3 = white,
        Font = Enum.Font.GothamSemibold, TextSize = 13,
        BorderSizePixel = 0
    }, sidebar)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, button)
    button.MouseButton1Click:Connect(function() showPage(name) end)
    y = y + 49
end

local timerButton = make("TextButton", {
    Position = UDim2.new(0, 15, 1, -48), Size = UDim2.fromOffset(165, 32),
    BackgroundColor3 = red, Text = "START LOCAL TIMER",
    TextColor3 = white, Font = Enum.Font.GothamBold, TextSize = 11,
    BorderSizePixel = 0, Visible = false
}, content)
make("UICorner", {CornerRadius = UDim.new(0, 7)}, timerButton)

local timerLabel = make("TextLabel", {
    Position = UDim2.new(0, 190, 1, -48), Size = UDim2.fromOffset(180, 32),
    BackgroundTransparency = 1, Text = "00:00", TextColor3 = white,
    Font = Enum.Font.GothamBold, TextSize = 16, Visible = false
}, content)

local running, elapsed = false, 0
timerButton.MouseButton1Click:Connect(function()
    running = not running
    timerButton.Text = running and "PAUSE TIMER" or "RESUME TIMER"
end)

task.spawn(function()
    while gui.Parent do
        task.wait(1)
        if running then
            elapsed += 1
            timerLabel.Text = string.format("%02d:%02d", math.floor(elapsed / 60), elapsed % 60)
        end
        if pageTitle.Text == "Player Status" then updateStatus() end
    end
end)

local oldShow = make("TextButton", {
    Size = UDim2.fromOffset(48, 48), Position = UDim2.new(0, 18, 0.5, -24),
    BackgroundColor3 = red, Text = "J", TextColor3 = white,
    Font = Enum.Font.GothamBlack, TextSize = 24, Visible = false,
    BorderSizePixel = 0
}, gui)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, oldShow)

close.MouseButton1Click:Connect(function()
    main.Visible = false
    oldShow.Visible = true
end)
oldShow.MouseButton1Click:Connect(function()
    main.Visible = true
    oldShow.Visible = false
end)

local dragging, dragStart, startPos
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

showPage("Player Status")
