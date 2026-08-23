¡Perfecto bro! Te voy a modificar el Silent Aim de tu script Sacred para que use ángulo (180° o 360°) en lugar de FOV (círculo en pantalla).

---

🔄 CAMBIO PRINCIPAL

Antes Ahora
FOV Circle (círculo en pantalla) Ángulo de visión (180° o 360°)
Depende de la posición en pantalla Depende de la dirección donde miras

---

📝 CÓDIGO MODIFICADO

Reemplaza TODA la sección de getSilentAimTarget() y las variables relacionadas con FOV por esto:

```lua
-- ============================================================
-- VARIABLES GLOBALES (MODIFICADAS)
-- ============================================================
_G.G_SilentAimSkill          = false
_G.G_DragonGunM1             = false
_G.G_SilentAimTargetPlayers  = true
_G.G_SilentAimTargetMobs     = true
_G.G_SilentAimTeamCheck      = false
_G.G_SilentAimShowAngle      = false  -- Cambiado: ShowFOV → ShowAngle
_G.G_SilentAimAngle          = 180    -- Cambiado: FOV → Angle (180 o 360)
_G.G_SilentAimPart           = "HumanoidRootPart"
_G.G_SilentAimSelectedPlayer = ""
_G.G_AttackMobs              = true
_G.G_AttackPlayers           = true
_G.G_SilentAimMode           = "180"  -- NUEVO: "180" o "360"

AimlockPlayerEnabled         = false
AimlockNpcEnabled            = false
PlayerWidgetActive           = false
NpcWidgetActive              = false
SoruAimbotEnabled            = false
SelectedSoruTarget           = "Nearest"
maxRange                     = 2500
soruMaxDist                  = 1000
BlacklistedPlayers           = {}
currentSilentAimTarget       = nil
```

---

🎯 NUEVA FUNCIÓN getSilentAimTarget()

Reemplaza la función completa:

```lua
function getSilentAimTarget()
    local myHrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not myHrp then return nil end
    
    -- Obtener la dirección hacia donde mira el jugador
    local lookDirection = myHrp.CFrame.LookVector
    local closest, closestDist = nil, math.huge
    
    -- Determinar el ángulo máximo (180° o 360°)
    local maxAngle = _G.G_SilentAimAngle or 180
    local angleRad = math.rad(maxAngle)
    local cosMaxAngle = math.cos(angleRad / 2)
    
    -- FUNCIÓN PARA VERIFICAR SI UN OBJETIVO ESTÁ DENTRO DEL ÁNGULO
    local function isInAngle(targetPos)
        local toTarget = (targetPos - myHrp.Position).Unit
        local dotProduct = lookDirection:Dot(toTarget)
        return dotProduct >= cosMaxAngle
    end
    
    -- BUSCAR JUGADORES
    if _G.G_SilentAimTargetPlayers then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= player and not BlacklistedPlayers[p.Name] and p.Character then
                if _G.G_SilentAimTeamCheck and p.Team == player.Team then continue end
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                local part = p.Character:FindFirstChild(_G.G_SilentAimPart) or p.Character:FindFirstChild("HumanoidRootPart")
                if hum and hum.Health > 0 and part then
                    local dist = (part.Position - myHrp.Position).Magnitude
                    if dist < closestDist and dist <= maxRange then
                        if isInAngle(part.Position) then
                            closestDist = dist
                            closest = part
                        end
                    end
                end
            end
        end
    end
    
    -- BUSCAR NPCs / MOBS
    if _G.G_SilentAimTargetMobs then
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            for _, npc in pairs(enemies:GetChildren()) do
                local hum = npc:FindFirstChildOfClass("Humanoid")
                local part = npc:FindFirstChild("HumanoidRootPart")
                if hum and hum.Health > 0 and part then
                    local dist = (part.Position - myHrp.Position).Magnitude
                    if dist < closestDist and dist <= maxRange then
                        if isInAngle(part.Position) then
                            closestDist = dist
                            closest = part
                        end
                    end
                end
            end
        end
    end
    
    return closest
end
```

---

📐 MOSTRAR EL ÁNGULO EN PANTALLA

Reemplaza la parte del FOVCircle por esto:

```lua
-- ============================================================
-- MOSTRAR ÁNGULO EN PANTALLA (LÍNEAS)
-- ============================================================
local AngleLines = {}
pcall(function()
    if Drawing and Drawing.new then
        -- Línea izquierda del ángulo
        AngleLines[1] = Drawing.new("Line")
        AngleLines[1].Thickness = 2
        AngleLines[1].Color = Color3.fromRGB(255, 105, 180)
        AngleLines[1].Visible = false
        
        -- Línea derecha del ángulo
        AngleLines[2] = Drawing.new("Line")
        AngleLines[2].Thickness = 2
        AngleLines[2].Color = Color3.fromRGB(255, 105, 180)
        AngleLines[2].Visible = false
        
        -- Línea central (dirección del jugador)
        AngleLines[3] = Drawing.new("Line")
        AngleLines[3].Thickness = 1
        AngleLines[3].Color = Color3.fromRGB(255, 255, 255)
        AngleLines[3].Visible = false
    end
end)

RunService.RenderStepped:Connect(function()
    if _G.G_SilentAimShowAngle then
        local viewportSize = camera.ViewportSize
        local center = Vector2.new(viewportSize.X / 2, viewportSize.Y / 2)
        local angleRad = math.rad(_G.G_SilentAimAngle or 180)
        local halfAngle = angleRad / 2
        
        -- Calcular las líneas del ángulo
        local lineLength = 200
        local leftAngle = -halfAngle
        local rightAngle = halfAngle
        
        -- Puntos en el centro de la pantalla
        local leftPoint = Vector2.new(
            center.X + math.sin(leftAngle) * lineLength,
            center.Y - math.cos(leftAngle) * lineLength
        )
        local rightPoint = Vector2.new(
            center.X + math.sin(rightAngle) * lineLength,
            center.Y - math.cos(rightAngle) * lineLength
        )
        
        -- Actualizar líneas
        if AngleLines[1] then
            AngleLines[1].Visible = true
            AngleLines[1].From = center
            AngleLines[1].To = leftPoint
        end
        if AngleLines[2] then
            AngleLines[2].Visible = true
            AngleLines[2].From = center
            AngleLines[2].To = rightPoint
        end
        if AngleLines[3] then
            AngleLines[3].Visible = true
            AngleLines[3].From = Vector2.new(center.X, 0)
            AngleLines[3].To = Vector2.new(center.X, viewportSize.Y)
        end
    else
        for _, line in pairs(AngleLines) do
            if line then line.Visible = false end
        end
    end
end)
```

