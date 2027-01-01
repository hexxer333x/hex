
--	Functions.Notify({Title = "Used For Notifications."})
-- 	Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage
-- 	Risky = Floor ~= "Mines" (Means it only works on mines)

local LoadStart = tick()

if shared.Hastelepasta then
    return 
end

shared.Hastelepasta = true

-- Первый этап: загружаем Environment
local BaseUrl = "https://raw.githubusercontent.com/hexxer333x/hex/main/"

do
	local EnvironmentSuccess, EnvironmentModule = pcall(function()
		return loadstring(game:HttpGet(BaseUrl .. "Environment.luau"))()
	end)

	if not EnvironmentSuccess then
		shared.Hastelepasta = false
		return
	end

	getgenv().Abysall = {
		Environment = EnvironmentModule,
		Legit = true
	}
end

local Abysall = getgenv().Abysall

-- Устанавливаем дефолтные значения
Abysall.TotalExecutions = 1
Abysall.UILibrary = "Obsidian"

-- Второй этап: загружаем остальные компоненты
do
	local ESPSuccess, ESPModule = pcall(function()
		return loadstring(game:HttpGet(BaseUrl .. "ESP.luau"))()
	end)

	local NoticeSuccess, NoticeModule = pcall(function()
		return loadstring(game:HttpGet(BaseUrl .. "16Notice.luau"))()
	end)

	if ESPSuccess then
		Abysall.ESPLibrary = ESPModule
	end

	if NoticeSuccess then
		Abysall["16Notice"] = NoticeModule
	end
end

local function CloneReference(Object)
    if Abysall and Abysall.Environment.cloneref then
        return Abysall.Environment.cloneref(Object)
    end
    return Object
end

local Services = setmetatable({}, {
    __index = function(Self, Name)
        return CloneReference(game:GetService(Name))
    end
})

if Abysall.Environment.writefile and Abysall.Environment.readfile then
    -- Создаём папку, если её нет
    if Abysall.Environment.makefolder then
        pcall(Abysall.Environment.makefolder, "Hexware")
    end
    
    if not (Abysall.Environment.isfile and Abysall.Environment.isfile("Hexware/UserData.json")) then
        local Data = {
            TotalExecutions = 0,
            UILibrary = "Obsidian"
        }

        pcall(function()
            Abysall.Environment.writefile(
                "Hexware/UserData.json",
                Services.HttpService:JSONEncode(Data)
            )
        end)
    end

    local ReadSuccess, UserData = pcall(Abysall.Environment.readfile, "Hexware/UserData.json")
    if ReadSuccess and UserData then
        local DecodeSuccess, Decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, UserData)
        
        if DecodeSuccess and Decoded then
            if not Decoded.TotalExecutions then
                Decoded.TotalExecutions = 0
            end

            Decoded.TotalExecutions = Decoded.TotalExecutions + 1

            if not Decoded.UILibrary then
                Decoded.UILibrary = "Obsidian"
            end

            Abysall.TotalExecutions = Decoded.TotalExecutions
            Abysall.UILibrary = Decoded.UILibrary

            pcall(function()
                Abysall.Environment.writefile(
                    "Hexware/UserData.json",
                    Services.HttpService:JSONEncode(Decoded)
                )
            end)
        end
    end
end

do
	local InterfaceSuccess, InterfaceModule = pcall(function()
		return loadstring(game:HttpGet(BaseUrl .. "Interface.luau"))()
	end)

	if InterfaceSuccess then
		Abysall.Interface = InterfaceModule
	else
		shared.Hastelepasta = false
		return
	end

	-- Analytics component disabled (telemetry/anticheat)
	Abysall.Analytics = nil
end


Abysall.SavePath = "Doors/Game"

local Library = Abysall.Interface.Library
local SaveManager = Abysall.Interface.SaveManager
local ThemeManager = Abysall.Interface.ThemeManager

local Toggles = Library.Toggles
local Options = Library.Options

