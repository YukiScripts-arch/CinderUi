local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Util = require(script.Parent.Parent.Util)
local Sounds = require(script.Parent.Parent.Sounds)
local Tab = require(script.Parent.Tab)

local Window = {}
Window.__index = Window

local function mergeTheme(defaults, overrides)
    local theme = table.clone(defaults)
    for key, value in pairs(overrides or {}) do theme[key] = value end
    return theme
end

local function makeTitleButton(parent, text, rightOffset, theme, name)
    local button = Util.Create("TextButton", {
        Name = name,
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, rightOffset, 0.5, 0),
        Size = UDim2.fromOffset(24, 24),
        BackgroundColor3 = theme.AccentDark,
        BorderSizePixel = 1,
        BorderColor3 = theme.AccentSoft,
        Text = text,
        TextColor3 = Color3.fromRGB(244, 247, 249),
        TextSize = 16,
        Font = theme.FontBold,
        ZIndex = 8,
    }, parent)
    Util.Bevel(button, theme, {
        ZIndex = 9,
        TopColor = Color3.fromRGB(193, 215, 231),
        BottomColor = Color3.fromRGB(23, 59, 89),
        Transparency = 0.22,
    })
    button.MouseEnter:Connect(function()
        Util.Tween(button, 0.08, {BackgroundColor3 = theme.Accent})
    end)
    button.MouseLeave:Connect(function()
        Util.Tween(button, 0.08, {BackgroundColor3 = theme.AccentDark})
    end)
    return button
end

