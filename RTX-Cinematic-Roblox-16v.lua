--==================================================
-- LUXE CINEMATIC GRAPHICS V18 (ESTATÍSTICAS DINÂMICAS)
-- High Performance | Future Lighting | Estética Neon Forte
-- Created by VXX | Refined by Professional Standards
--==================================================

-- Variável essencial para a GUI do criador (Substitua pelo ID de Usuário Robox real aqui)
local CREATOR_USER_ID = 10839096 

-- CORE SERVICES
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Terrain = game:GetService("Workspace").Terrain
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- RENDER CONFIGURATION (HIGH QUALITY)
Lighting.Technology = Enum.Technology.Future 
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = 0.3 
Lighting.ExposureCompensation = 0.05 

-- VIEW CONFIGURATION
Lighting.FogEnd = 100000 
Lighting.FogStart = 0

-- === POST-PROCESSING EFFECTS ===
local colorCorrection = Lighting:FindFirstChild("Luxe_Color")
if not colorCorrection then
    colorCorrection = Instance.new("ColorCorrectionEffect")
    colorCorrection.Name = "Luxe_Color"
    colorCorrection.Parent = Lighting
end

local sunRays = Lighting:FindFirstChild("Luxe_SunRays")
if not sunRays then
    sunRays = Instance.new("SunRaysEffect")
    sunRays.Name = "Luxe_SunRays"
    sunRays.Parent = Lighting
end

local bloom = Lighting:FindFirstChild("Luxe_Bloom")
if not bloom then
    bloom = Instance.new("BloomEffect")
    bloom.Name = "Luxe_Bloom"
    bloom.Parent = Lighting
end

local blur = Lighting:FindFirstChild("Luxe_Blur")
if not blur then
    blur = Instance.new("BlurEffect")
    blur.Name = "Luxe_Blur"
    blur.Parent = Lighting
end

-- Ensures no unwanted blur is present
if Lighting:FindFirstChild("RTX_DoF") then Lighting:FindFirstChild("RTX_DoF"):Destroy() end
if Lighting:FindFirstChild("RTX_Film") then Lighting:FindFirstChild("RTX_Film"):Destroy() end

--==================================================
-- THEMES & PRESETS 
--==================================================

local THEMES = {
    -- Balanced and Neutral Cinematic Tone (Cor Neon: Amarela/Dia)
    ["Vibrant Cinema"] = {
        Ambient = Color3.fromRGB(150, 150, 160), 
        Outdoor = Color3.fromRGB(200, 200, 210), 
        Tint = Color3.fromRGB(255, 250, 245),    
        Saturation = 0.1,      
        Contrast = 0.08,       
        Stroke = Color3.fromRGB(255, 150, 50),
        NeonColor = Color3.fromRGB(255, 220, 50) -- AMARELO NEON/Dourado para Dia
    },
    
    -- Warm, Golden Hour Tone (Cor Neon: Azul/Noite)
    Warm = {
        Ambient = Color3.fromRGB(160, 140, 120),
        Outdoor = Color3.fromRGB(200, 180, 160), 
        Tint = Color3.fromRGB(255, 230, 200),
        Saturation = 0.08,
        Contrast = 0.05,
        Stroke = Color3.fromRGB(255, 215, 140),
        NeonColor = Color3.fromRGB(100, 150, 255) -- AZUL NEON/Frio para Noite
    }
}

local PROFILE = {
    -- AJUSTE DE BRILHO: Nível de Bloom MÍNIMO
    BloomIntensity = 0.15,   
    BloomSize = 10,
    BloomThreshold = 0.95,   
    SunRaysIntensity_Day = 0.05, 
    SunRaysSpread_Day = 0.2,    
}

-- STATE TRACKING
local currentTheme = "Vibrant Cinema"
local isDay = true

--==================================================
-- APPLY FUNCTIONS
--==================================================

local function applyTheme(theme)
    local t = THEMES[theme]
    if not t then return end

    -- Apply Lighting Colors
    Lighting.Ambient = t.Ambient
    Lighting.OutdoorAmbient = t.Outdoor

    -- Apply Color Correction Filters
    colorCorrection.TintColor = t.Tint
    colorCorrection.Saturation = t.Saturation
    colorCorrection.Contrast = t.Contrast
    
    -- Apply Visual Effects Presets
    bloom.Intensity = PROFILE.BloomIntensity
    bloom.Size = PROFILE.BloomSize
    bloom.Threshold = PROFILE.BloomThreshold
    
    -- GARANTIA: Blur desligado
    if Lighting:FindFirstChild("Luxe_Blur") then Lighting:FindFirstChild("Luxe_Blur").Size = 0 end 

    -- >> PERSONALIZAÇÃO: Aplicar cor Neon dinâmica
    local neonColor = t.NeonColor

    -- Contorno do Painel Principal (MAIS GROSSO / INTENSO)
    if ControlFrameStroke then ControlFrameStroke.Color = neonColor end
    
    -- Contorno dos Botões (MAIS GROSSO / INTENSO)
    if modeButtonStroke then modeButtonStroke.Color = neonColor end
    if timeButtonStroke then timeButtonStroke.Color = neonColor end
    
    -- Contorno dos Painéis de Informação
    if notifyStroke then notifyStroke.Color = t.Stroke end
    if aboutStroke then aboutStroke.Color = t.Stroke end 
    if SeparatorStroke then SeparatorStroke.Color = neonColor end
