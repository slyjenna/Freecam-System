-- Freecam System
-- Put this LocalScript in StarterPlayer > StarterPlayerScripts.
-- Press P to toggle. WASD to move, mouse to look, Space to fly up, Ctrl to fly down,
-- LeftShift to boost, LeftAlt to slow, scroll wheel to zoom.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local ContextActionService = game:GetService("ContextActionService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- Settings
local TOGGLE_KEY = Enum.KeyCode.P
local MOVE_SPEED = 30
local BOOST_MULT = 3        -- LeftShift
local SLOW_MULT = 0.25      -- LeftAlt
local MOUSE_SENS = 0.003
local SMOOTH = 15
local MAX_PITCH = math.rad(89)
local ZOOM_STEP = 0.12      -- zoom amount per scroll tick
local MIN_FOV = 5
local MAX_FOV = 120
local HIDE_UI = true

-- State
local enabled = false
local pos, targetPos = Vector3.zero, Vector3.zero
local yaw, pitch = 0, 0
local heldKeys = {}
local savedCameraType, savedSubject, savedFov
local fov = 70
local hiddenGuis = {}
local SINK_NAME = "FreecamSink"
local function sink() return Enum.ContextActionResult.Sink end
local sinkKeys = {
	Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D,
	Enum.KeyCode.Q, Enum.KeyCode.E, Enum.KeyCode.Space,
	Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.Left, Enum.KeyCode.Right,
	Enum.KeyCode.Thumbstick1, Enum.KeyCode.ButtonA,
}

local function hideUI()
	if not HIDE_UI then return end
	local pg = player:FindFirstChildOfClass("PlayerGui")
	if pg then
		for _, gui in ipairs(pg:GetChildren()) do
			if gui:IsA("ScreenGui") and gui.Enabled then
				hiddenGuis[gui] = true
				gui.Enabled = false
			end
		end
	end
	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false) end)
end

local function showUI()
	for gui in pairs(hiddenGuis) do
		if gui.Parent then gui.Enabled = true end
	end
	table.clear(hiddenGuis)
	if HIDE_UI then
		pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true) end)
	end
end

local function updateFreecam(dt)
	UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	UserInputService.MouseIconEnabled = false

	local delta = UserInputService:GetMouseDelta()
	yaw -= delta.X * MOUSE_SENS
	pitch = math.clamp(pitch - delta.Y * MOUSE_SENS, -MAX_PITCH, MAX_PITCH)

	local orientation = CFrame.fromOrientation(pitch, yaw, 0)
	local look, right = orientation.LookVector, orientation.RightVector

	local move = Vector3.zero
	if heldKeys[Enum.KeyCode.W] then move += look end
	if heldKeys[Enum.KeyCode.S] then move -= look end
	if heldKeys[Enum.KeyCode.D] then move += right end
	if heldKeys[Enum.KeyCode.A] then move -= right end
	if heldKeys[Enum.KeyCode.E] or heldKeys[Enum.KeyCode.Space] then move += Vector3.yAxis end
	if heldKeys[Enum.KeyCode.Q] or heldKeys[Enum.KeyCode.LeftControl] or heldKeys[Enum.KeyCode.RightControl] then move -= Vector3.yAxis end

	if move.Magnitude > 0 then
		local speed = MOVE_SPEED
		if heldKeys[Enum.KeyCode.LeftShift] then speed *= BOOST_MULT end
		if heldKeys[Enum.KeyCode.LeftAlt] then speed *= SLOW_MULT end
		targetPos += move.Unit * speed * dt
	end

	pos = pos:Lerp(targetPos, 1 - math.exp(-SMOOTH * dt))
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.new(pos) * orientation
	camera.Focus = CFrame.new(pos + look)
	camera.FieldOfView = fov
end

local function enable()
	if enabled then return end
	enabled = true
	camera = workspace.CurrentCamera

	local look = camera.CFrame.LookVector
	yaw = math.atan2(-look.X, -look.Z)
	pitch = math.asin(math.clamp(look.Y, -1, 1))
	pos = camera.CFrame.Position
	targetPos = pos

	savedCameraType = camera.CameraType
	savedSubject = camera.CameraSubject
	savedFov = camera.FieldOfView
	fov = savedFov
	camera.CameraType = Enum.CameraType.Scriptable

	ContextActionService:BindActionAtPriority(SINK_NAME, sink, false, Enum.ContextActionPriority.High.Value + 100, table.unpack(sinkKeys))
	hideUI()
	RunService:BindToRenderStep("Freecam", Enum.RenderPriority.Last.Value, updateFreecam)
end

local function disable()
	if not enabled then return end
	enabled = false
	RunService:UnbindFromRenderStep("Freecam")
	table.clear(heldKeys)

	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	camera.CameraType = Enum.CameraType.Custom
	camera.CameraSubject = humanoid or savedSubject
	camera.FieldOfView = savedFov or 70

	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	UserInputService.MouseIconEnabled = true
	ContextActionService:UnbindAction(SINK_NAME)
	showUI()
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

	if input.KeyCode == TOGGLE_KEY then
		if UserInputService:GetFocusedTextBox() then return end
		if enabled then disable() else enable() end
		return
	end

	if enabled then
		heldKeys[input.KeyCode] = true
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Keyboard then
		heldKeys[input.KeyCode] = nil
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not enabled or input.UserInputType ~= Enum.UserInputType.MouseWheel then return end
	fov = math.clamp(fov * (1 - input.Position.Z * ZOOM_STEP), MIN_FOV, MAX_FOV)
end)

player.CharacterAdded:Connect(disable)
