AddCSLuaFile()
 
SWEP.Author = "Woowz11"
SWEP.Base = "weapon_base"
SWEP.PrintName = "Reprocessing Tool"
SWEP.Category = "Other"
SWEP.NoSitAllowed = true
SWEP.Spawnable = true
SWEP.AdminSpawnable = true

SWEP.ViewModelFlip = false
SWEP.ViewModelFOV = 60
SWEP.ViewModel = "models/weapons/c_pistol.mdl"
SWEP.WorldModel = "models/weapons/w_pistol.mdl"
SWEP.UseHands = true
SWEP.HoldType = "Pistol"

SWEP.Slot = 5
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize	= -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo	= "none"

SWEP.SelectedObject = nil
SWEP.ReprocessingTime = 0
SWEP.ReprocessingTimeMax = 0

SWEP.MaxDistanceToRecycle = 180

local AllRecipesFile = file.Read("recipes.json","WORKSHOP")
if AllRecipesFile == nil then
	AllRecipesFile = file.Read("recipes.json","THIRDPARTY")
end
if AllRecipesFile == nil then
	AllRecipesFile = file.Read("recipes.json","GAME")
end
AllRecipesFile = util.JSONToTable(AllRecipesFile)

		local AllRecipes = {}
		for i,v in pairs(AllRecipesFile) do
				for i2,v2 in pairs(v) do
					v2["Addon"] = i
					AllRecipes[#AllRecipes+1] = v2
				end
		end

local AllRecipesData = {}
for i,v in pairs(AllRecipes ) do
	local d = v["Data"]
	if type(v["Data"])~="string" then
		d = v["Data"][1]
	end
	AllRecipesData[string.lower(d)] = v
end

function SWEP:Initialize()
	self:SetWeaponHoldType(self.HoldType)
end 

local pcf = "particles/blood_impact.pcf"
local particle = "blood_advisor_puncture"

game.AddParticles(pcf)
PrecacheParticleSystem(particle)

if SERVER then
	local function RecylingObject(ent, recipe, ply)
		local pos = ent:GetPos()
		local this = recipe["Drop"]
		if recipe["Drop"] == nil then
			error("У объекта ["..recipe["Data"].."] отсутствует Drop!")
			return 
		end
		if recipe["Drop"] == true then
			this = recipe["Recipe"]
		end
		for i,v in pairs(this) do
			local class = "wresource_"..v
			local resource = ents.Create(class)
			resource:SetPos(pos + Vector(math.random(-300,300)/10,math.random(-300,300)/10,math.random(5,25)))
			resource:Spawn()
		end
		ent:Remove()
	end
	function SWEP:PrimaryAttack()
		if GetConVar("wresources_enabled"):GetBool() == false or GetConVar("wresources_enabled_recyling"):GetBool() == false then return end
		 
		local ply = self:GetOwner()
		local ent = ply:GetEyeTrace().Entity
		if self.SelectedObject == ent then
			local Found = false 
			local WhatFound = nil
			if ent:GetClass() ~= "prop_physics" then
				if AllRecipesData[ent:GetClass()] ~= nil then Found=true WhatFound=ent:GetClass() end 
			else
				if AllRecipesData[ent:GetModel()] ~= nil then Found=true WhatFound=ent:GetModel() end
			end
			if Found and AllRecipesData[WhatFound]["Drop"] ~= false and (ply:GetEyeTrace().StartPos:Distance(ply:GetEyeTrace().HitPos)<self.MaxDistanceToRecycle) then
				if AllRecipesData[WhatFound]["RepTime"]~=nil then
					self.ReprocessingTimeMax = AllRecipesData[WhatFound]["RepTime"]*10 
				else
					self.ReprocessingTimeMax = 100
				end
				local pos = ply:GetEyeTrace().HitPos
				ParticleEffect(particle,pos,Angle(math.random(0,360),math.random(0,360),math.random(0,360)),ent)
				ply:PrintMessage(HUD_PRINTTALK,"Reprocessing \""..AllRecipesData[WhatFound]["Text"]["Eng"]["Name"].." ("..ent:EntIndex()..")\" ["..(math.floor((100*(self.ReprocessingTime/self.ReprocessingTimeMax))*10)/10).."]")
				self.ReprocessingTime = self.ReprocessingTime + GetConVar("wresources_reprocessing_speed"):GetFloat()
				if self.ReprocessingTime >= self.ReprocessingTimeMax then
					RecylingObject(ent, AllRecipesData[WhatFound], ply)
					if GetConVar("wresources_console"):GetBool() == true then print(ply:GetName()..": Reprocessing \""..AllRecipesData[WhatFound]["Text"]["Eng"]["Name"].." ("..ent:EntIndex()..")\"") end
					sound.Play("physics/wood/wood_furniture_break2.wav",self:GetPos())
				end
			end
		else
			self.ReprocessingTime = 0
		end
		self.SelectedObject = ent
	end

	function SWEP:SecondaryAttack()
		if GetConVar("wresources_enabled"):GetBool() == false or GetConVar("wresources_enabled_recyling"):GetBool() == false then return end
		
		local ply = self:GetOwner()
		print(ply:GetEyeTrace().Entity)
	end
end