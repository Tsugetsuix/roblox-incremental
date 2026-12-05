--!strict
-- The small UI helper every screen uses. Plain Instances, no framework.
--
-- Screens are laid out on a fixed 640x360 design canvas (UI.DesignWidth x UI.DesignHeight).
-- A UIScale on the canvas scales it to the real window, so 1920x1080 is exactly 3x.
-- Use offsets (pixels on the design canvas) for all sizes and positions.
--
-- Allowed building blocks: Frame, TextLabel, TextButton, UIGradient (+ UIScale here).
-- No images and no asset IDs. Colours come only from Palette.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Palette = require(ReplicatedStorage.Shared.Palette)

local UI = {}

UI.DesignWidth = 640
UI.DesignHeight = 360
UI.Font = Enum.Font.Arcade -- pixel-style font
UI.BorderSize = 2 -- design pixels of the dark outline around panels and buttons

export type Props = {
	Name: string?,
	Size: UDim2?,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	Color: Color3?,
	Parent: Instance?,
}

export type TextProps = Props & {
	Text: string?,
	TextColor: Color3?,
	TextSize: number?,
	TextXAlignment: Enum.TextXAlignment?,
}

-- Shorthand for a position or size in design pixels.
function UI.px(x: number, y: number): UDim2
	return UDim2.fromOffset(x, y)
end

local function applyBase(instance: GuiObject, props: Props)
	instance.Name = props.Name or instance.ClassName
	instance.Size = props.Size or UI.px(0, 0)
	instance.Position = props.Position or UI.px(0, 0)
	instance.AnchorPoint = props.AnchorPoint or Vector2.zero
	instance.BorderSizePixel = 0
end

local function applyText(instance: TextLabel | TextButton, props: TextProps)
	instance.Font = UI.Font
	instance.Text = props.Text or ""
	instance.TextColor3 = props.TextColor or Palette.Ink
	instance.TextSize = props.TextSize or 14
	instance.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Center
end

-- Creates a ScreenGui with a centred 640x360 canvas that scales with the window.
-- Returns the ScreenGui (to destroy it) and the canvas (to put things in).
function UI.screen(name: string): (ScreenGui, Frame)
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local canvas = Instance.new("Frame")
	canvas.Name = "Canvas"
	canvas.Size = UI.px(UI.DesignWidth, UI.DesignHeight)
	canvas.Position = UDim2.fromScale(0.5, 0.5)
	canvas.AnchorPoint = Vector2.new(0.5, 0.5)
	canvas.BackgroundTransparency = 1
	canvas.Parent = gui

	local scale = Instance.new("UIScale")
	scale.Parent = canvas

	local function fit()
		local camera = Workspace.CurrentCamera
		if camera == nil then
			return
		end
		local view = camera.ViewportSize
		scale.Scale = math.min(view.X / UI.DesignWidth, view.Y / UI.DesignHeight)
	end
	fit()
	if Workspace.CurrentCamera then
		Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	end

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return gui, canvas
end

-- A plain coloured rectangle.
function UI.frame(props: Props): Frame
	local frame = Instance.new("Frame")
	applyBase(frame, props)
	frame.BackgroundColor3 = props.Color or Palette.Parchment
	frame.Parent = props.Parent
	return frame
end

-- A panel: a dark outline with a coloured fill inside. Put children in the returned `inner`.
function UI.panel(props: Props): (Frame, Frame)
	local outer = UI.frame({
		Name = props.Name,
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		Color = Palette.Ink,
		Parent = props.Parent,
	})
	local inner = UI.frame({
		Name = "Inner",
		Size = UDim2.new(1, -2 * UI.BorderSize, 1, -2 * UI.BorderSize),
		Position = UI.px(UI.BorderSize, UI.BorderSize),
		Color = props.Color or Palette.Parchment,
		Parent = outer,
	})
	return outer, inner
end

-- Text with no background.
function UI.label(props: TextProps): TextLabel
	local label = Instance.new("TextLabel")
	applyBase(label, props)
	applyText(label, props)
	label.BackgroundTransparency = 1
	label.Parent = props.Parent
	return label
end

-- A clickable panel with text. `onClick` runs on the client only: use it to fire a remote.
-- Returns the button (the coloured inner part) so you can change its colour and text later.
function UI.button(props: TextProps, onClick: () -> ()): TextButton
	local outer = UI.frame({
		Name = props.Name,
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		Color = Palette.Ink,
		Parent = props.Parent,
	})
	local button = Instance.new("TextButton")
	applyBase(button, {
		Name = "Button",
		Size = UDim2.new(1, -2 * UI.BorderSize, 1, -2 * UI.BorderSize),
		Position = UI.px(UI.BorderSize, UI.BorderSize),
	})
	applyText(button, props)
	button.BackgroundColor3 = props.Color or Palette.Clay
	button.AutoButtonColor = false
	button.Parent = outer
	button.Activated:Connect(onClick)
	return button
end

-- A soft top-to-bottom shade on any frame or button, for the pixel-panel look.
function UI.shade(target: GuiObject, top: Color3, bottom: Color3): UIGradient
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(top, bottom)
	gradient.Rotation = 90
	gradient.Parent = target
	return gradient
end

return UI
