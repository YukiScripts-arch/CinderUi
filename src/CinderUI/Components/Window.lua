local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Util = require(script.Parent.Parent.Util)
local Sounds = require(script.Parent.Parent.Sounds)
local Tab = require(script.Parent.Tab)

local Window = {}
Window.__index = Window

local function mergeTheme(defaults, overrides)
    local theme = table.clone(defaults)
    for key, value in pairs(overrides or {}) do
        theme[key] = value
    end
    return theme
end

function Window.new(options, defaultTheme)
    options = options or {}

    local player = Players.LocalPlayer
    assert(player, "CinderUI must be created from a LocalScript")
    local playerGui = player:WaitForChild("PlayerGui")

    local self = setmetatable({}, Window)
    self.Theme = mergeTheme(defaultTheme, options.Theme)
    if options.AccentColor then
        self.Theme.Accent = options.AccentColor
    end
    self.Tabs = {}
    self.Connections = {}
    self.Destroyed = false
    self.Sounds = Sounds.new(options.SoundIds, options.SoundVolume, options.AmbientSoundId, options.AmbientVolume)

    local screenGui = Util.Create("ScreenGui", {
        Name = options.GuiName or "CinderUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = false,
        DisplayOrder = options.DisplayOrder or 30,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, playerGui)
    self.ScreenGui = screenGui

    local root = Util.Create("CanvasGroup", {
        Name = "Root",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = options.Size or UDim2.fromOffset(720, 470),
        BackgroundTransparency = 1,
        GroupTransparency = 1,
    }, screenGui)
    self.Root = root
    local rootScale = Util.Create("UIScale", {Scale = 0.985}, root)
    self.RootScale = rootScale

    local shadow = Util.Create("Frame", {
        Name = "Shadow",
        Position = UDim2.new(0, 0, 0, 7),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.52,
        BorderSizePixel = 0,
        ZIndex = 0,
    }, root)
    Util.Corner(shadow, 11)

    local shell = Util.Create("Frame", {
        Name = "Shell",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 1,
    }, root)
    self.Shell = shell
    Util.Corner(shell, 10)
    Util.Stroke(shell, self.Theme.Border, 0.05, 1)

    local topbar = Util.Create("Frame", {
        Name = "Topbar",
        Active = true,
        Size = UDim2.new(1, 0, 0, 59),
        BackgroundColor3 = self.Theme.Panel,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, shell)
    self.Topbar = topbar

    local brandMark = Util.Create("Frame", {
        Name = "BrandMark",
        Position = UDim2.new(0, 18, 0, 16),
        Size = UDim2.fromOffset(27, 27),
        BackgroundColor3 = self.Theme.AccentSoft,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, topbar)
    Util.Corner(brandMark, 6)
    Util.Text(brandMark, "C", 15, self.Theme.Accent, self.Theme.FontBold, {
        Size = UDim2.fromScale(1, 1),
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 4,
    })

    Util.Text(topbar, options.Title or "CINDER", 13, self.Theme.Text, self.Theme.FontBold, {
        Position = UDim2.new(0, 56, 0, 10),
        Size = UDim2.new(0, 220, 0, 19),
        ZIndex = 3,
    })
    Util.Text(topbar, options.Subtitle or "A SMALL TOOLKIT FOR BIG IDEAS", 8, self.Theme.Muted, self.Theme.FontMedium, {
        Position = UDim2.new(0, 57, 0, 30),
        Size = UDim2.new(0, 300, 0, 13),
        ZIndex = 3,
    })

    local status = Util.Create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -19, 0.5, 0),
        Size = UDim2.fromOffset(105, 23),
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, topbar)
    Util.Corner(status, 5)
    Util.Stroke(status, self.Theme.BorderSoft, 0.1, 1)
    local dot = Util.Create("Frame", {
        Position = UDim2.new(0, 9, 0.5, -3),
        Size = UDim2.fromOffset(6, 6),
        BackgroundColor3 = self.Theme.Success,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, status)
    Util.Corner(dot, 5)
    Util.Text(status, options.StatusText or "CLIENT READY", 8, self.Theme.Muted, self.Theme.FontBold, {
        Position = UDim2.new(0, 21, 0, 0),
        Size = UDim2.new(1, -25, 1, 0),
        ZIndex = 4,
    })

    local sidebar = Util.Create("Frame", {
        Name = "Sidebar",
        Position = UDim2.new(0, 0, 0, 59),
        Size = UDim2.new(0, 158, 1, -59),
        BackgroundColor3 = self.Theme.Panel,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, shell)
    self.Sidebar = sidebar
    Util.Create("Frame", {
        Position = UDim2.new(1, -1, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = self.Theme.BorderSoft,
        BorderSizePixel = 0,
    }, sidebar)

    Util.Text(sidebar, "WORKSPACE", 8, self.Theme.Subtle, self.Theme.FontBold, {
        Position = UDim2.new(0, 16, 0, 17),
        Size = UDim2.new(1, -28, 0, 15),
    })

    local tabList = Util.Create("Frame", {
        Name = "TabList",
        Position = UDim2.new(0, 9, 0, 42),
        Size = UDim2.new(1, -18, 1, -94),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, sidebar)
    self.TabList = tabList
    Util.Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
    }, tabList)

    Util.Text(sidebar, "CINDER / 01", 8, self.Theme.Subtle, self.Theme.FontMedium, {
        Position = UDim2.new(0, 16, 1, -31),
        Size = UDim2.new(1, -28, 0, 13),
    })

    local content = Util.Create("Frame", {
        Name = "Content",
        Position = UDim2.new(0, 158, 0, 59),
        Size = UDim2.new(1, -158, 1, -59),
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, shell)
    self.Content = content

    local activeTitle = Util.Text(content, "OVERVIEW", 9, self.Theme.Accent, self.Theme.FontBold, {
        Position = UDim2.new(0, 21, 0, 15),
        Size = UDim2.new(0.6, 0, 0, 15),
    })
    self.ActiveTabTitle = activeTitle
    Util.Text(content, "CINDER UI  /  LOCAL INTERFACE", 8, self.Theme.Subtle, self.Theme.FontMedium, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -21, 0, 15),
        Size = UDim2.new(0, 190, 0, 15),
        TextXAlignment = Enum.TextXAlignment.Right,
    })
    Util.Create("Frame", {
        Position = UDim2.new(0, 21, 0, 40),
        Size = UDim2.new(1, -42, 0, 1),
        BackgroundColor3 = self.Theme.BorderSoft,
        BorderSizePixel = 0,
    }, content)

    local pages = Util.Create("Frame", {
        Name = "Pages",
        Position = UDim2.new(0, 21, 0, 54),
        Size = UDim2.new(1, -42, 1, -70),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, content)
    self.Pages = pages

    local notifications = Util.Create("Frame", {
        Name = "Notifications",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -18, 0, 18),
        Size = UDim2.fromOffset(275, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 50,
    }, screenGui)
    self.Notifications = notifications
    Util.Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 8),
    }, notifications)

    -- Dragging is limited to the title strip so normal controls remain easy to use.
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

    Util.Tween(root, 0.28, {GroupTransparency = 0}, Enum.EasingStyle.Quart)
    Util.Tween(rootScale, 0.28, {Scale = 1}, Enum.EasingStyle.Quart)
    self.Sounds:Play("Open", 0.9)

    return self
