local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Sounds = {}
Sounds.__index = Sounds

-- Legacy Roblox client sounds used by older interfaces. If an experience cannot
-- resolve one of these internal paths, override it through Window.SoundIds.
local DEFAULT_IDS = {
    Hover = "rbxasset://sounds/clickfast.wav",
    Click = "rbxasset://sounds/button.wav",
    Toggle = "rbxasset://sounds/switch.wav",
    Open = "rbxasset://sounds/swoosh.wav",
    Close = "rbxasset://sounds/snap.mp3",
    Notify = "rbxasset://sounds/electronicpingshort.wav",
}

local DEFAULT_SPEEDS = {
    Hover = 1.24,
    Click = 1,
    Toggle = 1.08,
    Open = 0.94,
    Close = 0.9,
    Notify = 1.1,
}

local function normalizeId(value)
    if type(value) == "number" then
        return "rbxassetid://" .. tostring(value)
    end
    if type(value) == "string" and value ~= "" and not value:find("rbxasset", 1, true) then
        return "rbxassetid://" .. value
    end
    return value
end

function Sounds.new(customIds, volume, ambientSoundId, ambientVolume)
    local self = setmetatable({}, Sounds)
    self.Ids = table.clone(DEFAULT_IDS)
    self.Volume = math.clamp(tonumber(volume) or 0.26, 0, 1)
    self.Ambient = nil
    self.LastPlayed = {}

    for name, soundId in pairs(customIds or {}) do
        self.Ids[name] = normalizeId(soundId)
    end

    local normalizedAmbient = normalizeId(ambientSoundId)
    if normalizedAmbient and normalizedAmbient ~= "" then
        local ambient = Instance.new("Sound")
        ambient.Name = "CinderUI_Ambience"
        ambient.SoundId = normalizedAmbient
        ambient.Looped = true
        ambient.Volume = 0
        ambient.Parent = SoundService
        ambient:Play()
        local targetVolume = math.clamp(tonumber(ambientVolume) or 0.025, 0, 0.12)
        TweenService:Create(ambient, TweenInfo.new(1.2, Enum.EasingStyle.Sine), {
            Volume = targetVolume,
        }):Play()
        self.Ambient = ambient
    end

    return self
end

function Sounds:Play(name, playbackSpeed)
    local soundId = self.Ids[name] or self.Ids.Click
    if not soundId or soundId == "" or self.Volume <= 0 then
        return
    end

    -- Avoid stacking dozens of tiny hover sounds when moving across controls.
    local now = os.clock()
    local minimumGap = name == "Hover" and 0.055 or 0.018
    if self.LastPlayed[name] and now - self.LastPlayed[name] < minimumGap then
        return
    end
    self.LastPlayed[name] = now

    local sound = Instance.new("Sound")
    sound.Name = "CinderUI_" .. tostring(name or "Click")
    sound.SoundId = soundId
    sound.Volume = self.Volume * (name == "Hover" and 0.45 or 1)
    sound.PlaybackSpeed = playbackSpeed or DEFAULT_SPEEDS[name] or 1
    sound.Parent = SoundService
    sound:Play()
    Debris:AddItem(sound, 4)
end

function Sounds:Destroy()
    if self.Ambient then
        self.Ambient:Stop()
        self.Ambient:Destroy()
        self.Ambient = nil
    end
end

return Sounds
