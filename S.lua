-- ==========================================
-- الخدمات الأساسية
-- ==========================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- ==========================================
-- 🛡️ نظام الحماية الخارق (GUI Protection)
-- ==========================================
-- إخفاء اللوحة عن رادار مضاد الهاكرز الخاص باللعبة
local SecureParent = (gethui and gethui()) or game:GetService("CoreGui") or LocalPlayer:WaitForChild("PlayerGui")

-- ==========================================
-- الإعدادات والمتغيرات (Settings)
-- ==========================================
local Settings = {
    Aimbot = { Enabled = false, ShowFOV = false, FOV_Radius = 120 },
    ESP = { Enabled = false },
    Combo = { SpeedBoost = false, SpeedMultiplier = 2, InfiniteJump = false, GodMode = false, InfAmmo = false },
    Protection = { AntiKick = false, SpoofValues = false }
}

local TargetPartsPriority = { "Head", "UpperTorso", "Torso", "LowerTorso", "RightArm", "LeftArm", "RightLeg", "LeftLeg" }

-- ==========================================
-- 1. بناء واجهة المستخدم (GUI)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HasanGodHub_V10"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true 
ScreenGui.Parent = SecureParent -- وضع اللوحة في البيئة الآمنة

local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "ESP_Folder"
ESPFolder.Parent = ScreenGui

-- دائرة الـ FOV
local FOVCircle = Instance.new("Frame")
FOVCircle.Size = UDim2.new(0, Settings.Aimbot.FOV_Radius * 2, 0, Settings.Aimbot.FOV_Radius * 2)
FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
FOVCircle.BackgroundTransparency = 1
FOVCircle.Visible = false
FOVCircle.Parent = ScreenGui
Instance.new("UICorner", FOVCircle).CornerRadius = UDim.new(1, 0)
local FOVStroke = Instance.new("UIStroke")
FOVStroke.Color = Color3.fromRGB(255, 255, 255)
FOVStroke.Thickness = 1.5
FOVStroke.Parent = FOVCircle

-- ==========================================
-- 2. الإطار الرئيسي المدمج (Compact Main Frame)
-- ==========================================
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 260, 0, 320)
MainFrame.Position = UDim2.new(0.05, 0, 0.25, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

-- الشريط العلوي (Title Bar)
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 35)
TitleBar.BackgroundTransparency = 1
TitleBar.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -70, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "⚡ Hub الأساطير v10"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar

-- أزرار الإغلاق والتصغير
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 25, 0, 25)
CloseBtn.Position = UDim2.new(1, -30, 0.5, -12.5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 65, 65)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.AutoButtonColor = false
CloseBtn.Parent = TitleBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 25, 0, 25)
MinBtn.Position = UDim2.new(1, -60, 0.5, -12.5)
MinBtn.BackgroundColor3 = Color3.fromRGB(50, 150, 255)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.AutoButtonColor = false
MinBtn.Parent = TitleBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local isMinimized = false
local smoothTween = TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

MinBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    local targetSize = isMinimized and UDim2.new(0, 260, 0, 35) or UDim2.new(0, 260, 0, 320)
    TweenService:Create(MainFrame, smoothTween, {Size = targetSize}):Play()
    TweenService:Create(MinBtn, smoothTween, {BackgroundColor3 = isMinimized and Color3.fromRGB(80, 200, 80) or Color3.fromRGB(50, 150, 255)}):Play()
    MinBtn.Text = isMinimized and "+" or "-"
end)

CloseBtn.MouseButton1Click:Connect(function()
    Settings.Aimbot.Enabled = false
    Settings.ESP.Enabled = false
    local closeTween = TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1})
    closeTween:Play()
    closeTween.Completed:Wait()
    ScreenGui:Destroy()
end)

local function MakeDraggable(gui)
    local dragging, dragInput, dragStart, startPos
    gui.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = gui.Position
        end
    end)
    gui.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            if input.UserInputState == Enum.UserInputState.End then dragging = false else
                local delta = input.Position - dragStart
                gui.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end
    end)
end
MakeDraggable(MainFrame)

-- ==========================================
-- 3. نظام التبويبات (Tabs 4)
-- ==========================================
local TabsContainer = Instance.new("ScrollingFrame") -- التمرير للأزرار العلوية إذا زادت
TabsContainer.Size = UDim2.new(1, -10, 0, 30)
TabsContainer.Position = UDim2.new(0, 5, 0, 40)
TabsContainer.BackgroundTransparency = 1
TabsContainer.ScrollBarThickness = 0
TabsContainer.CanvasSize = UDim2.new(1.2, 0, 0, 0)
TabsContainer.Parent = MainFrame

