local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer
local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
local rootPart = character:WaitForChild("HumanoidRootPart")

local BALL_NAME = "Bola"

localPlayer.CharacterAdded:Connect(function(newCharacter)
    character = newCharacter
    rootPart = character:WaitForChild("HumanoidRootPart")
end)

local function getDynamicParryWindow(speed)
    return math.clamp(0.30 - (speed * 0.002), 0.08, 0.22)
end

local function predictBallImpact(ball, deltaTime)
    if not ball or not ball:IsA("BasePart") or not rootPart then
        return false
    end

    local velocity = ball.AssemblyLinearVelocity
    local speed = velocity.Magnitude
    if speed < 5 then
        return false
    end

    local offset = rootPart.Position - ball.Position
    local distance = offset.Magnitude
    if distance < 0.001 then
        return true
    end

    local toPlayer = offset.Unit
    local ballDir = velocity.Unit
    local dot = ballDir:Dot(toPlayer)

    -- Exige que a bola esteja realmente vindo no jogador
    if dot < 0.75 then
        return false
    end

    local timeToHit = distance / speed
    local parryWindow = getDynamicParryWindow(speed)

    -- Pequeno buffer para suavizar leitura
    local buffer = math.max(deltaTime * 1.5, 0.02)

    if timeToHit <= (parryWindow + buffer) then
        return true
    end

    -- Predição curta sem Wait
    local predictedPosition = ball.Position + velocity * deltaTime * 2
    local futureOffset = rootPart.Position - predictedPosition
    local futureDistance = futureOffset.Magnitude

    return futureDistance < distance and timeToHit <= (parryWindow + buffer * 1.5)
end

RunService.RenderStepped:Connect(function(deltaTime)
    local ball = Workspace:FindFirstChild(BALL_NAME)
    if not ball then
        return
    end

    local isThreat = predictBallImpact(ball, deltaTime)

    if isThreat then
        print("Janela boa de parry")
    end
end)
