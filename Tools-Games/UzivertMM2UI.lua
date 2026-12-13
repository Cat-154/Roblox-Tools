-- ============================================================================
-- UzivertMM2UI.lua  |  Interfaz del hub de MM2 (separada del hub)
-- Se baja de GitHub, queda guardada en el dispositivo y se actualiza sola.
-- Misma interfaz y animaciones que antes; el hub usa las mismas funciones (crearPagina, crearToggle...).
-- ============================================================================
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")

local Lib = { api = 1, version = "1.1" }

_G.UZ_NAV = (_G.UZ_NAVIDAD ~= false)   -- tema navideno (poner _G.UZ_NAVIDAD = false antes de cargar para el tema oscuro)
_G.UZ_NVC = function(r, g, b, r2, g2, b2)
    if _G.UZ_NAV then return Color3.fromRGB(r2, g2, b2) end
    return Color3.fromRGB(r, g, b)
end

-- decoracion navidena reutilizable: nieve cayendo + guirnalda de luces arriba
_G.UZ_NAV_DECO = function(parent, W, H, z, addUpd, lite)
    if not _G.UZ_NAV then return end
    local SNOWC = Color3.fromRGB(240, 247, 255)
    local cols = { Color3.fromRGB(214, 58, 66), Color3.fromRGB(255, 214, 100), Color3.fromRGB(52, 176, 108), Color3.fromRGB(110, 190, 255) }
    local function bola(size, col, zz, x, y)
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Size = UDim2.fromOffset(size, size)
        f.Position = UDim2.fromOffset(x, y)
        f.BackgroundColor3 = col
        f.BorderSizePixel = 0
        f.ZIndex = zz
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = f
        f.Parent = parent
        return f
    end
    local copos = {}
    for i = 1, (lite and 14 or 40) do
        local sz = math.random(2, 5)
        local f = bola(sz, SNOWC, z, 0, 0)
        f.BackgroundTransparency = 0.1 + math.random() * 0.45
        copos[i] = { f = f, x = math.random() * W, y = math.random() * H, v = 14 + math.random() * 32, sw = 6 + math.random() * 14, ph = math.random() * 6.28, sp = 0.6 + math.random() * 1.2 }
    end
    local luces = {}
    local n = lite and 13 or 25
    for i = 0, n - 1 do
        local x = 10 + i * ((W - 20) / (n - 1))
        local sag = math.sin(i / (n - 1) * math.pi) * 3
        local cable = Instance.new("Frame")
        cable.Position = UDim2.fromOffset(x - 1, sag)
        cable.Size = UDim2.fromOffset(2, 4)
        cable.BackgroundColor3 = Color3.fromRGB(14, 36, 28)
        cable.BorderSizePixel = 0
        cable.ZIndex = z + 1
        cable.Parent = parent
        local col = cols[i % #cols + 1]
        local halo = bola(15, col, z + 1, x, 7 + sag)
        halo.BackgroundTransparency = 0.8
        local foco = bola(6, col, z + 2, x, 7 + sag)
        luces[#luces + 1] = { b = foco, h = halo, ph = i * 0.9 }
    end
    addUpd(function(t, dt)
        for _, k in ipairs(copos) do
            k.y = k.y + k.v * (dt or 0.016)
            if k.y > H + 6 then k.y = -6 k.x = math.random() * W end
            k.f.Position = UDim2.fromOffset(k.x + math.sin(t * k.sp + k.ph) * k.sw, k.y)
        end
        for _, l in ipairs(luces) do
            local p = 0.5 + 0.5 * math.sin(t * 2.2 + l.ph)
            l.b.BackgroundTransparency = 0.5 * (1 - p)
            l.h.BackgroundTransparency = 0.95 - 0.3 * p
        end
    end)
end

-- Pantalla de seleccion (gama alta / baja). Espera a que el jugador elija.
function Lib.selector(auto)
_G.UZIVERT_GAMA_BAJA = false
_G.UZIVERT_SELECCIONADO = false

_G.UZ_SEL_CONFIG = {
    LAUGH_SOUND = "rbxassetid://8047405326",
    TEETH_SOUND = "rbxassetid://1846999567",
    CREATOR_NAME = "Uzivert",
    TIKTOK = "@Uzivert550",
    INSTAGRAM = "@hxuntedluv77",
    VERSION = "v4.9.1",
}

_G.UZ_SEL_Players = game:GetService("Players")
_G.UZ_SEL_Tween = game:GetService("TweenService")
_G.UZ_SEL_Run = game:GetService("RunService")
_G.UZ_SEL_Input = game:GetService("UserInputService")
_G.UZ_SEL_Debris = game:GetService("Debris")

_G.UZ_SEL_player = _G.UZ_SEL_Players.LocalPlayer

do
    local okF, fg = pcall(function() return Enum.Font.GrenzeGotisch end)
    _G.UZ_FONT_GOT = (okF and fg) or Enum.Font.Fondamento
end
_G.UZ_SEL_ORANGE = _G.UZ_NVC(178,28,58,214,58,66)
_G.UZ_SEL_ORANGE_LIGHT = _G.UZ_NVC(214,76,102,242,104,108)
_G.UZ_SEL_PURPLE = _G.UZ_NVC(122,76,190,52,176,108)
_G.UZ_SEL_GREEN = Color3.fromRGB(60, 200, 120)
_G.UZ_SEL_WEB = _G.UZ_NVC(96,72,120,71,122,158)
_G.UZ_SEL_BG = _G.UZ_NVC(11,9,15,16,40,64)
_G.UZ_SEL_BAR = _G.UZ_NVC(18,14,24,20,52,78)
_G.UZ_SEL_CARD = _G.UZ_NVC(20,16,26,24,56,84)
_G.UZ_SEL_CARD_LINE = _G.UZ_NVC(58,40,66,56,104,136)
_G.UZ_SEL_GRAY = _G.UZ_NVC(158,146,172,160,186,204)
_G.UZ_SEL_TEXT = _G.UZ_NVC(236,228,240,240,247,255)
_G.UZ_SEL_BONE = Color3.fromRGB(235, 228, 205)
_G.UZ_SEL_INK = Color3.fromRGB(60, 45, 30)

_G.UZ_SEL_WIN_W, _G.UZ_SEL_WIN_H = 540, 320

------------------------------------------------------------------ helpers
_G.UZ_SEL_new = function(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

_G.UZ_SEL_tween = function(obj, info, goal)
    local t = _G.UZ_SEL_Tween:Create(obj, info, goal)
    t:Play()
    return t
end

_G.UZ_SEL_corner = function(parent, r)
    return _G.UZ_SEL_new("UICorner", { CornerRadius = r or UDim.new(0, 6) }, parent)
end

_G.UZ_SEL_LOOP = function(t, style)
    return TweenInfo.new(t, style or Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
end

-- linea entre dos puntos (Frame rotado)
_G.UZ_SEL_setLine = function(f, x1, y1, x2, y2, th)
    local dx, dy = x2 - x1, y2 - y1
    f.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), th)
    f.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
    f.Rotation = math.deg(math.atan2(dy, dx))
end

_G.UZ_SEL_line = function(parent, color, z)
    return _G.UZ_SEL_new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        ZIndex = z or 1,
    }, parent)
end

_G.UZ_SEL_dot = function(parent, size, color, z)
    local f = _G.UZ_SEL_new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(size, size),
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        ZIndex = z or 1,
    }, parent)
    _G.UZ_SEL_corner(f, UDim.new(1, 0))
    return f
end

_G.UZ_SEL_outline = function(parent, pos, size, color, thick, radius, z)
    local f = _G.UZ_SEL_new("Frame", {
        Position = pos,
        Size = size,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = z or 10,
    }, parent)
    _G.UZ_SEL_corner(f, UDim.new(0, radius or 0))
    _G.UZ_SEL_new("UIStroke", { Thickness = thick, Color = color }, f)
    return f
end

_G.UZ_SEL_solid = function(parent, pos, size, color, radius, z)
    local f = _G.UZ_SEL_new("Frame", {
        Position = pos,
        Size = size,
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        ZIndex = z or 10,
    }, parent)
    if radius then _G.UZ_SEL_corner(f, UDim.new(0, radius)) end
    return f
end

_G.UZ_SEL_hoverable = function(btn, on, off)
    btn.MouseEnter:Connect(on)
    btn.MouseLeave:Connect(off)
    btn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch then on() end
    end)
    btn.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch then off() end
    end)
end

-- sin pantalla de seleccion: entra directo con todas las funciones (getgenv().UZ_GAMA_BAJA = true para la version liviana)
if auto then
    _G.UZIVERT_GAMA_BAJA = (getgenv and getgenv().UZ_GAMA_BAJA == true) or false
    _G.UZIVERT_SELECCIONADO = true
    return
end

-- un solo Heartbeat para todas las animaciones
_G.UZ_SEL_updaters = {}
_G.UZ_SEL_addUpdater = function(fn)
    table.insert(_G.UZ_SEL_updaters, fn)
end
_G.UZ_SEL_T0 = os.clock()
_G.UZ_SEL_hb = _G.UZ_SEL_Run.Heartbeat:Connect(function(dt)
    local t = os.clock() - _G.UZ_SEL_T0
    for _, fn in ipairs(_G.UZ_SEL_updaters) do
        pcall(fn, t, dt)
    end
end)

------------------------------------------------------------------ gui + ventana
_G.UZ_SEL_pg = _G.UZ_SEL_player:WaitForChild("PlayerGui")
if _G.UZ_SEL_pg:FindFirstChild("UzivertSelector") then
    _G.UZ_SEL_pg.UzivertSelector:Destroy()
end

_G.UZ_SEL_gui = _G.UZ_SEL_new("ScreenGui", {
    Name = "UzivertSelector",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 9999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, _G.UZ_SEL_pg)

_G.UZ_SEL_root = _G.UZ_SEL_new("Frame", {
    Name = "Root",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(_G.UZ_SEL_WIN_W, _G.UZ_SEL_WIN_H),
    BackgroundTransparency = 1,
}, _G.UZ_SEL_gui)
_G.UZ_SEL_winScale = _G.UZ_SEL_new("UIScale", { Scale = 0 }, _G.UZ_SEL_root)

-- resplandor blanco pulsante alrededor
_G.UZ_SEL_glow1 = _G.UZ_SEL_new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(1, 60, 1, 60), BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.85, BorderSizePixel = 0, ZIndex = 0,
}, _G.UZ_SEL_root)
_G.UZ_SEL_corner(_G.UZ_SEL_glow1, UDim.new(0, 40))
_G.UZ_SEL_glow2 = _G.UZ_SEL_new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(1, 30, 1, 30), BackgroundColor3 = Color3.fromRGB(238, 242, 252),
    BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 1,
}, _G.UZ_SEL_root)
_G.UZ_SEL_corner(_G.UZ_SEL_glow2, UDim.new(0, 25))
_G.UZ_SEL_glow3 = _G.UZ_SEL_new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(1, 12, 1, 12), BackgroundColor3 = Color3.fromRGB(218, 225, 243),
    BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 2,
}, _G.UZ_SEL_root)
_G.UZ_SEL_corner(_G.UZ_SEL_glow3, UDim.new(0, 14))
_G.UZ_SEL_glow1.Visible = false   -- sin resplandor: solo borde fino
_G.UZ_SEL_glow2.Visible = false
_G.UZ_SEL_glow3.Visible = false

_G.UZ_SEL_addUpdater(function(t)
    _G.UZ_SEL_glow1.BackgroundTransparency = 0.88 + 0.04 * math.sin(t * 1.2)
    _G.UZ_SEL_glow2.BackgroundTransparency = 0.78 + 0.05 * math.sin(t * 1.7 + 1)
    _G.UZ_SEL_glow3.BackgroundTransparency = 0.68 + 0.06 * math.sin(t * 2.3 + 2)
end)

_G.UZ_SEL_fitScale = function()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    return math.clamp(math.min(vp.X / (_G.UZ_SEL_WIN_W + 60), vp.Y / (_G.UZ_SEL_WIN_H + 60)), 0.5, 1.4)
end

-- CanvasGroup: recorta todo (nebulosas, estrellas) con las esquinas redondeadas
_G.UZ_SEL_main = _G.UZ_SEL_new("CanvasGroup", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = _G.UZ_SEL_BG,
    BackgroundTransparency = 0.15,
    ZIndex = 3,
}, _G.UZ_SEL_root)
_G.UZ_SEL_corner(_G.UZ_SEL_main, UDim.new(0, 8))

-- borde animado (degradado que gira)
_G.UZ_SEL_border = _G.UZ_SEL_new("Frame", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 20,
}, _G.UZ_SEL_root)
_G.UZ_SEL_corner(_G.UZ_SEL_border, UDim.new(0, 8))
_G.UZ_SEL_mainStroke = _G.UZ_SEL_new("UIStroke", {
    Thickness = 1, Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, _G.UZ_SEL_border)
_G.UZ_SEL_mainStrokeGrad = _G.UZ_SEL_new("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, _G.UZ_NVC(176,34,66,214,58,66)), ColorSequenceKeypoint.new(0.5, _G.UZ_NVC(104,58,160,40,150,96)), ColorSequenceKeypoint.new(1, _G.UZ_NVC(176,34,66,214,58,66)),
    }),
}, _G.UZ_SEL_mainStroke)
_G.UZ_SEL_addUpdater(function(t)
    _G.UZ_SEL_mainStrokeGrad.Rotation = _G.UZ_NAV and ((t * 45) % 360) or 45
end)
_G.UZ_NAV_DECO(_G.UZ_SEL_main, _G.UZ_SEL_WIN_W, _G.UZ_SEL_WIN_H, 12, _G.UZ_SEL_addUpdater, false)

-- fondo con degradado
_G.UZ_SEL_bgGrad = _G.UZ_SEL_new("Frame", {
    Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 0.4, BorderSizePixel = 0, ZIndex = 1,
}, _G.UZ_SEL_main)
_G.UZ_SEL_new("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, _G.UZ_NVC(30,20,40,30,72,112)), ColorSequenceKeypoint.new(0.7, _G.UZ_NVC(14,11,20,22,70,96)), ColorSequenceKeypoint.new(1, _G.UZ_NVC(8,6,12,20,84,70)),
    }),
    Rotation = 35,
}, _G.UZ_SEL_bgGrad)