function Window.new(options, defaultTheme)
    options = options or {}
    local player = Players.LocalPlayer
    assert(player, "CinderUI must be created from a LocalScript")
    local playerGui = player:WaitForChild("PlayerGui")

    local self = setmetatable({}, Window)
    self.Theme = mergeTheme(defaultTheme, options.Theme)
    if options.AccentColor then self.Theme.Accent = options.AccentColor end
    self.Tabs = {}
    self.Connections = {}
    self.Destroyed = false
    self.Minimized = false
    self.ExpandedSize = options.Size or UDim2.fromOffset(760, 480)
    self.Sounds = Sounds.new(options.SoundIds, options.SoundVolume, options.AmbientSoundId, options.AmbientVolume)

    local screenGui = Util.Create("ScreenGui", {
        Name = options.GuiName or "CinderUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = options.DisplayOrder or 30,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, playerGui)
    self.ScreenGui = screenGui

    local root = Util.Create("CanvasGroup", {
        Name = "Root",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = self.ExpandedSize,
        BackgroundTransparency = 1,
        GroupTransparency = 1,
    }, screenGui)
    self.Root = root
    self.RootScale = Util.Create("UIScale", {Scale = 0.97}, root)
    Util.Create("UISizeConstraint", {
        MinSize = Vector2.new(540, 340),
        MaxSize = Vector2.new(1000, 700),
    }, root)

    Util.Create("Frame", {
        Name = "Shadow",
        Position = UDim2.new(0, 5, 0, 6),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(25, 31, 36),
        BackgroundTransparency = 0.48,
        BorderSizePixel = 0,
        ZIndex = 0,
    }, root)

    local shell = Util.Create("Frame", {
        Name = "Shell",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = self.Theme.BorderDark,
        BorderSizePixel = 1,
        BorderColor3 = self.Theme.BorderDark,
        ClipsDescendants = true,
        ZIndex = 1,
    }, root)
    self.Shell = shell

    local topbar = Util.Create("Frame", {
        Name = "Topbar",
        Active = true,
        Size = UDim2.new(1, -2, 0, 42),
        Position = UDim2.fromOffset(1, 1),
        BackgroundColor3 = self.Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, shell)
    self.Topbar = topbar
    Util.Create("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(75, 139, 184)),
            ColorSequenceKeypoint.new(1, self.Theme.AccentDark),
        }),
    }, topbar)
    Util.Create("Frame", {
        Name = "TitlebarBottomEdge",
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Color3.fromRGB(24, 60, 91),
        BorderSizePixel = 0,
        ZIndex = 3,
    }, topbar)

    -- A tiny, blocky mark instead of a glossy logo treatment.
    local mark = Util.Create("Frame", {
        Name = "BrickMark",
        Position = UDim2.new(0, 12, 0.5, -10),
        Size = UDim2.fromOffset(20, 20),
        BackgroundColor3 = Color3.fromRGB(239, 243, 246),
        BorderSizePixel = 1,
        BorderColor3 = Color3.fromRGB(19, 54, 82),
        Rotation = -8,
        ZIndex = 4,
    }, topbar)
    Util.Create("Frame", {
        Position = UDim2.fromOffset(5, 5),
        Size = UDim2.fromOffset(10, 10),
        BackgroundColor3 = self.Theme.AccentDark,
        BorderSizePixel = 0,
        Rotation = 12,
        ZIndex = 5,
    }, mark)

    Util.Text(topbar, options.Title or "CINDER UI", 17, Color3.fromRGB(248, 250, 252), self.Theme.FontBold, {
        Position = UDim2.new(0, 43, 0, 3),
        Size = UDim2.new(0, 260, 0, 21),
        TextStrokeTransparency = 0.9,
        TextStrokeColor3 = Color3.fromRGB(15, 43, 66),
        ZIndex = 4,
    })
    Util.Text(topbar, options.Subtitle or "CLASSIC BRICK INTERFACE", 10, Color3.fromRGB(202, 220, 234), self.Theme.FontMedium, {
        Position = UDim2.new(0, 44, 0, 23),
        Size = UDim2.new(0, 290, 0, 13),
        ZIndex = 4,
    })

    Util.StudField(topbar, 7, 1, 13, Vector2.new(385, 17), self.Theme, {
        Size = 7,
        ZIndex = 4,
        Transparency = 0.48,
    })

    local status = Util.Create("Frame", {
        Name = "Status",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -65, 0.5, 0),
        Size = UDim2.fromOffset(92, 22),
        BackgroundColor3 = self.Theme.AccentDark,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 1,
        BorderColor3 = Color3.fromRGB(120, 162, 193),
        ZIndex = 4,
    }, topbar)
    Util.Create("Frame", {
        Position = UDim2.new(0, 7, 0.5, -3),
        Size = UDim2.fromOffset(6, 6),
        BackgroundColor3 = self.Theme.Success,
        BorderSizePixel = 1,
        BorderColor3 = Color3.fromRGB(189, 225, 202),
        ZIndex = 5,
    }, status)
    Util.Text(status, options.StatusText or "CONNECTED", 10, Color3.fromRGB(232, 241, 247), self.Theme.FontBold, {
        Position = UDim2.new(0, 19, 0, 0),
        Size = UDim2.new(1, -22, 1, 0),
        ZIndex = 5,
    })

    local minimizeButton = makeTitleButton(topbar, "_", -35, self.Theme, "Minimize")
    local closeButton = makeTitleButton(topbar, "×", -7, self.Theme, "Close")
    minimizeButton.Activated:Connect(function()
        self:SetMinimized(not self.Minimized)
        self.Sounds:Play("Click", 0.9)
    end)
    closeButton.Activated:Connect(function()
        self:SetVisible(false)
    end)

    local body = Util.Create("Frame", {
        Name = "Body",
        Position = UDim2.new(0, 1, 0, 43),
        Size = UDim2.new(1, -2, 1, -44),
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, shell)
    self.MainBody = body

    local sidebar = Util.Create("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 151, 1, 0),
        BackgroundColor3 = self.Theme.PanelInset,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, body)
    self.Sidebar = sidebar
    Util.Create("Frame", {
        Position = UDim2.new(1, -1, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = self.Theme.Border,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, sidebar)

    Util.Text(sidebar, "CONTENTS", 12, self.Theme.AccentDark, self.Theme.FontBold, {
        Position = UDim2.new(0, 13, 0, 12),
        Size = UDim2.new(1, -25, 0, 19),
    })
    Util.Create("Frame", {
        Position = UDim2.new(0, 12, 0, 34),
        Size = UDim2.new(1, -25, 0, 1),
        BackgroundColor3 = self.Theme.BorderSoft,
        BorderSizePixel = 0,
    }, sidebar)

    local tabList = Util.Create("Frame", {
        Name = "TabList",
        Position = UDim2.new(0, 8, 0, 44),
        Size = UDim2.new(1, -17, 1, -114),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, sidebar)
    self.TabList = tabList
    Util.Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 3),
    }, tabList)

    local studPlate = Util.Create("Frame", {
        Name = "StudPlate",
        Position = UDim2.new(0, 7, 1, -57),
        Size = UDim2.fromOffset(92, 27),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, sidebar)
    Util.StudField(studPlate, 6, 2, 13, Vector2.new(4, 3), self.Theme, {
        Size = 6,
        ZIndex = 3,
        Transparency = 0.57,
    })
    Util.Text(sidebar, "CINDER  /  01", 10, self.Theme.Subtle, self.Theme.FontMedium, {
        Position = UDim2.new(0, 12, 1, -20),
        Size = UDim2.new(1, -22, 0, 13),
    })

    local content = Util.Create("Frame", {
        Name = "Content",
        Position = UDim2.new(0, 151, 0, 0),
        Size = UDim2.new(1, -151, 1, 0),
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, body)
    self.Content = content

    local header = Util.Create("Frame", {
        Name = "ContentHeader",
        Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = self.Theme.Panel,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, content)
    Util.Text(header, "OVERVIEW", 14, self.Theme.AccentDark, self.Theme.FontBold, {
        Position = UDim2.new(0, 17, 0, 1),
        Size = UDim2.new(0.55, 0, 1, -2),
    })
    Util.Text(header, "LOCAL CLIENT  /  UI KIT", 10, self.Theme.Subtle, self.Theme.FontMedium, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -17, 0, 1),
        Size = UDim2.new(0, 190, 1, -2),
        TextXAlignment = Enum.TextXAlignment.Right,
    })
    Util.Create("Frame", {
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = self.Theme.BorderSoft,
        BorderSizePixel = 0,
    }, header)

    local pages = Util.Create("Frame", {
        Name = "Pages",
        Position = UDim2.new(0, 16, 0, 50),
        Size = UDim2.new(1, -32, 1, -77),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 2,
    }, content)
    self.Pages = pages

    local footer = Util.Create("Frame", {
        Name = "Footer",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 21),
        BackgroundColor3 = self.Theme.PanelRaised,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, content)
    Util.Create("Frame", {
        Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = self.Theme.BorderSoft,
        BorderSizePixel = 0,
    }, footer)
    Util.Text(footer, "READY", 10, self.Theme.Success, self.Theme.FontBold, {
        Position = UDim2.new(0, 16, 0, 0),
        Size = UDim2.fromOffset(60, 21),
    })
    Util.Text(footer, "BUILT WITH CINDER", 9, self.Theme.Subtle, self.Theme.FontMedium, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -16, 0, 0),
        Size = UDim2.fromOffset(130, 21),
        TextXAlignment = Enum.TextXAlignment.Right,
    })

    local notifications = Util.Create("Frame", {
        Name = "Notifications",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -18, 0, 18),
        Size = UDim2.fromOffset(285, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 50,
    }, screenGui)
    self.Notifications = notifications
    Util.Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 7),
    }, notifications)

    -- Dragging is bound to the title strip. Controls in the titlebar remain clickable.
    local dragging = false
    local dragInput
    local dragStart
    local startPosition
    topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = root.Position
            dragInput = input
        end
    end)
    local dragChanged = UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            root.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)
    local dragEnded = UserInputService.InputEnded:Connect(function(input)
        if input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
            dragInput = nil
        end
    end)
    table.insert(self.Connections, dragChanged)
    table.insert(self.Connections, dragEnded)

    Util.Tween(root, 0.24, {GroupTransparency = 0}, Enum.EasingStyle.Quart)
    Util.Tween(self.RootScale, 0.24, {Scale = 1}, Enum.EasingStyle.Quart)
    self.Sounds:Play("Open", 0.95)
    return self
