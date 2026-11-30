
local MOD_NAME = "Arora Movement Test"

local function getAMM()

    if type(AMM) == "table" then
        return AMM
    end

    if type(GetMod) == "function" then
        local ok, result = pcall(
            GetMod,
            "AppearanceMenuMod"
        )

        if ok and type(result) == "table" then
            return result
        end
    end

    return nil
end


-- =========================================================
-- F8: ORIGINAL WORKING FUNCTION (UNCHANGED)
-- =========================================================

local function moveArora()

    print("========================================")
    print("[Arora Test] F8 ACTION STARTED")

    local player = Game.GetPlayer()

    if not player then
        print("[Arora Test] ERROR: Player unavailable.")
        return
    end

    local captureOK, destination = pcall(function()
        return player:GetWorldPosition()
    end)

    if not captureOK or not destination then
        print("[Arora Test] ERROR: Could not capture V position.")
        return
    end

    print("[Arora Test] V POSITION CAPTURED")
    print("[Arora Test] X = " .. tostring(destination.x))
    print("[Arora Test] Y = " .. tostring(destination.y))
    print("[Arora Test] Z = " .. tostring(destination.z))

    local amm = getAMM()

    if not amm or type(amm.Tools) ~= "table" then
        print("[Arora Test] ERROR: AMM unavailable.")
        return
    end

    local target = amm.Tools.currentTarget

    if not target or not target.handle then
        print("[Arora Test] ERROR: No locked AMM target.")
        return
    end

    local arora = target.handle

    local ok, result = pcall(function()

        if not arora:IsAttached() or not arora:IsNPC() then
            error("Target is not an attached NPC.")
        end

        local controller = arora:GetAIControllerComponent()

        if not controller then
            error("AI controller unavailable.")
        end

        local worldPosition = WorldPosition.new()
        worldPosition:SetVector4(destination)

        local positionSpec = AIPositionSpec.new()
        positionSpec:SetWorldPosition(worldPosition)

        local moveCmd = AIMoveToCommand.new()

        moveCmd.movementTarget = positionSpec
        moveCmd.movementType = moveMovementType.Walk
        moveCmd.desiredDistanceFromTarget = 1.5
        moveCmd.finishWhenDestinationReached = true
        moveCmd.ignoreNavigation = false
        moveCmd.useStart = true
        moveCmd.useStop = false

        controller:SendCommand(moveCmd)

        return "Movement command sent to " .. tostring(target.name)

    end)

    if ok then
        print("[Arora Test] SUCCESS: " .. tostring(result))
    else
        print("[Arora Test] ERROR: " .. tostring(result))
    end

    print("[Arora Test] F8 ACTION FINISHED")
    print("========================================")

end


registerHotkey(
    "AroraInspect",
    "Capture V Position and Move Arora",
    moveArora
)


-- =========================================================
-- ROUTE TEST STATE
-- =========================================================

local routeState = "IDLE"
local routeArora = nil
local routeDestination = nil
local pauseElapsed = 0
local routeWaypoint = nil

local ARRIVAL_DISTANCE = 1.0
local WINDOW_PAUSE = 10.0
local COUCH_PAUSE = 6.0
local LOCKER_PAUSE = 6.0
local DOOR_PAUSE = 6.0


-- =========================================================
-- F6: START APARTMENT ROUTE
-- =========================================================

local function startRandomRoute()

    print("========================================")
    print("[Arora Route] STARTING APARTMENT ROUTE")

    if routeState ~= "IDLE" then
        print("[Arora Route] A route is already active or awaiting recovery.")
        return
    end

    local amm = getAMM()

    if not amm or type(amm.Tools) ~= "table" then
        print("[Arora Route] ERROR: AMM unavailable.")
        return
    end

    local target = amm.Tools.currentTarget

    if not target or not target.handle then
        print("[Arora Route] ERROR: No locked AMM target.")
        return
    end

    local arora = target.handle

    local ok, result = pcall(function()

        if not arora:IsAttached() or not arora:IsNPC() then
            error("Target is not an attached NPC.")
        end

        local controller = arora:GetAIControllerComponent()

        if not controller then
            error("AI controller unavailable.")
        end

        local destination = Vector4.new(
            -1376.6594238281,
            1272.0343017578,
            123.06489562988,
            1.0
        )

        local worldPosition = WorldPosition.new()
        worldPosition:SetVector4(destination)

        local positionSpec = AIPositionSpec.new()
        positionSpec:SetWorldPosition(worldPosition)

        local moveCmd = AIMoveToCommand.new()

        moveCmd.movementTarget = positionSpec
        moveCmd.movementType = moveMovementType.Walk
        moveCmd.desiredDistanceFromTarget = 0.5
        moveCmd.finishWhenDestinationReached = true
        moveCmd.ignoreNavigation = false
        moveCmd.useStart = true
        moveCmd.useStop = false

        routeArora = arora
        routeDestination = destination
        routeWaypoint = "WINDOW"
        pauseElapsed = 0
        routeState = "MOVING"

        controller:SendCommand(moveCmd)

        return "Walking command sent to WINDOW."

    end)

    if ok then
        print("[Arora Route] SUCCESS: " .. tostring(result))
        print("[Arora Route] Monitoring actual NPC position.")
    else
        routeState = "IDLE"
        routeArora = nil
        routeDestination = nil
        routeWaypoint = nil

        print("[Arora Route] ERROR: " .. tostring(result))
    end

    print("========================================")

