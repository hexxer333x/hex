-- hi

Groupboxes.Exploits_BypassRight = Tabs.Exploits:AddRightGroupbox("Bypass")
Groupboxes.Exploits_BypassRight:AddToggle("DisableAnticheat", {
	Text = "Anticheat Bypass", Default = false,
	Tooltip = "Completely disables the anticheat, after interacting with a ladder."
})
Groupboxes.Exploits_BypassRight:AddToggle("VelocityManipulationToggle", {
	Text = "Velocity Manipulation", Default = false,
	Tooltip = "Moves your character forward slowly, mitigating the game's anti-noclip."
})
Toggles.DisableAnticheat:OnChanged(function(Value)
	if Globals.AnticheatDisabled == true and not Value then
		RemotesFolder.ClimbLadder:FireServer()
		Globals.AnticheatDisabled = false
	end
end)
Toggles.VelocityManipulationToggle:AddKeyPicker("VelocityManipulationKeybind", {
	Text = "Velocity Manipulation", Default = "V",
	Mode = Library.IsMobile and "Toggle" or "Hold", SyncToggleState = true
})
Groupboxes.Exploits_BypassRight:AddDropdown("VelocityManipulationMode", {
	Values = {"Velocity", "Pivot"}, Text = "Manipulation Method",
	Default = 1,
})

