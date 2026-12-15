-- UzivertUI 1.0: libreria de interfaz propia de Uzivert Hub (ligera, pestañas que se construyen al abrirlas)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

local Lib = { Version = "1.3", TransparencyValue = 0.15, Themes = {} }
local function noop() end
-- los metodos que no existen no hacen nada (asi el script no falla si usa algo que esta libreria no tiene)
local Soft = { __index = function(_, k) if type(k) == "string" and k:match("^%u") then return noop end end }

local Dark = {
    Bg = Color3.fromHex("#0d0d10"), Panel = Color3.fromHex("#141418"), Element = Color3.fromHex("#1a1a1f"),
    Hover = Color3.fromHex("#25252c"), Text = Color3.fromHex("#f2f2f5"), Sub = Color3.fromHex("#9a9aa5"),
    Accent = Color3.fromHex("#d8d8e0"), Off = Color3.fromHex("#2c2c34"), Stroke = Color3.fromHex("#3a3a44"),
}
local T = {}
for k, v in pairs(Dark) do T[k] = v end
Lib.Themes.Dark = Dark

local function firstColor(v, default)
    if typeof(v) == "Color3" then return v end
    if type(v) == "table" and v.__g then return v.first end
    return default
end
function Lib:Gradient(stops, opts)
    local first, minK = nil, math.huge
    for k, st in pairs(stops or {}) do
        local n = tonumber(k) or 0
        if n < minK and type(st) == "table" and st.Color then minK = n first = st.Color end
    end
    return { __g = true, first = first or Color3.new(0, 0, 0), stops = stops, opts = opts }
end
function Lib:GetThemes() return Lib.Themes end
function Lib:GetCurrentTheme() return Lib.CurrentTheme or "Dark" end
function Lib:AddTheme(t)
    if type(t) ~= "table" or not t.Name then return end
    local n = {}
    for k, v in pairs(Dark) do n[k] = v end
    n.Bg = firstColor(t.Background, n.Bg)
    n.Panel = firstColor(t.Dialog, firstColor(t.Accent, n.Panel))
    n.Element = firstColor(t.ElementBackground, firstColor(t.Button, n.Element))
    n.Hover = firstColor(t.Button, n.Hover)
    n.Text = firstColor(t.Text, n.Text)
    n.Sub = firstColor(t.Placeholder, n.Sub)
    n.Accent = firstColor(t.Toggle, firstColor(t.Primary, n.Accent))
    n.Stroke = firstColor(t.Outline, n.Stroke)
    Lib.Themes[t.Name] = n
end

local function New(class, props, kids)
    local o = Instance.new(class)
    local parent = props.Parent
    for k, v in pairs(props) do if k ~= "Parent" then o[k] = v end end
    if kids then for _, c in ipairs(kids) do c.Parent = o end end
    if parent then o.Parent = parent end
    return o
end
local function Corner(o, r) return New("UICorner", { CornerRadius = UDim.new(0, r), Parent = o }) end
local function Stroke(o, col, tr, th) return New("UIStroke", { Color = col, Transparency = tr or 0.5, Thickness = th or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = o }) end
local function Pad(o, l, t, r, b) return New("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b), Parent = o }) end
local function List(o, pad, dir) return New("UIListLayout", { Padding = UDim.new(0, pad or 0), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = dir or Enum.FillDirection.Vertical, Parent = o }) end
local function Tw(o, t, props, style, dir)
    local x = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    x:Play()
    return x
end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end

local function Label(parent, text, size, font, color, props)
    local l = New("TextLabel", {
        BackgroundTransparency = 1, Text = text or "", TextSize = size or 14, Font = font or Enum.Font.GothamMedium,
        TextColor3 = color or T.Text, RichText = true, TextXAlignment = Enum.TextXAlignment.Left, Parent = parent,
    })
    if props then for k, v in pairs(props) do l[k] = v end end
    return l
end

local function fmt(v, step)
    if step and step < 1 then
        local s = string.format("%.3f", v):gsub("0+$", ""):gsub("%.$", "")
        return s
    end
    return tostring(math.floor(v + 0.5))
end

-- iconos propios (simbolos simples, sin emojis)
local ICONOS = {
    ["home"]="⌂", ["moon"]="☾", ["bolt"]="ϟ", ["target"]="◎", ["danger"]="▲", ["text"]="T", ["gift"]="✚", ["ghost"]="◌",
    ["diskette"]="▣", ["cursor"]="➤", ["copy"]="❐", ["user"]="●", ["trash"]="✖", ["speaker"]="♪", ["music"]="♫",
    ["refresh"]="↻", ["info"]="i", ["eye"]="◉", ["crown"]="♛", ["code"]="</>", ["smile"]="☺", ["skull"]="☠",
    ["shield"]="◈", ["rocket"]="▲", ["radar"]="◎", ["play"]="▶", ["palette"]="◐", ["maximize"]="▢", ["map"]="◆",
    ["layers"]="≡", ["hashtag"]="#", ["folder"]="▤", ["flame"]="♨", ["filter"]="≣", ["wand"]="✦", ["settings"]="✱",
}
local function iconoDe(name)
    if type(name) ~= "string" then return nil end
    local n = name:lower()
    for k, g in pairs(ICONOS) do if n:find(k, 1, true) then return g end end
    return "•"
end
local function plano(t) return (tostring(t or ""):gsub("<[^>]->", "")) end
local function hex(c) return string.format("#%02x%02x%02x", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)) end
local NAV = { Color3.fromRGB(235, 64, 82), Color3.fromRGB(255, 255, 255), Color3.fromRGB(60, 190, 110) }
local function navColor(x)
    x = x % 3
    local i = math.floor(x)
    local a, b = NAV[i + 1], NAV[(i + 1) % 3 + 1]
    return a:Lerp(b, x - i)
