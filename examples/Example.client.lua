-- Example usage for CinderUI v2.
-- Keep this LocalScript in StarterPlayerScripts or run it from your own LocalScript.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CinderUI = require(ReplicatedStorage:WaitForChild("CinderUI"))

local Window = CinderUI.new({
    Title = "BRICKWORKS",
    Subtitle = "A CLASSIC ROBLOX-INSPIRED INTERFACE",
    StatusText = "CONNECTED",
    Size = UDim2.fromOffset(760, 480),
    SoundVolume = 0.23,
    -- The library defaults to legacy Roblox-style client sound paths.
    -- Override any sound here with a permitted audio asset if your experience needs it.
    -- SoundIds = {
    --     Click = "rbxassetid://YOUR_CLICK_ASSET",
    --     Hover = "rbxassetid://YOUR_HOVER_ASSET",
    --     Toggle = "rbxassetid://YOUR_SWITCH_ASSET",
    --     Open = "rbxassetid://YOUR_OPEN_ASSET",
    --     Close = "rbxassetid://YOUR_CLOSE_ASSET",
    --     Notify = "rbxassetid://YOUR_NOTIFY_ASSET",
    -- },
})

local Main = Window:CreateTab({Name = "General", Icon = "◆"})
local Display = Window:CreateTab({Name = "Display", Icon = "▦"})
local About = Window:CreateTab({Name = "About", Icon = "i"})

local Actions = Main:CreateSection("QUICK ACTIONS")
Actions:CreateParagraph({
    Title = "WELCOME TO BRICKWORKS",
    Content = "A tactile, classic-inspired UI kit for Roblox Studio. The controls below are examples. Connect callbacks to your own game systems.",
})
Actions:CreateButton({
    Name = "Test notification",
    Description = "Plays the retro notification cue.",
    ButtonText = "TEST",
    Callback = function()
        Window:Notify({
            Title = "BRICKWORKS",
            Content = "Everything is connected. Have fun building.",
            Duration = 3,
        })
    end,
})
Actions:CreateToggle({
    Name = "Classic mode",
    Description = "An example checkbox-style toggle.",
    Default = true,
    Callback = function(enabled)
        print("Classic mode:", enabled)
    end,
})
Actions:CreateSlider({
    Name = "UI scale value",
    Description = "Sample slider with stepped values.",
    Min = 50,
    Max = 150,
    Default = 100,
    Step = 5,
    Suffix = "%",
    Callback = function(value)
        print("UI scale value:", value)
    end,
})

local Inputs = Main:CreateSection("INPUTS")
Inputs:CreateDropdown({
    Name = "Material",
    Options = {"Plastic", "SmoothPlastic", "Metal", "Wood"},
    Default = "Plastic",
    Callback = function(value)
        print("Material:", value)
    end,
})
Inputs:CreateTextbox({
    Name = "Builder name",
    Description = "Press Enter or click away to apply.",
    Placeholder = "Your display name",
    Default = "Builder",
    Callback = function(value, enterPressed)
        print("Builder name:", value, enterPressed)
    end,
})
Inputs:CreateKeybind({
    Name = "Custom action key",
    Description = "Click the key button, then press a keyboard key.",
    Default = Enum.KeyCode.G,
    Callback = function(key)
        print("Pressed:", key.Name)
    end,
    Changed = function(key)
        print("Key changed:", key.Name)
    end,
})
Inputs:CreateKeybind({
    Name = "Show / hide interface",
    Description = "RightShift toggles the window, even when hidden.",
    Default = Enum.KeyCode.RightShift,
    Callback = function()
        Window:ToggleVisible()
    end,
})

local DisplaySection = Display:CreateSection("DISPLAY SETTINGS")
DisplaySection:CreateParagraph({
    Title = "CLASSIC PLASTIC",
    Content = "The raised studs are built from native GUI shapes. No external image upload is required for the decorative pattern.",
})
DisplaySection:CreateToggle({
    Name = "Example visual option",
    Default = false,
    Callback = function(value)
        print("Visual option:", value)
    end,
})

local AboutSection = About:CreateSection("ABOUT THIS BUILD")
AboutSection:CreateParagraph({
    Title = "CINDER UI 2.0",
    Content = "A Roblox Studio UI library with a classic blue titlebar, gray plastic panels, tiny raised studs, beveled controls and retro-style interaction sounds.",
})
AboutSection:CreateButton({
    Name = "Show library version",
    ButtonText = "PRINT",
    Callback = function()
        print("CinderUI version:", CinderUI.Version)
    end,
})

Window:Notify({
    Title = "BRICKWORKS",
    Content = "Interface loaded successfully.",
    Duration = 3.2,
})

-- Example: Window:SetVisible(false) hides the interface.
-- Example: Window:ToggleVisible() toggles visibility.
-- The titlebar's underscore button minimizes; × hides the window.
