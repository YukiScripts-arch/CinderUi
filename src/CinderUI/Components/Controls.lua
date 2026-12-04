local UserInputService = game:GetService("UserInputService")
local Util = require(script.Parent.Parent.Util)

local Controls = {}

local function callback(section, fn, ...)
    Util.SafeCall(fn, ...)
end

local function makeRow(section, name, description, height)
    local theme = section.Theme
    local row = Util.Create("Frame", {
        Name = "Control_" .. tostring(name or "Item"),
        BackgroundColor3 = theme.Panel,
        BorderSizePixel = 1,
        BorderColor3 = theme.BorderSoft,
        Size = UDim2.new(1, 0, 0, height or 44),
        LayoutOrder = section:_nextLayoutOrder(),
        ClipsDescendants = false,
    }, section.Container)
    Util.Bevel(row, theme, {ZIndex = 2, Transparency = 0.34})

    local title = Util.Text(row, tostring(name or "Control"), 14, theme.Text, theme.FontMedium, {
        Position = UDim2.new(0, 11, 0, description and 4 or 0),
        Size = UDim2.new(0.56, -16, 0, description and 20 or 44),
        TextYAlignment = description and Enum.TextYAlignment.Bottom or Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    if description and description ~= "" then
        Util.Text(row, tostring(description), 11, theme.Muted, theme.Font, {
            Position = UDim2.new(0, 11, 0, 24),
            Size = UDim2.new(0.57, -17, 0, 14),
            TextTruncate = Enum.TextTruncate.AtEnd,
        })
    end
    return row, title
end

local function makeControlButton(parent, name, width, theme)
    local button = Util.Create("TextButton", {
        Name = name or "Action",
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0, width or 82, 0, 27),
        BackgroundColor3 = theme.PanelRaised,
        BorderSizePixel = 1,
        BorderColor3 = theme.Border,
        Text = "",
        ZIndex = 3,
    }, parent)
    Util.Bevel(button, theme, {ZIndex = 4, Transparency = 0.05})
    return button
end

local function setPressed(button, theme, pressed)
    if not button or not button.Parent then return end
    button.BackgroundColor3 = pressed and theme.PanelInset or theme.PanelRaised
    for _, child in ipairs(button:GetChildren()) do
        if child.Name == "BevelTop" then child.BackgroundTransparency = pressed and 0.65 or 0.05 end
        if child.Name == "BevelBottom" then child.BackgroundTransparency = pressed and 0.05 or 0.05 end
    end
end

function Controls.Button(section, options)
    options = options or {}
    local theme = section.Theme
    local row = makeRow(section, options.Name or "Action", options.Description, options.Description and 48 or 44)
    local button = makeControlButton(row, "ActionButton", options.ButtonWidth or 82, theme)
    local label = Util.Text(button, options.ButtonText or "RUN", 12, theme.Text, theme.FontBold, {
        Size = UDim2.fromScale(1, 1),
        TextXAlignment = Enum.TextXAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 5,
    })
    button.MouseEnter:Connect(function()
        section.Sounds:Play("Hover")
        Util.Tween(button, 0.08, {BackgroundColor3 = theme.PanelHover})
    end)
    button.MouseLeave:Connect(function()
        Util.Tween(button, 0.08, {BackgroundColor3 = theme.PanelRaised})
    end)
    button.Activated:Connect(function()
        section.Sounds:Play("Click")
        setPressed(button, theme, true)
        task.delay(0.09, function()
            if button.Parent then setPressed(button, theme, false) end
        end)
        callback(section, options.Callback)
    end)
    return {
        Instance = row,
        Press = function()
            callback(section, options.Callback)
        end,
    }
end

function Controls.Toggle(section, options)
    options = options or {}
    local theme = section.Theme
    local row = makeRow(section, options.Name or "Toggle", options.Description, options.Description and 48 or 44)
    local hitbox = Util.Create("TextButton", {
        Name = "ToggleHitbox",
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -11, 0.5, 0),
        Size = UDim2.fromOffset(25, 25),
        BackgroundColor3 = theme.PanelInset,
        BorderSizePixel = 1,
        BorderColor3 = theme.Border,
        Text = "",
        ZIndex = 3,
    }, row)
    Util.Bevel(hitbox, theme, {ZIndex = 4, Transparency = 0.08})
    local check = Util.Text(hitbox, "✓", 18, theme.AccentDark, theme.FontBold, {
        Size = UDim2.fromScale(1, 1),
        TextXAlignment = Enum.TextXAlignment.Center,
        TextTransparency = 1,
        ZIndex = 5,
    })
    local control = {Value = options.Default == true}

    local function setValue(value, shouldFire)
        control.Value = value == true
        Util.Tween(check, 0.1, {TextTransparency = control.Value and 0 or 1})
        Util.Tween(hitbox, 0.1, {
            BackgroundColor3 = control.Value and theme.AccentSoft or theme.PanelInset,
        })
        if shouldFire then
            section.Sounds:Play("Toggle", control.Value and 1.1 or 0.9)
            callback(section, options.Callback, control.Value)
        end
    end
    hitbox.Activated:Connect(function()
        setValue(not control.Value, true)
    end)
    setValue(control.Value, false)
    control.SetValue = function(_, value, shouldFire) setValue(value, shouldFire == true) end
    control.GetValue = function() return control.Value end
    control.Instance = row
    return control