------------------------------------------------------------------ decoracion de fondo
-- fondo: nebulosas realistas (nubes de luz en capas) + estrellas con paralaje + estrella fugaz
do
    local LOW = false
    local W, H = _G.UZ_SEL_WIN_W, _G.UZ_SEL_WIN_H
    local LAYERS = LOW and 5 or 9

    local function softBlob(parent, size, color, layers, alpha, z)
        local holder = _G.UZ_SEL_new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size),
            BackgroundTransparency = 1, ZIndex = z,
        }, parent)
        for k = 1, layers do
            local d = _G.UZ_SEL_dot(holder, size * (1 - (k - 1) / layers), color, z)
            d.Position = UDim2.fromScale(0.5, 0.5)
            d.BackgroundTransparency = 1 - alpha
        end
        return holder
    end

    local defs = {
        { 0.12, 0.30, 300, 60, 34, 0.11, _G.UZ_NVC(55,26,68,35,74,102), _G.UZ_NVC(74,35,85,44,91,125), _G.UZ_NVC(93,43,99,53,106,144) },
        { 0.85, 0.22, 260, 50, 40, 0.14, _G.UZ_NVC(74,35,85,44,91,125), _G.UZ_NVC(77,36,86,45,93,126), _G.UZ_NVC(80,39,92,49,99,134) },
        { 0.50, 0.85, 330, 70, 30, 0.09, _G.UZ_NVC(62,29,71,38,78,106), _G.UZ_NVC(83,39,90,48,97,132), _G.UZ_NVC(99,46,104,56,111,151) },
        { 0.20, 0.90, 240, 55, 36, 0.16, _G.UZ_NVC(49,24,63,32,69,95), _G.UZ_NVC(71,35,82,44,89,121), _G.UZ_NVC(86,40,93,50,100,136) },
        { 0.90, 0.80, 280, 45, 38, 0.12, _G.UZ_NVC(65,30,77,39,83,114), _G.UZ_NVC(86,40,96,50,102,140), _G.UZ_NVC(93,44,104,54,111,151) },
        { 0.55, 0.15, 230, 65, 26, 0.18, _G.UZ_NVC(58,28,71,37,77,106), _G.UZ_NVC(93,43,100,53,107,145), _G.UZ_NVC(68,34,82,43,89,121) },
        { 0.40, 0.55, 280, 40, 30, 0.10, _G.UZ_NVC(62,29,74,38,80,110), _G.UZ_NVC(69,33,82,42,88,121), _G.UZ_NVC(96,44,101,54,108,147) },
    }
    local count = LOW and 2 or 7
    local clouds = {}
    for i = 1, count do
        local d = defs[i]
        local size = d[3]
        local box = _G.UZ_SEL_new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size),
            BackgroundTransparency = 1, ZIndex = 2,
        }, _G.UZ_SEL_main)
        local b1 = softBlob(box, size, d[7], LAYERS, 0.04, 2)
        b1.Position = UDim2.fromScale(0.5, 0.5)
        local b2 = softBlob(box, size * 0.62, d[8], LAYERS, 0.05, 2)
        local b3 = softBlob(box, size * 0.5, d[9], LAYERS, 0.05, 2)
        local b4 = softBlob(box, size * 0.22, _G.UZ_NVC(120,50,90,57,116,158), math.max(LAYERS - 2, 3), 0.06, 2)
        b4.Position = UDim2.new(0.5, size * 0.05, 0.5, size * 0.02)
        b2.Position = UDim2.new(0.5, size * 0.2, 0.5, -size * 0.08)
        b3.Position = UDim2.new(0.5, -size * 0.22, 0.5, size * 0.1)
        box.Position = UDim2.fromOffset(d[1] * W, d[2] * H)
        clouds[i] = {
            f = box, cx = d[1] * W, cy = d[2] * H, ax = d[4], ay = d[5], sp = d[6], ph = i * 1.9,
            rs = ((i % 2 == 0) and 1 or -1) * (3 + i), b2 = b2, b3 = b3, size = size,
        }
    end

    local stars = {}
    local layerDefs = LOW and { { 10, 1.5, 6 } } or { { 18, 1, 4 }, { 14, 1.6, 9 }, { 9, 2.4, 16 } }
    for _, ld in ipairs(layerDefs) do
        for _ = 1, ld[1] do
            local f = _G.UZ_SEL_dot(_G.UZ_SEL_main, ld[2], _G.UZ_NVC(190,176,210,200,225,245), 3)
            local st = { f = f, x = math.random() * W, y = math.random() * H, v = ld[3], ph = math.random() * 6.28, sp = 0.8 + math.random() * 2 }
            f.Position = UDim2.fromOffset(st.x, st.y)
            f.BackgroundTransparency = 0.4
            stars[#stars + 1] = st
        end
    end

    local shot = _G.UZ_SEL_new("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Size = UDim2.fromOffset(80, 2), BackgroundColor3 = _G.UZ_NVC(190,176,210,200,225,245),
        BorderSizePixel = 0, ZIndex = 3, Visible = false,
    }, _G.UZ_SEL_main)
    _G.UZ_SEL_new("UIGradient", {
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }),
    }, shot)
    local sh = { timer = 3, on = false, x = 0, y = 0, vx = 0, vy = 0, life = 0 }

    if not LOW then
        _G.UZ_SEL_addUpdater(function(t, dt)
            for _, c in ipairs(clouds) do
                c.f.Position = UDim2.fromOffset(c.cx + math.sin(t * c.sp + c.ph) * c.ax, c.cy + math.cos(t * c.sp * 0.8 + c.ph * 1.3) * c.ay)
                c.f.Rotation = (t * c.rs) % 360
                c.b2.Position = UDim2.new(0.5, math.cos(t * 0.21 + c.ph) * c.size * 0.22, 0.5, math.sin(t * 0.17 + c.ph) * c.size * 0.14)
                c.b3.Position = UDim2.new(0.5, -math.cos(t * 0.19 + c.ph) * c.size * 0.22, 0.5, -math.sin(t * 0.23 + c.ph) * c.size * 0.14)
            end
            for _, st in ipairs(stars) do
                st.f.Position = UDim2.fromOffset((st.x + t * st.v) % W, st.y)
                st.f.BackgroundTransparency = 0.8 - 0.75 * (0.5 + 0.5 * math.sin(t * st.sp + st.ph))
            end
            if not sh.on then
                sh.timer = sh.timer - dt
                if sh.timer <= 0 then
                    local a = math.rad(15 + math.random() * 25)
                    local speed = 330 + math.random() * 120
                    sh.vx, sh.vy = math.cos(a) * speed, math.sin(a) * speed
                    sh.x, sh.y = math.random() * W * 0.5, math.random() * H * 0.4
                    sh.life = 0
                    sh.on = true
                    shot.Rotation = math.deg(a)
                    shot.Visible = true
                end
            else
                sh.life = sh.life + dt
                sh.x = sh.x + sh.vx * dt
                sh.y = sh.y + sh.vy * dt
                shot.Position = UDim2.fromOffset(sh.x, sh.y)
                shot.BackgroundTransparency = math.clamp((sh.life - 0.7) / 0.3, 0, 1)
                if sh.life > 1 then
                    sh.on = false
                    shot.Visible = false
                    sh.timer = 4 + math.random() * 6
                end
            end
        end)
    end
end

------------------------------------------------------------------ barra superior
_G.UZ_SEL_topbar = _G.UZ_SEL_new("Frame", {
    Size = UDim2.new(1, 0, 0, 50), BackgroundColor3 = _G.UZ_SEL_BAR,
    BackgroundTransparency = 0.2, BorderSizePixel = 0, ZIndex = 10,
}, _G.UZ_SEL_main)
_G.UZ_SEL_new("Frame", {
    AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = _G.UZ_SEL_ORANGE, BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 11,
}, _G.UZ_SEL_topbar)

_G.UZ_SEL_avatar = _G.UZ_SEL_new("ImageLabel", {
    Position = UDim2.fromOffset(14, 8), Size = UDim2.fromOffset(34, 34),
    BackgroundColor3 = _G.UZ_SEL_CARD, ZIndex = 12,
}, _G.UZ_SEL_topbar)
_G.UZ_SEL_corner(_G.UZ_SEL_avatar, UDim.new(1, 0))
_G.UZ_SEL_avatarStroke = _G.UZ_SEL_new("UIStroke", { Thickness = 2, Color = Color3.new(1, 1, 1) }, _G.UZ_SEL_avatar)
_G.UZ_SEL_avatarGrad = _G.UZ_SEL_new("UIGradient", {
    Color = ColorSequence.new(_G.UZ_SEL_ORANGE, _G.UZ_SEL_ORANGE_LIGHT),
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.55, 0.85), NumberSequenceKeypoint.new(1, 0),
    }),
}, _G.UZ_SEL_avatarStroke)
task.spawn(function()
    local ok, img = pcall(function()
        return _G.UZ_SEL_Players:GetUserThumbnailAsync(_G.UZ_SEL_player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    end)
    if ok then _G.UZ_SEL_avatar.Image = img end
end)

_G.UZ_SEL_onlineDot = _G.UZ_SEL_dot(_G.UZ_SEL_topbar, 9, _G.UZ_SEL_GREEN, 13)
_G.UZ_SEL_onlineDot.Position = UDim2.fromOffset(42.5, 40.5)
_G.UZ_SEL_new("UIStroke", { Thickness = 1.5, Color = _G.UZ_SEL_BAR }, _G.UZ_SEL_onlineDot)

_G.UZ_SEL_new("TextLabel", {
    Position = UDim2.fromOffset(56, 9), Size = UDim2.fromOffset(110, 14), BackgroundTransparency = 1,
    Text = _G.UZ_SEL_player.Name, Font = Enum.Font.GothamBold, TextSize = 11,
    TextColor3 = _G.UZ_SEL_TEXT, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 12,
}, _G.UZ_SEL_topbar)

_G.UZ_SEL_xpBack = _G.UZ_SEL_new("Frame", {
    Position = UDim2.fromOffset(56, 29), Size = UDim2.fromOffset(70, 3),
    BackgroundColor3 = _G.UZ_NVC(44,34,56,34,72,100), BorderSizePixel = 0, ZIndex = 12,
}, _G.UZ_SEL_topbar)
_G.UZ_SEL_corner(_G.UZ_SEL_xpBack, UDim.new(1, 0))
_G.UZ_SEL_xpFill = _G.UZ_SEL_new("Frame", {
    Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 13,
}, _G.UZ_SEL_xpBack)
_G.UZ_SEL_corner(_G.UZ_SEL_xpFill, UDim.new(1, 0))
_G.UZ_SEL_xpGrad = _G.UZ_SEL_new("UIGradient", {
    Color = ColorSequence.new(_G.UZ_SEL_ORANGE, _G.UZ_SEL_ORANGE_LIGHT),
}, _G.UZ_SEL_xpFill)
_G.UZ_SEL_tween(_G.UZ_SEL_xpFill, TweenInfo.new(1.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.fromScale(0.65, 1) })

-- pestanas
_G.UZ_SEL_TAB_W = 90
_G.UZ_SEL_tabNames = { "INICIO", "REDES", "CREADOR" }
_G.UZ_SEL_tabHolder = _G.UZ_SEL_new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0),
    Size = UDim2.fromOffset(_G.UZ_SEL_TAB_W * 3, 50), BackgroundTransparency = 1, ZIndex = 12,
}, _G.UZ_SEL_topbar)
_G.UZ_SEL_tabGlow = _G.UZ_SEL_new("Frame", {
    Size = UDim2.fromOffset(_G.UZ_SEL_TAB_W, 50), BackgroundColor3 = _G.UZ_SEL_ORANGE,
    BorderSizePixel = 0, ZIndex = 12,
}, _G.UZ_SEL_tabHolder)
_G.UZ_SEL_new("UIGradient", {
    Rotation = 90,
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.8) }),
}, _G.UZ_SEL_tabGlow)
_G.UZ_SEL_underline = _G.UZ_SEL_new("Frame", {
    AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromOffset(15, 50),
    Size = UDim2.fromOffset(_G.UZ_SEL_TAB_W - 30, 2),
    BackgroundColor3 = _G.UZ_SEL_ORANGE, BorderSizePixel = 0, ZIndex = 13,
}, _G.UZ_SEL_tabHolder)

-- FPS / ping reales
_G.UZ_SEL_stats = _G.UZ_SEL_new("TextLabel", {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(100, 16),
    BackgroundTransparency = 1, Text = "-- FPS   |   -- ms", Font = Enum.Font.Gotham, TextSize = 9,
    TextColor3 = _G.UZ_SEL_GRAY, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 12,
}, _G.UZ_SEL_topbar)
_G.UZ_SEL_statDot = _G.UZ_SEL_dot(_G.UZ_SEL_topbar, 6, _G.UZ_SEL_GREEN, 12)
_G.UZ_SEL_statDot.Position = UDim2.new(1, -120, 0.5, 0)
_G.UZ_SEL_frames, _G.UZ_SEL_acc = 0, 0
_G.UZ_SEL_addUpdater(function(t, dt)
    _G.UZ_SEL_frames += 1
    _G.UZ_SEL_acc += dt
    if _G.UZ_SEL_acc >= 0.5 then
        local fps = math.floor(_G.UZ_SEL_frames / _G.UZ_SEL_acc + 0.5)
        local ok, ping = pcall(function()
            return math.floor(_G.UZ_SEL_player:GetNetworkPing() * 1000 + 0.5)
        end)
        _G.UZ_SEL_stats.Text = string.format("%d FPS   |   %s ms", fps, ok and tostring(ping) or "--")
        _G.UZ_SEL_statDot.Position = UDim2.new(1, -14 - _G.UZ_SEL_stats.TextBounds.X - 10, 0.5, 0)
        _G.UZ_SEL_frames, _G.UZ_SEL_acc = 0, 0
    end
    _G.UZ_SEL_statDot.BackgroundTransparency = 0.4 + 0.4 * math.sin(t * 2.4)
    _G.UZ_SEL_onlineDot.BackgroundTransparency = 0.35 + 0.35 * math.sin(t * 3)
    _G.UZ_SEL_avatarGrad.Rotation = (t * 120) % 360
    _G.UZ_SEL_xpGrad.Offset = Vector2.new(math.sin(t * 2) * 0.3, 0)
end)

-- contenido y pie
_G.UZ_SEL_content = _G.UZ_SEL_new("Frame", {
    Position = UDim2.fromOffset(0, 50), Size = UDim2.new(1, 0, 1, -74),
    BackgroundTransparency = 1, ZIndex = 5,
}, _G.UZ_SEL_main)

_G.UZ_SEL_makePage = function()
    return _G.UZ_SEL_new("CanvasGroup", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        GroupTransparency = 1, Visible = false, ZIndex = 5,
    }, _G.UZ_SEL_content)
end
_G.UZ_SEL_pages = { INICIO = _G.UZ_SEL_makePage(), REDES = _G.UZ_SEL_makePage(), CREADOR = _G.UZ_SEL_makePage() }

_G.UZ_SEL_new("TextLabel", {
    AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -5), Size = UDim2.fromOffset(40, 14),
    BackgroundTransparency = 1, Text = "ONLINE", Font = Enum.Font.GothamMedium, TextSize = 8,
    TextColor3 = _G.UZ_SEL_GREEN, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 12,
}, _G.UZ_SEL_main)
_G.UZ_SEL_footDot = _G.UZ_SEL_dot(_G.UZ_SEL_main, 5, _G.UZ_SEL_GREEN, 12)
_G.UZ_SEL_footDot.Position = UDim2.new(1, -62, 1, -12)
_G.UZ_SEL_new("TextLabel", {
    AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -70, 1, -5), Size = UDim2.fromOffset(150, 14),
    BackgroundTransparency = 1, Text = "By/ " .. _G.UZ_SEL_CONFIG.CREATOR_NAME, Font = Enum.Font.Gotham,
    TextSize = 8, TextColor3 = _G.UZ_SEL_GRAY, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 12,
}, _G.UZ_SEL_main)
_G.UZ_SEL_addUpdater(function(t)
    _G.UZ_SEL_footDot.BackgroundTransparency = 0.4 + 0.4 * math.sin(t * 2.4 + 1)
end)

-- aviso (toast)
_G.UZ_SEL_toastFrame = _G.UZ_SEL_new("Frame", {
    AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 40), Size = UDim2.fromOffset(210, 26),
    BackgroundColor3 = _G.UZ_SEL_CARD, BorderSizePixel = 0, ZIndex = 30,
}, _G.UZ_SEL_main)
_G.UZ_SEL_corner(_G.UZ_SEL_toastFrame, UDim.new(0, 13))
_G.UZ_SEL_new("UIStroke", { Color = _G.UZ_SEL_ORANGE, Thickness = 1, Transparency = 0.3 }, _G.UZ_SEL_toastFrame)
_G.UZ_SEL_toastText = _G.UZ_SEL_new("TextLabel", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamMedium,
    TextSize = 10, TextColor3 = _G.UZ_SEL_TEXT, ZIndex = 31,
}, _G.UZ_SEL_toastFrame)
_G.UZ_SEL_toastToken = 0
_G.UZ_SEL_toast = function(msg)
    _G.UZ_SEL_toastToken += 1
    local my = _G.UZ_SEL_toastToken
    _G.UZ_SEL_toastText.Text = msg
    _G.UZ_SEL_tween(_G.UZ_SEL_toastFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, 0, 1, -30) })
    task.delay(2.2, function()
        if my == _G.UZ_SEL_toastToken then
            _G.UZ_SEL_tween(_G.UZ_SEL_toastFrame, TweenInfo.new(0.35, Enum.EasingStyle.Quint), { Position = UDim2.new(0.5, 0, 1, 40) })
        end
    end)
end

_G.UZ_SEL_copy = function(text, okMsg)
    local ok = pcall(function() setclipboard(text) end)
    _G.UZ_SEL_toast(ok and okMsg or "No se pudo copiar")
end

------------------------------------------------------------------ iconos dibujados (caja de 34x34)
_G.UZ_SEL_iconDesktop = function(p, c)
    _G.UZ_SEL_outline(p, UDim2.fromOffset(6, 7), UDim2.fromOffset(22, 15), c, 2, 3)
    _G.UZ_SEL_solid(p, UDim2.fromOffset(10, 12), UDim2.fromOffset(14, 2), c, 1)
    _G.UZ_SEL_solid(p, UDim2.fromOffset(10, 16), UDim2.fromOffset(8, 2), c, 1)
    _G.UZ_SEL_solid(p, UDim2.fromOffset(15, 22), UDim2.fromOffset(4, 4), c)
    _G.UZ_SEL_solid(p, UDim2.fromOffset(11, 26), UDim2.fromOffset(12, 2), c, 1)
end

_G.UZ_SEL_iconPhone = function(p, c)
    _G.UZ_SEL_outline(p, UDim2.fromOffset(10, 5), UDim2.fromOffset(14, 24), c, 2, 4)
    _G.UZ_SEL_solid(p, UDim2.fromOffset(14, 8), UDim2.fromOffset(6, 2), c, 1)
    _G.UZ_SEL_solid(p, UDim2.fromOffset(14, 24), UDim2.fromOffset(6, 2), c, 1)
end

_G.UZ_SEL_iconTikTok = function(p, c)
    local function nota(dx, dy, col, z)
        _G.UZ_SEL_solid(p, UDim2.fromOffset(17 + dx, 7 + dy), UDim2.fromOffset(3.5, 16), col, 1, z)
        local h = _G.UZ_SEL_dot(p, 11, col, z)
        h.Position = UDim2.fromOffset(14.5 + dx, 23.5 + dy)
        _G.UZ_SEL_setLine(_G.UZ_SEL_line(p, col, z), 19 + dx, 8.5 + dy, 26 + dx, 11.5 + dy, 3.5)
        _G.UZ_SEL_setLine(_G.UZ_SEL_line(p, col, z), 26 + dx, 11.5 + dy, 26 + dx, 16 + dy, 3.5)
    end
    nota(-1.6, 1.2, Color3.fromRGB(37, 244, 238), 10)
    nota(1.6, -1.2, Color3.fromRGB(254, 44, 85), 11)
    nota(0, 0, Color3.fromRGB(255, 255, 255), 12)
end

_G.UZ_SEL_iconInstagram = function(p, c)
    _G.UZ_SEL_outline(p, UDim2.fromOffset(6, 6), UDim2.fromOffset(22, 22), c, 2, 7)
    local lens = _G.UZ_SEL_dot(p, 10, c, 10)
    lens.BackgroundTransparency = 1
    lens.Position = UDim2.fromOffset(17, 17)
    _G.UZ_SEL_new("UIStroke", { Thickness = 2, Color = c }, lens)
    local pt = _G.UZ_SEL_dot(p, 3, c, 10)
    pt.Position = UDim2.fromOffset(23.5, 10.5)
end

------------------------------------------------------------------ efectos: chispas y ondas
_G.UZ_SEL_sparkColors = { _G.UZ_SEL_ORANGE, _G.UZ_SEL_ORANGE_LIGHT, _G.UZ_SEL_PURPLE, Color3.fromRGB(255, 255, 255) }

