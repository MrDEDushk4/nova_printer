surface.CreateFont("NP_Title", { font = "Roboto", size = 26, weight = 900, extended = true })
surface.CreateFont("NP_Money", { font = "Roboto", size = 42, weight = 900, extended = true })
surface.CreateFont("NP_Text",  { font = "Roboto", size = 17, weight = 700, extended = true })
surface.CreateFont("NP_Small", { font = "Roboto", size = 14, weight = 500, extended = true })

local BG, CARD, MUTED = Color(14, 17, 25), Color(24, 29, 41), Color(135, 147, 168)
local GREEN, GREY = Color(50, 200, 115), Color(55, 62, 80)

local function send(ent, id)
    net.Start("np_action")
    net.WriteEntity(ent)
    net.WriteString(id)
    net.SendToServer()
    surface.PlaySound("ui/buttonclickrelease.wav")
end

local function button(parent, x, y, w, h, text, color, click)
    local b = vgui.Create("DButton", parent)
    b:SetPos(x, y)
    b:SetSize(w, h)
    b:SetText("")
    b.DoClick = click
    b.Paint = function(s, bw, bh)
        local c = color()
        draw.RoundedBox(8, 0, 0, bw, bh, c)
        if s:IsHovered() then draw.RoundedBox(8, 0, 0, bw, bh, Color(255, 255, 255, 25)) end
        draw.SimpleText(text(), "NP_Text", bw / 2, bh / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return b
end

function NovaPrinters.OpenMenu(ent)
    if not IsValid(ent) then return end
    if IsValid(NovaPrinters.Frame) then NovaPrinters.Frame:Remove() end

    local cfg = NovaPrinters.Config
    local tier = NovaPrinters.Tier(ent:GetClass())
    local accent = Color(tier.color[1], tier.color[2], tier.color[3])
    local accentDark = Color(accent.r * 0.6, accent.g * 0.6, accent.b * 0.6)
    local isOwner = ent:Getowning_ent() == LocalPlayer()

    local f = vgui.Create("DFrame")
    NovaPrinters.Frame = f
    f:SetSize(720, 470)
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:MakePopup()
    f.Think = function(s)
        if not IsValid(ent) or not LocalPlayer():Alive()
            or LocalPlayer():GetPos():DistToSqr(ent:GetPos()) > cfg.UseDistance ^ 2 then
            s:Remove()
        end
    end
    f.Paint = function(_, w, h)
        if not IsValid(ent) then return end
        draw.RoundedBox(12, 0, 0, w, h, BG)
        draw.RoundedBox(0, 20, 52, w - 40, 2, accent)
        draw.SimpleText(tier.name, "NP_Title", 20, 14, accent)
        local owner = ent:Getowning_ent()
        draw.SimpleText("Владелец: " .. (IsValid(owner) and owner:Nick() or "—"), "NP_Small", w - 62, 22, MUTED, TEXT_ALIGN_RIGHT)

        draw.RoundedBox(10, 20, 68, 300, 140, CARD)
        draw.SimpleText("НАКОПЛЕНО", "NP_Small", 36, 80, MUTED)
        draw.SimpleText(DarkRP.formatMoney(ent:GetMoney()), "NP_Money", 36, 98, color_white)
        draw.SimpleText("из " .. DarkRP.formatMoney(NovaPrinters.Capacity(ent)), "NP_Small", 36, 140, MUTED)

        draw.RoundedBox(10, 20, 220, 300, 230, CARD)
        local rows = {
            { "Бумага", ent:GetPaper(), Color(225, 225, 215) },
            { "Краска", ent:GetInk(), Color(240, 60, 170) },
            { "Охлаждение", ent:GetCoolant(), Color(60, 190, 255) },
            { "Температура", ent:GetHeat(), Color(255, 140, 50) },
        }
        for i, r in ipairs(rows) do
            local y = 234 + (i - 1) * 46
            draw.SimpleText(r[1], "NP_Text", 36, y, color_white)
            draw.SimpleText(math.floor(r[2]) .. "%", "NP_Text", 304, y, MUTED, TEXT_ALIGN_RIGHT)
            draw.RoundedBox(4, 36, y + 24, 268, 8, GREY)
            draw.RoundedBox(4, 36, y + 24, 268 * math.Clamp(r[2] / 100, 0, 1), 8, r[3])
        end
        draw.SimpleText("Расходники покупаются в F4", "NP_Small", 170, 428, MUTED, TEXT_ALIGN_CENTER)

        draw.SimpleText("УЛУЧШЕНИЯ", "NP_Small", 336, 68, MUTED)
        for i, up in ipairs(cfg.Upgrades) do
            local y = 88 + (i - 1) * 70
            local level = ent["Get" .. up.id](ent)
            draw.RoundedBox(10, 336, y, 364, 62, CARD)
            draw.SimpleText(up.name, "NP_Text", 350, y + 8, color_white)
            draw.SimpleText(up.desc, "NP_Small", 350, y + 28, MUTED)
            for n = 1, #up.price do
                draw.RoundedBox(2, 350 + (n - 1) * 34, y + 48, 28, 6, n <= level and accent or GREY)
            end
        end

        local level = ent:GetProtect()
        local nextP = cfg.Protection[level + 1]
        draw.SimpleText("ЗАЩИТА", "NP_Small", 336, 306, MUTED)
        draw.RoundedBox(10, 336, 326, 364, 124, CARD)
        for i, p in ipairs(cfg.Protection) do
            local y = 334 + (i - 1) * 22
            local on = i <= level
            draw.RoundedBox(5, 350, y + 4, 10, 10, on and GREEN or GREY)
            draw.SimpleText(p.name, "NP_Small", 368, y + 2, on and color_white or MUTED)
        end
        draw.SimpleText(nextP and nextP.desc or "Максимальная защита", "NP_Small", 686, 336, MUTED, TEXT_ALIGN_RIGHT)
    end

    button(f, 674, 14, 30, 28, function() return "✕" end, function() return GREY end, function() f:Remove() end)

    button(f, 36, 164, 268, 34,
        function() return "СНЯТЬ ДЕНЬГИ" end,
        function() return IsValid(ent) and ent:GetMoney() > 0 and GREEN or GREY end,
        function() send(ent, "withdraw") end)

    if not isOwner then return end

    for i, up in ipairs(cfg.Upgrades) do
        local function nextLevel() return IsValid(ent) and ent["Get" .. up.id](ent) + 1 or 1 end
        button(f, 578, 88 + (i - 1) * 70 + 14, 108, 34,
            function()
                local n = nextLevel()
                return n > #up.price and "МАКС" or DarkRP.formatMoney(NovaPrinters.UpgradePrice(ent, up, n))
            end,
            function() return nextLevel() > #up.price and GREY or accentDark end,
            function() send(ent, "up_" .. up.id) end)
    end

    button(f, 350, 404, 336, 36,
        function()
            local p = IsValid(ent) and cfg.Protection[ent:GetProtect() + 1]
            return p and ("Установить: " .. DarkRP.formatMoney(p.price)) or "ЗАЩИЩЁН"
        end,
        function() return IsValid(ent) and cfg.Protection[ent:GetProtect() + 1] and accentDark or GREY end,
        function() send(ent, "protect") end)
end

net.Receive("np_open", function() NovaPrinters.OpenMenu(net.ReadEntity()) end)