end

function Window:CreateTab(options)
    assert(not self.Destroyed, "Cannot create a tab on a destroyed CinderUI window")
    return Tab.new(self, options)
end

function Window:SetVisible(visible)
    if self.Destroyed then return end
    self._visibilityToken = (self._visibilityToken or 0) + 1
    local token = self._visibilityToken
    if visible then
        self.Root.Visible = true
        self.Root.GroupTransparency = 1
        self.RootScale.Scale = 0.97
        Util.Tween(self.Root, 0.18, {GroupTransparency = 0}, Enum.EasingStyle.Quart)
        Util.Tween(self.RootScale, 0.18, {Scale = 1}, Enum.EasingStyle.Quart)
        self.Sounds:Play("Open", 0.98)
    else
        Util.Tween(self.Root, 0.14, {GroupTransparency = 1})
        Util.Tween(self.RootScale, 0.14, {Scale = 0.98})
        self.Sounds:Play("Close", 0.92)
        task.delay(0.16, function()
            if not self.Destroyed and self._visibilityToken == token then
                self.Root.Visible = false
            end
        end)
    end
end

function Window:SetMinimized(minimized)
    if self.Destroyed then return end
    self.Minimized = minimized == true
    if self.Minimized then
        self.MainBody.Visible = false
        Util.Tween(self.Root, 0.16, {Size = UDim2.new(self.ExpandedSize.X.Scale, self.ExpandedSize.X.Offset, 0, 44)})
    else
        self.Root.Size = self.ExpandedSize
        self.MainBody.Visible = true
    end