---

🖥️ ACTUALIZAR LA UI

Reemplaza estas opciones en la UI:

```lua
-- ============================================================
-- AGREGAR OPCIONES DE AIMBOT (MODIFICADAS)
-- ============================================================
addToggle("Silent Aim (Skills)", false, function(v) _G.G_SilentAimSkill = v end)
addToggle("Target Players", true, function(v) _G.G_SilentAimTargetPlayers = v end)
addToggle("Target NPCs / Mobs", true, function(v) _G.G_SilentAimTargetMobs = v end)
addToggle("Team Check", false, function(v) _G.G_SilentAimTeamCheck = v end)
addToggle("Show Angle", false, function(v) _G.G_SilentAimShowAngle = v end)  -- Cambiado

-- NUEVO: Selector de modo (180° o 360°)
local angleModeFrame = Instance.new("Frame")
angleModeFrame.Size = UDim2.new(1, -4, 0, 24)
angleModeFrame.BackgroundTransparency = 1
angleModeFrame.Parent = scroll
angleModeFrame.ZIndex = 3

local angleModeBtn = Instance.new("TextButton", angleModeFrame)
angleModeBtn.Size = UDim2.new(1, -4, 1, 0)
angleModeBtn.Position = UDim2.new(0, 2, 0, 0)
angleModeBtn.BackgroundTransparency = 1
angleModeBtn.Text = "🎯 Angle Mode: " .. (_G.G_SilentAimMode or "180") .. "°"
angleModeBtn.Font = Enum.Font.GothamBold
angleModeBtn.TextSize = 9
angleModeBtn.TextColor3 = PINK
angleModeBtn.TextXAlignment = Enum.TextXAlignment.Left
angleModeBtn.TextStrokeTransparency = 0.4
angleModeBtn.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
angleModeBtn.ZIndex = 4

angleModeBtn.MouseButton1Click:Connect(function()
    if _G.G_SilentAimMode == "180" then
        _G.G_SilentAimMode = "360"
        _G.G_SilentAimAngle = 360
        angleModeBtn.Text = "🎯 Angle Mode: 360°"
    else
        _G.G_SilentAimMode = "180"
        _G.G_SilentAimAngle = 180
        angleModeBtn.Text = "🎯 Angle Mode: 180°"
    end
end)

-- Elimina el Stepper de FOV Radius ya que ahora es ángulo fijo
-- addStepper("FOV Radius", 50, 500, 25, ...) ← ELIMINAR ESTA LÍNEA

addToggle("Dragon Gun M1 ⚠️", false, function(v) _G.G_DragonGunM1 = v end)
addToggle("Aimlock Players", false, function(v)
    AimlockPlayerEnabled = v
    PlayerWidgetActive = v
end)
addToggle("Aimlock NPCs", false, function(v)
    AimlockNpcEnabled = v
    NpcWidgetActive = v
end)
addStepper("Max Range", 500, 5000, 250, function() return maxRange end, function(v) maxRange = v end, "m")
addToggle("Soru Aimbot", false, function(v) SoruAimbotEnabled = v end)
addStepper("Soru Max Dist", 200, 3500, 100, function() return soruMaxDist end, function(v) soruMaxDist = v end, "m")
```

---

📊 RESUMEN DE CAMBIOS

Antes Ahora
FOV Circle (círculo) Ángulo (líneas)
FOV Radius (tamaño del círculo) 180° o 360° fijos
Depende de posición en pantalla Depende de dirección del jugador
_G.G_SilentAimShowFOV _G.G_SilentAimShowAngle
_G.G_SilentAimFOV _G.G_SilentAimAngle
addStepper("FOV Radius") Botón para cambiar entre 180°/360°

---

🎮 CÓMO FUNCIONA

Modo Descripción
180° Solo apunta a enemigos que están frente a ti (media vuelta)
360° Apunta a todos los enemigos alrededor (vuelta completa)

---

✅ VENTAJAS DEL ÁNGULO

1. Más realista - Solo apunta a lo que ves
2. Más rápido - No necesita calcular posición en pantalla
3. Más preciso - Usa la dirección de tu personaje
4. Menos FPS drop - No dibuja círculos complejos

---

¿Qué tal bro? ¿Quieres que ajuste algo más? (color de las líneas, tamaño, etc.) 👊
