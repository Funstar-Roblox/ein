local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local AmbientController = {}
local crystals = {}
local mascots = {}
local rainbowParts = {}
local elapsed = 0

local function getPhase(position)
    return (math.abs(position.X) * 0.07 + math.abs(position.Z) * 0.05) % (2 * math.pi)
end

local function register(instance)
    if instance:IsA("Model") and instance:GetAttribute("Mascot") and instance.PrimaryPart then
        local pivot = instance:GetPivot()
        mascots[instance] = {
            BaseCFrame = pivot,
            Phase = getPhase(pivot.Position),
        }
    elseif
        instance:IsA("Model")
        and instance.Name == "GeneratedCrystal"
        and instance.PrimaryPart
    then
        local pivot = instance:GetPivot()
        crystals[instance] = {
            BaseCFrame = pivot,
            Phase = getPhase(pivot.Position),
            Speed = 0.35,
        }
    elseif instance:IsA("BasePart") and instance:GetAttribute("Rainbow") then
        rainbowParts[instance] = (math.abs(instance.Position.X) + math.abs(instance.Position.Z))
            * 0.01
    end
end

local function unregister(instance)
    crystals[instance] = nil
    mascots[instance] = nil
    rainbowParts[instance] = nil
end

local function scan(root)
    register(root)
    for _, descendant in ipairs(root:GetDescendants()) do
        register(descendant)
    end
end

function AmbientController.init()
    scan(Workspace)

    Workspace.DescendantAdded:Connect(function(instance)
        task.defer(function()
            if instance.Parent then
                scan(instance)
            end
        end)
    end)
    Workspace.DescendantRemoving:Connect(unregister)

    RunService.RenderStepped:Connect(function(deltaTime)
        elapsed = elapsed + deltaTime

        for model, data in pairs(mascots) do
            if model.Parent then
                local bob = math.sin(elapsed * 2 + data.Phase) * 0.25
                local sway = math.sin(elapsed * 1.2 + data.Phase) * 0.12
                model:PivotTo(data.BaseCFrame * CFrame.new(0, bob, 0) * CFrame.Angles(0, sway, 0))
            else
                mascots[model] = nil
            end
        end

        for model, data in pairs(crystals) do
            if model.Parent then
                local bob = math.sin(elapsed * 1.8 + data.Phase) * 0.18
                model:PivotTo(
                    data.BaseCFrame
                        * CFrame.Angles(0, elapsed * data.Speed + data.Phase, 0)
                        * CFrame.new(0, bob, 0)
                )
            else
                crystals[model] = nil
            end
        end

        for part, phase in pairs(rainbowParts) do
            if part.Parent then
                part.Color = Color3.fromHSV((elapsed * 0.08 + phase) % 1, 0.75, 1)
            else
                rainbowParts[part] = nil
            end
        end
    end)
end

return AmbientController
