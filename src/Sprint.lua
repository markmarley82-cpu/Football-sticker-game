-- SPRINT: walk about the world twice as fast.
-- Hold Shift (computer), press L3 / ButtonL3 (controller), or tap the SPRINT button
-- (phones and tablets: tap once to sprint, tap again to walk).
-- LocalScript in StarterPlayer > StarterPlayerScripts, named exactly "Sprint".
-- Only changes how fast your own character walks; nothing to do with matches.
local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")

local WALK = 16 -- Roblox's normal walking speed
local SPRINT = WALK * 2 -- twice as fast

local player = Players.LocalPlayer
local sprinting = false

local function apply()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = sprinting and SPRINT or WALK
	end
end

local function setSprint(on)
	sprinting = on
	apply()
	local button = ContextActionService:GetButton("FCGSprint")
	if button then
		button.ImageColor3 = on and Color3.fromRGB(255, 214, 0) or Color3.new(1, 1, 1)
	end
end

local function onAction(_, state, input)
	if input and input.UserInputType == Enum.UserInputType.Touch then
		-- phones: a tap switches it on or off
		if state == Enum.UserInputState.Begin then
			setSprint(not sprinting)
		end
	elseif state == Enum.UserInputState.Begin then
		setSprint(true)
	elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
		setSprint(false)
	end
	return Enum.ContextActionResult.Sink -- Shift sprints instead of switching shift lock
end

ContextActionService:BindActionAtPriority("FCGSprint", onAction, true, Enum.ContextActionPriority.High.Value, Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.ButtonL3)
ContextActionService:SetTitle("FCGSprint", "SPRINT")
ContextActionService:SetPosition("FCGSprint", UDim2.new(1, -170, 1, -150))

-- a new character (respawn, or WEAR KIT off) starts walking again
player.CharacterAdded:Connect(function(character)
	character:WaitForChild("Humanoid", 10)
	sprinting = false
	apply()
end)
apply()