end

local function setDay()
    Lighting.ClockTime = 14
    Lighting.Brightness = 2
    
    sunRays.Intensity = PROFILE.SunRaysIntensity_Day
    sunRays.Spread = PROFILE.SunRaysSpread_Day
    
    isDay = true
    if timeButton then timeButton.Text = "TIME: DAY ☀️" end
    applyTheme(currentTheme) 
end

local function setNight()
    Lighting.ClockTime = 22
    Lighting.Brightness = 1
    
    sunRays.Intensity = 0.0
    sunRays.Spread = 0.0
    
    isDay = false
    if timeButton then timeButton.Text = "TIME: NIGHT 🌙" end
    applyTheme(currentTheme) 
end

--==================================================
-- DEVICE DETECTION 
--==================================================

local deviceName = "Unknown Device"

if UserInputService.KeyboardEnabled then
    deviceName = "PC / Computer 💻"
elseif UserInputService.TouchEnabled then
    deviceName = "Mobile 📱"
elseif UserInputService.GamepadEnabled then
    deviceName = "Console 🎮"
end

--==================================================
-- NOTIFICATION UI
--==================================================
local NotificationGui = Instance.new("ScreenGui")
NotificationGui.Name = "Luxe_Notification"
NotificationGui.ResetOnSpawn = false
NotificationGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local NotifyFrame = Instance.new("Frame", NotificationGui)
NotifyFrame.Size = UDim2.new(0, 420, 0, 40)
NotifyFrame.Position = UDim2.new(0.5, -210, 1, -90)
NotifyFrame.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
NotifyFrame.BackgroundTransparency = 0.05
NotifyFrame.BorderSizePixel = 0
Instance.new("UICorner", NotifyFrame).CornerRadius = UDim.new(0, 12)

local notifyStroke = Instance.new("UIStroke", NotifyFrame)
notifyStroke.Thickness = 1
notifyStroke.Transparency = 0.25

local NotifyText = Instance.new("TextLabel", NotifyFrame)
NotifyText.Size = UDim2.new(1, -20, 1, 0)
NotifyText.Position = UDim2.new(0, 10, 0, 0)
NotifyText.BackgroundTransparency = 1
NotifyText.Text = "Press [ M ] to open LUXE GRAPHICS menu"
NotifyText.Font = Enum.Font.Gotham
NotifyText.TextSize = 14
NotifyText.TextColor3 = Color3.fromRGB(235, 235, 235)

task.spawn(function()
    task.wait(5)
    NotificationGui:Destroy()
end)

--==================================================
-- CONTROL PANEL UI
--==================================================

local ControlGui = Instance.new("ScreenGui")
ControlGui.Name = "Luxe_UI"
ControlGui.ResetOnSpawn = false
ControlGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local ControlFrame = Instance.new("Frame")
ControlFrame.Parent = ControlGui
ControlFrame.Size = UDim2.new(0, 360, 0, 375) 
ControlFrame.Position = UDim2.new(0.5, -180, 0.5, -215)
ControlFrame.BackgroundColor3 = Color3.fromRGB(5, 5, 7)
ControlFrame.BorderSizePixel = 0
ControlFrame.Visible = false
ControlFrame.Active = true
ControlFrame.Draggable = true
Instance.new("UICorner", ControlFrame).CornerRadius = UDim.new(0, 18)

-- >> PERSONALIZAÇÃO: Contorno Dinâmico no Painel (MAIS FORTE)
local ControlFrameStroke = Instance.new("UIStroke", ControlFrame)
ControlFrameStroke.Thickness = 3 
ControlFrameStroke.Transparency = 0.08 

-- HEADER
local HeaderText = Instance.new("TextLabel", ControlFrame)
HeaderText.Size = UDim2.new(1, -20, 0, 36)
HeaderText.Position = UDim2.new(0, 10, 0, 10)
HeaderText.BackgroundTransparency = 1
HeaderText.Text = "LUXE CINEMATIC GRAPHICS"
HeaderText.Font = Enum.Font.GothamBold
HeaderText.TextSize = 15
HeaderText.TextColor3 = Color3.fromRGB(235,235,235)