end


-- =========================================================
-- F6 HOTKEY
-- =========================================================

registerHotkey(
    "AroraRouteStart",
    "Move Arora From Door To Window",
    startRandomRoute
)


-- =========================================================
-- F7: STOP ROUTE AND WALK BACK TO DOOR
-- =========================================================

local function stopRandomRoute()

    if routeState == "IDLE" then
        print("[Arora Route] Already idle.")
        return
    end

    if not routeArora then
        print("[Arora Route] ERROR: Arora reference unavailable.")
        routeState = "ERROR"
        return
    end

    local ok, result = pcall(function()

        local controller = routeArora:GetAIControllerComponent()

        if not controller then
            error("AI controller unavailable.")
        end

        local destination = Vector4.new(
            -1387.8322753906,
            1269.2054443359,
            123.07493591309,
            1.0
        )

        local worldPosition = WorldPosition.new()
        worldPosition:SetVector4(destination)

        local positionSpec = AIPositionSpec.new()
        positionSpec:SetWorldPosition(worldPosition)

        local moveCmd = AIMoveToCommand.new()

        moveCmd.movementTarget = positionSpec
        moveCmd.movementType = moveMovementType.Walk
        moveCmd.desiredDistanceFromTarget = 0.5
        moveCmd.finishWhenDestinationReached = true
        moveCmd.ignoreNavigation = false
        moveCmd.useStart = true
        moveCmd.useStop = false

        routeDestination = destination
        routeWaypoint = "RETURNING_TO_DOOR"
        pauseElapsed = 0
        routeState = "RETURNING"

        controller:SendCommand(moveCmd)

        return "Walking command sent to DOOR."

    end)

    if ok then
        print("[Arora Route] SUCCESS: " .. tostring(result))
    else
        routeState = "ERROR"
        print("[Arora Route] ERROR: F7 return failed: " .. tostring(result))
    end

end


registerHotkey(
    "AroraRouteStop",
    "Stop Route and Return Arora to Door",
    stopRandomRoute
)


-- =========================================================
-- ARRIVAL DETECTION AND ROUTE PROGRESSION
-- =========================================================