_G.UZ_SEL_burst = function(origin)
    local main = _G.UZ_SEL_main
    local pos = (origin.AbsolutePosition + origin.AbsoluteSize / 2 - main.AbsolutePosition) / math.max(_G.UZ_SEL_winScale.Scale, 0.05)
    local ring = _G.UZ_SEL_new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(pos.X, pos.Y),
        Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1, ZIndex = 40,
    }, main)
    _G.UZ_SEL_corner(ring, UDim.new(1, 0))
    local rs = _G.UZ_SEL_new("UIStroke", { Thickness = 2, Color = _G.UZ_SEL_ORANGE_LIGHT }, ring)
    _G.UZ_SEL_tween(ring, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(96, 96) })
    _G.UZ_SEL_tween(rs, TweenInfo.new(0.5), { Transparency = 1 })
    _G.UZ_SEL_Debris:AddItem(ring, 0.6)
    for _ = 1, 10 do
        local s = math.random(4, 7)
        local p = _G.UZ_SEL_new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(pos.X, pos.Y),
            Size = UDim2.fromOffset(s, s), Rotation = 45, BorderSizePixel = 0, ZIndex = 41,
            BackgroundColor3 = _G.UZ_SEL_sparkColors[math.random(#_G.UZ_SEL_sparkColors)],
        }, main)
        local a, d = math.random() * math.pi * 2, 36 + math.random() * 50
        _G.UZ_SEL_tween(p, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = UDim2.fromOffset(pos.X + math.cos(a) * d, pos.Y + math.sin(a) * d),
            BackgroundTransparency = 1, Rotation = 45 + math.random(-200, 200), Size = UDim2.fromOffset(1, 1),
        })
        _G.UZ_SEL_Debris:AddItem(p, 0.7)
    end
end

------------------------------------------------------------------ botones del menu
_G.UZ_SEL_menuItem = function(parentFrame, order, drawIcon, accent, title, subtitle, callback)
    local btn = _G.UZ_SEL_new("TextButton", {
        LayoutOrder = order, Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = _G.UZ_SEL_CARD,
        BackgroundTransparency = 0.1, AutoButtonColor = false, Text = "", ClipsDescendants = true, ZIndex = 8,
    }, parentFrame)
    _G.UZ_SEL_corner(btn, UDim.new(0, 8))
    local st = _G.UZ_SEL_new("UIStroke", { Thickness = 1, Color = _G.UZ_SEL_CARD_LINE }, btn)
    local sc = _G.UZ_SEL_new("UIScale", { Scale = 0 }, btn)
    local bar = _G.UZ_SEL_new("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(3, 0),
        BackgroundColor3 = accent, BorderSizePixel = 0, ZIndex = 10,
    }, btn)

    local textX = 18
    local boxStroke
    if drawIcon then
        textX = 54
        local box = _G.UZ_SEL_new("Frame", {
            Position = UDim2.fromOffset(9, 9), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = accent,
            BackgroundTransparency = 0.8, BorderSizePixel = 0, ZIndex = 9,
        }, btn)
        _G.UZ_SEL_corner(box, UDim.new(0, 6))
        boxStroke = _G.UZ_SEL_new("UIStroke", { Thickness = 1, Color = accent, Transparency = 0.3 }, box)
        drawIcon(box, accent)
    end

    local tl = _G.UZ_SEL_new("TextLabel", {
        Position = UDim2.fromOffset(textX, 9), Size = UDim2.new(1, -textX - 24, 0, 16), BackgroundTransparency = 1,
        Text = title, Font = _G.UZ_FONT_GOT, TextSize = 16, TextColor3 = _G.UZ_SEL_TEXT,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9,
    }, btn)
    _G.UZ_SEL_new("TextLabel", {
        Position = UDim2.fromOffset(textX, 28), Size = UDim2.new(1, -textX - 24, 0, 14), BackgroundTransparency = 1,
        Text = subtitle, Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = _G.UZ_SEL_GRAY,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9,
    }, btn)

    local shine = _G.UZ_SEL_new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, -30, 0.5, 0), Size = UDim2.fromOffset(26, 100),
        BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.9, BorderSizePixel = 0, Rotation = 20, ZIndex = 9,
    }, btn)

    local chev = _G.UZ_SEL_new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
        Size = UDim2.fromOffset(10, 12), BackgroundTransparency = 1, ZIndex = 10,
    }, btn)
    local c1 = _G.UZ_SEL_line(chev, accent, 10)
    local c2 = _G.UZ_SEL_line(chev, accent, 10)
    _G.UZ_SEL_setLine(c1, 2, 1, 8, 6, 2)
    _G.UZ_SEL_setLine(c2, 8, 6, 2, 11, 2)
    c1.BackgroundTransparency, c2.BackgroundTransparency = 1, 1

    _G.UZ_SEL_hoverable(btn, function()
        _G.UZ_SEL_tween(btn, TweenInfo.new(0.2), { BackgroundColor3 = _G.UZ_SEL_CARD:Lerp(accent, 0.2) })
        _G.UZ_SEL_tween(st, TweenInfo.new(0.2), { Color = accent })
        _G.UZ_SEL_tween(sc, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1.03 })
        _G.UZ_SEL_tween(bar, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(3, 26) })
        _G.UZ_SEL_tween(tl, TweenInfo.new(0.2), { TextColor3 = accent:Lerp(Color3.new(0, 0, 0), 0.25) })
        if boxStroke then _G.UZ_SEL_tween(boxStroke, TweenInfo.new(0.2), { Transparency = 0 }) end
        shine.Position = UDim2.new(0, -30, 0.5, 0)
        _G.UZ_SEL_tween(shine, TweenInfo.new(0.55, Enum.EasingStyle.Quad), { Position = UDim2.new(1, 40, 0.5, 0) })
        chev.Position = UDim2.new(1, -2, 0.5, 0)
        _G.UZ_SEL_tween(chev, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Position = UDim2.new(1, -16, 0.5, 0) })
        _G.UZ_SEL_tween(c1, TweenInfo.new(0.2), { BackgroundTransparency = 0 })
        _G.UZ_SEL_tween(c2, TweenInfo.new(0.2), { BackgroundTransparency = 0 })
    end, function()
        _G.UZ_SEL_tween(btn, TweenInfo.new(0.25), { BackgroundColor3 = _G.UZ_SEL_CARD })
        _G.UZ_SEL_tween(st, TweenInfo.new(0.25), { Color = _G.UZ_SEL_CARD_LINE })
        _G.UZ_SEL_tween(sc, TweenInfo.new(0.2), { Scale = 1 })
        _G.UZ_SEL_tween(bar, TweenInfo.new(0.2), { Size = UDim2.fromOffset(3, 0) })
        _G.UZ_SEL_tween(tl, TweenInfo.new(0.25), { TextColor3 = _G.UZ_SEL_TEXT })
        if boxStroke then _G.UZ_SEL_tween(boxStroke, TweenInfo.new(0.25), { Transparency = 0.3 }) end
        _G.UZ_SEL_tween(c1, TweenInfo.new(0.2), { BackgroundTransparency = 1 })
        _G.UZ_SEL_tween(c2, TweenInfo.new(0.2), { BackgroundTransparency = 1 })
    end)

    btn.Activated:Connect(function()
        _G.UZ_SEL_tween(sc, TweenInfo.new(0.07), { Scale = 0.96 })
        task.delay(0.07, function()
            _G.UZ_SEL_tween(sc, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1.03 })
        end)
        _G.UZ_SEL_burst(btn)
        if callback then task.spawn(callback) end
    end)

    task.delay(0.4 + order * 0.1, function()
        _G.UZ_SEL_tween(sc, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
    end)
    return btn
end

_G.UZ_SEL_elegirGama = function(gamaBaja)
    _G.UZIVERT_GAMA_BAJA = gamaBaja
    _G.UZIVERT_SELECCIONADO = true
    _G.UZQ("[Uzivert] Seleccionado: " .. (gamaBaja and "GAMA BAJA" or "GAMA ALTA"))

    _G.UZ_SEL_tween(_G.UZ_SEL_winScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0 })
    task.wait(0.4)
    if _G.UZ_SEL_hb then _G.UZ_SEL_hb:Disconnect() end
    _G.UZ_SEL_gui:Destroy()
    _G.UZQ("[Uzivert] Iniciando Uzivert Hub " .. (gamaBaja and "GAMA BAJA" or "GAMA ALTA"))
end

------------------------------------------------------------------ pagina INICIO
_G.UZ_SEL_home = _G.UZ_SEL_pages.INICIO

_G.UZ_SEL_new("TextLabel", {
    Position = UDim2.fromOffset(16, 10), Size = UDim2.fromOffset(200, 12), BackgroundTransparency = 1,
    Text = "ELEGÍ TU DISPOSITIVO", Font = _G.UZ_FONT_GOT, TextSize = 12, TextColor3 = _G.UZ_SEL_TEXT,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8,
}, _G.UZ_SEL_home)
_G.UZ_SEL_new("TextLabel", {
    Position = UDim2.new(0, 206, 0, 10), Size = UDim2.fromOffset(60, 12), BackgroundTransparency = 1,
    Text = _G.UZ_SEL_CONFIG.VERSION, Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = _G.UZ_SEL_ORANGE,
    TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 8,
}, _G.UZ_SEL_home)

_G.UZ_SEL_menuList = _G.UZ_SEL_new("Frame", {
    Position = UDim2.fromOffset(16, 28), Size = UDim2.fromOffset(250, 112), BackgroundTransparency = 1, ZIndex = 8,
}, _G.UZ_SEL_home)
_G.UZ_SEL_new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, _G.UZ_SEL_menuList)

_G.UZ_SEL_menuItem(_G.UZ_SEL_menuList, 1, _G.UZ_SEL_iconDesktop, _G.UZ_NVC(62,36,96,47,101,140),
    "GAMA ALTA", "Todas las funciones del hub",
    function()
        task.wait(0.3)
        _G.UZ_SEL_elegirGama(false)
    end)

_G.UZ_SEL_menuItem(_G.UZ_SEL_menuList, 2, _G.UZ_SEL_iconPhone, _G.UZ_SEL_ORANGE,
    "GAMA BAJA", "Solo funciones esenciales",
    function()
        task.wait(0.3)
        _G.UZ_SEL_elegirGama(true)
    end)

-- logo con brillo
_G.UZ_SEL_logo = _G.UZ_SEL_new("TextLabel", {
    Position = UDim2.fromOffset(16, 150), Size = UDim2.fromOffset(250, 44), BackgroundTransparency = 1,
    Text = "UZIVERT HUB", Font = _G.UZ_FONT_GOT, TextSize = 42, TextColor3 = Color3.new(1, 1, 1),
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8,
}, _G.UZ_SEL_home)
_G.UZ_SEL_logoGrad = _G.UZ_SEL_new("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, _G.UZ_NVC(160,36,68,214,58,66)), ColorSequenceKeypoint.new(0.5, _G.UZ_NVC(240,232,244,240,247,255)), ColorSequenceKeypoint.new(1, _G.UZ_NVC(160,36,68,214,58,66)),
    }),
}, _G.UZ_SEL_logo)
_G.UZ_SEL_addUpdater(function(t)
    _G.UZ_SEL_logoGrad.Offset = Vector2.new(math.sin(t * 0.9) * 0.7, 0)
end)

-- pieza central: aura, sellos giratorios, chispas orbitando y nebulosa giratoria
_G.UZ_SEL_showcase = _G.UZ_SEL_new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.77, 0, 0.47, 0),
    Size = UDim2.fromOffset(190, 190), BackgroundTransparency = 1, ZIndex = 6,
}, _G.UZ_SEL_home)

_G.UZ_SEL_aura = {}
for i, sz in ipairs({ 186, 150, 112 }) do
    local c = _G.UZ_SEL_dot(_G.UZ_SEL_showcase, sz, _G.UZ_SEL_ORANGE, 5)
    c.Position = UDim2.fromScale(0.5, 0.5)
    c.BackgroundTransparency = 0.9 - i * 0.012
    _G.UZ_SEL_aura[i] = c
end

_G.UZ_SEL_halo = _G.UZ_SEL_dot(_G.UZ_SEL_showcase, 150, _G.UZ_SEL_ORANGE, 6)
_G.UZ_SEL_halo.Position = UDim2.fromScale(0.5, 0.5)
_G.UZ_SEL_halo.BackgroundTransparency = 0.85
_G.UZ_SEL_new("UIStroke", { Thickness = 1.5, Color = _G.UZ_SEL_ORANGE, Transparency = 0.4 }, _G.UZ_SEL_halo)

_G.UZ_SEL_squares = {}
for i = 1, 2 do
    local sq = _G.UZ_SEL_new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(i == 1 and 140 or 128, i == 1 and 140 or 128),
        BackgroundTransparency = 1, ZIndex = 7,
    }, _G.UZ_SEL_showcase)
    _G.UZ_SEL_new("UIStroke", { Thickness = 1.5, Color = _G.UZ_SEL_ORANGE, Transparency = (i == 1) and 0.1 or 0.35 }, sq)
    if i == 1 then
        for _, p in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
            _G.UZ_SEL_new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(p[1], p[2]), Size = UDim2.fromOffset(5, 5),
                BackgroundColor3 = _G.UZ_SEL_ORANGE_LIGHT, BorderSizePixel = 0, ZIndex = 8,
            }, sq)
        end
    end
    _G.UZ_SEL_squares[i] = sq
end

_G.UZ_SEL_orbiters = {}
for i = 1, 8 do
    local c = _G.UZ_SEL_dot(_G.UZ_SEL_showcase, 3 + (i % 3), (i % 3 == 0) and _G.UZ_SEL_PURPLE or _G.UZ_SEL_ORANGE_LIGHT, 8)
    _G.UZ_SEL_orbiters[i] = {
        f = c, r = 80 + (i % 3) * 7, sp = ((i % 2 == 0) and 1 or -1) * (0.3 + i * 0.06), ph = i * 0.8,
    }
end

_G.UZ_SEL_nebHolder = _G.UZ_SEL_new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(150, 150), BackgroundTransparency = 1, ZIndex = 9,
}, _G.UZ_SEL_showcase)

-- galaxia / nebulosa giratoria: halo de gas + brazos en espiral + polvo de estrellas + nucleo brillante
_G.UZ_SEL_nebScale = _G.UZ_SEL_new("UIScale", { Scale = 1 }, _G.UZ_SEL_nebHolder)

do
    local function layerFrame(z)
        return _G.UZ_SEL_new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = z,
        }, _G.UZ_SEL_nebHolder)
    end
    local function softBlob(parent, size, color, layers, alpha, z)
        local holder = _G.UZ_SEL_new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size),
            BackgroundTransparency = 1, ZIndex = z,
        }, parent)
        for k = 1, layers do
            local d = _G.UZ_SEL_dot(holder, size * (1 - (k - 1) / layers), color, z)
            d.Position = UDim2.fromScale(0.5, 0.5)
            d.BackgroundTransparency = 1 - alpha
        end
        return holder
    end
    local function lerp3(a, b, k)
        return Color3.new(a.R + (b.R - a.R) * k, a.G + (b.G - a.G) * k, a.B + (b.B - a.B) * k)
    end

    -- halo de gas (no gira rapido)
    _G.UZ_SEL_nebGas = layerFrame(9)
    local gas = softBlob(_G.UZ_SEL_nebGas, 150, _G.UZ_NVC(84,28,68,39,88,124), 10, 0.04, 9)
    gas.Position = UDim2.fromScale(0.5, 0.5)
    local gas2 = softBlob(_G.UZ_SEL_nebGas, 96, _G.UZ_NVC(70,40,110,52,114,158), 8, 0.05, 9)
    gas2.Position = UDim2.new(0.5, 14, 0.5, -8)
    local gas3 = softBlob(_G.UZ_SEL_nebGas, 90, _G.UZ_NVC(70,40,110,52,114,158), 8, 0.05, 9)
    gas3.Position = UDim2.new(0.5, -16, 0.5, 10)

    -- brazos: la parte interna gira mas rapido que la externa (efecto de remolino)
    _G.UZ_SEL_nebInner = layerFrame(10)
    _G.UZ_SEL_nebOuter = layerFrame(10)
    local core = _G.UZ_NVC(24,8,28,14,34,48)
    local mid = _G.UZ_NVC(118,28,66,42,110,158)
    local rim = Color3.fromRGB(214, 96, 132)
    for arm = 0, 2 do
        for i = 1, 12 do
            local k = (i - 1) / 11
            local r = 7 + (i - 1) * 5.2
            local jitter = (((i * 37 + arm * 11) % 7) - 3) * 0.05
            local a = (i - 1) * 0.48 + arm * 2.094 + jitter
            local size = 36 - i * 1.7
            local col = (k < 0.5) and lerp3(core, mid, k * 2) or lerp3(mid, (arm == 1) and _G.UZ_NVC(70,40,110,52,114,158) or rim, (k - 0.5) * 2)
            local b = softBlob((i <= 5) and _G.UZ_SEL_nebInner or _G.UZ_SEL_nebOuter, size, col, 4, 0.075, 10)
            b.Position = UDim2.new(0.5, math.cos(a) * r, 0.5, math.sin(a) * r)
        end
    end

    -- polvo de estrellas (gira al reves)
    _G.UZ_SEL_nebDust = layerFrame(11)
    _G.UZ_SEL_nebStars = {}
    for i = 1, 26 do
        local a = math.random() * math.pi * 2
        local r = 10 + math.random() * 60
        local d = _G.UZ_SEL_dot(_G.UZ_SEL_nebDust, 1.5 + (i % 3), Color3.fromRGB(176, 156, 198), 11)
        d.Position = UDim2.new(0.5, math.cos(a) * r, 0.5, math.sin(a) * r)
        _G.UZ_SEL_nebStars[i] = { f = d, ph = math.random() * 6.28, sp = 1 + math.random() * 2.5 }
    end

    -- nucleo brillante
    _G.UZ_SEL_nebCoreGlow = softBlob(_G.UZ_SEL_nebHolder, 74, _G.UZ_NVC(130,40,84,48,112,158), 9, 0.07, 12)
    _G.UZ_SEL_nebCoreGlow.Position = UDim2.fromScale(0.5, 0.5)
    _G.UZ_SEL_nebCoreHot = softBlob(_G.UZ_SEL_nebHolder, 32, Color3.fromRGB(200, 80, 110), 7, 0.14, 13)
    _G.UZ_SEL_nebCoreHot.Position = UDim2.fromScale(0.5, 0.5)
    _G.UZ_SEL_nebCoreScale = _G.UZ_SEL_new("UIScale", { Scale = 1 }, _G.UZ_SEL_nebCoreHot)