end
local function navTexto(txt, t, paso)
    local out, n = {}, 0
    for _, cp in utf8.codes(txt) do
        local ch = utf8.char(cp)
        if ch == " " then out[#out + 1] = " " else
            n = n + 1
            out[#out + 1] = '<font color="' .. hex(navColor(n * (paso or 0.3) - t * 1.4)) .. '">' .. ch .. "</font>"
        end
    end
    return table.concat(out)
end

-- iconos reales: libreria publica de iconos (Lucide/Solar), se baja una vez y queda guardada en el dispositivo
local IconsLib, iconosCola, iconosCargando = nil, {}, false
local function aplicarIcono(img, name)
    if not IconsLib then return false end
    local function busca(...)
        local a = table.pack(...)
        local ok, d = pcall(function() return IconsLib.Icon(table.unpack(a, 1, a.n)) end)
        if ok and type(d) == "table" and d[1] then return d end
    end
    local d = busca(name)
    if not d then
        local kind, nm = tostring(name):match("^([%w%-_]+):(.+)$")
        if kind then d = busca(nm, kind) or busca((nm:gsub("%-bold$", "")), "lucide") end
    end
    if not d then return false end
    img.Image = d[1]
    local r = d[2]
    if type(r) == "table" and r.ImageRectPosition then
        img.ImageRectOffset = r.ImageRectPosition
        img.ImageRectSize = r.ImageRectSize
    end
    return true
end
local function cargarIconos()
    if IconsLib or iconosCargando then return end
    iconosCargando = true
    local ruta = (getgenv and getgenv().UZ_DIR_DUELOS and (getgenv().UZ_DIR_DUELOS .. "/Cache/Iconos.lua")) or "UzivertHub_Iconos.lua"
    local function intenta(code)
        local ok, res = pcall(function() return loadstring(code)() end)
        if ok and type(res) == "table" and type(res.Icon) == "function" then return res end
    end
    -- con la libreria ya guardada en el dispositivo los iconos reales salen al instante, sin simbolos temporales
    local cacheLib
    pcall(function() if isfile and isfile(ruta) then cacheLib = intenta(readfile(ruta)) end end)
    if cacheLib then
        pcall(function() if cacheLib.SetIconsType then cacheLib.SetIconsType("lucide") end end)
        IconsLib = cacheLib
        return
    end
    task.spawn(function()
        local lib
        if not lib then
            for _, u in ipairs({ "https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua", "https://raw.githubusercontent.com/Footagesus/Icons/main/Main.lua" }) do
                local ok, code = pcall(function() return game:HttpGet(u) end)
                if ok and code then
                    lib = intenta(code)
                    if lib then pcall(function() if writefile then writefile(ruta, code) end end) break end
                end
            end
        end
        if lib then
            pcall(function() if lib.SetIconsType then lib.SetIconsType("lucide") end end)
            IconsLib = lib
            for _, it in ipairs(iconosCola) do
                if it.img.Parent and aplicarIcono(it.img, it.name) then
                    it.img.Visible = true
                    if it.fallback then it.fallback.Visible = false end
                end
            end
        end
        if not lib then
            for _, it in ipairs(iconosCola) do
                if it.fallback and it.fallback.Parent then pcall(function() it.fallback.Text = iconoDe(it.name) or "" end) end
            end
        end
        iconosCola = {}
    end)
end
-- pone un icono en la imagen; mientras baja la libreria se ve un simbolo de respaldo
local function ponIcono(img, name, fallback)
    cargarIconos()
    if aplicarIcono(img, name) then img.Visible = true if fallback then fallback.Visible = false end return end
    iconosCola[#iconosCola + 1] = { img = img, name = name, fallback = fallback }
    cargarIconos()
end

local function getGui()
    local gui = Instance.new("ScreenGui")
    gui.Name = "UzivertUI_" .. tostring(math.random(1000, 9999))
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 999
    local ok = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
    if not ok or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
    return gui
end

-- ===== avisos =====
local notifHolder
local function ensureNotif(gui)
    if notifHolder and notifHolder.Parent then return notifHolder end
    notifHolder = New("Frame", { Name = "Avisos", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12), Size = UDim2.fromOffset(260, 400), Parent = gui })
    List(notifHolder, 6)
    return notifHolder
end
function Lib:Notify(n)
    pcall(function()
        n = n or {}
        local holder = ensureNotif(Lib.ScreenGui)
        local card = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.Panel, BackgroundTransparency = 0.05, BorderSizePixel = 0, Parent = holder })
        Corner(card, 10) Stroke(card, T.Stroke, 0.4) Pad(card, 12, 9, 12, 9)
        List(card, 2)
        Label(card, tostring(n.Title or ""), 14, Enum.Font.GothamBold, T.Text, { Size = UDim2.new(1, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true })
        if n.Content and n.Content ~= "" then
            Label(card, tostring(n.Content), 12, Enum.Font.Gotham, T.Sub, { Size = UDim2.new(1, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true })
        end
        local sc = New("UIScale", { Scale = 0.85, Parent = card })
        Tw(sc, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
        task.delay(tonumber(n.Duration) or 3, function()
            if card.Parent then
                Tw(sc, 0.2, { Scale = 0.8 })
                task.wait(0.2)
                card:Destroy()
            end
        end)
    end)
end

-- ===== ventana =====
function Lib:CreateWindow(cfg)
    cfg = cfg or {}
    T = Lib.Themes[cfg.Theme or ""] or Dark
    Lib.CurrentTheme = Lib.Themes[cfg.Theme or ""] and cfg.Theme or "Dark"
    local gui = getGui()
    Lib.ScreenGui = gui
    local conns = {}
    local Window = setmetatable({ Tabs = {}, Opened = true, _destroy = {}, _open = {}, _close = {}, ScreenGui = gui }, Soft)

    local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(800, 400)
    local W = math.clamp(math.floor(vp.X * 0.62), 430, 640)
    local H = math.clamp(math.floor(vp.Y * 0.8), 270, 440)
    local sideW = W < 520 and 124 or 152
    local transp = cfg.Transparent == false and 0 or math.clamp(Lib.TransparencyValue or 0.15, 0, 0.9)

    local tituloTxt = tostring(cfg.Title or "Uzivert Hub") .. ((cfg.Subtitle and cfg.Subtitle ~= "") and ("  |  " .. tostring(cfg.Subtitle)) or "")
    local Main = New("Frame", {
        Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H),
        BackgroundColor3 = T.Bg, BackgroundTransparency = transp, BorderSizePixel = 0, ClipsDescendants = true, Parent = gui,
    })
    Corner(Main, 14)
    Stroke(Main, T.Stroke, 0.35, 1)
    local scale = New("UIScale", { Scale = 1, Parent = Main })
    Window.UIElements = { Main = Main }
    Window.Main = Main

    Window._bgT = tonumber(cfg.BackgroundImageTransparency) or 0.5
    if cfg.Background and cfg.Background ~= "" then
        local img = New("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = tostring(cfg.Background), ScaleType = Enum.ScaleType.Crop, ImageTransparency = Window._bgT, ZIndex = 0, Parent = Main })
        Corner(img, 14)
        Window._bg = img
    end
    -- cambiar el fondo con la ventana abierta (lo usan las pestanas de fondos de los hubs)
    function Window:SetBackgroundImage(id)
        id = tostring(id or "")
        if not Window._bg then
            if id == "" then return end
            Window._bg = New("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, ImageTransparency = Window._bgT, ZIndex = 0, Parent = Main })
            Corner(Window._bg, 14)
        end
        Window._bg.Image = id
    end
    function Window:SetBackgroundImageTransparency(t)
        Window._bgT = math.clamp(tonumber(t) or 0.5, 0, 1)
        if Window._bg then Window._bg.ImageTransparency = Window._bgT end
    end

    -- barra superior
    local top = New("Frame", { Name = "Top", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 42), Parent = Main })
    local title = Label(top, tituloTxt, 15, Enum.Font.GothamBold, T.Text, { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -90, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
    New("Frame", { BackgroundColor3 = T.Stroke, BackgroundTransparency = 0.6, BorderSizePixel = 0, Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), Parent = top })
    local function topBtn(txt, xOff)
        local b = New("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, xOff, 0.5, 0), Size = UDim2.fromOffset(30, 26), BackgroundColor3 = T.Element, BackgroundTransparency = 0.4, Text = txt, TextColor3 = T.Sub, TextSize = 15, Font = Enum.Font.GothamBold, AutoButtonColor = false, Parent = top })
        Corner(b, 7)
        b.MouseEnter:Connect(function() Tw(b, 0.12, { BackgroundTransparency = 0.05, TextColor3 = T.Text }) end)
        b.MouseLeave:Connect(function() Tw(b, 0.12, { BackgroundTransparency = 0.4, TextColor3 = T.Sub }) end)
        return b
    end
    local btnClose = topBtn("x", -10)
    local btnMin = topBtn("-", -46)

    -- titulo con efecto navideno y nieve
    if cfg.Festive ~= false then
        title.Text = navTexto(plano(tituloTxt), 0)
        top.ClipsDescendants = true
        local copos = {}
        for i = 1, 9 do
            local f = New("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.35, BorderSizePixel = 0, Size = UDim2.fromOffset(i % 3 + 2, i % 3 + 2), ZIndex = 2, Parent = top })
            Corner(f, 3)
            copos[i] = { f = f, x = math.random(), y = math.random(), v = 0.25 + (i % 4) * 0.12, a = math.random() * 6 }
        end
        local acc, t0 = 0, os.clock()
        conns[#conns + 1] = game:GetService("RunService").Heartbeat:Connect(function(dt)
            if not Window.Opened then return end
            for _, c in ipairs(copos) do
                c.y = c.y + dt * c.v
                if c.y > 1.05 then c.y = -0.05 c.x = math.random() end
                c.a = c.a + dt * 2
                c.f.Position = UDim2.new(c.x, math.sin(c.a) * 5, c.y, 0)
            end
            acc = acc + dt
            if acc >= 0.1 then
                acc = 0
                local t = os.clock() - t0
                title.Text = navTexto(plano(tituloTxt), t)
            end
        end)
    end

    -- contador "en linea" al lado del nombre: Window:SetOnline(n) (n = cantidad; nil o negativo lo esconde)
    do
        local TextService = game:GetService("TextService")
        local chip, halo, holder, cur, actual
        local function medir(n)
            local ok, v = pcall(function() return TextService:GetTextSize(tostring(n) .. " en línea", 12, Enum.Font.GothamMedium, Vector2.new(400, 22)) end)
            return (ok and v and v.X or 60) + 2
        end
        local function colocar()
            if not chip then return end
            local ancho = tonumber(chip:GetAttribute("ancho")) or 60
            local x = 14 + math.min(title.TextBounds.X, math.max(title.AbsoluteSize.X, 0)) + 10
            chip.Position = UDim2.new(0, x, 0.5, 0)
            chip.Visible = chip:GetAttribute("on") == true and (x + ancho + 6) < (W - 96)
        end
        title:GetPropertyChangedSignal("TextBounds"):Connect(colocar)
        function Window:SetOnline(n)
            pcall(function()
                n = tonumber(n)
                if not n or n < 0 then
                    if chip then chip:SetAttribute("on", false) colocar() end
                    return
                end
                n = math.floor(n)
                if n == actual then return end
                local primera = (chip == nil)
                if primera then
                    chip = New("Frame", { Name = "EnLinea", AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(40, 22), BackgroundColor3 = T.Element, BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 3, Parent = top })
                    Corner(chip, 11)
                    chip:SetAttribute("on", false)
                    local st = Stroke(chip, T.Stroke, 1)
                    chip:SetAttribute("st", true)
                    halo = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(11, 11), BackgroundColor3 = Color3.fromRGB(60, 190, 110), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 4, Parent = chip })
                    Corner(halo, 6)
                    local dot = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Color3.fromRGB(60, 190, 110), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 5, Parent = chip })
                    Corner(dot, 3)
                    holder = New("Frame", { BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(22, 0), Size = UDim2.new(0, 10, 1, 0), ZIndex = 4, Parent = chip })
                    chip:SetAttribute("on", true)
                    Tw(chip, 0.3, { BackgroundTransparency = 0.4 })
                    Tw(st, 0.3, { Transparency = 0.6 })
                    Tw(dot, 0.3, { BackgroundTransparency = 0 })
                    halo.BackgroundTransparency = 0.55
                    TweenService:Create(halo, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 0.92, Size = UDim2.fromOffset(15, 15) }):Play()
                end
                chip:SetAttribute("on", true)
                local w = medir(n)
                local rich = '<font color="' .. hex(T.Text) .. '"><b>' .. tostring(n) .. '</b></font> <font color="' .. hex(T.Sub) .. '">en línea</font>'
                local dir = (actual and n < actual) and -1 or 1
                local nueva = Label(holder, rich, 12, Enum.Font.GothamMedium, T.Sub, { Position = UDim2.fromOffset(0, primera and 0 or 11 * dir), Size = UDim2.fromOffset(w, 22), TextTransparency = primera and 1 or 1, ZIndex = 5 })
                Tw(nueva, 0.28, { Position = UDim2.fromOffset(0, 0), TextTransparency = 0 }, Enum.EasingStyle.Quint)
                if cur then
                    local vieja = cur
                    Tw(vieja, 0.2, { Position = UDim2.fromOffset(0, -11 * dir), TextTransparency = 1 })
                    task.delay(0.25, function() pcall(function() vieja:Destroy() end) end)
                end
                cur, actual = nueva, n
                holder.Size = UDim2.new(0, w, 1, 0)
                local total = 22 + w + 8
                chip:SetAttribute("ancho", total)
                if primera then chip.Size = UDim2.fromOffset(total, 22) else Tw(chip, 0.25, { Size = UDim2.fromOffset(total, 22) }) end
                colocar()
            end)
        end
    end

    -- arrastrar
    do
        local dragging, startPos, startMouse = false, nil, nil
        top.InputBegan:Connect(function(i)
            if isPress(i) then
                dragging = true startMouse = i.Position startPos = Main.Position
                i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
            end
        end)
        conns[#conns + 1] = UIS.InputChanged:Connect(function(i)
            if dragging and isMove(i) then
                local d = i.Position - startMouse
                Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end)
    end

    -- barra lateral y contenido
    local side = New("ScrollingFrame", { Name = "Lateral", BackgroundColor3 = T.Panel, BackgroundTransparency = 0.45, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 42), Size = UDim2.new(0, sideW, 1, -66), ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = Main })
    Corner(side, 14)
    Pad(side, 8, 8, 8, 8)
    List(side, 3)
    local foot = Label(Main, tostring(cfg.Author or ""), 11, Enum.Font.Gotham, T.Sub, { Position = UDim2.new(0, 0, 1, -24), Size = UDim2.new(0, sideW, 0, 24), TextXAlignment = Enum.TextXAlignment.Center, BackgroundColor3 = T.Panel, BackgroundTransparency = 0.45 })
    Corner(foot, 14)
    local content = New("Frame", { Name = "Contenido", BackgroundTransparency = 1, Position = UDim2.fromOffset(sideW, 42), Size = UDim2.new(1, -sideW, 1, -42), ClipsDescendants = true, Parent = Main })

    -- abrir / cerrar
    local function setOpen(v)
        if v == Window.Opened then return end
        Window.Opened = v
        if v then
            Main.Visible = true
            scale.Scale = 0.94
            Tw(scale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
            for _, f in ipairs(Window._open) do pcall(f) end
        else
            Main.Visible = false
            for _, f in ipairs(Window._close) do pcall(f) end
        end
    end
    function Window:Open() setOpen(true) end
    function Window:Close() setOpen(false) end
    function Window:Toggle() setOpen(not Window.Opened) return true end
    function Window:OnOpen(f) if type(f) == "function" then table.insert(Window._open, f) end end
    function Window:OnClose(f) if type(f) == "function" then table.insert(Window._close, f) end end
    function Window:OnDestroy(f) if type(f) == "function" then table.insert(Window._destroy, f) end end
    function Window:Notify(n) Lib:Notify(n) end
    function Window:Destroy()
        for _, f in ipairs(Window._destroy) do pcall(f) end
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        pcall(function() gui:Destroy() end)
    end
    btnMin.Activated:Connect(function() setOpen(false) end)
    local toggleKey = nil
    local function aKeyCode(k)
        if typeof(k) == "EnumItem" then return k end
        if type(k) == "string" and k ~= "" then
            local ok, v = pcall(function() return Enum.KeyCode[k] end)
            if ok then return v end
        end
        return nil
    end
    toggleKey = aKeyCode(cfg.ToggleKey)
    function Window:SetToggleKey(k) toggleKey = aKeyCode(k) end
    conns[#conns + 1] = UIS.InputBegan:Connect(function(i, gp)
        if not gp and toggleKey and i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode == toggleKey then setOpen(not Window.Opened) end
    end)

    -- ===== ventanas emergentes (listas y selector de color) =====
    local function popup(w, h, build)
        local shade = New("TextButton", { Name = "Emergente", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55, Size = UDim2.fromScale(1, 1), ZIndex = 50, Parent = gui })
        local box = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(w, h), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.02, BorderSizePixel = 0, ZIndex = 51, Parent = shade })
        Corner(box, 12) Stroke(box, T.Stroke, 0.3)
        local sc = New("UIScale", { Scale = 0.9, Parent = box })
        Tw(sc, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
        local function close() if shade.Parent then shade:Destroy() end end
        shade.Activated:Connect(close)
        build(box, close)
        return close
    end


    -- la X pregunta antes de cerrar todo el script (la raya "-" solo oculta la ventana)
    btnClose.Activated:Connect(function()
        popup(290, 150, function(box, close)
            Label(box, "Cerrar Uzivert Hub", 15, Enum.Font.GothamBold, T.Text, { Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -32, 0, 20), ZIndex = 52 })
            Label(box, "¿Seguro que quieres cerrar todo? Se apagan todas las funciones del script.", 12, Enum.Font.Gotham, T.Sub, { Position = UDim2.fromOffset(16, 38), Size = UDim2.new(1, -32, 0, 48), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 52 })
            local function boton(txt, x, col, tr, f)
                local b = New("TextButton", { Position = UDim2.new(x, 0, 1, -14), AnchorPoint = Vector2.new(x, 1), Size = UDim2.new(0.5, -22, 0, 32), BackgroundColor3 = col, BackgroundTransparency = tr, Text = txt, TextColor3 = T.Text, TextSize = 13, Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 52, Parent = box })
                Corner(b, 8)
                b.Activated:Connect(f)
            end
            boton("Cancelar", 0, T.Element, 0.1, close)
            boton("Cerrar todo", 1, Color3.fromRGB(200, 55, 65), 0.1, function() close() Window:Destroy() end)
        end)
    end)

    -- ===== pestanas =====
    local sideItems = {}
    local current
    local function styleTab(tab, on)
        Tw(tab._bg, 0.18, { BackgroundTransparency = on and 0.78 or 1 })
        Tw(tab._label, 0.15, { TextColor3 = on and T.Text or T.Sub })
        if tab._ico then Tw(tab._ico, 0.15, { TextColor3 = on and T.Text or T.Sub }) end
        if tab._img then Tw(tab._img, 0.15, { ImageColor3 = on and T.Text or T.Sub }) end
        Tw(tab._bar, 0.2, { Size = UDim2.new(0, 3, 0, on and 18 or 0) })
    end
    local function select(tab)
        if current == tab then return end
        local prev = current
        current = tab
        if prev then
            styleTab(prev, false)
            if prev._page then prev._page.Visible = false end
        end
        if not tab._built then
            tab._built = true
            tab._page = New("ScrollingFrame", { Name = tab._name, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ScrollBarThickness = 3, ScrollBarImageColor3 = T.Stroke, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false, Parent = content })
            Pad(tab._page, 10, 10, 12, 10)
            List(tab._page, 6)
            for _, op in ipairs(tab._ops) do
                local ok, err = pcall(op, tab)
                if not ok then warn("[UzivertUI] " .. tostring(err)) end
            end
        end
        styleTab(tab, true)
        tab._page.CanvasPosition = Vector2.new(0, 0)
        tab._page.Visible = true
        local rows = tab._rows
        for i = 1, math.min(#rows, 10) do
            local r = rows[i]
            if r.Parent then r.Position = UDim2.fromOffset(28, 0) end
        end
        for i = 1, math.min(#rows, 10) do
            local r = rows[i]
            task.delay((i - 1) * 0.025, function()
                if current == tab and r.Parent then Tw(r, 0.34, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint) end
            end)
        end
    end

    -- elementos de una pestana
    local function MakeRow(tab, cfgE, ctlW, clickable)
        local page = tab._page
        tab._n = tab._n + 1
        local slot = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = tab._n, Parent = page })
        local inner = New(clickable and "TextButton" or "Frame", { Size = UDim2.new(1, 0, 0, 42), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.Element, BackgroundTransparency = 0.12, BorderSizePixel = 0, Parent = slot })
        if clickable then inner.Text = "" inner.AutoButtonColor = false end
        Corner(inner, 9) Stroke(inner, T.Stroke, 0.6)
        local tf = New("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -(24 + (ctlW or 0)), 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = inner })
        Pad(tf, 0, 11, 0, 11)
        List(tf, 3)
        local tl = Label(tf, tostring(cfgE.Title or ""), 14, Enum.Font.GothamMedium, T.Text, { Size = UDim2.new(1, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 1 })
        local d = cfgE.Desc or cfgE.Content
        local dl
        if d and tostring(d) ~= "" then
            dl = Label(tf, tostring(d), 12, Enum.Font.Gotham, T.Sub, { Size = UDim2.new(1, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 2 })
        end
        table.insert(tab._rows, inner)
        if clickable then
            inner.MouseEnter:Connect(function() Tw(inner, 0.12, { BackgroundTransparency = 0.02 }) end)
            inner.MouseLeave:Connect(function() Tw(inner, 0.12, { BackgroundTransparency = 0.12 }) end)
        end
        return slot, inner, tf, tl, dl
    end

    local function newObj(tab, cfgE, type_)
        local o = setmetatable({ Type = type_, Callback = cfgE.Callback, Title = cfgE.Title }, Soft)
        return o
    end
    local function fire(o, ...)
        if type(o.Callback) == "function" then pcall(o.Callback, ...) end
    end
    local function addOp(tab, f) if tab._built then pcall(f, tab) else table.insert(tab._ops, f) end end

    local function makeTab(parentList, tcfg)
        local Tab = setmetatable({ _ops = {}, _rows = {}, _n = 0, _built = false, _name = tostring(tcfg.Title or "Tab"), Title = tcfg.Title }, Soft)
        local btn = New("TextButton", { Name = "Pestana", Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = parentList })
        local bg = New("Frame", { BackgroundColor3 = T.Accent, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = btn })
        Corner(bg, 8)
        local bar = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(3, 0), BackgroundColor3 = T.Accent, BorderSizePixel = 0, Parent = btn })
        Corner(bar, 2)
        local glifo = iconoDe(tcfg.Icon)
        local ico, icoImg
        if glifo then
            ico = Label(btn, "", 15, Enum.Font.GothamBold, T.Sub, { Position = UDim2.fromOffset(10, 0), Size = UDim2.fromOffset(20, 34), TextXAlignment = Enum.TextXAlignment.Center })
            icoImg = New("ImageLabel", { BackgroundTransparency = 1, Visible = false, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(18, 18), ImageColor3 = T.Sub, Parent = btn })
            ponIcono(icoImg, tcfg.Icon, ico)
        end
        local label = Label(btn, tostring(tcfg.Title or ""), W < 520 and 13 or 14, Enum.Font.GothamMedium, T.Sub, { Position = UDim2.fromOffset(glifo and 34 or 14, 0), Size = UDim2.new(1, glifo and -38 or -20, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
        Tab._bg, Tab._label, Tab._bar, Tab._btn, Tab._ico, Tab._img = bg, label, bar, btn, ico, icoImg
        btn.Activated:Connect(function() select(Tab) end)
        btn.MouseEnter:Connect(function() if current ~= Tab then Tw(label, 0.12, { TextColor3 = T.Text }) end end)
        btn.MouseLeave:Connect(function() if current ~= Tab then Tw(label, 0.12, { TextColor3 = T.Sub }) end end)
        table.insert(Window.Tabs, Tab)

        function Tab:Select() select(Tab) end
        function Tab:SetTitle(t) label.Text = tostring(t) end

        function Tab:Section(c)
            addOp(Tab, function(tab)
                tab._n = tab._n + 1
                local h = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = tab._n, Parent = tab._page })
                New("Frame", { BackgroundColor3 = T.Accent, BorderSizePixel = 0, Position = UDim2.fromOffset(2, 7), Size = UDim2.fromOffset(3, 14), Parent = h })
                Label(h, tostring(c.Title or ""), 13, Enum.Font.GothamBold, T.Text, { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -12, 1, 0) })
                table.insert(tab._rows, h)
            end)
            return setmetatable({}, Soft)
        end
        function Tab:Divider()
            addOp(Tab, function(tab)
                tab._n = tab._n + 1
                local h = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 9), LayoutOrder = tab._n, Parent = tab._page })
                New("Frame", { BackgroundColor3 = T.Stroke, BackgroundTransparency = 0.5, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 1), Parent = h })
            end)
        end
        function Tab:Space(px)
            addOp(Tab, function(tab)
                tab._n = tab._n + 1
                New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, tonumber(px) or 4), LayoutOrder = tab._n, Parent = tab._page })
            end)
        end
        function Tab:Label(c) return Tab:Paragraph(c) end
        function Tab:Custom(c)
            c = c or {}
            addOp(Tab, function(tab)
                tab._n = tab._n + 1
                local box = New("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = tab._n, Parent = tab._page })
                if type(c.Build) == "function" then
                    local ok, err = pcall(c.Build, box)
                    if not ok then warn("[UzivertUI] " .. tostring(err)) end
                end
            end)
        end

        function Tab:Paragraph(c)
            local o = newObj(Tab, c, "Paragraph")
            addOp(Tab, function(tab)
                local imgW = c.Image and ((c.ImageSize or 40) + 12) or 0
                local slot, inner, tf = MakeRow(tab, c, 0, false)
                if c.Image then
                    local fotoImg = New("ImageLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 11), Size = UDim2.fromOffset(c.ImageSize or 40, c.ImageSize or 40), Image = tostring(c.Image), ScaleType = Enum.ScaleType.Crop, Parent = inner })
                    Corner(fotoImg, 14)
                    tf.Position = UDim2.fromOffset(12 + imgW, 0)
                    tf.Size = UDim2.new(1, -(24 + imgW), 0, 0)
                end
                if type(c.Buttons) == "table" and #c.Buttons > 0 then
                    local bf = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 5, Parent = tf })
                    List(bf, 6, Enum.FillDirection.Horizontal)
                    for _, bc in ipairs(c.Buttons) do
                        local b = New("TextButton", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, -2), BackgroundColor3 = T.Accent, BackgroundTransparency = 0.7, Text = tostring(bc.Title or "OK"), TextColor3 = T.Text, TextSize = 13, Font = Enum.Font.GothamMedium, AutoButtonColor = false, Parent = bf })
                        Corner(b, 7) Pad(b, 12, 0, 12, 0)
                        b.Activated:Connect(function()
                            Tw(b, 0.08, { BackgroundTransparency = 0.4 }) task.delay(0.1, function() if b.Parent then Tw(b, 0.15, { BackgroundTransparency = 0.7 }) end end)
                            if type(bc.Callback) == "function" then pcall(bc.Callback) end
                        end)
                    end
                end
                function o:SetTitle(t) local l = tf:FindFirstChildWhichIsA("TextLabel") if l then l.Text = tostring(t) end end
            end)
            return o
        end

        function Tab:Button(c)
            local o = newObj(Tab, c, "Button")
            addOp(Tab, function(tab)
                local slot, inner = MakeRow(tab, c, 20, true)
                if c.Variant == "Primary" then inner.BackgroundColor3 = T.Accent inner.BackgroundTransparency = 0.55 end
                Label(inner, ">", 16, Enum.Font.GothamBold, T.Sub, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(14, 20), TextXAlignment = Enum.TextXAlignment.Center })
                inner.Activated:Connect(function()
                    Tw(inner, 0.07, { BackgroundTransparency = 0.45 }) task.delay(0.09, function() if inner.Parent then Tw(inner, 0.18, { BackgroundTransparency = c.Variant == "Primary" and 0.55 or 0.12 }) end end)
                    fire(o)
                end)
            end)
            return o
        end

        function Tab:Toggle(c)
            local o = newObj(Tab, c, "Toggle")
            o.Value = (c.Value == true) or (c.Default == true)
            addOp(Tab, function(tab)
                local slot, inner = MakeRow(tab, c, 50, true)
                local track = New("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(38, 20), BackgroundColor3 = T.Off, BorderSizePixel = 0, Parent = inner })
                Corner(track, 10)
                local knob = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = T.Sub, BorderSizePixel = 0, Parent = track })
                Corner(knob, 7)
                o._render = function(anim)
                    local t = anim and 0.18 or 0
                    Tw(track, t, { BackgroundColor3 = o.Value and T.Accent or T.Off })
                    Tw(knob, t, { Position = o.Value and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0), BackgroundColor3 = o.Value and T.Bg or T.Sub }, Enum.EasingStyle.Back)
                end
                o._render(false)
                inner.Activated:Connect(function() o:Set(not o.Value) end)
            end)
            function o:Set(v)
                self.Value = v == true
                if self._render then self._render(true) end
                fire(self, self.Value)
            end
            return o
        end

        function Tab:Slider(c)
            local o = newObj(Tab, c, "Slider")
            local vv = type(c.Value) == "table" and c.Value or {}
            local mn, mx, step = tonumber(vv.Min) or 0, tonumber(vv.Max) or 100, tonumber(c.Step) or 1
            o.Value = tonumber(vv.Default) or mn
            local function clampV(v) v = math.floor((v - mn) / step + 0.5) * step + mn return math.clamp(tonumber(string.format("%.4f", v)), mn, mx) end
            addOp(Tab, function(tab)
                local slot, inner, tf = MakeRow(tab, c, 70, false)
                local vl = Label(inner, "", 13, Enum.Font.GothamMedium, T.Sub, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 11), Size = UDim2.fromOffset(70, 18), TextXAlignment = Enum.TextXAlignment.Right })
                local hit = New("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), LayoutOrder = 5, Parent = tf })
                local bar = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = T.Off, BorderSizePixel = 0, Parent = hit })
                Corner(bar, 3)
                local fill = New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = T.Accent, BorderSizePixel = 0, Parent = bar })
                Corner(fill, 3)
                local knob = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = T.Text, BorderSizePixel = 0, Parent = bar })
                Corner(knob, 7)
                o._render = function()
                    local r = (mx - mn) == 0 and 0 or (o.Value - mn) / (mx - mn)
                    fill.Size = UDim2.fromScale(r, 1)
                    knob.Position = UDim2.fromScale(r, 0.5)
                    vl.Text = fmt(o.Value, step)
                end
                o._render()
                local dragging = false
                local function setX(x)
                    local w = hit.AbsoluteSize.X
                    if w <= 0 then return end
                    local r = math.clamp((x - hit.AbsolutePosition.X) / w, 0, 1)
                    local nv = clampV(mn + r * (mx - mn))
                    if nv ~= o.Value then o:Set(nv) end
                end
                hit.InputBegan:Connect(function(i)
                    if isPress(i) then
                        dragging = true
                        pcall(function() tab._page.ScrollingEnabled = false end)
                        setX(i.Position.X)
                    end
                end)
                conns[#conns + 1] = UIS.InputChanged:Connect(function(i) if dragging and isMove(i) then setX(i.Position.X) end end)
                conns[#conns + 1] = UIS.InputEnded:Connect(function(i)
                    if dragging and isPress(i) then dragging = false pcall(function() tab._page.ScrollingEnabled = true end) end
                end)
            end)
            function o:Set(v)
                self.Value = clampV(tonumber(v) or mn)
                if self._render then self._render() end
                fire(self, self.Value)
            end
            return o
        end

        function Tab:Dropdown(c)
            local o = newObj(Tab, c, "Dropdown")
            o.Values = c.Values or {}
            o.Value = c.Value
            local valLabel
            local function show() if valLabel then valLabel.Text = o.Value ~= nil and tostring(o.Value) or "-" end end
            addOp(Tab, function(tab)
                local slot, inner = MakeRow(tab, c, 150, true)
                valLabel = Label(inner, "", 13, Enum.Font.GothamMedium, T.Sub, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -28, 0.5, 0), Size = UDim2.fromOffset(120, 20), TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd })
                Label(inner, "v", 12, Enum.Font.GothamBold, T.Sub, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(14, 20), TextXAlignment = Enum.TextXAlignment.Center })
                show()
                inner.Activated:Connect(function()
                    local vals = o.Values
                    local bw = math.min(300, W - 40)
                    local bh = math.min(60 + #vals * 34, math.min(H, 340))
                    popup(bw, bh, function(box, close)
                        Label(box, tostring(c.Title or ""), 14, Enum.Font.GothamBold, T.Text, { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 0, 36), ZIndex = 52 })
                        local sc = New("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(8, 38), Size = UDim2.new(1, -16, 1, -46), ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ZIndex = 52, Parent = box })
                        List(sc, 3)
                        for _, v in ipairs(vals) do
                            local sel = (v == o.Value)
                            local ob = New("TextButton", { Size = UDim2.new(1, 0, 0, 31), BackgroundColor3 = sel and T.Accent or T.Element, BackgroundTransparency = sel and 0.7 or 0.2, Text = tostring(v), TextColor3 = T.Text, TextSize = 13, Font = Enum.Font.GothamMedium, AutoButtonColor = false, ZIndex = 53, Parent = sc })
                            Corner(ob, 7)
                            ob.Activated:Connect(function() o:Select(v) close() end)
                        end
                    end)
                end)
            end)
            function o:Select(v) self.Value = v show() fire(self, v) end
            function o:Set(v) self:Select(v) end
            function o:Refresh(list)
                self.Values = list or {}
                if self.Value == nil or not table.find(self.Values, self.Value) then
                    if self.Value == nil and #self.Values > 0 then self.Value = self.Values[1] end
                end
                show()
            end
            return o
        end

        function Tab:Input(c)
            local o = newObj(Tab, c, "Input")
            o.Value = c.Value or ""
            local box
            addOp(Tab, function(tab)
                local slot, inner = MakeRow(tab, c, 170, false)
                box = New("TextBox", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(150, 28), BackgroundColor3 = T.Bg, BackgroundTransparency = 0.3, Text = tostring(o.Value), PlaceholderText = tostring(c.Placeholder or ""), PlaceholderColor3 = T.Sub, TextColor3 = T.Text, TextSize = 13, Font = Enum.Font.Gotham, ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd, Parent = inner })
                Corner(box, 7) Stroke(box, T.Stroke, 0.5) Pad(box, 8, 0, 8, 0)
                box.FocusLost:Connect(function() o.Value = box.Text fire(o, box.Text) end)
            end)
            function o:Set(v) self.Value = tostring(v or "") if box then box.Text = self.Value end fire(self, self.Value) end
            return o
        end

        function Tab:Keybind(c)
            local o = newObj(Tab, c, "Keybind")
            local v0 = c.Value
            if typeof(v0) == "EnumItem" then v0 = v0.Name end
            o.Value = (type(v0) == "string") and v0 or ""
            local lbl
            local function show(escuchando)
                if not lbl then return end
                lbl.Text = escuchando and "Presiona una tecla..." or (o.Value ~= "" and o.Value or "Ninguna")
                lbl.TextColor3 = escuchando and T.Accent or T.Sub
            end
            addOp(Tab, function(tab)
                local slot, inner = MakeRow(tab, c, 130, true)
                local pill = New("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(116, 26), BackgroundColor3 = T.Bg, BackgroundTransparency = 0.3, BorderSizePixel = 0, Parent = inner })
                Corner(pill, 7) Stroke(pill, T.Stroke, 0.5)
                lbl = Label(pill, "", 12, Enum.Font.GothamMedium, T.Sub, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd })
                show(false)
                local escuchando = false
                inner.Activated:Connect(function()
                    if escuchando then return end
                    escuchando = true
                    show(true)
                    local cn
                    cn = UIS.InputBegan:Connect(function(i)
                        if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
                        cn:Disconnect()
                        escuchando = false
                        local kc = i.KeyCode
                        if kc == Enum.KeyCode.Escape then show(false) return end
                        if kc == Enum.KeyCode.Backspace or kc == Enum.KeyCode.Delete then o:Set("") return end
                        o:Set(kc.Name)
                    end)
                end)
            end)
            function o:Set(k)
                if typeof(k) == "EnumItem" then k = k.Name end
                self.Value = (type(k) == "string") and k or ""
                show(false)
                fire(self, self.Value)
            end
            return o
        end

        function Tab:Colorpicker(c)
            local o = newObj(Tab, c, "Colorpicker")
            o.Value = c.Default or Color3.new(1, 1, 1)
            local sw
            addOp(Tab, function(tab)
                local slot, inner = MakeRow(tab, c, 50, true)
                sw = New("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(32, 20), BackgroundColor3 = o.Value, BorderSizePixel = 0, Parent = inner })
                Corner(sw, 6) Stroke(sw, T.Text, 0.6)
                inner.Activated:Connect(function()
                    popup(236, 214, function(box, close)
                        Label(box, tostring(c.Title or ""), 14, Enum.Font.GothamBold, T.Text, { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 0, 34), ZIndex = 52 })
                        local h, s, v = o.Value:ToHSV()
                        local sv = New("Frame", { Position = UDim2.fromOffset(14, 38), Size = UDim2.fromOffset(208, 120), BackgroundColor3 = Color3.fromHSV(h, 1, 1), BorderSizePixel = 0, ZIndex = 52, Parent = box })
                        Corner(sv, 6)
                        local white = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 53, Parent = sv })
                        Corner(white, 6)
                        New("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = white })
                        local black = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 54, Parent = sv })
                        Corner(black, 6)
                        New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = black })
                        local cur = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, ZIndex = 56, Parent = sv })
                        Corner(cur, 6) Stroke(cur, Color3.new(1, 1, 1), 0, 2)
                        local hue = New("Frame", { Position = UDim2.fromOffset(14, 168), Size = UDim2.fromOffset(208, 14), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 52, Parent = box })
                        Corner(hue, 5)
                        New("UIGradient", { Color = ColorSequence.new({
                            ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)), ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17, 1, 1)),
                            ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33, 1, 1)), ColorSequenceKeypoint.new(0.5, Color3.fromHSV(0.5, 1, 1)),
                            ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67, 1, 1)), ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.83, 1, 1)),
                            ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)) }), Parent = hue })
                        local hcur = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(h, 0.5), Size = UDim2.fromOffset(6, 20), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 54, Parent = hue })
                        Corner(hcur, 3)
                        local function refresh()
                            sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                            cur.Position = UDim2.fromScale(s, 1 - v)
                            hcur.Position = UDim2.fromScale(h, 0.5)
                        end
                        refresh()
                        local function apply() o:Update(Color3.fromHSV(h, s, v)) end
                        local mode
                        local function move(i)
                            if mode == "sv" then
                                s = math.clamp((i.Position.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
                                v = 1 - math.clamp((i.Position.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
                            elseif mode == "h" then
                                h = math.clamp((i.Position.X - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 1)
                            else return end
                            refresh() apply()
                        end
                        local c1 = sv.InputBegan:Connect(function(i) if isPress(i) then mode = "sv" move(i) end end)
                        local c2 = hue.InputBegan:Connect(function(i) if isPress(i) then mode = "h" move(i) end end)
                        local c3 = UIS.InputChanged:Connect(function(i) if mode and isMove(i) then move(i) end end)
                        local c4 = UIS.InputEnded:Connect(function(i) if isPress(i) then mode = nil end end)
                        box.Destroying:Connect(function() c1:Disconnect() c2:Disconnect() c3:Disconnect() c4:Disconnect() end)
                        local ok = New("TextButton", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.fromOffset(208, 24), BackgroundColor3 = T.Accent, BackgroundTransparency = 0.7, Text = "Listo", TextColor3 = T.Text, TextSize = 13, Font = Enum.Font.GothamMedium, AutoButtonColor = false, ZIndex = 52, Parent = box })
                        Corner(ok, 7)
                        ok.Activated:Connect(close)
                    end)
                end)
            end)
            function o:Update(col)
                if typeof(col) == "Color3" then self.Value = col end
                if sw then sw.BackgroundColor3 = self.Value end
                fire(self, self.Value)
            end
            function o:Set(col) self:Update(col) end
            return o
        end
        return Tab
    end

    -- secciones de la barra lateral
    function Window:Tab(tcfg) return makeTab(side, tcfg or {}) end
    function Window:Section(scfg)
        scfg = scfg or {}
        local S = setmetatable({ Opened = scfg.Opened ~= false }, Soft)
        local head = New("TextButton", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = side })
        local hl = Label(head, string.upper(tostring(scfg.Title or "")), 11, Enum.Font.GothamBold, T.Sub, { Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -26, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
        local ch = Label(head, S.Opened and "v" or ">", 11, Enum.Font.GothamBold, T.Sub, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(14, 20), TextXAlignment = Enum.TextXAlignment.Center })
        local holder = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = S.Opened, Parent = side })
        List(holder, 3)
        head.Activated:Connect(function() S.Opened = not S.Opened holder.Visible = S.Opened ch.Text = S.Opened and "v" or ">" end)
        function S:Tab(tcfg) return makeTab(holder, tcfg or {}) end
        return S
    end

    function Window:SetTheme() end
    Window.__select = select
    return Window
end

return Lib