registerForEvent("onUpdate", function(deltaTime)

    -- =================================================
    -- F7: RETURNING TO DOOR
    -- =================================================

    if routeState == "RETURNING" then

        local ok, currentPosition = pcall(function()
            return routeArora:GetWorldPosition()
        end)

        if not ok or not currentPosition then
            print("[Arora Route] ERROR: Cannot read NPC position during return.")
            routeState = "ERROR"
            return
        end

        local dx = currentPosition.x - routeDestination.x
        local dy = currentPosition.y - routeDestination.y
        local dz = currentPosition.z - routeDestination.z

        local distance = math.sqrt(
            dx * dx +
            dy * dy +
            dz * dz
        )

        if distance < ARRIVAL_DISTANCE then

            routeState = "IDLE"
            routeDestination = nil
            routeWaypoint = nil
            pauseElapsed = 0

            print("[Arora Route] DOOR ARRIVAL CONFIRMED.")
            print("[Arora Route] Route stopped. Arora is idle.")

        end

    elseif routeState == "MOVING" then

        local ok, currentPosition = pcall(function()
            return routeArora:GetWorldPosition()
        end)

        if not ok or not currentPosition then
            print("[Arora Route] ERROR: Cannot read NPC position.")
            routeState = "IDLE"
            routeArora = nil
            routeDestination = nil
            routeWaypoint = nil
            return
        end

        local dx = currentPosition.x - routeDestination.x
        local dy = currentPosition.y - routeDestination.y
        local dz = currentPosition.z - routeDestination.z

        local distance = math.sqrt(
            dx * dx +
            dy * dy +
            dz * dz
        )

        if distance < ARRIVAL_DISTANCE then

            routeState = "PAUSING"
            pauseElapsed = 0

            print("[Arora Route] ARRIVAL CONFIRMED: " .. routeWaypoint)
            print("[Arora Route] Distance: " .. tostring(distance))

            if routeWaypoint == "WINDOW" then
                print("[Arora Route] Starting 10-second pause.")
            elseif routeWaypoint == "COUCH" then
                print("[Arora Route] Starting 6-second pause.")
            elseif routeWaypoint == "LOCKER" then
                print("[Arora Route] Starting 6-second pause.")
            elseif routeWaypoint == "DOOR" then
                print("[Arora Route] Starting 6-second pause.")
            end

        end

    elseif routeState == "PAUSING" then

        if type(deltaTime) == "number" and deltaTime > 0 then
            pauseElapsed = pauseElapsed + deltaTime
        end

        local requiredPause = nil

        if routeWaypoint == "WINDOW" then
            requiredPause = WINDOW_PAUSE
        elseif routeWaypoint == "COUCH" then
            requiredPause = COUCH_PAUSE
        elseif routeWaypoint == "LOCKER" then
            requiredPause = LOCKER_PAUSE
        elseif routeWaypoint == "DOOR" then
            requiredPause = DOOR_PAUSE
        end

        if requiredPause and pauseElapsed >= requiredPause then

            print("[Arora Route] " .. routeWaypoint .. " PAUSE COMPLETE.")

            -- =================================================
            -- WINDOW TO COUCH
            -- =================================================

            if routeWaypoint == "WINDOW" then

                print("[Arora Route] Starting WINDOW TO COUCH.")

                local ok, result = pcall(function()

                    local controller = routeArora:GetAIControllerComponent()

                    if not controller then
                        error("AI controller unavailable.")
                    end

                    local destination = Vector4.new(
                        -1379.5161132813,
                        1268.0825195313,
                        122.6649017334,
                        1.0
                    )

                    local worldPosition = WorldPosition.new()
                    worldPosition:SetVector4(destination)

                    local positionSpec = AIPositionSpec.new()
                    positionSpec:SetWorldPosition(worldPosition)

                    local moveCmd = AIMoveToCommand.new()

                    moveCmd.movementTarget = positionSpec
                    moveCmd.movementType = moveMovementType.Walk
                    moveCmd.desiredDistanceFromTarget = 0.5
                    moveCmd.finishWhenDestinationReached = true
                    moveCmd.ignoreNavigation = false
                    moveCmd.useStart = true
                    moveCmd.useStop = false

                    controller:SendCommand(moveCmd)

                    routeDestination = destination
                    routeWaypoint = "COUCH"
                    pauseElapsed = 0
                    routeState = "MOVING"

                    return "Walking command sent to COUCH."

                end)

                if ok then
                    print("[Arora Route] SUCCESS: " .. tostring(result))
                    print("[Arora Route] Monitoring actual NPC position.")
                else
                    routeState = "IDLE"
                    routeArora = nil
                    routeDestination = nil
                    routeWaypoint = nil

                    print("[Arora Route] ERROR: " .. tostring(result))
                end

            -- =================================================
            -- COUCH TO LOCKER
            -- =================================================

            elseif routeWaypoint == "COUCH" then

                print("[Arora Route] Starting COUCH TO LOCKER.")

                local ok, result = pcall(function()

                    local controller = routeArora:GetAIControllerComponent()

                    if not controller then
                        error("AI controller unavailable.")
                    end

                    local destination = Vector4.new(
                        -1382.1396484375,
                        1266.8306884766,
                        123.06489562988,
                        1.0
                    )

                    local worldPosition = WorldPosition.new()
                    worldPosition:SetVector4(destination)

                    local positionSpec = AIPositionSpec.new()
                    positionSpec:SetWorldPosition(worldPosition)

                    local moveCmd = AIMoveToCommand.new()

                    moveCmd.movementTarget = positionSpec
                    moveCmd.movementType = moveMovementType.Walk
                    moveCmd.desiredDistanceFromTarget = 0.5
                    moveCmd.finishWhenDestinationReached = true
                    moveCmd.ignoreNavigation = false
                    moveCmd.useStart = true
                    moveCmd.useStop = false

                    controller:SendCommand(moveCmd)

                    routeDestination = destination
                    routeWaypoint = "LOCKER"
                    pauseElapsed = 0
                    routeState = "MOVING"

                    return "Walking command sent to LOCKER."

                end)

                if ok then
                    print("[Arora Route] SUCCESS: " .. tostring(result))
                    print("[Arora Route] Monitoring actual NPC position.")
                else
                    routeState = "IDLE"
                    routeArora = nil
                    routeDestination = nil
                    routeWaypoint = nil

                    print("[Arora Route] ERROR: " .. tostring(result))
                end

            -- =================================================
            -- LOCKER TO DOOR
            -- =================================================

            elseif routeWaypoint == "LOCKER" then

                print("[Arora Route] Starting LOCKER TO DOOR.")

                local ok, result = pcall(function()

                    local controller = routeArora:GetAIControllerComponent()

                    if not controller then
                        error("AI controller unavailable.")
                    end

                    local destination = Vector4.new(
                        -1387.8322753906,
                        1269.2054443359,
                        123.07493591309,
                        1.0
                    )

                    local worldPosition = WorldPosition.new()
                    worldPosition:SetVector4(destination)

                    local positionSpec = AIPositionSpec.new()
                    positionSpec:SetWorldPosition(worldPosition)

                    local moveCmd = AIMoveToCommand.new()

                    moveCmd.movementTarget = positionSpec
                    moveCmd.movementType = moveMovementType.Walk
                    moveCmd.desiredDistanceFromTarget = 0.5
                    moveCmd.finishWhenDestinationReached = true
                    moveCmd.ignoreNavigation = false
                    moveCmd.useStart = true
                    moveCmd.useStop = false

                    controller:SendCommand(moveCmd)

                    routeDestination = destination
                    routeWaypoint = "DOOR"
                    pauseElapsed = 0
                    routeState = "MOVING"

                    return "Walking command sent to DOOR."

                end)

                if ok then
                    print("[Arora Route] SUCCESS: " .. tostring(result))
                    print("[Arora Route] Monitoring actual NPC position.")
                else
                    routeState = "IDLE"
                    routeArora = nil
                    routeDestination = nil
                    routeWaypoint = nil

                    print("[Arora Route] ERROR: " .. tostring(result))
                end

            -- =================================================
            -- DOOR TO WINDOW: REPEAT ROUTE
            -- =================================================

            elseif routeWaypoint == "DOOR" then

                print("[Arora Route] DOOR PAUSE COMPLETE.")
                print("[Arora Route] Starting DOOR TO WINDOW.")

                local ok, result = pcall(function()

                    local controller = routeArora:GetAIControllerComponent()

                    if not controller then
                        error("AI controller unavailable.")
                    end

                    local destination = Vector4.new(
                        -1376.6594238281,
                        1272.0343017578,
                        123.06489562988,
                        1.0
                    )

                    local worldPosition = WorldPosition.new()
                    worldPosition:SetVector4(destination)

                    local positionSpec = AIPositionSpec.new()
                    positionSpec:SetWorldPosition(worldPosition)

                    local moveCmd = AIMoveToCommand.new()

                    moveCmd.movementTarget = positionSpec
                    moveCmd.movementType = moveMovementType.Walk
                    moveCmd.desiredDistanceFromTarget = 0.5
                    moveCmd.finishWhenDestinationReached = true
                    moveCmd.ignoreNavigation = false
                    moveCmd.useStart = true
                    moveCmd.useStop = false

                    controller:SendCommand(moveCmd)

                    routeDestination = destination
                    routeWaypoint = "WINDOW"
                    pauseElapsed = 0
                    routeState = "MOVING"

                    return "Walking command sent back to WINDOW."

                end)

                if ok then
                    print("[Arora Route] SUCCESS: " .. tostring(result))
                    print("[Arora Route] Monitoring actual NPC position.")
                else
                    routeState = "ERROR"
                    print("[Arora Route] ERROR: " .. tostring(result))
                end

            end

        end

    end

end)


-- =========================================================
-- CET INITIALIZATION
-- =========================================================

registerForEvent("onInit", function()

    print("[Arora Test] F8 coordinate and movement test loaded.")
    print("[Arora Route] F6 looping apartment route loaded.")
    print("[Arora Route] F7 stop and return to Door loaded.")
    print("[Arora Route] Arrival threshold: 1 metre.")
    print("[Arora Route] Window pause: 10 seconds.")
    print("[Arora Route] Couch pause: 6 seconds.")
    print("[Arora Route] Locker pause: 6 seconds.")
    print("[Arora Route] Door pause: 6 seconds.")
    print("[Arora Route] Automatic looping route enabled.")

end)
