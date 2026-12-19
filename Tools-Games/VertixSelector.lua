-- Vertix Hub | selector de script (se baja de GitHub: el loader queda chico y rapido de ofuscar). Version con todas las animaciones.
-- Uso: loadstring(game:HttpGet(URL))()({ SCRIPTS = {...}, DIR = "...", FILE_ULT = "...", cargar = function(id, ui) ... end })
return function(cfg)
    local SCRIPTS, DIR, FILE_ULT, cargar = cfg.SCRIPTS, cfg.DIR, cfg.FILE_ULT, cfg.cargar
    local Players = game:GetService("Players")
    local TweenService = game:GetService("TweenService")
    local HttpService = game:GetService("HttpService")
    local Debris = game:GetService("Debris")

    local function mk(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        if parent then o.Parent = parent end
        return o
    end
    local function tw(obj, info, goal) local t = TweenService:Create(obj, info, goal) t:Play() return t end
    local function ti(t, style, dir) return TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out) end
    local function loop(t) return TweenInfo.new(t, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true) end

    local function ultimoElegido()
        local ok, v = pcall(function() if isfile and readfile and isfile(FILE_ULT) then return readfile(FILE_ULT) end end)
        return ok and v or nil
    end
    local function guardarUltimo(id)
        pcall(function()
            if makefolder and isfolder and not isfolder(DIR) then makefolder(DIR) end
            writefile(FILE_ULT, id)
        end)
    end

    local GRAPH = Color3.fromRGB(96, 56, 168)
    local LILA = Color3.fromRGB(182, 154, 240)
    local VIOLETA = Color3.fromRGB(150, 100, 235)
    local NIEVE = Color3.fromRGB(240, 235, 252)
    local LAV = Color3.fromRGB(170, 160, 205)
    local ERR = Color3.fromRGB(255, 140, 160)
    local VERDE = Color3.fromRGB(150, 255, 190)

    local PH = 262
    local gui = mk("ScreenGui", { Name = "VertixSelector", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9999 })
    do
        local okH, hui = pcall(function() return gethui and gethui() end)
        if not pcall(function() gui.Parent = (okH and hui) or game:GetService("CoreGui") end) then
            gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
        end
    end

    local Panel = mk("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(440, PH),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Active = true, Draggable = true, ClipsDescendants = true,
    }, gui)
    mk("UICorner", { CornerRadius = UDim.new(0, 14) }, Panel)
    local pStroke = mk("UIStroke", { Thickness = 1.5, Color = Color3.new(1, 1, 1) }, Panel)
    local pGrad = mk("UIGradient", {
        Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, GRAPH), ColorSequenceKeypoint.new(0.5, LILA), ColorSequenceKeypoint.new(1, VIOLETA) }),
    }, pStroke)
    tw(pGrad, TweenInfo.new(6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 })
    mk("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 26, 58)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(46, 32, 82)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(26, 20, 46)),
        }),
        Rotation = 70,
    }, Panel)

    local function fit()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        return math.clamp(math.min(vp.X / 480, vp.Y / (PH + 28)), 0.5, 1.15)
    end
    local popScale = mk("UIScale", { Scale = fit() * 0.8 }, Panel)
    tw(popScale, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = fit() })

    -- brillo suave arriba y puntitos de luz (pocos y livianos)
    do
        local g = mk("Frame", { Size = UDim2.new(1, 0, 0, 90), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2 }, Panel)
        mk("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.84), NumberSequenceKeypoint.new(1, 1) }), Rotation = 90 }, g)
        local cols = { GRAPH, LILA, VIOLETA, NIEVE }
        local n = 21
        for i = 0, n - 1 do
            local x = 10 + i * ((440 - 20) / (n - 1))
            local sag = math.sin(i / (n - 1) * math.pi) * 4
            local dot = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(x, 4 + sag), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = cols[i % #cols + 1], BorderSizePixel = 0, ZIndex = 7 }, Panel)
            mk("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
            task.delay((i % 7) * 0.13, function()
                if dot.Parent then tw(dot, TweenInfo.new(0.7 + (i % 3) * 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 0.7 }) end
            end)
        end
        -- particulas lilas cayendo
        for _ = 1, 30 do
            local sz = math.random(2, 4)
            local px, py0 = math.random(), math.random()
            local f = mk("Frame", { Position = UDim2.new(px, 0, py0, 0), Size = UDim2.fromOffset(sz, sz), BackgroundColor3 = LILA, BackgroundTransparency = 0.25 + math.random() * 0.5, BorderSizePixel = 0, ZIndex = 4 }, Panel)
            mk("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
            tw(f, TweenInfo.new(5 + math.random() * 6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {
                Position = UDim2.new(math.clamp(px + (math.random() - 0.5) * 0.16, 0, 1), 0, 1.04, 0),
            })
        end
        -- gema dibujada junto al titulo
        local gem = mk("Frame", { Position = UDim2.fromOffset(14, 17), Size = UDim2.fromOffset(34, 40), BackgroundTransparency = 1, ZIndex = 10 }, Panel)
        local function rombo(sz, y, col)
            local d = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, y), Size = UDim2.fromOffset(sz, sz), Rotation = 45, BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 10 }, gem)
            mk("UICorner", { CornerRadius = UDim.new(0, 3) }, d)
            return d
        end
        rombo(24, 26, GRAPH) rombo(17, 20, VIOLETA)
        tw(rombo(8, 14, NIEVE), loop(0.9), { BackgroundTransparency = 0.5, Rotation = 90 })
        tw(gem, loop(2.2), { Rotation = 4 })
    end

    local Titulo = mk("TextLabel", {
        Position = UDim2.fromOffset(52, 17), Size = UDim2.fromOffset(240, 28), BackgroundTransparency = 1,
        Text = "Vertix Hub", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.Fondamento, TextSize = 26,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10,
    }, Panel)
    mk("UIStroke", { Thickness = 1.2, Color = Color3.fromRGB(70, 36, 130), Transparency = 0.2 }, Titulo)
    local tGrad = mk("UIGradient", {
        Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(214, 190, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)) }),
        Offset = Vector2.new(-1, 0),
    }, Titulo)
    tw(tGrad, TweenInfo.new(2.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Offset = Vector2.new(1, 0) })

    local SUB_INI = "Elige el script que vas a usar"
    local Subtitulo = mk("TextLabel", {
        Position = UDim2.fromOffset(53, 44), Size = UDim2.new(1, -120, 0, 14), BackgroundTransparency = 1,
        Text = SUB_INI, TextColor3 = LAV, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10,
    }, Panel)

    local cerrando = false
    local function cerrar()
        if cerrando then return end
        cerrando = true
        tw(popScale, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0 })
        task.wait(0.3)
        pcall(function() gui:Destroy() end)
    end

    -- boton cerrar (la X gira al pasar el cursor)
    do
        local x = mk("TextButton", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 22), Size = UDim2.fromOffset(24, 24),
            BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.82, Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 20,
        }, Panel)
        mk("UICorner", { CornerRadius = UDim.new(1, 0) }, x)
        mk("UIStroke", { Thickness = 1, Color = Color3.new(1, 1, 1), Transparency = 0.6 }, x)
        local xs = mk("UIScale", { Scale = 1 }, x)
        local bars = {}
        for _, rot in ipairs({ 45, -45 }) do
            bars[#bars + 1] = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(12, 2), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Rotation = rot, ZIndex = 21 }, x)
        end
        x.MouseEnter:Connect(function()
            tw(x, ti(0.15), { BackgroundColor3 = GRAPH, BackgroundTransparency = 0 })
            tw(xs, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.15 })
            for _, b in ipairs(bars) do tw(b, ti(0.2), { Rotation = b.Rotation + 90 }) end
        end)
        x.MouseLeave:Connect(function()
            tw(x, ti(0.15), { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.82 })
            tw(xs, ti(0.2), { Scale = 1 })
            bars[1].Rotation = 45 bars[2].Rotation = -45
        end)
        x.Activated:Connect(function() task.spawn(cerrar) end)
    end
    do   -- separador
        local sep = mk("Frame", { Position = UDim2.fromOffset(20, 62), Size = UDim2.new(1, -40, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 10 }, Panel)
        mk("UIGradient", {
            Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, GRAPH), ColorSequenceKeypoint.new(0.5, LILA), ColorSequenceKeypoint.new(1, VIOLETA) }),
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.15), NumberSequenceKeypoint.new(0.8, 0.15), NumberSequenceKeypoint.new(1, 1) }),
        }, sep)
    end

    -- ========== lista ==========
    local list = mk("ScrollingFrame", {
        Position = UDim2.fromOffset(16, 68), Size = UDim2.new(1, -32, 0, 146), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 10,
        ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 4,
        ScrollBarImageColor3 = Color3.new(1, 1, 1), ScrollBarImageTransparency = 0.5,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ClipsDescendants = true,
    }, Panel)
    mk("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 9) }, list)
    mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)

    local function isHere(entry)
        for _, id in ipairs(entry.placeIds or {}) do if game.PlaceId == id then return true end end
        for _, id in ipairs(entry.universeIds or {}) do if game.GameId == id then return true end end
        return false
    end
    local ult = ultimoElegido()
    local ordered = {}
    for _, e in ipairs(SCRIPTS) do if isHere(e) then ordered[#ordered + 1] = e end end
    for _, e in ipairs(SCRIPTS) do if not isHere(e) and e.id == ult then ordered[#ordered + 1] = e end end
    for _, e in ipairs(SCRIPTS) do if not isHere(e) and e.id ~= ult then ordered[#ordered + 1] = e end end

    -- ===== miniaturas de los juegos (sin iconos dibujados) =====
    -- 1) si ya esta guardada en el dispositivo, sale al instante; 2) si no, se muestra la miniatura directa de Roblox
    -- y en segundo plano se baja y se guarda (una sola consulta para los 4 juegos) para que la proxima vez sea instantanea.
    local function ruta(uni) return DIR .. "/img_" .. uni .. ".png" end
    local urls, urlsEstado = {}, 0   -- 0 sin pedir, 1 pidiendo, 2 listo
    local function obtenerUrls()
        if urlsEstado == 2 then return urls end
        if urlsEstado == 1 then
            while urlsEstado ~= 2 do task.wait(0.05) end
            return urls
        end
        urlsEstado = 1
        pcall(function()
            local unis = {}
            for _, e in ipairs(SCRIPTS) do if e.universeIds and e.universeIds[1] then unis[#unis + 1] = e.universeIds[1] end end
            local api = "https://thumbnails.roblox.com/v1/games/icons?universeIds=" .. table.concat(unis, ",")
                .. "&returnPolicy=PlaceHolder&size=150x150&format=Png&isCircular=false"
            local data = HttpService:JSONDecode(game:HttpGet(api))
            for _, d in ipairs(data and data.data or {}) do
                if d.imageUrl then urls[tostring(d.targetId)] = d.imageUrl end
            end
        end)
        urlsEstado = 2
        return urls
    end
    local function ponerIcono(uni, img)
        local guardado = false
        pcall(function()
            if isfile and getcustomasset and isfile(ruta(uni)) then
                img.Image = getcustomasset(ruta(uni))
                guardado = true
            end
        end)
        if guardado then return end
        pcall(function() img.Image = "rbxthumb://type=GameIcon&id=" .. uni .. "&w=150&h=150" end)
        task.spawn(function()
            pcall(function()
                if not (writefile and getcustomasset) then return end
                local u = obtenerUrls()[tostring(uni)]
                if not u then return end
                if makefolder and isfolder and not isfolder(DIR) then makefolder(DIR) end
                writefile(ruta(uni), game:HttpGet(u))
                if img.Parent and img.Image == "rbxthumb://type=GameIcon&id=" .. uni .. "&w=150&h=150" and not img.IsLoaded then
                    img.Image = getcustomasset(ruta(uni))   -- la directa no cargo a tiempo: usa la descargada
                end
            end)
        end)
    end

    local cards = {}
    local chosen = false
    local seleccion = nil

    local function chispas(frame, n)
        local ap = frame.AbsolutePosition + frame.AbsoluteSize / 2 - Panel.AbsolutePosition
        local k = math.max(popScale.Scale, 0.1)
        local cx, cy = ap.X / k, ap.Y / k
        local cols = { GRAPH, LILA, VIOLETA, NIEVE }
        for _ = 1, n or 14 do
            local e = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy), Size = UDim2.fromOffset(math.random(3, 6), math.random(3, 6)), BackgroundColor3 = cols[math.random(1, #cols)], BorderSizePixel = 0, Rotation = math.random(0, 90), ZIndex = 40 }, Panel)
            local a, d = math.random() * math.pi * 2, 30 + math.random() * 70
            tw(e, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(cx + math.cos(a) * d, cy + math.sin(a) * d + 18), BackgroundTransparency = 1, Rotation = e.Rotation + 180 })
            Debris:AddItem(e, 0.9)
        end
    end
    local function pintarSel()
        for _, o in ipairs(cards) do
            local on = (seleccion == o)
            tw(o.card, ti(0.2), { BackgroundColor3 = on and Color3.fromRGB(98, 60, 172) or o.base, BackgroundTransparency = on and 0.05 or 0.12 })
            tw(o.stroke, ti(0.2), { Color = on and Color3.new(1, 1, 1) or o.strokeCol, Transparency = on and 0 or 0.5, Thickness = on and 2 or 1 })
            tw(o.accent, ti(0.2), { BackgroundColor3 = on and NIEVE or o.accCol, Size = on and UDim2.new(0, 6, 1, 0) or UDim2.new(0, 4, 1, 0) })
            tw(o.check, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = on and UDim2.fromOffset(18, 18) or UDim2.fromOffset(0, 0) })
        end
    end

    for i, entry in ipairs(ordered) do
        local here = isHere(entry)
        local c = { entry = entry }
        c.base = Color3.fromRGB(34, 26, 58)
        c.strokeCol = Color3.fromRGB(140, 110, 210)
        c.accCol = (i % 2 == 0) and VIOLETA or GRAPH
        local card = mk("TextButton", { LayoutOrder = i, Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = c.base, BackgroundTransparency = 1, AutoButtonColor = false, Text = "", BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 10 }, list)
        mk("UICorner", { CornerRadius = UDim.new(0, 11) }, card)
        local stroke = mk("UIStroke", { Thickness = 1, Color = c.strokeCol, Transparency = 0.5 }, card)
        local scale = mk("UIScale", { Scale = 0.85 }, card)
        c.card, c.stroke = card, stroke
        task.delay(0.25 + i * 0.12, function()
            if scale.Parent then
                tw(scale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
                tw(card, TweenInfo.new(0.35), { BackgroundTransparency = 0.12 })
            end
        end)
        c.accent = mk("Frame", { Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = c.accCol, BorderSizePixel = 0, ZIndex = 12 }, card)

        -- cuadro de la imagen del juego (esquinas redondeadas)
        local tile = mk("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = Color3.fromRGB(52, 38, 92), BorderSizePixel = 0, ZIndex = 11 }, card)
        mk("UICorner", { CornerRadius = UDim.new(0, 9) }, tile)
        mk("UIStroke", { Thickness = 1, Color = Color3.new(1, 1, 1), Transparency = 0.6 }, tile)
        local img = mk("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, ZIndex = 13 }, tile)
        mk("UICorner", { CornerRadius = UDim.new(0, 9) }, img)
        local uni = entry.universeIds and entry.universeIds[1]
        if uni then task.spawn(ponerIcono, uni, img) end

        mk("TextLabel", {
            Position = UDim2.fromOffset(54, 6), Size = UDim2.new(1, -90, 0, 18), BackgroundTransparency = 1, Text = entry.nombre, Font = Enum.Font.GothamBold,
            TextSize = 14, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 11,
        }, card)
        mk("TextLabel", {
            Position = UDim2.fromOffset(54, 25), Size = UDim2.new(1, -90, 0, 14), BackgroundTransparency = 1,
            Text = here and ("DETECTADO  -  " .. entry.sub) or ((entry.id == ult) and ("Ultimo usado  -  " .. entry.sub) or entry.sub),
            Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = here and VERDE or Color3.fromRGB(214, 206, 238),
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 11,
        }, card)

        -- marca de seleccion (circulo con palomita dibujada)
        c.check = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -20, 0.5, 0), Size = UDim2.fromOffset(0, 0), BackgroundColor3 = NIEVE, BorderSizePixel = 0, ZIndex = 14 }, card)
        mk("UICorner", { CornerRadius = UDim.new(1, 0) }, c.check)
        mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.38, 0.58), Size = UDim2.fromOffset(5, 2), Rotation = 45, BackgroundColor3 = Color3.fromRGB(70, 36, 130), BorderSizePixel = 0, ZIndex = 15 }, c.check)
        mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.58, 0.5), Size = UDim2.fromOffset(9, 2), Rotation = -50, BackgroundColor3 = Color3.fromRGB(70, 36, 130), BorderSizePixel = 0, ZIndex = 15 }, c.check)

        local function destello()
            local sh = mk("Frame", { Position = UDim2.fromOffset(-60, -20), Size = UDim2.fromOffset(30, 120), Rotation = 20, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.8, BorderSizePixel = 0, ZIndex = 13 }, card)
            tw(sh, TweenInfo.new(0.6, Enum.EasingStyle.Quad), { Position = UDim2.fromOffset(460, -20) })
            Debris:AddItem(sh, 0.7)
        end
        card.MouseEnter:Connect(function()
            if chosen then return end
            if seleccion ~= c then tw(card, ti(0.15), { BackgroundColor3 = Color3.fromRGB(58, 42, 100), BackgroundTransparency = 0.05 }) end
            tw(scale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.025 })
            destello()
        end)
        card.MouseLeave:Connect(function()
            if chosen then return end
            if seleccion ~= c then tw(card, ti(0.2), { BackgroundColor3 = c.base, BackgroundTransparency = 0.12 }) end
            tw(scale, ti(0.2), { Scale = 1 })
        end)
        card.Activated:Connect(function()
            if chosen then return end
            seleccion = c
            pintarSel()
            tw(scale, TweenInfo.new(0.08), { Scale = 0.96 })
            task.delay(0.08, function() if scale.Parent then tw(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }) end end)
            chispas(card, 10)
            Subtitulo.Text = "Seleccionado: " .. entry.nombre
            Subtitulo.TextColor3 = Color3.fromRGB(236, 224, 255)
        end)
        cards[#cards + 1] = c
        if i == 1 then seleccion = c end
    end
    pintarSel()
    if seleccion then
        Subtitulo.Text = "Seleccionado: " .. seleccion.entry.nombre
        Subtitulo.TextColor3 = Color3.fromRGB(236, 224, 255)
    end

    -- ========== pantalla de carga ==========
    local Carga = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 50 }, Panel)
    mk("UICorner", { CornerRadius = UDim.new(0, 10) }, Carga)
    mk("UIGradient", {
        Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 26, 58)), ColorSequenceKeypoint.new(0.55, Color3.fromRGB(52, 36, 94)), ColorSequenceKeypoint.new(1, Color3.fromRGB(26, 20, 46)) }),
        Rotation = 70,
    }, Carga)
    local CT = mk("TextLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 26), Size = UDim2.new(1, -40, 0, 46), BackgroundTransparency = 1, Text = "Vertix Hub", Font = Enum.Font.Fondamento, TextSize = 40, TextColor3 = Color3.new(1, 1, 1), TextTransparency = 1, ZIndex = 52 }, Carga)
    mk("UIStroke", { Thickness = 1.4, Color = Color3.fromRGB(70, 36, 130), Transparency = 0.2 }, CT)
    local CargaTxt = mk("TextLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 150), Size = UDim2.new(1, -40, 0, 18), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = Color3.fromRGB(232, 224, 250), TextTransparency = 1, ZIndex = 52 }, Carga)
    local ring = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 178), Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1, ZIndex = 52 }, Carga)
    mk("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
    local rs = mk("UIStroke", { Thickness = 2.5, Color = Color3.new(1, 1, 1), Transparency = 1 }, ring)
    mk("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.55, 0.15), NumberSequenceKeypoint.new(0.56, 1), NumberSequenceKeypoint.new(1, 1) }) }, rs)
    local spinT
    local function mostrarCarga(txt, err)
        CargaTxt.Text = txt
        CargaTxt.TextColor3 = err and ERR or Color3.fromRGB(232, 224, 250)
        if not Carga.Visible then
            Carga.Visible = true
            tw(Carga, TweenInfo.new(0.35), { BackgroundTransparency = 0 })
            tw(CT, TweenInfo.new(0.45), { TextTransparency = 0 })
            tw(CargaTxt, TweenInfo.new(0.45), { TextTransparency = 0 })
            rs.Transparency = 0
            ring.Rotation = 0
            spinT = tw(ring, TweenInfo.new(0.9, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 })
        end
        if err and spinT then spinT:Cancel() rs.Transparency = 1 end
    end
    local function ocultarCarga()
        if not Carga.Visible then return end
        if spinT then spinT:Cancel() end
        tw(Carga, TweenInfo.new(0.2), { BackgroundTransparency = 1 })
        tw(CT, TweenInfo.new(0.15), { TextTransparency = 1 })
        tw(CargaTxt, TweenInfo.new(0.15), { TextTransparency = 1 })
        rs.Transparency = 1
        task.delay(0.22, function() Carga.Visible = false end)
    end

    -- ========== boton CARGAR y pie ==========
    do
        local btn = mk("TextButton", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 218), Size = UDim2.fromOffset(150, 26), BackgroundColor3 = Color3.new(1, 1, 1), Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 12, ClipsDescendants = true }, Panel)
        mk("UICorner", { CornerRadius = UDim.new(1, 0) }, btn)
        mk("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 100, 235)), ColorSequenceKeypoint.new(1, Color3.fromRGB(86, 48, 160)) }), Rotation = 90 }, btn)
        local bs = mk("UIStroke", { Thickness = 1.5, Color = Color3.new(1, 1, 1), Transparency = 0.35 }, btn)
        local bsc = mk("UIScale", { Scale = 1 }, btn)
        local lbl = mk("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "CARGAR", Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), ZIndex = 15 }, btn)
        mk("UIStroke", { Thickness = 1, Color = Color3.fromRGB(50, 24, 100), Transparency = 0.4 }, lbl)
        task.spawn(function()   -- brillo que cruza cada pocos segundos
            while btn.Parent do
                task.wait(2.6)
                if not btn.Parent then break end
                local sh = mk("Frame", { Position = UDim2.fromOffset(-50, -10), Size = UDim2.fromOffset(28, 70), Rotation = 20, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 14 }, btn)
                tw(sh, TweenInfo.new(0.7, Enum.EasingStyle.Quad), { Position = UDim2.fromOffset(240, -10) })
                Debris:AddItem(sh, 0.8)
            end
        end)
        tw(bs, loop(1.2), { Transparency = 0.05 })
        btn.MouseEnter:Connect(function() if not chosen then tw(bsc, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.07 }) end end)
        btn.MouseLeave:Connect(function() tw(bsc, ti(0.2), { Scale = 1 }) end)

        local ui = {}
        ui.estado = function(txt, err)
            if not gui.Parent then return end
            mostrarCarga(txt, err)
        end
        ui.cerrar = cerrar
        btn.Activated:Connect(function()
            if chosen or not seleccion then return end
            tw(bsc, TweenInfo.new(0.08), { Scale = 0.92 })
            task.delay(0.08, function() if bsc.Parent then tw(bsc, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }) end end)
            chispas(btn, 22)
            chosen = true
            lbl.Text = "CARGANDO..."
            local entry = seleccion.entry
            guardarUltimo(entry.id)
            ui.estado("Verificando...")
            task.spawn(function()
                local ok, res = pcall(cargar, entry.id, ui)
                if ok and res then return end   -- el script ya se esta ejecutando y la ventana se cerro
                task.wait(2)
                if gui.Parent and not cerrando then
                    ocultarCarga()
                    chosen = false
                    lbl.Text = "CARGAR"
                    Subtitulo.Text = SUB_INI
                    Subtitulo.TextColor3 = LAV
                end
            end)
        end)
    end
    local detectado
    for _, e in ipairs(SCRIPTS) do if isHere(e) then detectado = e.nombre break end end
    mk("TextLabel", {
        Position = UDim2.fromOffset(20, 246), Size = UDim2.new(1, -150, 0, 14), BackgroundTransparency = 1,
        Text = detectado and ("Juego detectado: " .. detectado) or "Elige el script que quieres usar",
        Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = detectado and VERDE or LAV, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10,
    }, Panel)
    mk("TextLabel", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 246), Size = UDim2.fromOffset(120, 14), BackgroundTransparency = 1,
        Text = "By Cat", Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = LAV, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 10,
    }, Panel)
end
