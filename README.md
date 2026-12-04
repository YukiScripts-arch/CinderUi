# CinderUI

**CinderUI 2.0.0** is a client-side UI library for **Roblox Studio**, built around a classic Roblox-inspired visual language: blue titlebar, gray plastic panels, crisp borders, raised studs, beveled controls and retro-style interaction sounds.

It is intended for `LocalScripts` and `ModuleScripts` in Roblox experiences. It is not designed for executors.

## Visual direction

- Classic blue title strip with a compact block mark.
- Gray plastic surfaces and square, beveled controls.
- Small raised stud details made from native Roblox GUI objects. No uploaded texture is required.
- Source Sans typography, compact labels and simple spacing.
- Short, tactile transitions rather than neon gradients, glass effects or oversized cards.

## Features

- Draggable window with minimize and hide controls.
- Multiple tabs and vertically scrolling pages.
- Sections and controls: buttons, checkbox-style toggles, sliders, dropdowns, textboxes, keybinds, paragraphs and dividers.
- Classic-inspired hover, click, toggle, open, close and notification sound cues.
- Configurable sound IDs and volume.
- Optional low-volume ambience loop.
- Animated toast notifications.
- Mouse and touch support for window dragging and sliders.
- Theme overrides and accent color customization.
- Clean-up of window-level input connections when `Destroy()` is called.

## Project structure

```text
CinderUI/
├── src/
│   └── CinderUI/
│       ├── init.lua
│       ├── Theme.lua
│       ├── Util.lua
│       ├── Sounds.lua
│       └── Components/
│           ├── Window.lua
│           ├── Tab.lua
│           ├── Section.lua
│           └── Controls.lua
├── examples/
│   └── Example.client.lua
├── default.project.json
├── LICENSE
└── README.md
```

## Install with Rojo