Groupboxes.Exploits_BypassRight:AddDivider()
Groupboxes.Exploits_BypassRight:AddToggle("InfiniteItemsToggle", {
	Text = "Infinite Items", Default = false,
	Tooltip = "Allows certain items to be used without draining their uses.",
	Disabled = not Functions.CheckCompatability({"fireproximityprompt"}),
	DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Exploits_BypassRight:AddDropdown("InfiniteItemsList", {
	Text = "Item List",
	Values = { "Lockpicks", "Skeleton Key", "Shears", "Multitool" },
	Multi = true, AllowNull = true,
	Disabled = not Functions.CheckCompatability({"fireproximityprompt"}),
	DisabledTooltip = Globals.IncompatibleMessage
})

Groupboxes.Exploits_BypassRight:AddToggle("InfCrucifix", {
	Text = "Infinite Crucifix",
	Default = false,
	Tooltip = "Risky! You can die or lose the Crucifix. Recommended to have low ping and stable fps.",
	Risky = Floor ~= "Ballz",
})


local InfCrucifixDropTable = {
	RushMoving   = 54,
	AmbushMoving = 67,
	A60          = 70,
	GlitchRush   = 120,
	GlitchAmbush = 155,
	A120         = 75,

}



Toggles.InfCrucifix:OnChanged(function(Value)
	print("i allive")
	local InfCrucifixRaycastParams = RaycastParams.new()
	InfCrucifixRaycastParams.FilterType = Enum.RaycastFilterType.Blacklist

	local InfCrucifixConnection
	InfCrucifixConnection = RunService.RenderStepped:Connect(function()
		if not Toggles.InfCrucifix.Value then
			if InfCrucifixConnection then
				InfCrucifixConnection:Disconnect()
			end
			return
		end

		local InfCrucifixCharacter = LocalPlayer.Character
		if not InfCrucifixCharacter then
			return
		end

		local InfCrucifixCollision = InfCrucifixCharacter:FindFirstChild("CollisionPart")
		if not InfCrucifixCollision then
			return
		end

		InfCrucifixRaycastParams.FilterDescendantsInstances = {InfCrucifixCharacter}

		for _, InfCrucifixEntity in ipairs(workspace:GetChildren()) do
			local InfCrucifixMaxDistance = InfCrucifixDropTable[InfCrucifixEntity.Name]
			if not InfCrucifixMaxDistance or not InfCrucifixEntity.PrimaryPart then
				continue
			end

			InfCrucifixEntity.PrimaryPart.CanCollide = true
			InfCrucifixEntity.PrimaryPart.CanQuery = true

			local InfCrucifixOrigin = InfCrucifixCollision.Position
			local InfCrucifixDirection = InfCrucifixEntity.PrimaryPart.Position - InfCrucifixOrigin
			local InfCrucifixRayResult = workspace:Raycast(InfCrucifixOrigin, InfCrucifixDirection, InfCrucifixRaycastParams)

			if not InfCrucifixRayResult or not InfCrucifixRayResult.Instance:IsDescendantOf(InfCrucifixEntity) then
				continue
			end

			local InfCrucifixDistance = (InfCrucifixCollision.Position - InfCrucifixEntity.PrimaryPart.Position).Magnitude
			if InfCrucifixDistance >= InfCrucifixMaxDistance then
				continue
			end

			local InfCrucifixTool = InfCrucifixCharacter:FindFirstChildOfClass("Tool")
			if not InfCrucifixTool or InfCrucifixTool.Name ~= "Crucifix" then
				continue
			end

			task.spawn(function()
				Services.ReplicatedStorage.RemotesFolder.DropItem:FireServer(InfCrucifixTool)
				task.wait(0.54)
				print("hi")
				local InfCrucifixDrops = workspace:FindFirstChild("Drops")
				if not InfCrucifixDrops then
					return
				end

				local InfCrucifixDropped = InfCrucifixDrops:FindFirstChild("Crucifix")
				if not InfCrucifixDropped then
					return
				end

				local InfCrucifixPrompt = InfCrucifixDropped:FindFirstChildOfClass("ProximityPrompt")
				if InfCrucifixPrompt then
					fireproximityprompt(InfCrucifixPrompt)
				end
			end)
			print ("hi")
			task.wait(0.6)
		end
	end)
end)


Groupboxes.Exploits_BypassRight:AddDivider()
Groupboxes.Exploits_BypassRight:AddToggle("UndergroundGodmode", {
	Text = "Underground Godmode", Default = false,
	Tooltip = "Puts your character underground on the server, protecting you from Rush, Ambush, Eyes, and other entities. Enables Noclip automatically."
})
Groupboxes.Exploits_BypassRight:AddToggle("AutoUndergroundGodmode", {
	Text = "Auto Underground Godmode", Default = false,
	Tooltip = "Automatically enables Underground Godmode when Rush/Ambush/A60/A120 spawns, and disables it when they despawn."
})
Groupboxes.Exploits_BypassRight:AddToggle("CrouchSpoof", {
	Text = "Crouch Spoof", Default = false, Tooltip = "Makes the game think you are always crouching."
})

-- Underground Godmode
Globals.AutoUndergroundActive = false
Globals.UndergroundNoclipWasEnabled = false

local UNDERGROUND_HIP = -2 -- чем меньше, тем ниже

Toggles.UndergroundGodmode:OnChanged(function(Value)
	if Value then
		-- запоминаем исходную высоту только один раз
		if not Globals.OriginalHipHeight then
			Globals.OriginalHipHeight = Humanoid.HipHeight
		end

		-- сначала Noclip, чтобы пол не выталкивал
		Globals.UndergroundNoclipWasEnabled = Toggles.NoclipToggle.Value
		if not Toggles.NoclipToggle.Value then
			Toggles.NoclipToggle:SetValue(true)
		end

		local offset = Globals.OriginalHipHeight - UNDERGROUND_HIP
		Humanoid.HipHeight = UNDERGROUND_HIP
		RootPart.CFrame = RootPart.CFrame * CFrame.new(0, -offset, 0)
		RootPart.AssemblyLinearVelocity = Vector3.zero
		RemotesFolder.Crouch:FireServer(true, true)
	else
		-- если ещё не опускались, ничего не делаем
		if not Globals.OriginalHipHeight then return end

		local offset = Globals.OriginalHipHeight - UNDERGROUND_HIP
		RootPart.CFrame = RootPart.CFrame * CFrame.new(0, offset, 0)
		Humanoid.HipHeight = Globals.OriginalHipHeight
		RootPart.AssemblyLinearVelocity = Vector3.zero
		Globals.OriginalHipHeight = nil

		-- выключаем Noclip, только если включали его сами
		if not Globals.UndergroundNoclipWasEnabled and Toggles.NoclipToggle.Value then
			Toggles.NoclipToggle:SetValue(false)
		end
	end
end)

Toggles.UndergroundGodmode:AddKeyPicker("UndergroundGodmode", {
	Text = "Underground Godmode", Default = "G", Mode = "Toggle", SyncToggleState = true
})

-- Auto Underground Godmode logic
local AutoGodmodeEntities = {
	"RushMoving",
	"AmbushMoving", 
	"BlitzMoving",
	"BashMoving",
	"BackdoorRush",
	"A60",
	"A90",
	"A120",
	"Scramble",
	"GlitchRush",
	"GlitchAmbush"
}

local function IsAutoGodmodeEntity(EntityName)
	for _, Name in ipairs(AutoGodmodeEntities) do
		if EntityName == Name then
			return true
		end
	end
	return false
end

local function CheckActiveEntities()
	local Count = 0
	for _, Child in pairs(Services.Workspace:GetChildren()) do
		if IsAutoGodmodeEntity(Child.Name) then
			Count = Count + 1
		end
	end
	return Count
end

local function ActivateAutoUndergroundGodmode(EntityName)
	if Floor == "Fools" or Floor == "OldHotel" then return end
	if not Toggles.AutoUndergroundGodmode or not Toggles.AutoUndergroundGodmode.Value then return end
	
	-- Включаем годмод только если он ещё не активен
	if not Globals.AutoUndergroundActive then
		Globals.AutoUndergroundActive = true
		
		if not Toggles.UndergroundGodmode.Value then
			Toggles.UndergroundGodmode:SetValue(true)
		end
		
		Functions.Notify({Title = "Auto Underground", Body = "Entity spawned | Godmode enabled", Type = "Warning"})
	end
end

local function DeactivateAutoUndergroundGodmode()
	if not Globals.AutoUndergroundActive then return end
	
	-- Проверяем реально ли все энтити пропали
	local ActiveCount = CheckActiveEntities()
	
	if ActiveCount == 0 then
		-- Ждём 3 секунды для уверенности
		task.wait(3)
		
		-- Проверяем ещё раз
		ActiveCount = CheckActiveEntities()
		
		if ActiveCount == 0 and Globals.AutoUndergroundActive then
			Globals.AutoUndergroundActive = false
			
			if Toggles.UndergroundGodmode.Value then
				Toggles.UndergroundGodmode:SetValue(false)
			end
			
			Functions.Notify({Title = "Auto Underground", Body = "Entity despawned | Godmode disabled", Type = "Success"})
		end
	end
end

-- Monitor entities for auto godmode
Connections.AutoUndergroundGodmode = Services.Workspace.ChildAdded:Connect(function(Child)
	if Toggles.AutoUndergroundGodmode and Toggles.AutoUndergroundGodmode.Value then
		if IsAutoGodmodeEntity(Child.Name) then
			task.wait(0.1)
			ActivateAutoUndergroundGodmode(Child.Name)
		end
	end
end)

-- Continuous check for entity despawn
task.spawn(function()
	while task.wait(1) do
		if Globals.AutoUndergroundActive and Toggles.AutoUndergroundGodmode and Toggles.AutoUndergroundGodmode.Value then
			local ActiveCount = CheckActiveEntities()
			if ActiveCount == 0 then
				task.spawn(DeactivateAutoUndergroundGodmode)
			end
		end
	end
end)

Toggles.AutoUndergroundGodmode:OnChanged(function(Value)
	if not Value then
		-- При выключении Auto сбрасываем всё
		if Globals.AutoUndergroundActive then
			Globals.AutoUndergroundActive = false
			if Toggles.UndergroundGodmode.Value then
				Toggles.UndergroundGodmode:SetValue(false)
			end
		end
	end
end)

Toggles.CrouchSpoof:OnChanged(function(Value)
	if RemotesFolder:FindFirstChild("Crouch") then
		RemotesFolder.Crouch:FireServer(Value and true or Functions.IsCrouching(), true)
	end
end)

Groupboxes.Exploits_Remove = Tabs.Exploits:AddRightGroupbox("Remove")
Groupboxes.Exploits_Remove:AddToggle("RemoveScreech", { Text = "Remove Screech",  Default = false, Tooltip = "Prevents 'Screech' from spawning." })
Groupboxes.Exploits_Remove:AddToggle("RemoveHalt",    { Text = "Remove Halt",     Default = false, Tooltip = "Prevents 'Halt' from spawning." })
Groupboxes.Exploits_Remove:AddToggle("RemoveA90",     { Text = "Remove A-90",     Default = false, Tooltip = "Prevents 'A-90' from spawning." })
Groupboxes.Exploits_Remove:AddToggle("RemoveDread",   { Text = "Remove Dread",    Default = false, Tooltip = "Prevents 'Dread' from spawning." })
Groupboxes.Exploits_Remove:AddToggle("RemoveSurge", { Text = "Remove Surge", Default = false, Tooltip = "Prevents 'Surge' from spawning."})
Groupboxes.Exploits_Remove:AddDivider()
Groupboxes.Exploits_Remove:AddToggle("NoScreechDamage", { Text = "No Screech Damage", Default = false, Tooltip = "Prevents 'Screech' from hurting you." })
Groupboxes.Exploits_Remove:AddToggle("NoHaltDamage",    { Text = "No Halt Damage",    Default = false, Tooltip = "Prevents 'Halt' from hurting you." })
Groupboxes.Exploits_Remove:AddToggle("NoA90Damage",     { Text = "No A-90 Damage",    Default = false, Tooltip = "Prevents 'A-90' from hurting you." })
Groupboxes.Exploits_Remove:AddToggle("NoSurgeDamage",   { Text = "No Surge Damage",   Default = false, Tooltip = "Prevents 'Surge' from hurting you." })

Toggles.NoScreechDamage:OnChanged(function(Value)
	if Value then
		FakeEvents.Screech.Parent = RemotesFolder
		FakeEvents.Screech_Real.Parent = nil
	else
		FakeEvents.Screech_Real.Parent = RemotesFolder
		FakeEvents.Screech.Parent = nil
	end
end)
Toggles.NoHaltDamage:OnChanged(function(Value)
	if Value then
		FakeEvents.Shade.Parent = RemotesFolder
		FakeEvents.Shade_Real.Parent = nil
	else
		FakeEvents.Shade_Real.Parent = RemotesFolder
		FakeEvents.Shade.Parent = nil
	end
end)
Toggles.NoA90Damage:OnChanged(function(Value)
	if RemotesFolder:FindFirstChild("A90") then
		if Value then
			FakeEvents.A90.Parent = RemotesFolder
			FakeEvents.A90_Real.Parent = nil
		else
			FakeEvents.A90_Real.Parent = RemotesFolder
			FakeEvents.A90.Parent = nil
		end
	end
end)
Toggles.NoSurgeDamage:OnChanged(function(Value)
	if RemotesFolder:FindFirstChild("SurgeRemote") then
		if Value then
			FakeEvents.Surge.Parent = RemotesFolder
			FakeEvents.Surge_Real.Parent = nil
		else
			FakeEvents.Surge_Real.Parent = RemotesFolder
			FakeEvents.Surge.Parent = nil
		end
	end
end)

local Modules = {}

Toggles.RemoveScreech:OnChanged(function(Value)
	if Value then
		task.spawn(function()
			while Toggles.RemoveScreech.Value do
				local Camera = workspace:FindFirstChild("Camera")

				if Camera then
					local Screech = Camera:FindFirstChild("Screech")

					if Screech then
						Screech:Destroy()
					end
				end

				task.wait()
			end
		end)
	end
end)
Toggles.RemoveHalt:OnChanged(function(Value)
	Modules.Shade.Name = Value and "Shade_Disabled" or "Shade"
end)
Toggles.RemoveA90:OnChanged(function(Value)
	if Modules.A90 then
		Modules.A90.Name = Value and "A90_Disabled" or "A90"
	end
end)
Toggles.RemoveDread:OnChanged(function(Value)
	if Modules.Dread then
		Modules.Dread.Name = Value and "Dread_Disabled" or "Dread"
	end
end)
Toggles.RemoveSurge:OnChanged(function(Value)
	if Globals.SurgeFrame then
		Globals.SurgeFrame.Name = (Value and "SurgeVignette_Disabled" or "SurgeVignette")
	end
end)

Groupboxes.Exploits_Audio = Tabs.Exploits:AddLeftGroupbox("Audio")
Globals.JamMuffle = Services.SoundService:WaitForChild("Main"):FindFirstChild("Jamming") or Instance.new("EqualizerSoundEffect")

Groupboxes.Exploits_Audio:AddToggle("RemoveFootstepSounds",    { Text = "Remove Footstep Sounds",    Default = false, Tooltip = "Removes the sounds when walking." })
Groupboxes.Exploits_Audio:AddToggle("RemoveJamminMusic",       { Text = "Remove Jammin Music",       Default = false, Tooltip = "Removes the music and muffle effect from the 'Jammin' modifier." })
Groupboxes.Exploits_Audio:AddToggle("RemoveInteractingSounds", { Text = "Remove Interacting Sounds", Default = false, Tooltip = "Removes the sounds when interacting with proximity prompts." })

Toggles.RemoveJamminMusic:OnChanged(function(Value)
	local Jam = Globals.MainUI.Initiator.Main_Game.Health:FindFirstChild("Jam")
	if Jam then
		Jam.Volume = Value and 0 or 0.45
		Globals.JamMuffle.Enabled = LiveModifiers:FindFirstChild("Jammin") and not Value or false
	end
end)
Toggles.RemoveInteractingSounds:OnChanged(function(Value)
	local PS = Globals.MainUI.Initiator.Main_Game.PromptService
	PS.Triggered.Volume   = Value and 0 or 0.04
	PS.Holding.Volume     = Value and 0 or 0.1
	PS.Notification.Volume = Value and 0 or 0.03
	Globals.MainUI.Initiator.Main_Game.Reminder.Caption.Volume = Value and 0 or 0.1
end)

