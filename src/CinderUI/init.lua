-- CinderUI - classic Roblox-inspired interface library for Roblox Studio.
local Window = require(script.Components.Window)
local Theme = require(script.Theme)

local CinderUI = {}
CinderUI.Version = "2.0.0"
CinderUI.Theme = Theme

function CinderUI.new(options)
    return Window.new(options, Theme)
end

CinderUI.CreateWindow = CinderUI.new

return CinderUI
