-- سكريبت: الماسح الشامل (Ultimate Part Scanner)
local player = game.Players.LocalPlayer
local mouse = player:GetMouse()

-- 1. إنشاء واجهة التحكم (نصف شاشة، قابلة للتحريك)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "UltimateScanner"
screenGui.Parent = player.PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 450, 0, 400)
frame.Position = UDim2.new(0.5, -225, 0.2, 0)
frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
frame.BackgroundTransparency = 0.1
frame.BorderSizePixel = 2
frame.BorderColor3 = Color3.fromRGB(255, 0, 0)
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

-- 2. منطقة عرض النتائج
local resultBox = Instance.new("TextBox")
resultBox.Size = UDim2.new(0, 430, 0, 300)
resultBox.Position = UDim2.new(0.5, -215, 0.1, 0)
resultBox.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
resultBox.TextColor3 = Color3.fromRGB(0, 255, 0)
resultBox.Text = "⚡ اضغط 'تشغيل' ثم المس أي Part"
resultBox.TextWrapped = true
resultBox.Font = Enum.Font.Code
resultBox.MultiLine = true
resultBox.ClearTextOnFocus = false
resultBox.Parent = frame

-- 3. زر تشغيل/إيقاف
local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0, 100, 0, 30)
toggleButton.Position = UDim2.new(0.05, 0, 0.85, 0)
toggleButton.Text = "▶ تشغيل"
toggleButton.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
toggleButton.TextColor3 = Color3.fromRGB(0, 0, 0)
toggleButton.Font = Enum.Font.GothamBold
toggleButton.Parent = frame

-- 4. زر نسخ الكل
local copyButton = Instance.new("TextButton")
copyButton.Size = UDim2.new(0, 100, 0, 30)
copyButton.Position = UDim2.new(0.55, 0, 0.85, 0)
copyButton.Text = "📋 نسخ الكل"
copyButton.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
copyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
copyButton.Font = Enum.Font.GothamBold
copyButton.Parent = frame

-- 5. وظيفة البحث عن الأكواد المتصلة (في كل مكان)
local function findConnectedScripts(part)
    local results = {}
    for _, script in ipairs(game:GetDescendants()) do
        if script:IsA("Script") or script:IsA("LocalScript") then
            local source = script.Source
            if source:find(part.Name) or source:find(part:GetFullName()) then
                table.insert(results, "\n📜 Script مرتبط: " .. script.Name .. " (المسار: " .. script:GetFullName() .. ")")
                table.insert(results, "```lua")
                table.insert(results, source)
                table.insert(results, "```")
            end
        end
    end
    return results
end

-- 6. وظيفة تحليل الـ Part (شاملة)
local function analyzePart(part)
    if not part:IsA("BasePart") then
        return "❌ هذا ليس Part (قطعة)"
    end
    
    local lines = {}
    lines[#lines+1] = "🔍 تحليل الـ Part: " .. part.Name
    lines[#lines+1] = "📍 المسار: " .. part:GetFullName()
    lines[#lines+1] = "🎨 اللون: " .. tostring(part.Color)
    lines[#lines+1] = "📏 الحجم: " .. tostring(part.Size)
    lines[#lines+1] = "🔩 المادة: " .. tostring(part.Material)
    lines[#lines+1] = "⚓ Anchored: " .. tostring(part.Anchored)
    lines[#lines+1] = "🚫 CanCollide: " .. tostring(part.CanCollide)
    lines[#lines+1] = "\n📦 المحتويات (الأبناء):"
    
    -- البحث داخل الـ Part نفسه
    local hasScripts = false
    for _, obj in ipairs(part:GetDescendants()) do
        if obj:IsA("Script") or obj:IsA("LocalScript") then
            hasScripts = true
            lines[#lines+1] = "\n📜 Script داخلي: " .. obj.Name
            lines[#lines+1] = "```lua"
            lines[#lines+1] = obj.Source
            lines[#lines+1] = "```"
        elseif obj:IsA("ClickDetector") then
            lines[#lines+1] = "\n🖱️ ClickDetector موجود"
        elseif obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            lines[#lines+1] = "\n📡 Remote: " .. obj.Name .. " (نوع: " .. obj.ClassName .. ")"
        elseif obj:IsA("IntValue") or obj:IsA("StringValue") or obj:IsA("NumberValue") then
            lines[#lines+1] = "\n🔢 Value: " .. obj.Name .. " = " .. tostring(obj.Value)
        end
    end
    
    if not hasScripts then
        lines[#lines+1] = "\n⚠️ لا توجد سكريبتات داخل هذا الـ Part"
    end
    
    -- البحث عن الأكواد المتصلة (في كل مكان)
    lines[#lines+1] = "\n🔗 البحث عن الأكواد المتصلة (في اللعبة كلها)..."
    local connected = findConnectedScripts(part)
    if #connected > 0 then
        lines[#lines+1] = table.concat(connected, "\n")
    else
        lines[#lines+1] = "⚠️ لا توجد سكريبتات متصلة بهذا الـ Part"
    end
    
    return table.concat(lines, "\n")
end

-- 7. منطق التشغيل
local active = false
local currentResult = ""

local function onPartClick(part)
    if active then
        currentResult = analyzePart(part)
        resultBox.Text = currentResult
    end
end

-- 8. ربط حدث الضغط (بالماوس أو باللمس)
mouse.Button1Down:Connect(function()
    local target = mouse.Target
    if target and target:IsA("BasePart") then
        onPartClick(target)
    end
end)

-- 9. زر التشغيل/الإيقاف
toggleButton.MouseButton1Click:Connect(function()
    active = not active
    if active then
        toggleButton.Text = "⏹ إيقاف"
        toggleButton.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
        resultBox.Text = "✅ المراقبة مفعلة. المس أي Part (قطعة) لتحليلها."
    else
        toggleButton.Text = "▶ تشغيل"
        toggleButton.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
        resultBox.Text = "⏹️ المراقبة متوقفة. اضغط 'تشغيل' للمسح."
    end
end)

-- 10. زر النسخ
copyButton.MouseButton1Click:Connect(function()
    if currentResult ~= "" then
        setclipboard(currentResult)
        resultBox.Text = resultBox.Text .. "\n\n📋 تم نسخ التحليل إلى الحافظة"
    else
        resultBox.Text = "⚠️ لا يوجد تحليل لنسخه. المس Part أولاً."
    end
end)

print("✅ الماسح الشامل يعمل - اضغط 'تشغيل' ثم المس أي Part")
