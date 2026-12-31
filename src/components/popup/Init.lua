local PopupModule = {}

local Creator = require("../../modules/Creator")
local New = Creator.New

function PopupModule.new(PopupConfig, Parent)
	local Popup = {
		Title = PopupConfig.Title or "Dialog",
		Content = PopupConfig.Content,
		Icon = PopupConfig.Icon,
		IconThemed = PopupConfig.IconThemed,
		Thumbnail = PopupConfig.Thumbnail,
		Buttons = PopupConfig.Buttons or {},

		IconSize = 22,
	}

	local ArkxiUI = PopupConfig.ArkxiUI
	local Window = ArkxiUI and ArkxiUI.Window
	local Folder = (Window and Window.Folder) or "Temp"

	local DialogInit = require("../window/Dialog")
	local Dialog = DialogInit.Create(true, "Popup", Window, ArkxiUI, Parent)

	local ThumbnailSize = 180
	local UISize = 400
	if Popup.Thumbnail and Popup.Thumbnail.Image then
		UISize = 400 + math.floor(ThumbnailSize * 0.5)
	end

	local vpW = 720
	local cam = workspace.CurrentCamera
	if cam and cam.ViewportSize and cam.ViewportSize.X > 0 then
		vpW = cam.ViewportSize.X
	end
	local scale = (ArkxiUI and ArkxiUI.UIScale) or 1
	if scale <= 0 then
		scale = 1
	end
	UISize = math.min(UISize, math.max(240, math.floor((vpW - 32) / scale)))

	Dialog.UIElements.Main.AutomaticSize = "Y"
	Dialog.UIElements.Main.Size = UDim2.new(0, UISize, 0, 0)

	local IconFrame
	if Popup.Icon then
		IconFrame = Creator.Image(
			Popup.Icon,
			Popup.Title .. ":" .. Popup.Icon,
			0,
			Folder,
			"Popup",
			true,
			Popup.IconThemed,
			"PopupIcon"
		)
		IconFrame.Size = UDim2.new(0, Popup.IconSize, 0, Popup.IconSize)
		IconFrame.LayoutOrder = -1
	end

	local Title = New("TextLabel", {
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Text = Popup.Title,
		TextXAlignment = "Left",
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		ThemeTag = {
			TextColor3 = "PopupTitle",
		},
		TextSize = 18,
		TextWrapped = true,
		Size = UDim2.new(1, IconFrame and (-Popup.IconSize - 12) or 0, 0, 0),
	})

	local IconAndTitleContainer = New("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = "Y",
		Size = UDim2.new(1, 0, 0, 0),
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 12),
			FillDirection = "Horizontal",
			VerticalAlignment = "Center",
		}),
		IconFrame,
		Title,
	})

	local NoteText
	if Popup.Content and Popup.Content ~= "" then
		NoteText = New("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
			TextXAlignment = "Left",
			Text = Popup.Content,
			TextSize = 14,
			TextTransparency = 0.25,
			ThemeTag = {
				TextColor3 = "PopupContent",
			},
			BackgroundTransparency = 1,
			RichText = true,
			TextWrapped = true,
		})
	end

	local ButtonsContainer = New("Frame", {
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
		Visible = #Popup.Buttons > 0,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 8),
			FillDirection = "Horizontal",
			HorizontalAlignment = "Right",
			VerticalAlignment = "Center",
		}),
	})

	local ThumbnailFrame
	if Popup.Thumbnail and Popup.Thumbnail.Image then
		local ThumbnailTitle
		if Popup.Thumbnail.Title then
			ThumbnailTitle = New("TextLabel", {
				Text = Popup.Thumbnail.Title,
				ThemeTag = {
					TextColor3 = "Text",
				},
				TextSize = 16,
				FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
				BackgroundTransparency = 1,
				AutomaticSize = "XY",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
			})
		end
		ThumbnailFrame = New("ImageLabel", {
			Image = Popup.Thumbnail.Image,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, ThumbnailSize, 1, 0),
			Parent = Dialog.UIElements.Main,
			ScaleType = "Crop",
		}, {
			ThumbnailTitle,
			New("UICorner", {
				CornerRadius = UDim.new(0, 20),
			}),
		})
	end

	New("Frame", {
		Size = UDim2.new(1, ThumbnailFrame and -ThumbnailSize or 0, 1, 0),
		Position = UDim2.new(0, ThumbnailFrame and ThumbnailSize or 0, 0, 0),
		BackgroundTransparency = 1,
		Parent = Dialog.UIElements.Main,
	}, {
		New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 16),
				FillDirection = "Vertical",
			}),
			IconAndTitleContainer,
			NoteText,
			ButtonsContainer,
			New("UIPadding", {
				PaddingTop = UDim.new(0, 16),
				PaddingLeft = UDim.new(0, 16),
				PaddingRight = UDim.new(0, 16),
				PaddingBottom = UDim.new(0, 16),
			}),
		}),
	})

	local CreateButton = require("../ui/Button").New
	for _, values in ipairs(Popup.Buttons) do
		local btn = CreateButton(values.Title, values.Icon, values.Callback, values.Variant, ButtonsContainer, Dialog)
		if btn then
			btn.Size = UDim2.new(0, 0, 0, 44)
			btn.AutomaticSize = "X"
		end
	end

	function Popup:Close()
		Dialog:Close()
	end

	Dialog:Open()

	return Popup
end

return PopupModule
