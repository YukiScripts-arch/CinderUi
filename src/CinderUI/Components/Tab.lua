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
        BorderSizePixel = 1,
        BorderColor3 = theme.BorderSoft,
        Size = UDim2.new(1, 0, 0, 32),
        Text = "",
        LayoutOrder = #window.Tabs + 1,
        ZIndex = 3,
    }, window.TabList)
    self.Button = button

    local indicator = Util.Create("Frame", {
        Name = "ActiveIndicator",
        BackgroundColor3 = theme.Accent,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 0, 4),
        Size = UDim2.new(0, 3, 1, -8),
        BackgroundTransparency = 1,
        ZIndex = 4,
    }, button)
    self.Indicator = indicator

    local iconText = self.Icon ~= "" and self.Icon or "›"
    Util.Text(button, iconText, 14, theme.Subtle, theme.FontBold, {
        Position = UDim2.new(0, 9, 0, 0),
        Size = UDim2.fromOffset(18, 32),
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 5,
    })
    local label = Util.Text(button, self.Name, 13, theme.Muted, theme.FontMedium, {
        Position = UDim2.new(0, 34, 0, 0),
        Size = UDim2.new(1, -41, 1, 0),
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 5,
    })
    self.Label = label

    local page = Util.Create("ScrollingFrame", {
        Name = "Page_" .. self.Name,
        Active = true,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 1, 0),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 5,
        ScrollBarImageColor3 = theme.Accent,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Visible = false,
        ZIndex = 2,
    }, window.Pages)
    self.Page = page

    Util.Create("UIPadding", {
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 14),
        PaddingLeft = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 8),
    }, page)
    Util.Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 13),
    }, page)

    button.MouseEnter:Connect(function()
        if window.ActiveTab ~= self then
            window.Sounds:Play("Hover")
            Util.Tween(button, 0.09, {BackgroundTransparency = 0.15})
        end
    end)
    button.MouseLeave:Connect(function()
        if window.ActiveTab ~= self then
            Util.Tween(button, 0.09, {BackgroundTransparency = 1})
        end
    end)
    button.Activated:Connect(function()
        window.Sounds:Play("Click", 0.98)
        self:Activate()
    end)

    table.insert(window.Tabs, self)
    if #window.Tabs == 1 then self:Activate() end
    return self
end

function Tab:Activate()
    local theme = self.Window.Theme
    for _, tab in ipairs(self.Window.Tabs) do
        local active = tab == self
        tab.Page.Visible = active
        Util.Tween(tab.Button, 0.1, {
            BackgroundTransparency = active and 0 or 1,
            BackgroundColor3 = active and theme.Panel or theme.PanelRaised,
            BorderColor3 = active and theme.Border or theme.BorderSoft,
        })
        Util.Tween(tab.Indicator, 0.1, {BackgroundTransparency = active and 0 or 1})
        Util.Tween(tab.Label, 0.1, {TextColor3 = active and theme.Text or theme.Muted})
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
