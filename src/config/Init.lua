local cloneref = (cloneref or clonereference or function(instance) return instance end)


local RunService = cloneref(game:GetService("RunService"))
local HttpService = cloneref(game:GetService("HttpService"))

local Window

local function sanitizeConfigName(name)
    if type(name) ~= "string" then
        return nil, "Invalid config name"
    end
    local trimmed = name:match("^%s*(.-)%s*$")
    if not trimmed or trimmed == "" or #trimmed > 64 then
        return nil, "Invalid config name"
    end
    if trimmed == "." or trimmed:find("/", 1, true) or trimmed:find("\\", 1, true) or trimmed:find("..", 1, true) or trimmed:find("[%c]") then
        return nil, "Invalid config name"
    end
    return trimmed
end

local ConfigManager
ConfigManager = {
    Folder = nil,
    Path = nil,
    Configs = {},
    Parser = {
        Colorpicker = {
            Save = function(obj)
                return {
                    __type = obj.__type,
                    value = obj.Default:ToHex(),
                    transparency = obj.Transparency or nil,
                }
            end,
            Load = function(element, data)
                if element and element.Update then
                    element:Update(Color3.fromHex(data.value), data.transparency or nil)
                end
            end
        },
        Dropdown = {
            Save = function(obj)
                return {
                    __type = obj.__type,
                    value = obj.Value,
                }
            end,
            Load = function(element, data)
                if element and element.Select then
                    element:Select(data.value)
                end
            end
        },
        Input = {
            Save = function(obj)
                return {
                    __type = obj.__type,
                    value = obj.Value,
                }
            end,
            Load = function(element, data)
                if element and element.Set then
                    element:Set(data.value)
                end
            end
        },
        Keybind = {
            Save = function(obj)
                return {
                    __type = obj.__type,
                    value = obj.Value,
                }
            end,
            Load = function(element, data)
                if element and element.Set then
                    element:Set(data.value)
                end
            end
        },
        Slider = {
            Save = function(obj)
                return {
                    __type = obj.__type,
                    value = obj.Value.Default,
                }
            end,
            Load = function(element, data)
                if element and element.Set then
                    element:Set(tonumber(data.value))
                end
            end
        },
        Toggle = {
            Save = function(obj)
                return {
                    __type = obj.__type,
                    value = obj.Value,
                }
            end,
            Load = function(element, data)
                if element and element.Set then
                    element:Set(data.value)
                end
            end
        },
    }
}

function ConfigManager:Init(WindowTable)
    if not WindowTable.Folder then
        warn("[ ArkxiUI.ConfigManager ] Window.Folder is not specified.")
        return false
    end
    if RunService:IsStudio() or not writefile then
        warn("[ ArkxiUI.ConfigManager ] The config system doesn't work in the studio.")
        return false
    end
    
    Window = WindowTable
    ConfigManager.Folder = Window.Folder
    ConfigManager.Path = "ArkxiUI/" .. tostring(ConfigManager.Folder) .. "/config/"
    
    if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(ConfigManager.Path) then
        makefolder(ConfigManager.Path)
    end
    
    local files = ConfigManager:AllConfigs()
    
    for _, f in next, files do
        if type(ConfigManager.Configs[f]) ~= "table" then
            local fullPath = ConfigManager.Path .. f .. ".json"
            if type(isfile) == "function" and type(readfile) == "function" then
                local okEx, exists = pcall(isfile, fullPath)
                if okEx and exists then
                    local okRead, raw = pcall(readfile, fullPath)
                    if okRead and type(raw) == "string" then
                        local parsedOk, parsed = pcall(function()
                            return HttpService:JSONDecode(raw)
                        end)
                        ConfigManager.Configs[f] = {
                            Name = f,
                            Path = fullPath,
                            AutoLoad = (parsedOk and type(parsed) == "table" and parsed.__autoload == true),
                            Elements = {},
                            CustomData = (parsedOk and type(parsed) == "table" and type(parsed.__custom) == "table" and parsed.__custom) or {},
                        }
                    end
                end
            end
        end
    end
    
    return ConfigManager
end

function ConfigManager:SetPath(customPath)
    if not customPath then
        warn("[ ArkxiUI.ConfigManager ] Custom path is not specified.")
        return false
    end
    
    ConfigManager.Path = customPath
    if not customPath:match("/$") then
        ConfigManager.Path = customPath .. "/"
    end
    
    if not isfolder(ConfigManager.Path) then
        makefolder(ConfigManager.Path)
    end
    
    return true
end

