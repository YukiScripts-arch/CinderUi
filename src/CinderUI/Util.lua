local TweenService = game:GetService("TweenService")

local Util = {}

function Util.Create(className, properties, parent)
    local instance = Instance.new(className)
    for property, value in pairs(properties or {}) do
        instance[property] = value
    end
    if parent then
        instance.Parent = parent
    end
    return instance
end

function Util.Corner(parent, radius)
    return Util.Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 2),
    }, parent)
end

function Util.Stroke(parent, color, transparency, thickness)
    return Util.Create("UIStroke", {
        Color = color,
        Transparency = transparency or 0,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
end

-- Small top/bottom edge strips give flat GUI objects a tactile, old Roblox bevel.
function Util.Bevel(parent, theme, options)
    options = options or {}
    local z = options.ZIndex or (parent.ZIndex + 1)
    local top = Util.Create("Frame", {
        Name = "BevelTop",
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.new(1, -2, 0, 1),
        BackgroundColor3 = options.TopColor or theme.BevelLight or Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = options.Transparency or 0.12,
        BorderSizePixel = 0,
        ZIndex = z,
    }, parent)
    local bottom = Util.Create("Frame", {
        Name = "BevelBottom",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 1, 1, -1),
        Size = UDim2.new(1, -2, 0, 1),
        BackgroundColor3 = options.BottomColor or theme.BevelDark or theme.Border,
        BackgroundTransparency = options.Transparency or 0.12,
        BorderSizePixel = 0,
        ZIndex = z,
    }, parent)
    return top, bottom
end

-- UI-only studs. These are tiny raised caps, not a flat dot image.
function Util.StudField(parent, columns, rows, spacing, origin, theme, options)
    options = options or {}
    local startX = origin and origin.X or 0
    local startY = origin and origin.Y or 0
    local size = options.Size or 7
    local z = options.ZIndex or 2
    local transparency = options.Transparency or 0.18
    local folder = Util.Create("Frame", {
        Name = "StudDetail",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        ZIndex = z,
    }, parent)

    for row = 0, rows - 1 do
        for column = 0, columns - 1 do
            local x = startX + column * spacing
            local y = startY + row * spacing
            local shadow = Util.Create("Frame", {
                Name = "StudShadow",
                Position = UDim2.fromOffset(x + 1, y + 2),
                Size = UDim2.fromOffset(size, size),
                BackgroundColor3 = theme.StudShadow,
                BackgroundTransparency = transparency,
                BorderSizePixel = 0,
                ZIndex = z,
            }, folder)
            Util.Corner(shadow, size)
            local cap = Util.Create("Frame", {
                Name = "StudCap",
                Position = UDim2.fromOffset(x, y),
                Size = UDim2.fromOffset(size, size),
                BackgroundColor3 = theme.StudMid,
                BackgroundTransparency = transparency,
                BorderSizePixel = 0,
                ZIndex = z + 1,
            }, folder)
            Util.Corner(cap, size)
            Util.Stroke(cap, theme.StudLight, 0.5, 1)
            Util.Create("Frame", {
                Name = "StudHighlight",
                Position = UDim2.fromOffset(2, 1),
                Size = UDim2.fromOffset(math.max(2, size - 4), 1),
                BackgroundColor3 = theme.StudLight,
                BackgroundTransparency = math.min(0.75, transparency + 0.2),
                BorderSizePixel = 0,
                ZIndex = z + 2,
            }, cap)
        end
    end
    return folder
end

function Util.Tween(instance, duration, goals, style, direction)
    if not instance or not instance.Parent then
        return nil
    end
    local info = TweenInfo.new(
        duration or 0.16,
        style or Enum.EasingStyle.Quad,
        direction or Enum.EasingDirection.Out
    )
    local tween = TweenService:Create(instance, info, goals)
    tween:Play()
    return tween
end

function Util.Text(parent, text, size, color, font, properties)
    local settings = {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color,
        TextSize = size or 13,
        Font = font or Enum.Font.SourceSans,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        BorderSizePixel = 0,
    }
    for key, value in pairs(properties or {}) do
        settings[key] = value
    end
    return Util.Create("TextLabel", settings, parent)
end

function Util.SafeCall(callback, ...)
    if type(callback) ~= "function" then
        return
    end
    local ok, result = pcall(callback, ...)
    if not ok then
        warn("[CinderUI] Callback error: " .. tostring(result))
    end
end

function Util.FormatNumber(value)
    if math.floor(value) == value then
        return tostring(value)
    end
    return string.format("%.2f", value):gsub("0+$", ""):gsub("%.$", "")
end

function Util.AddHover(button, target, normalColor, hoverColor, duration)
    local currentTween
    button.MouseEnter:Connect(function()
        if currentTween then currentTween:Cancel() end
        currentTween = Util.Tween(target, duration or 0.1, {BackgroundColor3 = hoverColor})
    end)
    button.MouseLeave:Connect(function()
        if currentTween then currentTween:Cancel() end
        currentTween = Util.Tween(target, duration or 0.1, {BackgroundColor3 = normalColor})
    end)
end

return Util
