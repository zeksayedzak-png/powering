-- 🧠 SMART GAMEPASS ANALYZER v1.0
-- loadstring(game:HttpGet(""))()

while not game:IsLoaded() do wait() end

local Players = game.Players
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local localPlayer = Players.LocalPlayer

-- ============================================
-- 🧠 INTELLIGENCE CORE
-- ============================================
local GamepassAI = {
    targetId = nil,
    isAnalyzing = false,
    detectedSystem = nil,
    attackMethod = nil,
    
    -- اكتشاف نظام البيع
    detectPurchaseSystem = function(self)
        print("🔍 Analyzing game purchase system...")
        
        local systems = {
            {
                name = "Direct Purchase",
                confidence = 0,
                indicators = {"PromptProductPurchase", "MarketplaceService"},
                method = "direct"
            },
            {
                name = "RemoteEvent Purchase", 
                confidence = 0,
                indicators = {"BuyRemote", "PurchaseEvent", "GamepassRemote"},
                method = "remote"
            },
            {
                name = "HTTP Webhook",
                confidence = 0,
                indicators = {"HttpService", "Webhook", "API"},
                method = "http"
            },
            {
                name = "DataStore Based",
                confidence = 0,
                indicators = {"DataStore", "PurchaseRecord", "Ownership"},
                method = "datastore"
            }
        }
        
        -- تحليل الكود الموجود
        for _, script in pairs(game:GetDescendants()) do
            if script:IsA("Script") or script:IsA("LocalScript") then
                local source = script.Source:lower()
                
                for _, system in pairs(systems) do
                    for _, indicator in ipairs(system.indicators) do
                        if source:find(indicator:lower()) then
                            system.confidence = system.confidence + 1
                        end
                    end
                end
            end
        end
        
        -- تحليل RemoteEvents
        local purchaseRemotes = {}
        for _, remote in pairs(ReplicatedStorage:GetDescendants()) do
            if remote:IsA("RemoteEvent") then
                local name = remote.Name:lower()
                if name:find("buy") or name:find("purchase") or name:find("gamepass") then
                    table.insert(purchaseRemotes, remote)
                    systems[2].confidence = systems[2].confidence + 2
                end
            end
        end
        
        -- اختيار النظام الأكثر احتمالاً
        table.sort(systems, function(a, b)
            return a.confidence > b.confidence
        end)
        
        self.detectedSystem = systems[1]
        print("✅ Detected system: " .. self.detectedSystem.name .. " (confidence: " .. self.detectedSystem.confidence .. ")")
        
        return systems[1]
    end,
    
    -- اختيار طريقة الهجوم المناسبة
    selectAttackMethod = function(self, systemType)
        local methods = {
            direct = {
                name = "Direct Prompt Spam",
                execute = function(gamepassId)
                    print("⚡ Executing: Direct Prompt Spam")
                    
                    -- إرسال طلبات شراء متعددة
                    for i = 1, 3 do
                        pcall(function()
                            MarketplaceService:PromptProductPurchase(localPlayer, gamepassId)
                            print("   Prompt " .. i .. " sent")
                        end)
                        wait(0.3)
                    end
                    
                    return "Direct prompts sent"
                end
            },
            
            remote = {
                name = "Remote Event Injection",
                execute = function(gamepassId)
                    print("⚡ Executing: Remote Event Injection")
                    
                    local injected = 0
                    for _, remote in pairs(ReplicatedStorage:GetDescendants()) do
                        if remote:IsA("RemoteEvent") then
                            local name = remote.Name:lower()
                            if name:find("buy") or name:find("purchase") or name:find("gamepass") then
                                -- محاولات مختلفة
                                local attempts = {
                                    {gamepassId = gamepassId, purchased = true},
                                    {id = gamepassId, status = "completed"},
                                    gamepassId
                                }
                                
                                for _, payload in ipairs(attempts) do
                                    pcall(function()
                                        remote:FireServer(payload)
                                        injected = injected + 1
                                        print("   Injected into: " .. remote.Name)
                                    end)
                                    wait(0.1)
                                end
                            end
                        end
                    end
                    
                    return "Remote injections: " .. injected
                end
            },
            
            datastore = {
                name = "DataStore Manipulation",
                execute = function(gamepassId)
                    print("⚡ Executing: DataStore Simulation")
                    
                    -- البحث عن RemoteEvents خاصة بالبيانات
                    for _, remote in pairs(game:GetDescendants()) do
                        if remote:IsA("RemoteEvent") then
                            local name = remote.Name:lower()
                            if name:find("data") or name:find("save") or name:find("store") then
                                local fakeData = {
                                    gamepasses = {[tostring(gamepassId)] = true},
                                    purchased = os.time(),
                                    receipt = "FAKE_" .. gamepassId
                                }
                                
                                pcall(function()
                                    remote:FireServer("update_gamepasses", fakeData)
                                    print("   DataStore update sent")
                                end)
                            end
                        end
                    end
                    
                    return "DataStore manipulation attempted"
                end
            },
            
            http = {
                name = "Webhook Spoofing",
                execute = function(gamepassId)
                    print("⚡ Executing: Webhook Spoofing")
                    
                    -- محاكاة طلبات HTTP
                    for _, remote in pairs(game:GetDescendants()) do
                        if remote:IsA("RemoteEvent") then
                            local payload = {
                                type = "purchase_webhook",
                                gamepass_id = gamepassId,
                                player_id = localPlayer.UserId,
                                timestamp = os.time(),
                                signature = "SIMULATED_WEBHOOK"
                            }
                            
                            pcall(function()
                                remote:FireServer(payload)
                                print("   Webhook simulated")
                            end)
                        end
                    end
                    
                    return "Webhook spoofing completed"
                end
            }
        }
        
        self.attackMethod = methods[systemType] or methods.remote
        return self.attackMethod
    end,
    
    -- التنفيذ الذكي
    executeSmartAttack = function(self, gamepassId)
        if self.isAnalyzing then return "Already analyzing" end
        
        self.isAnalyzing = true
        self.targetId = gamepassId
        
        print("\n" .. string.rep("=", 50))
        print("🧠 SMART ATTACK INITIATED")
        print("🎯 Target: " .. gamepassId)
        print(string.rep("=", 50))
        
        -- 1. اكتشاف النظام
        local system = self:detectPurchaseSystem()
        
        -- 2. اختيار الطريقة
        local method = self:selectAttackMethod(system.method)
        print("🎯 Selected method: " .. method.name)
        
        -- 3. التنفيذ
        local result = method.execute(gamepassId)
        
        -- 4. محاولات احتياطية
        task.spawn(function()
            wait(1)
            
            -- إذا النظام الأساسي فشل، جرب طرق أخرى
            print("🔄 Trying alternative methods...")
            
            local alternativeMethods = {"remote", "datastore", "direct"}
            for _, altMethod in ipairs(alternativeMethods) do
                if altMethod ~= system.method then
                    wait(0.5)
                    methods[altMethod].execute(gamepassId)
                end
            end
        end)
        
        self.isAnalyzing = false
        return "✅ Smart attack completed: " .. result
    end
}

