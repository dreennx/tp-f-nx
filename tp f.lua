-- TP Pro al Mouse (F) | NX
-- Mata instancia previa
if _G.__NX_TP_CONN then pcall(function() _G.__NX_TP_CONN:Disconnect() end) end

local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

-- === CONFIG ===
local TP_KEY = Enum.KeyCode.F
local MAX_RANGE = 3000        -- studs de alcance del ray
local GROUND_OFFSET = 3       -- altura sobre el suelo si hay hit
local NO_HIT_FALLBACK = true  -- si el ray no pega nada, TP a max range en esa dirección

-- === RAYCAST ===
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude

local function getTPTarget()
    local char = player.Character
    if not char then return nil end

    params.FilterDescendantsInstances = {char}

    local mousePos = UIS:GetMouseLocation()
    local unitRay = camera:ViewportPointToRay(mousePos.X, mousePos.Y)
    local origin = unitRay.Origin
    local direction = unitRay.Direction * MAX_RANGE

    local result = Workspace:Raycast(origin, direction, params)

    if result then
        return result.Position + Vector3.new(0, GROUND_OFFSET, 0)
    elseif NO_HIT_FALLBACK then
        -- Sin hit: proyecta al máximo rango, mantiene tu Y actual
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return nil end
        local far = origin + direction
        return Vector3.new(far.X, root.Position.Y, far.Z)
    end

    return nil
end

-- === TP ===
_G.__NX_TP_CONN = UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode ~= TP_KEY then return end

    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local target = getTPTarget()
    if not target then return end

    root.CFrame = CFrame.new(target)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end)

print("[NX] TP Pro cargado | F = teleport | Rango: " .. MAX_RANGE .. " studs")
