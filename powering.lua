-- سكريبت: صائد الأكواد (يسجل كل الأكواد المرتبطة بالأزرار)
local player = game.Players.LocalPlayer
local httpService = game:GetService("HttpService")

-- 1. إنشاء واجهة التحكم
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CodeHunterGUI"
screenGui.Parent = player.PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 400, 0, 300)
frame.Position = UDim2.new(0.5, -200, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
frame.BackgroundTransparency = 0.2
frame.BorderSizePixel = 2
frame.BorderColor3 = Color3.fromRGB(255, 0, 0)
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

-- 2. منطقة عرض الأكواد
local codeBox = Instance.new("TextBox")
codeBox.Size = UDim2.new(0, 380, 0, 220)
codeBox.Position = UDim2.new(0.5, -190, 0.1, 0)
codeBox.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
codeBox.TextColor3 = Color3.fromRGB(0, 255, 0)
codeBox.Text = "⚡ انتظر بدء المراقبة..."
codeBox.TextWrapped = true
codeBox.Font = Enum.Font.Code
codeBox.MultiLine = true
codeBox.Parent = frame

-- 3. زر تشغيل المراقبة
local startButton = Instance.new("TextButton")
startButton.Size = UDim2.new(0, 100, 0, 30)
startButton.Position = UDim2.new(0.05, 0, 0.85, 0)
startButton.Text = "▶ تشغيل"
startButton.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
startButton.TextColor3 = Color3.fromRGB(0, 0, 0)
startButton.Font = Enum.Font.GothamBold
startButton.Parent = frame

-- 4. زر نسخ الكل
local copyButton = Instance.new("TextButton")
copyButton.Size = UDim2.new(0, 100, 0, 30)
copyButton.Position = UDim2.new(0.55, 0, 0.85, 0)
copyButton.Text = "📋 نسخ الكل"
copyButton.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
copyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
copyButton.Font = Enum.Font.GothamBold
copyButton.Parent = frame

-- 5. متغيرات التخزين
local collectedCode = ""
local active = false

-- 6. وظيفة إضافة كود إلى السجل
local function addCode(code)
    collectedCode = collectedCode .. code .. "\n\n---\n\n"
    codeBox.Text = collectedCode
    codeBox.CursorPosition = #collectedCode
end

-- 7. البحث عن الأكواد داخل الزر (Script/LocalScript)
local function extractCodeFromButton(button)
    local codes = {}
    for _, obj in ipairs(button:GetDescendants()) do
        if obj:IsA("Script") or obj:IsA("LocalScript") then
            table.insert(codes, "-- Script: " .. obj.Name .. "\n" .. obj.Source)
        end
    end
    return codes
end

-- 8. مراقبة الأزرار (حتى التي تظهر وتختفي)
local function hookAllButtons()
    local function scanAndHook(container)
        for _, btn in ipairs(container:GetDescendants()) do
            if btn:IsA("TextButton") or btn:IsA("ImageButton") then
                if not btn.Hooked then
                    btn.Hooked = true
                    local oldClick = btn.Click
                    btn.Click = function(...)
                        if active then
                            local codes = extractCodeFromButton(btn)
                            if #codes > 0 then
                                addCode("🔘 زر: " .. btn.Name .. "\n" .. table.concat(codes, "\n\n"))
                            else
                                addCode("🔘 زر: " .. btn.Name .. " (لا توجد أكواد داخلية)")
                            end
                        end
                        return oldClick and oldClick(...)
                    end
                end
            end
        end
    end
    
    -- فحص واجهة المستخدم أولاً
    scanAndHook(player.PlayerGui)
    
    -- فحص الـ Workspace (للأزرار الموجودة في الخريطة)
    scanAndHook(workspace)
    
    -- مراقبة إضافة أزرار جديدة (مثل زر الاقتراب)
    player.PlayerGui.DescendantAdded:Connect(function(obj)
        if obj:IsA("TextButton") or obj:IsA("ImageButton") then
            scanAndHook(obj)
        end
    end)
    
    workspace.DescendantAdded:Connect(function(obj)
        if obj:IsA("TextButton") or obj:IsA("ImageButton") then
            scanAndHook(obj)
        end
    end)
end

-- 9. بدء المراقبة
local function startHunting()
    active = true
    addCode("🚀 بدء صيد الأكواد...")
    hookAllButtons()
    addCode("✅ المراقبة مفعلة (اضغط على أي زر لاستخراج أكواده)")
end

-- 10. إيقاف المراقبة
local function stopHunting()
    active = false
    addCode("⏹️ إيقاف المراقبة")
end

-- 11. ربط الأزرار
local isHunting = false
startButton.MouseButton1Click:Connect(function()
    isHunting = not isHunting
    if isHunting then
        startHunting()
        startButton.Text = "⏹ إيقاف"
        startButton.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    else
        stopHunting()
        startButton.Text = "▶ تشغيل"
        startButton.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
    end
end)

copyButton.MouseButton1Click:Connect(function()
    setclipboard(collectedCode)
    addCode("📋 تم نسخ الأكواد إلى الحافظة")
end)

print("✅ سكريبت صائد الأكواد يعمل - اضغط 'تشغيل' ثم اضغط على أي زر")
