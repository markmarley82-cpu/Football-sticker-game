-- SPRINT: walk about the world twice as fast.
-- Tap Shift (computer), L3 (controller) or the SPRINT button (phones and tablets):
-- tap once to sprint, tap again to walk.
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

local function onAction(_, state)
	-- tap to sprint, tap again to walk (Shift, controller L3 or the SPRINT button)
	if state == Enum.UserInputState.Begin then
		setSprint(not sprinting)
	end
	return Enum.ContextActionResult.Sink -- Shift sprints instead of switching shift lock
end

ContextActionService:BindActionAtPriority("FCGSprint", onAction, true, Enum.ContextActionPriority.High.Value, Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.ButtonL3)
ContextActionService:SetTitle("FCGSprint", "SPRINT")
ContextActionService:SetPosition("FCGSprint", UDim2.new(1, -170, 1, -150))

-- PHONES AND TABLETS: Roblox puts the button in its own first spot, right under JUMP, whatever SetPosition says, and
-- the word didn't fit ("SPRIN T"). So it's placed by hand once it's there: just left of JUMP, a bit bigger.
local function placeButton()
	local button = ContextActionService:GetButton("FCGSprint")
	if not button then return false end
	local camera = workspace.CurrentCamera
	local view = camera and camera.ViewportSize or Vector2.new(800, 400)
	local small = math.min(view.X, view.Y) <= 500 -- Roblox's own rule for the small JUMP button
	button.Size = UDim2.fromOffset(small and 56 or 70, small and 56 or 70)
	button.Position = UDim2.new(1, small and -170 or -255, 1, small and -90 or -180)
	local title = button:FindFirstChild("ActionTitle")
	if title and title:IsA("TextLabel") then
		title.TextScaled = false
		title.TextWrapped = false
		title.TextSize = small and 12 or 15
	end
	return true
end
task.spawn(function()
	for _ = 1, 40 do
		if placeButton() then break end
		task.wait(0.5)
	end
	-- Roblox moves it back when it draws its touch buttons, so look again a few times
	for _ = 1, 5 do
		task.wait(1)
		placeButton()
	end
end)

-- a new character (respawn, or WEAR KIT off) starts walking again
player.CharacterAdded:Connect(function(character)
	character:WaitForChild("Humanoid", 10)
	sprinting = false
	apply()
end)
apply()
