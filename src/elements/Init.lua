local function RemoveByValue(tbl, target)
	if not tbl then
		return
	end
	for i = #tbl, 1, -1 do
		if tbl[i] == target then
			table.remove(tbl, i)
			return
		end
	end
end

return {
	Elements = {
		Paragraph = require("./Paragraph"),
		Button = require("./Button"),
		Toggle = require("./Toggle"),
		Slider = require("./Slider"),
		ScrollWheel = require("./ScrollWheel"),
		ProgressBar = require("./ProgressBar"),
		Keybind = require("./Keybind"),
		Input = require("./Input"),
		Dropdown = require("./Dropdown"),
		Code = require("./Code"),
		Colorpicker = require("./Colorpicker"),
		Status = require("./Status"),
		Log = require("./Log"),
		ButtonRow = require("./ButtonRow"),
		ThemeManager = require("./ThemeManager"),
		ConfigManager = require("./ConfigManager"),
		SettingsPanel = require("./SettingsPanel"),
		Section = require("./Section"),
		Tabbox = require("./Tabbox"),
		Divider = require("./Divider"),
		Space = require("./Space"),
		Image = require("./Image"),
		Group = require("./Group"),
		HStack = require("./HStack"),
		VStack = require("./VStack"),
		Viewport = require("./Viewport"),
		--Video       = require("./Video"),
	},
	Load = function(tbl, Container, Elements, Window, ArkxiUI, OnElementCreateFunction, ElementsModule, UIScale, Tab)
		local targetTab = Tab or tbl
		for name, module in next, Elements do
			tbl[name] = function(self, config)
				config = config or {}
				config.Tab = targetTab
				config.ParentType = tbl.__type
				config.ParentTable = tbl
				config.Index = #tbl.Elements + 1
				config.GlobalIndex = #Window.AllElements + 1
				config.Parent = Container
				config.Window = Window
				config.ArkxiUI = ArkxiUI
				config.UIScale = UIScale
				config.ElementsModule = ElementsModule

				local _elementInstance, content = module:New(config)

				if config.Flag and typeof(config.Flag) == "string" then
					if Window.CurrentConfig then
						Window.CurrentConfig:Register(config.Flag, content)

						if Window.PendingConfigData and Window.PendingConfigData[config.Flag] then
							local data = Window.PendingConfigData[config.Flag]

							local ConfigManager = Window.ConfigManager
							if ConfigManager and ConfigManager.Parser and ConfigManager.Parser[data.__type] then
								task.defer(function()
									local success, err = pcall(function()
										ConfigManager.Parser[data.__type].Load(content, data)
									end)

									if success then
										Window.PendingConfigData[config.Flag] = nil
									else
										warn(
											"[ ArkxiUI ] Failed to apply pending config for '"
												.. config.Flag
												.. "': "
												.. tostring(err)
										)
									end
								end)
							end
						end
					else
						Window.PendingFlags = Window.PendingFlags or {}
						Window.PendingFlags[config.Flag] = content
					end
				end

				table.insert(Window.AllElements, content)
				config.GlobalIndex = #Window.AllElements
				table.insert(tbl.Elements, content)
				config.Index = #tbl.Elements
				if targetTab and targetTab ~= tbl and targetTab.Elements then
					table.insert(targetTab.Elements, content)
				end

				local frame
				for key, value in next, content do
					if typeof(value) == "table" and key ~= "ElementFrame" and key:match("Frame$") then
						frame = value
						break
					end
				end

				if frame and frame.UIElements then
					content.ElementFrame = frame.UIElements.Main
					function content:SetTitle(title)
						return frame.SetTitle and frame:SetTitle(title)
					end
					function content:SetDesc(desc)
						return frame.SetDesc and frame:SetDesc(desc)
					end
					function content:SetImage(image, size)
						return frame.SetImage and frame:SetImage(image, size)
					end
					function content:SetThumbnail(image, size)
						return frame.SetThumbnail and frame:SetThumbnail(image, size)
					end
					function content:Highlight()
						if frame.Highlight then
							frame:Highlight()
						end
					end

					local origDestroy = content.Destroy
					function content:Destroy()
						if origDestroy then
							origDestroy(content)
						elseif frame.Destroy then
							frame:Destroy()
						end

						RemoveByValue(Window.AllElements, content)
						RemoveByValue(tbl.Elements, content)
						if targetTab and targetTab ~= tbl and targetTab.Elements then
							RemoveByValue(targetTab.Elements, content)
						end
						if tbl.UpdateAllElementShapes then
							tbl:UpdateAllElementShapes(tbl)
						end
					end
				end

				if Window.NewElements and tbl.UpdateAllElementShapes then
					tbl:UpdateAllElementShapes(tbl)
				end

				if OnElementCreateFunction then
					OnElementCreateFunction(content, tbl.Elements)
				end
				return content
			end
		end

		function tbl:UpdateAllElementShapes(containerTbl)
			if not containerTbl or not containerTbl.Elements then
				return
			end
			for i, element in ipairs(containerTbl.Elements) do
				local frame
				for key, value in pairs(element) do
					if typeof(value) == "table" and key ~= "ElementFrame" and key:match("Frame$") then
						frame = value
						break
					end
				end

				if not frame and element.UpdateShape then
					frame = element
				end

				if frame then
					frame.Index = i
					if frame.UpdateShape then
						frame.UpdateShape(containerTbl)
					end
				end
			end
		end
	end,
}