end

function Controls.Slider(section, options)
    options = options or {}
    local theme = section.Theme
    local minimum = tonumber(options.Min) or 0
    local maximum = tonumber(options.Max) or 100
    if maximum <= minimum then maximum = minimum + 1 end
    local step = math.max(tonumber(options.Step) or 1, 0.000001)
    local row = makeRow(section, options.Name or "Slider", options.Description, options.Description and 61 or 56)

    local valueLabel = Util.Text(row, "", 12, theme.AccentDark, theme.FontBold, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -12, 0, 4),
        Size = UDim2.fromOffset(110, 18),
        TextXAlignment = Enum.TextXAlignment.Right,
    })
    local track = Util.Create("TextButton", {
        Name = "SliderTrack",
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -13, 1, -11),
        Size = UDim2.new(0, 166, 0, 8),
        BackgroundColor3 = theme.PanelInset,
        BorderSizePixel = 1,
        BorderColor3 = theme.Border,
        Text = "",
        ZIndex = 3,
    }, row)
    local fill = Util.Create("Frame", {
        Name = "Fill",
        BackgroundColor3 = theme.Accent,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 0, 1, 0),
        ZIndex = 4,
    }, track)
    local thumb = Util.Create("Frame", {
        Name = "Thumb",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(12, 14),
        BackgroundColor3 = theme.Panel,
        BorderSizePixel = 1,
        BorderColor3 = theme.BorderDark,
        ZIndex = 5,
    }, track)
    Util.Bevel(thumb, theme, {ZIndex = 6, Transparency = 0.05})

    local control = {Value = minimum}
    local dragging = false
    local function setValue(value, shouldFire)
        value = math.clamp(tonumber(value) or minimum, minimum, maximum)
        local stepped = minimum + math.floor(((value - minimum) / step) + 0.5) * step
        stepped = math.clamp(stepped, minimum, maximum)
        control.Value = stepped
        local alpha = (stepped - minimum) / (maximum - minimum)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        thumb.Position = UDim2.new(alpha, 0, 0.5, 0)
        valueLabel.Text = Util.FormatNumber(stepped) .. tostring(options.Suffix or "")
        if shouldFire then callback(section, options.Callback, stepped) end
    end
    local function updateFromX(x)
        local width = math.max(track.AbsoluteSize.X, 1)
        local alpha = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
        setValue(minimum + (maximum - minimum) * alpha, true)
    end
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateFromX(input.Position.X)
            section.Sounds:Play("Click", 0.92)
        end
    end)
    local changed = UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromX(input.Position.X)
        end
    end)
    local ended = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    table.insert(section.Window.Connections, changed)
    table.insert(section.Window.Connections, ended)

    setValue(options.Default ~= nil and options.Default or minimum, false)
    control.SetValue = function(_, value, shouldFire) setValue(value, shouldFire == true) end
    control.GetValue = function() return control.Value end
    control.Instance = row
    return control
end