end

_G.UZ_SEL_nebAngle, _G.UZ_SEL_nebBoost = 0, 0
_G.UZ_SEL_addUpdater(function(t, dt)
    _G.UZ_SEL_nebBoost = _G.UZ_SEL_nebBoost * math.max(0, 1 - dt * 2.2)
    local sp = 1 + _G.UZ_SEL_nebBoost * 9
    _G.UZ_SEL_nebAngle = _G.UZ_SEL_nebAngle + dt * sp
    local a = _G.UZ_SEL_nebAngle
    _G.UZ_SEL_nebInner.Rotation = (a * 42) % 360
    _G.UZ_SEL_nebOuter.Rotation = (a * 22) % 360
    _G.UZ_SEL_nebDust.Rotation = (-a * 12) % 360
    _G.UZ_SEL_nebGas.Rotation = (a * 6) % 360
    _G.UZ_SEL_nebScale.Scale = 1 + 0.03 * math.sin(t * 1.4) + _G.UZ_SEL_nebBoost * 0.08
    _G.UZ_SEL_nebCoreScale.Scale = 1 + 0.12 * math.sin(t * 2.3)
    for _, s in ipairs(_G.UZ_SEL_nebStars) do
        s.f.BackgroundTransparency = 0.75 - 0.7 * (0.5 + 0.5 * math.sin(t * s.sp + s.ph))
    end
end)

_G.UZ_SEL_addUpdater(function(t, dt)
    _G.UZ_SEL_squares[1].Rotation = (t * 28) % 360
    _G.UZ_SEL_squares[2].Rotation = (-t * 18 + 20) % 360
    for i, c in ipairs(_G.UZ_SEL_aura) do
        c.BackgroundTransparency = (0.9 - i * 0.012) + 0.03 * math.sin(t * (1.2 + i * 0.4) + i)
    end
    _G.UZ_SEL_halo.BackgroundTransparency = 0.85 + 0.05 * math.sin(t * 1.6)
    for _, o in ipairs(_G.UZ_SEL_orbiters) do
        local a = t * o.sp + o.ph
        o.f.Position = UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(math.cos(a) * o.r, math.sin(a) * o.r)
    end
end)

_G.UZ_SEL_playSound = function(id, speed)
    if id == "" then return end
    pcall(function()
        local s = _G.UZ_SEL_new("Sound", { SoundId = id, Volume = 1, PlaybackSpeed = speed or 1 }, _G.UZ_SEL_root)
        s:Play()
        _G.UZ_SEL_Debris:AddItem(s, 4)
    end)
end

_G.UZ_SEL_ripple = function()
    local ring = _G.UZ_SEL_new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(60, 60), BackgroundTransparency = 1, ZIndex = 6,
    }, _G.UZ_SEL_showcase)
    _G.UZ_SEL_corner(ring, UDim.new(1, 0))
    local rs = _G.UZ_SEL_new("UIStroke", { Thickness = 2, Color = _G.UZ_SEL_ORANGE_LIGHT }, ring)
    _G.UZ_SEL_tween(ring, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(200, 200) })
    _G.UZ_SEL_tween(rs, TweenInfo.new(0.7), { Transparency = 1 })
    _G.UZ_SEL_Debris:AddItem(ring, 0.8)
end

_G.UZ_SEL_nebBtn = _G.UZ_SEL_new("TextButton", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 25,
}, _G.UZ_SEL_nebHolder)
_G.UZ_SEL_nebBtn.Activated:Connect(function()
    _G.UZ_SEL_burst(_G.UZ_SEL_nebHolder)
    _G.UZ_SEL_ripple()
    _G.UZ_SEL_nebBoost = 1
end)

------------------------------------------------------------------ pagina REDES
do
    local r = _G.UZ_SEL_pages.REDES
    _G.UZ_SEL_new("TextLabel", {
        Position = UDim2.fromOffset(16, 10), Size = UDim2.fromOffset(200, 12), BackgroundTransparency = 1,
        Text = "MIS REDES", Font = _G.UZ_FONT_GOT, TextSize = 12, TextColor3 = _G.UZ_SEL_TEXT,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8,
    }, r)

    _G.UZ_SEL_redesList = _G.UZ_SEL_new("Frame", {
        Position = UDim2.fromOffset(16, 28), Size = UDim2.fromOffset(250, 112), BackgroundTransparency = 1, ZIndex = 8,
    }, r)
    _G.UZ_SEL_new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, _G.UZ_SEL_redesList)

    _G.UZ_SEL_menuItem(_G.UZ_SEL_redesList, 1, _G.UZ_SEL_iconTikTok, _G.UZ_NVC(28,22,36,27,45,59),
        "TIKTOK", _G.UZ_SEL_CONFIG.TIKTOK,
        function()
            _G.UZ_SEL_copy("https://tiktok.com/" .. _G.UZ_SEL_CONFIG.TIKTOK, "Link de TikTok copiado")
        end)

    _G.UZ_SEL_menuItem(_G.UZ_SEL_redesList, 2, _G.UZ_SEL_iconInstagram, _G.UZ_NVC(120,40,84,50,113,158),
        "INSTAGRAM", _G.UZ_SEL_CONFIG.INSTAGRAM,
        function()
            _G.UZ_SEL_copy("https://instagram.com/" .. _G.UZ_SEL_CONFIG.INSTAGRAM, "Link de Instagram copiado")
        end)

    _G.UZ_SEL_new("TextLabel", {
        Position = UDim2.fromOffset(16, 150), Size = UDim2.fromOffset(250, 20), BackgroundTransparency = 1,
        Text = "Tocá un botón para copiar el link", Font = Enum.Font.Gotham, TextSize = 9,
        TextColor3 = _G.UZ_SEL_GRAY, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8,
    }, r)

    -- adorno a la derecha: esfera navidena que se balancea con destellos
    _G.UZ_SEL_redesDeco = _G.UZ_SEL_new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.77, 0, 0.47, 0),
        Size = UDim2.fromOffset(150, 150), BackgroundTransparency = 1, ZIndex = 6,
    }, r)
    local pivot = _G.UZ_SEL_new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(75, 2),
        Size = UDim2.fromOffset(70, 220), BackgroundTransparency = 1, ZIndex = 7,
    }, _G.UZ_SEL_redesDeco)
    _G.UZ_SEL_solid(pivot, UDim2.fromOffset(34.5, 110), UDim2.fromOffset(1, 44), Color3.fromRGB(230, 220, 190), nil, 7)
    _G.UZ_SEL_solid(pivot, UDim2.fromOffset(28, 152), UDim2.fromOffset(14, 8), Color3.fromRGB(240, 190, 70), 2, 8)
    local ball = _G.UZ_SEL_dot(pivot, 54, Color3.fromRGB(205, 40, 52), 8)
    ball.Position = UDim2.fromOffset(35, 187)
    _G.UZ_SEL_new("UIStroke", { Thickness = 1.5, Color = Color3.fromRGB(255, 120, 120), Transparency = 0.3 }, ball)
    local band = _G.UZ_SEL_solid(ball, UDim2.fromOffset(0, 24), UDim2.fromOffset(54, 6), Color3.fromRGB(240, 190, 70), nil, 9)
    band.BackgroundTransparency = 0.1
    local shine = _G.UZ_SEL_dot(ball, 10, Color3.fromRGB(255, 255, 255), 10)
    shine.Position = UDim2.fromOffset(15, 13)
    shine.BackgroundTransparency = 0.35
    _G.UZ_SEL_redesSparks = {}
    local sp = { {14, 40}, {128, 30}, {118, 112}, {24, 104}, {70, 140} }
    for i, q in ipairs(sp) do
        local d = _G.UZ_SEL_solid(_G.UZ_SEL_redesDeco, UDim2.fromOffset(q[1], q[2]), UDim2.fromOffset(5, 5),
            (i % 2 == 0) and Color3.fromRGB(240, 190, 70) or Color3.fromRGB(255, 255, 255), nil, 7)
        d.Rotation = 45
        _G.UZ_SEL_redesSparks[i] = d
    end
    _G.UZ_SEL_addUpdater(function(t)
        pivot.Rotation = 13 * math.sin(t * 1.5)
        for i, d in ipairs(_G.UZ_SEL_redesSparks) do
            local p = 0.5 + 0.5 * math.sin(t * 2.2 + i * 1.7)
            d.BackgroundTransparency = 1 - p
            d.Size = UDim2.fromOffset(2 + p * 5, 2 + p * 5)
        end
    end)
end

------------------------------------------------------------------ pagina CREADOR
do
    local c = _G.UZ_SEL_pages.CREADOR
    _G.UZ_SEL_credTitle = _G.UZ_SEL_new("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3), Size = UDim2.fromOffset(300, 56),
        BackgroundTransparency = 1, Text = "UZIVERT HUB", Font = _G.UZ_FONT_GOT, TextScaled = true,
        TextColor3 = Color3.new(1, 1, 1), ZIndex = 8,
    }, c)
    _G.UZ_SEL_credGrad = _G.UZ_SEL_new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, _G.UZ_NVC(160,36,68,214,58,66)), ColorSequenceKeypoint.new(0.5, _G.UZ_NVC(240,232,244,240,247,255)), ColorSequenceKeypoint.new(1, _G.UZ_NVC(160,36,68,214,58,66)),
        }),
    }, _G.UZ_SEL_credTitle)

    -- divisor con rombo central
    _G.UZ_SEL_divL = _G.UZ_SEL_solid(c, UDim2.new(0.5, -90, 0.5, -4), UDim2.fromOffset(78, 1), _G.UZ_SEL_ORANGE, nil, 8)
    _G.UZ_SEL_divR = _G.UZ_SEL_solid(c, UDim2.new(0.5, 12, 0.5, -4), UDim2.fromOffset(78, 1), _G.UZ_SEL_ORANGE, nil, 8)
    _G.UZ_SEL_divD = _G.UZ_SEL_new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -3.5), Size = UDim2.fromOffset(8, 8),
        BackgroundColor3 = _G.UZ_SEL_ORANGE, BorderSizePixel = 0, Rotation = 45, ZIndex = 8,
    }, c)

    _G.UZ_SEL_new("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, 14), Size = UDim2.fromOffset(300, 70),
        BackgroundTransparency = 1, RichText = true,
        Text = "Hecho por <b>" .. _G.UZ_SEL_CONFIG.CREATOR_NAME .. "</b>\n\nVersión: " .. _G.UZ_SEL_CONFIG.VERSION,
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = _G.UZ_SEL_GRAY, ZIndex = 8,
    }, c)

    _G.UZ_SEL_addUpdater(function(t)
        _G.UZ_SEL_credGrad.Offset = Vector2.new(math.sin(t * 0.9) * 0.7, 0)
        _G.UZ_SEL_divD.Rotation = 45 + math.sin(t * 1.5) * 20
        _G.UZ_SEL_divD.BackgroundTransparency = 0.1 + 0.3 * (0.5 + 0.5 * math.sin(t * 2.2))
    end)
end

------------------------------------------------------------------ pestanas: logica
_G.UZ_SEL_currentTab = nil
_G.UZ_SEL_tabButtons = {}

_G.UZ_SEL_setTab = function(name)
    if _G.UZ_SEL_currentTab == name then return end
    local prev = _G.UZ_SEL_currentTab
    _G.UZ_SEL_currentTab = name
    local idx = table.find(_G.UZ_SEL_tabNames, name)
    local x = (idx - 1) * _G.UZ_SEL_TAB_W
    _G.UZ_SEL_tween(_G.UZ_SEL_underline, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.fromOffset(x + 15, 50),
    })
    _G.UZ_SEL_tween(_G.UZ_SEL_tabGlow, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.fromOffset(x, 0),
    })
    for n, b in pairs(_G.UZ_SEL_tabButtons) do
        _G.UZ_SEL_tween(b, TweenInfo.new(0.2), { TextColor3 = (n == name) and _G.UZ_SEL_ORANGE or _G.UZ_SEL_GRAY })
    end
    if prev then
        local old = _G.UZ_SEL_pages[prev]
        _G.UZ_SEL_tween(old, TweenInfo.new(0.18, Enum.EasingStyle.Quint), {
            GroupTransparency = 1, Position = UDim2.fromOffset(-24, 0),
        })
        task.delay(0.18, function()
            if _G.UZ_SEL_currentTab ~= prev then old.Visible = false end
        end)
    end
    local new = _G.UZ_SEL_pages[name]
    new.Position = UDim2.fromOffset(24, 0)
    new.GroupTransparency = 1
    new.Visible = true
    _G.UZ_SEL_tween(new, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        GroupTransparency = 0, Position = UDim2.fromOffset(0, 0),
    })
end

for i, name in ipairs(_G.UZ_SEL_tabNames) do
    local b = _G.UZ_SEL_new("TextButton", {
        Position = UDim2.fromOffset((i - 1) * _G.UZ_SEL_TAB_W, 0), Size = UDim2.fromOffset(_G.UZ_SEL_TAB_W, 50),
        BackgroundTransparency = 1, Text = name, Font = _G.UZ_FONT_GOT, TextSize = 13,
        TextColor3 = _G.UZ_SEL_GRAY, ZIndex = 14,
    }, _G.UZ_SEL_tabHolder)
    b.Activated:Connect(function()
        _G.UZ_SEL_setTab(name)
    end)
    _G.UZ_SEL_tabButtons[name] = b
end

-- arrastrar ventana
do
    local dragging, dragStart, startPos
    _G.UZ_SEL_topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = _G.UZ_SEL_root.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    _G.UZ_SEL_Input.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = (input.Position - dragStart) / math.max(_G.UZ_SEL_winScale.Scale, 0.1)
            _G.UZ_SEL_root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

------------------------------------------------------------------ abrir
_G.UZ_SEL_setTab("INICIO")
_G.UZ_SEL_tween(_G.UZ_SEL_winScale, TweenInfo.new(0.7, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = _G.UZ_SEL_fitScale() })

_G.UZ_SEL_cam = workspace.CurrentCamera
if _G.UZ_SEL_cam then
    _G.UZ_SEL_cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        _G.UZ_SEL_winScale.Scale = _G.UZ_SEL_fitScale()
    end)
end

-- esperar a que el usuario elija
while not _G.UZIVERT_SELECCIONADO do
    task.wait(0.1)
end
end

local COLORES = {
    Fondo = _G.UZ_NVC(11,9,15,16,40,64),
    FondoPanel = _G.UZ_NVC(20,16,26,24,56,84),
    Sidebar = _G.UZ_NVC(15,12,20,18,46,72),
    Naranja1 = _G.UZ_NVC(178,28,58,214,58,66),
    Naranja2 = _G.UZ_NVC(214,76,102,242,104,108),
    Naranja3 = _G.UZ_NVC(128,56,84,150,56,66),
    Morado1 = _G.UZ_NVC(44,34,56,34,72,100),
    Morado2 = _G.UZ_NVC(122,76,190,52,176,108),
    Morado3 = _G.UZ_NVC(24,19,32,20,48,72),
    Texto = _G.UZ_NVC(236,228,240,240,247,255),
    Sub = _G.UZ_NVC(158,146,172,160,186,204),
    Rojo = Color3.fromRGB(232, 72, 84),
    Verde = Color3.fromRGB(60, 200, 120),
    Amarillo = _G.UZ_NVC(228,172,62,255,214,100),
    Mantenimiento = Color3.fromRGB(226, 140, 50),
    BindA = _G.UZ_NVC(236,228,240,240,247,255),
    BindB = _G.UZ_NVC(122,76,190,52,176,108),
}

COLORES.FondoPrincipal = COLORES.Fondo
COLORES.FondoSecundario = COLORES.FondoPanel
COLORES.Acento = COLORES.Naranja1
COLORES.AcentoBrillo = COLORES.Naranja2
COLORES.TextoSecundario = COLORES.Sub
COLORES.AzulOscuro = COLORES.Morado3
COLORES.AzulOscuroBorde = COLORES.Naranja1
Lib.COLORES = COLORES


-- Construye la ventana principal. deps = { ScreenGui, CONFIG, VERSION }
function Lib.build(deps)
	local ScreenGui, CONFIG, VERSION = deps.ScreenGui, deps.CONFIG or {}, deps.VERSION or ""
	local COLORES = Lib.COLORES
	local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
	local parent = (gethui and gethui()) or PlayerGui
	local Panel, crearPagina, crearToggle, crearBoton, crearSlider, crearSelector, crearTarjeta
	local Paginas = {}

