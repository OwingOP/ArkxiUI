return function(Creator)
	return {
		-- More soon!

		Primary = "Icon",

		White = Color3.new(1, 1, 1),
		Black = Color3.new(0, 0, 0),

		Dialog = "Accent",

		Background = "Accent",
		BackgroundTransparency = 0,
		Hover = "Text",

		PanelBackground = "White",
		PanelBackgroundTransparency = 0.95,

		WindowBackground = "Background",

		WindowShadow = "Black",
		--WindowShadowTransparency = .7,

		WindowTopbarTitle = "Text",
		WindowTopbarAuthor = "Text",
		WindowTopbarIcon = "Icon",
		WindowTopbarButtonIcon = "Icon",

		--WindowSearchBarBackground = "Background",
		WindowSearchBarBackground = "Dialog",

		TabBackground = "Hover",
		TabBackgroundHover = "Hover",
		TabBackgroundHoverTransparency = 0.97,
		TabBackgroundActive = "Hover",
		TabBackgroundActiveTransparency = 0.93,
		TabText = "Text",
		TabTextTransparency = 0.3,
		TabTextTransparencyActive = 0,
		TabTitle = "Text",
		TabIcon = "Icon",
		TabIconTransparency = 0.4,
		TabIconTransparencyActive = 0.1,
		TabBorderTransparency = 1,
		TabBorderTransparencyActive = 0.75,
		TabBorder = "White",

		ElementBackground = "Text",
		ElementBackgroundTransparency = 0.93,
		ElementBackgroundHover = Creator:AddColor("ElementBackground", "#ffffff", 1 / 10),
		ElementTitle = "Text",
		ElementDesc = "Text",
		ElementIcon = "Icon",

		PopupBackground = "Background",
		PopupBackgroundTransparency = "BackgroundTransparency",
		PopupTitle = "Text",
		PopupContent = "Text",
		PopupIcon = "Icon",

		DialogBackground = "Dialog",
		DialogBackgroundTransparency = "BackgroundTransparency",
		DialogTitle = "Text",
		DialogContent = "Text",
		DialogIcon = "Icon",

		OnAccent = "Black",
		Card = "ElementBackground",
		CardHover = "ElementBackgroundHover",
		Sidebar = "PanelBackground",
		Control = "Button",
		Border = "Outline",
		ControlBorder = Color3.fromHex("#36363D"),
		TextSecondary = "ElementDesc",
		ToggleOff = Color3.fromHex("#2E2E33"),
		ToggleThumbOff = Color3.fromHex("#A1A1AA"),
		Toggle = "Button",
		ToggleBar = "OnAccent",

		Checkbox = "Primary",
		CheckboxIcon = "OnAccent",
		CheckboxBorder = "Outline",
		CheckboxBorderTransparency = 0.25,

		SliderIcon = "Icon",

		Slider = "Primary",
		SliderTrack = Color3.fromHex("#323238"),
		SliderThumb = "White",
		SliderIconFrom = "SliderIcon",
		SliderIconTo = "SliderIcon",

		ProgressBar = "Primary",
		ProgressBarTrack = "Text",
		ProgressBarTrackTransparency = 0.9,
		ProgressBarText = "Text",

		Tooltip = Color3.fromHex("#1F1F22"),
		TooltipText = "White",
		TooltipSecondary = "Primary",
		TooltipSecondaryText = "OnAccent",

		TabSectionIcon = "Icon",

		SectionIcon = "Icon",

		SectionExpandIcon = "Icon",
		SectionExpandIconTransparency = 0.4,
		SectionBox = "Text",
		SectionBoxTransparency = 0.95,
		SectionBoxBorder = "Outline",
		SectionBoxBorderTransparency = 0.25,
		SectionBoxBackground = "Text",
		SectionBoxBackgroundTransparency = 0.97,

		SearchBarBorder = "Outline",
		SearchBarBorderTransparency = 0.25,

		Notification = "Background",
		Notification2 = "White",
		Notification2Transparency = 0.92,
		NotificationTitle = "Text",
		NotificationTitleTransparency = 0,
		NotificationContent = "TextSecondary",
		NotificationContentTransparency = 0.2,
		NotificationDuration = "Primary",
		NotificationDurationTransparency = 0.65,
		NotificationBorder = "Outline",
		NotificationBorderTransparency = 0.25,

		DropdownTabBorder = "Outline",
		DropdownTabBackground = "ElementBackground",
		DropdownBackground = "Background",

		LabelBackground = "White",
		LabelBackgroundTransparency = 0.95,

		ViewportBackground = "ElementBackground",
		ViewportBackgroundTransparency = "ElementBackgroundTransparency",
	}
end
