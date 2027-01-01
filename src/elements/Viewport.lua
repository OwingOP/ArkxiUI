local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))

local Creator = require("../modules/Creator")
local New = Creator.New

local Element = {}

local function SafeGetPivotPos(obj)
	if not obj then
		return nil
	end
	local ok, pivot = pcall(function()
		return obj:GetPivot()
	end)
	if ok and pivot then
		return pivot.Position
	end
	if obj.IsA and obj:IsA("BasePart") then
		return obj.Position
	end
	return nil
end

local function SafeGetMaxExtent(obj)
	if not obj then
		return 4
	end
	if obj.IsA and obj:IsA("BasePart") then
		return math.max(obj.Size.X, obj.Size.Y, obj.Size.Z, 0.5)
	end
	local ok, _, size = pcall(function()
		return obj:GetBoundingBox()
	end)
	if ok and size then
		return math.max(size.X, size.Y, size.Z, 0.5)
	end
	return 4
end

function Element:New(Config)
	local Viewport = {
		__type = "Viewport",
		Object = Config.Object,
		Camera = Config.Camera or Instance.new("Camera"),
		Interactive = Config.Interactive or false,
		Height = Config.Height or 200,
		Focused = Config.Focused ~= false,
	}

	local Dragging = false
	local Pinching = false
	local LastMousePos, LastPinchDist = nil, 0
	local MinZoom = 1
	local MaxZoom = math.max(SafeGetMaxExtent(Viewport.Object) * 8, 50)
	local destroyed = false
	local TabScrollFrame = Config.Tab and Config.Tab.UIElements and Config.Tab.UIElements.ContainerFrame

	local Main = Creator.NewRoundFrame(Config.Window.ElementConfig.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 0, Viewport.Height),
		Parent = Config.Parent,
		ThemeTag = {
			ImageColor3 = "ViewportBackground",
			ImageTransparency = "ViewportBackgroundTransparency",
		},
	}, {
		New("CanvasGroup", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, Config.Window.ElementConfig.UICorner),
			}),
			New("ViewportFrame", {
				Name = "Viewport",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				CurrentCamera = Viewport.Camera,
				Active = Viewport.Interactive,
			}, {
				Viewport.Object,
			}),
		}),
	})

	local function RestoreScrolling()
		if TabScrollFrame and TabScrollFrame.Parent then
			TabScrollFrame.ScrollingEnabled = true
		end
	end

	local function IsTouchInsideViewport(Position)
		local AbsPos = Main.CanvasGroup.Viewport.AbsolutePosition
		local Size = Main.CanvasGroup.Viewport.AbsoluteSize
		return Position.X >= AbsPos.X
			and Position.X <= AbsPos.X + Size.X
			and Position.Y >= AbsPos.Y
			and Position.Y <= AbsPos.Y + Size.Y
	end

	local function ApplyZoom(zoomDelta)
		local cam = Viewport.Camera
		local target = SafeGetPivotPos(Viewport.Object)
		if not cam or not target then
			return
		end
		local offset = cam.CFrame.Position - target
		local dist = offset.Magnitude
		if dist < 0.001 then
			return
		end
		local nextDist = math.clamp(dist - zoomDelta, MinZoom, MaxZoom)
		local nextPos = target + (offset.Unit * nextDist)
		cam.CFrame = CFrame.new(nextPos, target)
	end

	local CurInput = Config.ArkxiUI.GenerateGUID()

	local function ReleaseInput()
		Dragging = false
		Pinching = false
		LastMousePos = nil
		if Config.ArkxiUI and Config.ArkxiUI.CurrentInput == CurInput then
			Config.ArkxiUI.CurrentInput = nil
		end
		RestoreScrolling()
	end

	Creator.AddSignal(Main.CanvasGroup.Viewport.MouseEnter, function()
		if Viewport.Interactive and TabScrollFrame then
			TabScrollFrame.ScrollingEnabled = false
		end
	end)

	Creator.AddSignal(Main.CanvasGroup.Viewport.MouseLeave, function()
		if not Dragging and not Pinching then
			RestoreScrolling()
		end
	end)

	Creator.AddSignal(Main.CanvasGroup.Viewport.InputEnded, function(Input)
		if
			Input.UserInputType == Enum.UserInputType.MouseMovement
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			RestoreScrolling()
		end
	end)

	Creator.AddSignal(Main.CanvasGroup.Viewport.InputBegan, function(Input)
		if destroyed or not Viewport.Interactive then
			return
		end
		if
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or (Input.UserInputType == Enum.UserInputType.Touch and not Pinching)
		then
			if Config.ArkxiUI and Config.ArkxiUI.CurrentInput and Config.ArkxiUI.CurrentInput ~= CurInput then
				return
			end
			if Config.ArkxiUI then
				Config.ArkxiUI.CurrentInput = CurInput
			end

			Dragging = true
			LastMousePos = Input.Position
		end
	end)

	Creator.AddSignal(UserInputService.InputEnded, function(Input)
		if destroyed or not Viewport.Interactive then
			return
		end
		if
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			if Config.ArkxiUI and Config.ArkxiUI.CurrentInput and Config.ArkxiUI.CurrentInput ~= CurInput then
				return
			end
			ReleaseInput()
		end
	end)

	Creator.AddSignal(UserInputService.InputChanged, function(Input)
		if destroyed or not (Viewport.Interactive and Dragging and not Pinching) then
			return
		end
		if
			Input.UserInputType ~= Enum.UserInputType.MouseMovement
			and Input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		if not LastMousePos then
			LastMousePos = Input.Position
			return
		end

		local MouseDelta = Input.Position - LastMousePos
		LastMousePos = Input.Position

		local Position = SafeGetPivotPos(Viewport.Object)
		local Camera = Viewport.Camera
		if not Position or not Camera then
			return
		end

		local RotationY = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), -MouseDelta.X * 0.02)
		Camera.CFrame = CFrame.new(Position) * RotationY * CFrame.new(-Position) * Camera.CFrame

		local RotationX = CFrame.fromAxisAngle(Camera.CFrame.RightVector, -MouseDelta.Y * 0.02)
		local PitchedCFrame = CFrame.new(Position) * RotationX * CFrame.new(-Position) * Camera.CFrame

		if PitchedCFrame.UpVector.Y > 0.1 then
			Camera.CFrame = PitchedCFrame
		end
	end)

	Creator.AddSignal(Main.CanvasGroup.Viewport.InputChanged, function(Input)
		if destroyed or not Viewport.Interactive then
			return
		end
		if Input.UserInputType == Enum.UserInputType.MouseWheel then
			ApplyZoom(Input.Position.Z * 2)
		end
	end)

	Creator.AddSignal(UserInputService.TouchPinch, function(touchPositions, scale, velocity, state)
		if destroyed or not Viewport.Interactive then
			return
		end
		if not touchPositions or #touchPositions < 2 then
			return
		end
		if not IsTouchInsideViewport(touchPositions[1]) or not IsTouchInsideViewport(touchPositions[2]) then
			return
		end

		if state == Enum.UserInputState.Begin then
			Pinching = true
			Dragging = false
			LastPinchDist = (touchPositions[1] - touchPositions[2]).Magnitude
		elseif state == Enum.UserInputState.Change then
			if Pinching then
				local currentDist = (touchPositions[1] - touchPositions[2]).Magnitude
				local delta = (currentDist - LastPinchDist) * 0.03
				LastPinchDist = currentDist
				ApplyZoom(delta)
			end
		elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
			Pinching = false
		end
	end)

	local function FocusCamera()
		local ModelPosition = SafeGetPivotPos(Viewport.Object)
		if not ModelPosition then
			return
		end
		local MaxExtent = SafeGetMaxExtent(Viewport.Object)
		MinZoom = math.max(MaxExtent * 0.75, 1)
		MaxZoom = math.max(MaxExtent * 8, 50)
		local CameraDistance = math.clamp(MaxExtent * 2, MinZoom, MaxZoom)
		Viewport.Camera.CFrame =
			CFrame.new(ModelPosition + Vector3.new(0, MaxExtent / 2, CameraDistance), ModelPosition)
	end

	if Viewport.Focused then
		FocusCamera()
	end

	function Viewport:SetObject(Object, IsClone)
		if IsClone and Object then
			Object = Object:Clone()
		end
		if Viewport.Object then
			Viewport.Object:Destroy()
		end

		Viewport.Object = Object
		if Viewport.Object then
			Viewport.Object.Parent = Main.CanvasGroup.Viewport
			local maxExt = SafeGetMaxExtent(Viewport.Object)
			MinZoom = math.max(maxExt * 0.75, 1)
			MaxZoom = math.max(maxExt * 8, 50)
		end
	end

	function Viewport:SetHeight(Height)
		Main.Size = UDim2.new(1, 0, 0, Height)
	end

	function Viewport:Focus()
		if Viewport.Object then
			FocusCamera()
		end
	end

	function Viewport:SetCamera(Camera)
		Viewport.Camera = Camera
		Main.CanvasGroup.Viewport.CurrentCamera = Camera
	end

	function Viewport:SetInteractive(Interactive)
		Viewport.Interactive = Interactive
		Main.CanvasGroup.Viewport.Active = Interactive
		if not Interactive then
			ReleaseInput()
		end
	end

	function Viewport:Destroy()
		if destroyed then
			return
		end
		destroyed = true
		ReleaseInput()
		if Main then
			Main:Destroy()
		end
	end

	Creator.AddSignal(Main.Destroying, function()
		destroyed = true
		ReleaseInput()
	end)

	Viewport.Main = Main
	Viewport.ElementFrame = Main

	return Viewport.__type, Viewport
end

return Element