1. Install [Rojo](https://rojo.space/).
2. Clone or download this repository.
3. Open a terminal in the repository folder.
4. Run `rojo serve` to sync with Roblox Studio, or run `rojo build -o CinderUI.rbxlx` to build a place file.
5. The included `default.project.json` maps the library to `ReplicatedStorage.CinderUI` and the example LocalScript to `StarterPlayerScripts`.

You can also create the hierarchy manually:

```text
ReplicatedStorage
└── CinderUI (ModuleScript; source: src/CinderUI/init.lua)
    ├── Theme (ModuleScript)
    ├── Util (ModuleScript)
    ├── Sounds (ModuleScript)
    └── Components (Folder)
        ├── Window (ModuleScript)
        ├── Tab (ModuleScript)
        ├── Section (ModuleScript)
        └── Controls (ModuleScript)
StarterPlayer
└── StarterPlayerScripts
    └── Example (LocalScript; source: examples/Example.client.lua)
```

## Quick start

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CinderUI = require(ReplicatedStorage:WaitForChild("CinderUI"))

local Window = CinderUI.new({
    Title = "MY PROJECT",
    Subtitle = "CLASSIC BRICK INTERFACE",
    Size = UDim2.fromOffset(760, 480),
    SoundVolume = 0.23,
})

local Main = Window:CreateTab({Name = "Main", Icon = "◆"})
local Section = Main:CreateSection("GENERAL")

Section:CreateButton({
    Name = "Say hello",
    Description = "Runs a callback.",
    ButtonText = "RUN",
    Callback = function()
        print("Hello from CinderUI")
    end,
})

Section:CreateToggle({
    Name = "Enabled",
    Default = false,
    Callback = function(value)
        print("Enabled:", value)
    end,
})

Window:Notify({Title = "Ready", Content = "Your interface is live."})
```

## API

### Window methods

| Method | Description |
| --- | --- |
| `CinderUI.new(options)` | Creates a window. `CreateWindow` is an alias. |
| `Window:CreateTab({Name, Icon})` | Adds a tab and returns it. |
| `Window:Notify({Title, Content, Duration, Color})` | Shows a classic-style toast notification. |
| `Window:SetVisible(boolean)` | Shows or hides the window. |
| `Window:ToggleVisible()` | Toggles visibility. |
| `Window:SetMinimized(boolean)` | Collapses or restores the window. |
| `Window:Destroy()` | Disconnects tracked window-level input connections and destroys the UI. |

### Section controls

| Method | Main options | Callback |
| --- | --- | --- |
| `CreateButton` | `Name`, `Description`, `ButtonText`, `ButtonWidth`, `Callback` | no arguments |
| `CreateToggle` | `Name`, `Description`, `Default`, `Callback` | `boolean` |
| `CreateSlider` | `Name`, `Description`, `Min`, `Max`, `Default`, `Step`, `Suffix`, `Callback` | `number` |
| `CreateDropdown` | `Name`, `Description`, `Options`, `Default`, `MaxVisible`, `Width`, `Callback` | selected option |
| `CreateTextbox` | `Name`, `Description`, `Default`, `Placeholder`, `Width`, `Callback` | `string, enterPressed` |
| `CreateKeybind` | `Name`, `Description`, `Default`, `Callback`, `Changed` | `Enum.KeyCode` |
| `CreateParagraph` | `Title`, `Content` | n/a |
| `CreateDivider` | no options | n/a |

Controls that hold values return an object with `GetValue()` and `SetValue(value, shouldFire)` where applicable.

```lua
local Toggle = Section:CreateToggle({Name = "Enabled"})
Toggle:SetValue(true, true)
print(Toggle:GetValue())
```

## Sounds

CinderUI defaults to legacy Roblox client sound paths to evoke older Roblox interfaces:

| Action | Default path |
| --- | --- |
| Hover | `rbxasset://sounds/clickfast.wav` |
| Click | `rbxasset://sounds/button.wav` |
| Toggle | `rbxasset://sounds/switch.wav` |
| Open | `rbxasset://sounds/swoosh.wav` |
| Close | `rbxasset://sounds/snap.mp3` |
| Notify | `rbxasset://sounds/electronicpingshort.wav` |

These are legacy internal paths, so availability can vary by client or publishing context. Test the sounds in your target experience. If a path does not resolve, replace it with an audio asset you own or are permitted to use. Roblox's audio privacy and experience permissions still apply.

```lua
local Window = CinderUI.new({
    SoundVolume = 0.22,
    SoundIds = {
        Click = "rbxassetid://YOUR_CLICK_ASSET",
        Hover = "rbxassetid://YOUR_HOVER_ASSET",
        Toggle = "rbxassetid://YOUR_SWITCH_ASSET",
        Open = "rbxassetid://YOUR_OPEN_ASSET",
        Close = "rbxassetid://YOUR_CLOSE_ASSET",
        Notify = "rbxassetid://YOUR_NOTIFY_ASSET",
    },
})
```

Set `SoundVolume = 0` to mute interaction cues. For optional ambience, set `AmbientSoundId` and `AmbientVolume` (default `0.025`, capped at `0.12`). The ambience is stopped when `Window:Destroy()` is called. Use an audio asset you own or are allowed to use.

## Theme customization

Pass a `Theme` table. Any omitted keys retain their defaults.

```lua
local Window = CinderUI.new({
    AccentColor = Color3.fromRGB(65, 125, 175),
    Theme = {
        Background = Color3.fromRGB(225, 228, 230),
        Panel = Color3.fromRGB(238, 240, 241),
        Text = Color3.fromRGB(34, 40, 45),
    },
})
```

Available theme values are defined in `src/CinderUI/Theme.lua`.

## Stud detail

The studs are small raised circles assembled from native `Frame`, `UICorner` and `UIStroke` instances. This keeps the decorative pattern editable and avoids a third-party image asset. They are a UI illustration of classic studs, not the same as a `Studs` surface on a 3D `BasePart`.

## Important notes

- Create the window from a **LocalScript**. Roblox UI is client-side.
- The library provides interface controls. Their callbacks connect to your own game logic.
- Keybind callbacks are client-side and ignore input while a `TextBox` is focused or Roblox marks the input as game-processed.
- A client UI is not a security boundary. Validate important game actions on the server.
- The package structure and source are provided, but the library still needs to be run in Roblox Studio and tested in your own experience before release.

## License

MIT. See [LICENSE](LICENSE).
