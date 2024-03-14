AddCSLuaFile()
ENT.Type = "anim"
ENT.Author = "Woowz11"
ENT.Information = ""
ENT.NoSitAllowed = true
ENT.Spawnable = false
ENT.AdminSpawnable = true

if SERVER then
	function ENT:SpawnFunction(ply, tr)
		local SpawnPos = tr.HitPos + tr.HitNormal * (self.SpawnHeight or 20) * (self.ModelScale or 1)
		local ent = ents.Create(self.ClassName)
		ent:SetAngles(self.SpawnAngle or Angle(0, 0, 0))
		ent:SetPos(SpawnPos)
		ent:Spawn()
		ent:Activate()
		if self.SavePlayer == true then
			ent.SavedPlayer = ply
		end

		return ent
	end

	function ENT:Initialize()
		if self.Models then
			self:SetModal(table.Random(self.Models))
		else
			self:SetModel(self.Model)
		end

		self:SetMaterial(self.Material)

		if self.ModelScale then
			self:SetModelScale(self.ModelScale, 0)
		end

		if self.Color then
			self:SetColor(self.Color)
		end

		if self.Skin then
			self:SetSkin(self.Skin)
		end

		if self.RandomSkins then
			self:SetSkin(table.Random(self.RandomSkins))
		end

		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:DrawShadow(true)
		self:SetUseType(SIMPLE_USE)

		self.NextLoad = 0
		self.Loaded = false
		self.NextCombine = 0

		if self.Mass == nil then
			self.Mass = 1
		end
		
		timer.Simple(.01, function()
			if IsValid(self) then
				self:GetPhysicsObject():SetMass(math.max(self.Mass, self.MinimumMass or 5))
				self:GetPhysicsObject():Wake()
			end
		end)
	end

elseif CLIENT then
	function ENT:Draw()
		self:DrawModel()
	end
end
