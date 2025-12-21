-- Asset sanitizer (LocalScript)
-- Place in StarterPlayer -> StarterPlayerScripts to run on the client.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local SANITIZE_PATHS = {
    game.Workspace,
    game:GetService("ReplicatedStorage"),
    game.StarterPack,
}

local function sanitizeOnce()
    for _, root in ipairs(SANITIZE_PATHS) do
        if root then
            for _, obj in ipairs(root:GetDescendants()) do
                if obj:IsA("Sound") then
                    -- Clear SoundId to avoid asset-type errors in Output.
                    if obj.SoundId and obj.SoundId ~= "" then
                        obj.SoundId = ""
                    end
                elseif obj:IsA("Animation") then
                    if obj.AnimationId and obj.AnimationId ~= "" then
                        obj.AnimationId = ""
                    end
                end
            end
        end
    end
end

local function onPlayerAdded(player)
    -- sanitize a few moments after join to let other scripts create instances
    task.delay(0.5, sanitizeOnce)
    -- also run once per second for short period to catch late-created assets
    local ticks = 0
    local conn
    conn = RunService.Heartbeat:Connect(function()
        ticks = ticks + 1
        if ticks <= 5 then
            sanitizeOnce()
        else
            conn:Disconnect()
        end
    end)
end

local player = Players.LocalPlayer
if player then
    onPlayerAdded(player)
else
    Players.PlayerAdded:Connect(onPlayerAdded)
end