local TabListLayout = Instance.new("UIListLayout")
TabListLayout.FillDirection = Enum.FillDirection.Horizontal
TabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
TabListLayout.Padding = UDim.new(0, 5)
TabListLayout.Parent = TabsContainer

local function CreateScrollContainer(name)
    local scroll = Instance.new("ScrollingFrame")
    scroll.Name = name
    scroll.Size = UDim2.new(1, -10, 1, -80)
    scroll.Position = UDim2.new(0, 5, 0, 75)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 80)
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0) 
    scroll.Visible = false
    scroll.Parent = MainFrame
    
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 8)
    layout.Parent = scroll
    
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
    end)
    return scroll
end

local ProtectScroll = CreateScrollContainer("ProtectScroll")
local AimbotScroll = CreateScrollContainer("AimbotScroll")
local ESPScroll = CreateScrollContainer("ESPScroll")
local ComboScroll = CreateScrollContainer("ComboScroll")

ProtectScroll.Visible = true -- التبويبة الافتراضية للحماية

local tabButtons = {}
local function CreateTabButton(text, targetScroll)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 65, 1, 0)
    btn.BackgroundColor3 = targetScroll.Visible and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(35, 35, 40)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 11
    btn.AutoButtonColor = false
    btn.Parent = TabsContainer
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    table.insert(tabButtons, btn)

    btn.MouseButton1Click:Connect(function()
        ProtectScroll.Visible = (targetScroll == ProtectScroll)
        AimbotScroll.Visible = (targetScroll == AimbotScroll)
        ESPScroll.Visible = (targetScroll == ESPScroll)
        ComboScroll.Visible = (targetScroll == ComboScroll)
        for _, otherBtn in ipairs(tabButtons) do
            TweenService:Create(otherBtn, TweenInfo.new(0.2), {BackgroundColor3 = (otherBtn == btn) and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(35, 35, 40)}):Play()
        end
    end)
end

CreateTabButton("🛡️ الحماية", ProtectScroll)
CreateTabButton("🎯 Aimbot", AimbotScroll)
CreateTabButton("👁️ ESP", ESPScroll)
CreateTabButton("⚡ Combo", ComboScroll)

-- ==========================================
-- 4. دوال إنشاء عناصر التحكم
-- ==========================================
local function CreateToggleItem(parentScroll, text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 35) 
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    btn.Text = "  " .. text
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.AutoButtonColor = false
    btn.Parent = parentScroll
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 15, 0, 15)
    indicator.Position = UDim2.new(1, -25, 0.5, -7.5)
    indicator.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    indicator.Parent = btn
    Instance.new("UICorner", indicator).CornerRadius = UDim.new(1, 0)

    local state = false
    btn.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(indicator, TweenInfo.new(0.2), {BackgroundColor3 = state and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)}):Play()
        btn.TextColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)
        callback(state)
    end)
end

local function CreateInputItem(parentScroll, text, placeholder, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -10, 0, 35)
    container.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    container.Parent = parentScroll
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 6)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.6, 0, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0.3, 0, 0.7, 0)
    box.Position = UDim2.new(0.65, 0, 0.15, 0)
    box.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    box.Text = placeholder
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.Font = Enum.Font.Gotham
    box.TextSize = 12
    box.Parent = container
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)

    box.FocusLost:Connect(function()
        local num = tonumber(box.Text)
        if num then callback(num) else box.Text = placeholder end
    end)
end

-- ==========================================
-- 5. الزر العائم الصغير للانتقال
-- ==========================================
local FloatingTpBtn = Instance.new("TextButton")
FloatingTpBtn.Size = UDim2.new(0, 130, 0, 35)
FloatingTpBtn.Position = UDim2.new(0.5, -65, 0.8, 0)
FloatingTpBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
FloatingTpBtn.Text = "🎯 انتقال للأقرب"
FloatingTpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
FloatingTpBtn.Font = Enum.Font.GothamBold
FloatingTpBtn.TextSize = 13
FloatingTpBtn.Visible = false 
FloatingTpBtn.Parent = ScreenGui
Instance.new("UICorner", FloatingTpBtn).CornerRadius = UDim.new(0, 8)
MakeDraggable(FloatingTpBtn)

FloatingTpBtn.MouseButton1Click:Connect(function()
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    local nearest, dist = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hum = p.Character:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                local d = (myRoot.Position - p.Character.HumanoidRootPart.Position).Magnitude
                if d < dist then dist, nearest = d, p end
            end
        end
    end
    if nearest then
        local targetRoot = nearest.Character.HumanoidRootPart
        myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
    end
end)