do
	local LITE = (_G.UZIVERT_GAMA_BAJA == true) -- gama baja: menos efectos
	local UI = {}
	_G.UZ_UI = UI
	UI.visible = false
	UI.abierto = false

	local WIN_W, WIN_H, SIDE_W = 520, 340, 150
	local BACK = Enum.EasingStyle.Back

	local C = {
		bg = _G.UZ_NVC(11,9,15,16,40,64),
		card = _G.UZ_NVC(20,16,26,24,56,84),
		cardHi = _G.UZ_NVC(34,26,44,36,82,112),
		dark = _G.UZ_NVC(15,12,20,18,46,72),
		line = _G.UZ_NVC(58,40,66,56,104,136),
		off = _G.UZ_NVC(78,66,92,84,124,152),
		web = _G.UZ_NVC(96,72,120,71,122,158),
		or1 = COLORES.Naranja1, or2 = COLORES.Naranja2, or3 = COLORES.Naranja3,
		pu1 = COLORES.Morado1, pu2 = COLORES.Morado2, pu3 = COLORES.Morado3,
		text = COLORES.Texto, sub = COLORES.Sub,
		red = COLORES.Rojo, green = COLORES.Verde, yellow = COLORES.Amarillo,
	}

	---------------------------------------------------------------- helpers
	local function N(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		o.Parent = parent
		return o
	end

	local function TW(o, t, goal, style, dir)
		local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), goal)
		tw:Play()
		return tw
	end

	local function corner(p, r)
		return N("UICorner", { CornerRadius = UDim.new(0, r) }, p)
	end

	local function setLine(f, x1, y1, x2, y2, th)
		local dx, dy = x2 - x1, y2 - y1
		f.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), th)
		f.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
		f.Rotation = math.deg(math.atan2(dy, dx))
	end

	local function line(parent, color, z)
		return N("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = z or 1,
		}, parent)
	end

	local function dot(parent, size, color, z)
		local f = N("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = z or 1,
		}, parent)
		corner(f, 999)
		return f
	end

	local function lum(c) return 0.299 * c.R + 0.587 * c.G + 0.114 * c.B end

	local function accentOf(color)
		if not color then return C.pu2 end
		if lum(color) < 0.2 then return C.or1 end
		return color
	end

	local function hoverable(btn, on, off)
		btn.MouseEnter:Connect(on)
		btn.MouseLeave:Connect(off)
		btn.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch then on() end
		end)
		btn.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch then off() end
		end)
	end

	local function ripple(parent, color, z, size)
		local r = dot(parent, 10, color, z or 12)
		r.Position = UDim2.fromScale(0.5, 0.5)
		r.BackgroundTransparency = 0.6
		TW(r, 0.5, { Size = UDim2.fromOffset(size or 260, size or 260), BackgroundTransparency = 1 })
		Debris:AddItem(r, 0.6)
	end

	---------------------------------------------------------------- animador global
	local upAlways, upPanel = {}, {}
	UI.addUpdater = function(fn, always)
		table.insert(always and upAlways or upPanel, fn)
	end
	local T0 = os.clock()
	local acum = 0
	local PASO = 1 / 30
	UI.hb = RunService.Heartbeat:Connect(function(dt)
		acum = acum + dt
		if acum < PASO then return end
		local dtr = acum
		acum = 0
		local t = os.clock() - T0
		for _, fn in ipairs(upAlways) do pcall(fn, t, dtr) end
		if UI.visible then
			for _, fn in ipairs(upPanel) do pcall(fn, t, dtr) end
		end
	end)

	---------------------------------------------------------------- ventana
	Panel = N("Frame", {
		Name = "UzivertPanel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(WIN_W, WIN_H), BackgroundTransparency = 1, Visible = false,
	}, ScreenGui)
	local winScale = N("UIScale", { Scale = 0.9 }, Panel)

	local function fitScale()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		return math.clamp(math.min(vp.X / (WIN_W + 30), vp.Y / (WIN_H + 30)), 0.55, 1.3)
	end
	UI.base = fitScale()

	-- resplandor blanco
	local glows = {}
	local glowDefs = {}   -- sin resplandor: solo borde fino
	for i, d in ipairs(glowDefs) do
		local g = N("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, d[1], 1, d[1]), BackgroundColor3 = Color3.fromRGB(225 + i * 8, 230 + i * 6, 248),
			BackgroundTransparency = d[2], BorderSizePixel = 0, ZIndex = i,
		}, Panel)
		corner(g, d[3])
		glows[i] = { g, d[2] }
	end
	local panelFade = Instance.new("NumberValue")
	panelFade.Value = 0
	local function applyFade()
		local f = panelFade.Value
		for _, g in ipairs(glows) do
			g[1].BackgroundTransparency = g[2] + (1 - g[2]) * f
		end
	end
	if not LITE then
		UI.addUpdater(function(t)
			local f = panelFade.Value
			for i, g in ipairs(glows) do
				local b = g[2] + 0.04 * math.sin(t * (1.1 + i * 0.5) + i)
				g[1].BackgroundTransparency = b + (1 - b) * f
			end
		end)
	end

	local surface = N(LITE and "Frame" or "CanvasGroup", {
		Name = "Surface", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.bg,
		BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 5, ClipsDescendants = true,
	}, Panel)
	corner(surface, 14)
	UI.surface = surface

	-- borde animado
	local border = N("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 30 }, Panel)
	corner(border, 14)
	local bstroke = N("UIStroke", {
		Thickness = 1, Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, border)
	panelFade.Changed:Connect(function()
		applyFade()
		bstroke.Transparency = panelFade.Value
	end)
	local bgrad = N("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, _G.UZ_NVC(176,34,66,214,58,66)), ColorSequenceKeypoint.new(0.5, _G.UZ_NVC(104,58,160,40,150,96)), ColorSequenceKeypoint.new(1, _G.UZ_NVC(176,34,66,214,58,66)),
		}),
	}, bstroke)
	UI.addUpdater(function(t) bgrad.Rotation = _G.UZ_NAV and ((t * 45) % 360) or 45 end)

	-- fondo
	N("UIGradient", {
		Rotation = 35,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, _G.UZ_NVC(30,20,40,30,72,112)), ColorSequenceKeypoint.new(0.7, _G.UZ_NVC(14,11,20,22,70,96)), ColorSequenceKeypoint.new(1, _G.UZ_NVC(8,6,12,20,84,70)),
		}),
	}, N("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.4, BorderSizePixel = 0, ZIndex = 1,
	}, surface))

	---------------------------------------------------------------- decoracion (nebulosa animada)
	-- fondo: nebulosas realistas (nubes de luz en capas) + estrellas con paralaje + estrella fugaz
	do
	    local LOW = LITE
	    local W, H = WIN_W, WIN_H
	    local LAYERS = LOW and 4 or 7

	    local function softBlob(parent, size, color, layers, alpha, z)
	        local holder = N("Frame", {
	            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size),
	            BackgroundTransparency = 1, ZIndex = z,
	        }, parent)
	        for k = 1, layers do
	            local d = dot(holder, size * (1 - (k - 1) / layers), color, z)
	            d.Position = UDim2.fromScale(0.5, 0.5)
	            d.BackgroundTransparency = 1 - alpha
	        end
	        return holder
	    end

	    local defs = {
	        { 0.12, 0.30, 300, 60, 34, 0.11, _G.UZ_NVC(55,26,68,35,74,102), _G.UZ_NVC(74,35,85,44,91,125), _G.UZ_NVC(93,43,99,53,106,144) },
	        { 0.85, 0.22, 260, 50, 40, 0.14, _G.UZ_NVC(74,35,85,44,91,125), _G.UZ_NVC(77,36,86,45,93,126), _G.UZ_NVC(80,39,92,49,99,134) },
	        { 0.50, 0.85, 330, 70, 30, 0.09, _G.UZ_NVC(62,29,71,38,78,106), _G.UZ_NVC(83,39,90,48,97,132), _G.UZ_NVC(99,46,104,56,111,151) },
	        { 0.20, 0.90, 240, 55, 36, 0.16, _G.UZ_NVC(49,24,63,32,69,95), _G.UZ_NVC(71,35,82,44,89,121), _G.UZ_NVC(86,40,93,50,100,136) },
	        { 0.90, 0.80, 280, 45, 38, 0.12, _G.UZ_NVC(65,30,77,39,83,114), _G.UZ_NVC(86,40,96,50,102,140), _G.UZ_NVC(93,44,104,54,111,151) },
	        { 0.55, 0.15, 230, 65, 26, 0.18, _G.UZ_NVC(58,28,71,37,77,106), _G.UZ_NVC(93,43,100,53,107,145), _G.UZ_NVC(68,34,82,43,89,121) },
	        { 0.40, 0.55, 280, 40, 30, 0.10, _G.UZ_NVC(62,29,74,38,80,110), _G.UZ_NVC(69,33,82,42,88,121), _G.UZ_NVC(96,44,101,54,108,147) },
	    }
	    local count = LOW and 2 or 5
	    local clouds = {}
	    for i = 1, count do
	        local d = defs[i]
	        local size = d[3]
	        local box = N("Frame", {
	            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size),
	            BackgroundTransparency = 1, ZIndex = 2,
	        }, surface)
	        local b1 = softBlob(box, size, d[7], LAYERS, 0.04, 2)
	        b1.Position = UDim2.fromScale(0.5, 0.5)
	        local b2 = softBlob(box, size * 0.62, d[8], LAYERS, 0.05, 2)
	        local b3 = softBlob(box, size * 0.5, d[9], LAYERS, 0.05, 2)
	        local b4 = softBlob(box, size * 0.22, _G.UZ_NVC(120,50,90,57,116,158), math.max(LAYERS - 2, 3), 0.06, 2)
	        b4.Position = UDim2.new(0.5, size * 0.05, 0.5, size * 0.02)
	        b2.Position = UDim2.new(0.5, size * 0.2, 0.5, -size * 0.08)
	        b3.Position = UDim2.new(0.5, -size * 0.22, 0.5, size * 0.1)
	        box.Position = UDim2.fromOffset(d[1] * W, d[2] * H)
	        clouds[i] = {
	            f = box, cx = d[1] * W, cy = d[2] * H, ax = d[4], ay = d[5], sp = d[6], ph = i * 1.9,
	            rs = ((i % 2 == 0) and 1 or -1) * (3 + i), b2 = b2, b3 = b3, size = size,
	        }
	    end

	    local stars = {}
	    local layerDefs = LOW and { { 10, 1.5, 6 } } or { { 18, 1, 4 }, { 14, 1.6, 9 }, { 9, 2.4, 16 } }
	    for _, ld in ipairs(layerDefs) do
	        for _ = 1, ld[1] do
	            local f = dot(surface, ld[2], _G.UZ_NVC(190,176,210,200,225,245), 3)
	            local st = { f = f, x = math.random() * W, y = math.random() * H, v = ld[3], ph = math.random() * 6.28, sp = 0.8 + math.random() * 2 }
	            f.Position = UDim2.fromOffset(st.x, st.y)
	            f.BackgroundTransparency = 0.4
	            stars[#stars + 1] = st
	        end
	    end

	    local shot = N("Frame", {
	        AnchorPoint = Vector2.new(1, 0.5), Size = UDim2.fromOffset(80, 2), BackgroundColor3 = _G.UZ_NVC(190,176,210,200,225,245),
	        BorderSizePixel = 0, ZIndex = 3, Visible = false,
	    }, surface)
	    N("UIGradient", {
	        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }),
	    }, shot)
	    local sh = { timer = 3, on = false, x = 0, y = 0, vx = 0, vy = 0, life = 0 }

	    if not LOW then
	        UI.addUpdater(function(t, dt)
	            for _, c in ipairs(clouds) do
	                c.f.Position = UDim2.fromOffset(c.cx + math.sin(t * c.sp + c.ph) * c.ax, c.cy + math.cos(t * c.sp * 0.8 + c.ph * 1.3) * c.ay)
	                c.f.Rotation = (t * c.rs) % 360
	                c.b2.Position = UDim2.new(0.5, math.cos(t * 0.21 + c.ph) * c.size * 0.22, 0.5, math.sin(t * 0.17 + c.ph) * c.size * 0.14)
	                c.b3.Position = UDim2.new(0.5, -math.cos(t * 0.19 + c.ph) * c.size * 0.22, 0.5, -math.sin(t * 0.23 + c.ph) * c.size * 0.14)
	            end
	            for _, st in ipairs(stars) do
	                st.f.Position = UDim2.fromOffset((st.x + t * st.v) % W, st.y)
	                st.f.BackgroundTransparency = 0.8 - 0.75 * (0.5 + 0.5 * math.sin(t * st.sp + st.ph))
	            end
	            if not sh.on then
	                sh.timer = sh.timer - dt
	                if sh.timer <= 0 then
	                    local a = math.rad(15 + math.random() * 25)
	                    local speed = 330 + math.random() * 120
	                    sh.vx, sh.vy = math.cos(a) * speed, math.sin(a) * speed
	                    sh.x, sh.y = math.random() * W * 0.5, math.random() * H * 0.4
	                    sh.life = 0
	                    sh.on = true
	                    shot.Rotation = math.deg(a)
	                    shot.Visible = true
	                end
	            else
	                sh.life = sh.life + dt
	                sh.x = sh.x + sh.vx * dt
	                sh.y = sh.y + sh.vy * dt
	                shot.Position = UDim2.fromOffset(sh.x, sh.y)
	                shot.BackgroundTransparency = math.clamp((sh.life - 0.7) / 0.3, 0, 1)
	                if sh.life > 1 then
	                    sh.on = false
	                    shot.Visible = false
	                    sh.timer = 4 + math.random() * 6
	                end
	            end
	        end)
	    end
	end

	_G.UZ_NAV_DECO(surface, WIN_W, WIN_H, 12, UI.addUpdater, LITE)

	---------------------------------------------------------------- barra lateral
	local side = N("Frame", {
		Size = UDim2.new(0, SIDE_W, 1, 0), BackgroundColor3 = _G.UZ_NVC(16,12,22,18,46,72),
		BackgroundTransparency = 0.2, BorderSizePixel = 0, ZIndex = 6,
	}, surface)
	N("Frame", {
		Position = UDim2.new(1, -1, 0, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = C.or1,
		BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 7,
	}, side)

	-- logo (luna + sellos giratorios)
	local logoBox = N("Frame", { Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(34, 34), BackgroundTransparency = 1, ZIndex = 8 }, side)
	local function sello(sz, col, tr)
		local f = N("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(sz, sz), BackgroundTransparency = 1, ZIndex = 8,
		}, logoBox)
		corner(f, 6)
		N("UIStroke", { Thickness = 1, Color = col, Transparency = tr }, f)
		return f
	end
	local lr1, lr2 = sello(32, C.or1, 0.2), sello(25, C.pu2, 0.4)
	local lMoon = dot(logoBox, 16, _G.UZ_NVC(240,232,244,240,247,255), 9)
	lMoon.Position = UDim2.fromScale(0.5, 0.5)
	local lCut = dot(logoBox, 14, _G.UZ_NVC(17,13,23,18,46,72), 10)
	lCut.Position = UDim2.new(0.5, 5, 0.5, -3)
	UI.addUpdater(function(t)
		lr1.Rotation = (t * 22) % 360
		lr2.Rotation = (-t * 30) % 360
	end)

	local sTitulo = N("TextLabel", {
		Position = UDim2.fromOffset(52, 8), Size = UDim2.fromOffset(94, 28), BackgroundTransparency = 1,
		Text = "Uzivert Hub", Font = _G.UZ_FONT_GOT, TextScaled = true, TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8,
	}, side)
	N("UITextSizeConstraint", { MaxTextSize = 28, MinTextSize = 8 }, sTitulo)
	local sTituloGrad = N("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, _G.UZ_NVC(160,36,68,214,58,66)), ColorSequenceKeypoint.new(0.5, _G.UZ_NVC(240,232,244,240,247,255)), ColorSequenceKeypoint.new(1, _G.UZ_NVC(160,36,68,214,58,66)),
		}),
	}, sTitulo)
	UI.addUpdater(function(t)
		sTituloGrad.Offset = Vector2.new(math.sin(t * 0.9) * 0.7, 0)
	end)
	N("TextLabel", {
		Position = UDim2.fromOffset(52, 37), Size = UDim2.fromOffset(78, 12), BackgroundTransparency = 1,
		Text = VERSION, Font = Enum.Font.GothamBold, TextSize = 7, TextColor3 = C.pu2,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8,
	}, side)
	N("TextLabel", {
		Position = UDim2.fromOffset(14, 54), Size = UDim2.new(1, -20, 0, 14), BackgroundTransparency = 1,
		Text = "By Uzivert 🇵🇾", Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.sub,
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8,
	}, side)
	local sepL = N("Frame", {
		Position = UDim2.fromOffset(12, 78), Size = UDim2.new(1, -24, 0, 1), BackgroundColor3 = C.or1,
		BackgroundTransparency = 0.4, BorderSizePixel = 0, ZIndex = 8,
	}, side)
	N("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }) }, sepL)

	local sideScroll = N("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 86), Size = UDim2.new(1, 0, 1, -86), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 2, ScrollBarImageColor3 = C.or1, ScrollBarImageTransparency = 0.4,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y, Active = true, ZIndex = 7,
	}, side)
	N("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, sideScroll)
	N("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, sideScroll)

	---------------------------------------------------------------- encabezado
	local head = N("Frame", {
		Position = UDim2.fromOffset(SIDE_W, 0), Size = UDim2.new(1, -SIDE_W, 0, 42), BackgroundTransparency = 1, ZIndex = 8,
	}, surface)
	N("Frame", {
		Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.or1,
		BackgroundTransparency = 0.75, BorderSizePixel = 0, ZIndex = 9,
	}, head)
	UI.titulo = N("TextLabel", {
		Position = UDim2.fromOffset(14, 4), Size = UDim2.fromOffset(220, 32), BackgroundTransparency = 1, Text = "",
		Font = _G.UZ_FONT_GOT, TextSize = 30, TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9,
	}, head)
	local tGrad = N("UIGradient", { Color = ColorSequence.new(C.or1, C.or2) }, UI.titulo)
	UI.titleBar = N("Frame", {
		Position = UDim2.fromOffset(16, 35), Size = UDim2.fromOffset(46, 2), BackgroundColor3 = C.or1,
		BorderSizePixel = 0, ZIndex = 9,
	}, head)
	corner(UI.titleBar, 1)
	UI.addUpdater(function(t) tGrad.Offset = Vector2.new(math.sin(t * 1.1) * 0.4, 0) end)

	local function iconButton(x, kind, hover)
		local b = N("TextButton", {
			Position = UDim2.new(1, x, 0, 9), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = C.card,
			BackgroundTransparency = 0.2, Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 10,
		}, head)
		corner(b, 12)
		local st = N("UIStroke", { Color = hover, Thickness = 1, Transparency = 0.55 }, b)
		local ic = N("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, ZIndex = 11,
		}, b)
		if kind == "min" then
			setLine(line(ic, C.text, 11), 1, 6, 11, 6, 2)
		else
			setLine(line(ic, C.text, 11), 1, 1, 11, 11, 2)
			setLine(line(ic, C.text, 11), 11, 1, 1, 11, 2)
		end
		hoverable(b, function()
			TW(b, 0.18, { BackgroundColor3 = hover, BackgroundTransparency = 0.05 })
			TW(st, 0.18, { Transparency = 0 })
			TW(ic, 0.3, { Rotation = 90 }, BACK)
		end, function()
			TW(b, 0.22, { BackgroundColor3 = C.card, BackgroundTransparency = 0.2 })
			TW(st, 0.22, { Transparency = 0.55 })
			TW(ic, 0.3, { Rotation = 0 }, BACK)
		end)
		return b
	end
	local minBtn = iconButton(-62, "min", C.yellow)
	local closeBtn = iconButton(-32, "close", C.red)
	minBtn.Activated:Connect(function() UI.cerrar() end)
	closeBtn.Activated:Connect(function() UI.cerrar() end)

	-- arrastrar desde el encabezado y el logo
	local function makeDrag(handle)
		local dragging, dragStart, startPos
		handle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging, dragStart, startPos = true, input.Position, Panel.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then dragging = false end
				end)
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local d = (input.Position - dragStart) / math.max(winScale.Scale, 0.1)
				Panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end)
	end
	makeDrag(head)
	makeDrag(side)

	local veil = N("Frame", {
		Position = UDim2.fromOffset(SIDE_W + 6, 46), Size = UDim2.new(1, -(SIDE_W + 12), 1, -54),
		BackgroundColor3 = C.bg, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 9,
	}, surface)

	---------------------------------------------------------------- iconos dibujados
	local function rect(parts, box, x, y, w, h, col, r, rot)
		local f = N("Frame", {
			Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = col,
			BorderSizePixel = 0, ZIndex = 10, Rotation = rot or 0,
		}, box)
		if r then corner(f, r) end
		parts[#parts + 1] = { f, "bg" }
		return f
	end
	local function rectF(box, x, y, w, h, col, r)
		local f = N("Frame", {
			Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 11,
		}, box)
		if r and r > 0 then corner(f, r) end
		return f
	end
	local function ring(parts, box, x, y, w, h, col, th, r, rot)
		local f = N("Frame", {
			Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1,
			BorderSizePixel = 0, ZIndex = 10, Rotation = rot or 0,
		}, box)
		if r then corner(f, r) end
		local s = N("UIStroke", { Thickness = th, Color = col }, f)
		parts[#parts + 1] = { s, "stroke" }
		return f
	end
	local function seg(parts, box, x1, y1, x2, y2, col, th)
		local l = line(box, col, 10)
		setLine(l, x1, y1, x2, y2, th)
		parts[#parts + 1] = { l, "bg" }
		return l
	end

	local ICONS = {}
	ICONS.Visual = function(p, b, c)
		ring(p, b, 2, 6, 20, 12, c, 2, 6)
		rect(p, b, 9, 9, 6, 6, c, 3)
	end
	ICONS.Combat = function(p, b, c)
		ring(p, b, 4, 4, 16, 16, c, 2, 8)
		seg(p, b, 12, 1, 12, 7, c, 2); seg(p, b, 12, 17, 12, 23, c, 2)
		seg(p, b, 1, 12, 7, 12, c, 2); seg(p, b, 17, 12, 23, 12, c, 2)
		rect(p, b, 10, 10, 4, 4, c, 2)
	end
	ICONS.Crab = function(p, b, c)
		rect(p, b, 4, 2, 16, 14, c, 7)
		rect(p, b, 8, 13, 8, 7, c, 2)
		rectF(b, 7, 8, 4, 4, C.dark, 2); rectF(b, 13, 8, 4, 4, C.dark, 2)
		rectF(b, 11, 13, 2, 2, C.dark, 1)
		rectF(b, 10, 17, 1, 3, C.dark, 0); rectF(b, 13, 17, 1, 3, C.dark, 0)
	end
	ICONS.Sheriff = ICONS.Combat
	ICONS.Murder = ICONS.Crab
	ICONS.Jugador = function(p, b, c)
		rect(p, b, 10, 8, 4, 9, c, 2)
		seg(p, b, 10, 9, 9, 5, c, 1.5); seg(p, b, 14, 9, 15, 5, c, 1.5)
		for _, s in ipairs({ -1, 1 }) do
			local function x(v) return 12 + s * v end
			seg(p, b, x(1), 10, x(10), 6, c, 2)
			seg(p, b, x(10), 6, x(10), 13, c, 2)
			seg(p, b, x(10), 13, x(6), 11, c, 2)
			seg(p, b, x(6), 11, x(3), 16, c, 2)
			seg(p, b, x(3), 16, x(1), 12, c, 2)
		end
	end
	ICONS.Fling = function(p, b, c)
		ring(p, b, 2, 2, 20, 20, c, 2, 10)
		ring(p, b, 6, 6, 12, 12, c, 2, 6)
		rect(p, b, 10, 10, 4, 4, c, 2)
	end
	ICONS.Anims = function(p, b, c)
		ring(p, b, 3, 5, 18, 14, c, 2, 3)
		rect(p, b, 9, 9, 6, 6, c, 1, 45)
		seg(p, b, 6, 5, 6, 19, c, 1)
		seg(p, b, 18, 5, 18, 19, c, 1)
	end
	ICONS.Premium = function(p, b, c)
		-- gema: corona, cintura y punta con facetas
		local P = { {5, 9, 8.5, 4}, {8.5, 4, 15.5, 4}, {15.5, 4, 19, 9}, {19, 9, 12, 20}, {12, 20, 5, 9}, {5, 9, 19, 9},
			{8.5, 4, 10, 9}, {15.5, 4, 14, 9}, {10, 9, 12, 20}, {14, 9, 12, 20} }
		for _, q in ipairs(P) do seg(p, b, q[1], q[2], q[3], q[4], c, 1.6) end
	end
	ICONS.Clutchs = function(p, b, c)
		rect(p, b, 6, 10, 12, 12, c, 6)
		rect(p, b, 8, 2, 8, 8, c, 1, 45)
		rectF(b, 10, 14, 4, 6, C.dark, 2)
	end
	ICONS.Utilidades = function(p, b, c)
		ring(p, b, 5, 5, 14, 14, c, 2.5, 7)
		rect(p, b, 10, 1, 4, 4, c, 1); rect(p, b, 10, 19, 4, 4, c, 1)
		rect(p, b, 1, 10, 4, 4, c, 1); rect(p, b, 19, 10, 4, 4, c, 1)
		rect(p, b, 10, 10, 4, 4, c, 2)
	end
	ICONS.Apariencia = function(p, b, c)
		ring(p, b, 2, 3, 20, 18, c, 2, 9)
		rect(p, b, 6, 8, 3, 3, c, 2); rect(p, b, 11, 6, 3, 3, c, 2)
		rect(p, b, 15, 9, 3, 3, c, 2); rect(p, b, 8, 13, 3, 3, c, 2)
	end
	ICONS.Proteccion = function(p, b, c)
		-- escudo relleno y simetrico: cuerpo redondeado + punta en rombo, con tilde en el color del fondo
		rect(p, b, 4, 2, 16, 12, c, 4)
		rect(p, b, 6.35, 7.35, 11.3, 11.3, c, 2, 45)
		local function tilde(cx, cy, w, h, rot)
			local f = rect(p, b, cx - w / 2, cy - h / 2, w, h, C.dark, w / 2, rot)
			p[#p] = nil
			f.ZIndex = 11
		end
		tilde(9.6, 11.6, 2.2, 4.6, -45)
		tilde(13.9, 10.4, 2.2, 8.4, 45)
	end
	ICONS.Info = function(p, b, c)
		ring(p, b, 2, 2, 20, 20, c, 2, 10)
		rect(p, b, 11, 10, 2, 8, c, 1); rect(p, b, 11, 6, 2, 2, c, 1)
	end
	ICONS.Update = function(p, b, c)
		ring(p, b, 5, 3, 14, 18, c, 2, 3)
		seg(p, b, 8, 8, 16, 8, c, 2); seg(p, b, 8, 12, 16, 12, c, 2); seg(p, b, 8, 16, 13, 16, c, 2)
	end
	ICONS.Avisos = function(p, b, c)
		ring(p, b, 4, 4, 16, 16, c, 2, 2, 45)
		rect(p, b, 11, 8, 2, 6, c, 1); rect(p, b, 11, 16, 2, 2, c, 1)
	end
	ICONS.Creador = function(p, b, c)
		rect(p, b, 4, 16, 16, 4, c, 1)
		seg(p, b, 4, 16, 3, 7, c, 2); seg(p, b, 3, 7, 9, 12, c, 2)
		seg(p, b, 9, 12, 12, 5, c, 2); seg(p, b, 12, 5, 15, 12, c, 2)
		seg(p, b, 15, 12, 21, 7, c, 2); seg(p, b, 21, 7, 20, 16, c, 2)
	end
ICONS.AutoFarm = function(p, b, c)
    -- Bolsa de monedas
    ring(p, b, 3, 9, 18, 14, c, 2, 7)
    seg(p, b, 8, 9, 16, 9, c, 1.5)
    rect(p, b, 11, 4, 2, 6, c, 1)
    rect(p, b, 9, 2, 6, 3, c, 1)
    -- Moneda con $
    ring(p, b, 9, 12, 6, 6, c, 1, 3)
    seg(p, b, 12, 13, 12, 17, c, 1)
    seg(p, b, 10, 14, 14, 14, c, 1)
end
	UI.icon = function(name, box, col)
		local parts = {}
		local fn = ICONS[name]
		if fn then
			fn(parts, box, col)
		else
			ring(parts, box, 4, 4, 16, 16, col, 2, 8)
			rect(parts, box, 10, 10, 4, 4, col, 2)
		end
		return parts
	end
	UI.recolor = function(parts, color)
		for _, p in ipairs(parts) do
			if p[2] == "stroke" then TW(p[1], 0.2, { Color = color })
			elseif p[2] == "img" then TW(p[1], 0.2, { ImageColor3 = color })
			else TW(p[1], 0.2, { BackgroundColor3 = color }) end
		end
	end

	---------------------------------------------------------------- boton flotante (orbe)
	local orb = N("TextButton", {
		Name = "UzivertOrb", Size = UDim2.fromOffset(60, 60), Position = UDim2.new(0, 30, 0.5, -30),
		BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 50,
	}, ScreenGui)
	local orbScale = N("UIScale", { Scale = 1 }, orb)
	local orbGlow = dot(orb, 90, _G.UZ_NVC(178,28,58,214,58,66), 1)
	orbGlow.Position = UDim2.fromScale(0.5, 0.5)
	orbGlow.BackgroundTransparency = 0.85
	local orbRing = N("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(58, 58),
		BackgroundTransparency = 1, ZIndex = 2,
	}, orb)
	corner(orbRing, 29)
	local orbStroke = N("UIStroke", { Thickness = 1.5, Color = Color3.new(1, 1, 1) }, orbRing)
	local orbRingGrad = N("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, _G.UZ_NVC(190,40,72,224,66,76)), ColorSequenceKeypoint.new(0.5, _G.UZ_NVC(122,76,190,52,176,108)), ColorSequenceKeypoint.new(1, _G.UZ_NVC(190,40,72,224,66,76)),
		}),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.55, 0.65), NumberSequenceKeypoint.new(1, 0) }),
	}, orbStroke)
	local orbCoreColor = _G.UZ_NVC(10,8,14,12,34,52)
	local orbCore = dot(orb, 50, orbCoreColor, 3)
	orbCore.Position = UDim2.fromScale(0.5, 0.5)
	local function orbSq(sz, col, tr)
		local f = N("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(sz, sz),
			BackgroundTransparency = 1, ZIndex = 4,
		}, orb)
		corner(f, 4)
		N("UIStroke", { Thickness = 1.2, Color = col, Transparency = tr }, f)
		return f
	end
	local orbSq1, orbSq2 = orbSq(36, _G.UZ_NVC(178,28,58,214,58,66), 0.15), orbSq(30, _G.UZ_NVC(122,76,190,52,176,108), 0.35)
	local orbMoon = dot(orb, 22, _G.UZ_NVC(240,232,244,240,247,255), 5)
	orbMoon.Position = UDim2.new(0.5, -2, 0.5, 0)
	local orbCut = dot(orb, 19, orbCoreColor, 6)
	orbCut.Position = UDim2.new(0.5, 3, 0.5, -3)
	local orbiters = {}
	for i = 1, 3 do
		local d = dot(orb, 3 + (i % 2), (i % 2 == 0) and _G.UZ_NVC(240,232,244,240,247,255) or _G.UZ_NVC(214,76,102,242,104,108), 7)
		orbiters[i] = { f = d, r = 29, sp = (i % 2 == 0 and 1 or -1) * (0.9 + i * 0.35), ph = i * 2.1 }
	end
	UI.addUpdater(function(t)
		orbGlow.BackgroundTransparency = (UI.abierto and 0.92 or 0.84) + 0.04 * math.sin(t * 2)
		orbRingGrad.Rotation = (t * 90) % 360
		orbSq1.Rotation = (t * 24) % 360
		orbSq2.Rotation = (-t * 16) % 360
		for _, o in ipairs(orbiters) do
			local a = t * o.sp + o.ph
			o.f.Position = UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(math.cos(a) * o.r, math.sin(a) * o.r)
		end
	end, true)

	do
		local dragging, moved, dragStart, startPos, dragInput = false, false, nil, nil, nil
		orb.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging, moved = true, false
  dragStart, startPos = input.Position, orb.Position
  dragInput = input
				TW(orbScale, 0.12, { Scale = 0.9 })
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
						TW(orbScale, 0.25, { Scale = 1 }, BACK)
						if not moved then
    ripple(orb, Color3.new(1, 1, 1), 8, 120)
    UI.abrir()