function Controls.Dropdown(section, options)
    options = options or {}
    local theme = section.Theme
    local choices = options.Options or {}
    local maxVisible = math.clamp(tonumber(options.MaxVisible) or 4, 1, 6)
    local row = makeRow(section, options.Name or "Dropdown", options.Description, 44)
    local button = makeControlButton(row, "DropdownButton", options.Width or 150, theme)
    local selected = Util.Text(button, "", 12, theme.Text, theme.Font, {
        Position = UDim2.new(0, 8, 0, 0),
        Size = UDim2.new(1, -26, 1, 0),
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 5,
    })
    local arrow = Util.Text(button, "▼", 8, theme.Muted, theme.FontBold, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -6, 0, 0),
        Size = UDim2.fromOffset(13, 27),
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 5,
    })
    local popup = Util.Create("ScrollingFrame", {
        Name = "Options",
        Visible = false,
        BackgroundColor3 = theme.Panel,
        BorderSizePixel = 1,
        BorderColor3 = theme.BorderDark,
        Position = UDim2.new(0, 8, 0, 45),
        Size = UDim2.new(1, -16, 0, 0),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = theme.Accent,
        ZIndex = 8,
    }, row)
    Util.Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 1),
    }, popup)

    local control = {Value = nil, Open = false}
    local function close()
        control.Open = false
        Util.Tween(row, 0.12, {Size = UDim2.new(1, 0, 0, 44)})
        Util.Tween(popup, 0.12, {Size = UDim2.new(1, -16, 0, 0)})
        Util.Tween(arrow, 0.1, {Rotation = 0})
        task.delay(0.13, function() if popup.Parent and not control.Open then popup.Visible = false end end)
    end
    local function choose(value, shouldFire)
        control.Value = value
        selected.Text = tostring(value)
        if shouldFire then
            section.Sounds:Play("Click")
            callback(section, options.Callback, value)
        end
        close()
    end
    for index, value in ipairs(choices) do
        local optionButton = Util.Create("TextButton", {
            Name = "Option_" .. tostring(index),
            AutoButtonColor = false,
            BackgroundColor3 = theme.Panel,
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 25),
            Text = "",
            LayoutOrder = index,
            ZIndex = 9,
        }, popup)
        local optionLabel = Util.Text(optionButton, tostring(value), 12, theme.Text, theme.Font, {
            Position = UDim2.new(0, 8, 0, 0),
            Size = UDim2.new(1, -16, 1, 0),
            ZIndex = 10,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })
        optionButton.MouseEnter:Connect(function()
            Util.Tween(optionButton, 0.08, {BackgroundColor3 = theme.AccentSoft})
        end)
        optionButton.MouseLeave:Connect(function()
            Util.Tween(optionButton, 0.08, {BackgroundColor3 = theme.Panel})
        end)
        optionButton.Activated:Connect(function() choose(value, true) end)
    end

    function control.SetOpen(open)
        control.Open = open == true and #choices > 0
        if control.Open then
            popup.Visible = true
            local visibleCount = math.min(#choices, maxVisible)
            local popupHeight = visibleCount * 26 + 2
            Util.Tween(row, 0.14, {Size = UDim2.new(1, 0, 0, 54 + popupHeight)})
            Util.Tween(popup, 0.14, {Size = UDim2.new(1, -16, 0, popupHeight)})
            Util.Tween(arrow, 0.1, {Rotation = 180})
        else
            close()
        end
    end
    button.Activated:Connect(function()
        section.Sounds:Play("Click", 0.96)
        control.SetOpen(not control.Open)
    end)

    local defaultValue = options.Default
    if defaultValue == nil then defaultValue = choices[1] end
    if defaultValue ~= nil then
        choose(defaultValue, false)
    else
        selected.Text = options.Placeholder or "Choose..."
    end
    control.SetValue = function(_, value, shouldFire) choose(value, shouldFire == true) end
    control.GetValue = function() return control.Value end
    control.Instance = row
    return control
end

function Controls.Textbox(section, options)
    options = options or {}
    local theme = section.Theme
    local row = makeRow(section, options.Name or "Textbox", options.Description, options.Description and 48 or 44)
    local input = Util.Create("TextBox", {
        Name = "Input",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0, options.Width or 158, 0, 27),
        BackgroundColor3 = theme.PanelInset,
        BorderSizePixel = 1,
        BorderColor3 = theme.Border,
        ClearTextOnFocus = false,
        Text = tostring(options.Default or ""),
        PlaceholderText = options.Placeholder or "Type here...",
        PlaceholderColor3 = theme.Subtle,
        TextColor3 = theme.Text,
        TextSize = 12,
        Font = theme.Font,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3,
    }, row)
    Util.Create("UIPadding", {
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 7),
    }, input)
    Util.Stroke(input, theme.BorderSoft, 0.25, 1)

    local control = {Value = input.Text}
    input.Focused:Connect(function()
        Util.Tween(input, 0.1, {BackgroundColor3 = theme.PanelHover})
    end)
    input.FocusLost:Connect(function(enterPressed)
        Util.Tween(input, 0.1, {BackgroundColor3 = theme.PanelInset})
        control.Value = input.Text
        if options.FireOnFocusLost ~= false then
            callback(section, options.Callback, input.Text, enterPressed)
        end
    end)
    control.SetValue = function(_, value, shouldFire)
        control.Value = tostring(value or "")
        input.Text = control.Value
        if shouldFire then callback(section, options.Callback, control.Value, false) end
    end
    control.GetValue = function() return input.Text end
    control.Instance = row
    control.TextBox = input
    return control