end

function Window:ToggleVisible()
    self:SetVisible(not self.Root.Visible)
end

function Window:Notify(options)
    options = options or {}
    if self.Destroyed then return end
    local theme = self.Theme
    local toast = Util.Create("CanvasGroup", {
        Name = "Toast",
        Size = UDim2.fromOffset(270, 67),
        BackgroundTransparency = 1,
        GroupTransparency = 1,
        ZIndex = 51,
        LayoutOrder = -math.floor(os.clock() * 1000),
    }, self.Notifications)
    local card = Util.Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = theme.Panel,
        BorderSizePixel = 1,
        BorderColor3 = theme.BorderDark,
        ZIndex = 51,
    }, toast)
    Util.Bevel(card, theme, {ZIndex = 52, Transparency = 0.24})
    Util.Create("Frame", {
        Size = UDim2.new(0, 5, 1, -2),
        Position = UDim2.new(0, 1, 0, 1),
        BackgroundColor3 = options.Color or theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 53,
    }, card)
    Util.Text(card, tostring(options.Title or "CINDER UI"), 14, theme.Text, theme.FontBold, {
        Position = UDim2.new(0, 15, 0, 8),
        Size = UDim2.new(1, -24, 0, 19),
        ZIndex = 54,
    })
    Util.Text(card, tostring(options.Content or ""), 12, theme.Muted, theme.Font, {
        Position = UDim2.new(0, 15, 0, 30),
        Size = UDim2.new(1, -24, 0, 27),
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
        ZIndex = 54,
    })

    self.Sounds:Play("Notify", 1.05)
    Util.Tween(toast, 0.16, {GroupTransparency = 0})
    local duration = math.max(tonumber(options.Duration) or 3, 0.5)
    task.delay(duration, function()
        if toast.Parent then
            Util.Tween(toast, 0.15, {GroupTransparency = 1})
            task.delay(0.17, function()
                if toast.Parent then toast:Destroy() end
            end)
        end
    end)
    return toast
end

function Window:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    for _, connection in ipairs(self.Connections) do
        if connection.Connected then connection:Disconnect() end
    end
    table.clear(self.Connections)
    self.Sounds:Destroy()
    if self.ScreenGui then self.ScreenGui:Destroy() end
end

return Window
