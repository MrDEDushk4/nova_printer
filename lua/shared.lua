ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "NOVA Printer"
ENT.Author = "NOVA"
ENT.Spawnable = false
ENT.IsNovaPrinter = true
ENT.BootDuration = 3.5 -- длина анимации "init"

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 1, "owning_ent")
    self:NetworkVar("Int", 0, "Money")
    self:NetworkVar("Int", 1, "Speed")
    self:NetworkVar("Int", 2, "Cap")
    self:NetworkVar("Int", 3, "Cool")
    self:NetworkVar("Int", 4, "Protect")
    self:NetworkVar("Float", 0, "Paper")
    self:NetworkVar("Float", 1, "Ink")
    self:NetworkVar("Float", 2, "Coolant")
    self:NetworkVar("Float", 3, "Heat")
    self:NetworkVar("Float", 4, "BootTime")
end
