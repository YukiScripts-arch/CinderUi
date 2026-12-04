-- Place this LocalScript in StarterPlayerScripts.
-- Put the CinderUI folder/ModuleScript in ReplicatedStorage.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CinderUI = require(ReplicatedStorage:WaitForChild("CinderUI"))

local Window = CinderUI.new({
    Title = "FIELD KIT",
    Subtitle = "A QUIET PLACE FOR YOUR TOOLS",
    Size = UDim2.fromOffset(720, 470),
    SoundVolume = 0.18,
    -- Optional: set AmbientSoundId to an audio asset you own or may use.
    -- AmbientSoundId = "rbxassetid://YOUR_AMBIENT_AUDIO_ID",
    -- AmbientVolume = 0.035,
    -- Replace these with audio assets you own or are allowed to use.
    SoundIds = {
        Click = "rbxasset://sounds/electronicpingshort.wav",
        Toggle = "rbxasset://sounds/electronicpingshort.wav",
        Open = "rbxasset://sounds/electronicpingshort.wav",
        Notify = "rbxasset://sounds/electronicpingshort.wav",
    },
})

local General = Window:CreateTab({Name = "General", Icon = "◈"})
local Settings = Window:CreateTab({Name = "Settings", Icon = "⌘"})

local Overview = General:CreateSection("QUICK ACTIONS")
Overview:CreateParagraph({
    Title = "WELCOME IN",
    Content = "CinderUI is a small, client-side interface kit. Keep the controls focused, give each action a clear purpose, and let the content breathe.",
})

Overview:CreateButton({
    Name = "Send a notification",
    Description = "A small toast with a soft entrance.",
    ButtonText = "SHOW",
    Callback = function()
        Window:Notify({
            Title = "All clear",
            Content = "Your interface is connected and ready.",
            Duration = 3,
        })
    end,
})

Overview:CreateToggle({
    Name = "Quiet mode",
    Description = "An example toggle with a callback.",
    Default = true,
    Callback = function(enabled)
        print("Quiet mode:", enabled)
    end,
})

Overview:CreateSlider({
    Name = "UI scale",
    Description = "A sample numeric control.",
    Min = 80,
    Max = 120,
    Default = 100,
    Step = 5,
    Suffix = "%",
    Callback = function(value)
        print("UI scale:", value)
    end,
})

local Inputs = General:CreateSection("INPUTS")
Inputs:CreateDropdown({
    Name = "Interface density",
    Options = {"Comfortable", "Compact", "Spacious"},
    Default = "Comfortable",
    Callback = function(value)
        print("Density:", value)
    end,
})

Inputs:CreateTextbox({
    Name = "Display name",
    Description = "Press Enter or click away to apply.",
    Placeholder = "Type something...",
    Default = "Player",
    Callback = function(value)
        print("Display name:", value)
    end,
})

Inputs:CreateKeybind({
    Name = "Test keybind",
    Description = "Click the key, then press a keyboard key.",
    Default = Enum.KeyCode.G,
    Callback = function(key)
        print("Key pressed:", key.Name)
    end,
    Changed = function(key)
        print("Key changed to:", key.Name)
    end,
})

local Preferences = Settings:CreateSection("PREFERENCES")
Preferences:CreateParagraph({
    Title = "A NOTE ON SOUND",
    Content = "The sound manager supports click cues and an optional low-volume ambience bed. Use audio assets you own or have permission to use.",
})

Preferences:CreateKeybind({
    Name = "Show / hide window",
    Description = "Press the assigned key even while the window is hidden.",
    Default = Enum.KeyCode.RightShift,
    Callback = function()
        Window:ToggleVisible()
    end,
})

Window:Notify({
    Title = "FIELD KIT",
    Content = "The interface has loaded successfully.",
    Duration = 3.5,
})
