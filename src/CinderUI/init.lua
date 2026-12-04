-- CinderUI - a compact, client-side Roblox Studio interface library.
local Window = require(script.Components.Window)
local Theme = require(script.Theme)

local CinderUI = {}
CinderUI.Version = "1.0.0"
CinderUI.Theme = Theme

function CinderUI.new(options)
    return Window.new(options, Theme)
end

CinderUI.CreateWindow = CinderUI.new

return CinderUI