-- ============================================
-- 📱 SMART MOBILE INTERFACE
-- ============================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "GamepassAI"
screenGui.ResetOnSpawn = false
screenGui.Parent = localPlayer.PlayerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0.9, 0, 0.35, 0)
mainFrame.Position = UDim2.new(0.05, 0, 0.1, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(40, 45, 50)
mainFrame.BackgroundTransparency = 0.1

local title = Instance.new("TextLabel")
title.Text = "🧠 SMART GAMEPASS AI"
title.Size = UDim2.new(1, 0, 0.15, 0)
title.BackgroundColor3 = Color3.fromRGB(30, 35, 40)
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.SourceSansBold

local idInput = Instance.new("TextBox")
idInput.PlaceholderText = "Enter Gamepass ID"
idInput.Size = UDim2.new(0.8, 0, 0.15, 0)
idInput.Position = UDim2.new(0.1, 0, 0.2, 0)
idInput.BackgroundColor3 = Color3.fromRGB(50, 55, 60)
idInput.TextColor3 = Color3.new(1, 1, 1)

local analyzeBtn = Instance.new("TextButton")
analyzeBtn.Text = "🔍 ANALYZE & ATTACK"
analyzeBtn.Size = UDim2.new(0.8, 0, 0.2, 0)
analyzeBtn.Position = UDim2.new(0.1, 0, 0.4, 0)
analyzeBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
analyzeBtn.TextColor3 = Color3.new(1, 1, 1)
analyzeBtn.Font = Enum.Font.SourceSansBold

local status = Instance.new("TextLabel")
status.Text = "Ready for analysis"
status.Size = UDim2.new(0.8, 0, 0.3, 0)
status.Position = UDim2.new(0.1, 0, 0.65, 0)
status.BackgroundColor3 = Color3.fromRGB(45, 50, 55)
status.TextColor3 = Color3.new(1, 1, 1)
status.TextWrapped = true

-- Assembly
title.Parent = mainFrame
idInput.Parent = mainFrame
analyzeBtn.Parent = mainFrame
status.Parent = mainFrame
mainFrame.Parent = screenGui

-- Button Action
analyzeBtn.MouseButton1Click:Connect(function()
    if GamepassAI.isAnalyzing then return end
    
    local idText = idInput.Text
    local gamepassId = tonumber(idText)
    
    if not gamepassId then
        status.Text = "Invalid Gamepass ID"
        return
    end
    
    analyzeBtn.Text = "🧠 ANALYZING..."
    analyzeBtn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
    status.Text = "Analyzing purchase system..."
    
    task.spawn(function()
        local result = GamepassAI:executeSmartAttack(gamepassId)
        
        status.Text = result
        analyzeBtn.Text = "🔍 ANALYZE & ATTACK"
        analyzeBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
    end)
end)

-- ============================================
-- 🚀 CONSOLE COMMANDS
-- ============================================
_G.SmartAttack = function(gamepassId)
    return GamepassAI:executeSmartAttack(gamepassId)
end

_G.GetAnalysis = function()
    return {
        system = GamepassAI.detectedSystem,
        method = GamepassAI.attackMethod,
        target = GamepassAI.targetId
    }
end

-- ============================================
-- 📢 INITIALIZATION
-- ============================================
print("\n" .. string.rep("=", 50))
print("🧠 SMART GAMEPASS ANALYZER v1.0")
print("🔍 Auto-detects purchase systems")
print("🎯 Selects optimal attack method")
print(string.rep("=", 50))

print("\n✅ AI SYSTEM READY")
print("• Enter Gamepass ID")
print("• Press 'ANALYZE & ATTACK'")
print("• Console: _G.SmartAttack(ID)")
