local UserInputService = game:GetService("UserInputService")
local Util = require(script.Parent.Parent.Util)

local Controls = {}

local function callback(section, fn, ...)
    Util.SafeCall(fn, ...)
end

local function makeRow(section, name, description, height)
    local theme = section.Theme
    local order = section:_nextLayoutOrder()
    local row = Util.Create("Frame", {
        Name = "Control_" .. tostring(name or "Item"),
        BackgroundColor3 = theme.Panel,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, height or 48),
        LayoutOrder = order,
        ClipsDescendants = false,
    }, section.Container)
    Util.Corner(row, 7)
    Util.Stroke(row, theme.BorderSoft, 0.15, 1)

    local title = Util.Text(row, tostring(name or "Control"), 12, theme.Text, theme.FontMedium, {
        Position = UDim2.new(0, 13, 0, description and 7 or 0),
        Size = UDim2.new(0.53, -15, 0, description and 18 or 48),
        TextYAlignment = description and Enum.TextYAlignment.Bottom or Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    if description and description ~= "" then
        Util.Text(row, tostring(description), 10, theme.Muted, theme.Font, {
            Position = UDim2.new(0, 13, 0, 26),
            Size = UDim2.new(0.54, -17, 0, 13),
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
        Position = UDim2.new(1, -11, 0.5, 0),
        Size = UDim2.new(0, width or 74, 0, 27),
        BackgroundColor3 = theme.PanelRaised,
        BorderSizePixel = 0,
        Text = "",
    }, parent)
    Util.Corner(button, 5)
    Util.Stroke(button, theme.Border, 0.1, 1)
    return button
end

function Controls.Button(section, options)
    options = options or {}
    local theme = section.Theme
    local row = makeRow(section, options.Name or "Action", options.Description, options.Description and 50 or 46)
    local button = makeControlButton(row, "ActionButton", options.ButtonWidth or 76, theme)
    local buttonLabel = Util.Text(button, options.ButtonText or "RUN", 9, theme.Accent, theme.FontBold, {
        Size = UDim2.fromScale(1, 1),
        TextXAlignment = Enum.TextXAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    Util.AddHover(button, button, theme.PanelRaised, theme.PanelHover)
    button.Activated:Connect(function()
        section.Sounds:Play("Click")
        Util.Tween(button, 0.08, {BackgroundColor3 = theme.AccentSoft})
        task.delay(0.09, function()
            if button.Parent then
                Util.Tween(button, 0.12, {BackgroundColor3 = theme.PanelRaised})
            end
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
    local row = makeRow(section, options.Name or "Toggle", options.Description, options.Description and 50 or 46)
    local hitbox = Util.Create("TextButton", {
        Name = "ToggleHitbox",
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.new(0, 46, 0, 28),
        BackgroundTransparency = 1,
        Text = "",
    }, row)
    local track = Util.Create("Frame", {
        BackgroundColor3 = theme.PanelRaised,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 2, 0, 4),
        Size = UDim2.new(1, -4, 1, -8),
    }, hitbox)
    Util.Corner(track, 20)
    Util.Stroke(track, theme.Border, 0.05, 1)
    local knob = Util.Create("Frame", {
        BackgroundColor3 = theme.Muted,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 3, 0.5, -7),
        Size = UDim2.fromOffset(14, 14),
    }, track)
    Util.Corner(knob, 20)

    local control = {Value = options.Default == true}
    local function setValue(value, shouldFire)
        control.Value = value == true
        Util.Tween(track, 0.16, {
            BackgroundColor3 = control.Value and theme.AccentSoft or theme.PanelRaised,
        })
        Util.Tween(knob, 0.16, {
            Position = control.Value and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
            BackgroundColor3 = control.Value and theme.Accent or theme.Muted,
        })
        if shouldFire then
            section.Sounds:Play("Toggle", control.Value and 1.04 or 0.92)
            callback(section, options.Callback, control.Value)
        end
    end

    hitbox.Activated:Connect(function()
        setValue(not control.Value, true)
    end)
    setValue(control.Value, false)

    control.SetValue = function(_, value, shouldFire)
        setValue(value, shouldFire == true)
    end
    control.GetValue = function()
        return control.Value
    end
    control.Instance = row
    return control
end

function Controls.Slider(section, options)
    options = options or {}
    local theme = section.Theme
    local minimum = tonumber(options.Min) or 0
    local maximum = tonumber(options.Max) or 100
    if maximum <= minimum then
        maximum = minimum + 1
    end
    local step = math.max(tonumber(options.Step) or 1, 0.000001)
    local row = makeRow(section, options.Name or "Slider", options.Description, 58)

    local valueLabel = Util.Text(row, "", 10, theme.Accent, theme.FontMedium, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -14, 0, 6),
        Size = UDim2.new(0, 105, 0, 16),
        TextXAlignment = Enum.TextXAlignment.Right,
    })

    local track = Util.Create("TextButton", {
        Name = "SliderTrack",
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -14, 1, -12),
        Size = UDim2.new(0, 164, 0, 5),
        BackgroundColor3 = theme.Border,
        BorderSizePixel = 0,
        Text = "",
    }, row)
    Util.Corner(track, 8)
    local fill = Util.Create("Frame", {
        BackgroundColor3 = theme.Accent,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 0, 1, 0),
    }, track)
    Util.Corner(fill, 8)
    local thumb = Util.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(11, 11),
        BackgroundColor3 = theme.Text,
        BorderSizePixel = 0,
    }, track)
    Util.Corner(thumb, 10)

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
        if shouldFire then
            callback(section, options.Callback, stepped)
        end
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
            section.Sounds:Play("Click", 0.9)
        end
    end)
    local sliderChanged = UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromX(input.Position.X)
        end
    end)
    local sliderEnded = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    table.insert(section.Window.Connections, sliderChanged)
    table.insert(section.Window.Connections, sliderEnded)

    setValue(options.Default ~= nil and options.Default or minimum, false)
    control.SetValue = function(_, value, shouldFire)
        setValue(value, shouldFire == true)
    end
    control.GetValue = function()
        return control.Value
    end
    control.Instance = row
    return control
