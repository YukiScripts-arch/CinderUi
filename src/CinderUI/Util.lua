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
        CornerRadius = UDim.new(0, radius or 8),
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
        Font = font or Enum.Font.Gotham,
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
        if currentTween then
            currentTween:Cancel()
        end
        currentTween = Util.Tween(target, duration or 0.12, {
            BackgroundColor3 = hoverColor,
        })
    end)

    button.MouseLeave:Connect(function()
        if currentTween then
            currentTween:Cancel()
        end
        currentTween = Util.Tween(target, duration or 0.12, {
            BackgroundColor3 = normalColor,
        })
    end)
end

return Util
