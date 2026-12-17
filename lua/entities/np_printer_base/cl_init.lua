include("shared.lua")

surface.CreateFont("NP3D_Big",   { font = "Roboto", size = 68, weight = 900, extended = true })
surface.CreateFont("NP3D_Mid",   { font = "Roboto", size = 30, weight = 700, extended = true })
surface.CreateFont("NP3D_Small", { font = "Roboto", size = 22, weight = 500, extended = true })

function ENT:Initialize()
    self:SetRenderBounds(Vector(-20, -20, -2), Vector(20, 20, 22))
end

-- Кадр анимации считаем на клиенте: "init" после спавна, затем "print" или "idle"
function ENT:Animate(target, working)
    if not IsValid(target) then return end

    local age = CurTime() - self:GetBootTime()
    local name = "idle"

    if age < self.BootDuration then
        name = "init"
    elseif working then
        name = "print"
    end

    -- Не перезапускаем последовательность каждый кадр: модель должна
    -- проигрывать штатную анимацию непрерывно, а не дёргаться в первом кадре.
    if self.NPActiveSequence ~= name then
        local sequence = target:LookupSequence(name)
        if sequence and sequence >= 0 then
            self.NPActiveSequence = name
            target:ResetSequence(sequence)
            target:SetPlaybackRate(1)
            target:SetCycle(0)
        end
    end

    target:FrameAdvance(FrameTime())
    target:InvalidateBoneCache()
end

local BOOT_LINES = { "Проверка системы...", "Подача охлаждения...", "Заправка краски...", "Запуск печати..." }

local function bar(x, y, w, label, value, col)
    draw.SimpleText(label, "NP3D_Small", x, y, Color(137, 143, 153))
    draw.RoundedBox(4, x, y + 24, w, 10, Color(38, 40, 46))
    draw.RoundedBox(4, x, y + 24, w * math.Clamp(value / 100, 0, 1), 10, col)
end

function ENT:Draw()
    local tier = NovaPrinters.Tier(self:GetClass())
    if not tier then return end

    local cfg = NovaPrinters.Config
    local status, statusCol = "ПЕЧАТАЕТ", Color(92, 176, 122)
    if self:GetPaper() < cfg.PaperUse then status, statusCol = "НЕТ БУМАГИ", Color(190, 92, 86)
    elseif self:GetInk() < cfg.InkUse then status, statusCol = "НЕТ КРАСКИ", Color(190, 92, 86)
    elseif self:GetMoney() >= NovaPrinters.Capacity(self) then status, statusCol = "ХРАНИЛИЩЕ ПОЛНО", Color(190, 158, 82)
    elseif self:GetCoolant() <= 0 then status, statusCol = "ПЕРЕГРЕВ!", Color(190, 92, 86) end

    -- Анимируем видимый prop_physics, а не SENT-контроллер без физики.
    local body = self:GetParent()
    if IsValid(body) then
        self:Animate(body, status == "ПЕЧАТАЕТ" or status == "ПЕРЕГРЕВ!")
    end

    if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > 500 ^ 2 then return end

    local accent = Color(tier.color[1], tier.color[2], tier.color[3])
    local owner = self:Getowning_ent()

    -- экран: 400 x 216 пикселей
    cam.Start3D2D(self:LocalToWorld(Vector(-1, -12, 12.3)), self:LocalToWorldAngles(Angle(0, 90, 0)), 0.06)
        draw.RoundedBox(0, 0, 0, 400, 217, Color(12, 15, 22))
        draw.RoundedBox(0, 0, 0, 400, 5, accent)

        local boot = (CurTime() - self:GetBootTime()) / self.BootDuration
        if boot < 1 then
            draw.SimpleText("NOVA OS", "NP3D_Big", 200, 30, accent, TEXT_ALIGN_CENTER)
            draw.SimpleText(BOOT_LINES[math.Clamp(math.floor(boot * 4) + 1, 1, 4)], "NP3D_Mid", 200, 108, color_white, TEXT_ALIGN_CENTER)
            draw.RoundedBox(4, 40, 160, 320, 14, Color(38, 40, 46))
            draw.RoundedBox(4, 40, 160, 320 * math.Clamp(boot, 0, 1), 14, accent)
            cam.End3D2D()
            return
        end

        draw.SimpleText(tier.name, "NP3D_Mid", 14, 10, accent)
        draw.SimpleText(IsValid(owner) and owner:Nick() or "—", "NP3D_Small", 386, 14, Color(137, 143, 153), TEXT_ALIGN_RIGHT)
        draw.SimpleText(DarkRP.formatMoney(self:GetMoney()), "NP3D_Big", 200, 38, color_white, TEXT_ALIGN_CENTER)
        draw.SimpleText(status, "NP3D_Small", 200, 106, statusCol, TEXT_ALIGN_CENTER)
        bar(14, 136, 114, "Бумага",  self:GetPaper(),   Color(230, 230, 220))
        bar(143, 136, 114, "Краска", self:GetInk(),     Color(174, 92, 132))
        bar(272, 136, 114, "Холод",  self:GetCoolant(), Color(86, 145, 174))
        bar(14, 176, 372, "Температура", self:GetHeat(), Color(183, 119, 72))
    cam.End3D2D()
end
