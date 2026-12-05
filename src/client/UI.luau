--!strict
-- Small UI helper module for plain Roblox Instances.
-- Uses a 640x360 design resolution scaled with UIScale, and colours from Palette only.
-- Building blocks (AGENTS.md rule 6): Frame, TextLabel, TextButton, UIGradient, UIScale.
-- No UICorner or UIStroke: corners are square (pixel style) and outlines are thin Frames.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Palette = require(ReplicatedStorage.Shared.Palette)

local DESIGN_WIDTH = 640
local DESIGN_HEIGHT = 360
local FONT_BOLD = Enum.Font.GothamBold
local FONT_MEDIUM = Enum.Font.GothamMedium

local UI = {}

-- Creates a ScreenGui with a 640x360 root Frame scaled by UIScale to fit the viewport.
function UI.createScreen(name: string): (ScreenGui, Frame)
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	local screen = Instance.new("ScreenGui")
	screen.Name = name
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local root = Instance.new("Frame")
	root.Name = "Root"
	root.Size = UDim2.fromOffset(DESIGN_WIDTH, DESIGN_HEIGHT)
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.BackgroundTransparency = 1
	root.ZIndex = 2
	root.Parent = screen

	local uiScale = Instance.new("UIScale")
	uiScale.Parent = root

	local function updateScale()
		local camera = Workspace.CurrentCamera
		if camera == nil then
			return
		end
		local viewport = camera.ViewportSize
		if viewport.X <= 0 or viewport.Y <= 0 then
			return
		end
		uiScale.Scale = math.min(viewport.X / DESIGN_WIDTH, viewport.Y / DESIGN_HEIGHT)
	end

	local viewportConn: RBXScriptConnection? = nil
	local function bindCamera()
		if viewportConn ~= nil then
			viewportConn:Disconnect()
			viewportConn = nil
		end
		local camera = Workspace.CurrentCamera
		if camera ~= nil then
			viewportConn = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
			updateScale()
		end
	end

	Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera)
	bindCamera()

	screen.Parent = playerGui
	return screen, root
end

-- An outline just inside the edge of `parent`, made of four thin Frames.
-- Returns the transparent Frame that holds the four edges.
function UI.stroke(parent: GuiObject, color: Color3?, thickness: number?): Frame
	local width = thickness or 2
	local outline = Instance.new("Frame")
	outline.Name = "Outline"
	outline.Size = UDim2.fromScale(1, 1)
	outline.BackgroundTransparency = 1
	outline.BorderSizePixel = 0
	-- One layer above the parent, so the outline stays visible over child frames such as card headers.
	outline.ZIndex = parent.ZIndex + 1
	outline.Parent = parent

	-- Size and position of each edge: top, bottom, left, right.
	local edges = {
		{ UDim2.new(1, 0, 0, width), UDim2.fromScale(0, 0) },
		{ UDim2.new(1, 0, 0, width), UDim2.new(0, 0, 1, -width) },
		{ UDim2.new(0, width, 1, 0), UDim2.fromScale(0, 0) },
		{ UDim2.new(0, width, 1, 0), UDim2.new(1, -width, 0, 0) },
	}
	for _, edge in edges do
		local line = Instance.new("Frame")
		line.Size = edge[1]
		line.Position = edge[2]
		line.BackgroundColor3 = color or Palette.Bark
		line.BorderSizePixel = 0
		line.ZIndex = parent.ZIndex + 1
		line.Parent = outline
	end
	return outline
end

function UI.gradient(parent: GuiObject, topColor: Color3, bottomColor: Color3): UIGradient
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(topColor, bottomColor)
	gradient.Rotation = 90
	gradient.Parent = parent
	return gradient
end

function UI.panel(parent: Instance, size: UDim2, position: UDim2, anchorPoint: Vector2?): Frame
	local anchor = anchorPoint or Vector2.new(0, 0)

	local shadow = Instance.new("Frame")
	shadow.Name = "Shadow"
	shadow.Size = size
	shadow.Position = position + UDim2.fromOffset(0, 3)
	shadow.AnchorPoint = anchor
	shadow.BackgroundColor3 = Palette.Ink
	shadow.BackgroundTransparency = 0.72
	shadow.BorderSizePixel = 0
	shadow.ZIndex = 1
	shadow.Parent = parent

	local frame = Instance.new("Frame")
	frame.Size = size
	frame.Position = position
	frame.AnchorPoint = anchor
	frame.BackgroundColor3 = Palette.Parchment
	frame.BorderSizePixel = 0
	frame.ZIndex = 2
	frame.Parent = parent

	UI.gradient(frame, Palette.Parchment, Palette.ParchmentDark)
	UI.stroke(frame, Palette.Bark, 2)
	return frame
end

function UI.label(
	parent: Instance,
	text: string,
	size: UDim2,
	position: UDim2,
	textSize: number?,
	color: Color3?,
	alignment: Enum.TextXAlignment?,
	isBold: boolean?
): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = size
	label.Position = position
	label.BackgroundTransparency = 1
	label.Font = if isBold == false then FONT_MEDIUM else FONT_BOLD
	label.Text = text
	label.TextSize = textSize or 14
	label.TextColor3 = color or Palette.Ink
	label.TextXAlignment = alignment or Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.ZIndex = 3
	label.Parent = parent
	return label
end

function UI.button(
	parent: Instance,
	text: string,
	size: UDim2,
	position: UDim2,
	textSize: number?,
	bgColor: Color3?
): TextButton
	local button = Instance.new("TextButton")
	button.Size = size
	button.Position = position
	button.BackgroundColor3 = bgColor or Palette.Clay
	button.BorderSizePixel = 0
	button.Font = FONT_BOLD
	button.Text = text
	button.TextSize = textSize or 14
	button.TextColor3 = Palette.Cream
	button.AutoButtonColor = true
	button.ZIndex = 3
	button.Parent = parent

	UI.stroke(button, Palette.Ink, 2)

	local baseY = position.Y
	button.MouseButton1Down:Connect(function()
		button.Position = UDim2.new(position.X, baseY + UDim.new(0, 2))
	end)
	local function resetPos()
		button.Position = position
	end
	button.MouseButton1Up:Connect(resetPos)
	button.MouseLeave:Connect(resetPos)

	return button
end

return UI