function ConfigManager:CreateConfig(configFilename, autoload)
    if not configFilename then
        return false, "No config file is selected"
    end
    local cleanName, nameErr = sanitizeConfigName(configFilename)
    if not cleanName then
        return false, nameErr
    end
    if not ConfigManager.Path then
        return false, "Config manager is not initialized"
    end
    local currentName = cleanName
    local ConfigModule = {
        Name = currentName,
        Path = ConfigManager.Path .. currentName .. ".json",
        Elements = {},
        CustomData = {},
        AutoLoad = autoload or false,
        Version = 1.2,
    }
    
    function ConfigModule:SetAsCurrent()
        Window:SetCurrentConfig(ConfigModule)
    end
    
    function ConfigModule:Register(Name, Element)
        ConfigModule.Elements[Name] = Element
    end
    
    function ConfigModule:Set(key, value)
        ConfigModule.CustomData[key] = value
    end
    
    function ConfigModule:Get(key)
        return ConfigModule.CustomData[key]
    end
    
    function ConfigModule:SetAutoLoad(Value)
        ConfigModule.AutoLoad = Value
    end
    
    function ConfigModule:Save()
        if Window.PendingFlags then
            for flag, element in next, Window.PendingFlags do
                ConfigModule:Register(flag, element)
            end
        end
        
        local saveData = {
            __version = ConfigModule.Version,
            __elements = {},
            __autoload = ConfigModule.AutoLoad,
            __custom = ConfigModule.CustomData
        }
        
        for name, element in next, ConfigModule.Elements do
            if ConfigManager.Parser[element.__type] then
                saveData.__elements[tostring(name)] = ConfigManager.Parser[element.__type].Save(element)
            end
        end
        
        local jsonData = HttpService:JSONEncode(saveData)
        if writefile then 
            writefile(ConfigModule.Path, jsonData)
        end
        
        return saveData
    end
    
    function ConfigModule:Load()
        if isfile and not isfile(ConfigModule.Path) then 
            return false, "Config file does not exist" 
        end
        
        local success, loadData = pcall(function()
            local readfile = readfile or function() 
                warn("[ ArkxiUI.ConfigManager ] The config system doesn't work in the studio.") 
                return nil 
            end
            return HttpService:JSONDecode(readfile(ConfigModule.Path))
        end)
        
        if not success then
            return false, "Failed to parse config file"
        end
        
        if not loadData.__version then
            local migratedData = {
                __version = ConfigModule.Version,
                __elements = loadData,
                __custom = {}
            }
            loadData = migratedData
        end
        
        if Window.PendingFlags then
            for flag, element in next, Window.PendingFlags do
                ConfigModule:Register(flag, element)
            end
        end
        
        for name, data in next, (loadData.__elements or {}) do
            if ConfigModule.Elements[name] and ConfigManager.Parser[data.__type] then
                task.spawn(function()
                    ConfigManager.Parser[data.__type].Load(ConfigModule.Elements[name], data)
                end)
            end
        end
        
        ConfigModule.CustomData = loadData.__custom or {}
        
        return ConfigModule.CustomData
    end
    
    function ConfigModule:Delete()
        if not delfile then
            return false, "delfile function is not available"
        end
        
        if not isfile(ConfigModule.Path) then
            return false, "Config file does not exist"
        end
        
        local success, err = pcall(function()
            delfile(ConfigModule.Path)
        end)
        
        if not success then
            return false, "Failed to delete config file: " .. tostring(err)
        end
        
        ConfigManager.Configs[ConfigModule.Name or currentName] = nil
        
        if Window and Window.CurrentConfig == ConfigModule then
            Window.CurrentConfig = nil
        end
        
        return true, "Config deleted successfully"
    end
    
    function ConfigModule:Rename(newName)
        local ok, msg = ConfigManager:RenameConfig(ConfigModule.Name or currentName, newName)
        if ok then
            currentName = ConfigModule.Name or currentName
        end
        return ok, msg
    end
    
    function ConfigModule:GetData()
        return {
            elements = ConfigModule.Elements,
            custom = ConfigModule.CustomData,
            autoload = ConfigModule.AutoLoad
        }
    end
    
    
    if type(isfile) == "function" and isfile(ConfigModule.Path) then
        local success, configData = pcall(function()
            return HttpService:JSONDecode(readfile(ConfigModule.Path))
        end)
        
        if success and configData and configData.__autoload then
            ConfigModule.AutoLoad = true
            
            task.spawn(function()
                task.wait(0.5)
                local success, result = pcall(function()
                    return ConfigModule:Load()
                end)
                if success then
                    if Window and Window.Debug then print("[ ArkxiUI.ConfigManager ] AutoLoaded config: " .. (ConfigModule.Name or currentName)) end
                else
                    warn("[ ArkxiUI.ConfigManager ] Failed to AutoLoad config: " .. (ConfigModule.Name or currentName) .. " - " .. tostring(result))
                end
            end)
        end
    end
    
    
    ConfigModule:SetAsCurrent()
    ConfigManager.Configs[currentName] = ConfigModule
    return ConfigModule