end
dragInput = nil
					end
				end)
			end
		end)
	UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        if moved or d.Magnitude > 8 then
            moved = true
            orb.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end
end)
end
	---------------------------------------------------------------- abrir / cerrar
	local function setFade(v)
		if surface:IsA("CanvasGroup") then surface.GroupTransparency = v end
	end
	UI.abrir = function()
		if UI.abierto then return end
		UI.abierto = true
		UI.visible = true
		if _G.AIM_BTN then _G.AIM_BTN.Visible = false end
if _G.UZ_INV_BTN then _G.UZ_INV_BTN.Visible = false end
if _G.UZ_TF_BTN then _G.UZ_TF_BTN.Visible = false end
if _G.UZ_PB_BTN then _G.UZ_PB_BTN.Visible = false end
if _G.UZIVERT_STP_BINDABLE then _G.UZIVERT_STP_BINDABLE.Visible = false end
if BotonShoot then BotonShoot.Visible = false end
if _G.UZIVERT_AA_DD1 then _G.UZIVERT_AA_DD1.Visible = false end
		Panel.Visible = true
		winScale.Scale = UI.base * 0.9
		panelFade.Value = 1
		TW(panelFade, 0.35, { Value = 0 })
		setFade(1)
		if surface:IsA("CanvasGroup") then TW(surface, 0.35, { GroupTransparency = 0 }) end
		TW(winScale, 0.45, { Scale = UI.base }, BACK)
		TW(orbScale, 0.2, { Scale = 0 })
		task.delay(0.2, function() if UI.abierto then orb.Visible = false end end)
	end
	UI.cerrar = function()
		if not UI.abierto then return end
		UI.abierto = false
		if _G.AIM_BTN then _G.AIM_BTN.Visible = true end
