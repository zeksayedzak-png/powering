-- سكريبت: مراقب شامل (يسجل كل شيء، ويعرض الكود)
local player = game.Players.LocalPlayer
local replicatedStorage = game:GetService("ReplicatedStorage")

-- 1. إنشاء واجهة التحكم (نصف شاشة، قابلة للتحريك)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LoggerGUI"
screenGui.Parent = player.PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 400, 0, 400)
frame.Position = UDim2.new(0.5, -200, 0.2, 0)
frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
frame.BackgroundTransparency = 0.1
frame.BorderSizePixel = 2
frame.BorderColor3 = Color3.fromRGB(0, 255, 0)
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

-- 2. منطقة عرض الكود (TextLabel أو TextBox)
local codeBox = Instance.new("TextBox")
codeBox.Size = UDim2.new(0, 380, 0, 300)
codeBox.Position = UDim2.new(0.5, -190, 0.1, 0)
codeBox.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
codeBox.TextColor3 = Color3.fromRGB(0, 255, 0)
codeBox.Text = "⚡ انتظر بدء المراقبة..."
codeBox.TextWrapped = true
codeBox.TextScaled = false
codeBox.Font = Enum.Font.Code
codeBox.ClearTextOnFocus = false
codeBox.MultiLine = true
codeBox.Parent = frame

-- 3. زر تشغيل/إيقاف المراقبة
local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0, 100, 0, 30)
toggleButton.Position = UDim2.new(0.05, 0, 0.85, 0)
toggleButton.Text = "▶ تشغيل"
toggleButton.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
toggleButton.TextColor3 = Color3.fromRGB(0, 0, 0)
toggleButton.Font = Enum.Font.GothamBold
toggleButton.Parent = frame

-- 4. زر نسخ الكود بالكامل
local copyButton = Instance.new("TextButton")
copyButton.Size = UDim2.new(0, 100, 0, 30)
copyButton.Position = UDim2.new(0.55, 0, 0.85, 0)
copyButton.Text = "📋 نسخ الكل"
copyButton.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
copyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
copyButton.Font = Enum.Font.GothamBold
copyButton.Parent = frame

-- 5. متغيرات المراقبة
local active = false
local logText = ""

-- 6. وظيفة إضافة سطر إلى سجل الكود
local function addLog(line)
    logText = logText .. line .. "\n"
    codeBox.Text = logText
    -- التمرير إلى الأسفل (تلقائياً)
    codeBox.CursorPosition = #logText
end

-- 7. مراقبة الـ Remotes (RemoteEvents و RemoteFunctions)
local function hookRemotes()
    for _, obj in ipairs(replicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") then
            local oldFire = obj.FireServer
            obj.FireServer = function(self, ...)
                local args = {...}
                addLog(string.format("RemoteEvent:FireServer('%s', %s)", obj.Name, game:GetService("HttpService"):JSONEncode(args)))
                return oldFire(self, unpack(args))
            end
        elseif obj:IsA("RemoteFunction") then
            local oldInvoke = obj.InvokeServer
            obj.InvokeServer = function(self, ...)
                local args = {...}
                addLog(string.format("RemoteFunction:InvokeServer('%s', %s)", obj.Name, game:GetService("HttpService"):JSONEncode(args)))
                return oldInvoke(self, unpack(args))
            end
        end
    end
end

-- 8. مراقبة الأزرار (TextButton)
local function hookButtons(container)
    for _, btn in ipairs(container:GetDescendants()) do
        if btn:IsA("TextButton") then
            local oldClick = btn.Click
            btn.Click = function(...)
                addLog(string.format("TextButton:Click('%s', '%s')", btn.Name, btn.Text))
                return oldClick(...)
            end
        end
    end
end

-- 9. مراقبة التغييرات في المتغيرات العامة (اختياري، قد يسبب بطئاً)
local function watchGlobalVariables()
    local mt = getrawmetatable(game)
    local oldIndex = mt.__index
    mt.__index = function(self, key)
        addLog(string.format("Global:Read('%s')", key))
        return oldIndex(self, key)
    end
end

-- 10. بدء المراقبة
local function startLogging()
    addLog("🚀 بدء المراقبة...")
    hookRemotes()
    hookButtons(player.PlayerGui)
    -- watchGlobalVariables() -- (اختياري، قد يسبب بطئاً)
    addLog("✅ المراقبة مفعلة")
end

-- 11. إيقاف المراقبة (إعادة ضبط السجل)
local function stopLogging()
    addLog("⏹️ إيقاف المراقبة")
    -- لا يمكن "فك" الـ Hooks بسهولة، لذا سنعيد تعيين السجل فقط
end

-- 12. ربط الأزرار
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
    setclipboard(logText)  -- نسخ النص بالكامل إلى الحافظة
    addLog("📋 تم نسخ الكود إلى الحافظة")
end)

print("✅ سكريبت المراقب الشامل يعمل - اضغط 'تشغيل' لبدء التسجيل")
