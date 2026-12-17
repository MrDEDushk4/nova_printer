NovaPrinters = NovaPrinters or {}

if SERVER then
    -- отправляем модель и материалы игрокам
    for _, ext in ipairs({ "mdl", "vvd", "dx90.vtx" }) do
        resource.AddSingleFile("models/nova/printer." .. ext)
    end
    resource.AddSingleFile("materials/models/nova/flat_normal.vtf")
    for i = 1, 3 do
        resource.AddSingleFile("materials/models/nova/printer_" .. i .. ".vmt")
        resource.AddSingleFile("materials/models/nova/printer_" .. i .. ".vtf")
    end

    AddCSLuaFile("nova_printers/sh_config.lua")
    AddCSLuaFile("nova_printers/cl_menu.lua")
end

include("nova_printers/sh_config.lua")

if SERVER then
    include("nova_printers/sv_core.lua")
else
    include("nova_printers/cl_menu.lua")
end

-- Регистрация в F4-меню DarkRP
hook.Add("loadCustomDarkRPItems", "NovaPrinters_Register", function()
    local cfg = NovaPrinters.Config

    local jobs = {}
    for _, name in ipairs(cfg.AllowedJobs) do
        if _G[name] then
            jobs[#jobs + 1] = _G[name]
        else
            print("[NovaPrinters] Профессия " .. name .. " не найдена, проверьте sh_config.lua")
        end
    end

    -- Если ни одна профессия не найдена, покупка закрыта для всех
    local function allowed(ply)
        return table.HasValue(jobs, ply:Team())
    end

    DarkRP.createCategory({
        name = "Нова Принтеры", categorises = "entities", startExpanded = true,
        color = Color(150, 20, 45), canSee = allowed, sortOrder = 50,
    })

    local function register(name, class, model, price, max, cmd)
        DarkRP.createEntity(name, {
            ent = class, model = model, price = price, max = max, cmd = cmd,
            category = "Нова Принтеры", customCheck = allowed,
            CustomCheckFailMsg = "Только для криминальных профессий!",
        })
    end

    for _, t in ipairs(cfg.Tiers) do
        register(t.name, t.class, "models/nova/printer.mdl", t.price, t.max, t.cmd)
    end
    for _, s in ipairs(cfg.Supplies) do
        register(s.name, s.class, s.model, s.price, s.max, s.cmd)
    end
end)
