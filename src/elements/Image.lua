local Creator = require("../modules/Creator")
local New = Creator.New

local Element = {}

local function ParseAspectRatio(aspectRatio)
	if type(aspectRatio) == "string" then
		local width, height = aspectRatio:match("(%d+):(%d+)")
		if width and height then
			local w, h = tonumber(width), tonumber(height)
			if w and h and h > 0 then
				return w / h
			end
		end
	elseif type(aspectRatio) == "number" and aspectRatio > 0 then
		return aspectRatio
	end
	return nil
end

function Element:New(Config)
	local ImageModule = {
		__type = "Image",
		Image = Config.Image or "",
		AspectRatio = Config.AspectRatio or "16:9",
		Radius = Config.Radius or Config.Window.ElementConfig.UICorner,
	}

	local MainImage = Creator.Image(
		ImageModule.Image,
		ImageModule.Image,
		ImageModule.Radius,
		Config.Window.Folder,
		"Image",
		false
	)

	if MainImage then
		MainImage.Parent = Config.Parent
		MainImage.Size = UDim2.new(1, 0, 0, 0)
		MainImage.BackgroundTransparency = 1
		ImageModule.ElementFrame = MainImage

		local aspectRatio = ParseAspectRatio(ImageModule.AspectRatio)
		if aspectRatio then
			New("UIAspectRatioConstraint", {
				Parent = MainImage,
				AspectRatio = aspectRatio,
				AspectType = "ScaleWithParentSize",
				DominantAxis = "Width",
			})
		end

		function ImageModule:Destroy()
			if MainImage then
				MainImage:Destroy()
				MainImage = nil
			end
		end
	else
		function ImageModule:Destroy()
		end
	end

	return ImageModule.__type, ImageModule
end

return Element