if _G.UZ_INV_BTN then _G.UZ_INV_BTN.Visible = true end
if _G.UZ_TF_BTN then _G.UZ_TF_BTN.Visible = true end
if _G.UZ_PB_BTN then _G.UZ_PB_BTN.Visible = true end
if _G.UZIVERT_STP_BINDABLE then _G.UZIVERT_STP_BINDABLE.Visible = true end
if BotonShoot then BotonShoot.Visible = CONFIG.ShootMostrar ~= false end
if _G.UZIVERT_AA_DD1 then _G.UZIVERT_AA_DD1.Visible = true end
		orb.Visible = true
		orbScale.Scale = 0
		TW(orbScale, 0.4, { Scale = 1 }, BACK)
		if surface:IsA("CanvasGroup") then TW(surface, 0.2, { GroupTransparency = 1 }) end
		TW(panelFade, 0.2, { Value = 1 })
		TW(winScale, 0.22, { Scale = UI.base * 0.9 })
		task.delay(0.24, function()
			if not UI.abierto then
				Panel.Visible = false
				UI.visible = false
			end
		end)
	end
	do
		local cam = workspace.CurrentCamera
		if cam then
			cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				UI.base = fitScale()
				if UI.abierto then winScale.Scale = UI.base end
			end)
		end
	end

	---------------------------------------------------------------- paginas (pestanas)
	UI.mostrar = function(entry, instant)
		local prev = UI.actual
		if prev == entry then return end
		UI.actual = entry
		if prev then
			prev[2].Visible = false
			TW(prev[1], 0.2, { BackgroundTransparency = 0.6 })
			TW(prev.st, 0.2, { Transparency = 0.8 })
			TW(prev.bar, 0.2, { Size = UDim2.fromOffset(3, 0) })
			TW(prev[3], 0.2, { TextColor3 = C.sub })
			UI.recolor(prev[4], C.sub)
		end
		TW(entry[1], 0.25, { BackgroundTransparency = 0.3 })
		TW(entry.st, 0.25, { Transparency = 0.3 })
		TW(entry.bar, 0.35, { Size = UDim2.fromOffset(3, 18) }, BACK)
		TW(entry[3], 0.25, { TextColor3 = C.text })
		UI.recolor(entry[4], C.or2)
		entry[2].Visible = true
		UI.titulo.Text = string.upper(entry.nombre)
		if instant then
			entry[2].Position = UDim2.fromOffset(SIDE_W + 6, 46)
		else
			entry[2].Position = UDim2.fromOffset(SIDE_W + 28, 46)
			TW(entry[2], 0.38, { Position = UDim2.fromOffset(SIDE_W + 6, 46) })
			veil.BackgroundTransparency = 0.3
			TW(veil, 0.32, { BackgroundTransparency = 1 })
			UI.titulo.Position = UDim2.fromOffset(14, 14)
			UI.titulo.TextTransparency = 1
			TW(UI.titulo, 0.35, { Position = UDim2.fromOffset(14, 4), TextTransparency = 0 })
			UI.titleBar.Size = UDim2.fromOffset(0, 2)
			TW(UI.titleBar, 0.5, { Size = UDim2.fromOffset(46, 2) })
		end
	end

	---------------------------------------------------------------- iconos de pestanas (libreria publica Lucide; respaldo: el icono dibujado)
	do
	local LUCIDE_PESTANA = {
		Visual = "eye", Combat = "crosshair", Crab = "sparkles", Sheriff = "crosshair", Murder = "skull", Jugador = "user", Clutchs = "bomb", AutoFarm = "coins",
		Info = "info", Update = "refresh-cw", Avisos = "bell", Creador = "code-xml", Fling = "wind", Anims = "person-standing",
		Utilidades = "wrench", Apariencia = "palette", Proteccion = "shield", Premium = "gem", Exclusiva = "star", Extras = "package",
	}
	local lucideLib, lucideCola, lucideCargando = nil, {}, false
	local function lucideAplicar(img, name)
		if not lucideLib then return false end
		local ok, d = pcall(function() return lucideLib.Icon(name) end)
		if not (ok and type(d) == "table" and d[1]) then return false end
		img.Image = d[1]
		local r = d[2]
		if type(r) == "table" and r.ImageRectPosition then
			img.ImageRectOffset = r.ImageRectPosition
			img.ImageRectSize = r.ImageRectSize
		end
		return true
	end
	local function lucideCargar()
		if lucideLib or lucideCargando then return end
		lucideCargando = true
		task.spawn(function()
			local ruta = "lxry Vertix/Iconos.lua"
			local function intenta(code)
				local ok, res = pcall(function() return loadstring(code)() end)
				if ok and type(res) == "table" and type(res.Icon) == "function" then return res end
			end
			local lib
			pcall(function() if isfile and isfile(ruta) then lib = intenta(readfile(ruta)) end end)
			if not lib then
				for _, u in ipairs({ "https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua", "https://raw.githubusercontent.com/Footagesus/Icons/main/Main.lua" }) do
					local ok, code = pcall(function() return game:HttpGet(u) end)
					if ok and code then
						lib = intenta(code)
						if lib then
							pcall(function()
								if makefolder and isfolder and not isfolder("lxry Vertix") then makefolder("lxry Vertix") end
								if writefile then writefile(ruta, code) end
							end)
							break
						end
					end
				end
			end
			if lib then
				pcall(function() if lib.SetIconsType then lib.SetIconsType("lucide") end end)
				lucideLib = lib
				for _, it in ipairs(lucideCola) do
					if it.img.Parent and lucideAplicar(it.img, it.name) then
						it.img.Visible = true
						for _, h in ipairs(it.box:GetChildren()) do
							if h ~= it.img and h:IsA("GuiObject") then h.Visible = false end
						end
					end
				end
			end
			lucideCola = {}
		end)
	end
	UI.lucidePoner = function(box, parts, clave, col)
		local nombre = LUCIDE_PESTANA[clave]
		if not nombre then return end
		local img = N("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, ImageColor3 = col, Visible = false, ZIndex = 10 }, box)
		parts[#parts + 1] = { img, "img" }
		if lucideAplicar(img, nombre) then
			img.Visible = true
			for _, h in ipairs(box:GetChildren()) do if h ~= img and h:IsA("GuiObject") then h.Visible = false end end
		else
			lucideCola[#lucideCola + 1] = { img = img, name = nombre, box = box }
			lucideCargar()
		end
	end
	end

	crearPagina = function(nombre, icono, orden)
		local btn = N("TextButton", {
			Size = UDim2.new(1, 0, 0, 32), LayoutOrder = orden, BackgroundColor3 = C.card, BackgroundTransparency = 0.6,
			Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 8, ClipsDescendants = true,
		}, sideScroll)
		btn:SetAttribute("UZ", true)
		corner(btn, 8)
		local st = N("UIStroke", { Color = C.or1, Thickness = 1, Transparency = 0.8 }, btn)
		local bar = N("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(3, 0),
			BackgroundColor3 = C.or1, BorderSizePixel = 0, ZIndex = 10,
		}, btn)
		corner(bar, 2)
		local box = N("Frame", { Position = UDim2.fromOffset(8, 4), Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1, ZIndex = 9 }, btn)
		local parts = UI.icon(icono, box, C.sub)
		UI.lucidePoner(box, parts, icono, C.sub)
		local texto = N("TextLabel", {
			Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -42, 1, 0), BackgroundTransparency = 1,
			Text = nombre, TextColor3 = C.sub, Font = _G.UZ_FONT_GOT, TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9,
		}, btn)

		local pagina = N("ScrollingFrame", {
			Name = "Pagina_" .. nombre, Position = UDim2.fromOffset(SIDE_W + 6, 46), Size = UDim2.new(1, -(SIDE_W + 12), 1, -54),
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.or1,
			ScrollBarImageTransparency = 0.3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y, ScrollingEnabled = true, Active = true, ClipsDescendants = true,
			ElasticBehavior = Enum.ElasticBehavior.WhenScrollable, Visible = false, ZIndex = 6,
		}, surface)
		N("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, pagina)
		N("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 40), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 8) }, pagina)

		local entry = { btn, pagina, texto, parts, bar = bar, st = st, nombre = nombre }
		table.insert(Paginas, entry)

		hoverable(btn, function()
			if UI.actual ~= entry then
				TW(btn, 0.15, { BackgroundTransparency = 0.45 })
				TW(st, 0.15, { Transparency = 0.5 })
			end
		end, function()
			if UI.actual ~= entry then
				TW(btn, 0.2, { BackgroundTransparency = 0.6 })
				TW(st, 0.2, { Transparency = 0.8 })
			end
		end)
		btn.Activated:Connect(function()
			ripple(btn, C.or2, 11, 120)
			UI.mostrar(entry)
		end)
		if #Paginas == 1 then UI.mostrar(entry, true) end
		return pagina
	end

	---------------------------------------------------------------- toggle
	crearToggle = function(padre, texto, estadoInicial, callback)
		local estado = estadoInicial and true or false
		local frame = N("Frame", {
			Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.card, BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 7,
		}, padre)
		frame:SetAttribute("UZ", true)
		corner(frame, 9)
		local st = N("UIStroke", { Color = C.line, Thickness = 1, Transparency = 0.3 }, frame)
		local bar = N("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(3, estado and 20 or 8),
			BackgroundColor3 = C.or1, BackgroundTransparency = estado and 0 or 0.6, BorderSizePixel = 0, ZIndex = 8,
		}, frame)
		corner(bar, 2)
		local label = N("TextLabel", {
			Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -86, 1, 0), BackgroundTransparency = 1, Text = texto,
			TextColor3 = estado and C.text or C.sub, Font = Enum.Font.GothamMedium, TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 8,
		}, frame)
		local sw = N("Frame", {
			Position = UDim2.new(1, -58, 0.5, -11), Size = UDim2.fromOffset(46, 22),
			BackgroundColor3 = estado and C.or1 or C.off, BorderSizePixel = 0, ZIndex = 9,
		}, frame)
		corner(sw, 11)
		local swSt = N("UIStroke", { Color = C.or2, Thickness = 1, Transparency = estado and 0.4 or 1 }, sw)
		local knob = dot(sw, 16, Color3.new(1, 1, 1), 10)
		knob.Position = estado and UDim2.new(1, -12, 0.5, 0) or UDim2.new(0, 12, 0.5, 0)
		local hit = N("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 11 }, frame)

		local function aplicarVisual(v)
			estado = v
			TW(knob, 0.3, { Position = estado and UDim2.new(1, -12, 0.5, 0) or UDim2.new(0, 12, 0.5, 0) }, BACK)
			knob.Size = UDim2.fromOffset(22, 14)
			TW(knob, 0.3, { Size = UDim2.fromOffset(16, 16) }, BACK)
			TW(sw, 0.25, { BackgroundColor3 = estado and C.or1 or C.off })
			TW(swSt, 0.25, { Transparency = estado and 0.4 or 1 })
			TW(bar, 0.3, { Size = UDim2.fromOffset(3, estado and 20 or 8), BackgroundTransparency = estado and 0 or 0.6 }, BACK)
			TW(label, 0.25, { TextColor3 = estado and C.text or C.sub })
			ripple(sw, estado and C.or2 or C.pu2, 12, 70)
		end
		hit.Activated:Connect(function()
			aplicarVisual(not estado)
			callback(estado)
		end)
		_G.UZ_TOGGLE_SET = _G.UZ_TOGGLE_SET or {}
		_G.UZ_TOGGLE_SET[texto] = function(v)
			v = v and true or false
			if v ~= estado and frame.Parent then aplicarVisual(v) end
		end
		hoverable(hit, function()
			TW(st, 0.15, { Color = C.or1 })
			TW(frame, 0.15, { BackgroundTransparency = 0.2 })
		end, function()
			TW(st, 0.2, { Color = C.line })
			TW(frame, 0.2, { BackgroundTransparency = 0.35 })
		end)
		return frame
	end

	---------------------------------------------------------------- boton
	crearBoton = function(padre, texto, callback, color)
		local accent = accentOf(color)
		local btn = N("TextButton", {
			Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.card, BackgroundTransparency = 0.25, Text = "",
			AutoButtonColor = false, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 7,
		}, padre)
		btn:SetAttribute("UZ", true)
		corner(btn, 9)
		local st = N("UIStroke", { Thickness = 1, Color = Color3.new(1, 1, 1), Transparency = 0.3 }, btn)
		local sg = N("UIGradient", { Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, accent),
    ColorSequenceKeypoint.new(0.5, C.pu2),
    ColorSequenceKeypoint.new(1, accent),
}) }, st)
		local fill = N("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = accent, BorderSizePixel = 0, ZIndex = 7 }, btn)
		N("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.72), NumberSequenceKeypoint.new(1, 0.95) }) }, fill)
		local bar = N("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(3, 16),
			BackgroundColor3 = accent, BorderSizePixel = 0, ZIndex = 9,
		}, btn)
		corner(bar, 2)
		local lblBtn = N("TextLabel", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = texto, TextColor3 = Color3.new(1, 1, 1),
			Font = _G.UZ_FONT_GOT, TextSize = 16, ZIndex = 10,
		}, btn)
		N("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(238, 48, 68), Color3.fromRGB(150, 14, 34)) }, lblBtn)
		local shine = N("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, -30, 0.5, 0), Size = UDim2.fromOffset(24, 90),
			BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.9, BorderSizePixel = 0, Rotation = 20, ZIndex = 9,
		}, btn)
		local sc = N("UIScale", { Scale = 1 }, btn)
		sg.Rotation = 45
		hoverable(btn, function()
			TW(btn, 0.2, { BackgroundColor3 = C.cardHi })
			TW(sc, 0.2, { Scale = 1.015 }, BACK)
			TW(bar, 0.25, { Size = UDim2.fromOffset(3, 26) }, BACK)
			shine.Position = UDim2.new(0, -30, 0.5, 0)
			TW(shine, 0.55, { Position = UDim2.new(1, 40, 0.5, 0) }, Enum.EasingStyle.Quad)
		end, function()
			TW(btn, 0.25, { BackgroundColor3 = C.card })
			TW(sc, 0.2, { Scale = 1 })
			TW(bar, 0.2, { Size = UDim2.fromOffset(3, 16) })
		end)
		btn.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				TW(sc, 0.08, { Scale = 0.97 })
			end
		end)
		btn.Activated:Connect(function()
			TW(sc, 0.25, { Scale = 1.015 }, BACK)
			ripple(btn, accent, 8, 300)
			callback()
		end)
		return btn
	end

	---------------------------------------------------------------- slider
	UserInputService.InputChanged:Connect(function(input)
	if UI.sliderDragHandlers then
		for _, fn in ipairs(UI.sliderDragHandlers) do
			pcall(fn, input)
		end
	end
	if UI.drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		UI.drag(input.Position.X)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if UI.sliderDragEndHandlers then
		for _, fn in ipairs(UI.sliderDragEndHandlers) do
			pcall(fn, input)
		end
	end
	if UI.drag and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		UI.drag = nil
		if UI.dragEnd then
			UI.dragEnd()
			UI.dragEnd = nil
		end
	end
end)

	crearSlider = function(padre, texto, min, max, inicial, callback)
		padre = padre or Instance.new("Frame") -- gama baja: la pagina puede no existir
		local range = math.max(max - min, 1)
		local frame = N("Frame", {
			Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = C.card, BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 7,
		}, padre)
		frame:SetAttribute("UZ", true)
		corner(frame, 9)
		local st = N("UIStroke", { Color = C.line, Thickness = 1, Transparency = 0.3 }, frame)
		N("TextLabel", {
			Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -84, 0, 18), BackgroundTransparency = 1, Text = texto,
			TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8,
		}, frame)
		local pill = N("Frame", {
			Position = UDim2.new(1, -66, 0, 6), Size = UDim2.fromOffset(54, 18), BackgroundColor3 = C.or1,
			BackgroundTransparency = 0.82, BorderSizePixel = 0, ZIndex = 8,
		}, frame)
		corner(pill, 9)
		N("UIStroke", { Color = C.or1, Thickness = 1, Transparency = 0.5 }, pill)
		local valLbl = N("TextLabel", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = tostring(inicial), TextColor3 = C.or2,
			Font = Enum.Font.GothamBold, TextSize = 11, ZIndex = 9,
		}, pill)

		local frac0 = math.clamp((inicial - min) / range, 0, 1)
		local track = N("Frame", {
			Position = UDim2.new(0, 12, 0, 36), Size = UDim2.new(1, -24, 0, 6), BackgroundColor3 = C.off, BorderSizePixel = 0, ZIndex = 8,
		}, frame)
		corner(track, 3)
		local fill = N("Frame", {
			Size = UDim2.fromScale(frac0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 9,
		}, track)
		corner(fill, 3)
		N("UIGradient", { Color = ColorSequence.new(C.or3, C.or2) }, fill)
		local knob = dot(track, 16, Color3.new(1, 1, 1), 11)
		knob.Position = UDim2.new(frac0, 0, 0.5, 0)
		local kst = N("UIStroke", { Thickness = 2, Color = C.or1 }, knob)
		local tip = N("Frame", {
			AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(frac0, 0, 0, -8), Size = UDim2.fromOffset(38, 18),
			BackgroundColor3 = C.or1, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 12,
		}, track)
		corner(tip, 6)
		local tipLbl = N("TextLabel", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = tostring(inicial), TextColor3 = C.bg,
			Font = Enum.Font.GothamBold, TextSize = 10, TextTransparency = 1, ZIndex = 13,
		}, tip)
		local hit = N("TextButton", {
			Position = UDim2.new(0, 6, 0, 26), Size = UDim2.new(1, -12, 0, 26), BackgroundTransparency = 1, Text = "", ZIndex = 14,
		}, frame)

		local valor = inicial
		_G.UZ_SLIDERS = _G.UZ_SLIDERS or {}
		_G.UZ_SLIDERS_BY = _G.UZ_SLIDERS_BY or {}   -- por pagina: Shoot y Knife tienen sliders con el mismo nombre
		_G.UZ_SLIDERS_BY[padre] = _G.UZ_SLIDERS_BY[padre] or {}
		local function uzMover(v)          -- mueve el slider visualmente (lo usa Auto Config)
			v = math.clamp(math.floor(v + 0.5), min, max)
			valor = v
			local f = (v - min) / range
			fill.Size = UDim2.fromScale(f, 1)
			knob.Position = UDim2.new(f, 0, 0.5, 0)
			tip.Position = UDim2.new(f, 0, 0, -8)
			valLbl.Text = tostring(v)
			tipLbl.Text = tostring(v)
		end
		_G.UZ_SLIDERS[texto] = uzMover
		_G.UZ_SLIDERS_BY[padre][texto] = uzMover
		local function setFromX(x)
			local posX = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
			local nv = math.floor(min + (max - min) * posX)
			fill.Size = UDim2.fromScale(posX, 1)
			knob.Position = UDim2.new(posX, 0, 0.5, 0)
			tip.Position = UDim2.new(posX, 0, 0, -8)
			if nv ~= valor then
				valor = nv
				valLbl.Text = tostring(nv)
				tipLbl.Text = tostring(nv)
				callback(nv)
			end
		end

	local dragStartPos = nil
	local isHorizontal = nil
	local dragDeadzone = 8
	local dragging = false

	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStartPos = input.Position
			isHorizontal = nil
			UI.drag = nil
			UI.dragEnd = nil
		end
	end)

	UI.sliderDragHandlers = UI.sliderDragHandlers or {}
	table.insert(UI.sliderDragHandlers, function(input)
		if not dragging then return end
		if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
		if isHorizontal == nil then
			local delta = input.Position - dragStartPos
			if delta.Magnitude > dragDeadzone then
				if math.abs(delta.X) > math.abs(delta.Y) then
					isHorizontal = true
					UI.drag = setFromX
					do
						local sf = frame:FindFirstAncestorOfClass("ScrollingFrame")
						if sf then sf.ScrollingEnabled = false end
					end
					TW(knob, 0.15, { Size = UDim2.fromOffset(22, 22) }, BACK)
					TW(tip, 0.15, { BackgroundTransparency = 0 })
					TW(tipLbl, 0.15, { TextTransparency = 0 })
					TW(st, 0.15, { Color = C.or1 })
					UI.dragEnd = function()
						do
							local sf = frame:FindFirstAncestorOfClass("ScrollingFrame")
							if sf then sf.ScrollingEnabled = true end
						end
						TW(knob, 0.2, { Size = UDim2.fromOffset(16, 16) }, BACK)
						TW(tip, 0.2, { BackgroundTransparency = 1 })
						TW(tipLbl, 0.2, { TextTransparency = 1 })
						TW(st, 0.2, { Color = C.line })
						TW(pill, 0.12, { BackgroundTransparency = 0.6 })
						task.delay(0.12, function() TW(pill, 0.3, { BackgroundTransparency = 0.82 }) end)
					end
				else
					isHorizontal = false
					dragging = false
				end
			end
		elseif isHorizontal then
			setFromX(input.Position.X)
		end
	end)

	UI.sliderDragEndHandlers = UI.sliderDragEndHandlers or {}
	table.insert(UI.sliderDragEndHandlers, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
			isHorizontal = nil
		end
	end)

	return frame
