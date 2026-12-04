# CinderUI

A compact, client-side UI library for Roblox Studio. CinderUI uses a warm charcoal palette, copper accents, thin borders and short transitions rather than neon gradients or oversized effects.

**Version:** `1.0.0`  
**Runtime:** Roblox Studio / Luau  
**Use:** LocalScripts and ModuleScripts. This package is not designed for executors.

## Features

- Draggable window with a sidebar and multiple tabs.
- Sections with buttons, toggles, sliders, dropdowns, textboxes, keybinds, paragraphs and dividers.
- Short tweens for window entrance, tab selection, toggles and dropdowns.
- Lightweight sound manager with configurable audio IDs and volume.
- Toast notifications.
- Mouse and touch support for window dragging and sliders.
- Theme overrides and accent color customization.

## Install with Rojo

1. Put this repository in a folder on your computer.
2. Install [Rojo](https://rojo.space/) if you use it.
3. Run `rojo serve` from the repository folder, or build the project with `rojo build -o CinderUI.rbxlx`.
4. Sync/open the place in Roblox Studio.
5. The project maps the `CinderUI` ModuleScript into `ReplicatedStorage` and the example LocalScript into `StarterPlayerScripts`.

You can also create the same hierarchy manually:

```text
ReplicatedStorage
└── CinderUI (ModuleScript; paste the contents of `src/CinderUI/init.lua` here)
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
    └── Example (LocalScript)
```

When inserting manually, keep each file's contents in the matching ModuleScript. The `init.lua` file is the source for the `CinderUI` ModuleScript.

## Quick start

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CinderUI = require(ReplicatedStorage:WaitForChild("CinderUI"))

local Window = CinderUI.new({
    Title = "MY PROJECT",
    Subtitle = "CONTROL PANEL",
    Size = UDim2.fromOffset(720, 470),
    SoundVolume = 0.2,
})

local Tab = Window:CreateTab({Name = "Main", Icon = "◈"})
local Section = Tab:CreateSection("GENERAL")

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

Window:Notify({Title = "Ready", Content = "Your UI is live."})
```

## API

### Window

| Method | Description |
| --- | --- |
| `CinderUI.new(options)` | Creates a window. `CreateWindow` is an alias. |
| `Window:CreateTab({Name, Icon})` | Adds a tab and returns it. |
| `Window:Notify({Title, Content, Duration, Color})` | Shows a toast notification. |
| `Window:SetVisible(boolean)` | Shows or hides the window. |
| `Window:ToggleVisible()` | Toggles visibility. |
| `Window:Destroy()` | Disconnects window-level input connections and destroys the UI. |

Window options: `Title`, `Subtitle`, `Size`, `GuiName`, `DisplayOrder`, `Theme`, `AccentColor`, `StatusText`, `SoundIds`, `SoundVolume`, `AmbientSoundId`, and `AmbientVolume`.

### Section controls

| Method | Main options | Callback value |
| --- | --- | --- |
| `CreateButton` | `Name`, `Description`, `ButtonText`, `Callback` | no arguments |
| `CreateToggle` | `Name`, `Description`, `Default`, `Callback` | `boolean` |
| `CreateSlider` | `Name`, `Description`, `Min`, `Max`, `Default`, `Step`, `Suffix`, `Callback` | `number` |
| `CreateDropdown` | `Name`, `Description`, `Options`, `Default`, `MaxVisible`, `Callback` | selected option |
| `CreateTextbox` | `Name`, `Description`, `Default`, `Placeholder`, `Callback` | `string, enterPressed` |
| `CreateKeybind` | `Name`, `Description`, `Default`, `Callback`, `Changed` | `Enum.KeyCode` |
| `CreateParagraph` | `Title`, `Content` | n/a |
| `CreateDivider` | no options | n/a |

Controls that hold values return an object with `GetValue()` and `SetValue(value, shouldFire)`, where available. For example:

```lua
local Toggle = Section:CreateToggle({Name = "Enabled"})
Toggle:SetValue(true, true) -- second argument fires the callback
print(Toggle:GetValue())
```

## Theme customization

Pass a `Theme` table to the window. Any omitted keys retain their defaults.

```lua
local Window = CinderUI.new({
    Theme = {
        Background = Color3.fromRGB(20, 22, 25),
        Accent = Color3.fromRGB(125, 170, 160),
    },
})
```

Available color keys are defined in `src/CinderUI/Theme.lua`.

## Sounds

The sound manager uses a short built-in Roblox sound as a default click cue. Hover is silent unless you provide a `Hover` ID. Override IDs through `SoundIds` with audio assets you own or have permission to use. Values may be asset ID numbers or strings such as `"rbxassetid://123456789"`. Supported names include `Click`, `Toggle`, `Open`, `Close` and `Notify`. Unspecified sounds fall back to `Click`.

```lua
local Window = CinderUI.new({
    SoundVolume = 0.16,
    SoundIds = {
        Click = "rbxassetid://YOUR_AUDIO_ID",
        Toggle = "rbxassetid://YOUR_AUDIO_ID",
    },
})
```

Use `SoundVolume = 0` to mute interaction cues. For an optional low-volume ambience bed, set `AmbientSoundId` and `AmbientVolume` (default `0.035`, capped at `0.15`). The ambient track is stopped when `Window:Destroy()` is called. Use an audio asset you own or are allowed to use.

## Notes

- Create the window from a **LocalScript**. Roblox UI is client-side.
- The library provides interface controls. Their callbacks are where you connect your own game logic.
- Keybind callbacks are client-side and ignore key presses while a TextBox is focused or Roblox marks the input as game-processed.
- Always validate important actions on the server. A client UI is not a security boundary.
- Check Roblox's current audio asset permissions and experience settings before using custom sounds.

## License

MIT. See [LICENSE](LICENSE).