-- BUTTON FACTORY
local function createButton(text, y)
    local b = Instance.new("TextButton")
    b.Parent = ControlFrame
    b.Size = UDim2.new(1, -40, 0, 42)
    b.Position = UDim2.new(0, 20, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(12,12,16)
    b.Text = text
    b.Font = Enum.Font.Gotham
    b.TextSize = 14
    b.TextColor3 = Color3.fromRGB(220,220,220)
    b.AutoButtonColor = false
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)

    -- >> PERSONALIZAÇÃO: Stroke nos botões criado aqui (MAIS FORTE)
    local stroke = Instance.new("UIStroke", b)
    stroke.Thickness = 2 
    stroke.Transparency = 0.1 

    return b, stroke
end

-- BUTTONS
local modeButton, modeButtonStroke = createButton("COLOR MODE: VIBRANT CINEMA ✨", 70)
local timeButton, timeButtonStroke = createButton("TIME: DAY ☀️", 125)

--==================================================
-- ABOUT PANEL 
--==================================================

local AboutPanel = Instance.new("Frame", ControlFrame)
AboutPanel.Size = UDim2.new(1, -40, 0, 150)
AboutPanel.Position = UDim2.new(0, 20, 0, 185)
AboutPanel.BackgroundColor3 = Color3.fromRGB(8,8,10)
AboutPanel.BorderSizePixel = 0
Instance.new("UICorner", AboutPanel).CornerRadius = UDim.new(0, 12)

local aboutStroke = Instance.new("UIStroke", AboutPanel)
aboutStroke.Thickness = 1
aboutStroke.Transparency = 0.25

-- CREATOR PROFILE
local creatorAvatar = Instance.new("ImageLabel", AboutPanel)
creatorAvatar.Size = UDim2.new(0, 46, 0, 46)
creatorAvatar.Position = UDim2.new(0, 12, 0, 14)
creatorAvatar.BackgroundTransparency = 1
Instance.new("UICorner", creatorAvatar).CornerRadius = UDim.new(1, 0)

-- >> PERSONALIZAÇÃO: Stroke RGB no avatar do criador
local creatorAvatarStroke = Instance.new("UIStroke", creatorAvatar)
creatorAvatarStroke.Thickness = 1.5
creatorAvatarStroke.Transparency = 0.1

task.spawn(function()
    local thumb, ready = Players:GetUserThumbnailAsync(
        CREATOR_USER_ID,
        Enum.ThumbnailType.HeadShot,
        Enum.ThumbnailSize.Size150x150
    )
    if ready then
        creatorAvatar.Image = thumb
    end
end)

-- >> PERSONALIZAÇÃO: Loop RGB no avatar do criador
RunService.Heartbeat:Connect(function()
    local hue = tick() % 10 / 10
    creatorAvatarStroke.Color = Color3.fromHSV(hue, 1, 1)
end)


local creatorName = Instance.new("TextLabel", AboutPanel)
creatorName.Position = UDim2.new(0, 68, 0, 18)
creatorName.Size = UDim2.new(1, -78, 0, 20)
creatorName.BackgroundTransparency = 1
creatorName.Text = "@510a17546 (Script Creator)"
creatorName.Font = Enum.Font.GothamBold
creatorName.TextSize = 14
creatorName.TextColor3 = Color3.fromRGB(235,235,235)
creatorName.TextXAlignment = Enum.TextXAlignment.Left

-- >> PERSONALIZAÇÃO: Separador com bordas arredondadas e cor dinâmica
local Separator = Instance.new("Frame", AboutPanel)
Separator.Size = UDim2.new(1, -20, 0, 2)
Separator.Position = UDim2.new(0, 10, 0, 70)
Separator.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Instance.new("UICorner", Separator).CornerRadius = UDim.new(0, 4)

local SeparatorStroke = Instance.new("UIStroke", Separator)
SeparatorStroke.Thickness = 1
SeparatorStroke.Transparency = 0.1

-- PLAYER AVATAR (EXECUTING USER)
local playerAvatar = Instance.new("ImageLabel", AboutPanel)
playerAvatar.Size = UDim2.new(0, 48, 0, 48)
playerAvatar.Position = UDim2.new(0, 10, 0, 78) 
playerAvatar.BackgroundTransparency = 1
playerAvatar.Image = Players:GetUserThumbnailAsync(
    LocalPlayer.UserId,
    Enum.ThumbnailType.HeadShot,
    Enum.ThumbnailSize.Size180x180
)
Instance.new("UICorner", playerAvatar).CornerRadius = UDim.new(1, 0)

