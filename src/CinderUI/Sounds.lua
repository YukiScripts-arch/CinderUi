local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Sounds = {}
Sounds.__index = Sounds

local DEFAULT_IDS = {
    Click = "rbxasset://sounds/electronicpingshort.wav",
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
    self.Volume = math.clamp(volume or 0.22, 0, 1)
    self.Ambient = nil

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
        self.Ambient = ambient

        local targetVolume = math.clamp(ambientVolume or 0.035, 0, 0.15)
        TweenService:Create(ambient, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
            Volume = targetVolume,
        }):Play()
    end

    return self
end

function Sounds:Play(name, playbackSpeed)
    local soundId = self.Ids[name]
    if not soundId and name ~= "Hover" then
        soundId = self.Ids.Click
    end
    if not soundId or soundId == "" then
        return
    end

    local sound = Instance.new("Sound")
    sound.Name = "CinderUI_" .. tostring(name or "Click")
    sound.SoundId = soundId
    sound.Volume = self.Volume
    sound.PlaybackSpeed = playbackSpeed or 1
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