end

function Controls.Dropdown(section, options)
    options = options or {}
    local theme = section.Theme
    local choices = options.Options or {}
    local maxVisible = math.clamp(tonumber(options.MaxVisible) or 4, 1, 6)
    local row = makeRow(section, options.Name or "Dropdown", options.Description, 46)
    local button = makeControlButton(row, "DropdownButton", 144, theme)
    local selected = Util.Text(button, "", 10, theme.Text, theme.FontMedium, {
        Position = UDim2.new(0, 9, 0, 0),
        Size = UDim2.new(1, -27, 1, 0),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local arrow = Util.Text(button, "⌄", 14, theme.Muted, theme.FontMedium, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -7, 0, 0),
        Size = UDim2.new(0, 15, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Center,
    })

    local popup = Util.Create("ScrollingFrame", {
        Name = "Options",
        Visible = false,
        BackgroundColor3 = theme.PanelRaised,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 9, 0, 43),
        Size = UDim2.new(1, -18, 0, 0),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = theme.Accent,
        ZIndex = 5,
    }, row)
    Util.Corner(popup, 6)
    Util.Stroke(popup, theme.Border, 0, 1)
    Util.Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 2),
    }, popup)
    Util.Create("UIPadding", {
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 4),
        PaddingLeft = UDim.new(0, 4),
        PaddingRight = UDim.new(0, 4),
    }, popup)

    local control = {Value = nil, Open = false}
    local function choose(value, shouldFire)
        control.Value = value
        selected.Text = tostring(value)
        if shouldFire then
            section.Sounds:Play("Click")
            callback(section, options.Callback, value)
        end
        control.SetOpen(false)
    end

    local function addOption(value, index)
        local optionButton = Util.Create("TextButton", {
            Name = "Option_" .. tostring(index),
            AutoButtonColor = false,
            BackgroundColor3 = theme.PanelRaised,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 25),
            Text = "",
            LayoutOrder = index,
            ZIndex = 6,
        }, popup)
        local optionLabel = Util.Text(optionButton, tostring(value), 10, theme.Text, theme.Font, {
            Position = UDim2.new(0, 8, 0, 0),
            Size = UDim2.new(1, -16, 1, 0),
            ZIndex = 7,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })
        optionButton.MouseEnter:Connect(function()
            Util.Tween(optionButton, 0.1, {BackgroundTransparency = 0})
        end)
        optionButton.MouseLeave:Connect(function()
            Util.Tween(optionButton, 0.1, {BackgroundTransparency = 1})
        end)
        optionButton.Activated:Connect(function()
            choose(value, true)
        end)
    end

    for index, value in ipairs(choices) do
        addOption(value, index)
    end

    function control.SetOpen(open)
        control.Open = open == true and #choices > 0
        popup.Visible = control.Open
        local visibleCount = math.min(#choices, maxVisible)
        local popupHeight = visibleCount * 27 + 8
        Util.Tween(row, 0.16, {Size = UDim2.new(1, 0, 0, control.Open and (54 + popupHeight) or 46)})
        Util.Tween(popup, 0.16, {Size = UDim2.new(1, -18, 0, control.Open and popupHeight or 0)})
        Util.Tween(arrow, 0.12, {Rotation = control.Open and 180 or 0})
    end

    button.Activated:Connect(function()
        section.Sounds:Play("Click", 0.94)
        control.SetOpen(not control.Open)
    end)

    local defaultValue = options.Default
    if defaultValue == nil then
        defaultValue = choices[1]
    end
    if defaultValue ~= nil then
        choose(defaultValue, false)
    else
        selected.Text = options.Placeholder or "Select an option"
    end

    control.SetValue = function(_, value, shouldFire)
        choose(value, shouldFire == true)
    end
    control.GetValue = function()
        return control.Value
    end
    control.Instance = row
    return control
end

function Controls.Textbox(section, options)
    options = options or {}
    local theme = section.Theme
    local row = makeRow(section, options.Name or "Textbox", options.Description, options.Description and 50 or 46)
    local input = Util.Create("TextBox", {
        Name = "Input",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -11, 0.5, 0),
        Size = UDim2.new(0, options.Width or 166, 0, 28),
        BackgroundColor3 = theme.PanelRaised,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        Text = tostring(options.Default or ""),
        PlaceholderText = options.Placeholder or "Type here...",
        PlaceholderColor3 = theme.Subtle,
        TextColor3 = theme.Text,
        TextSize = 10,
        Font = theme.Font,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    Util.Corner(input, 5)
    Util.Stroke(input, theme.Border, 0.1, 1)
    Util.Create("UIPadding", {
        PaddingLeft = UDim.new(0, 9),
        PaddingRight = UDim.new(0, 8),
    }, input)

    local control = {Value = input.Text}
    input.Focused:Connect(function()
        Util.Tween(input, 0.12, {BackgroundColor3 = theme.PanelHover})
    end)
    input.FocusLost:Connect(function(enterPressed)
        Util.Tween(input, 0.12, {BackgroundColor3 = theme.PanelRaised})
        control.Value = input.Text
        if options.FireOnFocusLost ~= false then
            callback(section, options.Callback, input.Text, enterPressed)
        end
    end)

    control.SetValue = function(_, value, shouldFire)
        control.Value = tostring(value or "")
        input.Text = control.Value
        if shouldFire then
            callback(section, options.Callback, control.Value, false)
        end
    end
    control.GetValue = function()
        return input.Text
    end
    control.Instance = row
    control.TextBox = input
    return control
end

function Controls.Keybind(section, options)
    options = options or {}
    local theme = section.Theme
    local row = makeRow(section, options.Name or "Keybind", options.Description, options.Description and 50 or 46)
    local button = makeControlButton(row, "KeyButton", 88, theme)
    local label = Util.Text(button, "", 10, theme.Accent, theme.FontBold, {
        Size = UDim2.fromScale(1, 1),
        TextXAlignment = Enum.TextXAlignment.Center,
    })

    local control = {
        Value = options.Default or Enum.KeyCode.RightShift,
        Listening = false,
    }

    local function displayKey(key)
        if typeof(key) == "EnumItem" then
            return key.Name
        end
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

        if gameProcessed or UserInputService:GetFocusedTextBox() then
            return
        end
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
    control.GetValue = function()
        return control.Value
    end
    control.Instance = row
    return control
end

function Controls.Paragraph(section, options)
    options = options or {}
    local theme = section.Theme
    local row = Util.Create("Frame", {
        Name = "Paragraph",
        BackgroundColor3 = theme.Panel,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = section:_nextLayoutOrder(),
    }, section.Container)
    Util.Corner(row, 7)
    Util.Stroke(row, theme.BorderSoft, 0.2, 1)
    Util.Create("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 11),
        PaddingLeft = UDim.new(0, 13),
        PaddingRight = UDim.new(0, 13),
    }, row)
    Util.Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
    }, row)
    Util.Text(row, tostring(options.Title or "NOTE"), 10, theme.Accent, theme.FontBold, {
        Size = UDim2.new(1, 0, 0, 15),
        LayoutOrder = 1,
    })
    Util.Text(row, tostring(options.Content or ""), 11, theme.Muted, theme.Font, {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = 2,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
    })
    return {Instance = row}
end

function Controls.Divider(section)
    local line = Util.Create("Frame", {
        Name = "Divider",
        BackgroundColor3 = section.Theme.BorderSoft,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 1),
        LayoutOrder = section:_nextLayoutOrder(),
    }, section.Container)
    return {Instance = line}
end

return Controls