-- PLAYER USERNAME (Primeira Coluna de Estatísticas)
local playerUsername = Instance.new("TextLabel", AboutPanel)
playerUsername.Position = UDim2.new(0, 68, 0, 88) 
playerUsername.Size = UDim2.new(0, 100, 0, 20)
playerUsername.BackgroundTransparency = 1
playerUsername.Text = "@" .. LocalPlayer.Name
playerUsername.Font = Enum.Font.GothamBold
playerUsername.TextSize = 13
playerUsername.TextColor3 = Color3.fromRGB(235,235,235)
playerUsername.TextXAlignment = Enum.TextXAlignment.Left
playerUsername.TextYAlignment = Enum.TextYAlignment.Center

-- >> NOVO: FPS LABEL (Segunda Coluna de Estatísticas)
local FPSLabel = Instance.new("TextLabel", AboutPanel)
FPSLabel.Position = UDim2.new(0, 170, 0, 88) 
FPSLabel.Size = UDim2.new(0, 70, 0, 20)
FPSLabel.BackgroundTransparency = 1
FPSLabel.Text = "FPS: -" -- Placeholder
FPSLabel.Font = Enum.Font.Gotham
FPSLabel.TextSize = 13
FPSLabel.TextColor3 = Color3.fromRGB(235,235,235)
FPSLabel.TextXAlignment = Enum.TextXAlignment.Left
FPSLabel.TextYAlignment = Enum.TextYAlignment.Center

-- >> NOVO: PING LABEL (Terceira Coluna de Estatísticas)
local PingLabel = Instance.new("TextLabel", AboutPanel)
PingLabel.Position = UDim2.new(0, 240, 0, 88) 
PingLabel.Size = UDim2.new(0, 70, 0, 20)
PingLabel.BackgroundTransparency = 1
PingLabel.Text = "PING: -ms" -- Placeholder
PingLabel.Font = Enum.Font.Gotham
PingLabel.TextSize = 13
PingLabel.TextColor3 = Color3.fromRGB(235,235,235)
PingLabel.TextXAlignment = Enum.TextXAlignment.Left
PingLabel.TextYAlignment = Enum.TextYAlignment.Center


-- DEVICE LABEL (Em sua própria linha)
local deviceLabel = Instance.new("TextLabel", AboutPanel)
deviceLabel.Position = UDim2.new(0, 68, 0, 108) 
deviceLabel.Size = UDim2.new(1, -78, 0, 18)
deviceLabel.BackgroundTransparency = 1
deviceLabel.Text = deviceName
deviceLabel.Font = Enum.Font.Gotham
deviceLabel.TextSize = 12
deviceLabel.TextColor3 = Color3.fromRGB(180,180,180)
deviceLabel.TextXAlignment = Enum.TextXAlignment.Left
deviceLabel.TextYAlignment = Enum.TextYAlignment.Center


--==================================================
-- INTERACTIONS
--==================================================

modeButton.MouseButton1Click:Connect(function()
    if currentTheme == "Vibrant Cinema" then
        currentTheme = "Warm"
        modeButton.Text = "COLOR MODE: WARM 🎞️"
    else
        currentTheme = "Vibrant Cinema"
        modeButton.Text = "COLOR MODE: VIBRANT CINEMA ✨"
    end
    applyTheme(currentTheme)
end)

timeButton.MouseButton1Click:Connect(function()
    if isDay then
        setNight()
    else
        setDay()
    end
end)

--==================================================
-- KEYBIND
--==================================================

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.M then
        ControlFrame.Visible = not ControlFrame.Visible
    end
end)

--==================================================
-- ESTATÍSTICAS EM TEMPO REAL (FPS & PING)
--==================================================
RunService.Heartbeat:Connect(function(step)
    -- 1. Cálculo do FPS (Frames por segundo)
    local fps = math.floor(1 / step)
    FPSLabel.Text = "FPS: " .. fps
    
    -- 2. Cálculo do PING (Latência em milissegundos)
    local latency = LocalPlayer:GetNetworkLatency() -- Latência em segundos
    local pingMs = math.floor(latency * 1000)
    
    PingLabel.Text = "PING: " .. pingMs .. "ms"
end)


--==================================================
-- WATER & TERRAIN
--==================================================

local SOFT_WATER_COLOR = Color3.fromRGB(180, 200, 255)
Terrain.WaterColor = SOFT_WATER_COLOR
Terrain.WaterTransparency = 0.85
Terrain.WaterReflectance = 1.0
Terrain.WaterWaveSize = 0.6
Terrain.WaterWaveSpeed = 10.0

--==================================================
-- INITIALIZATION
--==================================================

applyTheme("Vibrant Cinema")
setDay()

print("LUXE CINEMATIC GRAPHICS V18 LOADED | STATS DINÂMICAS ATIVAS")