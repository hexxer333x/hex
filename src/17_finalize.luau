-- ========== СИСТЕМА ОГРАНИЧЕНИЯ ФУНКЦИЙ ПО ЭТАЖАМ ==========
-- Ключ = имя тоггла, значение = список этажей, где он работает
local FloorRules = {
	-- Hotel
	SkipSeekHotel          = { "Hotel" },
	AutoBreakerRoom        = { "Hotel" },
	AutoLibrary            = { "Hotel" },
	AutoHotel              = { "Hotel" },
	AutoLibraryGuessCode   = { "Hotel", "OldHotel", "Fools" },
	AutoUnlockPadlockToggle= { "Hotel", "OldHotel", "Fools" },

	-- Mines
	SkipSeekMines          = { "Mines" },
	AutoSteerMinecart      = { "Mines" },
	AutoSolveAnchors       = { "Mines" },

	-- Rooms
	RoomsAutoWalk          = { "Rooms" },
	RoomsAutoWalkIgnoreA60 = { "Rooms" },
	RoomsAutoWalkShowPathToggle = { "Rooms" },
	RoomsAutoWalkSpoofFootsteps = { "Rooms" },

	-- Garden
	ShowEyestalkPathToggle = { "Garden" },

	-- Fools / OldHotel
	RemoveBasementGate     = { "Fools", "OldHotel" },
	RemovePaintingsDoor    = { "Fools", "OldHotel" },
	RemoveSkeletonDoor     = { "Fools" },

	-- Archives
	BypassWater = { "Archives" },
	BypassAlma = { "Archives" },
	BypassDrones = { "Archives" },
	AntiScribbles = { "Archives" },
	AntiRansom = { "Archives" },
	AntiClosetTrash = { "Archives" },
	ForgetMeNotSolver = { "Archives" },
	TimeShower = { "Archives" },
	BypassDronesStampede = { "Archives" },
	HonchoCorrectBoxESP = { "Archives" },
	
	-- Stairwell
	KillAllWithCart = { "Stairwell" },
	FlingCreak = { "Stairwell" },
	CreakAggressionMeter = { "Stairwell" },
	DisableStairwellCrusherCollision = { "Stairwell" },
	DeleteStairwellCrusherExceptBasicWall = { "Stairwell" },
	MeldRemover = { "Stairwell" },
	StairwellLandingSpam = { "Stairwell" },
	BypassNoise = { "Stairwell" },
}

local function IsAllowedOnFloor(Name)
	local Rule = FloorRules[Name]
	return not Rule or table.find(Rule, Floor) ~= nil
end

for Name, FloorList in pairs(FloorRules) do
	local Toggle = Toggles[Name]
	if Toggle then
		if not IsAllowedOnFloor(Name) then
			-- Disable toggle and lock it
			pcall(function() Toggle:SetValue(false) end)
			pcall(function() Toggle:SetDisabled(true) end)
			pcall(function()
				Toggle:SetTooltip("Only works on: " .. table.concat(FloorList, ", "))
			end)
		end
		-- Safety check: if user somehow enables it, show notification
		Toggle:OnChanged(function(Value)
			if Value and not IsAllowedOnFloor(Name) then
				Toggle:SetValue(false)
				Functions.Notify({
					Title = "Feature unavailable",
					Body = "Required floor: " .. table.concat(FloorList, ", "),
					Type = "Warning",
				})
			end
		end)
	end
end
print("[Hexware] Floor restriction system activated for floor: " .. Floor)
-- ========== /СИСТЕМА ОГРАНИЧЕНИЯ ФУНКЦИЙ ПО ЭТАЖАМ ==========

while not Globals.MainUI do task.wait() end

-- ApplySettingsTab это loadstring, нужно сначала выполнить его
local ApplySettingsTabFunc = Abysall.Interface.ApplySettingsTab()
if ApplySettingsTabFunc then
	ApplySettingsTabFunc(Window)
else
	warn("[Hexware] ApplySettingsTab failed to load")
end

Functions.Notify({ Title = "Successfully loaded in " .. math.floor((tick() - LoadStart) * 1000) / 1000 .. " seconds." , Body = "Press '" .. tostring((Options.MenuKeybind and Options.MenuKeybind.Value) or "RightShift") .. "' to toggle the UI."})
