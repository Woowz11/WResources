AddCSLuaFile()
ENT.Base = "wresource_physicobject"

if SERVER then
	function ENT:Use(activator)
		if IsValid(activator) and activator~=nil then
			
			if self:IsPlayerHolding() then return end
			
			activator:PickupObject(self)
			
		end
	end
end