-- ==========================================
-- 6. إضافة الأوامر للقوائم
-- ==========================================
-- 🛡️ تبويبة الحماية (الجديدة)
CreateToggleItem(ProtectScroll, "مضاد الطرد (Anti-Kick)", function(s) Settings.Protection.AntiKick = s end)
CreateToggleItem(ProtectScroll, "تزييف قيم السرعة (Bypass Checks)", function(s) Settings.Protection.SpoofValues = s end)
local bypassLabel = Instance.new("TextLabel")
bypassLabel.Size = UDim2.new(1, 0, 0, 40); bypassLabel.BackgroundTransparency = 1; bypassLabel.Text = "⚠️ هذه الأوامر تمنع الألعاب من اكتشاف السرعة والطيران، مفيدة للألعاب ذات الحماية القوية."
bypassLabel.TextColor3 = Color3.fromRGB(200, 200, 50); bypassLabel.TextWrapped = true; bypassLabel.Font = Enum.Font.Gotham; bypassLabel.TextSize = 10; bypassLabel.Parent = ProtectScroll

-- Aimbot 
CreateToggleItem(AimbotScroll, "تفعيل Aimbot ذكي", function(s) Settings.Aimbot.Enabled = s end)
CreateToggleItem(AimbotScroll, "إظهار دائرة التصويب", function(s) Settings.Aimbot.ShowFOV = s; FOVCircle.Visible = s end)
CreateInputItem(AimbotScroll, "حجم الدائرة (FOV):", "120", function(val) Settings.Aimbot.FOV_Radius = val; FOVCircle.Size = UDim2.new(0, val * 2, 0, val * 2) end)

-- ESP 
CreateToggleItem(ESPScroll, "تفعيل ESP المتكامل", function(s) Settings.ESP.Enabled = s; if not s then ESPFolder:ClearAllChildren() end end)

-- Combo 
CreateToggleItem(ComboScroll, "إظهار زر الانتقال 🎯", function(s) FloatingTpBtn.Visible = s end)
CreateToggleItem(ComboScroll, "تفعيل مضاعف السرعة", function(s) 
    Settings.Combo.SpeedBoost = s
    if not s and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = 16 
    end
end)
CreateInputItem(ComboScroll, "مضاعف السرعة:", "2", function(val) Settings.Combo.SpeedMultiplier = val end)
CreateToggleItem(ComboScroll, "قفز لا نهائي (طيران)", function(s) Settings.Combo.InfiniteJump = s end)
CreateToggleItem(ComboScroll, "صحة لا نهائية (God Mode)", function(s) Settings.Combo.GodMode = s end)
CreateToggleItem(ComboScroll, "ذخيرة لا نهائية", function(s) Settings.Combo.InfAmmo = s end)

-- ==========================================
-- 7. 🔒 المنطق البرمجي السري (Metatable Hooking & Logic)
-- ==========================================

-- تخطي الحماية (Anti-Cheat Bypass via Metatables)
-- ملاحظة: هذه الأكواد تعمل إذا كان مشغل السكربت (Executor) الخاص بك يدعم hookmetamethod
pcall(function()
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        -- منع أمر الطرد (Kick) من السكربتات المحلية
        if Settings.Protection.AntiKick and not checkcaller() and self == LocalPlayer and method == "Kick" then
            return nil
        end
        return oldNamecall(self, ...)
    end)

    local oldIndex
    oldIndex = hookmetamethod(game, "__index", function(self, key)
        -- جعل اللعبة تظن أن سرعتك وقوة قفزك طبيعية 100% لتجنب الحظر
        if Settings.Protection.SpoofValues and not checkcaller() and self:IsA("Humanoid") then
            if key == "WalkSpeed" then return 16 end
            if key == "JumpPower" then return 50 end
        end
        return oldIndex(self, key)
    end)
end)

-- القفز اللانهائي
UserInputService.JumpRequest:Connect(function()
    if Settings.Combo.InfiniteJump and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- حلقات التحديث المستمرة
RunService.Stepped:Connect(function()
    local char = LocalPlayer.Character
    if not char then return end

    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        if Settings.Combo.SpeedBoost then hum.WalkSpeed = 16 * Settings.Combo.SpeedMultiplier end
        if Settings.Combo.GodMode and hum.Health > 0 and hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
    end

    if Settings.Combo.InfAmmo then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then
            for _, v in pairs(tool:GetDescendants()) do
                if v:IsA("IntValue") or v:IsA("NumberValue") then
                    local vName = string.lower(v.Name)
                    if string.find(vName, "ammo") or string.find(vName, "clip") or string.find(vName, "mag") then v.Value = 999 end
                    if string.find(vName, "reload") or string.find(vName, "cooldown") then v.Value = 0 end
                end
            end
        end
    end
end)

-- Aimbot الذكي
local function GetBestVisibleTarget()
    local bestPart = nil
    local shortestDist = Settings.Aimbot.FOV_Radius
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
    rayParams.FilterType = Enum.RaycastFilterType.Blacklist
    rayParams.IgnoreWater = true

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hum = p.Character:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                for _, partName in ipairs(TargetPartsPriority) do
                    local part = p.Character:FindFirstChild(partName)
                    if part then
                        local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
                        if onScreen then
                            local dist = (Vector2.new(pos.X, pos.Y) - screenCenter).Magnitude
                            if dist <= shortestDist then
                                local origin = Camera.CFrame.Position
                                local direction = part.Position - origin
                                if workspace:Raycast(origin, direction, rayParams) and workspace:Raycast(origin, direction, rayParams).Instance:IsDescendantOf(p.Character) then
                                    shortestDist = dist; bestPart = part; break
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return bestPart
end

RunService:BindToRenderStep("SmartMobileAimbot", Enum.RenderPriority.Camera.Value + 1, function()
    if Settings.Aimbot.Enabled then
        local targetPart = GetBestVisibleTarget()
        if targetPart then Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, targetPart.Position) end
    end
end)