end

function ConfigManager:Config(configFilename, autoload)
    return ConfigManager:CreateConfig(configFilename, autoload)
end

function ConfigManager:GetAutoLoadConfigs()
    local autoloadConfigs = {}
    
    for configName, configModule in pairs(ConfigManager.Configs) do
        if type(configModule) == "table" and configModule.AutoLoad then
            table.insert(autoloadConfigs, configName)
        end
    end
    
    return autoloadConfigs
end

function ConfigManager:RenameConfig(oldName, newName)
    local cleanOld, oldErr = sanitizeConfigName(oldName)
    if not cleanOld then
        return false, oldErr
    end
    local cleanNew, newErr = sanitizeConfigName(newName)
    if not cleanNew then
        return false, newErr
    end
    if cleanOld == cleanNew then
        return false, "New config name must be different"
    end
    if not ConfigManager.Path then
        return false, "Config manager is not initialized"
    end

    local oldPath = ConfigManager.Path .. cleanOld .. ".json"
    local newPath = ConfigManager.Path .. cleanNew .. ".json"

    local diskExists = false
    if type(isfile) == "function" then
        local okEx, exists = pcall(isfile, oldPath)
        diskExists = (okEx and exists == true)
    end

    local mod = ConfigManager.Configs[cleanOld]
    if not diskExists and mod == nil then
        return false, "Config file does not exist"
    end

    local targetDiskExists = false
    if type(isfile) == "function" then
        local okEx, exists = pcall(isfile, newPath)
        targetDiskExists = (okEx and exists == true)
    end
    if targetDiskExists or ConfigManager.Configs[cleanNew] ~= nil then
        return false, "Target config already exists"
    end

    if diskExists then
        if type(readfile) ~= "function" or type(writefile) ~= "function" then
            return false, "Filesystem functions are not available"
        end
        local readOk, raw = pcall(readfile, oldPath)
        if not readOk or type(raw) ~= "string" then
            return false, "Failed to read config file: " .. tostring(raw)
        end
        local writeOk, writeErr = pcall(writefile, newPath, raw)
        if not writeOk then
            return false, "Failed to write target config file: " .. tostring(writeErr)
        end
        if type(delfile) == "function" then
            local delOk, delErr = pcall(delfile, oldPath)
            if not delOk then
                return false, "Failed to delete old config file: " .. tostring(delErr)
            end
        end
    end

    if type(mod) == "table" then
        mod.Path = newPath
        mod.Name = cleanNew
        ConfigManager.Configs[cleanNew] = mod
    elseif diskExists then
        ConfigManager.Configs[cleanNew] = {
            Name = cleanNew,
            Path = newPath,
            AutoLoad = false,
            Elements = {},
            CustomData = {},
        }
    end
    ConfigManager.Configs[cleanOld] = nil

    return true, "Config renamed successfully"
end

function ConfigManager:DeleteConfig(configName)
    if not delfile then
        return false, "delfile function is not available"
    end
    
    local configPath = ConfigManager.Path .. configName .. ".json"
    
    if not isfile(configPath) then
        return false, "Config file does not exist"
    end
    
    local success, err = pcall(function()
        delfile(configPath)
    end)
    
    if not success then
        return false, "Failed to delete config file: " .. tostring(err)
    end
    
    ConfigManager.Configs[configName] = nil
    
    if Window.CurrentConfig and Window.CurrentConfig.Path == configPath then
        Window.CurrentConfig = nil
    end
    
    return true, "Config deleted successfully"
end

function ConfigManager:AllConfigs()
    if not listfiles then return {} end
    
    local files = {}
    if not isfolder(ConfigManager.Path) then
        makefolder(ConfigManager.Path)
        return files
    end
    
    for _, file in next, listfiles(ConfigManager.Path) do
        local name = file:match("([^\\/]+)%.json$")
        if name then
            table.insert(files, name)
        end
    end
    
    return files
end

function ConfigManager:GetConfig(configName)
    return ConfigManager.Configs[configName]
end

return ConfigManager