-- سكريبت: مراقب شامل (يسجل كل أكواد Lua)
local player = game.Players.LocalPlayer
local httpService = game:GetService("HttpService")

-- 1. إنشاء واجهة التحكم (نصف شاشة، قابلة للتحريك)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FullLoggerGUI"
screenGui.Parent = player.PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 450, 0, 400)
frame.Position = UDim2.new(0.5, -225, 0.2, 0)
frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
frame.BackgroundTransparency = 0.1
frame.BorderSizePixel = 2
frame.BorderColor3 = Color3.fromRGB(0, 255, 0)
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

-- 2. منطقة عرض الكود
local codeBox = Instance.new("TextBox")
codeBox.Size = UDim2.new(0, 430, 0, 300)
codeBox.Position = UDim2.new(0.5, -215, 0.1, 0)
codeBox.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
codeBox.TextColor3 = Color3.fromRGB(0, 255, 0)
codeBox.Text = "⚡ انتظر بدء المراقبة..."
codeBox.TextWrapped = true
codeBox.TextScaled = false
codeBox.Font = Enum.Font.Code
codeBox.ClearTextOnFocus = false
codeBox.MultiLine = true
codeBox.Parent = frame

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

-- 5. متغيرات التسجيل
local active = false
local logText = ""

-- 6. وظيفة إضافة سطر
local function addLog(line)
    logText = logText .. line .. "\n"
    codeBox.Text = logText
    codeBox.CursorPosition = #logText
end

-- 7. مراقبة استدعاءات الدوال (Hooking Functions)
local function hookFunctions()
    local mt = getrawmetatable(game)
    local oldIndex = mt.__index
    mt.__index = function(self, key)
        if type(self) == "table" and type(key) == "string" then
            addLog(string.format("📌 استدعاء: %s.%s", tostring(self), key))
        end
        return oldIndex(self, key)
    end
end

-- 8. مراقبة الأخطاء (Errors)
local function hookErrors()
    local oldWarn = warn
    warn = function(...)
        addLog("⚠️ تحذير: " .. table.concat({...}, " "))
        oldWarn(...)
    end
    
    local oldError = error
    error = function(msg, level)
        addLog("❌ خطأ: " .. tostring(msg))
        oldError(msg, level)
    end
end

-- 9. مراقبة الأحداث (Events)
local function hookEvents()
    local oldConnect = Instance.Connect
    Instance.Connect = function(self, event, callback)
        addLog(string.format("🔗 حدث مرتبط: %s.%s", self.ClassName, event))
        return oldConnect(self, event, callback)
    end
end

-- 10. مراقبة تغييرات المتغيرات (Global Variables)
local function hookGlobalVariables()
    local oldSet = table.insert
    table.insert = function(t, value)
        addLog(string.format("📝 إدراج في الجدول: %s", tostring(value)))
        return oldSet(t, value)
    end
end

-- 11. بدء المراقبة
local function startLogging()
    addLog("🚀 بدء المراقبة الشاملة...")
    hookFunctions()
    hookErrors()
    hookEvents()
    hookGlobalVariables()
    addLog("✅ المراقبة مفعلة (كل شيء مسجل)")
end

-- 12. إيقاف المراقبة (مسح السجل)
local function stopLogging()
    addLog("⏹️ إيقاف المراقبة")
    -- لا يمكن "فك" الـ Hooks بسهولة
end

-- 13. ربط الأزرار
local isLogging = false
toggleButton.MouseButton1Click:Connect(function()
    isLogging = not isLogging
    if isLogging then
        startLogging()
        toggleButton.Text = "⏹ إيقاف"
        toggleButton.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    else
        stopLogging()
        toggleButton.Text = "▶ تشغيل"
        toggleButton.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
    end
end)

copyButton.MouseButton1Click:Connect(function()
    setclipboard(logText)
    addLog("📋 تم نسخ الكود إلى الحافظة")
end)

print("✅ سكريبت المراقب الشامل يعمل - اضغط 'تشغيل' لبدء التسجيل")
