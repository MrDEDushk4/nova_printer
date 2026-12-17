AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

local resources = { Paper = true, Ink = true, Coolant = true }

function ENT:Initialize()
    local tier = NovaPrinters.Tier(self:GetClass())
    if not tier then self:Remove() return end

    local skin = 0
    for index, data in ipairs(NovaPrinters.Config.Tiers) do
        if data.class == self:GetClass() then
            skin = index - 1
            break
        end
    end

    -- Сам SENT является физическим объектом: без отдельного prop_physics.
    self:SetModel("models/nova/printer.mdl")
    self:SetSkin(skin)
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetUseType(SIMPLE_USE)

    local phys = self:GetPhysicsObject()
    if not IsValid(phys) then
        ErrorNoHalt("[NOVA Printers] У models/nova/printer.mdl нет VPhysics-коллизии!\\n")
        self:Remove()
        return
    end

    phys:SetMass(40)
    phys:Wake()

    self:SetMaxHealth(tier.health)
    self:SetHealth(tier.health)
    self:SetPaper(20)
    self:SetInk(20)
    self:SetCoolant(20)
    self:SetHeat(20)
    self:SetBootTime(CurTime())
    self:EmitSound("ambient/machines/thumper_startup1.wav", 65)
    self.NextPrint = CurTime() + self.BootDuration + NovaPrinters.Config.Interval
end

function ENT:Use(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    net.Start("np_open")
    net.WriteEntity(self)
    net.Send(ply)
end

function ENT:PrintCycle()
    local cfg = NovaPrinters.Config
    local tier = NovaPrinters.Tier(self:GetClass())
    local capacity = NovaPrinters.Capacity(self)

    if self:GetPaper() < cfg.PaperUse or self:GetInk() < cfg.InkUse or self:GetMoney() >= capacity then
        self:SetHeat(math.max(20, self:GetHeat() - 10))
        return
    end

    self:SetPaper(self:GetPaper() - cfg.PaperUse)
    self:SetInk(self:GetInk() - cfg.InkUse)
    local income = math.floor(tier.income * (1 + 0.35 * self:GetSpeed()))
    self:SetMoney(math.min(capacity, self:GetMoney() + income))

    local use = cfg.CoolantUse * (1 - 0.2 * self:GetCool())
    if self:GetCoolant() >= use then
        self:SetCoolant(self:GetCoolant() - use)
        self:SetHeat(math.max(20, self:GetHeat() - 15))
    else
        self:SetCoolant(0)
        self:SetHeat(math.min(100, self:GetHeat() + cfg.HeatUp))
    end
    if self:GetHeat() >= 100 then self:Explode() end
end

function ENT:Think()
    if CurTime() >= (self.NextPrint or 0) then
        self.NextPrint = CurTime() + NovaPrinters.Config.Interval
        self:PrintCycle()
    end
    self:NextThink(CurTime() + 0.5)
    return true
end

function ENT:PhysicsCollide(data)
    local item = data.HitEntity
    if not IsValid(item) or not item.NPResource or item.NPUsed then return end
    local res = item.NPResource
    if not resources[res] or self["Get" .. res](self) >= 95 then return end

    item.NPUsed = true
    timer.Simple(0, function()
        if not IsValid(self) or not IsValid(item) then return end
        self["Set" .. res](self, math.min(100, self["Get" .. res](self) + item.NPAmount))
        self:EmitSound("items/ammo_pickup.wav")
        item:Remove()
    end)
end

function ENT:Explode()
    if self.Exploded then return end
    self.Exploded = true
    local fx = EffectData()
    fx:SetOrigin(self:GetPos())
    util.Effect("Explosion", fx)
    local owner = self:Getowning_ent()
    if IsValid(owner) then DarkRP.notify(owner, 1, 5, "Ваш принтер уничтожен!") end
    self:Remove()
end

function ENT:OnTakeDamage(dmg)
    if self.Exploded then return end
    self:SetHealth(self:Health() - dmg:GetDamage())
    if self:Health() > 0 then return end

    local att = dmg:GetAttacker()
    if IsValid(att) and att:IsPlayer() and att:isCP() then
        att:addMoney(NovaPrinters.Config.PoliceReward)
        DarkRP.notify(att, 0, 4, "Награда за принтер: " .. DarkRP.formatMoney(NovaPrinters.Config.PoliceReward))
    end
    self:Explode()
end
