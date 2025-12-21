-- Slide ability LocalScript (place this in StarterCharacterScripts)
-- Put this file under StarterCharacterScripts so `script.Parent` is the character.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local SLIDE_ACTION = "SlideAction"
local KEYBIND = Enum.KeyCode.E
local canSlide = true
local SLIDE_SPEED = 100
local SLIDE_DURATION = 0.8
local SLIDE_FALLOFF = 0.7

-- Put your numeric animation id here (example: 122494329233828)
local ANIMATION_ID = 122494329233828

local function waitForCharacterParts(character)
    local humanoid = character:WaitForChild("Humanoid", 5)
    if not humanoid then return nil end
    local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid:WaitForChild("Animator", 5)
    local hrp = character:WaitForChild("HumanoidRootPart", 5)
    return humanoid, animator, hrp
end

local function onCharacterAdded(character)
    local humanoid, animator, hrp = waitForCharacterParts(character)
    if not humanoid or not hrp then return end

    local slideAnim = Instance.new("Animation")
    slideAnim.Name = "SlideAnimation"
    slideAnim.AnimationId = "rbxassetid://" .. tostring(ANIMATION_ID)
    pcall(function() slideAnim.Priority = Enum.AnimationPriority.Action end)

    local function playSlide()
        if not canSlide then return end
        canSlide = false

        local track
        local ok, loaded = pcall(function()
            if animator then
                return animator:LoadAnimation(slideAnim)
            else
                return humanoid:LoadAnimation(slideAnim)
            end
        end)
        if not ok or not loaded then
            warn(('[Slide] Failed to load animation id %s.'):format(tostring(ANIMATION_ID)))
            warn("[Slide] Common causes: wrong asset type, animation not uploaded to this account, or experience lacks permission to use the asset.")
            warn("[Slide] In Studio click the asset link in the Output to 'Share access' or re-upload the animation under the game's creator account.")
        else
            track = loaded
            track.Priority = Enum.AnimationPriority.Action
            track:Play()
            print(('[Slide] Playing animation id %s'):format(tostring(ANIMATION_ID)))
        end

        local slide = Instance.new("BodyVelocity")
        slide.MaxForce = Vector3.new(1,0,1) * 30000
        slide.Velocity = hrp.CFrame.LookVector * SLIDE_SPEED
        slide.Parent = hrp

        local steps = math.max(1, math.floor(SLIDE_DURATION / 0.1))
        for i = 1, steps do
            task.wait(0.1)
            if slide.Parent then
                slide.Velocity = slide.Velocity * SLIDE_FALLOFF
            end
        end

        if track then
            track:Stop()
        end
        if slide and slide.Parent then
            slide:Destroy()
        end

        task.wait(0.2)
        canSlide = true
    end

    local function onAction(actionName, inputState, inputObject)
        if inputState == Enum.UserInputState.Begin then
            playSlide()
        end
    end

    ContextActionService:BindActionAtPriority(SLIDE_ACTION, onAction, false, Enum.ContextActionPriority.High.Value, KEYBIND)
end

if player and player.Character then
    onCharacterAdded(player.Character)
end
player.CharacterAdded:Connect(onCharacterAdded)
