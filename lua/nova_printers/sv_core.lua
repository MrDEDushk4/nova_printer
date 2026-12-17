util.AddNetworkString("np_open")
util.AddNetworkString("np_action")

local cfg = NovaPrinters.Config

local function notify(ply, ok, msg)
    DarkRP.notify(ply, ok and 0 or 1, 4, msg)
end

local function pay(ply, price)
    if not ply:canAfford(price) then
        notify(ply, false, "Не хватает денег: нужно " .. DarkRP.formatMoney(price))
        return false
    end
    ply:addMoney(-price)
    return true
end

local actions = {}

function actions.withdraw(ply, ent)
    local owner = ent:Getowning_ent()
    if ply ~= owner and ent:GetProtect() >= 1 then
        notify(ply, false, "Принтер защищён замком!")
        if ent:GetProtect() >= 3 then
            local dmg = DamageInfo()
            dmg:SetDamage(25)
            dmg:SetDamageType(DMG_SHOCK)
            dmg:SetAttacker(ent)
            dmg:SetInflictor(ent)
            ply:TakeDamageInfo(dmg)
            ent:EmitSound("ambient/energy/zap1.wav")
        end
        if IsValid(owner) then notify(owner, false, "Кто-то пытается вскрыть ваш принтер!") end
        return
    end

    local money = ent:GetMoney()
    if money <= 0 then return end
    ent:SetMoney(0)
    ply:addMoney(money)
    notify(ply, true, "Вы сняли " .. DarkRP.formatMoney(money))
    ent:EmitSound("ambient/levels/labs/coinslot1.wav")
    if ply ~= owner and IsValid(owner) then notify(owner, false, "Ваш принтер обчистили!") end
end

function actions.protect(ply, ent)
    if ply ~= ent:Getowning_ent() then return end
    local nextLevel = ent:GetProtect() + 1
    local p = cfg.Protection[nextLevel]
    if not p or not pay(ply, p.price) then return end
    ent:SetProtect(nextLevel)
    if nextLevel == 3 then
        ent:SetMaxHealth(ent:GetMaxHealth() * 2)
        ent:SetHealth(ent:Health() * 2)
    end
    notify(ply, true, "Установлена защита: " .. p.name)
end

for _, up in ipairs(cfg.Upgrades) do
    actions["up_" .. up.id] = function(ply, ent)
        if ply ~= ent:Getowning_ent() then return end
        local level = ent["Get" .. up.id](ent) + 1
        if level > #up.price or not pay(ply, NovaPrinters.UpgradePrice(ent, up, level)) then return end
        ent["Set" .. up.id](ent, level)
        notify(ply, true, up.name .. ": уровень " .. level)
    end
end

net.Receive("np_action", function(_, ply)
    local ent, id = net.ReadEntity(), net.ReadString()

    -- Клиенту не доверяем: проверяем всё на сервере
    if (ply.NPNextAction or 0) > CurTime() then return end
    ply.NPNextAction = CurTime() + 0.3
    if not ply:Alive() or not IsValid(ent) or not ent.IsNovaPrinter then return end
    if ply:GetPos():DistToSqr(ent:GetPos()) > cfg.UseDistance ^ 2 then return end

    if actions[id] then actions[id](ply, ent) end
end)

-- У физического prop_physics есть ссылка на SENT-контроллер.
-- Оба объекта считаются одним принтером для всех оружейных хуков.
local function getPrinter(ent)
    if not IsValid(ent) then return nil end
    if ent.IsNovaPrinter then return ent end
    local controller = ent.NPPrinterController
    if IsValid(controller) and controller.IsNovaPrinter then return controller end
end

-- Принтер разрешено поднимать только Gravity Gun.
hook.Add("PhysgunPickup", "NovaPrinters_WeaponRestriction", function(ply, ent)
    if IsValid(getPrinter(ent)) then return false end
end)

-- Защита "Анкер": чужие не могут двигать принтер даже гравипушкой.
local function lockedFor(ply, ent)
    local printer = getPrinter(ent)
    return IsValid(printer) and printer:GetProtect() >= 2 and ply ~= printer:Getowning_ent()
end

hook.Add("GravGunPickupAllowed", "NovaPrinters_WeaponRestriction", function(ply, ent)
    local printer = getPrinter(ent)
    if not IsValid(printer) then return end
    if lockedFor(ply, ent) then return false end
    return true
end)

hook.Add("GravGunPunt", "NovaPrinters_Anchor", function(ply, ent)
    if lockedFor(ply, ent) then return false end
end)

-- Принтеры нельзя прятать в карман
hook.Add("canPocket", "NovaPrinters_NoPocket", function(_, ent)
    if IsValid(ent) and ent.IsNovaPrinter then return false, "Принтер нельзя убрать в карман" end
end)

hook.Add("PlayerDisconnected", "NovaPrinters_Cleanup", function(ply)
    for _, t in ipairs(cfg.Tiers) do
        for _, ent in ipairs(ents.FindByClass(t.class)) do
            if ent:Getowning_ent() == ply then ent:Remove() end
        end
    end
end)
