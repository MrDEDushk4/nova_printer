NovaPrinters.Config = {
    -- Переменные профессий из вашего jobs.lua
    AllowedJobs = { "TEAM_MAFIA", "TEAM_GLMAFIA", "TEAM_Tagilla", "TEAM_BANKIR" },

    Interval    = 10,   -- секунд между циклами печати
    UseDistance = 130,  -- дальность работы с меню

    -- Расход за один цикл (запас каждого ресурса 0..100)
    PaperUse   = 2,
    InkUse     = 1.5,
    CoolantUse = 2,
    HeatUp     = 8,     -- нагрев за цикл без охлаждения (взрыв при 100)

    PoliceReward = 1500, -- награда полиции за уничтожение

    Tiers = {
        { class = "np_printer_basic", name = "Принтер NOVA-1", cmd = "buynova1", price = 5000,  max = 2,
          income = 150, capacity = 5000,  health = 150, color = { 225, 35, 45 } },
        { class = "np_printer_pro",   name = "Принтер NOVA-X", cmd = "buynovax", price = 15000, max = 2,
          income = 400, capacity = 15000, health = 200, color = { 170, 28, 60 } },
        { class = "np_printer_elite", name = "Принтер NOVA-Ω", cmd = "buynovao", price = 40000, max = 1,
          income = 950, capacity = 40000, health = 300, color = { 255, 60, 60 } },
    },

    Supplies = {
        { class = "np_supply_paper",   name = "Пачка бумаги",     cmd = "buynppaper",   price = 200, max = 3,
          res = "Paper",   amount = 100, model = "models/props_junk/cardboard_box004a.mdl" },
        { class = "np_supply_ink",     name = "Краска",           cmd = "buynpink",     price = 300, max = 3,
          res = "Ink",     amount = 100, model = "models/props_junk/metal_paintcan001a.mdl" },
        { class = "np_supply_coolant", name = "Охлаждающая жидкость", cmd = "buynpcool", price = 250, max = 3,
          res = "Coolant", amount = 100, model = "models/props_junk/gascan001a.mdl" },
    },

    -- price: цена каждого уровня для NOVA-1; для старших умножается на priceMul
    Upgrades = {
        { id = "Speed", name = "Скорость печати", desc = "+35% дохода за уровень",   price = { 2500, 5000, 10000 } },
        { id = "Cap",   name = "Хранилище",       desc = "+50% вместимости",         price = { 2000, 4000, 8000 } },
        { id = "Cool",  name = "Радиатор",        desc = "-20% расхода охлаждения",  price = { 1500, 3000, 6000 } },
    },

    Protection = {
        { name = "Кодовый замок", desc = "Чужие не могут снять деньги",        price = 3000 },
        { name = "Анкер",         desc = "Чужие не могут двигать принтер",     price = 5000 },
        { name = "Броня и шокер", desc = "x2 прочности, бьёт током воришек",   price = 9000 },
    },

    PriceMul = { np_printer_basic = 1, np_printer_pro = 2, np_printer_elite = 4 },
}

function NovaPrinters.Tier(class)
    for _, t in ipairs(NovaPrinters.Config.Tiers) do
        if t.class == class then return t end
    end
end

function NovaPrinters.Capacity(ent)
    return math.floor(NovaPrinters.Tier(ent:GetClass()).capacity * (1 + 0.5 * ent:GetCap()))
end

function NovaPrinters.UpgradePrice(ent, up, level)
    return up.price[level] * NovaPrinters.Config.PriceMul[ent:GetClass()]
end