-- ESP المتكامل
local ESP_Objects = {}
RunService.RenderStepped:Connect(function()
    if not Settings.ESP.Enabled then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            if not ESP_Objects[p] then
                ESP_Objects[p] = { Box = Instance.new("Frame"), HealthBG = Instance.new("Frame"), HealthBar = Instance.new("Frame"), Tracer = Instance.new("Frame") }
                ESP_Objects[p].Box.BackgroundTransparency = 1; ESP_Objects[p].Box.BorderColor3 = Color3.fromRGB(255, 50, 50); ESP_Objects[p].Box.BorderSizePixel = 2; ESP_Objects[p].Box.Parent = ESPFolder
                ESP_Objects[p].HealthBG.BackgroundColor3 = Color3.fromRGB(20, 20, 20); ESP_Objects[p].HealthBG.BorderSizePixel = 0; ESP_Objects[p].HealthBG.Parent = ESPFolder
                ESP_Objects[p].HealthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 100); ESP_Objects[p].HealthBar.BorderSizePixel = 0; ESP_Objects[p].HealthBar.Parent = ESP_Objects[p].HealthBG
                ESP_Objects[p].Tracer.BackgroundColor3 = Color3.fromRGB(255, 255, 255); ESP_Objects[p].Tracer.BorderSizePixel = 0; ESP_Objects[p].Tracer.AnchorPoint = Vector2.new(0.5, 0.5); ESP_Objects[p].Tracer.Parent = ESPFolder
            end
            local objs = ESP_Objects[p]; local char = p.Character; local isValid = false

            if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChild("Head") and char.Humanoid.Health > 0 then
                local topPos = char.Head.Position + Vector3.new(0, 1, 0); local bottomPos = char.HumanoidRootPart.Position - Vector3.new(0, 3, 0)
                local top2D, onScreen1 = Camera:WorldToViewportPoint(topPos); local bottom2D, onScreen2 = Camera:WorldToViewportPoint(bottomPos)

                if onScreen1 or onScreen2 then
                    isValid = true
                    local height = math.abs(bottom2D.Y - top2D.Y); local width = height / 2
                    objs.Box.Size = UDim2.new(0, width, 0, height); objs.Box.Position = UDim2.new(0, top2D.X - width/2, 0, top2D.Y)
                    local hpPct = char.Humanoid.Health / char.Humanoid.MaxHealth
                    objs.HealthBG.Size = UDim2.new(0, 3, 0, height); objs.HealthBG.Position = UDim2.new(0, (top2D.X - width/2) - 6, 0, top2D.Y)
                    objs.HealthBar.Size = UDim2.new(1, 0, hpPct, 0); objs.HealthBar.Position = UDim2.new(0, 0, 1 - hpPct, 0); objs.HealthBar.BackgroundColor3 = Color3.fromRGB(255 - (hpPct*255), hpPct*255, 50)
                    local startPos = Vector2.new(Camera.ViewportSize.X / 2, 0); local endPos = Vector2.new(top2D.X, top2D.Y)
                    objs.Tracer.Size = UDim2.new(0, (endPos - startPos).Magnitude, 0, 1); objs.Tracer.Position = UDim2.new(0, (startPos.X + endPos.X)/2, 0, (startPos.Y + endPos.Y)/2); objs.Tracer.Rotation = math.deg(math.atan2(endPos.Y - startPos.Y, endPos.X - startPos.X))
                end
            end
            for _, element in pairs(objs) do element.Visible = isValid end
        end
    end
end)

Players.PlayerRemoving:Connect(function(p)
    if ESP_Objects[p] then for _, v in pairs(ESP_Objects[p]) do v:Destroy() end; ESP_Objects[p] = nil end
end)
