local BuildMath = {}

function BuildMath.normalizeRotation(rotationY)
    local numericRotation = tonumber(rotationY) or 0
    if numericRotation ~= numericRotation or math.abs(numericRotation) > 100000 then
        return 0
    end

    local quarterTurns = math.floor(numericRotation / 90 + 0.5)
    return (quarterTurns * 90) % 360
end

function BuildMath.rotateSize(size, rotationY)
    local quarterTurns = (BuildMath.normalizeRotation(rotationY) / 90) % 4
    if quarterTurns % 2 == 1 then
        return Vector3.new(size.Z, size.Y, size.X)
    end
    return size
end

function BuildMath.snapPosition(plotCenter, position, gridSize)
    return Vector3.new(
        plotCenter.X + math.round((position.X - plotCenter.X) / gridSize) * gridSize,
        position.Y,
        plotCenter.Z + math.round((position.Z - plotCenter.Z) / gridSize) * gridSize
    )
end

function BuildMath.isFiniteVector(value)
    if typeof(value) ~= "Vector3" then
        return false
    end

    local components = { value.X, value.Y, value.Z }
    for _, component in ipairs(components) do
        if component ~= component or math.abs(component) > 100000 then
            return false
        end
    end
    return true
end

function BuildMath.isPositionValid(plotCenter, topY, plotSize, position, size, buildHeight)
    if not BuildMath.isFiniteVector(position) then
        return false
    end

    local relative = position - Vector3.new(plotCenter.X, topY, plotCenter.Z)
    local halfSize = size / 2
    local edgeMargin = 2

    return math.abs(relative.X) + halfSize.X <= plotSize.X / 2 - edgeMargin
        and math.abs(relative.Z) + halfSize.Z <= plotSize.Z / 2 - edgeMargin
        and relative.Y - halfSize.Y >= -0.25
        and relative.Y + halfSize.Y <= buildHeight
end

return BuildMath