end
	---------------------------------------------------------------- selector (desplegable)
	crearSelector = function(padre, titulo, opciones, callback, inicial)
		local listH = math.min(#opciones * 28 + 8, 170)
		local wrap = N("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 7 }, padre)
		wrap:SetAttribute("UZ", true)
		local head2 = N("TextButton", {
			Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.card, BackgroundTransparency = 0.35, Text = "",
			AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 8,
		}, wrap)
		corner(head2, 9)
		local st = N("UIStroke", { Color = C.line, Thickness = 1, Transparency = 0.3 }, head2)
		N("TextLabel", {
			Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.5, -12, 1, 0), BackgroundTransparency = 1, Text = titulo,
			TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9,
		}, head2)
		local valLbl = N("TextLabel", {
			Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(0.5, -36, 1, 0), BackgroundTransparency = 1, Text = "",
			TextColor3 = C.or2, Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right,
			TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 9,
		}, head2)
		local chev = N("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -18, 0.5, 0), Size = UDim2.fromOffset(10, 10),
			BackgroundTransparency = 1, ZIndex = 9,
		}, head2)
		setLine(line(chev, C.or2, 9), 1, 3, 5, 7, 2)
		setLine(line(chev, C.or2, 9), 9, 3, 5, 7, 2)

		local list = N("ScrollingFrame", {
			Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 0, listH), BackgroundColor3 = C.card,
			BackgroundTransparency = 0.25, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.or1,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 8,
		}, wrap)
		corner(list, 9)
		N("UIStroke", { Color = C.or1, Thickness = 1, Transparency = 0.6 }, list)
		N("UIListLayout", { Padding = UDim.new(0, 2) }, list)
		N("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 6) }, list)

		local abierto = false
		local function toggle()
			abierto = not abierto
			TW(wrap, 0.3, { Size = UDim2.new(1, 0, 0, abierto and (46 + listH + 4) or 40) })
			TW(chev, 0.3, { Rotation = abierto and 180 or 0 }, BACK)
			TW(st, 0.2, { Color = abierto and C.or1 or C.line })
		end
		head2.Activated:Connect(toggle)
		hoverable(head2, function() TW(head2, 0.15, { BackgroundTransparency = 0.2 }) end, function() TW(head2, 0.2, { BackgroundTransparency = 0.35 }) end)

		local seleccionado
		for _, opcion in ipairs(opciones) do
			local ob = N("TextButton", {
				Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = C.pu3, BackgroundTransparency = 0.7, Text = opcion,
				TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 10, AutoButtonColor = false,
				BorderSizePixel = 0, ZIndex = 9,
			}, list)
			corner(ob, 6)
			hoverable(ob, function() TW(ob, 0.12, { BackgroundColor3 = C.or1, BackgroundTransparency = 0.5 }) end, function()
				TW(ob, 0.15, { BackgroundColor3 = C.pu3, BackgroundTransparency = (seleccionado == ob) and 0.45 or 0.7 })
			end)
			ob.Activated:Connect(function()
				if seleccionado then TW(seleccionado, 0.15, { BackgroundTransparency = 0.7 }) end
				seleccionado = ob
				TW(ob, 0.15, { BackgroundTransparency = 0.45 })
				valLbl.Text = opcion
				callback(opcion)
				toggle()
			end)
			if inicial ~= nil and opcion == inicial then
				seleccionado = ob
				ob.BackgroundTransparency = 0.45
				valLbl.Text = opcion
			end
		end
		return wrap
	end

	---------------------------------------------------------------- tarjeta de informacion
	crearTarjeta = function(padre, titulo, contenido, colorBorde)
		local accent = colorBorde and accentOf(colorBorde) or C.or1
		local fr = N("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.card,
			BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 7,
		}, padre)
		fr:SetAttribute("UZ", true)
		corner(fr, 10)
		N("UIGradient", { Rotation = 20, Color = ColorSequence.new(C.cardHi:Lerp(accent, 0.18), C.card) }, fr)
		N("UIStroke", { Color = accent, Thickness = 1.2, Transparency = 0.45 }, fr)
		N("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, fr)
		N("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, fr)
		if titulo and titulo ~= "" then
			local row = N("Frame", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = 1, ZIndex = 8 }, fr)
			local d = N("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(5, 10), Size = UDim2.fromOffset(7, 7),
				BackgroundColor3 = accent, BorderSizePixel = 0, Rotation = 45, ZIndex = 9,
			}, row)
			table.insert(UI.shimmers, { d, nil })
			N("TextLabel", {
				Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -16, 1, 0), BackgroundTransparency = 1, Text = titulo,
				TextColor3 = accent, Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9,
			}, row)
		end
		N("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = contenido,
			TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 11, TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, ZIndex = 8,
		}, fr)
		return fr
	end

	---------------------------------------------------------------- secciones
	UI.shimmers = UI.shimmers or {}
	UI.decorarSeccion = function(fr)
		local d = N("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(10, 14), Size = UDim2.fromOffset(8, 8),
			BackgroundColor3 = C.or1, BorderSizePixel = 0, Rotation = 45, ZIndex = 4,
		}, fr)
		local ln = N("Frame", {
			Position = UDim2.new(0, 0, 1, -2), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.or1, BorderSizePixel = 0, ZIndex = 3,
		}, fr)
		N("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) }) }, ln)
		table.insert(UI.shimmers, { d, nil })
	end
	UI.addUpdater(function(t)
		for i = #UI.shimmers, 1, -1 do
			local d = UI.shimmers[i][1]
			if d.Parent then
				d.Rotation = 45 + math.sin(t * 1.6 + i) * 25
				d.BackgroundTransparency = 0.1 + 0.3 * (0.5 + 0.5 * math.sin(t * 2.2 + i))
			else
				table.remove(UI.shimmers, i)
			end
		end
	end)

	_G.crearSeccion = function(padre, texto)
		local fr = N("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 7 }, padre)
		fr:SetAttribute("UZ", true)
		N("TextLabel", {
			Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -30, 1, -2), BackgroundTransparency = 1, Text = texto,
			TextColor3 = C.or2, Font = _G.UZ_FONT_GOT, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
		}, fr)
		UI.decorarSeccion(fr)
		return fr
	end

	---------------------------------------------------------------- limpiador de emojis + skins automaticos
	local MAPA = {
		[0x2713] = "•", [0x25B6] = ">", [0x25C0] = "<", [0x23F8] = "||", [0x23F9] = "[]",
	}
	local RANGOS = {
		{ 0x1F000, 0x1F1E5 }, { 0x1F200, 0x1FAFF }, { 0x2190, 0x21FF }, { 0x2300, 0x23FF }, { 0x25A0, 0x25FF },
		{ 0x2600, 0x27BF }, { 0x2B00, 0x2BFF }, { 0xFE00, 0xFE0F }, { 0x200D, 0x200D }, { 0x20E3, 0x20E3 },
	}
	local function soltar(cp)
		for _, r in ipairs(RANGOS) do
			if cp >= r[1] and cp <= r[2] then return true end
		end
		return false
	end
	local function limpiar(s)
		if type(s) ~= "string" or s == "" then return s end
		local ok, res = pcall(function()
			local out = {}
			for _, cp in utf8.codes(s) do
				if MAPA[cp] then
					out[#out + 1] = MAPA[cp]
				elseif not soltar(cp) then
					out[#out + 1] = utf8.char(cp)
				end
			end
			return table.concat(out)
		end)
		if not ok then return s end
		res = res:gsub("^%?%? ", "")
		res = res:gsub("[ \t]+\n", "\n")
		res = res:gsub("\n[ \t]+", "\n")
		res = res:gsub("  +", " ")
		res = res:gsub("^%s+", "")
		res = res:gsub("%s+$", "")
		return res
	end

	local CP_LOCK, CP_UNLOCK = utf8.char(0x1F512), utf8.char(0x1F513)
	local CP_DOWN, CP_UP, CP_PUMPKIN = utf8.char(0x25BC), utf8.char(0x25B2), utf8.char(0x1F383)

	-- candado dibujado (reemplaza los emojis de bloqueo)
	UI.lockIcon = function(btn, locked)
	local ic = btn:FindFirstChild("UZLock")
	if not ic then
		ic = N("Frame", {
			Name = "UZLock", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, ZIndex = 2,
		}, btn)
		local sh = N("Frame", {
			Name = "Sh", Position = UDim2.fromOffset(3, 0), Size = UDim2.fromOffset(8, 8),
			BackgroundTransparency = 1, BorderSizePixel = 0,
		}, ic)
		corner(sh, 4)
		N("UIStroke", { Thickness = 1.6, Color = C.text }, sh)
		local body = N("Frame", {
			Name = "Body", Position = UDim2.fromOffset(1, 6), Size = UDim2.fromOffset(12, 8),
			BackgroundColor3 = C.text, BorderSizePixel = 0, ZIndex = 2,
		}, ic)
		corner(body, 2)
		N("Frame", {
			Position = UDim2.fromOffset(5, 2), Size = UDim2.fromOffset(2, 4),
			BackgroundColor3 = C.dark, BorderSizePixel = 0, ZIndex = 3,
		}, body)
	end
	local sh = ic:FindFirstChild("Sh")
	if sh then
		if locked then
			TW(sh, 0.25, {
				Position = UDim2.fromOffset(3, 0),
				Size = UDim2.fromOffset(8, 8),
			})
		else
			TW(sh, 0.25, {
				Position = UDim2.fromOffset(4, -3),
				Size = UDim2.fromOffset(6, 6),
			})
		end
	end
end

	UI.chev = function(btn)
		if btn:FindFirstChild("UZChev") then return end
		local c = N("Frame", {
			Name = "UZChev", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -16, 0.5, 0),
			Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1, ZIndex = 3,
		}, btn)
		setLine(line(c, C.or2, 3), 1, 3, 5, 7, 2)
		setLine(line(c, C.or2, 3), 9, 3, 5, 7, 2)
	end

	UI.avatarIcon = function(lbl)
		if lbl:FindFirstChild("UZAv") then return end
		local box = N("Frame", {
			Name = "UZAv", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1, ZIndex = 2,
		}, lbl)
		N("UIScale", { Scale = 2 }, box)
		UI.icon("Crab", box, C.or2)
	end

	local function procesarTexto(inst)
		if inst:IsA("TextBox") then return end
		local raw = inst.Text
		if raw == "" then return end
		if inst:IsA("TextButton") then
			local locked = string.find(raw, CP_LOCK, 1, true) ~= nil
			if locked or string.find(raw, CP_UNLOCK, 1, true) then UI.lockIcon(inst, locked) end
			if (string.find(raw, CP_DOWN, 1, true) or string.find(raw, CP_UP, 1, true)) and not inst:GetAttribute("UZ") then UI.chev(inst) end
		end
		if inst:IsA("TextLabel") and raw == CP_PUMPKIN and inst.Size.X.Offset == 60 then UI.avatarIcon(inst) end
		local clean = limpiar(raw)
		if clean ~= raw then inst.Text = clean end
	end

	local function esPropio(inst)
		local p = inst
		while p and p ~= ScreenGui do
			if p:GetAttribute("UZ") then return true end
			p = p.Parent
		end
		return false
	end

	local function enPagina(inst)
		local pg = inst:FindFirstAncestorWhichIsA("ScrollingFrame")
		return pg ~= nil and string.sub(pg.Name, 1, 7) == "Pagina_"
	end

	local function skinBoton(btn)
		if btn:GetAttribute("UZsk") then return end
		btn:SetAttribute("UZsk", true)
		btn.ClipsDescendants = true
		if not btn:FindFirstChildOfClass("UICorner") then corner(btn, 8) end
		local st = btn:FindFirstChildOfClass("UIStroke")
		local base = btn.BackgroundTransparency
		local sc = N("UIScale", { Scale = 1 }, btn)
		hoverable(btn, function()
			TW(btn, 0.15, { BackgroundTransparency = math.max(base - 0.15, 0) })
			TW(sc, 0.15, { Scale = 1.015 }, BACK)
		end, function()
			TW(btn, 0.2, { BackgroundTransparency = base })
			TW(sc, 0.2, { Scale = 1 })
		end)
		btn.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then TW(sc, 0.08, { Scale = 0.97 }) end
		end)
		btn.Activated:Connect(function()
			TW(sc, 0.25, { Scale = 1.015 }, BACK)
			ripple(btn, C.or2, 12, 240)
		end)
	end

	local function skinTextBox(tb)
		if tb:GetAttribute("UZsk") then return end
		tb:SetAttribute("UZsk", true)
		tb.Focused:Connect(function()
			local s = tb:FindFirstChildOfClass("UIStroke")
			if s then TW(s, 0.2, { Color = C.or2, Transparency = 0 }) end
		end)
		tb.FocusLost:Connect(function()
			local s = tb:FindFirstChildOfClass("UIStroke")
			if s then TW(s, 0.25, { Color = C.or1, Transparency = 0.4 }) end
		end)
	end

	local function skinSeccionManual(fr)
		if fr:GetAttribute("UZsk") or not fr.Parent then return end
		fr:SetAttribute("UZsk", true)
		fr.BackgroundTransparency = 1
		local s = fr:FindFirstChildOfClass("UIStroke")
		if s then s.Transparency = 1 end
		local lbl = fr:FindFirstChildOfClass("TextLabel")
		if lbl then
			lbl.Position = UDim2.fromOffset(24, 0)
			lbl.Size = UDim2.new(1, -30, 1, -2)
		end
		UI.decorarSeccion(fr)
	end

	local function skinHud(btn)
		if btn == orb or btn:GetAttribute("UZsk") then return end
		btn:SetAttribute("UZsk", true)
		local sc = N("UIScale", { Scale = 1 }, btn)
		btn.MouseEnter:Connect(function() TW(sc, 0.15, { Scale = 1.04 }, BACK) end)
		btn.MouseLeave:Connect(function() TW(sc, 0.2, { Scale = 1 }) end)
		btn.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then TW(sc, 0.08, { Scale = 0.94 }) end
		end)
		btn.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then TW(sc, 0.25, { Scale = 1 }, BACK) end
		end)
	end

	local function alAgregar(inst)
		if inst:IsA("TextLabel") or inst:IsA("TextButton") then
			procesarTexto(inst)
			inst:GetPropertyChangedSignal("Text"):Connect(function() procesarTexto(inst) end)
		end
		if inst:IsA("TextButton") then
			if inst.Parent == ScreenGui then
				skinHud(inst)
			elseif not esPropio(inst) and enPagina(inst) then
				skinBoton(inst)
			end
		elseif inst:IsA("TextBox") then
			if not esPropio(inst) and enPagina(inst) then skinTextBox(inst) end
		elseif inst:IsA("Frame") then
			local p = inst.Parent
			if p and p:IsA("ScrollingFrame") and inst.Size.Y.Offset == 30 and inst.Size.X.Scale == 1
				and inst.BackgroundColor3 == Color3.fromRGB(230, 233, 242) then
				task.defer(skinSeccionManual, inst)
			end
		end
	end
	ScreenGui.DescendantAdded:Connect(alAgregar)
end

	return {
		Panel = Panel, Paginas = Paginas, crearPagina = crearPagina, crearToggle = crearToggle, crearBoton = crearBoton,
		crearSlider = crearSlider, crearSelector = crearSelector, crearTarjeta = crearTarjeta,
	}
end

return Lib