end

function Window:CreateTab(options)
    assert(not self.Destroyed, "Cannot create a tab on a destroyed CinderUI window")
    return Tab.new(self, options)
end

function Window:SetVisible(visible)
    if self.Destroyed then
        return
    end

    self._visibilityToken = (self._visibilityToken or 0) + 1
    local token = self._visibilityToken

    if visible then
        self.Root.Visible = true
        self.Root.GroupTransparency = 1
        self.RootScale.Scale = 0.985
        Util.Tween(self.Root, 0.2, {GroupTransparency = 0}, Enum.EasingStyle.Quart)
        Util.Tween(self.RootScale, 0.2, {Scale = 1}, Enum.EasingStyle.Quart)
        self.Sounds:Play("Open", 0.95)
    else
        Util.Tween(self.Root, 0.16, {GroupTransparency = 1})
        Util.Tween(self.RootScale, 0.16, {Scale = 0.985})
        self.Sounds:Play("Close", 0.9)
        task.delay(0.17, function()
            if not self.Destroyed and self._visibilityToken == token then
                self.Root.Visible = false
            end
        end)
    end
end

function Window:ToggleVisible()
    self:SetVisible(not self.Root.Visible)
end

function Window:Notify(options)
    options = options or {}
    if self.Destroyed then
        return
    end

    local theme = self.Theme
    local toast = Util.Create("CanvasGroup", {
        Name = "Toast",
        Size = UDim2.fromOffset(260, 68),
        BackgroundTransparency = 1,
        GroupTransparency = 1,
        ZIndex = 51,
        LayoutOrder = -math.floor(os.clock() * 1000),
    }, self.Notifications)
    local card = Util.Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = theme.PanelRaised,
        BorderSizePixel = 0,
        ZIndex = 51,
    }, toast)
    Util.Corner(card, 7)
    Util.Stroke(card, theme.Border, 0.05, 1)
    Util.Create("Frame", {
        Size = UDim2.new(0, 3, 1, -18),
        Position = UDim2.new(0, 0, 0, 9),
        BackgroundColor3 = options.Color or theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 52,
    }, card)
    Util.Text(card, tostring(options.Title or "CINDER UI"), 11, theme.Text, theme.FontBold, {
        Position = UDim2.new(0, 14, 0, 11),
        Size = UDim2.new(1, -26, 0, 17),
        ZIndex = 52,
    })
    Util.Text(card, tostring(options.Content or ""), 10, theme.Muted, theme.Font, {
        Position = UDim2.new(0, 14, 0, 31),
        Size = UDim2.new(1, -26, 0, 25),
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
        ZIndex = 52,
    })

    self.Sounds:Play("Notify", 1)
    Util.Tween(toast, 0.22, {GroupTransparency = 0})

    local duration = math.max(tonumber(options.Duration) or 3, 0.5)
    task.delay(duration, function()
        if toast.Parent then
            Util.Tween(toast, 0.18, {GroupTransparency = 1})
            task.delay(0.2, function()
                if toast.Parent then
                    toast:Destroy()
                end
            end)
        end
    end)

    return toast
end

function Window:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    for _, connection in ipairs(self.Connections) do
        if connection.Connected then
            connection:Disconnect()
        end
    end
    table.clear(self.Connections)
    self.Sounds:Destroy()
    if self.ScreenGui then
        self.ScreenGui:Destroy()
    end
end

return Window
