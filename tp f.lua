-- TP Directo (F) | NX
if _G.__NX_TP_CONN then pcall(function() _G.__NX_TP_CONN:Disconnect() end) end

local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

local TP_KEY = Enum.KeyCode.F
local GROUND_OFFSET = 3

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude

_G.__NX_TP_CONN = UIS.InputBegan:Connect(function(input, gpe)
    if gpe or input.KeyCode ~= TP_KEY then return end

    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    params.FilterDescendantsInstances = {char}

    local mousePos = UIS:GetMouseLocation()
    local unitRay = camera:ViewportPointToRay(mousePos.X, mousePos.Y)
    local result = Workspace:Raycast(unitRay.Origin, unitRay.Direction * 9999999, params)

    local target
    if result then
        target = result.Position + Vector3.new(0, GROUND_OFFSET, 0)
    else
        local far = unitRay.Origin + unitRay.Direction * 9999999
        target = Vector3.new(far.X, root.Position.Y, far.Z)
    end

    local look = (target - root.Position).Unit
    look = Vector3.new(look.X, 0, look.Z).Unit

    root.Anchored = true
    root.CFrame = CFrame.lookAt(target, target + look)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    root.Anchored = false
end)

print("[NX] TP Directo | F = teleport")