end

function Controls.Keybind(section, options)
    options = options or {}
    local theme = section.Theme
    local row = makeRow(section, options.Name or "Keybind", options.Description, options.Description and 48 or 44)
    local button = makeControlButton(row, "KeyButton", 96, theme)
    local label = Util.Text(button, "", 12, theme.AccentDark, theme.FontBold, {
        Size = UDim2.fromScale(1, 1),
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 5,
    })
    local control = {Value = options.Default or Enum.KeyCode.RightShift, Listening = false}
    local function displayKey(key)
        if typeof(key) == "EnumItem" then return key.Name end
        return tostring(key)
    end
    label.Text = displayKey(control.Value)

    button.Activated:Connect(function()
        control.Listening = true
        label.Text = "PRESS KEY"
        section.Sounds:Play("Click")
    end)
    local connection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if control.Listening then
            if input.KeyCode == Enum.KeyCode.Escape then
                control.Listening = false
                label.Text = displayKey(control.Value)
                return
            end
            if input.UserInputType == Enum.UserInputType.Keyboard then
                control.Listening = false
                control.Value = input.KeyCode
                label.Text = displayKey(control.Value)
                section.Sounds:Play("Toggle")
                callback(section, options.Changed, control.Value)
            end
            return
        end
        if gameProcessed or UserInputService:GetFocusedTextBox() then return end
        if input.KeyCode == control.Value then
            callback(section, options.Callback, input.KeyCode)
        end
    end)
    table.insert(section.Window.Connections, connection)
    control.SetValue = function(_, value)
        if typeof(value) == "EnumItem" then
            control.Value = value
            label.Text = displayKey(value)
        end
    end
    control.GetValue = function() return control.Value end
    control.Instance = row
    return control
end

function Controls.Paragraph(section, options)
    options = options or {}
    local theme = section.Theme
    local row = Util.Create("Frame", {
        Name = "Paragraph",
        BackgroundColor3 = theme.PanelRaised,
        BorderSizePixel = 1,
        BorderColor3 = theme.BorderSoft,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = section:_nextLayoutOrder(),
    }, section.Container)
    Util.Bevel(row, theme, {ZIndex = 2, Transparency = 0.45})
    Util.Create("UIPadding", {
        PaddingTop = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 9),
        PaddingLeft = UDim.new(0, 11),
        PaddingRight = UDim.new(0, 11),
    }, row)
    Util.Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 3),
    }, row)
    Util.Text(row, tostring(options.Title or "NOTE"), 13, theme.AccentDark, theme.FontBold, {
        Size = UDim2.new(1, 0, 0, 16),
        LayoutOrder = 1,
    })
    Util.Text(row, tostring(options.Content or ""), 12, theme.Muted, theme.Font, {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = 2,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
    })
    return {Instance = row}
end

function Controls.Divider(section)
    local holder = Util.Create("Frame", {
        Name = "Divider",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 7),
        LayoutOrder = section:_nextLayoutOrder(),
    }, section.Container)
    Util.Create("Frame", {
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = section.Theme.BorderSoft,
        BorderSizePixel = 0,
    }, holder)
    return {Instance = holder}
end

return Controls
