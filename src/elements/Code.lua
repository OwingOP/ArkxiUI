local Creator = require("../modules/Creator")
local CodeComponent = require("../components/ui/Code")

local Element = {}

function Element:New(Config)
	local Code = {
		__type = "Code",
		Title = Config.Title,
		Code = Config.Code,
		CodeSize = Config.CodeSize or 14,
		Height = Config.Height,
		CodeTheme = Config.CodeTheme,
		Locked = false,
		CanCopied = Config.CanCopied ~= false,
		OnCopy = Config.OnCopy,

		Index = Config.Index,
	}

	local CanCallback = not Code.Locked

	local function GetUIScale()
		local s = (Config.Window and Config.Window.GetUIScale and Config.Window:GetUIScale())
			or (Config.ArkxiUI and Config.ArkxiUI.UIScale)
			or Config.UIScale
			or 1
		if type(s) ~= "number" or s <= 0 then
			return 1
		end
		return s
	end

	local CodeElement = CodeComponent.New(Code, Config.Window, Config.Parent, function()
		if CanCallback then
			local NewTitle = Code.Title or "code"
			local success, result = pcall(function()
				if setclipboard then
					setclipboard(Code.Code)
				elseif toclipboard then
					toclipboard(Code.Code)
				else
					error("Clipboard API unavailable")
				end

				if Code.OnCopy then
					Code.OnCopy()
				end
			end)
			if not success then
				Config.ArkxiUI:Notify({
					Title = "Error",
					Content = "The " .. NewTitle .. " is not copied. Error: " .. tostring(result),
					Icon = "close-circle-linear",
					Duration = 5,
				})
			end
		end
	end, GetUIScale)

	function Code:SetCode(code)
		CodeElement.Set(code)
		Code.Code = code
	end

	function Code:Set(code)
		return Code.SetCode(code)
	end

	function Code:Destroy()
		if CodeElement and CodeElement.Destroy then
			CodeElement.Destroy()
		end
	end

	function Code.UpdateShape(Tab)
		if Config.Window.NewElements and Tab and Tab.Elements then
			local newShape = Creator:GetElementPosition(
				Tab.Elements,
				Code.Index,
				Config.ParentType == "HStack" or Config.ParentType == "Group"
			)

			if newShape and CodeElement.CodeFrameModule then
				CodeElement.CodeFrameModule:SetType(newShape)
				if CodeElement.TopbarFrameModule then
					CodeElement.TopbarFrameModule:SetType(
						table.find({ "Squircle-BL-BR", "SquircleH-BL-BR" }, newShape) ~= nil and "Square" or newShape
					)
				end
			end
		end
	end

	Code.UIElements = { Main = CodeElement.CodeFrame }
	Code.ElementFrame = CodeElement.CodeFrame

	return Code.__type, Code
end

return Element
