local Util = require(script.Parent.Parent.Util)
local Section = require(script.Parent.Section)

local Tab = {}
Tab.__index = Tab

function Tab.new(window, options)
    options = options or {}

    local self = setmetatable({}, Tab)
    self.Window = window
    self.Name = tostring(options.Name or "Tab")
    self.Icon = tostring(options.Icon or "")
    self.Sections = {}

    local theme = window.Theme
    local button = Util.Create("TextButton", {
        Name = "Tab_" .. self.Name,
        AutoButtonColor = false,
        BackgroundColor3 = theme.Panel,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 36),
        Text = "",
        LayoutOrder = #window.Tabs + 1,
    }, window.TabList)
    self.Button = button

    local indicator = Util.Create("Frame", {
        Name = "ActiveIndicator",
        BackgroundColor3 = theme.Accent,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 0.5, -8),
        Size = UDim2.new(0, 2, 0, 16),
        BackgroundTransparency = 1,
    }, button)
    self.Indicator = indicator

    if self.Icon ~= "" then
        Util.Text(button, self.Icon, 14, theme.Subtle, theme.FontMedium, {
            Position = UDim2.new(0, 14, 0, 0),
            Size = UDim2.new(0, 20, 1, 0),
            TextXAlignment = Enum.TextXAlignment.Center,
        })
    end

    local left = self.Icon ~= "" and 43 or 15
    local label = Util.Text(button, self.Name, 12, theme.Muted, theme.FontMedium, {
        Position = UDim2.new(0, left, 0, 0),
        Size = UDim2.new(1, -left - 10, 1, 0),
    })
    self.Label = label

    local page = Util.Create("ScrollingFrame", {
        Name = "Page_" .. self.Name,
        Active = true,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(1, 0, 1, 0),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = theme.Accent,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Visible = false,
    }, window.Pages)
    self.Page = page

    Util.Create("UIPadding", {
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 14),
        PaddingLeft = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 7),
    }, page)

    Util.Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 17),
    }, page)

    button.MouseEnter:Connect(function()
        window.Sounds:Play("Hover", 1.08)
        if window.ActiveTab ~= self then
            Util.Tween(button, 0.12, {BackgroundTransparency = 0.55})
        end
    end)
    button.MouseLeave:Connect(function()
        if window.ActiveTab ~= self then
            Util.Tween(button, 0.12, {BackgroundTransparency = 1})
        end
    end)

    button.Activated:Connect(function()
        window.Sounds:Play("Click", 0.96)
        self:Activate()
    end)

    table.insert(window.Tabs, self)

    if #window.Tabs == 1 then
        self:Activate()
    end

    return self
end

function Tab:Activate()
    local theme = self.Window.Theme

    for _, tab in ipairs(self.Window.Tabs) do
        local active = tab == self
        tab.Page.Visible = active
        Util.Tween(tab.Button, 0.14, {
            BackgroundTransparency = active and 0 or 1,
            BackgroundColor3 = theme.PanelRaised,
        })
        Util.Tween(tab.Indicator, 0.14, {
            BackgroundTransparency = active and 0 or 1,
        })
        Util.Tween(tab.Label, 0.14, {
            TextColor3 = active and theme.Text or theme.Muted,
        })
    end

    self.Window.ActiveTab = self
    self.Window.ActiveTabTitle.Text = string.upper(self.Name)
end

function Tab:CreateSection(name)
    local section = Section.new(self, name)
    table.insert(self.Sections, section)
    return section
end

return Tab
