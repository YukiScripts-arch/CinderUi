local Util = require(script.Parent.Parent.Util)
local Controls = require(script.Parent.Controls)

local Section = {}
Section.__index = Section

function Section.new(tab, name)
    local self = setmetatable({}, Section)
    self.Tab = tab
    self.Window = tab.Window
    self.Theme = self.Window.Theme
    self.Util = Util
    self.Sounds = self.Window.Sounds

    local container = Util.Create("Frame", {
        Name = "Section_" .. tostring(name or "Section"),
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -2, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, tab.Page)
    self.Container = container

    local layout = Util.Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8),
    }, container)
    self.Layout = layout

    local header = Util.Create("Frame", {
        Name = "Header",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 22),
        LayoutOrder = 0,
    }, container)

    local title = Util.Text(header, string.upper(tostring(name or "SECTION")), 10, self.Theme.Muted, self.Theme.FontBold, {
        Size = UDim2.new(0, 106, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    })

    local rule = Util.Create("Frame", {
        Name = "Rule",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 122, 0.5, 0),
        Size = UDim2.new(1, -130, 0, 1),
        BackgroundColor3 = self.Theme.BorderSoft,
        BorderSizePixel = 0,
    }, header)

    self._nextOrder = 1
    return self
end

function Section:_nextLayoutOrder()
    local order = self._nextOrder
    self._nextOrder += 1
    return order
end

function Section:CreateButton(options)
    return Controls.Button(self, options)
end

function Section:CreateToggle(options)
    return Controls.Toggle(self, options)
end

function Section:CreateSlider(options)
    return Controls.Slider(self, options)
end

function Section:CreateDropdown(options)
    return Controls.Dropdown(self, options)
end

function Section:CreateTextbox(options)
    return Controls.Textbox(self, options)
end

function Section:CreateKeybind(options)
    return Controls.Keybind(self, options)
end

function Section:CreateParagraph(options)
    return Controls.Paragraph(self, options)
end

function Section:CreateDivider()
    return Controls.Divider(self)
end

return Section
