AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

function ENT:Initialize()
    for _, s in ipairs(NovaPrinters.Config.Supplies) do
        if s.class == self:GetClass() then
            self.NPResource, self.NPAmount = s.res, s.amount
            self:SetModel(s.model)
        end
    end
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then phys:Wake() end
end
