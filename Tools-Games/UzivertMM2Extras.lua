local A = _G.UZ_API
if not A then return end
local Pg, crearPagina, COLORES, crearBoton, crearToggle, guardarConfig, crearSelector, crearSlider, CONFIG = A.Pg, A.crearPagina, A.COLORES, A.crearBoton, A.crearToggle, A.guardarConfig, A.crearSelector, A.crearSlider, A.CONFIG
local gema, AZUL, TS, Debris, Players, YO = A.gema, A.AZUL, A.TS, A.Debris, A.Players, A.YO
        local P = { fxOn = CONFIG.PremFxOn or false, fx = CONFIG.PremFx or "Rayo" }
        -- efectos al matar (solo los ves tu)
        local function emisor(parent, c1, c2, n)
            local e = Instance.new("ParticleEmitter")
            e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
            e.Color = ColorSequence.new(c1, c2)
            e.Size = NumberSequence.new(1.4, 0)
            e.Lifetime = NumberRange.new(0.5, 1.1)
            e.Speed = NumberRange.new(18, 38)
            e.SpreadAngle = Vector2.new(180, 180)
            e.LightEmission = 1
            e.Rate = 0
            e.Parent = parent
            e:Emit(n)
        end
        local function efecto(ch, tipo)
            local root = ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Head")
            if not root then return end
            local p0 = root.Position
            if tipo == "Rayo" then
                local b = Instance.new("Part")
                b.Anchored, b.CanCollide, b.CastShadow = true, false, false
                b.Material = Enum.Material.Neon
                b.Color = Color3.fromRGB(190, 225, 255)
                b.Size = Vector3.new(0.9, 90, 0.9)
                b.CFrame = CFrame.new(p0 + Vector3.new(0, 45, 0))
                b.Parent = workspace
                local l = Instance.new("PointLight", b)
                l.Brightness, l.Range, l.Color = 8, 30, AZUL
                TS:Create(b, TweenInfo.new(0.6), { Transparency = 1, Size = Vector3.new(0.1, 90, 0.1) }):Play()
                Debris:AddItem(b, 0.8)
                local a = Instance.new("Part")
                a.Anchored, a.CanCollide, a.Transparency, a.Size = true, false, 1, Vector3.one
                a.CFrame = CFrame.new(p0)
                a.Parent = workspace
                emisor(a, Color3.fromRGB(255, 255, 255), AZUL, 25)
                Debris:AddItem(a, 1.5)
            elseif tipo == "Explosion" then
                local a = Instance.new("Part")
                a.Anchored, a.CanCollide, a.Transparency, a.Size = true, false, 1, Vector3.one
                a.CFrame = CFrame.new(p0)
                a.Parent = workspace
                emisor(a, Color3.fromRGB(255, 190, 60), Color3.fromRGB(255, 50, 20), 70)
                Debris:AddItem(a, 1.6)
            elseif tipo == "Congelar" then
                for _, d in ipairs(ch:GetDescendants()) do
                    if d:IsA("BasePart") then
                        pcall(function()
                            d.Anchored = true
                            d.Material = Enum.Material.Ice
                            d.Color = Color3.fromRGB(150, 215, 255)
                        end)
                    end
                end
                local a = Instance.new("Part")
                a.Anchored, a.CanCollide, a.Transparency, a.Size = true, false, 1, Vector3.one
                a.CFrame = CFrame.new(p0)
                a.Parent = workspace
                emisor(a, Color3.fromRGB(230, 250, 255), AZUL, 20)
                Debris:AddItem(a, 1.5)
            elseif tipo == "Desintegrar" then
                for _, d in ipairs(ch:GetDescendants()) do
                    if d:IsA("BasePart") then
                        pcall(function()
                            d.Anchored = true
                            TS:Create(d, TweenInfo.new(1), { Transparency = 1, Size = d.Size * 0.3 }):Play()
                        end)
                    elseif d:IsA("Decal") then
                        pcall(function() TS:Create(d, TweenInfo.new(1), { Transparency = 1 }):Play() end)
                    end
                end
                local a = Instance.new("Part")
                a.Anchored, a.CanCollide, a.Transparency, a.Size = true, false, 1, Vector3.one
                a.CFrame = CFrame.new(p0)
                a.Parent = workspace
                emisor(a, Color3.fromRGB(90, 90, 100), Color3.fromRGB(20, 20, 25), 50)
                Debris:AddItem(a, 1.6)
            end
        end
        local function tiene(plr, tool)
            local ch, bp = plr.Character, plr:FindFirstChildOfClass("Backpack")
            return (ch and ch:FindFirstChild(tool)) or (bp and bp:FindFirstChild(tool))
        end
        local function vigilar(plr)
            if plr == YO then return end
            local function hook(ch)
                local hum = ch:WaitForChild("Humanoid", 5)
                if not hum then return end
                hum.Died:Connect(function()
                    if not P.fxOn then return end
                    local mio = false
                    if tiene(YO, "Knife") then mio = true
                    elseif tiene(YO, "Gun") and (ch:FindFirstChild("Knife") or tiene(plr, "Knife")) then mio = true end
                    if mio then pcall(efecto, ch, P.fx) end
                end)
            end
            if plr.Character then task.spawn(hook, plr.Character) end
            plr.CharacterAdded:Connect(hook)
        end
        for _, p in ipairs(Players:GetPlayers()) do vigilar(p) end
        Players.PlayerAdded:Connect(vigilar)

;task.spawn(function()
    local okS, errS = pcall(function()
--[[
    MM2 — Spawner + Weapon Visualizer  (self-contained, client-side)
    ----------------------------------------------------------------
    • Type a weapon name -> spawns it into your inventory (client-side).
    • Equip it from the NORMAL MM2 inventory -> it renders on your character
      with the real mesh / size / effects. No GUI equip button.

    Why this version works where the last didn't:
      The live MM2 inventory (InventoryModule) equips by writing
      ProfileData.Weapons.Equipped and firing the remote DIRECTLY — it never
      calls EquipService.EquipItem, so EquippedChanged never fired. This build
      instead POLLS ProfileData.Weapons.Equipped, which every equip path writes
      to, so it catches the equip no matter which inventory the game uses.

    All mesh data is embedded below (no external meshes.lua needed).

    Reality check (FilteringEnabled): client-side only — only you see it; it
    can't be used for real combat. The spawn itself is a local ProfileData spoof.
--]]

local CONFIG = {
    InjectParticles = true,   -- ParticleEmitter / Fire / Smoke / Sparkles / Lights
    HideOriginal    = true,   -- hide your real held weapon so only the spawn shows
    PollRate        = 0.1,    -- how often to check for an equip change (seconds)
}

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InsertService     = game:GetService("InsertService")
local LocalPlayer       = Players.LocalPlayer

-- (se quito setthreadidentity: bajaba los permisos del hub entero)

-- re-runnable: tear down any previous instance
if _G.__MM2Viz and _G.__MM2Viz.destroy then pcall(_G.__MM2Viz.destroy) end
local SELF = { conns = {} }
_G.__MM2Viz = SELF

local ClientServices = ReplicatedStorage:WaitForChild("ClientServices")
local EquipService = require(ClientServices:WaitForChild("EquipService"))
local Sync         = require(ReplicatedStorage:WaitForChild("Database"):WaitForChild("Sync"))
local ProfileData  = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("ProfileData"))
local WeaponDB     = Sync.Weapons -- == Sync.Item (full weapon database)
local Remotes      = ReplicatedStorage:WaitForChild("Remotes")
local InvDataChanged = Remotes:WaitForChild("Inventory"):WaitForChild("InventoryDataChanged")

-------------------------------------------------------------------------------
-- Embedded weapon mesh data (scraped from the game)
-------------------------------------------------------------------------------
local MESHES_OLD =
{
    ["Gingerscope"] = {
        Complete = true,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(143, 34, 34),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://15374602183",
    Reflectance = 0,
    Size = Vector3.new(0.2697, 1.2582, 4.2087),
    TextureID = "rbxassetid://15409041564",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "Scope",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(129, 181, 204),
    Material = Enum.Material.Glass,
    MeshId = "rbxassetid://15374679651",
    Reflectance = 1,
    Size = Vector3.new(0.1871, 0.1871, 1.4135),
    TextureID = "",
    Transparency = 0.35,
},
},
    {
    Class = "Beam",
    Name = "CustomBeam",
    Props = {
    Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)) }),
    LightEmission = 1,
    Texture = "rbxassetid://15374653796",
    TextureLength = 1.5,
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(1, 0, 0) }),
    Width0 = 1,
    Width1 = 1,
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Christmas",
    FX = true,
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=15666596216",
    ItemID = 15666469505,
    ItemName = "Gingerscope",
    ItemType = "Gun",
    Rarity = "Ancient",
    Year = "2023",
},
    },
    ["Harvester"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://7775027413",
    Reflectance = 0,
    Size = Vector3.new(2.2448, 0.6549, 2.88),
    TextureID = "http://www.roblox.com/asset/?id=7775245551",
    Transparency = 0,
},
},
    {
    Class = "Beam",
    Name = "CustomBeam",
    Props = {
    Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 0)), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 0)) }),
    LightEmission = 0.5,
    Texture = "",
    TextureLength = 1,
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5, 0), NumberSequenceKeypoint.new(1, 0.5, 0) }),
    Width0 = 0.2,
    Width1 = 0.2,
},
},
},
        MeshCount = 0,
        Meta = {
    Angles = {
    X = 0.6109,
    Y = 3.1416,
    Z = 1.5708,
},
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=7800847534",
    ItemID = 7800847534,
    ItemName = "Harvester",
    ItemType = "Gun",
    Rarity = "Ancient",
    Year = "2021",
},
    },
    ["Icepiercer"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://7775027413",
    Reflectance = 0,
    Size = Vector3.new(2.2448, 0.6549, 2.88),
    TextureID = "http://www.roblox.com/asset/?id=7775245551",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=11874071041",
    ItemID = 11874071041,
    ItemName = "Icepiercer",
    ItemType = "Gun",
    Rarity = "Ancient",
    Year = "2022",
},
    },
    ["Amerilaser"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.6, 1, 1.8),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=116657254",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.7, 0.7),
    TextureId = "https://www.roblox.com/asset/?id=445884341",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = -2.1817,
    Y = 0,
    Z = 0,
},
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=446050753",
    ItemID = 446050753,
    ItemName = "Amerilaser",
    ItemType = "Gun",
    Rarity = "Godly",
},
    },
    ["BaubleChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4842, 1.3751, 2.0852),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://107813118898769",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0471, 0.0471, 0.0471),
    TextureId = "rbxassetid://137012201908941",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 11, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://129391884956433",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=137938731902685",
    ItemID = 84481559639371,
    ItemName = "Bauble",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2024",
},
    },
    ["Bauble"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4842, 1.3751, 2.0852),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://107813118898769",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0471, 0.0471, 0.0471),
    TextureId = "rbxassetid://137012201908941",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=84481559639371",
    ItemID = 84481559639371,
    ItemName = "Bauble",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2024",
},
    },
    ["Blaster"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.8, 2, 3.1),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=92656610",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.4, 0.45, 0.5),
    TextureId = "https://www.roblox.com/asset/?id=386269992",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = 4.0143,
    Y = 0,
    Z = 0,
},
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=386277381",
    ItemID = 386277381,
    ItemName = "Blaster",
    ItemType = "Gun",
    Rarity = "Godly",
},
    },
    ["BlizzardChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4211, 1.4348, 2.0708),
    Transparency = 0,
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 17, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://110354859513948",
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://77235373292363",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0433, 0.0433, 0.0433),
    TextureId = "rbxassetid://97280881789656",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "rbxassetid://97865938907417",
    ItemID = 88928894807422,
    ItemName = "Blizzard",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["Blossom_G"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.6061, 0.2658, 1.1624),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://12322809632",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0476, 0.0441, 0.0438),
    TextureId = "rbxassetid://12322809917",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=12339377105",
    ItemID = 12339377105,
    ItemName = "Blossom",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["AuroraGun"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(143, 34, 34),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://16070198638",
    Reflectance = 0,
    Size = Vector3.new(0.4591, 1.3549, 2.3463),
    TextureID = "rbxassetid://107873598804292",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=108635848059846",
    ItemID = 108635848059846,
    ItemName = "Borealis",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2024",
},
    },
    ["Constellation"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://124598402927958",
    Reflectance = 0,
    Size = Vector3.new(0.5372, 1.583, 2.3671),
    TextureID = "rbxassetid://79010754957272",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=114197436469014",
    ItemID = 114197436469014,
    ItemName = "Constellation",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2024",
},
    },
    ["ConstellationChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.537, 1.583, 2.367),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://124598402927958",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.1012, 0.1012, 0.1012),
    TextureId = "rbxassetid://123603327635244",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 21, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://97672028439457",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=98517109155878",
    ItemID = 114197436469014,
    ItemName = "Constellation",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2024",
},
    },
    ["Darkbringer"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.45, 1.26, 1.7),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://4730813852",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0384, 0.035, 0.035),
    TextureId = "rbxassetid://4728494788",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = 3.7525,
    Y = 0,
    Z = 0,
},
    Image = "http://www.roblox.com/asset/?id=4751387674",
    ItemID = 4749071819,
    ItemName = "Darkbringer",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["ChromaDarkbringer"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4266, 1.37, 1.65),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://4730813852",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0364, 0.035, 0.035),
    TextureId = "rbxassetid://4728494788",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 9, 0),
    Face = Enum.NormalId.Back,
    Texture = "rbxassetid://5278766434",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = 3.7525,
    Y = 0,
    Z = 0,
},
    Chroma = true,
    Image = "http://www.roblox.com/asset/?id=4751507011",
    ItemID = 4751501078,
    ItemName = "Darkbringer",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["Darkshot"] = {
        Complete = false,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 0.8, 2),
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=15080280688",
    ItemID = 15080280688,
    ItemName = "Darkshot",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2023",
},
    },
    ["ElderwoodGun"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://4210029922",
    Reflectance = 0,
    Size = Vector3.new(1.49, 1.132, 0.3587),
    TextureID = "http://www.roblox.com/asset/?id=4210038158",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Angles = {
    X = 2.7925,
    Y = 1.5708,
    Z = 0.7854,
},
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=4468571736",
    ItemID = 4211142894,
    ItemName = "Elderwood Revolver",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2019",
},
    },
    ["TreeGun2023Chroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(255, 56, 0),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.833, 1.384, 2.519),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://15408863676",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.021, 0.021, 0.0205),
    TextureId = "",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Decal",
    Props = {
    Color3 = Color3.fromRGB(255, 255, 255),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://15694616343",
    Transparency = 0.8,
},
},
    {
    Class = "Decal",
    Name = "Decal",
    Props = {
    Color3 = Color3.fromRGB(255, 255, 255),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://15694615445",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "LightPart",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(255, 255, 255),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864622",
    Reflectance = 0,
    Size = Vector3.new(0.7273, 0.8329, 1.2679),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "LightPart",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(255, 255, 255),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864925",
    Reflectance = 0,
    Size = Vector3.new(0.5964, 0.8754, 1.3052),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "LightPart",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(255, 255, 255),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864995",
    Reflectance = 0,
    Size = Vector3.new(0.6152, 0.8472, 0.6705),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "LightPart",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(255, 255, 255),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864712",
    Reflectance = 0,
    Size = Vector3.new(0.6461, 0.7764, 1.1034),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "LightPart",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(255, 255, 255),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864833",
    Reflectance = 0,
    Size = Vector3.new(0.052, 0.0987, 0.0677),
    TextureID = "",
    Transparency = 0,
},
},
},
        MeshCount = 6,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    FX = true,
    Image = "rbxassetid://15694208971",
    ItemID = 15682703596,
    ItemName = "Evergun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2023",
},
    },
    ["TreeGun2023"] = {
        Complete = true,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://15408863676",
    Reflectance = 0,
    Size = Vector3.new(0.8334, 1.3837, 2.5195),
    TextureID = "rbxassetid://15408849730",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "Lights",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(248, 217, 109),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864622",
    Reflectance = 0,
    Size = Vector3.new(0.7273, 0.8329, 1.2679),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "Lights",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(248, 217, 109),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864712",
    Reflectance = 0,
    Size = Vector3.new(0.6461, 0.7764, 1.1034),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "Lights",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(248, 217, 109),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864833",
    Reflectance = 0,
    Size = Vector3.new(0.052, 0.0987, 0.0677),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "Lights",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(248, 217, 109),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864925",
    Reflectance = 0,
    Size = Vector3.new(0.5964, 0.8754, 1.3052),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "Lights",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(248, 217, 109),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864995",
    Reflectance = 0,
    Size = Vector3.new(0.6152, 0.8472, 0.6705),
    TextureID = "",
    Transparency = 0,
},
},
},
        MeshCount = 5,
        Meta = {
    Event = "Christmas",
    FX = true,
    Image = "rbxassetid://15694357721",
    ItemID = 15682703596,
    ItemName = "Evergun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2023",
},
    },
    ["Flora"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(143, 34, 34),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://108253816085047",
    Reflectance = 0,
    Size = Vector3.new(0.5891, 1.5671, 2.2852),
    TextureID = "rbxassetid://116621225933096",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Image = "rbxassetid://139276091458016",
    ItemID = 138204709945147,
    ItemName = "Flora",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["FlowerwoodGun"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://16895099893",
    Reflectance = 0,
    Size = Vector3.new(0.6652, 1.54, 2.5945),
    TextureID = "rbxassetid://16895448237",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=16963894455",
    ItemID = 16963894455,
    ItemName = "Flowerwood Gun",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["GingerLuger"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.51, 1.18, 1.35),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=95356090",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.8, 1.8, 1.8),
    TextureId = "rbxassetid://2702668339",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = 4.1888,
    Y = 0,
    Z = 0,
},
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2674983099",
    ItemID = 2674983099,
    ItemName = "Ginger Luger",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2018",
},
    },
    ["Gingermint_G"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.SmoothPlastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.3979, 1.028, 2.3777),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://11866444071",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0461, 0.0461, 0.0461),
    TextureId = "rbxassetid://11866444253",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=11872179646",
    ItemID = 11872179646,
    ItemName = "Gingermint",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2022",
},
    },
    ["GreenLuger"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.SmoothPlastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.2, 1.83, 1.03),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=95356090",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.8, 1.8, 1.8),
    TextureId = "http://www.roblox.com/asset/?id=126534866",
    VertexColor = Vector3.new(0, 1, 0),
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = 4.1888,
    Y = 0,
    Z = 0,
},
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=332044679",
    ItemID = 332044679,
    ItemName = "Green Luger",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2015",
},
    },
    ["Hallowgun"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://5841866437",
    Reflectance = 0,
    Size = Vector3.new(2.04, 1.0799, 0.3719),
    TextureID = "http://www.roblox.com/asset/?id=5841868338",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Angles = {
    X = 2.7925,
    Y = 1.5708,
    Z = 0.7854,
},
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=5877089721",
    ItemID = 5878721461,
    ItemName = "Hallowgun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2020",
},
    },
    ["Icebeam"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://8310908064",
    Reflectance = 0,
    Size = Vector3.new(0.328, 2.199, 1.09),
    TextureID = "rbxassetid://8231066536",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=8305000161",
    ItemID = 8311005531,
    ItemName = "Icebeam",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2021",
},
    },
    ["Iceblaster"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://6125828567",
    Reflectance = 0,
    Size = Vector3.new(0.4432, 1.93, 1.0238),
    TextureID = "rbxassetid://6120563948",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=6121579464",
    ItemID = 6125814417,
    ItemName = "Iceblaster",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2020",
},
    },
    ["Jinglegun"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.751, 1.799, 1.175),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://6125843704",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1, 1, 1),
    TextureId = "rbxassetid://6125843755",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=6121678262",
    ItemID = 6125742758,
    ItemName = "Jinglegun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2020",
},
    },
    ["LaserChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.51, 1.18, 1.35),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://130099641",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.5, 0.5, 0.5),
    TextureId = "",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 18, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://3171220436",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Image = "rbxassetid://3187422628",
    ItemID = 3187395952,
    ItemName = "Laser",
    ItemType = "Gun",
    Rarity = "Godly",
},
    },
    ["Laser"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.51, 1.18, 1.35),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=130099641",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.5, 0.5, 0.5),
    TextureId = "http://www.roblox.com/asset?id=161254231",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "rbxassetid://3187422496",
    ItemID = 238546983,
    ItemName = "Laser",
    ItemType = "Gun",
    Rarity = "Godly",
},
    },
    ["ChromaLightbringer"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4266, 1.37, 1.65),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://4730813852",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0364, 0.035, 0.035),
    TextureId = "rbxassetid://5278764604",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 19, 0),
    Face = Enum.NormalId.Back,
    Texture = "rbxassetid://5278766434",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = 3.7525,
    Y = 0,
    Z = 0,
},
    Chroma = true,
    Image = "http://www.roblox.com/asset/?id=4751507078",
    ItemID = 4751500761,
    ItemName = "Lightbringer",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["Lightbringer"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.398, 1.62, 1.964),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://4730813852",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.039, 0.039, 0.039),
    TextureId = "http://www.roblox.com/asset/?id=4728487789",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = 3.7525,
    Y = 0,
    Z = 0,
},
    Image = "http://www.roblox.com/asset/?id=4751387063",
    ItemID = 4749070432,
    ItemName = "Lightbringer",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["LugerChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.51, 1.18, 1.35),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://95356090",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.8, 1.8, 1.8),
    TextureId = "",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 19, 0),
    Face = Enum.NormalId.Back,
    Texture = "rbxassetid://3171206966",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = 4.1888,
    Y = 0,
    Z = 0,
},
    Chroma = true,
    Image = "rbxassetid://3187399258",
    ItemID = 3187395551,
    ItemName = "Luger",
    ItemType = "Gun",
    Rarity = "Godly",
},
    },
    ["Luger"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.51, 1.18, 1.35),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=95356090",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.8, 1.8, 1.8),
    TextureId = "http://www.roblox.com/asset/?id=126534866",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = 4.1888,
    Y = 0,
    Z = 0,
},
    Image = "rbxassetid://3187399148",
    ItemID = 198042673,
    ItemName = "Luger",
    ItemType = "Gun",
    Rarity = "Godly",
},
    },
    ["Lugercane"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.51, 1.18, 1.35),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://95356090",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.8, 1.8, 1.8),
    TextureId = "rbxassetid://4835358188",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = 4.1888,
    Y = 0,
    Z = 0,
},
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=4535482609",
    ItemID = 4535482609,
    ItemName = "Lugercane",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2019",
},
    },
    ["Makeshift"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://11158364935",
    Reflectance = 0,
    Size = Vector3.new(0.5883, 1.25, 2.7314),
    TextureID = "http://www.roblox.com/asset/?id=11274360089",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=11229837140",
    ItemID = 11229837140,
    ItemName = "Makeshift",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2022",
},
    },
    ["Minty"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://4528424409",
    Reflectance = 0,
    Size = Vector3.new(0.3335, 1.3504, 1.88),
    TextureID = "rbxassetid://4528424475",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Angles = {
    X = 0.5236,
    Y = 3.1416,
    Z = 0,
},
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=4528291487",
    ItemID = 4535408229,
    ItemName = "Minty",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2019",
},
    },
    ["Ocean_G"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.03, 0.23, 0.0539),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://13928587755",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0787, 0.0431, 0.0468),
    TextureId = "rbxassetid://13928590054",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "rbxassetid://13933165014",
    ItemID = 13945898892,
    ItemName = "Ocean",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["Pearl_G"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://18280804203",
    Reflectance = 0,
    Size = Vector3.new(0.5685, 1.3816, 2.1548),
    TextureID = "rbxassetid://18280805635",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=18322646152",
    ItemID = 18322646152,
    ItemName = "Pearlshine",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["Plasmabeam"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.3656, 1.1718, 2.1575),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://9702755186",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0424, 0.0463, 0.0439),
    TextureId = "rbxassetid://10015208201",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=10014717343",
    ItemID = 10014717343,
    ItemName = "Plasmabeam",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["Rainbow_G"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://12921221200",
    Reflectance = 0,
    Size = Vector3.new(0.4284, 1.2199, 2.5946),
    TextureID = "rbxassetid://12921231088",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=12966354606",
    ItemID = 12966354606,
    ItemName = "Rainbow Gun",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["Raygun"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Slate,
    MeshId = "rbxassetid://115447220952926",
    Reflectance = 0,
    Size = Vector3.new(0.6902, 1.643, 2.3554),
    TextureID = "rbxassetid://127881437685243",
    Transparency = 0,
},
},
    {
    Class = "Beam",
    Name = "CustomBeam",
    Props = {
    Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 0)), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 0)) }),
    LightEmission = 0.5,
    Texture = "",
    TextureLength = 1,
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5, 0), NumberSequenceKeypoint.new(1, 0.5, 0) }),
    Width0 = 0.2,
    Width1 = 0.2,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=139431943195380",
    ItemID = 139431943195380,
    ItemName = "Raygun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["RaygunChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Glass,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.69, 1.643, 2.355),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://115447220952926",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0472, 0.0472, 0.0472),
    TextureId = "rbxassetid://127881437685243",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://73231950532216",
    Transparency = 0,
},
},
    {
    Class = "Beam",
    Name = "CustomBeam",
    Props = {
    Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 4)), ColorSequenceKeypoint.new(0.1834, Color3.fromRGB(170, 0, 156)), ColorSequenceKeypoint.new(0.391, Color3.fromRGB(0, 0, 197)), ColorSequenceKeypoint.new(0.6194, Color3.fromRGB(0, 255, 247)), ColorSequenceKeypoint.new(0.8045, Color3.fromRGB(0, 166, 11)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 238, 0)) }),
    LightEmission = 0.5,
    Texture = "",
    TextureLength = 1,
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5, 0), NumberSequenceKeypoint.new(1, 0.5, 0) }),
    Width0 = 0.2,
    Width1 = 0.2,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Halloween",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=83259634072260",
    ItemID = 139431943195380,
    ItemName = "Raygun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["RedLuger"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.51, 1.18, 1.35),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=95356090",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.8, 1.8, 1.8),
    TextureId = "http://www.roblox.com/asset/?id=126534866",
    VertexColor = Vector3.new(1, 0.2, 0.3),
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = 4.1888,
    Y = 0,
    Z = 0,
},
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=332044583",
    ItemID = 332044583,
    ItemName = "Red Luger",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2015",
},
    },
    ["Shark"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.58, 1.34, 2.48),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=118269783",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.44, 0.44, 0.44),
    TextureId = "rbxassetid://1106696354",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = -2.0944,
    Y = 0,
    Z = 0,
},
    Image = "rbxassetid://3187421705",
    ItemID = 203858533,
    ItemName = "Shark",
    ItemType = "Gun",
    Rarity = "Godly",
},
    },
    ["SharkChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.8, 1.02, 2.07),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://118269783",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.44, 0.44, 0.44),
    TextureId = "rbxassetid://3171214838",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Back,
    Texture = "rbxassetid://3171214969",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = -2.0944,
    Y = 0,
    Z = 0,
},
    Chroma = true,
    Image = "rbxassetid://3187421856",
    ItemID = 3187395738,
    ItemName = "Shark",
    ItemType = "Gun",
    Rarity = "Godly",
},
    },
    ["SnowcannonChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.559, 1.355, 2.5),
    Transparency = 0,
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 19, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://84894022221722",
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://99836890880541",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0496, 0.0496, 0.0496),
    TextureId = "rbxassetid://122392330922281",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Beam",
    Name = "CustomBeam",
    Props = {
    Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 4)), ColorSequenceKeypoint.new(0.1834, Color3.fromRGB(170, 0, 156)), ColorSequenceKeypoint.new(0.391, Color3.fromRGB(0, 0, 197)), ColorSequenceKeypoint.new(0.6194, Color3.fromRGB(0, 255, 247)), ColorSequenceKeypoint.new(0.8045, Color3.fromRGB(0, 166, 11)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 238, 0)) }),
    LightEmission = 0.5,
    Texture = "",
    TextureLength = 1,
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5, 0), NumberSequenceKeypoint.new(1, 0.5, 0) }),
    Width0 = 0.5,
    Width1 = 0.5,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "rbxassetid://93075282395578",
    ItemID = 129186939023729,
    ItemName = "Snowcannon",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["Snowcannon"] = {
        Complete = true,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.SmoothPlastic,
    MeshId = "rbxassetid://99836890880541",
    Reflectance = 0,
    Size = Vector3.new(0.5586, 1.3549, 2.4996),
    TextureID = "rbxassetid://122392330922281",
    Transparency = 0,
},
},
    {
    Class = "Beam",
    Name = "CustomBeam",
    Props = {
    Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)) }),
    LightEmission = 0.5,
    Texture = "",
    TextureLength = 1,
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5, 0), NumberSequenceKeypoint.new(1, 0.5, 0) }),
    Width0 = 0.5,
    Width1 = 0.5,
},
},
    {
    Class = "MeshPart",
    Name = "Glass",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(248, 248, 248),
    Material = Enum.Material.SmoothPlastic,
    MeshId = "rbxassetid://127037890709284",
    Reflectance = 0,
    Size = Vector3.new(0.4614, 0.4614, 1.4033),
    TextureID = "",
    Transparency = 0.8,
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=129186939023729",
    ItemID = 129186939023729,
    ItemName = "Snowcannon",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["WraithGun"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Slate,
    MeshId = "rbxassetid://79527507796407",
    Reflectance = 0,
    Size = Vector3.new(0.4552, 1.3727, 2.2193),
    TextureID = "rbxassetid://80102752403085",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=75233248021696",
    ItemID = 75233248021696,
    ItemName = "Soul",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2024",
},
    },
    ["Spectre2022"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.SmoothPlastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.2, 1.83, 1.03),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://11165536294",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0525, 0.0525, 0.0525),
    TextureId = "rbxassetid://11165715120",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=11229779932",
    ItemID = 11229779932,
    ItemName = "Spectre",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2022",
},
    },
    ["Sugar"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(196, 40, 28),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.2, 1, 1.9),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=101086719",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.5, 0.5, 0.5),
    TextureId = "http://www.roblox.com/asset/?id=101086650",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = 4.1888,
    Y = 0,
    Z = 3.1416,
},
    Event = "Christmas",
    Image = "rbxassetid://3215356000",
    ItemID = 332848695,
    ItemName = "Sugar",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2015",
},
    },
    ["SunsetGunChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4842, 1.3751, 2.0852),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://109742397574153",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0471, 0.0471, 0.0471),
    TextureId = "rbxassetid://71731808219690",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://87234234470516",
    Transparency = 0,
},
},
    {
    Class = "Decal",
    Name = "Glow",
    Props = {
    Color3 = Color3.fromRGB(2555, 2322, 200),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://122480499480858",
    Transparency = 1,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Summer",
    FX = true,
    Image = "rbxthumb://type=Asset&w=150&h=150&id=124766755976937",
    ItemID = 129480661108374,
    ItemName = "Sunrise",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["SunsetGun"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.459, 1.355, 2.346),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://109742397574153",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0458, 0.0458, 0.0458),
    TextureId = "rbxassetid://71731808219690",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(2555, 2322, 200),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://122480499480858",
    Transparency = 1,
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Summer",
    FX = true,
    Image = "rbxthumb://type=Asset&w=150&h=150&id=129480661108374",
    ItemID = 129480661108374,
    ItemName = "Sunrise",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["SwirlyGun"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://8310911339",
    Reflectance = 0,
    Size = Vector3.new(0.469, 2.539, 1.1515),
    TextureID = "rbxassetid://8293539377",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=8305002569",
    ItemID = 8305264097,
    ItemName = "Swirly Gun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2021",
},
    },
    ["SwirlyGunChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(1.0497, 3.2087, 1.6),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://8310911339",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1, 1, 1),
    TextureId = "rbxassetid://10044501316",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 19, 0),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://10044507532",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "http://www.roblox.com/asset/?id=8311453396",
    ItemID = 8311393414,
    ItemName = "Swirly Gun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2021",
},
    },
    ["TravelerGunChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.572, 0.5287, 2.52),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://15090814396",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0484, 0.0491, 0.0492),
    TextureId = "rbxassetid://15090814672",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 18, 0),
    Face = Enum.NormalId.Top,
    Texture = "rbxassetid://138224985315804",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Halloween",
    Image = "rbxassetid://15097920149",
    ItemID = 15097897227,
    ItemName = "Traveler's Gun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2023",
},
    },
    ["TravelerGun"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://15090814396",
    Reflectance = 0,
    Size = Vector3.new(0.4816, 1.2632, 2.4551),
    TextureID = "rbxassetid://15090814672",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=15091442039",
    ItemID = 15091442039,
    ItemName = "Traveler's Gun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2023",
},
    },
    ["TreatChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.5535, 1.5721, 2.3838),
    Transparency = 0,
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 17, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://71260815789113",
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://135790480817772",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0538, 0.0538, 0.0538),
    TextureId = "rbxassetid://86649236464456",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Valentines",
    Image = "rbxassetid://121364530728626",
    ItemID = 131626924640663,
    ItemName = "Treat",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
    Year = "2026",
},
    },
    ["VampireGunChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.422, 1.292, 2.412),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://126591885289479",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.05, 0.05, 0.05),
    TextureId = "rbxassetid://104946799389637",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 18, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://126923923696531",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=85107391551890",
    ItemID = 90274872705656,
    ItemName = "Vampire's Gun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2024",
},
    },
    ["VampireGun"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Slate,
    MeshId = "rbxassetid://126591885289479",
    Reflectance = 0,
    Size = Vector3.new(0.4225, 1.2927, 2.4127),
    TextureID = "rbxassetid://104946799389637",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=90274872705656",
    ItemID = 90274872705656,
    ItemName = "Vampire's Gun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2024",
},
    },
    ["Watergun"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.448, 1.365, 2),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://18280999342",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0395, 0.0395, 0.0395),
    TextureId = "rbxassetid://18281003313",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=18351388416",
    ItemID = 18351388416,
    ItemName = "Watergun",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["WatergunChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.448, 1.365, 2),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://18280999342",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0395, 0.0395, 0.0395),
    TextureId = "rbxassetid://18281003313",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 9, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://18335602807",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Image = "rbxassetid://18351465514",
    ItemID = 18351401528,
    ItemName = "Watergun",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["XenoGun"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "GunDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(143, 34, 34),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://96867436912658",
    Reflectance = 0,
    Size = Vector3.new(0.2816, 1.3183, 2.6675),
    TextureID = "rbxassetid://103568875118220",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=96859273002742",
    ItemID = 79722325448464,
    ItemName = "Xenoshot",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["Scythe"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 2.9, 1.6),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=305826272",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1, 1, 1),
    TextureId = "rbxassetid://2511673515",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=375690925",
    ItemID = 2511791893,
    ItemName = "Batwing",
    ItemType = "Knife",
    RadioOffset = {
    X = -1.1,
    Y = -1.4,
    Z = -0.2,
},
    Rarity = "Ancient",
    Year = "2018",
},
    },
    ["Celestial"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://109711282082830",
    Reflectance = 0,
    Size = Vector3.new(0.3976, 2.6649, 2.364),
    TextureID = "rbxassetid://79010754957272",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=136673966529736",
    ItemID = 136673966529736,
    ItemName = "Celestial",
    ItemType = "Knife",
    Rarity = "Ancient",
    Year = "2024",
},
    },
    ["ElderwoodScythe"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://4217523241",
    Reflectance = 0,
    Size = Vector3.new(0.2881, 3.8218, 2.6153),
    TextureID = "http://www.roblox.com/asset/?id=4210044808",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=4468593654",
    ItemID = 4211148191,
    ItemName = "Elderwood Scythe",
    ItemType = "Knife",
    Rarity = "Ancient",
    Year = "2019",
},
    },
    ["Hallowscythe"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://5841877975",
    Reflectance = 0,
    Size = Vector3.new(0.3924, 3.5416, 2.9425),
    TextureID = "http://www.roblox.com/asset/?id=5841879647",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=5877016863",
    ItemID = 5877016863,
    ItemName = "Hallowscythe",
    ItemType = "Knife",
    Rarity = "Ancient",
    Year = "2020",
},
    },
    ["Icebreaker"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://6124173614",
    Reflectance = 0,
    Size = Vector3.new(0.4106, 3.0743, 1.9554),
    TextureID = "rbxassetid://6124173821",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=6121572723",
    ItemID = 6125729383,
    ItemName = "Icebreaker",
    ItemType = "Knife",
    Rarity = "Ancient",
    Year = "2020",
},
    },
    ["Icewing"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 4.05, 1.8),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://3183449780",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.085, 0.085, 0.085),
    TextureId = "rbxassetid://2279588369",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    DisplayID = 3183212622,
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2669997196",
    ItemID = 3183085102,
    ItemName = "Icewing",
    ItemType = "Knife",
    Rarity = "Ancient",
    ThrowingHandle = 3183093706,
    Year = "2018",
},
    },
    ["Logchopper"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=4535643726",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.96, 0.96, 0.96),
    TextureId = "rbxassetid://5211110240",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=4528268775",
    ItemID = 4535644282,
    ItemName = "Logchopper",
    ItemType = "Knife",
    Rarity = "Ancient",
    Year = "2019",
},
    },
    ["NikKnife"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=305826272",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1, 1, 1),
    TextureId = "rbxassetid://2533345412",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2533350813",
    ItemID = 2533351841,
    ItemName = "Nik's Scythe",
    ItemType = "Knife",
    RadioOffset = {
    X = -1.1,
    Y = -1.4,
    Z = -0.2,
},
    Rarity = "Ancient",
},
    },
    ["SwirlyAxe"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://8293463844",
    Reflectance = 0,
    Size = Vector3.new(0.5135, 2.8965, 2.66),
    TextureID = "rbxassetid://8293464070",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=8304801000",
    ItemID = 8304801000,
    ItemName = "Swirly Axe",
    ItemType = "Knife",
    Rarity = "Ancient",
    Year = "2021",
},
    },
    ["TravelerAxe"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://15057341638",
    Reflectance = 0,
    Size = Vector3.new(0.6044, 3.406, 2.1874),
    TextureID = "rbxassetid://15057460725",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=15070870271",
    ItemID = 15070870271,
    ItemName = "Traveler's Axe",
    ItemType = "Knife",
    Rarity = "Ancient",
    Year = "2023",
},
    },
    ["VampireAxe"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Slate,
    MeshId = "rbxassetid://92263601594064",
    Reflectance = 0,
    Size = Vector3.new(0.312, 3.6275, 1.9228),
    TextureID = "rbxassetid://73008954478338",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=130837676383567",
    ItemID = 130837676383567,
    ItemName = "Vampire's Axe",
    ItemType = "Knife",
    Rarity = "Ancient",
    Year = "2024",
},
    },
    ["UFOKnife"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://86649405964534",
    Reflectance = 0,
    Size = Vector3.new(0.9329, 3.7912, 1.0541),
    TextureID = "rbxassetid://94763497877100",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=77607127867154",
    ItemID = 77607127867154,
    ItemName = "Alienbeam",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["UFOKnifeChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Glass,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.933, 3.791, 1.054),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://86649405964534",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.077, 0.077, 0.077),
    TextureId = "rbxassetid://94763497877100",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 20, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://138018131999412",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Halloween",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=104256106059730",
    ItemID = 77607127867154,
    ItemName = "Alienbeam",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["AuroraKnife"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(143, 34, 34),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://16025287191",
    Reflectance = 0,
    Size = Vector3.new(0.2299, 3.766, 1.1534),
    TextureID = "rbxassetid://97521579968070",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=101343256002049",
    ItemID = 101343256002049,
    ItemName = "Australis",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2024",
},
    },
    ["ZombieBat"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://11182796403",
    Reflectance = 0,
    Size = Vector3.new(0.782, 3.7031, 0.7837),
    TextureID = "rbxassetid://11192090515",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=11229814357",
    ItemID = 11229814357,
    ItemName = "Bat",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2022",
},
    },
    ["BattleAxe"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://1084767698",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.56, 0.56, 0.56),
    TextureId = "rbxassetid://1084767901",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=1133237368",
    ItemID = 1133237368,
    ItemName = "BattleAxe",
    ItemType = "Knife",
    RadioAngles = {
    X = 2.0944,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1,
    Y = -1.4,
    Z = 0.2,
},
    Rarity = "Godly",
    Year = "2017",
},
    },
    ["BattleAxe2"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://2397016406",
    Reflectance = 0,
    Size = Vector3.new(0.3788, 3.6555, 1.6701),
    TextureID = "rbxassetid://2513526862",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2513535503",
    ItemID = 2513535503,
    ItemName = "BattleAxe II",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2018",
},
    },
    ["Bioblade"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://4662600017",
    Reflectance = 0,
    Size = Vector3.new(0.3106, 3.421, 1.0878),
    TextureID = "http://www.roblox.com/asset/?id=4751538400",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Image = "http://www.roblox.com/asset/?id=4751540097",
    ItemID = 4751539262,
    ItemName = "Bioblade",
    ItemType = "Knife",
    Offset = {
    X = -0.1,
    Y = -0.2,
    Z = 0.6,
},
    Rarity = "Godly",
    Season = 1,
},
    },
    ["Bloom"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(143, 34, 34),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://73266355643345",
    Reflectance = 0,
    Size = Vector3.new(0.4614, 3.7, 1.0385),
    TextureID = "rbxassetid://103489229144925",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Image = "rbxassetid://132419834610569",
    ItemID = 128553215441980,
    ItemName = "Bloom",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["BlueSeer"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.5, 3.1, 1),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=156092238",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.91, 1),
    TextureId = "rbxassetid://3184062977",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "rbxassetid://3184139996",
    ItemID = 3184125087,
    ItemName = "Blue Seer",
    ItemType = "Knife",
    Rarity = "Godly",
},
    },
    ["BonebladeChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 19, 0),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://2513578115",
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://1857106669",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.73, 0.73, 0.73),
    TextureId = "rbxassetid://2513576265",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2513597845",
    ItemID = 2513598419,
    ItemName = "Boneblade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2018",
},
    },
    ["Boneblade"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://1857106669",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.7, 0.7),
    TextureId = "rbxassetid://2516324337",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2513505477",
    ItemID = 2513505477,
    ItemName = "Boneblade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2018",
},
    },
    ["Candleflame"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://7791364860",
    Reflectance = 0,
    Size = Vector3.new(0.4498, 3.3376, 1.1087),
    TextureID = "rbxassetid://7791364988",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=7805833970",
    ItemID = 7805833970,
    ItemName = "Candleflame",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2021",
},
    },
    ["CandleflameChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://7791364860",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.06, 0.06, 0.06),
    TextureId = "rbxassetid://7806078587",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 19, 0),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://7806088865",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Halloween",
    Image = "http://www.roblox.com/asset/?id=7806149582",
    ItemID = 7806121918,
    ItemName = "Candleflame",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2021",
},
    },
    ["Candy"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(205, 205, 205),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.6),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=19040337",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.1, 1.4, 1.1),
    TextureId = "http://www.roblox.com/asset/?id=19040326",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=332021011",
    ItemID = 332021011,
    ItemName = "Candy",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2015",
},
    },
    ["Chill"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=105329941",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.5, 0.5, 0.5),
    TextureId = "http://www.roblox.com/asset/?id=105978218",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=332022166",
    ItemID = 332022166,
    ItemName = "Chill",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2015",
},
    },
    ["Clockwork"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 0.65, 3),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=352571495",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.1, 1.6, 1.2),
    TextureId = "http://www.roblox.com/asset/?id=352570357",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=360609441",
    ItemID = 473570519,
    ItemName = "Clockwork",
    ItemType = "Knife",
    RadioAngles = {
    X = 3.6652,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.3,
    Z = 0,
},
    Rarity = "Godly",
},
    },
    ["Cookieblade"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://6123168377",
    Reflectance = 0,
    Size = Vector3.new(0.233, 2.64, 0.9),
    TextureID = "rbxassetid://6123168583",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=6121574620",
    ItemID = 6125733703,
    ItemName = "Cookieblade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2020",
},
    },
    ["Gingermint_K"] = {
        Complete = false,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=11855306927",
    ItemID = 11855306927,
    ItemName = "Cookiecane",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2022",
},
    },
    ["Gingermint_KChroma"] = {
        Complete = false,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(125, 255, 0),
    Face = Enum.NormalId.Back,
    Texture = "rbxassetid://11883888650",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "rbxassetid://11979596437",
    ItemID = 11873640255,
    ItemName = "Cookiecane",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2022",
},
    },
    ["Darksword"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://15020899066",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.08, 0.08, 0.08),
    TextureId = "rbxassetid://15020899218",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=15080267070",
    ItemID = 15080267070,
    ItemName = "Darksword",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2023",
},
    },
    ["DeathshardChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(99, 95, 98),
    Material = Enum.Material.Concrete,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.55, 2.39, 0.2),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://62275962",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.8, 0.8, 0.8),
    TextureId = "rbxassetid://3167029738",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 18, 0),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://3167033529",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = 0,
    Y = 0,
    Z = 0.7854,
},
    Chroma = true,
    Image = "rbxassetid://3187397317",
    ItemID = 3187390667,
    ItemName = "Deathshard",
    ItemType = "Knife",
    RadioAngles = {
    X = -1.0472,
    Y = 1.5708,
    Z = 3.1416,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.2,
    Z = 0,
},
    Rarity = "Godly",
},
    },
    ["Deathshard"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(99, 95, 98),
    Material = Enum.Material.Concrete,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.55, 2.39, 0.2),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=62275962 ",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.75, 0.75, 0.75),
    TextureId = "http://www.roblox.com/asset/?id=192567360",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = 0,
    Y = 0,
    Z = 0.7854,
},
    Image = "rbxassetid://3175017717",
    ItemID = 196750305,
    ItemName = "Deathshard",
    ItemType = "Knife",
    RadioAngles = {
    X = -1.0472,
    Y = 1.5708,
    Z = 3.1416,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.2,
    Z = 0,
},
    Rarity = "Godly",
},
    },
    ["Eggblade"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://6596834762",
    Reflectance = 0,
    Size = Vector3.new(0.7214, 3.4319, 0.9119),
    TextureID = "http://www.roblox.com/asset/?id=6596824396",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Image = "http://www.roblox.com/asset/?id=6607512359",
    ItemID = 6607277825,
    ItemName = "Eggblade",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["ElderwoodKnifeChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.276, 3.531, 1.041),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://11238166013",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.07, 0.07, 0.07),
    TextureId = "http://www.roblox.com/asset/?id=11370088878",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 20, 0),
    Face = Enum.NormalId.Right,
    Texture = "rbxassetid://11370095395",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Halloween",
    Image = "http://www.roblox.com/asset/?id=11255021976",
    ItemID = 11254975176,
    ItemName = "Elderwood Blade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2022",
},
    },
    ["ElderwoodKnife"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.276, 3.531, 1.041),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://11238166013",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.07, 0.07, 0.07),
    TextureId = "rbxassetid://11238176757",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=11254879631",
    ItemID = 11262771067,
    ItemName = "Elderwood Blade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2022",
},
    },
    ["Eternal"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(16, 42, 220),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.23, 2.7, 0.7),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://532155954",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.45, 0.45, 0.45),
    TextureId = "rbxassetid://532156041",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=538706317",
    ItemID = 619605312,
    ItemName = "Eternal",
    ItemType = "Knife",
    Rarity = "Godly",
},
    },
    ["Eternal2"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(0, 255, 0),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.23, 2.7, 0.7),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://532155954",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.45, 0.45, 0.45),
    TextureId = "rbxassetid://2585776718",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2545253030",
    ItemID = 2545253030,
    ItemName = "Eternal II",
    ItemType = "Knife",
    Rarity = "Godly",
},
    },
    ["Eternal3"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 3.24, 0.77),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://532155954",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.47, 0.47, 0.47),
    TextureId = "rbxassetid://5238664918",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "rbxassetid://3281170430",
    ItemID = 3279011390,
    ItemName = "Eternal III",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["Eternal4"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 3.24, 0.77),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://532155954",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.47, 0.47, 0.47),
    TextureId = "rbxassetid://5222717744",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=4999958740",
    ItemID = 4999958740,
    ItemName = "Eternal IV",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["EternalCane"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(16, 42, 220),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.23, 2.7, 0.7),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://3132923779",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.95, 0.95, 0.95),
    TextureId = "rbxassetid://4488374804",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=4488391411",
    ItemID = 4488391411,
    ItemName = "Eternalcane",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2019",
},
    },
    ["TreeKnife2023"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(255, 0, 0),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4143, 4.1435, 1.0211),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://15408280573",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0046, 0.0046, 0.0046),
    TextureId = "rbxassetid://15408244684",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "MeshPart",
    Name = "LightPart",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(248, 217, 109),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281396",
    Reflectance = 0,
    Size = Vector3.new(1.0546, 2.2052, 0.8456),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "LightPart",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(248, 217, 109),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281127",
    Reflectance = 0,
    Size = Vector3.new(1.0034, 2.1422, 1.0312),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "LightPart",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(248, 217, 109),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281298",
    Reflectance = 0,
    Size = Vector3.new(0.113, 0.1332, 0.0631),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "LightPart",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(248, 217, 109),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281195",
    Reflectance = 0,
    Size = Vector3.new(0.9353, 1.8643, 0.9162),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "LightPart",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(248, 217, 109),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281466",
    Reflectance = 0,
    Size = Vector3.new(1.0206, 1.1329, 0.8723),
    TextureID = "",
    Transparency = 0,
},
},
},
        MeshCount = 6,
        Meta = {
    Event = "Christmas",
    FX = true,
    Image = "rbxassetid://15694357137",
    ItemID = 15667157715,
    ItemName = "Evergreen",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2023",
},
    },
    ["TreeKnife2023Chroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(255, 19, 0),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4143, 4.1435, 1.0211),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://15408280573",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0046, 0.0046, 0.0046),
    TextureId = "",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Decal",
    Props = {
    Color3 = Color3.fromRGB(255, 255, 255),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://15693337518",
    Transparency = 0.6,
},
},
    {
    Class = "Decal",
    Name = "Decal",
    Props = {
    Color3 = Color3.fromRGB(255, 255, 255),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://15693352412",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "LightPart",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(255, 255, 255),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281396",
    Reflectance = 0,
    Size = Vector3.new(1.0546, 2.2052, 0.8456),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "LightPart",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(255, 255, 255),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281127",
    Reflectance = 0,
    Size = Vector3.new(1.0034, 2.1422, 1.0312),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "LightPart",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(255, 255, 255),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281298",
    Reflectance = 0,
    Size = Vector3.new(0.113, 0.1332, 0.0631),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "LightPart",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(255, 255, 255),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281195",
    Reflectance = 0,
    Size = Vector3.new(0.9353, 1.8643, 0.9162),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Class = "MeshPart",
    Name = "LightPart",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(255, 255, 255),
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281466",
    Reflectance = 0,
    Size = Vector3.new(1.0206, 1.1329, 0.8723),
    TextureID = "",
    Transparency = 0,
},
},
},
        MeshCount = 6,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    FX = true,
    Image = "rbxassetid://15694192241",
    ItemID = 15694110573,
    ItemName = "Evergreen",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2023",
},
    },
    ["FangChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(231, 231, 236),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.99, 3, 0.23),
    Transparency = 0,
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 20, 0),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://3167057391",
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://117500241",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.4, 0.37, 0.37),
    TextureId = "",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = 0,
    Y = 0,
    Z = 0.7854,
},
    Chroma = true,
    Image = "rbxassetid://3187397850",
    ItemID = 3187392501,
    ItemName = "Fang",
    ItemType = "Knife",
    RadioAngles = {
    X = -1.0472,
    Y = 1.5708,
    Z = 3.1416,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.2,
    Z = 0,
},
    Rarity = "Godly",
},
    },
    ["Fang"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.75, 3, 0.42),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=117500241",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.4, 0.4, 0.4),
    TextureId = "http://www.roblox.com/asset/?id=117500388",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = 0,
    Y = 0,
    Z = 0.7854,
},
    Image = "rbxassetid://3187397768",
    ItemID = 198442811,
    ItemName = "Fang",
    ItemType = "Knife",
    RadioAngles = {
    X = -1.0472,
    Y = 1.5708,
    Z = 3.1416,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.2,
    Z = 0,
},
    Rarity = "Godly",
},
    },
    ["Flames"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 0.7, 2.85),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=238314098",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.6, 0.8, 0.73),
    TextureId = "http://www.roblox.com/asset/?id=238314124",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Part",
    Name = "EffectCenter",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 0.2, 0.2),
    Transparency = 1,
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=585873746",
    ItemID = 585873746,
    ItemName = "Flames",
    ItemType = "Knife",
    RadioAngles = {
    X = 3.6652,
    Y = 0,
    Z = 3.1416,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.5,
    Z = 0.1,
},
    Rarity = "Godly",
},
    },
    ["FlowerwoodKnife"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(143, 34, 34),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://16883629972",
    Reflectance = 0,
    Size = Vector3.new(0.4445, 3.9582, 1.0733),
    TextureID = "rbxassetid://16895441338",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=16963860501",
    ItemID = 16963860501,
    ItemName = "Flowerwood",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["Frostbite"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 2.6, 0.7),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=4528435571",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.1, 1.1, 1.1),
    TextureId = "rbxassetid://5211130051",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/asset/?id=4528373246",
    ItemID = 4528484880,
    ItemName = "Frostbite",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2019",
},
    },
    ["Frostsaber"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.3, 0.85, 3.05),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://1192795322",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.55, 0.55, 0.6),
    TextureId = "rbxassetid://1192795941",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=1268934541",
    ItemID = 1269580035,
    ItemName = "Frostsaber",
    ItemType = "Knife",
    RadioAngles = {
    X = 3.4907,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1,
    Y = -1.4,
    Z = 0.1,
},
    Rarity = "Godly",
    Year = "2017",
},
    },
    ["GemstoneChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(159, 243, 233),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://1626714161",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(25, 25, 25),
    TextureId = "rbxassetid://3183577898",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://3183578044",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Image = "rbxassetid://3183657875",
    ItemID = 3183597816,
    ItemName = "Gemstone",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["Gemstone"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3.15, 0.8),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://1626714161",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(25, 25, 25),
    TextureId = "rbxassetid://3183579677",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "rbxassetid://3183657748",
    ItemID = 3183598040,
    ItemName = "Gemstone",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["Ghostblade"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.605, 1.65, 1.01),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://4217554208",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.05, 0.05, 0.05),
    TextureId = "rbxassetid://5007736173",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=4217586790",
    ItemID = 4221789003,
    ItemName = "Ghostblade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2019",
},
    },
    ["Gingerblade"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(248, 248, 248),
    Material = Enum.Material.Fabric,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 3, 0.5),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://2682453204",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.61, 0.61, 0.61),
    TextureId = "rbxassetid://2682446647",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2669336659",
    ItemID = 2669336659,
    ItemName = "Gingerblade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2018",
},
    },
    ["GingerbladeChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(248, 248, 248),
    Material = Enum.Material.Fabric,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 3, 0.5),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://2682453204",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.61, 0.61, 0.61),
    TextureId = "rbxassetid://2672327402",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 18, 0),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://2672332704",
    Transparency = 0,
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 18, 0),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://2672332700",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2672351679",
    ItemID = 2672349340,
    ItemName = "Gingerblade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2018",
},
    },
    ["HallowsBlade"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=179155055",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.55, 0.55, 0.555),
    TextureId = "rbxassetid://1132750758",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=1132775323",
    ItemID = 1132775323,
    ItemName = "Hallow's Blade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2017",
},
    },
    ["Hallow"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=179155055",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.57, 0.57, 0.57),
    TextureId = "http://www.roblox.com/asset?id=179155105",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=531878205",
    ItemID = 531878205,
    ItemName = "Hallow's Edge",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2016",
},
    },
    ["Handsaw"] = {
        Complete = false,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=332042435",
    ItemID = 473572138,
    ItemName = "Handsaw",
    ItemType = "Knife",
    RadioAngles = {
    X = 0.3491,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.4,
    Z = 0,
},
    Rarity = "Godly",
    Year = "2015",
},
    },
    ["HeartWand"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(143, 34, 34),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://77738838473091",
    Reflectance = 0,
    Size = Vector3.new(0.4327, 3.3587, 1.9187),
    TextureID = "rbxassetid://76246633927299",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Valentines",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=118334707962654",
    ItemID = 118334707962654,
    ItemName = "Heart Wand",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
    Year = "2026",
},
    },
    ["HeartWandChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.804, 2.2835, 3.4627),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://77738838473091",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0782, 0.0782, 0.0782),
    TextureId = "rbxassetid://78842905206144",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 19, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://106915560132163",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Valentines",
    Image = "rbxassetid://83357695007777",
    ItemID = 78479059410850,
    ItemName = "Heart Wand",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
    Year = "2026",
},
    },
    ["Heartblade"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://6404140078",
    Reflectance = 0,
    Size = Vector3.new(0.2795, 3.29, 1.1465),
    TextureID = "http://www.roblox.com/asset/?id=6413074818",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Image = "http://www.roblox.com/asset/?id=6413214382",
    ItemID = 6413145922,
    ItemName = "Heartblade",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["HeatChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(16, 42, 220),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=105333894",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.33, 0.33, 0.33),
    TextureId = "http://www.roblox.com/asset/?id=105334003",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 18, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://3171194830",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Image = "rbxassetid://3187444849",
    ItemID = 3187395238,
    ItemName = "Heat",
    ItemType = "Knife",
    Rarity = "Godly",
},
    },
    ["Heat"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(196, 40, 28),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 2.9, 0.8),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=105333894",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.3, 0.3, 0.3),
    TextureId = "http://www.roblox.com/asset/?id=105334003",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "rbxassetid://3187444758",
    ItemID = 201238541,
    ItemName = "Heat",
    ItemType = "Knife",
    Rarity = "Godly",
},
    },
    ["IceDragon"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(99, 95, 98),
    Material = Enum.Material.Plastic,
    Reflectance = 0.4,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.35, 0.72, 2.98),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=165708869 ",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.5, 0.5, 0.5),
    TextureId = "http://www.roblox.com/asset/?id=165708903 ",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=585846454",
    ItemID = 585872642,
    ItemName = "Ice Dragon",
    ItemType = "Knife",
    Offset = {
    X = 0,
    Y = 0,
    Z = 0.55,
},
    RadioAngles = {
    X = 3.6652,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.5,
    Z = -0.05,
},
    Rarity = "Godly",
    Year = "2016",
},
    },
    ["IceShard"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=188539751",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.85, 0.85, 0.85),
    TextureId = "http://www.roblox.com/asset/?id=188539820",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=1268710824",
    ItemID = 1268710824,
    ItemName = "Ice Shard",
    ItemType = "Knife",
    RadioAngles = {
    X = 3.6652,
    Y = 0,
    Z = 3.1416,
},
    RadioOffset = {
    X = -1,
    Y = -1.3,
    Z = 0.1,
},
    Rarity = "Godly",
    Year = "2017",
},
    },
    ["Iceflake"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://8231045240",
    Reflectance = 0,
    Size = Vector3.new(0.1845, 3.3769, 0.8258),
    TextureID = "rbxassetid://8231046270",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=8304818186",
    ItemID = 8304818186,
    ItemName = "Iceflake",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2021",
},
    },
    ["Nebula"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://6596839942",
    Reflectance = 0,
    Size = Vector3.new(0.3169, 3.4062, 1.1591),
    TextureID = "http://www.roblox.com/asset/?id=6256756879",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=6598123521",
    ItemID = 6598123521,
    ItemName = "Nebula",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["Nightblade"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(99, 95, 98),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.2, 3.1, 0.6),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=103838505",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.45, 0.5),
    TextureId = "http://www.roblox.com/asset/?id=103838996",
    VertexColor = Vector3.new(0.4, 0.4, 0.4),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=475478854",
    ItemID = 475478854,
    ItemName = "Nightblade",
    ItemType = "Knife",
    RadioAngles = {
    X = 2.0944,
    Y = 3.1416,
    Z = 0,
},
    RadioOffset = {
    X = -1.1,
    Y = -1.3,
    Z = 0.1,
},
    Rarity = "Godly",
},
    },
    ["AmericaSword"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 0.6, 3.05),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=262027449",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.6, 0.6, 0.6),
    TextureId = "https://www.roblox.com/asset/?id=445805934",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Part",
    Name = "EffectFull",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 3, 0.65),
    Transparency = 1,
},
},
    {
    Class = "Part",
    Name = "EffectHalf",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 1.8, 0.65),
    Transparency = 1,
},
},
    {
    Class = "Part",
    Name = "EffectCenter",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 0.2, 0.4),
    Transparency = 1,
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = -1.5708,
    Y = 2.2689,
    Z = 1.5708,
},
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=446047742",
    ItemID = 473570051,
    ItemName = "Old Glory",
    ItemType = "Knife",
    Offset = {
    X = -0.1,
    Y = 0,
    Z = 0.55,
},
    RadioAngles = {
    X = 3.6652,
    Y = 0,
    Z = 3.1416,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.5,
    Z = 0.1,
},
    Rarity = "Godly",
},
    },
    ["OrangeSeer"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.5, 3.1, 1),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=156092238",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.91, 1),
    TextureId = "rbxassetid://3184063179",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "rbxassetid://3184139504",
    ItemID = 3184124504,
    ItemName = "Orange Seer",
    ItemType = "Knife",
    Rarity = "Godly",
},
    },
    ["BaubleKnife"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://116508096109443",
    Reflectance = 0,
    Size = Vector3.new(0.4929, 3.6559, 0.83),
    TextureID = "rbxassetid://135843404105980",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=111092946728824",
    ItemID = 111092946728824,
    ItemName = "Ornament",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["BaubleKnifeChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4687, 3.4761, 0.7892),
    Transparency = 0,
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 20, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://101916509598198",
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://116508096109443",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0733, 0.0733, 0.0733),
    TextureId = "rbxassetid://135843404105980",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "rbxassetid://74528014775455",
    ItemID = 111092946728824,
    ItemName = "Ornament",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["Pearl_K"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://18276861801",
    Reflectance = 0,
    Size = Vector3.new(0.2201, 3.486, 0.8077),
    TextureID = "rbxassetid://18276866373",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=18322621319",
    ItemID = 18322621319,
    ItemName = "Pearl",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["Peppermint"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://6085025295",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0.3, -0.1),
    Scale = Vector3.new(0.07, 0.07, 0.07),
    TextureId = "rbxassetid://6074789360",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=6076067750",
    ItemID = 6085035357,
    ItemName = "Peppermint",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2020",
},
    },
    ["Phantom2022"] = {
        Complete = false,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.37, 3, 0.8),
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=11229732037",
    ItemID = 11229732037,
    ItemName = "Phantom",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2022",
},
    },
    ["Pixel"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=361629844",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(3, 3, 3),
    TextureId = "http://www.roblox.com/asset/?id=361630114",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=365347166",
    ItemID = 473573054,
    ItemName = "Pixel",
    ItemType = "Knife",
    Offset = {
    X = 0,
    Y = 0.2,
    Z = 0.5,
},
    RadioAngles = {
    X = 3.6652,
    Y = 0,
    Z = 0,
},
    Rarity = "Godly",
},
    },
    ["Plasmablade"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://9702732853",
    Reflectance = 0,
    Size = Vector3.new(0.3381, 3.6228, 0.8484),
    TextureID = "rbxassetid://10015130416",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=10014680882",
    ItemID = 10014680882,
    ItemName = "Plasmablade",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["Prismatic"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.425, 1.9023, 1.21),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://5355753728",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.06, 0.0692, 0.06),
    TextureId = "rbxassetid://5355747943",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=5360359935",
    ItemID = 5360359935,
    ItemName = "Prismatic",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["Pumpking"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 4.5, 0.7),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=94840342",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.4, 0.4, 0.4),
    TextureId = "rbxassetid://1164426571",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=1133082421",
    ItemID = 1138143590,
    ItemName = "Pumpking",
    ItemType = "Knife",
    RadioAngles = {
    X = 2.0944,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1.1,
    Y = -1.4,
    Z = 0,
},
    Rarity = "Godly",
    Year = "2017",
},
    },
    ["PurpleSeer"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.5, 3.1, 1),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=156092238",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.91, 1),
    TextureId = "rbxassetid://3184063317",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "rbxassetid://3184140119",
    ItemID = 3184125244,
    ItemName = "Purple Seer",
    ItemType = "Knife",
    Rarity = "Godly",
},
    },
    ["Rainbow_K"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://12921240966",
    Reflectance = 0,
    Size = Vector3.new(0.2614, 3.2611, 1.0089),
    TextureID = "rbxassetid://12921241867",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=12966184630",
    ItemID = 12966184630,
    ItemName = "Rainbow",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["RedSeer"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.5, 3.1, 1),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=156092238",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.91, 1),
    TextureId = "rbxassetid://3184063443",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "rbxassetid://3184139367",
    ItemID = 3184122829,
    ItemName = "Red Seer",
    ItemType = "Knife",
    Rarity = "Godly",
},
    },
    ["Sakura_K"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://12307707430",
    Reflectance = 0,
    Size = Vector3.new(0.5299, 3.7059, 0.5218),
    TextureID = "rbxassetid://12307707797",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=12339366064",
    ItemID = 12339366064,
    ItemName = "Sakura",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["Saw"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=168119698",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.5, 0.5, 0.5),
    TextureId = "http://www.roblox.com/asset?id=168119736",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "rbxassetid://3187397991",
    ItemID = 235381341,
    ItemName = "Saw",
    ItemType = "Knife",
    Rarity = "Godly",
},
    },
    ["SawChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 3.08, 1),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://168119698",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.5, 0.5, 0.55),
    TextureId = "rbxassetid://3171086347",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 19, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://3171091036",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Image = "rbxassetid://3187398132",
    ItemID = 3187392992,
    ItemName = "Saw",
    ItemType = "Knife",
    Rarity = "Godly",
},
    },
    ["TheSeer"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.5, 3.1, 1),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=156092238",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.91, 1),
    TextureId = "http://www.roblox.com/asset?id=156092253 ",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "rbxassetid://3184139765",
    ItemID = 198441783,
    ItemName = "Seer",
    ItemType = "Knife",
    Rarity = "Godly",
},
    },
    ["SeerChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://156092238",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.91, 1),
    TextureId = "rbxassetid://3184059718",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 19, 0),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://3184061374",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Image = "rbxassetid://3184140321",
    ItemID = 3184125538,
    ItemName = "Seer",
    ItemType = "Knife",
    Rarity = "Godly",
},
    },
    ["SlasherChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3.17, 0.7),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://283709822",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.45, 0.45, 0.45),
    TextureId = "rbxassetid://3171107559",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 9, 0),
    Face = Enum.NormalId.Back,
    Texture = "rbxassetid://3171107715",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Image = "rbxassetid://3187398385",
    ItemID = 3187393285,
    ItemName = "Slasher",
    ItemType = "Knife",
    Rarity = "Godly",
},
    },
    ["Slasher"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3.17, 0.7),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=283709822",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.45, 0.45, 0.45),
    TextureId = "http://www.roblox.com/asset/?id=313894904",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "rbxassetid://3187398274",
    ItemID = 315506122,
    ItemName = "Slasher",
    ItemType = "Knife",
    Rarity = "Godly",
},
    },
    ["SnowDagger"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://140633396635861",
    Reflectance = 0,
    Size = Vector3.new(0.3604, 2.9901, 0.7138),
    TextureID = "rbxassetid://77812964601215",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=95328449981238",
    ItemID = 95328449981238,
    ItemName = "Snow Dagger",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["SnowDaggerChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.3313, 2.7513, 0.657),
    Transparency = 0,
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 19, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://109403096491788",
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://140633396635861",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0598, 0.0598, 0.0598),
    TextureId = "rbxassetid://77812964601215",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "rbxassetid://102260232089801",
    ItemID = 95328449981238,
    ItemName = "Snow Dagger",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["Snowflake"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(16, 42, 220),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3.79, 0.86),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://582120569",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.6, 0.6, 0.6),
    TextureId = "rbxassetid://582120836",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=1268932977",
    ItemID = 1268932977,
    ItemName = "Snowflake",
    ItemType = "Knife",
    RadioAngles = {
    X = -4.3633,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1,
    Y = -1.4,
    Z = 0.1,
},
    Rarity = "Godly",
    Year = "2017",
},
    },
    ["SnowstormChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.26, 3.852, 0.958),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://86944837615327",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.077, 0.077, 0.077),
    TextureId = "rbxassetid://86253759560362",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 19, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://118939212650553",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "rbxassetid://74943438536351",
    ItemID = 70973050894155,
    ItemName = "Snowstorm",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["Spider"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=302165984",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.6, 0.6, 0.6),
    TextureId = "rbxassetid://7596177341",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=315120760",
    ItemID = 473571549,
    ItemName = "Spider",
    ItemType = "Knife",
    Offset = {
    X = 0,
    Y = 0,
    Z = 0.55,
},
    RadioAngles = {
    X = 3.6652,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.3,
    Z = 0,
},
    Rarity = "Godly",
    Year = "2015",
},
    },
    ["WraithKnife"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Slate,
    MeshId = "rbxassetid://112444333460928",
    Reflectance = 0,
    Size = Vector3.new(0.2256, 3.5684, 0.9525),
    TextureID = "rbxassetid://131787177447081",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=107190526940939",
    ItemID = 107190526940939,
    ItemName = "Spirit",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2024",
},
    },
    ["SunsetKnife"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.2361, 3.866, 1.1836),
    Transparency = 0,
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(2555, 2322, 200),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://95001575076131",
    Transparency = 1,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://137082284051764",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0739, 0.0739, 0.0739),
    TextureId = "rbxassetid://93782017269677",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Event = "Summer",
    FX = true,
    Image = "rbxthumb://type=Asset&w=150&h=150&id=103526268515240",
    ItemID = 103526268515240,
    ItemName = "Sunset",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["SunsetKnifeChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.276, 3.531, 1.041),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://137082284051764",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.07, 0.07, 0.07),
    TextureId = "rbxassetid://93782017269677",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Right,
    Texture = "rbxassetid://70538223885127",
    Transparency = 0,
},
},
    {
    Class = "Decal",
    Name = "Glow",
    Props = {
    Color3 = Color3.fromRGB(2555, 2322, 200),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://95001575076131",
    Transparency = 1,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Summer",
    FX = true,
    Image = "rbxassetid://118232478609755",
    ItemID = 103526268515240,
    ItemName = "Sunset",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["SweetChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.7107, 2.0184, 3.0606),
    Transparency = 0,
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 20, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://87741741305052",
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://88250692342609",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0691, 0.0691, 0.0691),
    TextureId = "rbxassetid://120707737118924",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Event = "Valentines",
    Image = "rbxassetid://107087165596219",
    ItemID = 126937716954396,
    ItemName = "Sweet",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
    Year = "2026",
},
    },
    ["SwirlyBlade"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://8302964090",
    Reflectance = 0,
    Size = Vector3.new(0.4691, 3.347, 0.8558),
    TextureID = "rbxassetid://8302965681",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=8304805693",
    ItemID = 8304805693,
    ItemName = "Swirly Blade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2021",
},
    },
    ["Tides"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=238314382",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.9, 0.7),
    TextureId = "http://www.roblox.com/asset/?id=238314431",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "rbxassetid://3187398809",
    ItemID = 473569625,
    ItemName = "Tides",
    ItemType = "Knife",
    RadioAngles = {
    X = 3.6652,
    Y = 0,
    Z = 3.1416,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.5,
    Z = 0.1,
},
    Rarity = "Godly",
},
    },
    ["TidesChroma"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.45, 0.7, 3.05),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://238314382",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.9, 0.7),
    TextureId = "rbxassetid://3171168641",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 19, 0),
    Face = Enum.NormalId.Back,
    Texture = "rbxassetid://3171161741",
    Transparency = 0,
},
},
},
        MeshCount = 1,
        Meta = {
    Chroma = true,
    Image = "rbxassetid://3187398906",
    ItemID = 3187394934,
    ItemName = "Tides",
    ItemType = "Knife",
    RadioAngles = {
    X = 3.6652,
    Y = 0,
    Z = 3.1416,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.5,
    Z = 0.1,
},
    Rarity = "Godly",
},
    },
    ["Turkey2023"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(1.099, 2.812, 1.072),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://15320557481",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.056, 0.056, 0.056),
    TextureId = "rbxassetid://15320558272",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Part",
    Name = "BiteLoad",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(1.099, 2.812, 1.072),
    Transparency = 0.999,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://15414904040",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.056, 0.056, 0.056),
    TextureId = "rbxassetid://15414905407",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 2,
        Meta = {
    Image = "rbxassetid://15413162319",
    ItemID = 15413149176,
    ItemName = "Turkey",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["VampiresEdge"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://5841895234",
    Reflectance = 0,
    Size = Vector3.new(0.3955, 3.3514, 1.0144),
    TextureID = "http://www.roblox.com/asset/?id=5842343736",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=5873256998",
    ItemID = 5873256998,
    ItemName = "Vampire's Edge",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2020",
},
    },
    ["Virtual"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=130101214",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.6, 0.6, 0.7),
    TextureId = "https://www.roblox.com/asset/?id=386250868",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=386276987",
    ItemID = 386276987,
    ItemName = "Virtual",
    ItemType = "Knife",
    RadioOffset = {
    X = -1.05,
    Y = -1.3,
    Z = 0,
},
    Rarity = "Godly",
},
    },
    ["Waves_K"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://13916938702",
    Reflectance = 0,
    Size = Vector3.new(0.3045, 3.962, 1.2656),
    TextureID = "rbxassetid://13916939964",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Image = "rbxassetid://13933066522",
    ItemID = 13945892398,
    ItemName = "Waves",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
    },
    ["WintersEdge"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(4, 175, 236),
    Material = Enum.Material.Plastic,
    Reflectance = 0.4,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.66, 3, 0.38),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=93108071",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.45, 0.45, 0.45),
    TextureId = "http://www.roblox.com/asset/?id=93112631",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Angles = {
    X = 0,
    Y = 0,
    Z = 0.7854,
},
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=1268708987",
    ItemID = 1268708987,
    ItemName = "Winter's Edge",
    ItemType = "Knife",
    RadioAngles = {
    X = 2.1817,
    Y = 1.5708,
    Z = 0,
},
    RadioOffset = {
    X = -1,
    Y = -1.35,
    Z = 0.1,
},
    Rarity = "Godly",
    Year = "2017",
},
    },
    ["XenoKnife"] = {
        Complete = false,
        Display = {
    {
    Class = "MeshPart",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://136619680236977",
    Reflectance = 0,
    Size = Vector3.new(0.2041, 3.9191, 0.7431),
    TextureID = "rbxassetid://113651973865393",
    Transparency = 0,
},
},
},
        MeshCount = 0,
        Meta = {
    Event = "Halloween",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=115021756767182",
    ItemID = 100576599313371,
    ItemName = "Xenoknife",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
    },
    ["Xmas"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://187852667",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.6, 0.6, 0.6),
    TextureId = "rbxassetid://187852629",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    ChristmasPrice = 75,
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=332077449",
    ItemID = 473572568,
    ItemName = "Xmas",
    ItemType = "Knife",
    RadioAngles = {
    X = 3.6652,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.3,
    Z = 0,
},
    Rarity = "Godly",
    Year = "2015",
},
    },
    ["YellowSeer"] = {
        Complete = true,
        Display = {
    {
    Class = "Part",
    Name = "KnifeDisplay",
    Path = "(root)",
    Props = {
    CanCollide = false,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.5, 3.1, 1),
    Transparency = 0,
},
},
    {
    Class = "SpecialMesh",
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=156092238",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.91, 1),
    TextureId = "rbxassetid://3184063623",
    VertexColor = Vector3.new(1, 1, 1),
},
},
},
        MeshCount = 1,
        Meta = {
    Image = "rbxassetid://3184139648",
    ItemID = 3184124768,
    ItemName = "Yellow Seer",
    ItemType = "Knife",
    Rarity = "Godly",
},
    },
}

local MESHES_FULL =
{
    ["Gingerscope"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    FX = true,
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=15666596216",
    ItemID = 15666469505,
    ItemName = "Gingerscope",
    ItemType = "Gun",
    Rarity = "Ancient",
    Year = "2023",
},
        Model = {
    Children = {
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 3,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 2,
    Name = "Scope",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(129, 181, 204),
    DoubleSided = false,
    Material = Enum.Material.Glass,
    MeshId = "rbxassetid://15374679651",
    Reflectance = 1,
    RelCF = CFrame.new(0, 0.48315, 0.20723, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Size = Vector3.new(0.18712, 0.18712, 1.41355),
    TextureID = "",
    Transparency = 0.35,
},
},
    {
    Class = "Beam",
    Id = 4,
    Name = "CustomBeam",
    Props = {
    Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)) }),
    CurveSize0 = 0,
    CurveSize1 = 0,
    Enabled = true,
    FaceCamera = false,
    LightEmission = 1,
    LightInfluence = 0,
    Segments = 10,
    Texture = "rbxassetid://15374653796",
    TextureLength = 1.5,
    TextureMode = Enum.TextureMode.Wrap,
    TextureSpeed = 0,
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(1, 0, 0) }),
    Width0 = 1,
    Width1 = 1,
    ZOffset = 0,
},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.12991, -0.00003, 0.075, 1, 0, 0, 0, 0.70713, 0.70708, -0, -0.70708, 0.70713),
},
},
    {
    Class = "Sound",
    Id = 6,
    Name = "AltSound",
    Props = {},
},
    {
    Class = "RigidConstraint",
    Id = 7,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(143, 34, 34),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://15374602183",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Size = Vector3.new(0.2697, 1.25815, 4.20871),
    TextureID = "rbxassetid://15409041564",
    Transparency = 0,
},
},
    },
    ["Harvester"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 0.61087,
    Y = 3.14159,
    Z = 1.5708,
},
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=7800847534",
    ItemID = 7800847534,
    ItemName = "Harvester",
    ItemType = "Gun",
    Rarity = "Ancient",
    Year = "2021",
},
        Model = {
    Children = {
    {
    Class = "Sound",
    Id = 2,
    Name = "AltSound",
    Props = {},
},
    {
    Class = "Beam",
    Id = 3,
    Name = "CustomBeam",
    Props = {
    Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 0)), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 0)) }),
    CurveSize0 = 0,
    CurveSize1 = 0,
    Enabled = true,
    FaceCamera = false,
    LightEmission = 0.5,
    LightInfluence = 0,
    Segments = 10,
    Texture = "",
    TextureLength = 1,
    TextureMode = Enum.TextureMode.Stretch,
    TextureSpeed = 1,
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5, 0), NumberSequenceKeypoint.new(1, 0.5, 0) }),
    Width0 = 0.2,
    Width1 = 0.2,
    ZOffset = 0,
},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.12991, 0, 0.07501, 0.00002, -0.5, -0.86603, 1, -0.00004, 0.00005, -0.00006, -0.86603, 0.5),
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://7775027413",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Size = Vector3.new(2.24476, 0.65492, 2.88),
    TextureID = "http://www.roblox.com/asset/?id=7775245551",
    Transparency = 0,
},
},
    },
    ["Icepiercer"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=11874071041",
    ItemID = 11874071041,
    ItemName = "Icepiercer",
    ItemType = "Gun",
    Rarity = "Ancient",
    Year = "2022",
},
        Model = {
    Children = {
    {
    Class = "Beam",
    Id = 2,
    Name = "CustomBeam",
    Props = {
    Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 229, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 229, 255)) }),
    CurveSize0 = 0,
    CurveSize1 = 0,
    Enabled = true,
    FaceCamera = false,
    LightEmission = 0.5,
    LightInfluence = 0,
    Segments = 10,
    Texture = "",
    TextureLength = 1,
    TextureMode = Enum.TextureMode.Stretch,
    TextureSpeed = 1,
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5, 0), NumberSequenceKeypoint.new(1, 0.5, 0) }),
    Width0 = 0.2,
    Width1 = 0.2,
    ZOffset = 0,
},
},
    {
    Class = "Sound",
    Id = 3,
    Name = "AltSound",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.12988, 0, 0.07498, 0.00002, -0.5, -0.86603, 1, -0.00004, 0.00005, -0.00006, -0.86603, 0.5),
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://11868991644",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Size = Vector3.new(2.46939, 0.75263, 2.73835),
    TextureID = "rbxassetid://11869075814",
    Transparency = 0,
},
},
    },
    ["Amerilaser"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = -2.18166,
    Y = 0,
    Z = 0,
},
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=446050753",
    ItemID = 446050753,
    ItemName = "Amerilaser",
    ItemType = "Gun",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=116657254",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.7, 0.7),
    TextureId = "https://www.roblox.com/asset/?id=445884341",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.6, 1, 1.8),
    Transparency = 0,
},
},
    },
    ["BaubleChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=137938731902685",
    ItemID = 84481559639371,
    ItemName = "Bauble",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2024",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://107813118898769",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0471, 0.0471, 0.0471),
    TextureId = "rbxassetid://137012201908941",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 0, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://129391884956433",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.23862, 0.10727, 1, -0, 0, 0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.48417, 1.37511, 2.08516),
    Transparency = 0,
},
},
    },
    ["Bauble"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=84481559639371",
    ItemID = 84481559639371,
    ItemName = "Bauble",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2024",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://107813118898769",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0471, 0.0471, 0.0471),
    TextureId = "rbxassetid://137012201908941",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.23862, 0.10727, 1, 0, 0, 0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.48417, 1.37511, 2.08516),
    Transparency = 0,
},
},
    },
    ["Blaster"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 4.01426,
    Y = 0,
    Z = 0,
},
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=386277381",
    ItemID = 386277381,
    ItemName = "Blaster",
    ItemType = "Gun",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "Attachment",
    Id = 2,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.15, 0.05489, 0.2049, 1, -0, -0, -0, 0.17362, 0.98481, 0, -0.98481, 0.17362),
},
},
    {
    Class = "SpecialMesh",
    Id = 3,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=92656610",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.4, 0.45, 0.5),
    TextureId = "https://www.roblox.com/asset/?id=386269992",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.8, 2, 3.1),
    Transparency = 0,
},
},
    },
    ["BlizzardChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "rbxassetid://97865938907417",
    ItemID = 88928894807422,
    ItemName = "Blizzard",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Class = "Decal",
    Id = 2,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 19, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://110354859513948",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "SpecialMesh",
    Id = 3,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://77235373292363",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.04334, 0.04334, 0.04334),
    TextureId = "rbxassetid://97280881789656",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.19272, 0.08664, 1, -0, 0, 0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4211, 1.43482, 2.0708),
    Transparency = 0,
},
},
    },
    ["Blossom_G"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=12339377105",
    ItemID = 12339377105,
    ItemName = "Blossom",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://12322809632",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.04763, 0.04413, 0.04382),
    TextureId = "rbxassetid://12322809917",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.20001, 0.0899, 1, 0, 0, 0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.60612, 0.26582, 1.16242),
    Transparency = 0,
},
},
    },
    ["AuroraGun"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=108635848059846",
    ItemID = 108635848059846,
    ItemName = "Borealis",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2024",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(143, 34, 34),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://16070198638",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Size = Vector3.new(0.45911, 1.35493, 2.3463),
    TextureID = "rbxassetid://107873598804292",
    Transparency = 0,
},
},
    },
    ["ConstellationChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=98517109155878",
    ItemID = 114197436469014,
    ItemName = "Constellation",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2024",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://124598402927958",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.10123, 0.10123, 0.10123),
    TextureId = "rbxassetid://123603327635244",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 9, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://97672028439457",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.51294, 0.23058, 1, -0, 0, 0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.537, 1.583, 2.367),
    Transparency = 0,
},
},
    },
    ["Constellation"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=114197436469014",
    ItemID = 114197436469014,
    ItemName = "Constellation",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2024",
},
        Model = {
    Children = {
    {
    Class = "SurfaceAppearance",
    Id = 2,
    Name = "SurfaceAppearance",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0, -0.20001, 0.08991, 1, 0, 0, -0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://124598402927958",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Size = Vector3.new(0.53716, 1.58302, 2.36713),
    TextureID = "rbxassetid://79010754957272",
    Transparency = 0,
},
},
    },
    ["Darkbringer"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 3.75246,
    Y = 0,
    Z = 0,
},
    Image = "http://www.roblox.com/asset/?id=4751387674",
    ItemID = 4749071819,
    ItemName = "Darkbringer",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://4730813852",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.03841, 0.035, 0.035),
    TextureId = "rbxassetid://4728494788",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.18661, 0.12323, 1, -0, 0, 0, 0.17362, 0.98481, 0, -0.98481, 0.17362),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.45, 1.26, 1.7),
    Transparency = 0,
},
},
    },
    ["ChromaDarkbringer"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 3.75246,
    Y = 0,
    Z = 0,
},
    Chroma = true,
    Image = "http://www.roblox.com/asset/?id=4751507011",
    ItemID = 4751501078,
    ItemName = "Darkbringer",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://4730813852",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.03639, 0.035, 0.035),
    TextureId = "rbxassetid://4728494788",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 4,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Back,
    Texture = "rbxassetid://5278766434",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0, -0.18665, 0.12321, 1, 0, 0, 0, 0.17362, 0.98481, 0, -0.98481, 0.17362),
},
},
    {
    Class = "RigidConstraint",
    Id = 6,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.42663, 1.37, 1.65),
    Transparency = 0,
},
},
    },
    ["Darkshot"] = {
        Complete = false,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=15080280688",
    ItemID = 15080280688,
    ItemName = "Darkshot",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2023",
},
        Model = {
    Children = {
    {
    Class = "FileMesh",
    Id = 2,
    Name = "Mesh",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.20001, 0.08994, 1, -0, 0, 0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 0.8, 2),
    Transparency = 0,
},
},
    },
    ["ElderwoodGun"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 2.79253,
    Y = 1.5708,
    Z = 0.7854,
},
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=4468571736",
    ItemID = 4211142894,
    ItemName = "Elderwood Revolver",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2019",
},
        Model = {
    Children = {
    {
    Class = "Attachment",
    Id = 2,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0.22989, 0.09821, 0.1, 0.00001, 0.98481, -0.17362, -0.00001, 0.17362, 0.98481, 1, -0.00001, 0.00001),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://4210029922",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Size = Vector3.new(1.49, 1.13204, 0.3587),
    TextureID = "http://www.roblox.com/asset/?id=4210038158",
    Transparency = 0,
},
},
    },
    ["TreeGun2023Chroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    FX = true,
    Image = "rbxassetid://15694208971",
    ItemID = 15682703596,
    ItemName = "Evergun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2023",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://15408863676",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.021, 0.021, 0.0205),
    TextureId = "",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0, -0.19998, 0.08992, 1, 0, -0, -0, 0.64276, 0.76607, -0, -0.76607, 0.64276),
},
},
    {
    Class = "Decal",
    Id = 4,
    Name = "Decal",
    Props = {
    Color3 = Color3.fromRGB(255, 255, 255),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://15694616343",
    Transparency = 0.8,
    ZIndex = 1,
},
},
    {
    Class = "Decal",
    Id = 5,
    Name = "Decal",
    Props = {
    Color3 = Color3.fromRGB(255, 255, 255),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://15694615445",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Children = {
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 8,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 7,
    Name = "LightPart",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(255, 255, 255),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864622",
    Reflectance = 0,
    RelCF = CFrame.new(-0.08643, 0.19989, -0.21362, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Size = Vector3.new(0.72726, 0.83294, 1.26788),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 10,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 9,
    Name = "LightPart",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(255, 255, 255),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864925",
    Reflectance = 0,
    RelCF = CFrame.new(0.0957, 0.15671, -0.32687, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Size = Vector3.new(0.5964, 0.87543, 1.30518),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 12,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 11,
    Name = "LightPart",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(255, 255, 255),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864995",
    Reflectance = 0,
    RelCF = CFrame.new(-0.02002, 0.17044, 0.03246, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Size = Vector3.new(0.6152, 0.84724, 0.67052),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 14,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 13,
    Name = "LightPart",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(255, 255, 255),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864712",
    Reflectance = 0,
    RelCF = CFrame.new(-0.05078, 0.20337, -0.14159, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Size = Vector3.new(0.64613, 0.7764, 1.10341),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 16,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 15,
    Name = "LightPart",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(255, 255, 255),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864833",
    Reflectance = 0,
    RelCF = CFrame.new(0.06543, 0.09778, -0.87988, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Size = Vector3.new(0.05203, 0.09871, 0.06772),
    TextureID = "",
    Transparency = 0,
},
},
},
    Class = "Model",
    Id = 6,
    Name = "LightParts",
    Props = {},
},
    {
    Class = "Script",
    Id = 17,
    Name = "ChromaScript",
    Props = {},
},
    {
    Class = "RigidConstraint",
    Id = 18,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(255, 37, 0),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.833, 1.384, 2.519),
    Transparency = 0,
},
},
    },
    ["TreeGun2023"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    FX = true,
    Image = "rbxassetid://15694357721",
    ItemID = 15682703596,
    ItemName = "Evergun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2023",
},
        Model = {
    Children = {
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 3,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 2,
    Name = "Lights",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(248, 217, 109),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864622",
    Reflectance = 0,
    RelCF = CFrame.new(-0.08533, 0.1557, -0.32174, 0.99472, 0.0493, 0.08997, -0.04759, 0.99865, -0.02099, -0.09088, 0.0166, 0.99572),
    Size = Vector3.new(0.72726, 0.83294, 1.26788),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 5,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 4,
    Name = "Lights",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(248, 217, 109),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864712",
    Reflectance = 0,
    RelCF = CFrame.new(-0.04137, 0.15601, -0.25344, 0.99472, 0.0493, 0.08997, -0.04759, 0.99865, -0.02099, -0.09088, 0.0166, 0.99572),
    Size = Vector3.new(0.64613, 0.7764, 1.10341),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 7,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 6,
    Name = "Lights",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(248, 217, 109),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864833",
    Reflectance = 0,
    RelCF = CFrame.new(0.00167, 0.06058, -1.00051, 0.99472, 0.0493, 0.08997, -0.04759, 0.99865, -0.02099, -0.09088, 0.0166, 0.99572),
    Size = Vector3.new(0.05203, 0.09871, 0.06772),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 9,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 8,
    Name = "Lights",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(248, 217, 109),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864925",
    Reflectance = 0,
    RelCF = CFrame.new(0.0848, 0.10629, -0.45204, 0.99472, 0.0493, 0.08997, -0.04759, 0.99865, -0.02099, -0.09088, 0.0166, 0.99572),
    Size = Vector3.new(0.5964, 0.87543, 1.30518),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 11,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 10,
    Name = "Lights",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(248, 217, 109),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408864995",
    Reflectance = 0,
    RelCF = CFrame.new(0.00178, 0.1181, -0.08321, 0.99472, 0.0493, 0.08997, -0.04759, 0.99865, -0.02099, -0.09088, 0.0166, 0.99572),
    Size = Vector3.new(0.6152, 0.84724, 0.67052),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Class = "Attachment",
    Id = 12,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.00001, -0.20001, 0.0899, 1, 0, 0, 0, 0.64276, 0.76607, -0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 13,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://15408863676",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Size = Vector3.new(0.83339, 1.38372, 2.5195),
    TextureID = "rbxassetid://15408849730",
    Transparency = 0,
},
},
    },
    ["Flora"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://139276091458016",
    ItemID = 138204709945147,
    ItemName = "Flora",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "Attachment",
    Id = 2,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0, -0.20001, 0.08992, 1, -0, -0, -0, 0.64276, 0.76607, 0, -0.76606, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(143, 34, 34),
    DoubleSided = true,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://108253816085047",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Size = Vector3.new(0.58906, 1.56705, 2.28524),
    TextureID = "rbxassetid://116621225933096",
    Transparency = 0,
},
},
    },
    ["FlowerwoodGun"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=16963894455",
    ItemID = 16963894455,
    ItemName = "Flowerwood Gun",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "Attachment",
    Id = 2,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.18661, 0.12323, 1, 0, 0, 0, 0.17362, 0.98481, 0, -0.98481, 0.17362),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://16895099893",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Size = Vector3.new(0.66524, 1.54, 2.59449),
    TextureID = "rbxassetid://16895448237",
    Transparency = 0,
},
},
    },
    ["GingerLuger"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 4.18879,
    Y = 0,
    Z = 0,
},
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2674983099",
    ItemID = 2674983099,
    ItemName = "Ginger Luger",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2018",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=95356090",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.8, 1.8, 1.8),
    TextureId = "rbxassetid://2702668339",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.14999, 0.03833, 0.33319, 1, -0, 0, 0, 0, 1, 0, -1, -0),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.51, 1.18, 1.35),
    Transparency = 0,
},
},
    },
    ["Gingermint_G"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=11872179646",
    ItemID = 11872179646,
    ItemName = "Gingermint",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2022",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://11866444071",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.04606, 0.04606, 0.04606),
    TextureId = "rbxassetid://11866444253",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0.09469, -0.09924, 0.23668, 0.99179, 0.11365, 0.05858, -0.11578, 0.60394, 0.78857, 0.05425, -0.78888, 0.61214),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.SmoothPlastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.39795, 1.02803, 2.37765),
    Transparency = 0,
},
},
    },
    ["GreenLuger"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 4.18879,
    Y = 0,
    Z = 0,
},
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=332044679",
    ItemID = 332044679,
    ItemName = "Green Luger",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2015",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=95356090",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.8, 1.8, 1.8),
    TextureId = "http://www.roblox.com/asset/?id=126534866",
    VertexColor = Vector3.new(0, 1, 0),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.14999, 0.03836, 0.33319, 1, 0, 0, 0, -0, 1, 0, -1, 0),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.SmoothPlastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.2, 1.83, 1.03),
    Transparency = 0,
},
},
    },
    ["Hallowgun"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 2.79253,
    Y = 1.5708,
    Z = 0.7854,
},
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=5877089721",
    ItemID = 5878721461,
    ItemName = "Hallowgun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2020",
},
        Model = {
    Children = {
    {
    Class = "Attachment",
    Id = 2,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0.22485, 0.04465, -0, 0, 0.99619, -0.08719, -0, 0.08719, 0.99619, 1, -0, 0),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://5841866437",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
    Size = Vector3.new(2.04, 1.07989, 0.37193),
    TextureID = "http://www.roblox.com/asset/?id=5841868338",
    Transparency = 0,
},
},
    },
    ["Icebeam"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=8305000161",
    ItemID = 8311005531,
    ItemName = "Icebeam",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2021",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://8310908064",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Size = Vector3.new(0.328, 2.199, 1.09),
    TextureID = "rbxassetid://8231066536",
    Transparency = 0,
},
},
    },
    ["Iceblaster"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=6121579464",
    ItemID = 6125814417,
    ItemName = "Iceblaster",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2020",
},
        Model = {
    Children = {
    {
    Class = "Attachment",
    Id = 2,
    Name = "Forward",
    Props = {
    RelCF = CFrame.new(0, 1, 0.00003, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Up",
    Props = {
    RelCF = CFrame.new(-0.00002, 0, 1.00003, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://6125828567",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Size = Vector3.new(0.4432, 1.92998, 1.02381),
    TextureID = "rbxassetid://6120563948",
    Transparency = 0,
},
},
    },
    ["Jinglegun"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=6121678262",
    ItemID = 6125742758,
    ItemName = "Jinglegun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2020",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://6125843704",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1, 1, 1),
    TextureId = "rbxassetid://6125843755",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.751, 1.799, 1.175),
    Transparency = 0,
},
},
    },
    ["LaserChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Image = "rbxassetid://3187422628",
    ItemID = 3187395952,
    ItemName = "Laser",
    ItemType = "Gun",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://130099641",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.5, 0.5, 0.5),
    TextureId = "",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 4,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://3171220436",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 6,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.51, 1.18, 1.35),
    Transparency = 0,
},
},
    },
    ["Laser"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://3187422496",
    ItemID = 238546983,
    ItemName = "Laser",
    ItemType = "Gun",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=130099641",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.5, 0.5, 0.5),
    TextureId = "http://www.roblox.com/asset?id=161254231",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.51, 1.18, 1.35),
    Transparency = 0,
},
},
    },
    ["Lightbringer"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 3.75246,
    Y = 0,
    Z = 0,
},
    Image = "http://www.roblox.com/asset/?id=4751387063",
    ItemID = 4749070432,
    ItemName = "Lightbringer",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://4730813852",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.039, 0.039, 0.039),
    TextureId = "http://www.roblox.com/asset/?id=4728487789",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.1866, 0.12323, 1, -0, -0, 0, 0.17362, 0.98481, 0, -0.98481, 0.17362),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.398, 1.62, 1.964),
    Transparency = 0,
},
},
    },
    ["ChromaLightbringer"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 3.75246,
    Y = 0,
    Z = 0,
},
    Chroma = true,
    Image = "http://www.roblox.com/asset/?id=4751507078",
    ItemID = 4751500761,
    ItemName = "Lightbringer",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://4730813852",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.03639, 0.035, 0.035),
    TextureId = "rbxassetid://5278764604",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 4,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Back,
    Texture = "rbxassetid://5278766434",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.18661, 0.12323, 1, 0, 0, 0, 0.17362, 0.98481, 0, -0.98481, 0.17362),
},
},
    {
    Class = "RigidConstraint",
    Id = 6,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.42663, 1.37, 1.65),
    Transparency = 0,
},
},
    },
    ["Luger"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 4.18879,
    Y = 0,
    Z = 0,
},
    Image = "rbxassetid://3187399148",
    ItemID = 198042673,
    ItemName = "Luger",
    ItemType = "Gun",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=95356090",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.8, 1.8, 1.8),
    TextureId = "http://www.roblox.com/asset/?id=126534866",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.15, 0.03836, 0.33322, 1, 0, 0, 0, 0, 1, 0, -1, -0),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.51, 1.18, 1.35),
    Transparency = 0,
},
},
    },
    ["LugerChroma"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 4.18879,
    Y = 0,
    Z = 0,
},
    Chroma = true,
    Image = "rbxassetid://3187399258",
    ItemID = 3187395551,
    ItemName = "Luger",
    ItemType = "Gun",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://95356090",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.8, 1.8, 1.8),
    TextureId = "",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 4,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 9, 0),
    Face = Enum.NormalId.Back,
    Texture = "rbxassetid://3171206966",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.15, 0.03835, 0.33322, 1, 0, 0, 0, 0, 1, -0, -1, -0),
},
},
    {
    Class = "RigidConstraint",
    Id = 6,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.51, 1.18, 1.35),
    Transparency = 0,
},
},
    },
    ["Lugercane"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 4.18879,
    Y = 0,
    Z = 0,
},
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=4535482609",
    ItemID = 4535482609,
    ItemName = "Lugercane",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2019",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://95356090",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.8, 1.8, 1.8),
    TextureId = "rbxassetid://4835358188",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0, -0.18655, 0.12321, 1, 0, 0, 0, 0.17362, 0.98481, 0, -0.98481, 0.17362),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.51, 1.18, 1.35),
    Transparency = 0,
},
},
    },
    ["Makeshift"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=11229837140",
    ItemID = 11229837140,
    ItemName = "Makeshift",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2022",
},
        Model = {
    Children = {
    {
    Class = "Attachment",
    Id = 2,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.19998, 0.08992, 1, -0, 0, -0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://11158364935",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
    Size = Vector3.new(0.58832, 1.25, 2.73145),
    TextureID = "http://www.roblox.com/asset/?id=11274360089",
    Transparency = 0,
},
},
    },
    ["Minty"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 0.5236,
    Y = 3.14159,
    Z = 0,
},
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=4528291487",
    ItemID = 4535408229,
    ItemName = "Minty",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2019",
},
        Model = {
    Children = {
    {
    Class = "Attachment",
    Id = 2,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0.05, -0.07257, 0.23923, -1, 0, 0, 0, -0, -1, 0, -1, -0),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://4528424409",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Size = Vector3.new(0.33348, 1.35042, 1.88001),
    TextureID = "rbxassetid://4528424475",
    Transparency = 0,
},
},
    },
    ["Ocean_G"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://13933165014",
    ItemID = 13945898892,
    ItemName = "Ocean",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://13928587755",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.07872, 0.04308, 0.04678),
    TextureId = "rbxassetid://13928590054",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.19999, 0.08994, 1, -0, 0, 0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.03, 0.23, 0.05387),
    Transparency = 0,
},
},
    },
    ["Pearl_G"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=18322646152",
    ItemID = 18322646152,
    ItemName = "Pearlshine",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "Attachment",
    Id = 2,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.20001, 0.08991, 1, -0, 0, 0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://18280804203",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Size = Vector3.new(0.56846, 1.38161, 2.15482),
    TextureID = "rbxassetid://18280805635",
    Transparency = 0,
},
},
    },
    ["Plasmabeam"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=10014717343",
    ItemID = 10014717343,
    ItemName = "Plasmabeam",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://9702755186",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.04235, 0.04632, 0.04392),
    TextureId = "rbxassetid://10015208201",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.06429, 0.05646, 0.19186, 1, -0, 0, -0, 0.29232, 0.95632, 0, -0.95632, 0.29232),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.36561, 1.17183, 2.1575),
    Transparency = 0,
},
},
    },
    ["Rainbow_G"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=12966354606",
    ItemID = 12966354606,
    ItemName = "Rainbow Gun",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "Attachment",
    Id = 2,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.19998, 0.08991, 1, -0, 0, -0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://12921221200",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Size = Vector3.new(0.42839, 1.21989, 2.59464),
    TextureID = "rbxassetid://12921231088",
    Transparency = 0,
},
},
    },
    ["RaygunChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Halloween",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=83259634072260",
    ItemID = 139431943195380,
    ItemName = "Raygun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Children = {
    {
    Class = "EqualizerSoundEffect",
    Id = 3,
    Name = "EqualizerSoundEffect",
    Props = {},
},
},
    Class = "Sound",
    Id = 2,
    Name = "AltSound",
    Props = {},
},
    {
    Class = "SpecialMesh",
    Id = 4,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://115447220952926",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0472, 0.0472, 0.0472),
    TextureId = "rbxassetid://127881437685243",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Id = 5,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://73231950532216",
    Transparency = 0,
    ZIndex = 0,
},
},
    {
    Class = "Attachment",
    Id = 6,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.20004, 0.08991, 1, 0, -0, -0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "Beam",
    Id = 7,
    Name = "CustomBeam",
    Props = {
    Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 4)), ColorSequenceKeypoint.new(0.18339, Color3.fromRGB(170, 0, 156)), ColorSequenceKeypoint.new(0.391, Color3.fromRGB(0, 0, 197)), ColorSequenceKeypoint.new(0.61938, Color3.fromRGB(0, 255, 247)), ColorSequenceKeypoint.new(0.8045, Color3.fromRGB(0, 166, 11)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 238, 0)) }),
    CurveSize0 = 0,
    CurveSize1 = 0,
    Enabled = true,
    FaceCamera = false,
    LightEmission = 0.5,
    LightInfluence = 0,
    Segments = 10,
    Texture = "",
    TextureLength = 1,
    TextureMode = Enum.TextureMode.Stretch,
    TextureSpeed = 1,
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5, 0), NumberSequenceKeypoint.new(1, 0.5, 0) }),
    Width0 = 0.2,
    Width1 = 0.2,
    ZOffset = 0,
},
},
    {
    Class = "RigidConstraint",
    Id = 8,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Glass,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.69, 1.643, 2.355),
    Transparency = 0,
},
},
    },
    ["Raygun"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=139431943195380",
    ItemID = 139431943195380,
    ItemName = "Raygun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Children = {
    {
    Class = "EqualizerSoundEffect",
    Id = 3,
    Name = "EqualizerSoundEffect",
    Props = {},
},
},
    Class = "Sound",
    Id = 2,
    Name = "AltSound",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0, -0.20001, 0.08994, 1, 0, 0, 0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "Beam",
    Id = 5,
    Name = "CustomBeam",
    Props = {
    Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 0)), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 0)) }),
    CurveSize0 = 0,
    CurveSize1 = 0,
    Enabled = true,
    FaceCamera = false,
    LightEmission = 0.5,
    LightInfluence = 0,
    Segments = 10,
    Texture = "",
    TextureLength = 1,
    TextureMode = Enum.TextureMode.Stretch,
    TextureSpeed = 1,
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5, 0), NumberSequenceKeypoint.new(1, 0.5, 0) }),
    Width0 = 0.2,
    Width1 = 0.2,
    ZOffset = 0,
},
},
    {
    Class = "RigidConstraint",
    Id = 6,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Slate,
    MeshId = "rbxassetid://115447220952926",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Size = Vector3.new(0.69024, 1.64298, 2.35538),
    TextureID = "rbxassetid://127881437685243",
    Transparency = 0,
},
},
    },
    ["RedLuger"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 4.18879,
    Y = 0,
    Z = 0,
},
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=332044583",
    ItemID = 332044583,
    ItemName = "Red Luger",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2015",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=95356090",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.8, 1.8, 1.8),
    TextureId = "http://www.roblox.com/asset/?id=126534866",
    VertexColor = Vector3.new(1, 0.2, 0.3),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.15, 0.03833, 0.33322, 1, 0, 0, 0, 0, 1, 0, -1, 0),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(0, 143, 156),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.51, 1.18, 1.35),
    Transparency = 0,
},
},
    },
    ["SharkChroma"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = -2.0944,
    Y = 0,
    Z = 0,
},
    Chroma = true,
    Image = "rbxassetid://3187421856",
    ItemID = 3187395738,
    ItemName = "Shark",
    ItemType = "Gun",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://118269783",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.44, 0.44, 0.44),
    TextureId = "rbxassetid://3171214838",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 4,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 18, 0),
    Face = Enum.NormalId.Back,
    Texture = "rbxassetid://3171214969",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.15, -0.24356, 0.23059, 1, 0, 0, 0, 0, 1, 0, -1, -0),
},
},
    {
    Class = "RigidConstraint",
    Id = 6,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.8, 1.02, 2.07),
    Transparency = 0,
},
},
    },
    ["Shark"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = -2.0944,
    Y = 0,
    Z = 0,
},
    Image = "rbxassetid://3187421705",
    ItemID = 203858533,
    ItemName = "Shark",
    ItemType = "Gun",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=118269783",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.44, 0.44, 0.44),
    TextureId = "rbxassetid://1106696354",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0.00634, 0.03519, -0.22076, 0.99817, -0.06049, -0.00075, 0.00608, 0.08798, 0.9961, -0.06019, -0.99428, 0.08818),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.58, 1.34, 2.48),
    Transparency = 0,
},
},
    },
    ["Snowcannon"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=129186939023729",
    ItemID = 129186939023729,
    ItemName = "Snowcannon",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Class = "Sound",
    Id = 2,
    Name = "AltSound",
    Props = {},
},
    {
    Class = "WeldConstraint",
    Id = 3,
    Name = "WeldConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, 0.00003, 0.0899, 1, -0, 0, 0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "Beam",
    Id = 5,
    Name = "CustomBeam",
    Props = {
    Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)) }),
    CurveSize0 = 0,
    CurveSize1 = 0,
    Enabled = true,
    FaceCamera = false,
    LightEmission = 0.5,
    LightInfluence = 0,
    Segments = 10,
    Texture = "",
    TextureLength = 1,
    TextureMode = Enum.TextureMode.Stretch,
    TextureSpeed = 1,
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5, 0), NumberSequenceKeypoint.new(1, 0.5, 0) }),
    Width0 = 0.5,
    Width1 = 0.5,
    ZOffset = 0,
},
},
    {
    Class = "MeshPart",
    Id = 6,
    Name = "Glass",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(248, 248, 248),
    DoubleSided = false,
    Material = Enum.Material.SmoothPlastic,
    MeshId = "rbxassetid://127037890709284",
    Reflectance = 0,
    RelCF = CFrame.new(-915.88696, 1985.51025, 2664.40527, -0.88933, -0.25869, -0.37707, -0.25617, -0.40121, 0.87944, -0.37879, 0.8787, 0.29054),
    Size = Vector3.new(0.46142, 0.46142, 1.40329),
    TextureID = "",
    Transparency = 0.8,
},
},
    {
    Class = "RigidConstraint",
    Id = 7,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.SmoothPlastic,
    MeshId = "rbxassetid://99836890880541",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Size = Vector3.new(0.55858, 1.35489, 2.49957),
    TextureID = "rbxassetid://122392330922281",
    Transparency = 0,
},
},
    },
    ["SnowcannonChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "rbxassetid://93075282395578",
    ItemID = 129186939023729,
    ItemName = "Snowcannon",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Class = "Sound",
    Id = 2,
    Name = "AltSound",
    Props = {},
},
    {
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 0, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://84894022221722",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0, -0.25153, 0.11305, 1, -0, 0, 0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "SpecialMesh",
    Id = 5,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://99836890880541",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.04964, 0.04964, 0.04964),
    TextureId = "rbxassetid://122392330922281",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Beam",
    Id = 6,
    Name = "CustomBeam",
    Props = {
    Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 4)), ColorSequenceKeypoint.new(0.18339, Color3.fromRGB(170, 0, 156)), ColorSequenceKeypoint.new(0.391, Color3.fromRGB(0, 0, 197)), ColorSequenceKeypoint.new(0.61938, Color3.fromRGB(0, 255, 247)), ColorSequenceKeypoint.new(0.8045, Color3.fromRGB(0, 166, 11)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 238, 0)) }),
    CurveSize0 = 0,
    CurveSize1 = 0,
    Enabled = true,
    FaceCamera = false,
    LightEmission = 0.5,
    LightInfluence = 0,
    Segments = 10,
    Texture = "",
    TextureLength = 1,
    TextureMode = Enum.TextureMode.Stretch,
    TextureSpeed = 1,
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5, 0), NumberSequenceKeypoint.new(1, 0.5, 0) }),
    Width0 = 0.5,
    Width1 = 0.5,
    ZOffset = 0,
},
},
    {
    Class = "RigidConstraint",
    Id = 7,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.559, 1.355, 2.5),
    Transparency = 0,
},
},
    },
    ["WraithGun"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=75233248021696",
    ItemID = 75233248021696,
    ItemName = "Soul",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2024",
},
        Model = {
    Children = {
    {
    Class = "Attachment",
    Id = 2,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.19998, 0.0899, 1, 0, 0, 0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Slate,
    MeshId = "rbxassetid://79527507796407",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Size = Vector3.new(0.45523, 1.37271, 2.21931),
    TextureID = "rbxassetid://80102752403085",
    Transparency = 0,
},
},
    },
    ["Spectre2022"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=11229779932",
    ItemID = 11229779932,
    ItemName = "Spectre",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2022",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://11165536294",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.05246, 0.05246, 0.05246),
    TextureId = "rbxassetid://11165715120",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.SmoothPlastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.2, 1.83, 1.03),
    Transparency = 0,
},
},
    },
    ["Sugar"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 4.18879,
    Y = 0,
    Z = 3.14159,
},
    Event = "Christmas",
    Image = "rbxassetid://3215356000",
    ItemID = 332848695,
    ItemName = "Sugar",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2015",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=101086719",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.5, 0.5, 0.5),
    TextureId = "http://www.roblox.com/asset/?id=101086650",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0.1, 0.28233, 0.30722, -1, 0, 0, 0, -0.08713, -0.9962, 0, -0.9962, 0.08713),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(196, 40, 28),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.2, 1, 1.9),
    Transparency = 0,
},
},
    },
    ["SunsetGun"] = {
        Complete = true,
        Meta = {
    Event = "Summer",
    FX = true,
    Image = "rbxthumb://type=Asset&w=150&h=150&id=129480661108374",
    ItemID = 129480661108374,
    ItemName = "Sunrise",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://109742397574153",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.04585, 0.04585, 0.04585),
    TextureId = "rbxassetid://71731808219690",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(2555, 2322, 200),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://122480499480858",
    Transparency = 1,
    ZIndex = 1,
},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.19998, 0.0899, 1, -0, -0, -0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.459, 1.355, 2.346),
    Transparency = 0,
},
},
    },
    ["SunsetGunChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Summer",
    FX = true,
    Image = "rbxthumb://type=Asset&w=150&h=150&id=124766755976937",
    ItemID = 129480661108374,
    ItemName = "Sunrise",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://109742397574153",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0471, 0.0471, 0.0471),
    TextureId = "rbxassetid://71731808219690",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.19998, 0.08992, 1, 0, -0, -0, 0.64276, 0.76607, -0, -0.76607, 0.64276),
},
},
    {
    Class = "Decal",
    Id = 4,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://87234234470516",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "Decal",
    Id = 5,
    Name = "Glow",
    Props = {
    Color3 = Color3.fromRGB(2555, 2322, 200),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://122480499480858",
    Transparency = 1,
    ZIndex = 2,
},
},
    {
    Class = "RigidConstraint",
    Id = 6,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.48417, 1.37511, 2.08516),
    Transparency = 0,
},
},
    },
    ["SwirlyGunChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "http://www.roblox.com/asset/?id=8311453396",
    ItemID = 8311393414,
    ItemName = "Swirly Gun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2021",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://8310911339",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1, 1, 1),
    TextureId = "rbxassetid://10044501316",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 4,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://10044507532",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 6,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(1.04973, 3.2087, 1.6),
    Transparency = 0,
},
},
    },
    ["SwirlyGun"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=8305002569",
    ItemID = 8305264097,
    ItemName = "Swirly Gun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2021",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://8310911339",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Size = Vector3.new(0.469, 2.539, 1.1515),
    TextureID = "rbxassetid://8293539377",
    Transparency = 0,
},
},
    },
    ["TravelerGun"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=15091442039",
    ItemID = 15091442039,
    ItemName = "Traveler's Gun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2023",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://15090814396",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Size = Vector3.new(0.48155, 1.26318, 2.45505),
    TextureID = "rbxassetid://15090814672",
    Transparency = 0,
},
},
    },
    ["TravelerGunChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Halloween",
    Image = "rbxassetid://15097920149",
    ItemID = 15097897227,
    ItemName = "Traveler's Gun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2023",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://15090814396",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.04839, 0.0491, 0.04924),
    TextureId = "rbxassetid://15090814672",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Top,
    Texture = "rbxassetid://138224985315804",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.57198, 0.52873, 2.52),
    Transparency = 0,
},
},
    },
    ["TreatChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Valentines",
    Image = "rbxassetid://121364530728626",
    ItemID = 131626924640663,
    ItemName = "Treat",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
    Year = "2026",
},
        Model = {
    Children = {
    {
    Class = "Decal",
    Id = 2,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://71260815789113",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.20004, 0.08987, 1, 0, -0, 0, 0.64276, 0.76607, -0, -0.76607, 0.64276),
},
},
    {
    Class = "SpecialMesh",
    Id = 4,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://135790480817772",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.05384, 0.05384, 0.05384),
    TextureId = "rbxassetid://86649236464456",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.55352, 1.57208, 2.38384),
    Transparency = 0,
},
},
    },
    ["VampireGun"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=90274872705656",
    ItemID = 90274872705656,
    ItemName = "Vampire's Gun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2024",
},
        Model = {
    Children = {
    {
    Class = "Attachment",
    Id = 2,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0, -0.20001, 0.08992, 1, -0, 0, -0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Slate,
    MeshId = "rbxassetid://126591885289479",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Size = Vector3.new(0.42254, 1.29266, 2.41271),
    TextureID = "rbxassetid://104946799389637",
    Transparency = 0,
},
},
    },
    ["VampireGunChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=85107391551890",
    ItemID = 90274872705656,
    ItemName = "Vampire's Gun",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2024",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://126591885289479",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.05, 0.05, 0.05),
    TextureId = "rbxassetid://104946799389637",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 9, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://126923923696531",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.20001, 0.08989, 1, -0, 0, 0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.422, 1.292, 2.412),
    Transparency = 0,
},
},
    },
    ["WatergunChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Image = "rbxassetid://18351465514",
    ItemID = 18351401528,
    ItemName = "Watergun",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://18280999342",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.03947, 0.03947, 0.03947),
    TextureId = "rbxassetid://18281003313",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://18335602807",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.20004, 0.0899, 1, 0, 0, 0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.448, 1.365, 2),
    Transparency = 0,
},
},
    },
    ["Watergun"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=18351388416",
    ItemID = 18351388416,
    ItemName = "Watergun",
    ItemType = "Gun",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://18280999342",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.03947, 0.03947, 0.03947),
    TextureId = "rbxassetid://18281003313",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0, -0.20001, 0.08992, 1, -0, 0, -0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.448, 1.365, 2),
    Transparency = 0,
},
},
    },
    ["XenoGun"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=96859273002742",
    ItemID = 79722325448464,
    ItemName = "Xenoshot",
    ItemType = "Gun",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Class = "Attachment",
    Id = 2,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, -0.19998, 0.0899, 1, 0, 0, 0, 0.64276, 0.76607, 0, -0.76607, 0.64276),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "GunDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(143, 34, 34),
    DoubleSided = true,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://96867436912658",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Size = Vector3.new(0.28155, 1.31834, 2.66752),
    TextureID = "rbxassetid://103568875118220",
    Transparency = 0,
},
},
    },
    ["Scythe"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=375690925",
    ItemID = 2511791893,
    ItemName = "Batwing",
    ItemType = "Knife",
    RadioOffset = {
    X = -1.1,
    Y = -1.4,
    Z = -0.2,
},
    Rarity = "Ancient",
    Year = "2018",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=305826272",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1, 1, 1),
    TextureId = "rbxassetid://2511673515",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 2.9, 1.6),
    Transparency = 0,
},
},
    },
    ["Celestial"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=136673966529736",
    ItemID = 136673966529736,
    ItemName = "Celestial",
    ItemType = "Knife",
    Rarity = "Ancient",
    Year = "2024",
},
        Model = {
    Children = {
    {
    Class = "SurfaceAppearance",
    Id = 2,
    Name = "SurfaceAppearance",
    Props = {},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://109711282082830",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Size = Vector3.new(0.39762, 2.66487, 2.364),
    TextureID = "rbxassetid://79010754957272",
    Transparency = 0,
},
},
    },
    ["ElderwoodScythe"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=4468593654",
    ItemID = 4211148191,
    ItemName = "Elderwood Scythe",
    ItemType = "Knife",
    Rarity = "Ancient",
    Year = "2019",
},
        Model = {
    Children = {
    {
    Class = "Attachment",
    Id = 2,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.10158, 0.15964, 0.15613, 0.999, -0.02982, -0.03345, 0.04003, 0.92926, 0.36726, 0.02013, -0.36823, 0.92952),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://4217523241",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Size = Vector3.new(0.28809, 3.82182, 2.61529),
    TextureID = "http://www.roblox.com/asset/?id=4210044808",
    Transparency = 0,
},
},
    },
    ["Hallowscythe"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=5877016863",
    ItemID = 5877016863,
    ItemName = "Hallowscythe",
    ItemType = "Knife",
    Rarity = "Ancient",
    Year = "2020",
},
        Model = {
    Children = {
    {
    Class = "Attachment",
    Id = 2,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.00824, 0.0546, 0.62405, -0.99868, 0.04691, 0.02085, 0.04573, 0.99751, -0.05374, -0.02332, -0.05271, -0.99834),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://5841877975",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Size = Vector3.new(0.39243, 3.54155, 2.9425),
    TextureID = "http://www.roblox.com/asset/?id=5841879647",
    Transparency = 0,
},
},
    },
    ["Icebreaker"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=6121572723",
    ItemID = 6125729383,
    ItemName = "Icebreaker",
    ItemType = "Knife",
    Rarity = "Ancient",
    Year = "2020",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://6124173614",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Size = Vector3.new(0.41062, 3.07429, 1.95539),
    TextureID = "rbxassetid://6124173821",
    Transparency = 0,
},
},
    },
    ["Icewing"] = {
        Complete = true,
        Meta = {
    DisplayID = 3183212622,
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2669997196",
    ItemID = 3183085102,
    ItemName = "Icewing",
    ItemType = "Knife",
    Rarity = "Ancient",
    ThrowingHandle = 3183093706,
    Year = "2018",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://3183449780",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.085, 0.085, 0.085),
    TextureId = "rbxassetid://2279588369",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.0031, -0.00953, 0.2059, -0.99976, 0.01674, 0.01386, 0.02037, 0.9442, 0.32875, -0.00759, 0.32896, -0.94431),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.40003, 4.05, 1.8),
    Transparency = 0,
},
},
    },
    ["Logchopper"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=4528268775",
    ItemID = 4535644282,
    ItemName = "Logchopper",
    ItemType = "Knife",
    Rarity = "Ancient",
    Year = "2019",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=4535643726",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.96, 0.96, 0.96),
    TextureId = "rbxassetid://5211110240",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    },
    ["NikKnife"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2533350813",
    ItemID = 2533351841,
    ItemName = "Nik's Scythe",
    ItemType = "Knife",
    RadioOffset = {
    X = -1.1,
    Y = -1.4,
    Z = -0.2,
},
    Rarity = "Ancient",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=305826272",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1, 1, 1),
    TextureId = "rbxassetid://2533345412",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    },
    ["SwirlyAxe"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=8304801000",
    ItemID = 8304801000,
    ItemName = "Swirly Axe",
    ItemType = "Knife",
    Rarity = "Ancient",
    Year = "2021",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://8293463844",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Size = Vector3.new(0.51346, 2.89648, 2.66),
    TextureID = "rbxassetid://8293464070",
    Transparency = 0,
},
},
    },
    ["TravelerAxe"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=15070870271",
    ItemID = 15070870271,
    ItemName = "Traveler's Axe",
    ItemType = "Knife",
    Rarity = "Ancient",
    Year = "2023",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://15057341638",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
    Size = Vector3.new(0.60441, 3.406, 2.18736),
    TextureID = "rbxassetid://15057460725",
    Transparency = 0,
},
},
    },
    ["VampireAxe"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=130837676383567",
    ItemID = 130837676383567,
    ItemName = "Vampire's Axe",
    ItemType = "Knife",
    Rarity = "Ancient",
    Year = "2024",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Slate,
    MeshId = "rbxassetid://92263601594064",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
    Size = Vector3.new(0.31198, 3.62749, 1.92278),
    TextureID = "rbxassetid://73008954478338",
    Transparency = 0,
},
},
    },
    ["UFOKnife"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=77607127867154",
    ItemID = 77607127867154,
    ItemName = "Alienbeam",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://86649405964534",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
    Size = Vector3.new(0.93289, 3.79124, 1.0541),
    TextureID = "rbxassetid://94763497877100",
    Transparency = 0,
},
},
    },
    ["UFOKnifeChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Halloween",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=104256106059730",
    ItemID = 77607127867154,
    ItemName = "Alienbeam",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://86649405964534",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.07697, 0.07697, 0.07697),
    TextureId = "rbxassetid://94763497877100",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 0, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://138018131999412",
    Transparency = 0,
    ZIndex = 0,
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Glass,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.933, 3.791, 1.054),
    Transparency = 0,
},
},
    },
    ["AuroraKnife"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=101343256002049",
    ItemID = 101343256002049,
    ItemName = "Australis",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2024",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(143, 34, 34),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://16025287191",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Size = Vector3.new(0.22988, 3.76599, 1.15339),
    TextureID = "rbxassetid://97521579968070",
    Transparency = 0,
},
},
    },
    ["ZombieBat"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=11229814357",
    ItemID = 11229814357,
    ItemName = "Bat",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2022",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://11182796403",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Size = Vector3.new(0.78195, 3.70306, 0.78373),
    TextureID = "rbxassetid://11192090515",
    Transparency = 0,
},
},
    },
    ["BattleAxe"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=1133237368",
    ItemID = 1133237368,
    ItemName = "BattleAxe",
    ItemType = "Knife",
    RadioAngles = {
    X = 2.0944,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1,
    Y = -1.4,
    Z = 0.2,
},
    Rarity = "Godly",
    Year = "2017",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://1084767698",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.56, 0.56, 0.56),
    TextureId = "rbxassetid://1084767901",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    },
    ["BattleAxe2"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2513535503",
    ItemID = 2513535503,
    ItemName = "BattleAxe II",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2018",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://2397016406",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Size = Vector3.new(0.37879, 3.6555, 1.67011),
    TextureID = "rbxassetid://2513526862",
    Transparency = 0,
},
},
    },
    ["Bioblade"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/asset/?id=4751540097",
    ItemID = 4751539262,
    ItemName = "Bioblade",
    ItemType = "Knife",
    Offset = {
    X = -0.1,
    Y = -0.2,
    Z = 0.6,
},
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://4662600017",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Size = Vector3.new(0.31064, 3.42103, 1.08776),
    TextureID = "http://www.roblox.com/asset/?id=4751538400",
    Transparency = 0,
},
},
    },
    ["Bloom"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://132419834610569",
    ItemID = 128553215441980,
    ItemName = "Bloom",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(143, 34, 34),
    DoubleSided = true,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://73266355643345",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Size = Vector3.new(0.46137, 3.7, 1.03854),
    TextureID = "rbxassetid://103489229144925",
    Transparency = 0,
},
},
    },
    ["BlueSeer"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://3184139996",
    ItemID = 3184125087,
    ItemName = "Blue Seer",
    ItemType = "Knife",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=156092238",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.91, 1),
    TextureId = "rbxassetid://3184062977",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.5, 3.1, 1),
    Transparency = 0,
},
},
    },
    ["Boneblade"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2513505477",
    ItemID = 2513505477,
    ItemName = "Boneblade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2018",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://1857106669",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.7, 0.7),
    TextureId = "rbxassetid://2516324337",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    },
    ["BonebladeChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2513597845",
    ItemID = 2513598419,
    ItemName = "Boneblade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2018",
},
        Model = {
    Children = {
    {
    Children = {
    {
    Class = "Script",
    Id = 3,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 2,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 9, 0),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://2513578115",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "SpecialMesh",
    Id = 4,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://1857106669",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.73, 0.73, 0.73),
    TextureId = "rbxassetid://2513576265",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 6,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    },
    ["Candleflame"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=7805833970",
    ItemID = 7805833970,
    ItemName = "Candleflame",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2021",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://7791364860",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
    Size = Vector3.new(0.44978, 3.33759, 1.10873),
    TextureID = "rbxassetid://7791364988",
    Transparency = 0,
},
},
    },
    ["CandleflameChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Halloween",
    Image = "http://www.roblox.com/asset/?id=7806149582",
    ItemID = 7806121918,
    ItemName = "Candleflame",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2021",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://7791364860",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.06, 0.06, 0.06),
    TextureId = "rbxassetid://7806078587",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 4,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 9, 0),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://7806088865",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 6,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    },
    ["Candy"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=332021011",
    ItemID = 332021011,
    ItemName = "Candy",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2015",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=19040337",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.1, 1.4, 1.1),
    TextureId = "http://www.roblox.com/asset/?id=19040326",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(205, 205, 205),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.6),
    Transparency = 0,
},
},
    },
    ["Chill"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=332022166",
    ItemID = 332022166,
    ItemName = "Chill",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2015",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=105329941",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.5, 0.5, 0.5),
    TextureId = "http://www.roblox.com/asset/?id=105978218",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    },
    ["Clockwork"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=360609441",
    ItemID = 473570519,
    ItemName = "Clockwork",
    ItemType = "Knife",
    RadioAngles = {
    X = 3.66519,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.3,
    Z = 0,
},
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=352571495",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.1, 1.6, 1.2),
    TextureId = "http://www.roblox.com/asset/?id=352570357",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.00151, -0.12701, -0.15448, -0.99867, 0.03727, 0.03568, -0.04098, -0.15276, -0.98741, -0.03135, -0.98756, 0.15409),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 0.65, 3),
    Transparency = 0,
},
},
    },
    ["Cookieblade"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=6121574620",
    ItemID = 6125733703,
    ItemName = "Cookieblade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2020",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://6123168377",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Size = Vector3.new(0.233, 2.64, 0.89999),
    TextureID = "rbxassetid://6123168583",
    Transparency = 0,
},
},
    },
    ["Gingermint_K"] = {
        Complete = false,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=11855306927",
    ItemID = 11855306927,
    ItemName = "Cookiecane",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2022",
},
        Model = {
    Children = {
    {
    Class = "FileMesh",
    Id = 2,
    Name = "Mesh",
    Props = {},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    },
    ["Gingermint_KChroma"] = {
        Complete = false,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "rbxassetid://11979596437",
    ItemID = 11873640255,
    ItemName = "Cookiecane",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2022",
},
        Model = {
    Children = {
    {
    Class = "FileMesh",
    Id = 2,
    Name = "Mesh",
    Props = {},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 4,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(0, 255, 247),
    Face = Enum.NormalId.Back,
    Texture = "rbxassetid://11883888650",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 6,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    },
    ["Darksword"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=15080267070",
    ItemID = 15080267070,
    ItemName = "Darksword",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2023",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://15020899066",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.08, 0.08, 0.08),
    TextureId = "rbxassetid://15020899218",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    },
    ["Deathshard"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 0,
    Y = 0,
    Z = 0.7854,
},
    Image = "rbxassetid://3175017717",
    ItemID = 196750305,
    ItemName = "Deathshard",
    ItemType = "Knife",
    RadioAngles = {
    X = -1.0472,
    Y = 1.5708,
    Z = 3.14159,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.2,
    Z = 0,
},
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=62275962 ",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.75, 0.75, 0.75),
    TextureId = "http://www.roblox.com/asset/?id=192567360",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, -0.0446, -0.00031, -0.99901, 0.03549, 0.99937, -0.00189, 0.99837, -0.03553, -0.04456),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(99, 95, 98),
    Material = Enum.Material.Concrete,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.55, 2.39, 0.2),
    Transparency = 0,
},
},
    },
    ["DeathshardChroma"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 0,
    Y = 0,
    Z = 0.7854,
},
    Chroma = true,
    Image = "rbxassetid://3187397317",
    ItemID = 3187390667,
    ItemName = "Deathshard",
    ItemType = "Knife",
    RadioAngles = {
    X = -1.0472,
    Y = 1.5708,
    Z = 3.14159,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.2,
    Z = 0,
},
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://62275962",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.8, 0.8, 0.8),
    TextureId = "rbxassetid://3167029738",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 4,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 18, 0),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://3167033529",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, 0.00003, 0, -0.0446, -0.00031, -0.999, 0.03549, 0.99937, -0.00189, 0.99837, -0.03553, -0.04456),
},
},
    {
    Class = "RigidConstraint",
    Id = 6,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(99, 95, 98),
    Material = Enum.Material.Concrete,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.55, 2.39, 0.2),
    Transparency = 0,
},
},
    },
    ["Eggblade"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/asset/?id=6607512359",
    ItemID = 6607277825,
    ItemName = "Eggblade",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://6596834762",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Size = Vector3.new(0.72136, 3.43189, 0.91195),
    TextureID = "http://www.roblox.com/asset/?id=6596824396",
    Transparency = 0,
},
},
    },
    ["ElderwoodKnife"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=11254879631",
    ItemID = 11262771067,
    ItemName = "Elderwood Blade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2022",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://11238166013",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.07, 0.07, 0.07),
    TextureId = "rbxassetid://11238176757",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.276, 3.531, 1.041),
    Transparency = 0,
},
},
    },
    ["ElderwoodKnifeChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Halloween",
    Image = "http://www.roblox.com/asset/?id=11255021976",
    ItemID = 11254975176,
    ItemName = "Elderwood Blade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2022",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://11238166013",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.07, 0.07, 0.07),
    TextureId = "http://www.roblox.com/asset/?id=11370088878",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 4,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Right,
    Texture = "rbxassetid://11370095395",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 6,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.276, 3.531, 1.041),
    Transparency = 0,
},
},
    },
    ["Eternal"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=538706317",
    ItemID = 619605312,
    ItemName = "Eternal",
    ItemType = "Knife",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://532155954",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.45, 0.45, 0.45),
    TextureId = "rbxassetid://532156041",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(16, 42, 220),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.23, 2.7, 0.7),
    Transparency = 0,
},
},
    },
    ["Eternal2"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2545253030",
    ItemID = 2545253030,
    ItemName = "Eternal II",
    ItemType = "Knife",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://532155954",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.45, 0.45, 0.45),
    TextureId = "rbxassetid://2585776718",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(0, 255, 0),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.23, 2.7, 0.7),
    Transparency = 0,
},
},
    },
    ["Eternal3"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://3281170430",
    ItemID = 3279011390,
    ItemName = "Eternal III",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://532155954",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.47, 0.47, 0.47),
    TextureId = "rbxassetid://5238664918",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 3.24, 0.77),
    Transparency = 0,
},
},
    },
    ["Eternal4"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=4999958740",
    ItemID = 4999958740,
    ItemName = "Eternal IV",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://532155954",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.47, 0.47, 0.47),
    TextureId = "rbxassetid://5222717744",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 3.24, 0.77),
    Transparency = 0,
},
},
    },
    ["EternalCane"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=4488391411",
    ItemID = 4488391411,
    ItemName = "Eternalcane",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2019",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://3132923779",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.95, 0.95, 0.95),
    TextureId = "rbxassetid://4488374804",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(16, 42, 220),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.23, 2.7, 0.7),
    Transparency = 0,
},
},
    },
    ["TreeKnife2023"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    FX = true,
    Image = "rbxassetid://15694357137",
    ItemID = 15667157715,
    ItemName = "Evergreen",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2023",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://15408280573",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0046, 0.0046, 0.0046),
    TextureId = "rbxassetid://15408244684",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 5,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 4,
    Name = "LightPart",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(248, 217, 109),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281396",
    Reflectance = 0,
    RelCF = CFrame.new(0.00953, -0.00206, -0.15921, 0.99954, 0.01412, -0.02691, -0.01402, 0.9999, 0.00364, 0.02695, -0.00326, 0.99963),
    Size = Vector3.new(1.0546, 2.20523, 0.84565),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 7,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 6,
    Name = "LightPart",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(248, 217, 109),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281127",
    Reflectance = 0,
    RelCF = CFrame.new(0.05166, -0.19347, 0.10281, 0.99954, 0.01412, -0.02691, -0.01402, 0.9999, 0.00364, 0.02695, -0.00326, 0.99963),
    Size = Vector3.new(1.00342, 2.14222, 1.0312),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 9,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 8,
    Name = "LightPart",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(248, 217, 109),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281298",
    Reflectance = 0,
    RelCF = CFrame.new(-0.03924, 1.17226, -0.05783, 0.99954, 0.01412, -0.02691, -0.01402, 0.9999, 0.00364, 0.02695, -0.00326, 0.99963),
    Size = Vector3.new(0.11299, 0.13324, 0.06312),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 11,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 10,
    Name = "LightPart",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(248, 217, 109),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281195",
    Reflectance = 0,
    RelCF = CFrame.new(0.05583, -0.31531, 0.05017, 0.99954, 0.01412, -0.02691, -0.01402, 0.9999, 0.00364, 0.02695, -0.00326, 0.99963),
    Size = Vector3.new(0.93531, 1.86433, 0.91616),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 13,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 12,
    Name = "LightPart",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(248, 217, 109),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281466",
    Reflectance = 0,
    RelCF = CFrame.new(0.0132, -0.6091, 0.00861, 0.99954, 0.01412, -0.02691, -0.01402, 0.9999, 0.00364, 0.02695, -0.00326, 0.99963),
    Size = Vector3.new(1.02064, 1.13292, 0.87231),
    TextureID = "",
    Transparency = 0,
},
},
},
    Class = "Model",
    Id = 3,
    Name = "LightParts",
    Props = {},
},
    {
    Class = "RigidConstraint",
    Id = 14,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 15,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(255, 0, 0),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.41435, 4.1435, 1.02114),
    Transparency = 0,
},
},
    },
    ["TreeKnife2023Chroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    FX = true,
    Image = "rbxassetid://15694192241",
    ItemID = 15694110573,
    ItemName = "Evergreen",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2023",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://15408280573",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.0046, 0.0046, 0.0046),
    TextureId = "",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Id = 3,
    Name = "Decal",
    Props = {
    Color3 = Color3.fromRGB(255, 255, 255),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://15693337518",
    Transparency = 0.6,
    ZIndex = 1,
},
},
    {
    Class = "Decal",
    Id = 4,
    Name = "Decal",
    Props = {
    Color3 = Color3.fromRGB(255, 255, 255),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://15693352412",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Children = {
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 7,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 6,
    Name = "LightPart",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(255, 255, 255),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281396",
    Reflectance = 0,
    RelCF = CFrame.new(0.0249, 0.00073, -0.13696, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Size = Vector3.new(1.0546, 2.20523, 0.84565),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 9,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 8,
    Name = "LightPart",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(255, 255, 255),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281127",
    Reflectance = 0,
    RelCF = CFrame.new(0.07666, -0.19095, 0.12332, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Size = Vector3.new(1.00342, 2.14222, 1.0312),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 11,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 10,
    Name = "LightPart",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(255, 255, 255),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281298",
    Reflectance = 0,
    RelCF = CFrame.new(-0.0376, 1.17355, -0.03003, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Size = Vector3.new(0.11299, 0.13324, 0.06312),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 13,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 12,
    Name = "LightPart",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(255, 255, 255),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281195",
    Reflectance = 0,
    RelCF = CFrame.new(0.08155, -0.31226, 0.07007, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Size = Vector3.new(0.93531, 1.86433, 0.91616),
    TextureID = "",
    Transparency = 0,
},
},
    {
    Children = {
    {
    Class = "WeldConstraint",
    Id = 15,
    Name = "WeldConstraint",
    Props = {},
},
},
    Class = "MeshPart",
    Id = 14,
    Name = "LightPart",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(255, 255, 255),
    DoubleSided = false,
    Material = Enum.Material.Neon,
    MeshId = "rbxassetid://15408281466",
    Reflectance = 0,
    RelCF = CFrame.new(0.0415, -0.60669, 0.02859, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Size = Vector3.new(1.02064, 1.13292, 0.87231),
    TextureID = "",
    Transparency = 0,
},
},
},
    Class = "Model",
    Id = 5,
    Name = "LightParts",
    Props = {},
},
    {
    Class = "Script",
    Id = 16,
    Name = "ChromaScript",
    Props = {},
},
    {
    Class = "RigidConstraint",
    Id = 17,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 18,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(255, 9, 0),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.41435, 4.1435, 1.02114),
    Transparency = 0,
},
},
    },
    ["Fang"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 0,
    Y = 0,
    Z = 0.7854,
},
    Image = "rbxassetid://3187397768",
    ItemID = 198442811,
    ItemName = "Fang",
    ItemType = "Knife",
    RadioAngles = {
    X = -1.0472,
    Y = 1.5708,
    Z = 3.14159,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.2,
    Z = 0,
},
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=117500241",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.4, 0.4, 0.4),
    TextureId = "http://www.roblox.com/asset/?id=117500388",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, -0.03957, -0.0005, -0.99922, 0.01768, 0.99984, -0.0012, 0.99906, -0.01771, -0.03955),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.75, 3, 0.42),
    Transparency = 0,
},
},
    },
    ["FangChroma"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 0,
    Y = 0,
    Z = 0.7854,
},
    Chroma = true,
    Image = "rbxassetid://3187397850",
    ItemID = 3187392501,
    ItemName = "Fang",
    ItemType = "Knife",
    RadioAngles = {
    X = -1.0472,
    Y = 1.5708,
    Z = 3.14159,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.2,
    Z = 0,
},
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Children = {
    {
    Class = "Script",
    Id = 3,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 2,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 0, 0),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://3167057391",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "SpecialMesh",
    Id = 4,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://117500241",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.4, 0.37, 0.37),
    TextureId = "",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, -0.03957, -0.0005, -0.99922, 0.01768, 0.99984, -0.0012, 0.99906, -0.01771, -0.03955),
},
},
    {
    Class = "RigidConstraint",
    Id = 6,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(231, 231, 236),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.99, 3, 0.23),
    Transparency = 0,
},
},
    },
    ["Flames"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=585873746",
    ItemID = 585873746,
    ItemName = "Flames",
    ItemType = "Knife",
    RadioAngles = {
    X = 3.66519,
    Y = 0,
    Z = 3.14159,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.5,
    Z = 0.1,
},
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=238314098",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.6, 0.8, 0.73),
    TextureId = "http://www.roblox.com/asset/?id=238314124",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Class = "ManualWeld",
    Id = 4,
    Name = "ManualWeld",
    Props = {},
},
    {
    Class = "ManualWeld",
    Id = 5,
    Name = "ManualWeld",
    Props = {},
},
},
    Class = "Part",
    Id = 3,
    Name = "EffectCenter",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0.52496, 1, 0, -0, -0, 0, 1, -0, -1, -0),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 0.2, 0.2),
    Transparency = 1,
},
},
    {
    Class = "Attachment",
    Id = 6,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.00653, 0.08929, -0.12036, 1, 0.00227, -0.00214, 0.00189, 0.10443, 0.99453, 0.00248, -0.99453, 0.10442),
},
},
    {
    Class = "RigidConstraint",
    Id = 7,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 0.7, 2.85),
    Transparency = 0,
},
},
    },
    ["FlowerwoodKnife"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=16963860501",
    ItemID = 16963860501,
    ItemName = "Flowerwood",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(143, 34, 34),
    DoubleSided = true,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://16883629972",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Size = Vector3.new(0.44447, 3.95816, 1.07334),
    TextureID = "rbxassetid://16895441338",
    Transparency = 0,
},
},
    },
    ["Frostbite"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/asset/?id=4528373246",
    ItemID = 4528484880,
    ItemName = "Frostbite",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2019",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=4528435571",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(1.1, 1.1, 1.1),
    TextureId = "rbxassetid://5211130051",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 2.6, 0.7),
    Transparency = 0,
},
},
    },
    ["Frostsaber"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=1268934541",
    ItemID = 1269580035,
    ItemName = "Frostsaber",
    ItemType = "Knife",
    RadioAngles = {
    X = 3.49066,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1,
    Y = -1.4,
    Z = 0.1,
},
    Rarity = "Godly",
    Year = "2017",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://1192795322",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.55, 0.55, 0.6),
    TextureId = "rbxassetid://1192795941",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.00214, 0.01834, -0.04645, 1, -0, 0, 0, -0.15645, 0.98769, 0, -0.98769, -0.15645),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.3, 0.85, 3.05),
    Transparency = 0,
},
},
    },
    ["Gemstone"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://3183657748",
    ItemID = 3183598040,
    ItemName = "Gemstone",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://1626714161",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(25, 25, 25),
    TextureId = "rbxassetid://3183579677",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3.15, 0.8),
    Transparency = 0,
},
},
    },
    ["GemstoneChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Image = "rbxassetid://3183657875",
    ItemID = 3183597816,
    ItemName = "Gemstone",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://1626714161",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(25, 25, 25),
    TextureId = "rbxassetid://3183577898",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 4,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://3183578044",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 6,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(159, 243, 233),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    },
    ["Ghostblade"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=4217586790",
    ItemID = 4221789003,
    ItemName = "Ghostblade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2019",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://4217554208",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.05, 0.05, 0.05),
    TextureId = "rbxassetid://5007736173",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.605, 1.65, 1.01),
    Transparency = 0,
},
},
    },
    ["GingerbladeChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2672351679",
    ItemID = 2672349340,
    ItemName = "Gingerblade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2018",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://2682453204",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.61, 0.61, 0.61),
    TextureId = "rbxassetid://2672327402",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Weld",
    Id = 3,
    Name = "Weld",
    Props = {},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 5,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 4,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 9, 0),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://2672332704",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 7,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 6,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 9, 0),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://2672332700",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "RigidConstraint",
    Id = 8,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 9,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(248, 248, 248),
    Material = Enum.Material.Fabric,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 3, 0.5),
    Transparency = 0,
},
},
    },
    ["Gingerblade"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=2669336659",
    ItemID = 2669336659,
    ItemName = "Gingerblade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2018",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://2682453204",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.61, 0.61, 0.61),
    TextureId = "rbxassetid://2682446647",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Weld",
    Id = 3,
    Name = "Weld",
    Props = {},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(248, 248, 248),
    Material = Enum.Material.Fabric,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 3, 0.5),
    Transparency = 0,
},
},
    },
    ["HallowsBlade"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=1132775323",
    ItemID = 1132775323,
    ItemName = "Hallow's Blade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2017",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=179155055",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.55, 0.55, 0.555),
    TextureId = "rbxassetid://1132750758",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    },
    ["Hallow"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=531878205",
    ItemID = 531878205,
    ItemName = "Hallow's Edge",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2016",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=179155055",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.57, 0.57, 0.57),
    TextureId = "http://www.roblox.com/asset?id=179155105",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    },
    ["Handsaw"] = {
        Complete = false,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=332042435",
    ItemID = 473572138,
    ItemName = "Handsaw",
    ItemType = "Knife",
    RadioAngles = {
    X = 0.34907,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.4,
    Z = 0,
},
    Rarity = "Godly",
    Year = "2015",
},
        Model = {
    Children = {
    {
    Class = "FileMesh",
    Id = 2,
    Name = "Mesh",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.00497, 0.07639, 0.12897, -0.99699, 0.07369, 0.02425, 0.02431, -0.00008, 0.9997, 0.07367, 0.99728, -0.00171),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    },
    ["HeartWandChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Valentines",
    Image = "rbxassetid://83357695007777",
    ItemID = 78479059410850,
    ItemName = "Heart Wand",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
    Year = "2026",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://77738838473091",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.07821, 0.07821, 0.07821),
    TextureId = "rbxassetid://78842905206144",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 9, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://106915560132163",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.80402, 2.28355, 3.46268),
    Transparency = 0,
},
},
    },
    ["HeartWand"] = {
        Complete = true,
        Meta = {
    Event = "Valentines",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=118334707962654",
    ItemID = 118334707962654,
    ItemName = "Heart Wand",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
    Year = "2026",
},
        Model = {
    Children = {
    {
    Class = "SurfaceAppearance",
    Id = 2,
    Name = "SurfaceAppearance",
    Props = {},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(143, 34, 34),
    DoubleSided = true,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://77738838473091",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Size = Vector3.new(0.43272, 3.35869, 1.91866),
    TextureID = "rbxassetid://76246633927299",
    Transparency = 0,
},
},
    },
    ["Heartblade"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/asset/?id=6413214382",
    ItemID = 6413145922,
    ItemName = "Heartblade",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://6404140078",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Size = Vector3.new(0.27948, 3.29, 1.14654),
    TextureID = "http://www.roblox.com/asset/?id=6413074818",
    Transparency = 0,
},
},
    },
    ["HeatChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Image = "rbxassetid://3187444849",
    ItemID = 3187395238,
    ItemName = "Heat",
    ItemType = "Knife",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=105333894",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.33, 0.33, 0.33),
    TextureId = "http://www.roblox.com/asset/?id=105334003",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 4,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://3171194830",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 6,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(16, 42, 220),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    },
    ["Heat"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://3187444758",
    ItemID = 201238541,
    ItemName = "Heat",
    ItemType = "Knife",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=105333894",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.3, 0.3, 0.3),
    TextureId = "http://www.roblox.com/asset/?id=105334003",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(196, 40, 28),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 2.9, 0.8),
    Transparency = 0,
},
},
    },
    ["IceDragon"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=585846454",
    ItemID = 585872642,
    ItemName = "Ice Dragon",
    ItemType = "Knife",
    Offset = {
    X = 0,
    Y = 0,
    Z = 0.55,
},
    RadioAngles = {
    X = 3.66519,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.5,
    Z = -0.05,
},
    Rarity = "Godly",
    Year = "2016",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=165708869 ",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.5, 0.5, 0.5),
    TextureId = "http://www.roblox.com/asset/?id=165708903 ",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0.00896, -0.12686, -0.15436, -0.99993, -0.00781, 0.00911, -0.00781, -0.15308, -0.98818, 0.00911, -0.98818, 0.15301),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(99, 95, 98),
    Material = Enum.Material.Plastic,
    Reflectance = 0.4,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.35, 0.72, 2.98),
    Transparency = 0,
},
},
    },
    ["IceShard"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=1268710824",
    ItemID = 1268710824,
    ItemName = "Ice Shard",
    ItemType = "Knife",
    RadioAngles = {
    X = 3.66519,
    Y = 0,
    Z = 3.14159,
},
    RadioOffset = {
    X = -1,
    Y = -1.3,
    Z = 0.1,
},
    Rarity = "Godly",
    Year = "2017",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=188539751",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.85, 0.85, 0.85),
    TextureId = "http://www.roblox.com/asset/?id=188539820",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0.01, -0.13699, -0.17639, 0.99782, -0.06573, -0.00656, 0.00088, -0.08616, 0.99628, -0.06605, -0.99411, -0.08592),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    },
    ["Iceflake"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=8304818186",
    ItemID = 8304818186,
    ItemName = "Iceflake",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2021",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://8231045240",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Size = Vector3.new(0.18449, 3.37688, 0.82576),
    TextureID = "rbxassetid://8231046270",
    Transparency = 0,
},
},
    },
    ["Nebula"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=6598123521",
    ItemID = 6598123521,
    ItemName = "Nebula",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://6596839942",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Size = Vector3.new(0.31685, 3.4062, 1.15913),
    TextureID = "http://www.roblox.com/asset/?id=6256756879",
    Transparency = 0,
},
},
    },
    ["Nightblade"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=475478854",
    ItemID = 475478854,
    ItemName = "Nightblade",
    ItemType = "Knife",
    RadioAngles = {
    X = 2.0944,
    Y = 3.14159,
    Z = 0,
},
    RadioOffset = {
    X = -1.1,
    Y = -1.3,
    Z = 0.1,
},
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=103838505",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.45, 0.5),
    TextureId = "http://www.roblox.com/asset/?id=103838996",
    VertexColor = Vector3.new(0.4, 0.4, 0.4),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.00607, 0.15098, 0.04654, 0.99999, 0.00282, -0.00272, -0.00304, 0.9962, -0.0871, 0.00246, 0.08711, 0.9962),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(99, 95, 98),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.2, 3.1, 0.6),
    Transparency = 0,
},
},
    },
    ["AmericaSword"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = -1.5708,
    Y = 2.26893,
    Z = 1.5708,
},
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=446047742",
    ItemID = 473570051,
    ItemName = "Old Glory",
    ItemType = "Knife",
    Offset = {
    X = -0.1,
    Y = 0,
    Z = 0.55,
},
    RadioAngles = {
    X = 3.66519,
    Y = 0,
    Z = 3.14159,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.5,
    Z = 0.1,
},
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=262027449",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.6, 0.6, 0.6),
    TextureId = "https://www.roblox.com/asset/?id=445805934",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Class = "ManualWeld",
    Id = 4,
    Name = "ManualWeld",
    Props = {},
},
    {
    Class = "ManualWeld",
    Id = 5,
    Name = "ManualWeld",
    Props = {},
},
},
    Class = "Part",
    Id = 3,
    Name = "EffectFull",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, -0, 1, -0, -1, -0),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 3, 0.65),
    Transparency = 1,
},
},
    {
    Children = {
    {
    Class = "ManualWeld",
    Id = 7,
    Name = "ManualWeld",
    Props = {},
},
    {
    Class = "ManualWeld",
    Id = 8,
    Name = "ManualWeld",
    Props = {},
},
},
    Class = "Part",
    Id = 6,
    Name = "EffectHalf",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0.60001, 1, 0, 0, 0, -0, 1, -0, -1, -0),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 1.8, 0.65),
    Transparency = 1,
},
},
    {
    Children = {
    {
    Class = "ManualWeld",
    Id = 10,
    Name = "ManualWeld",
    Props = {},
},
    {
    Class = "ManualWeld",
    Id = 11,
    Name = "ManualWeld",
    Props = {},
},
},
    Class = "Part",
    Id = 9,
    Name = "EffectCenter",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0.07498, 0.39996, 1, 0, 0, 0, -0, 1, -0, -1, -0),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 0.2, 0.4),
    Transparency = 1,
},
},
    {
    Class = "Attachment",
    Id = 12,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0.01773, 0.08072, -0.12479, 0.99918, 0.00772, 0.03986, -0.04038, 0.08672, 0.99542, 0.00423, -0.9962, 0.08696),
},
},
    {
    Class = "RigidConstraint",
    Id = 13,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 0.6, 3.05),
    Transparency = 0,
},
},
    },
    ["OrangeSeer"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://3184139504",
    ItemID = 3184124504,
    ItemName = "Orange Seer",
    ItemType = "Knife",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=156092238",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.91, 1),
    TextureId = "rbxassetid://3184063179",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.5, 3.1, 1),
    Transparency = 0,
},
},
    },
    ["BaubleKnife"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=111092946728824",
    ItemID = 111092946728824,
    ItemName = "Ornament",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://116508096109443",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Size = Vector3.new(0.49288, 3.65592, 0.83005),
    TextureID = "rbxassetid://135843404105980",
    Transparency = 0,
},
},
    },
    ["BaubleKnifeChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "rbxassetid://74528014775455",
    ItemID = 111092946728824,
    ItemName = "Ornament",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Class = "Decal",
    Id = 2,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://101916509598198",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "SpecialMesh",
    Id = 3,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://116508096109443",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.07326, 0.07326, 0.07326),
    TextureId = "rbxassetid://135843404105980",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.46874, 3.47609, 0.78916),
    Transparency = 0,
},
},
    },
    ["Pearl_K"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=18322621319",
    ItemID = 18322621319,
    ItemName = "Pearl",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://18276861801",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Size = Vector3.new(0.22011, 3.48599, 0.80767),
    TextureID = "rbxassetid://18276866373",
    Transparency = 0,
},
},
    },
    ["Peppermint"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=6076067750",
    ItemID = 6085035357,
    ItemName = "Peppermint",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2020",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://6085025295",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0.3, -0.1),
    Scale = Vector3.new(0.07, 0.07, 0.07),
    TextureId = "rbxassetid://6074789360",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    },
    ["Phantom2022"] = {
        Complete = false,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=11229732037",
    ItemID = 11229732037,
    ItemName = "Phantom",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2022",
},
        Model = {
    Children = {
    {
    Class = "FileMesh",
    Id = 2,
    Name = "Mesh",
    Props = {},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.37, 3, 0.8),
    Transparency = 0,
},
},
    },
    ["Pixel"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=365347166",
    ItemID = 473573054,
    ItemName = "Pixel",
    ItemType = "Knife",
    Offset = {
    X = 0,
    Y = 0.2,
    Z = 0.5,
},
    RadioAngles = {
    X = 3.66519,
    Y = 0,
    Z = 0,
},
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=361629844",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(3, 3, 3),
    TextureId = "http://www.roblox.com/asset/?id=361630114",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0.00634, 0.03519, -0.22073, 0.99817, -0.06049, -0.00075, 0.00608, 0.08798, 0.9961, -0.06019, -0.99428, 0.08818),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    },
    ["Plasmablade"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=10014680882",
    ItemID = 10014680882,
    ItemName = "Plasmablade",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = false,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://9702732853",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
    Size = Vector3.new(0.33805, 3.62275, 0.84841),
    TextureID = "rbxassetid://10015130416",
    Transparency = 0,
},
},
    },
    ["Prismatic"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=5360359935",
    ItemID = 5360359935,
    ItemName = "Prismatic",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://5355753728",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.06, 0.06917, 0.06),
    TextureId = "rbxassetid://5355747943",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.425, 1.90227, 1.21),
    Transparency = 0,
},
},
    },
    ["Pumpking"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=1133082421",
    ItemID = 1138143590,
    ItemName = "Pumpking",
    ItemType = "Knife",
    RadioAngles = {
    X = 2.0944,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1.1,
    Y = -1.4,
    Z = 0,
},
    Rarity = "Godly",
    Year = "2017",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=94840342",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.4, 0.4, 0.4),
    TextureId = "rbxassetid://1164426571",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 4.5, 0.7),
    Transparency = 0,
},
},
    },
    ["PurpleSeer"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://3184140119",
    ItemID = 3184125244,
    ItemName = "Purple Seer",
    ItemType = "Knife",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=156092238",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.91, 1),
    TextureId = "rbxassetid://3184063317",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.5, 3.1, 1),
    Transparency = 0,
},
},
    },
    ["Rainbow_K"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=12966184630",
    ItemID = 12966184630,
    ItemName = "Rainbow",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://12921240966",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
    Size = Vector3.new(0.26142, 3.2611, 1.00893),
    TextureID = "rbxassetid://12921241867",
    Transparency = 0,
},
},
    },
    ["RedSeer"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://3184139367",
    ItemID = 3184122829,
    ItemName = "Red Seer",
    ItemType = "Knife",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=156092238",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.91, 1),
    TextureId = "rbxassetid://3184063443",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.5, 3.1, 1),
    Transparency = 0,
},
},
    },
    ["Sakura_K"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=12339366064",
    ItemID = 12339366064,
    ItemName = "Sakura",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://12307707430",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Size = Vector3.new(0.52985, 3.70591, 0.52184),
    TextureID = "rbxassetid://12307707797",
    Transparency = 0,
},
},
    },
    ["Saw"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://3187397991",
    ItemID = 235381341,
    ItemName = "Saw",
    ItemType = "Knife",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=168119698",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.5, 0.5, 0.5),
    TextureId = "http://www.roblox.com/asset?id=168119736",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    },
    ["SawChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Image = "rbxassetid://3187398132",
    ItemID = 3187392992,
    ItemName = "Saw",
    ItemType = "Knife",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://168119698",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.5, 0.5, 0.55),
    TextureId = "rbxassetid://3171086347",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 4,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 9, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://3171091036",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 6,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.25, 3.08, 1),
    Transparency = 0,
},
},
    },
    ["TheSeer"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://3184139765",
    ItemID = 198441783,
    ItemName = "Seer",
    ItemType = "Knife",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=156092238",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.91, 1),
    TextureId = "http://www.roblox.com/asset?id=156092253 ",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.5, 3.1, 1),
    Transparency = 0,
},
},
    },
    ["SeerChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Image = "rbxassetid://3184140321",
    ItemID = 3184125538,
    ItemName = "Seer",
    ItemType = "Knife",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://156092238",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.91, 1),
    TextureId = "rbxassetid://3184059718",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 4,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Front,
    Texture = "rbxassetid://3184061374",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 6,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.7),
    Transparency = 0,
},
},
    },
    ["SlasherChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Image = "rbxassetid://3187398385",
    ItemID = 3187393285,
    ItemName = "Slasher",
    ItemType = "Knife",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://283709822",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.45, 0.45, 0.45),
    TextureId = "rbxassetid://3171107559",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 4,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 9, 0),
    Face = Enum.NormalId.Back,
    Texture = "rbxassetid://3171107715",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 6,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3.17, 0.7),
    Transparency = 0,
},
},
    },
    ["Slasher"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://3187398274",
    ItemID = 315506122,
    ItemName = "Slasher",
    ItemType = "Knife",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=283709822",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.45, 0.45, 0.45),
    TextureId = "http://www.roblox.com/asset/?id=313894904",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3.17, 0.7),
    Transparency = 0,
},
},
    },
    ["SnowDaggerChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "rbxassetid://102260232089801",
    ItemID = 95328449981238,
    ItemName = "Snow Dagger",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Class = "Decal",
    Id = 2,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 9, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://109403096491788",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "SpecialMesh",
    Id = 3,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://140633396635861",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.05978, 0.05978, 0.05978),
    TextureId = "rbxassetid://77812964601215",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, -0, -0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.33126, 2.75126, 0.65699),
    Transparency = 0,
},
},
    },
    ["SnowDagger"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=95328449981238",
    ItemID = 95328449981238,
    ItemName = "Snow Dagger",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://140633396635861",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Size = Vector3.new(0.36039, 2.99009, 0.71375),
    TextureID = "rbxassetid://77812964601215",
    Transparency = 0,
},
},
    },
    ["Snowflake"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=1268932977",
    ItemID = 1268932977,
    ItemName = "Snowflake",
    ItemType = "Knife",
    RadioAngles = {
    X = -4.36332,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1,
    Y = -1.4,
    Z = 0.1,
},
    Rarity = "Godly",
    Year = "2017",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://582120569",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.6, 0.6, 0.6),
    TextureId = "rbxassetid://582120836",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(16, 42, 220),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3.79, 0.86),
    Transparency = 0,
},
},
    },
    ["SnowstormChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Christmas",
    Image = "rbxassetid://74943438536351",
    ItemID = 70973050894155,
    ItemName = "Snowstorm",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://86944837615327",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.07705, 0.07705, 0.07705),
    TextureId = "rbxassetid://86253759560362",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 0, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://118939212650553",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.26, 3.852, 0.958),
    Transparency = 0,
},
},
    },
    ["Spider"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=315120760",
    ItemID = 473571549,
    ItemName = "Spider",
    ItemType = "Knife",
    Offset = {
    X = 0,
    Y = 0,
    Z = 0.55,
},
    RadioAngles = {
    X = 3.66519,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.3,
    Z = 0,
},
    Rarity = "Godly",
    Year = "2015",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=302165984",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.6, 0.6, 0.6),
    TextureId = "rbxassetid://7596177341",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0.00147, 0.08734, -0.12192, 0.99817, -0.06049, -0.00075, 0.00608, 0.08798, 0.9961, -0.06019, -0.99428, 0.08818),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    },
    ["WraithKnife"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=107190526940939",
    ItemID = 107190526940939,
    ItemName = "Spirit",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2024",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Slate,
    MeshId = "rbxassetid://112444333460928",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Size = Vector3.new(0.22556, 3.56844, 0.95248),
    TextureID = "rbxassetid://131787177447081",
    Transparency = 0,
},
},
    },
    ["SunsetKnifeChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Summer",
    FX = true,
    Image = "rbxassetid://118232478609755",
    ItemID = 103526268515240,
    ItemName = "Sunset",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://137082284051764",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.07, 0.07, 0.07),
    TextureId = "rbxassetid://93782017269677",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 0, 0),
    Face = Enum.NormalId.Right,
    Texture = "rbxassetid://70538223885127",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "Decal",
    Id = 4,
    Name = "Glow",
    Props = {
    Color3 = Color3.fromRGB(2555, 2322, 200),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://95001575076131",
    Transparency = 1,
    ZIndex = 2,
},
},
    {
    Class = "RigidConstraint",
    Id = 5,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 6,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.276, 3.531, 1.041),
    Transparency = 0,
},
},
    },
    ["SunsetKnife"] = {
        Complete = true,
        Meta = {
    Event = "Summer",
    FX = true,
    Image = "rbxthumb://type=Asset&w=150&h=150&id=103526268515240",
    ItemID = 103526268515240,
    ItemName = "Sunset",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Class = "Decal",
    Id = 2,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(2555, 2322, 200),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://95001575076131",
    Transparency = 1,
    ZIndex = 1,
},
},
    {
    Class = "SpecialMesh",
    Id = 3,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://137082284051764",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.07391, 0.07391, 0.07391),
    TextureId = "rbxassetid://93782017269677",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, -0, -0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.23611, 3.866, 1.18362),
    Transparency = 0,
},
},
    },
    ["SweetChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Event = "Valentines",
    Image = "rbxassetid://107087165596219",
    ItemID = 126937716954396,
    ItemName = "Sweet",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
    Year = "2026",
},
        Model = {
    Children = {
    {
    Class = "Decal",
    Id = 2,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 10, 0),
    Face = Enum.NormalId.Left,
    Texture = "rbxassetid://87741741305052",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "SpecialMesh",
    Id = 3,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://88250692342609",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.06913, 0.06913, 0.06913),
    TextureId = "rbxassetid://120707737118924",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.71067, 2.0184, 3.06062),
    Transparency = 0,
},
},
    },
    ["SwirlyBlade"] = {
        Complete = true,
        Meta = {
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=8304805693",
    ItemID = 8304805693,
    ItemName = "Swirly Blade",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2021",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://8302964090",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Size = Vector3.new(0.46908, 3.34704, 0.85579),
    TextureID = "rbxassetid://8302965681",
    Transparency = 0,
},
},
    },
    ["Tides"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://3187398809",
    ItemID = 473569625,
    ItemName = "Tides",
    ItemType = "Knife",
    RadioAngles = {
    X = 3.66519,
    Y = 0,
    Z = 3.14159,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.5,
    Z = 0.1,
},
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=238314382",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.9, 0.7),
    TextureId = "http://www.roblox.com/asset/?id=238314431",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0.0034, 0.12729, -0.21518, 0.99799, -0.06327, -0.00357, 0.00363, 0.00083, 0.99999, -0.06326, -0.998, 0.00106),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    },
    ["TidesChroma"] = {
        Complete = true,
        Meta = {
    Chroma = true,
    Image = "rbxassetid://3187398906",
    ItemID = 3187394934,
    ItemName = "Tides",
    ItemType = "Knife",
    RadioAngles = {
    X = 3.66519,
    Y = 0,
    Z = 3.14159,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.5,
    Z = 0.1,
},
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://238314382",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.9, 0.7),
    TextureId = "rbxassetid://3171168641",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Children = {
    {
    Class = "Script",
    Id = 4,
    Name = "ChromaScript",
    Props = {},
},
},
    Class = "Decal",
    Id = 3,
    Name = "Chroma",
    Props = {
    Color3 = Color3.fromRGB(255, 18, 0),
    Face = Enum.NormalId.Back,
    Texture = "rbxassetid://3171161741",
    Transparency = 0,
    ZIndex = 1,
},
},
    {
    Class = "Attachment",
    Id = 5,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0.0034, 0.12729, -0.21515, 0.99799, -0.06327, -0.00357, 0.00363, 0.00083, 0.99999, -0.06326, -0.998, 0.00106),
},
},
    {
    Class = "RigidConstraint",
    Id = 6,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.45, 0.7, 3.05),
    Transparency = 0,
},
},
    },
    ["Turkey2023"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://15413162319",
    ItemID = 15413149176,
    ItemName = "Turkey",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://15320557481",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.056, 0.056, 0.056),
    TextureId = "rbxassetid://15320558272",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Sound",
    Id = 3,
    Name = "Bite",
    Props = {},
},
    {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 5,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://15414904040",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.056, 0.056, 0.056),
    TextureId = "rbxassetid://15414905407",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Sound",
    Id = 6,
    Name = "Bite",
    Props = {},
},
    {
    Class = "WeldConstraint",
    Id = 7,
    Name = "WeldConstraint",
    Props = {},
},
    {
    Class = "ManualWeld",
    Id = 8,
    Name = "ManualWeld",
    Props = {},
},
},
    Class = "Part",
    Id = 4,
    Name = "BiteLoad",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(1.099, 2.812, 1.072),
    Transparency = 0.999,
},
},
    {
    Class = "RigidConstraint",
    Id = 9,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 10,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(1.099, 2.812, 1.072),
    Transparency = 0,
},
},
    },
    ["VampiresEdge"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=5873256998",
    ItemID = 5873256998,
    ItemName = "Vampire's Edge",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2020",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://5841895234",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Size = Vector3.new(0.39547, 3.35145, 1.01441),
    TextureID = "http://www.roblox.com/asset/?id=5842343736",
    Transparency = 0,
},
},
    },
    ["Virtual"] = {
        Complete = true,
        Meta = {
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=386276987",
    ItemID = 386276987,
    ItemName = "Virtual",
    ItemType = "Knife",
    RadioOffset = {
    X = -1.05,
    Y = -1.3,
    Z = 0,
},
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=130101214",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.6, 0.6, 0.7),
    TextureId = "https://www.roblox.com/asset/?id=386250868",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    },
    ["Waves_K"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://13933066522",
    ItemID = 13945892398,
    ItemName = "Waves",
    ItemType = "Knife",
    Rarity = "Godly",
    Season = 1,
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    DoubleSided = false,
    Material = Enum.Material.Brick,
    MeshId = "rbxassetid://13916938702",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Size = Vector3.new(0.30452, 3.96204, 1.26561),
    TextureID = "rbxassetid://13916939964",
    Transparency = 0,
},
},
    },
    ["WintersEdge"] = {
        Complete = true,
        Meta = {
    Angles = {
    X = 0,
    Y = 0,
    Z = 0.7854,
},
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=1268708987",
    ItemID = 1268708987,
    ItemName = "Winter's Edge",
    ItemType = "Knife",
    RadioAngles = {
    X = 2.18166,
    Y = 1.5708,
    Z = 0,
},
    RadioOffset = {
    X = -1,
    Y = -1.35,
    Z = 0.1,
},
    Rarity = "Godly",
    Year = "2017",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset/?id=93108071",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.45, 0.45, 0.45),
    TextureId = "http://www.roblox.com/asset/?id=93112631",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(-0.05109, 0.08594, -0.00051, -0.03483, -0.00184, -0.99939, 0.03474, 0.99939, -0.00305, 0.99879, -0.03482, -0.03474),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(4, 175, 236),
    Material = Enum.Material.Plastic,
    Reflectance = 0.4,
    RelCF = CFrame.new(0, 0, 0, 1, 0, -0, 0, 1, 0, -0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.66, 3, 0.38),
    Transparency = 0,
},
},
    },
    ["XenoKnife"] = {
        Complete = true,
        Meta = {
    Event = "Halloween",
    Image = "rbxthumb://type=Asset&w=150&h=150&id=115021756767182",
    ItemID = 100576599313371,
    ItemName = "Xenoknife",
    ItemType = "Knife",
    Rarity = "Godly",
    Year = "2025",
},
        Model = {
    Children = {
    {
    Class = "RigidConstraint",
    Id = 2,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
},
},
},
    Class = "MeshPart",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    DoubleSided = false,
    Material = Enum.Material.Plastic,
    MeshId = "rbxassetid://136619680236977",
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, -0, 0, -0, 1),
    Size = Vector3.new(0.20411, 3.91908, 0.74307),
    TextureID = "rbxassetid://113651973865393",
    Transparency = 0,
},
},
    },
    ["Xmas"] = {
        Complete = true,
        Meta = {
    ChristmasPrice = 75,
    Event = "Christmas",
    Image = "http://www.roblox.com/Thumbs/Asset.ashx?format=png&width=250&height=250&assetId=332077449",
    ItemID = 473572568,
    ItemName = "Xmas",
    ItemType = "Knife",
    RadioAngles = {
    X = 3.66519,
    Y = 0,
    Z = 0,
},
    RadioOffset = {
    X = -1.05,
    Y = -1.3,
    Z = 0,
},
    Rarity = "Godly",
    Year = "2015",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "rbxassetid://187852667",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.6, 0.6, 0.6),
    TextureId = "rbxassetid://187852629",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "Attachment",
    Id = 3,
    Name = "CustomAttachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 0.99799, -0.06327, -0.00357, 0.00363, 0.00083, 0.99999, -0.06326, -0.998, 0.00106),
},
},
    {
    Class = "RigidConstraint",
    Id = 4,
    Name = "RigidConstraint",
    Props = {},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(17, 17, 17),
    Material = Enum.Material.DiamondPlate,
    Reflectance = 0.01,
    RelCF = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.4, 3, 0.8),
    Transparency = 0,
},
},
    },
    ["YellowSeer"] = {
        Complete = true,
        Meta = {
    Image = "rbxassetid://3184139648",
    ItemID = 3184124768,
    ItemName = "Yellow Seer",
    ItemType = "Knife",
    Rarity = "Godly",
},
        Model = {
    Children = {
    {
    Class = "SpecialMesh",
    Id = 2,
    Name = "Mesh",
    Props = {
    MeshId = "http://www.roblox.com/asset?id=156092238",
    MeshType = Enum.MeshType.FileMesh,
    Offset = Vector3.new(0, 0, 0),
    Scale = Vector3.new(0.7, 0.91, 1),
    TextureId = "rbxassetid://3184063623",
    VertexColor = Vector3.new(1, 1, 1),
},
},
    {
    Class = "RigidConstraint",
    Id = 3,
    Name = "RigidConstraint",
    Props = {},
},
    {
    Class = "Attachment",
    Id = 4,
    Name = "Attachment",
    Props = {
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
},
},
},
    Class = "Part",
    Id = 1,
    Name = "KnifeDisplay",
    Props = {
    CanCollide = false,
    CastShadow = true,
    Color = Color3.fromRGB(163, 162, 165),
    Material = Enum.Material.Plastic,
    Reflectance = 0,
    RelCF = CFrame.new(0, 0, 0, 1, -0, 0, -0, 1, -0, 0, -0, 1),
    Shape = Enum.PartType.Block,
    Size = Vector3.new(0.5, 3.1, 1),
    Transparency = 0,
},
},
    },
}

-- merge: FULL data (Godly/Ancient, has .Model tree) overrides the old flat data
local MESHES = {}
for k, v in pairs(MESHES_OLD) do MESHES[k] = v end
for k, v in pairs(MESHES_FULL) do MESHES[k] = v end
MESHES_OLD, MESHES_FULL = nil, nil

local count, fullCount = 0, 0
for _, v in pairs(MESHES) do count += 1; if v.Model then fullCount += 1 end end
-- _G.UZQ(("[MM2Viz] %d weapons (%d full-tree)."):format(count, fullCount))

local RunService        = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

-------------------------------------------------------------------------------
-- Helpers
-------------------------------------------------------------------------------
local function trimAsset(v)
    if type(v) == "string" then return (v:gsub("^%s+", ""):gsub("%s+$", "")) end
    return v
end

local function applyProps(inst, props, skip)
    for k, v in pairs(props) do
        if not (skip and skip[k]) then
            if k == "MeshId" or k == "TextureId" or k == "TextureID" or k == "Texture" then v = trimAsset(v) end
            pcall(function() inst[k] = v end)
        end
    end
end

-- MeshPart via CreateMeshPartAsync (STRING signature works on Potassium), rescaled
local function createMeshPart(props)
    local meshId = trimAsset(props.MeshId or "")
    local size = props.Size or Vector3.new(1, 1, 1)
    local part
    pcall(function()
        part = game:GetService("InsertService"):CreateMeshPartAsync(meshId, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
    end)
    if part then pcall(function() part.Size = size end); return part end
    local p = Instance.new("Part"); p.Size = size
    local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.FileMesh
    pcall(function() sm.MeshId = meshId end); pcall(function() sm.TextureId = trimAsset(props.TextureID or "") end)
    sm.Parent = p
    return p
end

-------------------------------------------------------------------------------
-- Chroma (rainbow-cycle the "Chroma" decal / part)
-------------------------------------------------------------------------------
local CHROMA = {
    Color3.fromRGB(255,0,0), Color3.fromRGB(255,255,0), Color3.fromRGB(0,255,0),
    Color3.fromRGB(0,255,255), Color3.fromRGB(0,0,255), Color3.fromRGB(255,0,255),
}
local function chromaColor(t)
    local n = #CHROMA; local phase = t % n; local i = math.floor(phase)
    return CHROMA[i + 1]:Lerp(CHROMA[((i + 1) % n) + 1], phase - i)
end
local function isChroma(name, data)
    if data.Meta and data.Meta.Chroma == true then return true end
    return name:sub(-6) == "Chroma"
end
local CHROMA_FLASH_RATE = 1.8              -- bulb colour snaps per second
local CHROMA_LAYER = "rbxassetid://18363392181" -- MM2's neutral chroma texture
local function startChroma(overlay)
    -- bulbs (ChromaPart) FLASH; the garland/strip (ChromaDecal) smoothly RGBs.
    -- Prefer exact roles from scraped chroma tags (attribute "MM2Chroma"); if the
    -- data has no tags, fall back to a SAFE heuristic that never touches the green
    -- tree decal (only Neon parts flash; only "chroma"-named decals cycle).
    local flashParts, smoothDecals, smoothOther = {}, {}, {}
    local tagged = false
    for _, d in ipairs(overlay:GetDescendants()) do
        local role = d:GetAttribute("MM2Chroma")
        if role then
            tagged = true
            if role == "part" then flashParts[#flashParts + 1] = d
            elseif role == "decal" and d:IsA("Decal") then
                pcall(function() d.Texture = CHROMA_LAYER end) -- neutral -> clean RGB, no muddy tint
                smoothDecals[#smoothDecals + 1] = d
            elseif role == "fire" then smoothOther[#smoothOther + 1] = d end
        end
    end
    if not tagged then
        for _, d in ipairs(overlay:GetDescendants()) do
            if d:IsA("BasePart") and (d.Material == Enum.Material.Neon or d.Name:lower():find("light")) then
                flashParts[#flashParts + 1] = d
            elseif d:IsA("Decal") and d.Name:lower():find("chroma") then
                smoothDecals[#smoothDecals + 1] = d
            elseif d:IsA("Fire") then
                smoothOther[#smoothOther + 1] = d
            end
        end
        -- No dedicated chroma decal? Then the chroma element is the ROOT part's
        -- COLOUR — e.g. the red Christmas strip showing through the transparent
        -- parts of the (opaque) green tree decal, or a whole-mesh chroma. The green
        -- tree decal is opaque so it stays green; only the strip area cycles.
        if #smoothDecals == 0 then
            smoothOther[#smoothOther + 1] = overlay
        end
    end
    if #flashParts == 0 and #smoothDecals == 0 and #smoothOther == 0 then return nil end

    return RunService.Heartbeat:Connect(function()
        local now = os.clock()
        local col = chromaColor(now)
        for _, s in ipairs(smoothDecals) do s.Color3 = col end
        for _, s in ipairs(smoothOther) do
            if s:IsA("Fire") then s.Color = col elseif s:IsA("BasePart") then s.Color = col end
        end
        local step = math.floor(now * CHROMA_FLASH_RATE)
        for i, b in ipairs(flashParts) do
            b.Color = CHROMA[((step + i - 1) % #CHROMA) + 1]
        end
    end)
end

-------------------------------------------------------------------------------
-- Overlay builders
-------------------------------------------------------------------------------
local STRUCTURAL = { WeldConstraint=true, Weld=true, Motor6D=true, RigidConstraint=true, Bone=true, Snap=true, ManualWeld=true, Rotate=true, RotateP=true, RotateV=true }

-- carry over MM2 chroma tags (ChromaPart/ChromaDecal/ChromaFire) as an attribute
local function chromaTag(inst, node)
    if not (inst and node.Tags) then return end
    for _, t in ipairs(node.Tags) do
        local r = (t == "ChromaPart" and "part") or (t == "ChromaDecal" and "decal") or (t == "ChromaFire" and "fire") or nil
        if r then pcall(function() inst:SetAttribute("MM2Chroma", r) end) end
    end
end

local function instantiateNode(node)
    local cls = node.Class
    if STRUCTURAL[cls] then return nil end
    local inst
    if cls == "MeshPart" then
        inst = createMeshPart(node.Props)
        applyProps(inst, node.Props, { MeshId = true, Size = true, RelCF = true, CanCollide = true })
    else
        local ok, res = pcall(Instance.new, cls)
        if not ok or not res then return nil end
        inst = res
        applyProps(inst, node.Props, { RelCF = true })
    end
    chromaTag(inst, node)
    return inst
end

-- PHASE 1: create the whole tree (may YIELD on MeshParts). Collect BaseParts +
-- their RelCF. No positioning/welding yet — that happens in finalizeOverlay,
-- after a FRESH CFrame read, so async delays can't strand parts at a stale spot.
local function rebuildTree(node, parentInst, root, idToInst, parts, deferred)
    for _, child in ipairs(node.Children or {}) do
        local inst = instantiateNode(child)
        if inst then
            idToInst[child.Id] = inst
            if inst:IsA("BasePart") then
                inst.Anchored, inst.CanCollide, inst.CanQuery, inst.CanTouch, inst.Massless = false, false, false, false, true
                parts[#parts + 1] = { inst = inst, relcf = child.Props.RelCF }
                inst.Parent = root
                rebuildTree(child, inst, root, idToInst, parts, deferred)
            elseif inst:IsA("Attachment") then
                if child.Props.RelCF then pcall(function() inst.CFrame = child.Props.RelCF end) end
                inst.Parent = root
                rebuildTree(child, inst, root, idToInst, parts, deferred)
            elseif inst:IsA("Beam") or inst:IsA("Trail") then
                inst.Parent = parentInst
                deferred[#deferred + 1] = { inst = inst, a0 = child.Att0, a1 = child.Att1 }
                rebuildTree(child, inst, root, idToInst, parts, deferred)
            else
                inst.Parent = parentInst
                rebuildTree(child, inst, root, idToInst, parts, deferred)
            end
        else
            rebuildTree(child, parentInst, root, idToInst, parts, deferred) -- skipped joint
        end
    end
end

local function buildFullOverlay(data)
    local rn = data.Model
    if not rn then return nil end
    local root
    if rn.Class == "MeshPart" then
        root = createMeshPart(rn.Props)
        applyProps(root, rn.Props, { MeshId = true, Size = true, RelCF = true, CanCollide = true })
    else
        root = Instance.new("Part")
        applyProps(root, rn.Props, { RelCF = true, CanCollide = true })
    end
    chromaTag(root, rn)
    root.Anchored, root.CanCollide, root.CanQuery, root.CanTouch, root.Massless = false, false, false, false, true
    local idToInst = { [rn.Id] = root }
    local parts, deferred = {}, {}
    rebuildTree(rn, root, root, idToInst, parts, deferred)
    for _, d in ipairs(deferred) do
        if d.a0 and idToInst[d.a0] then pcall(function() d.inst.Attachment0 = idToInst[d.a0] end) end
        if d.a1 and idToInst[d.a1] then pcall(function() d.inst.Attachment1 = idToInst[d.a1] end) end
    end
    return { root = root, parts = parts }
end

-- PHASE 2: SYNCHRONOUS. Place root at targetCF, children at targetCF*RelCF, weld.
local function finalizeOverlay(built, targetCF)
    local root = built.root
    pcall(function() root.CFrame = targetCF end)
    for _, p in ipairs(built.parts) do
        if p.relcf then pcall(function() p.inst.CFrame = targetCF * p.relcf end) end
        local w = Instance.new("WeldConstraint"); w.Part0 = p.inst; w.Part1 = root; w.Parent = p.inst
    end
    return root
end

-- OLD flat format (weapons without a full tree)
local PARTICLE_CLASSES = { ParticleEmitter=true, Fire=true, Smoke=true, Sparkles=true, PointLight=true, SpotLight=true, SurfaceLight=true }
local function buildFlatOverlay(data)
    local root, meshes, decals, effects
    do
        root, meshes, decals, effects = nil, {}, {}, {}
        for _, e in ipairs(data.Display or {}) do
            if e.Path == "(root)" then root = e
            elseif e.Class == "SpecialMesh" then meshes[#meshes+1] = e
            elseif e.Class == "Decal" or e.Class == "Texture" then decals[#decals+1] = e
            elseif PARTICLE_CLASSES[e.Class] then effects[#effects+1] = e end
        end
    end
    if not root then return nil end
    local part
    if root.Class == "MeshPart" then
        part = createMeshPart(root.Props)
        applyProps(part, root.Props, { MeshId = true, Size = true, CanCollide = true })
    else
        part = Instance.new("Part"); part.Size = root.Props.Size or Vector3.new(1,1,1)
        applyProps(part, root.Props, { Size = true, CanCollide = true })
        for _, m in ipairs(meshes) do
            local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.FileMesh
            applyProps(sm, m.Props); sm.Parent = part
        end
    end
    part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.Massless = false, false, false, false, true
    for _, d in ipairs(decals) do local dc = Instance.new("Decal"); applyProps(dc, d.Props); dc.Parent = part end
    for _, e in ipairs(effects) do
        local ok, inst = pcall(Instance.new, e.Class)
        if ok and inst then applyProps(inst, e.Props); inst.Parent = part end
    end
    return { root = part, parts = {} }
end

local function buildAnyOverlay(data)
    if data.Model then return buildFullOverlay(data) end
    if data.Display then return buildFlatOverlay(data) end
    return nil
end

-- mesh id of a weapon (for the "is the game already showing this?" check)
local function targetMeshId(data)
    if data.Model then
        local rn = data.Model
        if rn.Class == "MeshPart" then return trimAsset(rn.Props.MeshId or "") end
        for _, c in ipairs(rn.Children or {}) do
            if c.Class == "SpecialMesh" then return trimAsset(c.Props.MeshId or "") end
        end
        return ""
    end
    for _, e in ipairs(data.Display or {}) do
        if e.Path == "(root)" and e.Class == "MeshPart" then return trimAsset(e.Props.MeshId or "") end
        if e.Class == "SpecialMesh" then return trimAsset(e.Props.MeshId or "") end
    end
    return ""
end
local function baseMeshId(base)
    if not base then return "" end
    if base:IsA("MeshPart") then return trimAsset(base.MeshId or "") end
    local sm = base:FindFirstChildWhichIsA("SpecialMesh", true)
    return sm and trimAsset(sm.MeshId or "") or ""
end

-------------------------------------------------------------------------------
-- hide / restore
-------------------------------------------------------------------------------
local function hideInto(list, inst)
    if inst:IsA("BasePart") or inst:IsA("Decal") then
        list[#list+1] = { inst = inst, prop = "Transparency", val = inst.Transparency }
        pcall(function() inst.Transparency = 1 end)
    elseif inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam")
        or inst:IsA("Fire") or inst:IsA("Smoke") or inst:IsA("Sparkles") then
        list[#list+1] = { inst = inst, prop = "Enabled", val = inst.Enabled }
        pcall(function() inst.Enabled = false end)
    end
end
local function restore(hidden)
    for _, h in ipairs(hidden) do pcall(function() h.inst[h.prop] = h.val end) end
end

-------------------------------------------------------------------------------
-- Character / display refs
-------------------------------------------------------------------------------
local function char() return LocalPlayer.Character end
local function displayValue(slot)
    local c = char(); if not c then return nil end
    local ref = c:FindFirstChild("DisplayRef" .. slot)
    return ref and ref.Value or nil
end
local function waitDisplay(slot, timeout)
    local deadline = os.clock() + (timeout or 1)
    while os.clock() < deadline do
        local v = displayValue(slot); if v then return v end
        task.wait(0.05)
    end
    return displayValue(slot)
end

-------------------------------------------------------------------------------
-- LOBBY overlay (weld skin over the holstered DisplayRef weapon)
-------------------------------------------------------------------------------
local state, lastApplied, token = {}, {}, {}
local setStatus

local function cleanup(slot)
    local st = state[slot]; if not st then return end
    if st.chroma then pcall(function() st.chroma:Disconnect() end) end
    if st.overlay then pcall(function() st.overlay:Destroy() end) end
    restore(st.hidden)
    state[slot] = nil
end

local function apply(slot, name)
    do return end -- reemplazado por la funda nueva (holsterApply)
    if state[slot] and lastApplied[slot] == name and name ~= nil then return end
    token[slot] = (token[slot] or 0) + 1
    local myToken = token[slot]
    cleanup(slot)
    local data = name and MESHES[name]
    if not data then lastApplied[slot] = name; return end
    lastApplied[slot] = name
    local base = displayValue(slot) or waitDisplay(slot, 1.5)
    if token[slot] ~= myToken then return end
    if not base then
        if setStatus then setStatus("No " .. slot .. " shown — equip a normal " .. slot .. " first.", Color3.fromRGB(240, 200, 120)) end
        return
    end
    if baseMeshId(base) == targetMeshId(data) and baseMeshId(base) ~= "" then return end
    local hidden = {}
    hideInto(hidden, base)
    for _, d in ipairs(base:GetDescendants()) do hideInto(hidden, d) end
    local built = buildAnyOverlay(data)                       -- phase 1 (may yield)
    if not built or not built.root or token[slot] ~= myToken or not base.Parent then
        restore(hidden); if built and built.root then built.root:Destroy() end; return
    end
    finalizeOverlay(built, base.CFrame)                       -- phase 2 (fresh CFrame, synchronous)
    local overlay = built.root
    overlay.Parent = base.Parent or base
    local w = Instance.new("WeldConstraint"); w.Part0 = overlay; w.Part1 = base; w.Parent = overlay
    local chroma = isChroma(name, data) and startChroma(overlay) or nil
    state[slot] = { overlay = overlay, hidden = hidden, chroma = chroma }
    if setStatus then setStatus("Showing: " .. name .. " (" .. slot .. ")", Color3.fromRGB(150, 230, 170)) end
end

-------------------------------------------------------------------------------
-- IN-ROUND overlay (weld skin over the real murderer/sheriff weapon Handle)
-------------------------------------------------------------------------------
local toolState = {}
local function isMine(inst)
    if inst:IsDescendantOf(LocalPlayer) then return true end
    local c = char(); return c ~= nil and inst:IsDescendantOf(c)
end
-- animaciones genericas (las mismas IDs que usa ODH para las skins)
local ANIM_K = { "852674878", "2320213684", "2850678159", "2320208998" }
local ANIM_G = "15666234025"
local animCache, animIdx = {}, 0
local function skinAnim(slot)
    if _G.UZ_SKIN_ANIM == false then return end
    local c = LocalPlayer.Character
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    local animator = hum and (hum:FindFirstChildOfClass("Animator") or hum)
    if not animator then return end
    local id
    if slot == "Gun" then id = ANIM_G else animIdx = animIdx % #ANIM_K + 1; id = ANIM_K[animIdx] end
    if animCache.char ~= c then animCache = { char = c } end
    local tr = animCache[id]
    if not tr then
        local a = Instance.new("Animation")
        a.AnimationId = "rbxassetid://" .. id
        local ok, t = pcall(function() return animator:LoadAnimation(a) end)
        if not ok or not t then return end
        t.Priority = Enum.AnimationPriority.Action
        animCache[id] = t; tr = t
    end
    pcall(function() tr:Play() end)
end
-- orientacion en mano: se deduce de las proporciones del modelo de la skin
local GRIP_AX = { X = Vector3.new(1,0,0), Y = Vector3.new(0,1,0), Z = Vector3.new(0,0,1) }
local GRIP_MAP = {
    Gun   = { Vector3.new(0,0,1), Vector3.new(0,1,0), Vector3.new(-1,0,0) },
    Knife = { Vector3.new(0,1,0), Vector3.new(0,0,1), Vector3.new(1,0,0) },
}
local GRIP_EXTRA = { Harvester = CFrame.Angles(0,0,-math.pi/2), Icepiercer = CFrame.Angles(0,0,-math.pi/2) }
local function skinSize(data)
    if data.Model then return data.Model.Props and data.Model.Props.Size end
    for _, e in ipairs(data.Display or {}) do
        if e.Path == "(root)" then return e.Props and e.Props.Size end
    end
end
local function calcGrip(tool, skin, data, slot)
    local sz, m = skinSize(data), GRIP_MAP[slot]
    if not (sz and m and typeof(sz) == "Vector3") then return CFrame.new() end
    local ax = { { sz.X, "X" }, { sz.Y, "Y" }, { sz.Z, "Z" } }
    table.sort(ax, function(a, b) return a[1] > b[1] end)
    local a1, a2, a3 = ax[1][2], ax[2][2], ax[3][2]
    local v = { [a1] = m[1], [a2] = m[2], [a3] = m[3] }
    if GRIP_AX[a1]:Cross(GRIP_AX[a2]):Dot(GRIP_AX[a3]) < 0 then v[a3] = -v[a3] end
    local g = CFrame.new()
    pcall(function() g = tool.Grip.Rotation end)
    local cf = g * CFrame.fromMatrix(Vector3.new(), v.X, v.Y, v.Z)
    if GRIP_EXTRA[skin] then cf = cf * GRIP_EXTRA[skin] end
    return cf
end
-- calibracion con el handle real: alinea los ejes de la skin con los del arma original
local function calibGrip(handle, data)
    local sz = skinSize(data)
    local hs = handle.Size
    if not (sz and typeof(sz) == "Vector3" and hs) then return nil end
    local function sorted(v)
        local t = { { v.X, "X" }, { v.Y, "Y" }, { v.Z, "Z" } }
        table.sort(t, function(a, b) return a[1] > b[1] end)
        return t
    end
    local a, b = sorted(sz), sorted(hs)
    if a[1][1] < a[2][1] * 1.12 or b[1][1] < b[2][1] * 1.12 then return nil end
    local img = {}
    for i = 1, 3 do img[a[i][2]] = GRIP_AX[b[i][2]] end
    if img.X:Cross(img.Y):Dot(img.Z) < 0 then
        local k = a[3][2]; img[k] = -img[k]
    end
    return CFrame.fromMatrix(Vector3.new(), img.X, img.Y, img.Z)
end
-- sonidos de disparo por skin (aprendidos de otros jugadores + conocidos)
local SHOT = {
    Harvester = "rbxassetid://7808472682", Icepiercer = "rbxassetid://7808472682",
    Raygun = "rbxassetid://92066070356304", RaygunChroma = "rbxassetid://92066070356304",
    Snowcannon = "rbxassetid://136161856273464", SnowcannonChroma = "rbxassetid://136161856273464",
    Gingerscope = "rbxassetid://74240492893421",
}
local function learnShots()
    for _, pl in ipairs(game:GetService("Players"):GetPlayers()) do
        for _, c in ipairs({ pl.Character, pl:FindFirstChild("Backpack") }) do
            for _, t in ipairs(c and c:GetChildren() or {}) do
                if t:IsA("Tool") then
                    local id = t:GetAttribute("ItemID")
                    local h = t:FindFirstChild("Handle")
                    local al = h and h:FindFirstChild("AltSound")
                    if id and al and al:IsA("Sound") and al.SoundId ~= "" then
                        local nm = tostring(id)
                        for k, d in pairs(MESHES) do
                            if d.Meta and tostring(d.Meta.ItemID) == nm and not SHOT[k] then SHOT[k] = al.SoundId end
                        end
                    end
                end
            end
        end
    end
end
local function applyShot(tool, skin)
    pcall(learnShots)
    local id = SHOT[skin]
    local h = id and tool:FindFirstChild("Handle")
    if not h then return nil end
    local st = { conns = {} }
    local function try()
        local g = h:FindFirstChild("Gunshot")
        if g and g:IsA("Sound") then
            if not st.sound then st.sound = g; st.old = g.SoundId end
            if g.SoundId ~= id then g.SoundId = id end
        end
    end
    try()
    st.conns[#st.conns+1] = h.ChildAdded:Connect(function(c) if c.Name == "Gunshot" then task.defer(try) end end)
    st.conns[#st.conns+1] = tool.Equipped:Connect(function() task.defer(try) end)
    st.conns[#st.conns+1] = tool.Activated:Connect(try)
    return st
end
-- alineacion en vivo: con el arma ya en la mano, el canon apunta al frente del personaje
local ALIGN = {}
local function liveAlign(tool, handle, data)
    local sz = skinSize(data)
    local c = LocalPlayer.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not (sz and typeof(sz) == "Vector3" and hrp) then return nil end
    local t = { { sz.X, "X" }, { sz.Y, "Y" }, { sz.Z, "Z" } }
    table.sort(t, function(a, b) return a[1] > b[1] end)
    local look, up = hrp.CFrame.LookVector, Vector3.new(0, 1, 0)
    local right = look:Cross(up)
    local w = {}
    w[t[1][2]] = -look            -- eje largo: canon al frente
    w[t[2][2]] = up               -- eje medio: arriba
    w[t[3][2]] = right
    if w.X:Cross(w.Y):Dot(w.Z) < 0 then local k = t[3][2]; w[k] = -w[k] end
    local D = CFrame.fromMatrix(Vector3.new(), w.X, w.Y, w.Z)
    return (handle.CFrame.Rotation):Inverse() * D
end
local unoverlayTool
local function overlayTool(tool, slot)
    if toolState[tool] then return end
    local handle = tool:FindFirstChild("Handle") or tool:WaitForChild("Handle", 5)
    if not handle then return end
    local skin = ProfileData.Weapons.Equipped[slot]
    local data = skin and MESHES[skin]
    if not data then return end
    local built = buildAnyOverlay(data)              -- phase 1 (may yield)
    if not built or not built.root then return end
    local hidden = {}
    hideInto(hidden, handle)
    for _, d in ipairs(handle:GetDescendants()) do hideInto(hidden, d) end
    local gcf = calcGrip(tool, skin, data, slot)
    finalizeOverlay(built, handle.CFrame * gcf)
    local overlay = built.root
    overlay.Parent = handle
    local w = Instance.new("WeldConstraint"); w.Part0 = overlay; w.Part1 = handle; w.Parent = overlay
    local chroma = isChroma(skin, data) and startChroma(overlay) or nil
    toolState[tool] = { overlay = overlay, hidden = hidden, chroma = chroma, shot = applyShot(tool, skin) }
    toolState[tool].anim = tool.Activated:Connect(function() skinAnim(slot) end)
    do
        local POSE = { Gingerscope = "75129275006901" }
        local pid = slot == "Gun" and POSE[skin]
        if pid and _G.UZ_SKIN_ANIM ~= false then
            local cur
            local function stopPose() if cur then pcall(function() cur:Stop(0.1) end); cur = nil end end
            local function playPose()
                stopPose()
                local c = LocalPlayer.Character
                local hum = c and c:FindFirstChildOfClass("Humanoid")
                local an = hum and (hum:FindFirstChildOfClass("Animator") or hum)
                if not an then return end
                local a = Instance.new("Animation"); a.AnimationId = "rbxassetid://" .. pid
                local ok, tr = pcall(function() return an:LoadAnimation(a) end)
                if ok and tr then tr.Priority = Enum.AnimationPriority.Action; tr.Looped = true; cur = tr; pcall(function() tr:Play(0.15) end) end
            end
            toolState[tool].poseEq = tool.Equipped:Connect(playPose)
            toolState[tool].poseUn = tool.Unequipped:Connect(stopPose)
            toolState[tool].poseStop = stopPose
            if tool.Parent == LocalPlayer.Character then task.defer(playPose) end
        end
    end
    if tool.Parent == LocalPlayer.Character and not toolState[tool].reeq then
        toolState[tool].reeq = true
        task.delay(0.15, function()
            local c = LocalPlayer.Character
            local hum = c and c:FindFirstChildOfClass("Humanoid")
            if hum and tool.Parent == c and toolState[tool] then
                pcall(function() hum:UnequipTools() end)
                task.wait(0.1)
                if tool.Parent ~= c then pcall(function() hum:EquipTool(tool) end) end
            end
        end)
    end
    if false then
        toolState[tool].eq = tool.Equipped:Connect(function()
            task.wait(0.45)
            if ALIGN[tool] or not toolState[tool] then return end
            local cf = liveAlign(tool, handle, data)
            if cf then ALIGN[tool] = cf; unoverlayTool(tool); overlayTool(tool, slot) end
        end)
        if tool.Parent == LocalPlayer.Character then
            task.spawn(function()
                task.wait(0.45)
                if ALIGN[tool] or not toolState[tool] then return end
                local cf = liveAlign(tool, handle, data)
                if cf then ALIGN[tool] = cf; unoverlayTool(tool); overlayTool(tool, slot) end
            end)
        end
    end
end
unoverlayTool = function(tool)
    local st = toolState[tool]; if not st then return end
    if st.chroma then pcall(function() st.chroma:Disconnect() end) end
    if st.anim then pcall(function() st.anim:Disconnect() end) end
    if st.eq then pcall(function() st.eq:Disconnect() end) end
    if st.poseEq then pcall(function() st.poseEq:Disconnect() end) end
    if st.poseUn then pcall(function() st.poseUn:Disconnect() end) end
    if st.poseStop then pcall(st.poseStop) end
    if st.overlay then pcall(function() st.overlay:Destroy() end) end
    if st.shot then
        for _, cn in ipairs(st.shot.conns) do pcall(function() cn:Disconnect() end) end
        if st.shot.sound then pcall(function() st.shot.sound.SoundId = st.shot.old end) end
    end
    restore(st.hidden)
    toolState[tool] = nil
end

-------------------------------------------------------------------------------
-- Name resolver + spawn
-------------------------------------------------------------------------------
local lookup = {}
for key, info in pairs(WeaponDB) do
    if type(info) == "table" then
        local kl = key:lower(); lookup[kl] = lookup[kl] or key
        local dn = info.ItemName or info.DisplayName or info.Name
        if dn then dn = tostring(dn):lower(); lookup[dn] = lookup[dn] or key end
    end
end
local function resolveInput(text)
    if not text then return nil end
    text = text:gsub("^%s+", ""):gsub("%s+$", ""); if text == "" then return nil end
    if WeaponDB[text] then return text end
    return lookup[text:lower()]
end
local function spawnWeapon(name, amount)
    amount = amount or 1
    local owned = ProfileData.Weapons.Owned
    owned[name] = (owned[name] or 0) + amount
    pcall(function() InvDataChanged:Fire("Weapons", name, owned[name]) end)
end
local weaponList = {}
for key, info in pairs(WeaponDB) do
    if type(info) == "table" and MESHES[key] and (info.ItemType == "Knife" or info.ItemType == "Gun") then
        weaponList[#weaponList+1] = { key = key, name = info.ItemName or key, type = info.ItemType, rarity = info.Rarity or "" }
    end
end
table.sort(weaponList, function(a, b)
    if a.type ~= b.type then return a.type < b.type end
    if a.rarity ~= b.rarity then return a.rarity < b.rarity end
    return a.name:lower() < b.name:lower()
end)

-------------------------------------------------------------------------------
-- GUI (name box + Spawn + scrollable browse)
-------------------------------------------------------------------------------
local statusLabel
do
    local gui = Instance.new("ScreenGui")
    gui.Name = "UzivertSkins"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.DisplayOrder = 999999; gui.Enabled = false
    pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
    if not gui.Parent then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
    SELF.gui = gui
    local root = Instance.new("Frame")
    root.Size = UDim2.fromOffset(280, 188); root.Position = UDim2.new(0, 20, 0.5, -94)
    root.BackgroundColor3 = Color3.fromRGB(20, 20, 27); root.BorderSizePixel = 0
    root.Active = true; root.Draggable = true; root.Parent = gui
    Instance.new("UICorner", root).CornerRadius = UDim.new(0, 10)
    local stk = Instance.new("UIStroke", root); stk.Color = Color3.fromRGB(120, 90, 230); stk.Thickness = 1.5
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -16, 0, 24); title.Position = UDim2.fromOffset(12, 8); title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold; title.TextSize = 15; title.TextColor3 = Color3.fromRGB(235, 228, 255)
    title.TextXAlignment = Enum.TextXAlignment.Left; title.Text = "Uzivert Skins"; title.Parent = root
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -24, 0, 30); box.Position = UDim2.fromOffset(12, 38)
    box.BackgroundColor3 = Color3.fromRGB(35, 35, 46); box.BorderSizePixel = 0
    box.Font = Enum.Font.Gotham; box.TextSize = 14; box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.PlaceholderText = "weapon name (e.g. Seer, Darkbringer)"; box.PlaceholderColor3 = Color3.fromRGB(125, 125, 140)
    box.ClearTextOnFocus = false; box.Text = ""; box.Parent = root
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
    local spawnBtn = Instance.new("TextButton")
    spawnBtn.Size = UDim2.new(1, -24, 0, 30); spawnBtn.Position = UDim2.fromOffset(12, 74)
    spawnBtn.BackgroundColor3 = Color3.fromRGB(95, 70, 200); spawnBtn.BorderSizePixel = 0
    spawnBtn.Font = Enum.Font.GothamBold; spawnBtn.TextSize = 14; spawnBtn.TextColor3 = Color3.fromRGB(255,255,255)
    spawnBtn.Text = "Spawn"; spawnBtn.Parent = root
    Instance.new("UICorner", spawnBtn).CornerRadius = UDim.new(0, 6)
    local browseBtn = Instance.new("TextButton")
    browseBtn.Size = UDim2.new(1, -24, 0, 26); browseBtn.Position = UDim2.fromOffset(12, 110)
    browseBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 60); browseBtn.BorderSizePixel = 0
    browseBtn.Font = Enum.Font.GothamMedium; browseBtn.TextSize = 13; browseBtn.TextColor3 = Color3.fromRGB(220,215,235)
    browseBtn.Text = "Browse all weapons (" .. #weaponList .. ")  v"; browseBtn.Parent = root
    Instance.new("UICorner", browseBtn).CornerRadius = UDim.new(0, 6)
    statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(1, -24, 0, 34); statusLabel.Position = UDim2.fromOffset(12, 144)
    statusLabel.BackgroundTransparency = 1; statusLabel.Font = Enum.Font.Gotham; statusLabel.TextSize = 12
    statusLabel.TextColor3 = Color3.fromRGB(190,190,205); statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.TextYAlignment = Enum.TextYAlignment.Top; statusLabel.TextWrapped = true
    statusLabel.Text = "Type a name or Browse, then equip it in your MM2 inventory."; statusLabel.Parent = root
    local panel = Instance.new("Frame")
    panel.Size = UDim2.fromOffset(280, 320); panel.Position = UDim2.new(0, 0, 1, 6)
    panel.BackgroundColor3 = Color3.fromRGB(20,20,27); panel.BorderSizePixel = 0; panel.Visible = false; panel.Parent = root
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)
    local pstk = Instance.new("UIStroke", panel); pstk.Color = Color3.fromRGB(120,90,230); pstk.Thickness = 1.5
    local search = Instance.new("TextBox")
    search.Size = UDim2.new(1, -24, 0, 28); search.Position = UDim2.fromOffset(12, 10)
    search.BackgroundColor3 = Color3.fromRGB(35,35,46); search.BorderSizePixel = 0
    search.Font = Enum.Font.Gotham; search.TextSize = 13; search.TextColor3 = Color3.fromRGB(255,255,255)
    search.PlaceholderText = "search..."; search.PlaceholderColor3 = Color3.fromRGB(125,125,140)
    search.ClearTextOnFocus = false; search.Text = ""; search.Parent = panel
    Instance.new("UICorner", search).CornerRadius = UDim.new(0, 6)
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -20, 1, -48); scroll.Position = UDim2.fromOffset(10, 44)
    scroll.BackgroundColor3 = Color3.fromRGB(14,14,19); scroll.BackgroundTransparency = 0.3
    scroll.BorderSizePixel = 0; scroll.ScrollBarThickness = 6; scroll.ScrollBarImageColor3 = Color3.fromRGB(120,90,230)
    scroll.CanvasSize = UDim2.new(0,0,0,0); scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; scroll.Parent = panel
    Instance.new("UICorner", scroll).CornerRadius = UDim.new(0, 6)
    local layout = Instance.new("UIListLayout"); layout.Padding = UDim.new(0, 2); layout.SortOrder = Enum.SortOrder.LayoutOrder; layout.Parent = scroll
    local ppad = Instance.new("UIPadding"); ppad.PaddingTop = UDim.new(0,3); ppad.PaddingBottom = UDim.new(0,3); ppad.PaddingLeft = UDim.new(0,3); ppad.PaddingRight = UDim.new(0,3); ppad.Parent = scroll
    local function feedback(key)
        if MESHES[key] then
            statusLabel.TextColor3 = Color3.fromRGB(150,230,170)
            statusLabel.Text = "Spawned " .. key .. (MESHES[key].Model and " [full]" or "") .. " — equip it in your inventory (rarity tab)."
        else
            statusLabel.TextColor3 = Color3.fromRGB(240,200,120)
            statusLabel.Text = "Spawned " .. key .. " (no mesh data)."
        end
    end
    local function spawnFromBox()
        local key = resolveInput(box.Text)
        if not key then statusLabel.TextColor3 = Color3.fromRGB(255,120,120); statusLabel.Text = "Unknown: \"" .. tostring(box.Text) .. "\" — use Browse."; return end
        spawnWeapon(key, 1); feedback(key)
    end
    spawnBtn.MouseButton1Click:Connect(spawnFromBox)
    box.FocusLost:Connect(function(e) if e then spawnFromBox() end end)
    local built, buttons = false, {}
    local function buildList()
        if built then return end
        built = true
        task.spawn(function()
            for i, wv in ipairs(weaponList) do
                local btn = Instance.new("TextButton")
                btn.Size = UDim2.new(1, -6, 0, 22)
                btn.BackgroundColor3 = wv.type == "Knife" and Color3.fromRGB(48,44,70) or Color3.fromRGB(44,56,72)
                btn.BackgroundTransparency = 0.25; btn.Font = Enum.Font.Gotham; btn.TextSize = 12
                btn.TextColor3 = Color3.fromRGB(235,235,245); btn.TextXAlignment = Enum.TextXAlignment.Left; btn.TextTruncate = Enum.TextTruncate.AtEnd
                btn.Text = "  " .. wv.name .. "   -  " .. wv.rarity .. " " .. wv.type
                btn.LayoutOrder = i; btn.Parent = scroll
                Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
                local key = wv.key
                btn.MouseButton1Click:Connect(function()
                    spawnWeapon(key, 1); feedback(key)
                    local o = btn.BackgroundColor3; btn.BackgroundColor3 = Color3.fromRGB(0,150,100)
                    task.delay(0.18, function() if btn.Parent then btn.BackgroundColor3 = o end end)
                end)
                buttons[#buttons+1] = { btn = btn, hay = (wv.key .. " " .. wv.name):lower() }
                if i % 60 == 0 then task.wait() end
            end
        end)
    end
    browseBtn.MouseButton1Click:Connect(function()
        panel.Visible = not panel.Visible
        browseBtn.Text = "Browse all weapons (" .. #weaponList .. ")  " .. (panel.Visible and "^" or "v")
        if panel.Visible then buildList() end
    end)
    search:GetPropertyChangedSignal("Text"):Connect(function()
        local q = search.Text:lower():gsub("^%s+",""):gsub("%s+$","")
        for _, b in ipairs(buttons) do b.btn.Visible = (q == "") or (b.hay:find(q, 1, true) ~= nil) end
    end)
end
function setStatus(t, color)
    if statusLabel then statusLabel.Text = t; statusLabel.TextColor3 = color or Color3.fromRGB(190,190,205) end
end

-------------------------------------------------------------------------------
-- Equip detection (poll ProfileData.Weapons.Equipped) + hooks
-------------------------------------------------------------------------------
local lastEquipped = { Knife = nil, Gun = nil }
pcall(function() lastEquipped.Knife = ProfileData.Weapons.Equipped.Knife; lastEquipped.Gun = ProfileData.Weapons.Equipped.Gun end)
task.spawn(function()
    for _, slot in ipairs({ "Knife", "Gun" }) do
        local eq = ProfileData.Weapons.Equipped[slot]
        if eq then task.spawn(function() apply(slot, eq) end) end
    end
    while _G.__MM2Viz == SELF do
        for _, slot in ipairs({ "Knife", "Gun" }) do
            local eq
            pcall(function() eq = ProfileData.Weapons.Equipped[slot] end)
            if eq ~= lastEquipped[slot] then
                lastEquipped[slot] = eq
                local name = eq
                task.spawn(function() apply(slot, name) end)
                -- also refresh any in-round tools of this slot to the new skin
                for tool in pairs(toolState) do
                    local ts = CollectionService:HasTag(tool, "Weapon_Gun") and "Gun" or "Knife"
                    if ts == slot then task.spawn(function() unoverlayTool(tool); overlayTool(tool, slot) end) end
                end
            end
        end
        task.wait(0.25)
    end
end)
local ecConn = EquipService.EquippedChanged.Event:Connect(function(itemType, name)
    if itemType == "Knife" or itemType == "Gun" then lastEquipped[itemType] = name; task.spawn(function() apply(itemType, name) end) end
end)
table.insert(SELF.conns, ecConn)

local function watchCharacter(c)
    local cc = c.ChildAdded:Connect(function(child)
        local n = child.Name
        if n == "DisplayRefKnife" or n == "DisplayRefGun" then
            local slot = (n == "DisplayRefKnife") and "Knife" or "Gun"
            task.delay(0.2, function() local cur = state[slot] and lastApplied[slot]; if cur then state[slot] = nil; apply(slot, cur) end end)
        end
    end)
    table.insert(SELF.conns, cc)
end
if char() then watchCharacter(char()) end
local caConn = LocalPlayer.CharacterAdded:Connect(function(c)
    for _, slot in ipairs({ "Knife", "Gun" }) do local st = state[slot]; if st and st.overlay then pcall(function() st.overlay:Destroy() end) end end
    state = {}
    watchCharacter(c)
    task.delay(1.0, function() for _, slot in ipairs({ "Knife", "Gun" }) do if lastApplied[slot] then apply(slot, lastApplied[slot]) end end end)
end)
table.insert(SELF.conns, caConn)

-- IN-ROUND weapon tags
for _, tag in ipairs({ "Weapon_Knife", "Weapon_Gun" }) do
    local slot = (tag == "Weapon_Gun") and "Gun" or "Knife"
    for _, t in ipairs(CollectionService:GetTagged(tag)) do
        if isMine(t) then task.spawn(function() overlayTool(t, slot) end) end
    end
    table.insert(SELF.conns, CollectionService:GetInstanceAddedSignal(tag):Connect(function(t)
        if isMine(t) then task.spawn(function() overlayTool(t, slot) end) end
    end))
    table.insert(SELF.conns, CollectionService:GetInstanceRemovedSignal(tag):Connect(function(t) unoverlayTool(t) end))
end

-------------------------------------------------------------------------------
-- Fallback: wire spawned inventory tiles
-------------------------------------------------------------------------------
local function resolveTile(tile)
    local ok, txt = pcall(function() local il = tile:FindFirstChild("ItemName"); local lbl = il and il:FindFirstChild("Label"); return lbl and lbl.Text end)
    if ok and txt and txt ~= "" then local k = lookup[tostring(txt):lower()]; if k then return k end end
    return lookup[tostring(tile.Name):lower()]
end
local function wireTile(tile)
    if not tile:IsA("GuiObject") or tile:GetAttribute("MM2VizWired") then return end
    local container = tile:FindFirstChild("Container"); local btn = container and container:FindFirstChild("ActionButton")
    if not btn then return end
    tile:SetAttribute("MM2VizWired", true)
    table.insert(SELF.conns, btn.MouseButton1Click:Connect(function()
        local key = resolveTile(tile)
        -- el boton nativo del juego ya equipa; una segunda llamada duplicaba el equipo y rompia la animacion
    end))
end
local wiredLists = {}
local function wireAll()
    local pg = LocalPlayer:FindFirstChild("PlayerGui"); if not pg then return end
    for _, d in ipairs(pg:GetDescendants()) do
        if (d.Name == "ItemList" or d.Name == "Container") and d:IsA("GuiObject") then
            local p, inW = d.Parent, false
            for _ = 1, 6 do if not p then break end; if p.Name == "Weapons" or p.Name == "Inventory2" or p.Name == "MyInventory" or p.Name == "Inventory" then inW = true break end; p = p.Parent end
            if inW then
                if not wiredLists[d] then wiredLists[d] = true; table.insert(SELF.conns, d.ChildAdded:Connect(function(ch) task.defer(wireTile, ch) end)) end
                for _, tile in ipairs(d:GetChildren()) do wireTile(tile) end
            end
        end
    end
end
task.spawn(function() while _G.__MM2Viz == SELF do pcall(wireAll); task.wait(4) end end)

-- funda (cintura/espalda): el juego deja en el personaje un ObjectValue DisplayRefGun/DisplayRefKnife
-- que apunta al modelo mostrado; la skin se ancla por su attachment
local HOLS = {}
local HOLS_ATT = {
    Gun_ZYX = CFrame.new(0.12991, -3e-05, 0.075, 1, 0, 0, 0, 0.70713, 0.70708, 0, -0.70708, 0.70713),
    Gun_ZXY = CFrame.new(0.12991, 0, 0.07501, 2e-05, -0.5, -0.86603, 1, -4e-05, 5e-05, -6e-05, -0.86603, 0.5),
    Gun_XYZ = CFrame.new(-0.22989, 0.09821, 0.1, 1e-05, 0.98481, -0.17362, -1e-05, 0.17362, 0.98481, 1, -1e-05, 1e-05),
    Knife_YXZ = CFrame.new(0, 0, 0, -0.0446, -0.00031, -0.99901, 0.03549, 0.99937, -0.00189, 0.99837, -0.03553, -0.04456),
    Knife_ZYX = CFrame.new(0.00151, -0.12701, -0.15448, -0.99867, 0.03727, 0.03568, -0.04098, -0.15276, -0.98741, -0.03135, -0.98756, 0.15409),
    Knife_ZXY = CFrame.new(0.00151, -0.12701, -0.15448, -0.99867, 0.03727, 0.03568, -0.04098, -0.15276, -0.98741, -0.03135, -0.98756, 0.15409),
}
local function findCustomAtt(node)
    for _, ch in ipairs(node.Children or {}) do
        if ch.Class == "Attachment" and ch.Name == "CustomAttachment" and ch.Props and ch.Props.RelCF then return ch.Props.RelCF end
        local r = findCustomAtt(ch); if r then return r end
    end
end
local function skinAttCF(data, slot)
    if data.Model then
        local r = findCustomAtt(data.Model); if r then return r end
    end
    local sz = skinSize(data)
    if sz and typeof(sz) == "Vector3" then
        local t = { { sz.X, "X" }, { sz.Y, "Y" }, { sz.Z, "Z" } }
        table.sort(t, function(a, b) return a[1] > b[1] end)
        return HOLS_ATT[slot .. "_" .. t[1][2] .. t[2][2] .. t[3][2]] or CFrame.new()
    end
    return CFrame.new()
end
local function holsterClear(slot)
    local cur = HOLS[slot]
    if cur then
        pcall(function() cur.overlay:Destroy() end); restore(cur.hidden); HOLS[slot] = nil
    end
end
local function holsterApply(slot, d)
    local skin = ProfileData.Weapons.Equipped[slot]
    local data = skin and MESHES[skin]
    local cur = HOLS[slot]
    if cur and cur.skin == skin and cur.disp == d and cur.overlay.Parent then return end
    holsterClear(slot)
    if not data or not d or not d.Parent then return end
    local built = buildAnyOverlay(data)
    if not built or not built.root or not d.Parent then return end
    local hidden = {}
    hideInto(hidden, d)
    for _, x in ipairs(d:GetDescendants()) do hideInto(hidden, x) end
    local att = d:FindFirstChild("CustomAttachment") or d:FindFirstChildWhichIsA("Attachment")
    local cf = d.CFrame * (att and att.CFrame or CFrame.new()) * skinAttCF(data, slot):Inverse()
    finalizeOverlay(built, cf)
    built.root.Parent = d.Parent or d
    local w = Instance.new("WeldConstraint"); w.Part0 = built.root; w.Part1 = d; w.Parent = built.root
    HOLS[slot] = { skin = skin, disp = d, overlay = built.root, hidden = hidden }
end
task.spawn(function()
    while _G.__MM2Viz == SELF do
        pcall(function()
            local c = LocalPlayer.Character
            if c then
                for _, slot in ipairs({ "Gun", "Knife" }) do
                    local ref = c:FindFirstChild("DisplayRef" .. slot)
                    local d = ref and ref.Value
                    if d then holsterApply(slot, d) else holsterClear(slot) end
                end
            end
        end)
        task.wait(0.3)
    end
end)



SELF.destroy = function()
    for _, cn in ipairs(SELF.conns) do pcall(function() cn:Disconnect() end) end
    for slot in pairs(state) do pcall(cleanup, slot) end
    for tool in pairs(toolState) do pcall(unoverlayTool, tool) end
    for slot in pairs(HOLS) do pcall(holsterClear, slot) end
    if SELF.gui then pcall(function() SELF.gui:Destroy() end) end
end

setStatus(("Ready — %d weapons (%d full). Spawn + equip; works in-round too."):format(count, fullCount))

_G.UZ_SKINS_TOGGLE = function()
    if SELF.gui then SELF.gui.Enabled = not SELF.gui.Enabled end
end

    end)
    if not okS then warn("[Uzivert Skins] " .. tostring(errS)) end
end)
        -- interfaz
        _G.crearSeccion(Pg, "SKINS EN EL INVENTARIO (SOLO LAS VES TU)")
        _G.UZ_DIAMANTE(crearBoton(Pg, "Abrir spawner de skins", function()
            if _G.UZ_SKINS_TOGGLE then _G.UZ_SKINS_TOGGLE() end
        end))
        _G.UZ_DIAMANTE(crearToggle(Pg, "Animaciones de ODH en skins", true, function(v)
            _G.UZ_SKIN_ANIM = v
        end))
        _G.crearSeccion(Pg, "EFECTOS AL MATAR")
        _G.UZ_DIAMANTE(crearToggle(Pg, "Efecto al matar", P.fxOn, function(v)
            P.fxOn = v CONFIG.PremFxOn = v guardarConfig()
        end))
        _G.UZ_DIAMANTE(crearSelector(Pg, "Tipo de efecto", { "Rayo", "Explosion", "Congelar", "Desintegrar" }, function(o)
            P.fx = o CONFIG.PremFx = o guardarConfig()
        end, P.fx))

        _G.crearSeccion(Pg, "EMOTES DEL JUEGO")
        do
            local RS = game:GetService("ReplicatedStorage")
            local EM = { names = {}, key = {}, id = {}, hecho = false, track = nil, sel = nil, ui = false }
            local db, perfil
            local function modulos()
                if not db then
                    local d = RS:FindFirstChild("Database")
                    d = d and d:FindFirstChild("Sync")
                    if d then local ok, r = pcall(require, d) if ok and type(r) == "table" then db = r end end
                end
                if not perfil then
                    local m = RS:FindFirstChild("Modules")
                    m = m and m:FindFirstChild("ProfileData")
                    if m then local ok, r = pcall(require, m) if ok and type(r) == "table" then perfil = r end end
                end
                return db ~= nil and perfil ~= nil
            end
            local function sincronizar()
                if EM.hecho then return true end
                if not modulos() then return false end
                local emotes = db.Emotes
                if type(emotes) ~= "table" then return false end
                local owned = perfil.Emotes and perfil.Emotes.Owned
                for k, e in pairs(emotes) do
                    local id = type(e) == "table" and tonumber(e.AnimationID)
                    if id then
                        local nombre = tostring(e.Name or k)
                        if EM.key[nombre] and EM.key[nombre] ~= k then nombre = nombre .. " (" .. tostring(k) .. ")" end
                        if not EM.key[nombre] then EM.names[#EM.names + 1] = nombre end
                        EM.key[nombre] = k
                        EM.id[nombre] = id
                        if type(owned) == "table" and not table.find(owned, k) then table.insert(owned, k) end
                    end
                end
                if #EM.names == 0 then return false end
                table.sort(EM.names)
                pcall(function()
                    local ev = RS.Remotes.Inventory.InventoryDataChanged
                    if ev:IsA("BindableEvent") then ev:Fire("Emotes", "Synced", 1) end
                end)
                EM.hecho = true
                return true
            end
            local function detener()
                if EM.track then pcall(function() EM.track:Stop(0.15) end) EM.track = nil end
            end
            local function reproducir(nombre)
                detener()
                local id = EM.id[nombre]
                local ch = YO.Character
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                if not id or not hum then return end
                local tr
                local ok, a, b = pcall(function() return hum:PlayEmoteAndGetAnimTrackById(id) end)
                if ok then
                    if typeof(a) == "Instance" and a:IsA("AnimationTrack") then tr = a
                    elseif a == true and typeof(b) == "Instance" and b:IsA("AnimationTrack") then tr = b end
                end
                if not tr then
                    local an = hum:FindFirstChildOfClass("Animator")
                    if not an then an = Instance.new("Animator") an.Parent = hum end
                    local anim = Instance.new("Animation")
                    anim.AnimationId = "rbxassetid://" .. tostring(id)
                    local ok2, t = pcall(function() return an:LoadAnimation(anim) end)
                    anim:Destroy()
                    if ok2 and t then tr = t pcall(function() tr:Play(0.15) end) end
                end
                EM.track = tr
            end
            _G.UZ_DIAMANTE(crearBoton(Pg, "Cargar emotes del juego", function()
                if EM.ui then return end
                for _ = 1, 20 do
                    if sincronizar() then break end
                    task.wait(0.5)
                end
                if not EM.hecho then return end
                EM.ui = true
                EM.sel = EM.names[1]
                _G.UZ_DIAMANTE(crearSelector(Pg, "Emote", EM.names, function(o) EM.sel = o end, EM.sel))
                _G.UZ_DIAMANTE(crearBoton(Pg, "Reproducir emote", function()
                    if EM.sel then reproducir(EM.sel) end
                end))
                _G.UZ_DIAMANTE(crearBoton(Pg, "Detener emote", detener))
            end))
        end
        -- ================= MAS FUNCIONES PREMIUM =================
        local RS = game:GetService("RunService")
        local Lighting = game:GetService("Lighting")
        local NS = Players.LocalPlayer
        local COLS = { "Azul", "Rojo", "Verde", "Morado", "Dorado", "Rosa", "Arcoiris" }
        local function colorDe(n)
            if n == "Rojo" then return Color3.fromRGB(255, 70, 70)
            elseif n == "Verde" then return Color3.fromRGB(90, 255, 140)
            elseif n == "Morado" then return Color3.fromRGB(190, 110, 255)
            elseif n == "Dorado" then return Color3.fromRGB(255, 210, 90)
            elseif n == "Rosa" then return Color3.fromRGB(255, 130, 200)
            end
            return Color3.fromRGB(120, 205, 255)
        end
        local function miHRP()
            local c = NS.Character
            return c and c:FindFirstChild("HumanoidRootPart")
        end

        -- ---------- HITBOX EXPANDER (ventana de apunalada) ----------
        _G.crearSeccion(Pg, "COMBATE")
        local HB = { on = false, size = 10, vis = false, mode = "Ventana", orig = {}, gen = 0, hooked = {} }
        local function hbRestaurar()
            for hrp, o in pairs(HB.orig) do
                if hrp and hrp.Parent then
                    pcall(function()
                        hrp.Size = o.Size hrp.CanCollide = o.CanCollide hrp.Massless = o.Massless
                        hrp.CanQuery = o.CanQuery hrp.CanTouch = o.CanTouch hrp.Transparency = o.Transparency
                        hrp.Color = o.Color hrp.Material = o.Material
                    end)
                end
            end
            HB.orig = {}
        end
        local function hbAplicar()
            for _, pl in ipairs(Players:GetPlayers()) do
                local hrp = pl ~= NS and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    if not HB.orig[hrp] then
                        HB.orig[hrp] = { Size = hrp.Size, CanCollide = hrp.CanCollide, Massless = hrp.Massless, CanQuery = hrp.CanQuery,
                            CanTouch = hrp.CanTouch, Transparency = hrp.Transparency, Color = hrp.Color, Material = hrp.Material }
                    end
                    pcall(function()
                        hrp.Size = Vector3.new(HB.size, HB.size, HB.size)
                        hrp.CanCollide = false hrp.Massless = true hrp.CanQuery = true hrp.CanTouch = true
                        hrp.Transparency = HB.vis and 0.55 or 0.99
                        if HB.vis then hrp.Color = Color3.fromRGB(255, 70, 70) hrp.Material = Enum.Material.Neon end
                    end)
                end
            end
        end
        local function hbVentana()
            HB.gen = HB.gen + 1
            local g = HB.gen
            task.spawn(function()
                local t0 = os.clock()
                while os.clock() - t0 < 0.6 and HB.gen == g and HB.on do
                    hbAplicar()
                    task.wait(0.04)
                end
                if HB.gen == g and HB.mode == "Ventana" then hbRestaurar() end
            end)
        end
        local function hbEngancha(tool)
            if tool:IsA("Tool") and tool.Name == "Knife" and not HB.hooked[tool] then
                HB.hooked[tool] = tool.Activated:Connect(function()
                    if HB.on and HB.mode == "Ventana" then hbVentana() end
                end)
            end
        end
        local function hbEnganchaTodo()
            local c = NS.Character
            if c then for _, t in ipairs(c:GetChildren()) do hbEngancha(t) end c.ChildAdded:Connect(hbEngancha) end
            local bp = NS:FindFirstChildOfClass("Backpack")
            if bp then for _, t in ipairs(bp:GetChildren()) do hbEngancha(t) end bp.ChildAdded:Connect(hbEngancha) end
        end
        hbEnganchaTodo()
        NS.CharacterAdded:Connect(function() task.wait(0.5) hbEnganchaTodo() end)
        task.spawn(function()
            while task.wait(0.2) do
                if HB.on and HB.mode == "Siempre" then hbAplicar() end
            end
        end)
        _G.UZ_DIAMANTE(crearToggle(Pg, "Hitbox Expander", false, function(v)
            HB.on = v
            if not v then HB.gen = HB.gen + 1 hbRestaurar() end
        end))
        _G.UZ_DIAMANTE(crearSelector(Pg, "Modo del hitbox", { "Ventana", "Siempre" }, function(o)
            HB.mode = o
            if o == "Ventana" then hbRestaurar() end
        end, "Ventana"))
        _G.UZ_DIAMANTE(crearSlider(Pg, "Tamano del hitbox", 2, 50, 10, function(v) HB.size = v end))
        _G.UZ_DIAMANTE(crearToggle(Pg, "Hitbox visible", false, function(v) HB.vis = v end))

        -- ---------- ESTELA ----------
        _G.crearSeccion(Pg, "PERSONAJE")
        local TR = { on = false, col = "Azul", obj = nil, conn = nil }
        local function trQuitar()
            if TR.obj then pcall(function() TR.obj.trail:Destroy() TR.obj.a0:Destroy() TR.obj.a1:Destroy() end) TR.obj = nil end
            if TR.conn then TR.conn:Disconnect() TR.conn = nil end
        end
        local function trPoner()
            trQuitar()
            local hrp = miHRP()
            if not hrp then return end
            local a0 = Instance.new("Attachment", hrp) a0.Position = Vector3.new(0, 1, 0)
            local a1 = Instance.new("Attachment", hrp) a1.Position = Vector3.new(0, -1, 0)
            local t = Instance.new("Trail")
            t.Attachment0, t.Attachment1 = a0, a1
            t.Lifetime = 0.9
            t.LightEmission = 1
            t.FaceCamera = true
            t.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
            t.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
            t.Parent = hrp
            TR.obj = { trail = t, a0 = a0, a1 = a1 }
            if TR.col == "Arcoiris" then
                local h = 0
                TR.conn = RS.Heartbeat:Connect(function(dt)
                    h = (h + dt * 0.4) % 1
                    pcall(function() t.Color = ColorSequence.new(Color3.fromHSV(h, 0.9, 1)) end)
                end)
            else
                t.Color = ColorSequence.new(colorDe(TR.col))
            end
        end
        _G.UZ_DIAMANTE(crearToggle(Pg, "Estela", false, function(v) TR.on = v if v then trPoner() else trQuitar() end end))
        _G.UZ_DIAMANTE(crearSelector(Pg, "Color de estela", COLS, function(o) TR.col = o if TR.on then trPoner() end end, "Azul"))

        -- ---------- AURA (llamas / chispas / humo / orbitas) ----------
        local AU = { on = false, style = "Llamas", col = "Azul", objs = {}, conn = nil, h = 0 }
        local TEX = {
            Llamas = "rbxasset://textures/particles/fire_main.dds",
            Chispas = "rbxasset://textures/particles/sparkles_main.dds",
            Humo = "rbxasset://textures/particles/smoke_main.dds",
        }
        local function auColor(h)
            if AU.col == "Arcoiris" then return Color3.fromHSV(h, 0.9, 1) end
            return colorDe(AU.col)
        end
        local function auQuitar()
            for _, o in ipairs(AU.objs) do pcall(function() o:Destroy() end) end
            AU.objs = {}
            if AU.conn then AU.conn:Disconnect() AU.conn = nil end
        end
        local function auPoner()
            auQuitar()
            local hrp = miHRP()
            if not hrp then return end
            if AU.style == "Orbitas" then
                local folder = Instance.new("Folder")
                folder.Name = "UZAura" folder.Parent = workspace
                AU.objs[#AU.objs + 1] = folder
                local balls = {}
                for i = 1, 6 do
                    local b = Instance.new("Part")
                    b.Shape = Enum.PartType.Ball b.Size = Vector3.new(0.7, 0.7, 0.7)
                    b.Material = Enum.Material.Neon b.Anchored = true b.CanCollide = false
                    b.CanQuery = false b.CanTouch = false b.CastShadow = false
                    b.Parent = folder
                    local tl = Instance.new("Trail")
                    local a0 = Instance.new("Attachment", b) a0.Position = Vector3.new(0, 0.3, 0)
                    local a1 = Instance.new("Attachment", b) a1.Position = Vector3.new(0, -0.3, 0)
                    tl.Attachment0, tl.Attachment1 = a0, a1 tl.Lifetime = 0.5 tl.LightEmission = 1
                    tl.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
                    tl.Parent = b
                    balls[i] = { b = b, tl = tl }
                end
                local ang = 0
                AU.conn = RS.Heartbeat:Connect(function(dt)
                    local r = miHRP()
                    if not r then return end
                    ang = ang + dt * 2.4
                    AU.h = (AU.h + dt * 0.4) % 1
                    local c = auColor(AU.h)
                    for i, o in ipairs(balls) do
                        local a = ang + (i - 1) * (math.pi * 2 / #balls)
                        o.b.CFrame = CFrame.new(r.Position + Vector3.new(math.cos(a) * 3.2, math.sin(ang * 1.5 + i) * 1.2, math.sin(a) * 3.2))
                        o.b.Color = c
                        o.tl.Color = ColorSequence.new(c)
                    end
                end)
                return
            end
            local p = Instance.new("ParticleEmitter")
            p.Texture = TEX[AU.style] or TEX.Llamas
            p.Rate = AU.style == "Humo" and 18 or 45
            p.Lifetime = NumberRange.new(0.8, 1.4)
            p.Speed = NumberRange.new(1, 3)
            p.Acceleration = Vector3.new(0, 4, 0)
            p.SpreadAngle = Vector2.new(25, 25)
            p.RotSpeed = NumberRange.new(-60, 60)
            p.LightEmission = AU.style == "Humo" and 0.2 or 1
            p.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.2), NumberSequenceKeypoint.new(1, 0.2) })
            p.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
            p.Parent = hrp
            AU.objs[#AU.objs + 1] = p
            AU.conn = RS.Heartbeat:Connect(function(dt)
                AU.h = (AU.h + dt * 0.4) % 1
                pcall(function() p.Color = ColorSequence.new(auColor(AU.h)) end)
            end)
        end
        _G.UZ_DIAMANTE(crearToggle(Pg, "Aura", false, function(v) AU.on = v if v then auPoner() else auQuitar() end end))
        _G.UZ_DIAMANTE(crearSelector(Pg, "Estilo del aura", { "Llamas", "Chispas", "Humo", "Orbitas" }, function(o) AU.style = o if AU.on then auPoner() end end, "Llamas"))
        _G.UZ_DIAMANTE(crearSelector(Pg, "Color del aura", COLS, function(o) AU.col = o end, "Azul"))
        NS.CharacterAdded:Connect(function()
            task.wait(1)
            if TR.on then trPoner() end
            if AU.on then auPoner() end
        end)

        -- ---------- MUNDO VISUAL ----------
        _G.crearSeccion(Pg, "MUNDO VISUAL")
        local W = {
            orig = {
                Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, Brightness = Lighting.Brightness,
                ExposureCompensation = Lighting.ExposureCompensation, GlobalShadows = Lighting.GlobalShadows,
                FogColor = Lighting.FogColor, FogStart = Lighting.FogStart, FogEnd = Lighting.FogEnd,
            },
            props = nil, fx = {}, hora = nil, fov = nil, fog = nil, sky = nil, hidden = {},
        }
        local function fx(clase, nombre)
            local e = W.fx[nombre]
            if e and e.Parent then return e end
            e = Instance.new(clase) e.Name = "UZPrem_" .. nombre e.Enabled = false e.Parent = Lighting
            W.fx[nombre] = e
            return e
        end
        -- skybox
        local SKYS = {
            ["Nebulosa morada"] = { Bk = "159454299", Dn = "159454296", Ft = "159454293", Lf = "159454286", Rt = "159454300", Up = "159454288" },
            ["Atardecer suave"] = { Bk = "1417494030", Dn = "1417494146", Ft = "1417494253", Lf = "1417494402", Rt = "1417494499", Up = "1417494643" },
            ["Rojo intenso"] = { Bk = "401664839", Dn = "401664862", Ft = "401664960", Lf = "401664881", Rt = "401664901", Up = "401664936" },
        }
        local function skyLimpiar()
            if W.sky then pcall(function() W.sky:Destroy() end) W.sky = nil end
            for _, s in ipairs(W.hidden) do if s then pcall(function() s.Parent = Lighting end) end end
            W.hidden = {}
        end
        local function skyPoner(nombre)
            skyLimpiar()
            local d = SKYS[nombre]
            if not d then return end
            for _, c in ipairs(Lighting:GetChildren()) do
                if c:IsA("Sky") then W.hidden[#W.hidden + 1] = c c.Parent = nil end
            end
            local s = Instance.new("Sky")
            s.Name = "UZPrem_Sky"
            s.SkyboxBk, s.SkyboxDn, s.SkyboxFt = "rbxassetid://" .. d.Bk, "rbxassetid://" .. d.Dn, "rbxassetid://" .. d.Ft
            s.SkyboxLf, s.SkyboxRt, s.SkyboxUp = "rbxassetid://" .. d.Lf, "rbxassetid://" .. d.Rt, "rbxassetid://" .. d.Up
            s.StarCount = 3000
            s.Parent = Lighting
            W.sky = s
        end
        -- shaders
        local function apagarFx()
            for _, e in pairs(W.fx) do pcall(function() e.Enabled = false end) end
        end
        local PRE = {}
        PRE["Cinematico"] = function(cc, bl, sr)
            cc.Enabled = true cc.Contrast = 0.15 cc.Saturation = 0.12 cc.TintColor = Color3.fromRGB(255, 244, 230)
            bl.Enabled = true bl.Intensity = 0.25 bl.Size = 24 bl.Threshold = 1
            sr.Enabled = true sr.Intensity = 0.08 sr.Spread = 0.8
            return { ExposureCompensation = 0.1 }
        end
        PRE["Neon"] = function(cc, bl, sr)
            cc.Enabled = true cc.Contrast = 0.2 cc.Saturation = 0.5 cc.TintColor = Color3.fromRGB(205, 175, 255)
            bl.Enabled = true bl.Intensity = 0.7 bl.Size = 32 bl.Threshold = 0.7
            return { Brightness = 2 }
        end
        PRE["Atardecer"] = function(cc, bl, sr)
            cc.Enabled = true cc.Contrast = 0.1 cc.Saturation = 0.15 cc.TintColor = Color3.fromRGB(255, 195, 150)
            bl.Enabled = true bl.Intensity = 0.3 bl.Size = 26 bl.Threshold = 0.9
            sr.Enabled = true sr.Intensity = 0.16 sr.Spread = 0.9
            return { Ambient = Color3.fromRGB(150, 90, 70), OutdoorAmbient = Color3.fromRGB(180, 110, 80), ExposureCompensation = 0.2 }
        end
        PRE["Hielo"] = function(cc, bl, sr)
            cc.Enabled = true cc.Contrast = 0.1 cc.Saturation = -0.05 cc.TintColor = Color3.fromRGB(175, 215, 255)
            bl.Enabled = true bl.Intensity = 0.25 bl.Size = 24 bl.Threshold = 0.95
            return { Ambient = Color3.fromRGB(110, 140, 180), OutdoorAmbient = Color3.fromRGB(140, 170, 210) }
        end
        PRE["Brillante"] = function(cc, bl, sr)
            cc.Enabled = true cc.Saturation = 0.25 cc.Contrast = 0.05
            sr.Enabled = true sr.Intensity = 0.1 sr.Spread = 0.8
            return { Brightness = 3, ExposureCompensation = 0.4 }
        end
        PRE["Fullbright"] = function(cc, bl, sr)
            return { Brightness = 2, Ambient = Color3.new(1, 1, 1), OutdoorAmbient = Color3.new(1, 1, 1), GlobalShadows = false, FogEnd = 1e6 }
        end
        local function presetPoner(nombre)
            apagarFx()
            for k, v in pairs(W.orig) do pcall(function() Lighting[k] = v end) end
            W.props = nil
            local f = PRE[nombre]
            if not f then return end
            local p = f(fx("ColorCorrectionEffect", "cc"), fx("BloomEffect", "bloom"), fx("SunRaysEffect", "rays"))
            W.props = p
        end
        local PRES = { "Original", "Cinematico", "Neon", "Atardecer", "Hielo", "Brillante", "Fullbright" }
        _G.UZ_DIAMANTE(crearSelector(Pg, "Shaders del mundo", PRES, function(o) presetPoner(o) end, "Original"))
        local SKN = { "Original" }
        for k in pairs(SKYS) do SKN[#SKN + 1] = k end
        table.sort(SKN, function(a, b) if a == "Original" then return true elseif b == "Original" then return false end return a < b end)
        _G.UZ_DIAMANTE(crearSelector(Pg, "Skybox", SKN, function(o) if o == "Original" then skyLimpiar() else skyPoner(o) end end, "Original"))
        -- nieve
        local SN = { on = false, dens = 500, part = nil, em = nil, conn = nil }
        local function snQuitar()
            if SN.conn then SN.conn:Disconnect() SN.conn = nil end
            if SN.part then pcall(function() SN.part:Destroy() end) SN.part = nil SN.em = nil end
        end
        local function snPoner()
            snQuitar()
            local part = Instance.new("Part")
            part.Name = "UZNieve" part.Anchored = true part.CanCollide = false part.CanQuery = false part.CanTouch = false
            part.CastShadow = false part.Transparency = 1 part.Size = Vector3.new(90, 1, 90)
            part.Parent = workspace
            local e = Instance.new("ParticleEmitter")
            e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
            e.Rate = SN.dens
            e.Lifetime = NumberRange.new(3.5, 5)
            e.Speed = NumberRange.new(10, 16)
            e.Acceleration = Vector3.new(1.5, -4, 0.8)
            e.Drag = 0.6
            e.EmissionDirection = Enum.NormalId.Bottom
            e.SpreadAngle = Vector2.new(15, 15)
            e.RotSpeed = NumberRange.new(-50, 50)
            e.LightEmission = 0.6
            e.Color = ColorSequence.new(Color3.new(1, 1, 1))
            e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0.15) })
            e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.8, 0.15), NumberSequenceKeypoint.new(1, 1) })
            pcall(function()
                e.Shape = Enum.ParticleEmitterShape.Box
                e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
            end)
            e.Parent = part
            SN.part, SN.em = part, e
            SN.conn = RS.Heartbeat:Connect(function()
                local c = workspace.CurrentCamera
                if c and part.Parent then part.CFrame = CFrame.new(c.CFrame.Position + Vector3.new(0, 28, 0)) end
            end)
        end
        _G.UZ_DIAMANTE(crearToggle(Pg, "Nieve", false, function(v) SN.on = v if v then snPoner() else snQuitar() end end))
        _G.UZ_DIAMANTE(crearSlider(Pg, "Densidad de nieve", 100, 1500, 500, function(v) SN.dens = v if SN.em then SN.em.Rate = v end end))
        -- niebla
        local FG = { on = false, col = "Azul", dens = "Media" }
        local FGD = { Baja = { 60, 500 }, Media = { 25, 300 }, Alta = { 5, 150 } }
        _G.UZ_DIAMANTE(crearToggle(Pg, "Niebla", false, function(v)
            FG.on = v
            if not v then
                pcall(function() Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = W.orig.FogColor, W.orig.FogStart, W.orig.FogEnd end)
            end
        end))
        _G.UZ_DIAMANTE(crearSelector(Pg, "Color de niebla", { "Azul", "Rojo", "Verde", "Morado", "Dorado", "Rosa" }, function(o) FG.col = o end, "Azul"))
        _G.UZ_DIAMANTE(crearSelector(Pg, "Densidad de niebla", { "Baja", "Media", "Alta" }, function(o) FG.dens = o end, "Media"))
        -- hora, fov, zoom
        local HD = { on = false, h = 14 }
        _G.UZ_DIAMANTE(crearToggle(Pg, "Hora del dia fija", false, function(v) HD.on = v end))
        _G.UZ_DIAMANTE(crearSlider(Pg, "Hora (0-24)", 0, 24, 14, function(v) HD.h = v end))
        _G.crearSeccion(Pg, "CAMARA")
        local FV = { on = false, fov = 90 }
        _G.UZ_DIAMANTE(crearToggle(Pg, "FOV personalizado", false, function(v) FV.on = v end))
        _G.UZ_DIAMANTE(crearSlider(Pg, "Campo de vision", 50, 120, 90, function(v) FV.fov = v end))
        local ZM = { on = false, saved = nil }
        _G.UZ_DIAMANTE(crearToggle(Pg, "Zoom de camara libre", false, function(v)
            ZM.on = v
            if v then ZM.saved = NS.CameraMaxZoomDistance NS.CameraMaxZoomDistance = 500
            elseif ZM.saved then NS.CameraMaxZoomDistance = ZM.saved end
        end))
        pcall(function() RS:UnbindFromRenderStep("UZPremVis") end)
        RS:BindToRenderStep("UZPremVis", Enum.RenderPriority.Last.Value, function()
            if HD.on then pcall(function() if Lighting.ClockTime ~= HD.h then Lighting.ClockTime = HD.h end end) end
            if W.props then
                for k, v in pairs(W.props) do
                    pcall(function() if Lighting[k] ~= v then Lighting[k] = v end end)
                end
            end
            if FG.on then
                pcall(function()
                    local d = FGD[FG.dens] or FGD.Media
                    local c = colorDe(FG.col)
                    if Lighting.FogEnd ~= d[2] then Lighting.FogEnd = d[2] end
                    if Lighting.FogStart ~= d[1] then Lighting.FogStart = d[1] end
                    if Lighting.FogColor ~= c then Lighting.FogColor = c end
                end)
            end
            if FV.on then
                local c = workspace.CurrentCamera
                if c and c.FieldOfView ~= FV.fov then c.FieldOfView = FV.fov end
            end
        end)

-- ================= EXTRAS PREMIUM (v1) =================
-- RTX, FE SFX, Blue Aura, Fake Murderer, Auto Speedglitch, Wallhop, Emote Noclip,
-- Sign Spam, Map Voter, Radio Abuse, Camera Stretch, Motion Blur,
-- Skyboxes, Overlay FPS/Ping/Jugadores, botones de salto y 360.
-- No toca ningun disparo (Silent Aim, Shoot, Gun Aura, etc.).
;(function()
    local Players_ = game:GetService("Players")
    local RS_ = game:GetService("RunService")
    local UIS_ = game:GetService("UserInputService")
    local Lighting = game:GetService("Lighting")
    local RepS = game:GetService("ReplicatedStorage")
    local HttpS = game:GetService("HttpService")
    local Stats_ = game:GetService("Stats")
    local LP = Players_.LocalPlayer
    local crearSeccion = _G.crearSeccion
    local function D(f) if _G.UZ_DIAMANTE then _G.UZ_DIAMANTE(f) end return f end
    local function Sec(t) if crearSeccion then crearSeccion(Pg, t) end end
    local function notif(msg)
        pcall(function()
            local n = { Title = "Uzivert Hub", Text = msg, Duration = 3 }
            if _G.UZ_NOTIFY then _G.UZ_NOTIFY(n) else game:GetService("StarterGui"):SetCore("SendNotification", n) end
        end)
    end
    local function hrp()
        local c = LP.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end
    local function hum()
        local c = LP.Character
        return c and c:FindFirstChildOfClass("Humanoid")
    end
    local function remoto(...)
        local o = RepS
        for _, n in ipairs({ ... }) do
            o = o and o:FindFirstChild(n)
        end
        return o
    end

    -- ---------- GUI propia para botones flotantes ----------
    local gui = Instance.new("ScreenGui")
    gui.Name = "UZPremExtras"; gui.ResetOnSpawn = false; gui.DisplayOrder = 998
    pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
    if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

    local BTN = { size = 44, lista = {} }
    local function crearBind(id, texto, accion, estaOn, y)
        if BTN.lista[id] then return end
        local b = Instance.new("TextButton")
        b.Name = id
        b.Size = UDim2.fromOffset(BTN.size, BTN.size)
        b.Position = UDim2.new(0, 30, y, 0)
        b.BackgroundColor3 = Color3.fromRGB(6, 6, 10)
        b.BackgroundTransparency = 0.45
        b.Text = texto
        b.TextColor3 = Color3.new(1, 1, 1)
        b.Font = Enum.Font.Gotham
        b.TextSize = 11
        b.BorderSizePixel = 0
        b.Active = true
        b.Draggable = true
        b.ZIndex = 998
        b.Parent = gui
        if _G.UZ_FLOTANTE_REG then _G.UZ_FLOTANTE_REG(b) end
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = b
        local s = Instance.new("UIStroke"); s.Color = COLORES.Naranja1; s.Thickness = 1; s.Transparency = 0.1; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = b
        task.spawn(function()
            while b.Parent do
                local a = (math.sin(tick() * 1.5) + 1) / 2
                if estaOn and estaOn() then
                    s.Thickness = 1.6
                    s.Transparency = 0
                else
                    s.Thickness = 1
                    s.Transparency = 0.55
                end
                task.wait(0.05)
            end
        end)
        b.MouseButton1Click:Connect(function() pcall(accion) end)
        BTN.lista[id] = b
    end
    local function quitarBind(id)
        local b = BTN.lista[id]
        if b then b:Destroy() BTN.lista[id] = nil end
    end

    -- ---------- campo de texto ----------
    local function crearTexto(titulo, placeholder, cb)
        local f = Instance.new("Frame")
        f.Size = UDim2.new(1, 0, 0, 40)
        f.BackgroundColor3 = Color3.fromRGB(24, 24, 34)
        f.BackgroundTransparency = 0.35
        f.BorderSizePixel = 0
        f.Parent = Pg
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 9); c.Parent = f
        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1
        l.Position = UDim2.fromOffset(14, 0)
        l.Size = UDim2.new(0.5, -14, 1, 0)
        l.Text = titulo
        l.TextColor3 = Color3.fromRGB(220, 220, 230)
        l.Font = Enum.Font.GothamMedium
        l.TextSize = 11
        l.TextWrapped = true
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = f
        local tb = Instance.new("TextBox")
        tb.AnchorPoint = Vector2.new(1, 0.5)
        tb.Position = UDim2.new(1, -10, 0.5, 0)
        tb.Size = UDim2.new(0.45, 0, 0, 26)
        tb.BackgroundColor3 = Color3.fromRGB(10, 10, 16)
        tb.BorderSizePixel = 0
        tb.PlaceholderText = placeholder or ""
        tb.Text = ""
        tb.TextColor3 = Color3.new(1, 1, 1)
        tb.PlaceholderColor3 = Color3.fromRGB(130, 130, 145)
        tb.Font = Enum.Font.Gotham
        tb.TextSize = 11
        tb.ClearTextOnFocus = false
        tb.Parent = f
        local c2 = Instance.new("UICorner"); c2.CornerRadius = UDim.new(0, 7); c2.Parent = tb
        tb.FocusLost:Connect(function()
            local t = tb.Text
            if t ~= "" then pcall(cb, t) end
            tb.Text = ""
        end)
        return D(f)
    end

    -- ---------- lista de audios guardados (archivo json) ----------
    local function crearListaAudios(titulo, archivo, alElegir)
        local data = {}
        if isfile and readfile and isfile(archivo) then
            local ok, d = pcall(function() return HttpS:JSONDecode(readfile(archivo)) end)
            if ok and type(d) == "table" then data = d end
        end
        local function guardar()
            if writefile then pcall(function() writefile(archivo, HttpS:JSONEncode(data)) end) end
        end
        local cont = Instance.new("Frame")
        cont.Size = UDim2.new(1, 0, 0, 0)
        cont.AutomaticSize = Enum.AutomaticSize.Y
        cont.BackgroundTransparency = 1
        cont.Parent = Pg
        local lay = Instance.new("UIListLayout"); lay.Padding = UDim.new(0, 4); lay.Parent = cont
        local L = { sel = nil }
        local function pintar()
            for _, h in ipairs(cont:GetChildren()) do
                if h:IsA("Frame") then h:Destroy() end
            end
            local cab = Instance.new("Frame")
            cab.Size = UDim2.new(1, 0, 0, 22); cab.BackgroundTransparency = 1; cab.Parent = cont
            local t = Instance.new("TextLabel")
            t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1
            t.Text = titulo .. (L.sel and ("  -  " .. tostring(L.sel.name)) or "  -  (toca uno)")
            t.TextColor3 = Color3.fromRGB(200, 200, 215); t.Font = Enum.Font.GothamMedium; t.TextSize = 11
            t.TextXAlignment = Enum.TextXAlignment.Left; t.Parent = cab
            if #data == 0 then
                local v = Instance.new("TextLabel")
                v.Size = UDim2.new(1, 0, 0, 22); v.BackgroundTransparency = 1
                v.Text = "(vacio) agrega un ID abajo"; v.TextColor3 = Color3.fromRGB(130, 130, 145)
                v.Font = Enum.Font.Gotham; v.TextSize = 10; v.TextXAlignment = Enum.TextXAlignment.Left
                local fr = Instance.new("Frame"); fr.Size = UDim2.new(1, 0, 0, 22); fr.BackgroundTransparency = 1; fr.Parent = cont
                v.Size = UDim2.fromScale(1, 1); v.Parent = fr
            end
            for i, s in ipairs(data) do
                local fr = Instance.new("Frame")
                fr.Size = UDim2.new(1, 0, 0, 28)
                fr.BackgroundColor3 = (L.sel == s) and Color3.fromRGB(50, 40, 70) or Color3.fromRGB(24, 24, 34)
                fr.BackgroundTransparency = 0.3; fr.BorderSizePixel = 0; fr.Parent = cont
                local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 8); cc.Parent = fr
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(1, -34, 1, 0); b.BackgroundTransparency = 1
                b.Text = tostring(s.name or s.id); b.TextColor3 = Color3.new(1, 1, 1)
                b.Font = Enum.Font.Gotham; b.TextSize = 11; b.TextXAlignment = Enum.TextXAlignment.Left
                b.TextTruncate = Enum.TextTruncate.AtEnd
                local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 10); pad.Parent = b
                b.Parent = fr
                b.MouseButton1Click:Connect(function()
                    L.sel = s
                    pintar()
                    if alElegir then pcall(alElegir, s) end
                end)
                local x = Instance.new("TextButton")
                x.AnchorPoint = Vector2.new(1, 0.5); x.Position = UDim2.new(1, -4, 0.5, 0)
                x.Size = UDim2.fromOffset(24, 22); x.BackgroundColor3 = Color3.fromRGB(90, 30, 40)
                x.BackgroundTransparency = 0.3; x.BorderSizePixel = 0
                x.Text = "X"; x.TextColor3 = Color3.new(1, 1, 1); x.Font = Enum.Font.GothamBold; x.TextSize = 10
                local xc = Instance.new("UICorner"); xc.CornerRadius = UDim.new(0, 6); xc.Parent = x
                x.Parent = fr
                x.MouseButton1Click:Connect(function()
                    table.remove(data, i)
                    if L.sel == s then L.sel = nil end
                    guardar()
                    pintar()
                end)
            end
        end
        function L.agregar(texto)
            local id = tostring(texto):match("%d+")
            if not id then notif("ID de audio invalido") return nil end
            local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(tonumber(id)) end)
            local nombre = (ok and info and info.Name) or id
            local s = { name = nombre, id = id }
            table.insert(data, s)
            guardar()
            L.sel = s
            pintar()
            return s
        end
        pintar()
        D(cont)
        return L
    end

    local function playSong(id)
        local r = remoto("Remotes", "Inventory", "PlaySong")
        if r then pcall(function() r:FireServer("https://www.roblox.com/asset/?id=" .. tostring(id)) end) end
    end

    -- helpers compartidos con los bloques siguientes
    _G.UZ_PX = { crearTexto = crearTexto, crearBind = crearBind, quitarBind = quitarBind, notif = notif, gui = gui, D = D, Sec = Sec,
        crearListaAudios = crearListaAudios, BTN = BTN }

    -- =====================================================
    Sec("RADIO ABUSE (NECESITA RADIO)")
    do
        local R = { auto = false, con = nil }
        local lista
        lista = crearListaAudios("Audios guardados", "uzivert_audios_radio.json", function(s) playSong(s.id) end)
        crearTexto("Agregar audio (ID)", "ID y Enter", function(t)
            local s = lista.agregar(t)
            if s then playSong(s.id) end
        end)
        D(crearBoton(Pg, "Repetir audio", function()
            if lista.sel then
                playSong(lista.sel.id)
                task.wait(0.1)
                playSong(lista.sel.id)
            else
                notif("Elige un audio primero")
            end
        end))
        D(crearToggle(Pg, "Reproducir al reaparecer", false, function(v)
            R.auto = v
            if R.con then R.con:Disconnect() R.con = nil end
            if v then
                R.con = LP.CharacterAdded:Connect(function()
                    task.wait(1)
                    if R.auto and lista.sel then playSong(lista.sel.id) end
                end)
            end
        end))
    end

    -- =====================================================
    Sec("FE SFX (NECESITA RADIO)")
    do
        local S = { gun = false, kill = false, gunDelay = 0.8, killDelay = 0.8, pend = nil, ultimo = 0 }
        local ids = { ["76834305559381"] = true, ["7808472682"] = true, ["10209803"] = true }
        local lgun = crearListaAudios("Sonido de disparo", "uzivert_audios_disparo.json")
        crearTexto("Agregar sonido de disparo (ID)", "ID y Enter", function(t) lgun.agregar(t) end)
        crearTexto("Retraso disparo (seg)", "0.8", function(t)
            local v = tonumber(t)
            if v and v >= 0 then S.gunDelay = v notif("Retraso: " .. v .. "s") end
        end)
        D(crearToggle(Pg, "FE sonido de disparo", false, function(v) S.gun = v end))
        local lkill = crearListaAudios("Sonido de kill", "uzivert_audios_kill.json")
        crearTexto("Agregar sonido de kill (ID)", "ID y Enter", function(t) lkill.agregar(t) end)
        crearTexto("Retraso kill (seg)", "0.8", function(t)
            local v = tonumber(t)
            if v and v >= 0 then S.killDelay = v notif("Retraso kill: " .. v .. "s") end
        end)
        D(crearToggle(Pg, "FE sonido de kill", false, function(v) S.kill = v end))

        local function vigilar(snd)
            if not snd:IsA("Sound") then return end
            snd:GetPropertyChangedSignal("Playing"):Connect(function()
                if not snd.Playing or not S.gun or not lgun.sel then return end
                local id = snd.SoundId:match("%d+")
                if not id or not ids[id] then return end
                local t = tick()
                if t - S.ultimo < 0.15 then return end
                S.ultimo = t
                playSong(lgun.sel.id)
                if S.pend then pcall(task.cancel, S.pend) S.pend = nil end
                S.pend = task.spawn(function()
                    task.wait(S.gunDelay)
                    S.pend = nil
                    if S.gun and lgun.sel then playSong(lgun.sel.id) end
                end)
            end)
        end
        local conChar
        local function charLista(ch)
            if conChar then conChar:Disconnect() end
            conChar = ch.DescendantAdded:Connect(vigilar)
            for _, d in ipairs(ch:GetDescendants()) do vigilar(d) end
        end
        if LP.Character then charLista(LP.Character) end
        LP.CharacterAdded:Connect(charLista)

        local function tiene(p, tag)
            tag = tag:lower()
            for _, cont in ipairs({ p:FindFirstChild("Backpack"), p.Character }) do
                if cont then
                    for _, it in ipairs(cont:GetChildren()) do
                        if it:IsA("Tool") and it.Name:lower():find(tag) then return true end
                    end
                end
            end
            return false
        end
        local function murio(p)
            if not S.kill or not lkill.sel then return end
            if not tiene(p, "knife") or not tiene(LP, "gun") then return end
            if S.pend then pcall(task.cancel, S.pend) S.pend = nil end
            playSong(lkill.sel.id)
            task.spawn(function()
                task.wait(S.killDelay)
                if S.kill and lkill.sel then playSong(lkill.sel.id) end
            end)
        end
        local function otro(p)
            if p == LP then return end
            local function enganchar(ch)
                local h = ch:WaitForChild("Humanoid", 5)
                if h then h.Died:Connect(function() murio(p) end) end
            end
            p.CharacterAdded:Connect(enganchar)
            if p.Character then task.spawn(enganchar, p.Character) end
        end
        for _, p in ipairs(Players_:GetPlayers()) do otro(p) end
        Players_.PlayerAdded:Connect(otro)
    end

    -- =====================================================
    Sec("BLUE AURA")
    do
        local B = { aura = false, fake = false, studs = 10, fakeP = nil, wl = {} }
        local function cuchillo()
            local c = LP.Character
            local k = c and c:FindFirstChild("Knife")
            if not k and LP:FindFirstChild("Backpack") then k = LP.Backpack:FindFirstChild("Knife") end
            return k
        end
        local function evento()
            local k = cuchillo()
            local e = k and k:FindFirstChild("Events")
            return e and e:FindFirstChild("HandleTouched")
        end
        local function pegar(origen, excluir)
            local ev = evento()
            if not ev then return end
            for _, p in ipairs(Players_:GetPlayers()) do
                if p ~= LP and p ~= excluir and not B.wl[p.UserId] then
                    local ch = p.Character
                    local r = ch and ch:FindFirstChild("HumanoidRootPart")
                    if r and (origen - r.Position).Magnitude <= B.studs then
                        local t = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso")
                        if t then ev:FireServer(t) end
                    end
                end
            end
        end
        local function buscar(nombre)
            nombre = nombre:lower()
            for _, p in ipairs(Players_:GetPlayers()) do
                if p.Name:lower() == nombre or p.DisplayName:lower() == nombre then return p end
            end
            for _, p in ipairs(Players_:GetPlayers()) do
                if p.Name:lower():sub(1, #nombre) == nombre or p.DisplayName:lower():sub(1, #nombre) == nombre then return p end
            end
        end
        D(crearToggle(Pg, "Blue Aura (necesitas ser murderer)", false, function(v)
            B.aura = v
            if v then
                task.spawn(function()
                    while B.aura do
                        local r = hrp()
                        if r then pegar(r.Position, nil) end
                        task.wait(0.5)
                    end
                end)
            end
        end))
        D(crearToggle(Pg, "Fake Murderer", false, function(v)
            B.fake = v
            if v then
                task.spawn(function()
                    while B.fake do
                        local p = B.fakeP
                        local r = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                        if r then pegar(r.Position, p) end
                        task.wait(0.5)
                    end
                end)
            end
        end))
        crearTexto("Fake murderer (jugador)", "nombre", function(t)
            local p = buscar(t)
            if p then B.fakeP = p notif("Fake murderer: " .. p.Name) else notif("No encontre a " .. t) end
        end)
        D(crearSlider(Pg, "Radio del aura (studs)", 5, 50, 10, function(v) B.studs = v end))
        crearTexto("Whitelist (jugador)", "nombre", function(t)
            local p = buscar(t)
            if p then B.wl[p.UserId] = true notif(p.Name .. " en whitelist") else notif("No encontre a " .. t) end
        end)
        D(crearBoton(Pg, "Limpiar whitelist", function() B.wl = {} notif("Whitelist limpia") end))
    end

    -- =====================================================
    Sec("MOVIMIENTO")
    do
        -- Auto Speedglitch
        local G = { on = false, lado = false, val = 0, aire = false, con = nil, con2 = nil }
        local function conectar()
            if G.con then G.con:Disconnect() G.con = nil end
            if G.con2 then G.con2:Disconnect() G.con2 = nil end
            if not G.on then return end
            local h = hum()
            if h then
                G.con2 = h.StateChanged:Connect(function(_, s)
                    G.aire = (s == Enum.HumanoidStateType.Jumping or s == Enum.HumanoidStateType.Freefall)
                end)
            end
            G.con = RS_.Stepped:Connect(function()
                local hh, r = hum(), hrp()
                if not hh or not r then return end
                local objetivo = 16 + G.val
                if G.aire then
                    if G.lado then
                        hh.WalkSpeed = (math.abs(hh.MoveDirection:Dot(r.CFrame.RightVector)) > 0.5) and objetivo or 16
                    else
                        hh.WalkSpeed = objetivo
                    end
                else
                    hh.WalkSpeed = 16
                end
            end)
        end
        D(crearToggle(Pg, "Auto Speedglitch", false, function(v)
            G.on = v
            conectar()
            if not v then local h = hum() if h then h.WalkSpeed = 16 end end
        end))
        LP.CharacterAdded:Connect(function() task.wait(0.5) conectar() end)
        D(crearToggle(Pg, "Auto SG solo de lado", false, function(v) G.lado = v end))
        D(crearSlider(Pg, "Velocidad Auto SG (0-255)", 0, 255, 0, function(v) G.val = v end))

        -- Wallhop
        local W = { on = false, flick = false, libre = true, con = nil }
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        D(crearToggle(Pg, "Wallhop", false, function(v)
            W.on = v
            if W.con then W.con:Disconnect() W.con = nil end
            if v then
                W.con = UIS_.JumpRequest:Connect(function()
                    if not W.on or not W.libre then return end
                    local ch, r = LP.Character, hrp()
                    if not ch or not r then return end
                    rp.FilterDescendantsInstances = { ch }
                    local hit = workspace:Raycast(r.Position, r.CFrame.LookVector * 2, rp)
                    if hit then
                        W.libre = false
                        local h = hum()
                        if h then
                            h:ChangeState(Enum.HumanoidStateType.Jumping)
                            if W.flick then r.CFrame = CFrame.lookAt(r.Position, r.Position + hit.Normal) end
                        end
                        task.delay(0.1, function() W.libre = true end)
                    end
                end)
            end
        end))
        D(crearToggle(Pg, "Wallhop con giro (flick)", false, function(v) W.flick = v end))

        -- Emote Noclip
        local E = { emotes = { ["Moonwalk"] = "79127989560307", ["Yungblud"] = "15610015346", ["Bouncy Twirl"] = "14353423348", ["Flex Walk"] = "15506506103" },
                    sel = "79127989560307", dur = 2, con = nil, token = 0 }
        local function noclipOff()
            if E.con then E.con:Disconnect() E.con = nil end
            local c = LP.Character
            if c then
                for _, p in ipairs(c:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = true end
                end
            end
        end
        local function noclipOn()
            if E.con then E.con:Disconnect() end
            E.con = RS_.Stepped:Connect(function()
                local c = LP.Character
                if not c then return end
                for _, p in ipairs(c:GetDescendants()) do
                    if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
                end
            end)
        end
        local function emoteNoclip()
            local h = hum()
            if not h or not E.sel then return end
            noclipOff()
            local ok, tr = pcall(function() return h:PlayEmoteAndGetAnimTrackById(E.sel) end)
            if not (ok and tr) then
                local a = Instance.new("Animation")
                a.AnimationId = "rbxassetid://" .. E.sel
                local t2 = h:LoadAnimation(a)
                t2:Play()
            end
            noclipOn()
            E.token = E.token + 1
            local mio = E.token
            task.delay(E.dur, function()
                if E.token == mio then noclipOff() end
            end)
        end
        D(crearSelector(Pg, "Emote para noclip", { "Moonwalk", "Yungblud", "Bouncy Twirl", "Flex Walk" }, function(o)
            E.sel = E.emotes[o]
        end, "Moonwalk"))
        crearTexto("Emote personalizado (ID)", "ID y Enter", function(t)
            local id = t:match("%d+")
            if id then E.sel = id notif("Emote: " .. id) end
        end)
        D(crearSlider(Pg, "Duracion noclip (seg)", 1, 15, 2, function(v) E.dur = v end))
        D(crearBoton(Pg, "Usar Emote Noclip", emoteNoclip))
        D(crearToggle(Pg, "Boton flotante EN", false, function(v)
            if v then crearBind("EN", "EN", emoteNoclip, function() return E.con ~= nil end, 0.45)
            else quitarBind("EN") end
        end))

        -- Botones de salto: Jump Boost y 360
        local J = { boost = false, spinNext = false, jp = nil }
        local function jumpBoost()
            local h = hum()
            if not h or J.boost then return end
            J.boost = true
            local uso, pow = h.UseJumpPower, h.JumpPower
            h.UseJumpPower = true
            h.JumpPower = 125
            h.Jump = true
            task.delay(0.25, function()
                if h and h.Parent then h.JumpPower = pow h.UseJumpPower = uso end
                J.boost = false
            end)
        end
        local girando = false
        local function girar()
            local r = hrp()
            if girando or not r then return end
            girando = true
            task.spawn(function()
                local pasos = 30
                for _ = 1, pasos do
                    local rr = hrp()
                    if not rr then break end
                    rr.CFrame = rr.CFrame * CFrame.Angles(0, math.rad(360) / pasos, 0)
                    task.wait(0.01)
                end
                girando = false
            end)
        end
        local function conectarSalto()
            local h = hum()
            if not h then return end
            h.StateChanged:Connect(function(_, s)
                if s == Enum.HumanoidStateType.Jumping and J.spinNext then
                    J.spinNext = false
                    girar()
                end
            end)
        end
        conectarSalto()
        LP.CharacterAdded:Connect(function() task.wait(0.5) conectarSalto() end)
        D(crearToggle(Pg, "Boton flotante Jump Boost", false, function(v)
            if v then crearBind("JB", "JUMP", jumpBoost, function() return J.boost end, 0.35)
            else quitarBind("JB") end
        end))
        D(crearToggle(Pg, "Boton flotante 360 Jump", false, function(v)
            if v then crearBind("J360", "360", function() J.spinNext = true end, function() return J.spinNext end, 0.25)
            else quitarBind("J360") end
        end))
        D(crearSlider(Pg, "Tamano botones flotantes", 30, 90, 44, function(v)
            BTN.size = v
            for _, b in pairs(BTN.lista) do b.Size = UDim2.fromOffset(v, v) end
        end))

        -- Tamano del boton de salto de Roblox
        local JS = { on = false, size = 100 }
        D(crearToggle(Pg, "Cambiar tamano del boton de salto", false, function(v) JS.on = v end))
        D(crearSlider(Pg, "Tamano boton de salto", 50, 125, 100, function(v) JS.size = v end))
        RS_.RenderStepped:Connect(function()
            if not JS.on or not UIS_.TouchEnabled then return end
            local pg = LP:FindFirstChild("PlayerGui")
            local tg = pg and pg:FindFirstChild("TouchGui")
            local jb = tg and tg:FindFirstChild("JumpButton", true)
            if jb and (jb:IsA("ImageButton") or jb:IsA("TextButton")) then
                local cam = workspace.CurrentCamera
                local mx = cam and math.min(cam.ViewportSize.X, cam.ViewportSize.Y) * 0.25 or 125
                local px = math.clamp(JS.size, 50, mx)
                if jb.AbsoluteSize.X ~= px then
                    jb.Size = UDim2.fromOffset(px, px)
                    jb.Position = UDim2.new(1, -px - 20, 1, -px - 20)
                end
            end
        end)
    end

    -- =====================================================
    Sec("TROLL Y UTILIDAD")
    do
        -- Sign Spam
        local SS = { spam = false, th = nil, auto = false, con = nil }
        local function buscarSign()
            for _, cont in ipairs({ LP:FindFirstChild("Backpack"), LP.Character }) do
                if cont then
                    for _, t in ipairs(cont:GetChildren()) do
                        if t:IsA("Tool") and t.Name:lower():find("sign") then return t, cont end
                    end
                end
            end
        end
        local function parar()
            SS.spam = false
            if SS.th then pcall(task.cancel, SS.th) SS.th = nil end
            local h = hum()
            if h then h:UnequipTools() end
        end
        local function empezar()
            parar()
            SS.spam = true
            SS.th = task.spawn(function()
                while SS.spam do
                    local h = hum()
                    if h then
                        local t, cont = buscarSign()
                        if t then
                            if cont == LP.Backpack then h:EquipTool(t) end
                            task.wait(0.05)
                            h:UnequipTools()
                            task.wait(0.05)
                        else
                            task.wait(0.5)
                        end
                    else
                        task.wait(0.1)
                    end
                end
            end)
        end
        local function pedirGG()
            local r = remoto("Remotes", "Extras", "ReplicateToy")
            if r then pcall(function() r:InvokeServer("GGSign") end) end
        end
        D(crearToggle(Pg, "Auto conseguir GG Sign", false, function(v)
            SS.auto = v
            if SS.con then SS.con:Disconnect() SS.con = nil end
            if v then
                pedirGG()
                SS.con = LP.CharacterAdded:Connect(function()
                    task.wait(1)
                    if SS.auto then pedirGG() end
                end)
            end
        end))
        D(crearToggle(Pg, "Sign Spam", false, function(v) if v then empezar() else parar() end end))
        D(crearToggle(Pg, "Boton flotante SS", false, function(v)
            if v then crearBind("SS", "SS", function() if SS.spam then parar() else empezar() end end, function() return SS.spam end, 0.55)
            else quitarBind("SS") end
        end))

        -- Map Voter
        local V = { n = 12, activo = false }
        local function votarMapa()
            local r = hrp()
            if not r or V.activo then return end
            local guardada = r.Position
            V.activo = true
            local con
            con = LP.CharacterAdded:Connect(function(ch)
                local rr = ch:WaitForChild("HumanoidRootPart", 5)
                if rr and V.activo then rr.CFrame = CFrame.new(guardada) end
            end)
            notif("Votando mapa: " .. V.n .. " reapariciones")
            task.spawn(function()
                local cuenta = 0
                while cuenta < V.n and V.activo do
                    local h = hum()
                    if h then h.Health = 0 cuenta = cuenta + 1 end
                    task.wait(0.3)
                end
                task.wait(0.8)
                V.activo = false
                con:Disconnect()
                notif("Votos completados: " .. cuenta)
            end)
        end
        D(crearSlider(Pg, "Cantidad de votos", 1, 20, 12, function(v) V.n = v end))
        D(crearBoton(Pg, "Votar mapa", votarMapa))
        D(crearToggle(Pg, "Boton flotante VM", false, function(v)
            if v then crearBind("VM", "VM", votarMapa, function() return V.activo end, 0.65)
            else quitarBind("VM") end
        end))
    end

    -- =====================================================
    Sec("VISUAL")
    do
        -- RTX
        local X = { fx = {}, orig = nil }
        D(crearToggle(Pg, "RTX", false, function(v)
            for _, o in pairs(X.fx) do pcall(function() o:Destroy() end) end
            X.fx = {}
            if v then
                X.orig = { Brightness = Lighting.Brightness, ExposureCompensation = Lighting.ExposureCompensation, ClockTime = Lighting.ClockTime }
                local function nuevo(clase, props)
                    local o = Instance.new(clase)
                    for k, val in pairs(props) do o[k] = val end
                    o.Parent = Lighting
                    table.insert(X.fx, o)
                end
                nuevo("Sky", {
                    SkyboxBk = "http://www.roblox.com/asset/?id=144933338", SkyboxDn = "http://www.roblox.com/asset/?id=144931530",
                    SkyboxFt = "http://www.roblox.com/asset/?id=144933262", SkyboxLf = "http://www.roblox.com/asset/?id=144933244",
                    SkyboxRt = "http://www.roblox.com/asset/?id=144933299", SkyboxUp = "http://www.roblox.com/asset/?id=144931564",
                    StarCount = 5000, SunAngularSize = 5,
                })
                nuevo("BloomEffect", { Intensity = 0.3, Size = 10, Threshold = 0.8 })
                nuevo("BlurEffect", { Size = 5 })
                nuevo("ColorCorrectionEffect", { Brightness = 0, Contrast = 0.1, Saturation = 0.25, TintColor = Color3.new(1, 1, 1) })
                nuevo("SunRaysEffect", { Intensity = 0.1, Spread = 0.8 })
                Lighting.Brightness = 2.25
                Lighting.ExposureCompensation = 0.1
                Lighting.ClockTime = 17.55
            elseif X.orig then
                Lighting.Brightness = X.orig.Brightness
                Lighting.ExposureCompensation = X.orig.ExposureCompensation
                Lighting.ClockTime = X.orig.ClockTime
                X.orig = nil
            end
        end))

        -- Skyboxes
local skyboxPresets = {
    ["Minecraft Sky"] = function()
        for _, obj in ipairs(Lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local sky = Instance.new("Sky")
        sky.SkyboxBk = "rbxassetid://8735166756"
        sky.SkyboxDn = "rbxassetid://8735166707"
        sky.SkyboxFt = "rbxassetid://8735231668"
        sky.SkyboxLf = "rbxassetid://8735166755"
        sky.SkyboxRt = "rbxassetid://8735166751"
        sky.SkyboxUp = "rbxassetid://8735166729"
        sky.SunTextureId = "rbxassetid://8735166708"
        sky.MoonTextureId = "rbxassetid://8735166687"
        sky.Parent = Lighting
        Lighting.Ambient = Color3.fromRGB(2, 125, 157)
        Lighting.Brightness = 3.133
        Lighting.OutdoorAmbient = Color3.fromRGB(9, 111, 157)
    end,

    ["Realistic Sky"] = function()
        for _, obj in ipairs(Lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local sky = Instance.new("Sky")
        sky.Name = "RealisticSky"
        sky.SkyboxBk = "rbxassetid://144933338"
        sky.SkyboxDn = "rbxassetid://144931530"
        sky.SkyboxFt = "rbxassetid://144933262"
        sky.SkyboxLf = "rbxassetid://144933244"
        sky.SkyboxRt = "rbxassetid://144933299"
        sky.SkyboxUp = "rbxassetid://144931564"
        sky.Parent = Lighting
        Lighting.Ambient = Color3.fromRGB(110, 157, 152)
        Lighting.Brightness = 3.133
        Lighting.OutdoorAmbient = Color3.fromRGB(117, 157, 151)
    end,

    ["Purple Nighty Sky #1"] = function()
        for _, obj in ipairs(Lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local sky = Instance.new("Sky")
        sky.Name = "NebulaSky"
        sky.SkyboxBk = "rbxassetid://159454299"
        sky.SkyboxDn = "rbxassetid://159454296"
        sky.SkyboxFt = "rbxassetid://159454293"
        sky.SkyboxLf = "rbxassetid://159454286"
        sky.SkyboxRt = "rbxassetid://159454300"
        sky.SkyboxUp = "rbxassetid://159454288"
        sky.SunTextureId = ""
        sky.MoonTextureId = ""
        sky.Parent = Lighting
        Lighting.Ambient = Color3.fromRGB(87, 6, 105)
        Lighting.Brightness = -9
        Lighting.OutdoorAmbient = Color3.fromRGB(69, 0, 157)
    end,

    ["Purple Nighty Sky #2"] = function()
        for _, obj in ipairs(Lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local sky = Instance.new("Sky")
        sky.SkyboxBk = "rbxassetid://14543264135"
        sky.SkyboxDn = "rbxassetid://14543358958"
        sky.SkyboxFt = "rbxassetid://14543257810"
        sky.SkyboxLf = "rbxassetid://14543275895"
        sky.SkyboxRt = "rbxassetid://14543280890"
        sky.SkyboxUp = "rbxassetid://14543371676"
        sky.SunTextureId = ""
        sky.MoonTextureId = ""
        sky.Parent = Lighting
        Lighting.Ambient = Color3.fromRGB(124, 1, 205)
        Lighting.Brightness = 0.23
        Lighting.OutdoorAmbient = Color3.fromRGB(95, 0, 182)
    end,

    ["Sunset"] = function()
        for _, obj in ipairs(Lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local sky = Instance.new("Sky")
        sky.SkyboxBk = "rbxassetid://15502525195"
        sky.SkyboxDn = "rbxassetid://15502522797"
        sky.SkyboxFt = "rbxassetid://15502524520"
        sky.SkyboxLf = "rbxassetid://15502522129"
        sky.SkyboxRt = "rbxassetid://15502523711"
        sky.SkyboxUp = "rbxassetid://15502526102"
        sky.Parent = Lighting
        Lighting.Ambient = Color3.fromRGB(233, 191, 12)
        Lighting.Brightness = 1.7
        Lighting.OutdoorAmbient = Color3.fromRGB(210, 104, 0)
    end,

["Nighty Sky"] = function()
        for _, obj in pairs(Lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local sky = Instance.new("Sky"); sky.Name = "CustomSky"
        sky.SkyboxBk = "rbxassetid://168387023"
        sky.SkyboxDn = "rbxassetid://168387089"
        sky.SkyboxFt = "rbxassetid://168387054"
        sky.SkyboxLf = "rbxassetid://168534432"
        sky.SkyboxRt = "rbxassetid://168387190"
        sky.SkyboxUp = "rbxassetid://168387135"
        sky.Parent = Lighting
        Lighting.Ambient = Color3.new(0,0,0)
        Lighting.Brightness = 0.3
        Lighting.ClockTime = 14.5
        Lighting.ColorShift_Bottom = Color3.new(0,0,0)
        Lighting.ColorShift_Top = Color3.new(0,0,0)
        Lighting.OutdoorAmbient = Color3.new(0,0,0)
        Lighting.ShadowColor = Color3.new(0,0,0)
        Lighting.ShadowSoftness = 0.2
        Lighting.TimeOfDay = "14:30:00"
        Lighting.Technology = Enum.Technology.Future
    end,

    ["Sunset Sky"] = function()
        for _, obj in ipairs(Lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local sky = Instance.new("Sky")
        sky.SkyboxBk = "rbxassetid://458016711"
        sky.SkyboxDn = "rbxassetid://458016826"
        sky.SkyboxFt = "rbxassetid://458016532"
        sky.SkyboxLf = "rbxassetid://458016655"
        sky.SkyboxRt = "rbxassetid://458016782"
        sky.SkyboxUp = "rbxassetid://458016792"
        sky.Parent = Lighting
        Lighting.Ambient = Color3.fromRGB(255,114,0)
        Lighting.Brightness = 2
        Lighting.ClockTime = 14.5
        Lighting.OutdoorAmbient = Color3.fromRGB(246,105,53)
        Lighting.ShadowColor = Color3.fromRGB(160,105,45)
        Lighting.ShadowSoftness = 0.2
    end,

    ["Night Fog"] = function()
        for _, obj in ipairs(Lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local sky = Instance.new("Sky")
        sky.SkyboxBk = "rbxassetid://1370717244"
        sky.SkyboxDn = "rbxassetid://1370717336"
        sky.SkyboxFt = "rbxassetid://1370717438"
        sky.SkyboxLf = "rbxassetid://1370717567"
        sky.SkyboxRt = "rbxassetid://1370717698"
        sky.SkyboxUp = "rbxassetid://1370717782"
        sky.Parent = Lighting
        Lighting.Ambient = Color3.fromRGB(19,47,98)
        Lighting.Brightness = 0.2
        Lighting.ClockTime = 14.5
        Lighting.OutdoorAmbient = Color3.fromRGB(17,82,115)
        Lighting.ShadowColor = Color3.fromRGB(2,16,51)
        Lighting.ShadowSoftness = 0.2
    end,

    ["Blood Moon"] = function()
        for _, obj in ipairs(Lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local sky = Instance.new("Sky")
        sky.SkyboxBk = "rbxassetid://401664839"
        sky.SkyboxDn = "rbxassetid://401664862"
        sky.SkyboxFt = "rbxassetid://401664960"
        sky.SkyboxLf = "rbxassetid://401664881"
        sky.SkyboxRt = "rbxassetid://401664901"
        sky.SkyboxUp = "rbxassetid://401664936"
        sky.Parent = Lighting
        Lighting.Ambient = Color3.fromRGB(207,71,6)
        Lighting.Brightness = 1
        Lighting.OutdoorAmbient = Color3.fromRGB(187,2,2)
        Lighting.ShadowColor = Color3.fromRGB(82,0,0)
        Lighting.ShadowSoftness = 0.2
    end,

    ["Spongebob Sky"] = function()
        for _, obj in ipairs(Lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local sky = Instance.new("Sky")
        sky.SkyboxBk = "rbxassetid://15962101128"
        sky.SkyboxDn = "rbxassetid://15970246218"
        sky.SkyboxFt = "rbxassetid://15962101128"
        sky.SkyboxLf = "rbxassetid://15962101128"
        sky.SkyboxRt = "rbxassetid://15962101128"
        sky.SkyboxUp = "rbxassetid://15962901054"
        sky.Parent = Lighting
        Lighting.Ambient = Color3.fromRGB(19,171,207)
        Lighting.Brightness = 2
        Lighting.OutdoorAmbient = Color3.fromRGB(11,188,178)
        Lighting.ShadowColor = Color3.fromRGB(5,82,72)
    end,

    ["Pink Blossom"] = function()
        for _, obj in ipairs(Lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local sky = Instance.new("Sky")
        sky.SkyboxBk = "rbxassetid://271042516"
        sky.SkyboxDn = "rbxassetid://271077243"
        sky.SkyboxFt = "rbxassetid://271042556"
        sky.SkyboxLf = "rbxassetid://271042310"
        sky.SkyboxRt = "rbxassetid://271042467"
        sky.SkyboxUp = "rbxassetid://271077958"
        sky.Parent = Lighting
        Lighting.Ambient = Color3.fromRGB(222,186,255)
        Lighting.Brightness = 3.135
        Lighting.OutdoorAmbient = Color3.fromRGB(231,216,255)
        Lighting.ShadowColor = Color3.fromRGB(163,137,184)
    end,

    ["Purple Sunset"] = function()
        for _, obj in ipairs(Lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local sky = Instance.new("Sky")
        sky.SkyboxBk = "rbxassetid://264908339"
        sky.SkyboxDn = "rbxassetid://264907909"
        sky.SkyboxFt = "rbxassetid://264909420"
        sky.SkyboxLf = "rbxassetid://264909758"
        sky.SkyboxRt = "rbxassetid://264908886"
        sky.SkyboxUp = "rbxassetid://264907379"
        sky.Parent = Lighting
        Lighting.Ambient = Color3.fromRGB(63,21,176)
        Lighting.Brightness = 1
        Lighting.ClockTime = 14.5
        Lighting.OutdoorAmbient = Color3.fromRGB(57,29,125)
        Lighting.ShadowColor = Color3.fromRGB(14,4,39)
        Lighting.ShadowSoftness = 0.2
    end,

    ["Half-Life 2 Sky"] = function()
        for _, obj in ipairs(Lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local sky = Instance.new("Sky")
        sky.SkyboxBk = "rbxassetid://9000922368"
        sky.SkyboxDn = "rbxassetid://9000922033"
        sky.SkyboxFt = "rbxassetid://9000921543"
        sky.SkyboxLf = "rbxassetid://9000920853"
        sky.SkyboxRt = "rbxassetid://9000920563"
        sky.SkyboxUp = "rbxassetid://9000920353"
        sky.Parent = Lighting
        Lighting.Ambient = Color3.fromRGB(169,177,133)
        Lighting.Brightness = 1.299
        Lighting.OutdoorAmbient = Color3.fromRGB(116,126,98)
        Lighting.ShadowColor = Color3.fromRGB(37,40,29)
    end,

    ["Void Sky"] = function()
        for _, obj in ipairs(Lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local sky = Instance.new("Sky")
        sky.SkyboxBk = "rbxassetid://16262356578"
        sky.SkyboxDn = "rbxassetid://16262358026"
        sky.SkyboxFt = "rbxassetid://16262360469"
        sky.SkyboxLf = "rbxassetid://16262362003"
        sky.SkyboxRt = "rbxassetid://16262363873"
        sky.SkyboxUp = "rbxassetid://16262366016"
        sky.Parent = Lighting
        Lighting.Ambient = Color3.fromRGB(99,12,177)
        Lighting.Brightness = 1.7
        Lighting.ClockTime = 14.5
        Lighting.OutdoorAmbient = Color3.fromRGB(83,49,139)
        Lighting.ShadowColor = Color3.fromRGB(48,18,73)
    end,

    ["Purple Night"] = function()
        for _, obj in ipairs(Lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local sky = Instance.new("Sky")
        sky.SkyboxBk = "rbxassetid://5084575798"
        sky.SkyboxDn = "rbxassetid://5084575916"
        sky.SkyboxFt = "rbxassetid://5103949679"
        sky.SkyboxLf = "rbxassetid://5103948542"
        sky.SkyboxRt = "rbxassetid://5103948784"
        sky.SkyboxUp = "rbxassetid://5084576400"
        sky.Parent = Lighting
        Lighting.Ambient = Color3.fromRGB(99,12,177)
        Lighting.Brightness = 1.7
        Lighting.ClockTime = 14.5
        Lighting.OutdoorAmbient = Color3.fromRGB(83,49,139)
        Lighting.ShadowColor = Color3.fromRGB(48,18,73)
    end,

    ["Pink Sky"] = function()
        for _, obj in ipairs(Lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local sky = Instance.new("Sky")
        sky.SkyboxBk = "rbxassetid://271042516"
        sky.SkyboxDn = "rbxassetid://271077243"
        sky.SkyboxFt = "rbxassetid://271042556"
        sky.SkyboxLf = "rbxassetid://271042310"
        sky.SkyboxRt = "rbxassetid://271042467"
        sky.SkyboxUp = "rbxassetid://271077958"
        sky.Parent = Lighting
        Lighting.Ambient = Color3.fromRGB(177,112,170)
        Lighting.Brightness = 1.7
        Lighting.OutdoorAmbient = Color3.fromRGB(135,102,140)
        Lighting.ShadowColor = Color3.fromRGB(73,1,68)
    end,

    ["Realistic Moon"] = function()
        for _, obj in ipairs(Lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local sky = Instance.new("Sky")
        sky.SkyboxBk = "rbxassetid://2670643994"
        sky.SkyboxDn = "rbxassetid://2670643365"
        sky.SkyboxFt = "rbxassetid://2670643214"
        sky.SkyboxLf = "rbxassetid://2670643070"
        sky.SkyboxRt = "rbxassetid://2670644173"
        sky.SkyboxUp = "rbxassetid://2670644331"
        sky.Parent = Lighting
        Lighting.Ambient = Color3.fromRGB(34,39,61)
        Lighting.Brightness = 0.5
        Lighting.OutdoorAmbient = Color3.fromRGB(73,76,100)
        Lighting.ShadowColor = Color3.fromRGB(32,33,43)
        Lighting.ShadowSoftness = 0.2
    end,
}
        local nombres = {}
        for k in pairs(skyboxPresets) do table.insert(nombres, k) end
        table.sort(nombres)
        local SK = { sel = nombres[1], guardado = nil }
        D(crearSelector(Pg, "Skybox", nombres, function(o) SK.sel = o end, nombres[1]))
        D(crearBoton(Pg, "Aplicar skybox", function()
            if not SK.guardado then
                SK.guardado = { sky = Lighting:FindFirstChildOfClass("Sky") and Lighting:FindFirstChildOfClass("Sky"):Clone(),
                    Ambient = Lighting.Ambient, Brightness = Lighting.Brightness, OutdoorAmbient = Lighting.OutdoorAmbient,
                    ShadowColor = Lighting.ShadowColor, ShadowSoftness = Lighting.ShadowSoftness, ClockTime = Lighting.ClockTime }
            end
            local f = skyboxPresets[SK.sel]
            if f then pcall(f) notif("Skybox: " .. SK.sel) end
        end))
        D(crearBoton(Pg, "Restaurar cielo original", function()
            local g = SK.guardado
            if not g then return end
            for _, o in ipairs(Lighting:GetChildren()) do if o:IsA("Sky") then o:Destroy() end end
            if g.sky then g.sky.Parent = Lighting end
            Lighting.Ambient, Lighting.Brightness, Lighting.OutdoorAmbient = g.Ambient, g.Brightness, g.OutdoorAmbient
            Lighting.ShadowColor, Lighting.ShadowSoftness, Lighting.ClockTime = g.ShadowColor, g.ShadowSoftness, g.ClockTime
            SK.guardado = nil
        end))

        -- Motion Blur
        local MB = { on = false, fuerza = 8, suav = 6, ult = nil }
        local blur = Instance.new("BlurEffect")
        blur.Name = "UZMotionBlur"; blur.Size = 0; blur.Parent = Lighting
        D(crearToggle(Pg, "Motion Blur", false, function(v)
            MB.on = v
            if not v then blur.Size = 0 end
        end))
        D(crearSlider(Pg, "Fuerza del blur", 1, 20, 8, function(v) MB.fuerza = v end))
        D(crearSlider(Pg, "Suavidad del blur", 1, 15, 6, function(v) MB.suav = v end))
        RS_.RenderStepped:Connect(function(dt)
            if not MB.on then return end
            local cam = workspace.CurrentCamera
            if not cam then return end
            local look = cam.CFrame.LookVector
            if MB.ult then
                local d = (look - MB.ult).Magnitude
                local objetivo = d > 0.03 and math.min(d * 60, MB.fuerza) or 0
                blur.Size = blur.Size + (objetivo - blur.Size) * math.min(1, dt * MB.suav)
            end
            MB.ult = look
        end)

        -- Camera Stretch
        local CS = { on = false, f = 0.8 }
        D(crearToggle(Pg, "Camera Stretch", false, function(v) CS.on = v end))
        D(crearSlider(Pg, "Estiramiento (50-100)", 50, 100, 80, function(v) CS.f = v / 100 end))
        pcall(function() RS_:UnbindFromRenderStep("UZCamStretch") end)
        RS_:BindToRenderStep("UZCamStretch", Enum.RenderPriority.Camera.Value + 1, function()
            if not CS.on then return end
            local cam = workspace.CurrentCamera
            if cam then cam.CFrame = cam.CFrame * CFrame.new(0, 0, 0, 1, 0, 0, 0, CS.f, 0, 0, 0, 1) end
        end)

    end

    -- =====================================================
    Sec("OVERLAY (FPS / PING / JUGADORES)")
    do
        local OV = { on = false, fps = false, ping = false, pl = false, esc = 50 }
        local fr = Instance.new("Frame")
        fr.Position = UDim2.new(0, 10, 0, 10)
        fr.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
        fr.BackgroundTransparency = 0.3
        fr.BorderSizePixel = 0
        fr.Active = true
        fr.Draggable = true
        fr.Visible = false
        fr.ZIndex = 997
        fr.Parent = gui
        local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 8); fc.Parent = fr
        local function lbl(n)
            local l = Instance.new("TextLabel")
            l.BackgroundTransparency = 1
            l.Font = Enum.Font.GothamBold
            l.TextScaled = true
            l.TextColor3 = Color3.new(1, 1, 1)
            l.Text = n
            l.Visible = false
            l.ZIndex = 998
            l.Parent = fr
            return l
        end
        local lf, lp, lj = lbl("FPS: 0"), lbl("Ping: 0 ms"), lbl("Jugadores: 0")
        local function layout()
            local k = OV.esc / 50
            local y = 0
            for _, par in ipairs({ { lf, OV.fps }, { lp, OV.ping }, { lj, OV.pl } }) do
                local l, v = par[1], par[2]
                l.Visible = v
                if v then
                    l.Position = UDim2.fromOffset(0, y)
                    l.Size = UDim2.new(1, 0, 0, 20 * k)
                    y = y + 20 * k
                end
            end
            fr.Size = UDim2.fromOffset(120 * k, math.max(y, 1))
            fr.Visible = OV.on and y > 0
        end
        D(crearToggle(Pg, "Mostrar overlay", false, function(v) OV.on = v layout() end))
        D(crearToggle(Pg, "Mostrar FPS", false, function(v) OV.fps = v layout() end))
        D(crearToggle(Pg, "Mostrar ping", false, function(v) OV.ping = v layout() end))
        D(crearToggle(Pg, "Mostrar jugadores en el server", false, function(v) OV.pl = v layout() end))
        D(crearSlider(Pg, "Escala del overlay", 10, 100, 50, function(v) OV.esc = v layout() end))
        local ultimo, cuenta = tick(), 0
        RS_.RenderStepped:Connect(function()
            if not OV.on then return end
            cuenta = cuenta + 1
            local ahora = tick()
            if ahora - ultimo >= 1 then
                local f = math.floor(cuenta / (ahora - ultimo))
                lf.Text = "FPS: " .. f
                lf.TextColor3 = f <= 30 and Color3.fromRGB(255, 70, 70) or (f <= 45 and Color3.fromRGB(255, 165, 0) or Color3.fromRGB(90, 255, 120))
                cuenta, ultimo = 0, ahora
                local ok, ms = pcall(function() return Stats_.Network.ServerStatsItem["Data Ping"]:GetValue() end)
                if ok and ms then
                    lp.Text = "Ping: " .. math.floor(ms) .. " ms"
                    lp.TextColor3 = ms >= 200 and Color3.fromRGB(255, 70, 70) or (ms >= 100 and Color3.fromRGB(255, 165, 0) or Color3.fromRGB(90, 255, 120))
                end
                lj.Text = "Jugadores: " .. #Players_:GetPlayers()
            end
        end)
    end
end)()

;(function()
    -- Port A: estelas, cuerpo, efecto dual, efecto de cuchillo, tintes de armas/herramientas, extras de pistola.
    -- Todo cosmetico y local. No toca disparos ni lanzamientos.
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local RepStorage = game:GetService("ReplicatedStorage")
    local LP = Players.LocalPlayer
    local D = _G.UZ_DIAMANTE
    local X = _G.UZ_PX

    local function aviso(m) pcall(function() if X and X.notif then X.notif(m) end end) end

    -- ---------------------------------------------------------------- utilidades
    local PAL = {
        Blanco = Color3.fromRGB(255, 255, 255), Negro = Color3.fromRGB(0, 0, 0), Rojo = Color3.fromRGB(255, 0, 0),
        Azul = Color3.fromRGB(0, 110, 255), Verde = Color3.fromRGB(0, 200, 70), Morado = Color3.fromRGB(128, 0, 200),
        Rosa = Color3.fromRGB(255, 105, 180), Naranja = Color3.fromRGB(255, 150, 0), Amarillo = Color3.fromRGB(255, 235, 0),
        Cyan = Color3.fromRGB(0, 255, 255), Dorado = Color3.fromRGB(255, 215, 0),
    }
    local NOMS = { "Blanco", "Negro", "Rojo", "Azul", "Verde", "Morado", "Rosa", "Naranja", "Amarillo", "Cyan", "Dorado", "Arcoiris" }
    local NOMS_FIJOS = { "Blanco", "Negro", "Rojo", "Azul", "Verde", "Morado", "Rosa", "Naranja", "Amarillo", "Cyan", "Dorado" }

    local function colorDe(nombre, vel)
        if nombre == "Arcoiris" then return Color3.fromHSV((os.clock() * (vel or 0.2)) % 1, 1, 1) end
        return PAL[nombre] or PAL.Blanco
    end

    local function miChar() return LP and LP.Character end
    local function miHRP()
        local c = miChar()
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    local function quitar(o) if o then pcall(function() o:Destroy() end) end end

    -- bucle compartido para arcoiris (una sola conexion)
    local LOOP = { fns = {}, conn = nil }
    local function loopAlta(id, fn)
        LOOP.fns[id] = fn
        if not LOOP.conn then
            LOOP.conn = RunService.Heartbeat:Connect(function(dt)
                for _, f in pairs(LOOP.fns) do pcall(f, dt) end
            end)
        end
    end
    local function loopBaja(id)
        LOOP.fns[id] = nil
        if next(LOOP.fns) == nil and LOOP.conn then
            LOOP.conn:Disconnect()
            LOOP.conn = nil
        end
    end

    -- ================================================================= ESTELA AVANZADA
    do
        _G.crearSeccion(Pg, "ESTELA AVANZADA")
        local T = { on = false, deg = false, c1 = "Cyan", c2 = "Morado", vida = 5, op = 1, tr = nil, a0 = nil, a1 = nil }

        local function alfa(v)
            v = math.clamp(tonumber(v) or 1, 1, 4)
            return 0.05 + ((v - 1) / 3) * 0.75
        end
        local function pintar()
            if not T.tr then return end
            pcall(function()
                T.tr.Lifetime = math.max(0.2, T.vida / 10)
                T.tr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, alfa(T.op)), NumberSequenceKeypoint.new(1, 1) })
                if T.deg then
                    T.tr.Color = ColorSequence.new(colorDe(T.c1), colorDe(T.c2))
                else
                    T.tr.Color = ColorSequence.new(colorDe(T.c1))
                end
            end)
        end
        local function quitarTodo()
            quitar(T.tr) quitar(T.a0) quitar(T.a1)
            T.tr, T.a0, T.a1 = nil, nil, nil
            loopBaja("estelaA")
        end
        local function poner()
            quitarTodo()
            local hrp = miHRP()
            local ch = miChar()
            if not hrp or not ch then return end
            pcall(function()
                local a0 = Instance.new("Attachment")
                a0.Name = "UZ_EstelaA0"
                a0.Position = Vector3.new(0, 2, 0)
                a0.Parent = hrp
                local a1 = Instance.new("Attachment")
                a1.Name = "UZ_EstelaA1"
                a1.Position = Vector3.new(0, -2, 0)
                a1.Parent = hrp
                local tr = Instance.new("Trail")
                tr.Name = "UZ_EstelaTrail"
                tr.Attachment0, tr.Attachment1 = a0, a1
                tr.LightEmission = 0.2
                tr.Parent = ch
                T.a0, T.a1, T.tr = a0, a1, tr
            end)
            pintar()
            if T.c1 == "Arcoiris" or T.c2 == "Arcoiris" then loopAlta("estelaA", pintar) end
        end
        local function ajustarLoop()
            if T.on and (T.c1 == "Arcoiris" or (T.deg and T.c2 == "Arcoiris")) then loopAlta("estelaA", pintar) else loopBaja("estelaA") end
        end

        D(crearToggle(Pg, "Estela avanzada", false, function(v)
            T.on = v
            if v then poner() else quitarTodo() end
        end))
        D(crearToggle(Pg, "Estela con degradado", false, function(v) T.deg = v pintar() ajustarLoop() end))
        D(crearSelector(Pg, "Color de estela 1", NOMS, function(o) T.c1 = o pintar() ajustarLoop() end, "Cyan"))
        D(crearSelector(Pg, "Color de estela 2", NOMS_FIJOS, function(o) T.c2 = o pintar() ajustarLoop() end, "Morado"))
        D(crearSlider(Pg, "Duracion de estela (decimas)", 2, 30, 5, function(v) T.vida = v pintar() end))
        D(crearSlider(Pg, "Transparencia de estela", 1, 4, 1, function(v) T.op = math.floor(v + 0.5) pintar() end))
        LP.CharacterAdded:Connect(function()
            if T.on then task.delay(1, function() if T.on then poner() end end) end
        end)
    end

    -- ================================================================= CUERPO (ForceField + estela de cuerpo)
    do
        _G.crearSeccion(Pg, "CUERPO (SOLO LO VES TU)")
        local FF = { on = false, col = "Cyan", orig = setmetatable({}, { __mode = "k" }) }
        local function ffAplicar()
            local ch = miChar()
            if not ch then return end
            local c = colorDe(FF.col)
            for _, p in ipairs(ch:GetDescendants()) do
                if p:IsA("BasePart") then
                    pcall(function()
                        if not FF.orig[p] then FF.orig[p] = { m = p.Material, c = p.Color } end
                        p.Material = Enum.Material.ForceField
                        p.Color = c
                    end)
                end
            end
        end
        local function ffQuitar()
            loopBaja("cuerpoFF")
            for p, o in pairs(FF.orig) do
                pcall(function() p.Material = o.m p.Color = o.c end)
                FF.orig[p] = nil
            end
        end
        local function ffLoop()
            if FF.on and FF.col == "Arcoiris" then loopAlta("cuerpoFF", ffAplicar) else loopBaja("cuerpoFF") end
        end
        D(crearToggle(Pg, "Cuerpo ForceField", false, function(v)
            FF.on = v
            if v then ffAplicar() ffLoop() else ffQuitar() end
        end))
        D(crearSelector(Pg, "Color del ForceField", NOMS, function(o)
            FF.col = o
            if FF.on then ffAplicar() ffLoop() end
        end, "Cyan"))

        local CT = { on = false, col = "Cyan", vida = 5, op = 0 }
        local function ctColor() return colorDe(CT.col) end
        local function ctOp() return math.clamp((tonumber(CT.op) or 0) / 4, 0, 0.75) end
        local function ctLimpiar()
            local ch = miChar()
            if not ch then return end
            for _, o in ipairs(ch:GetDescendants()) do
                if o.Name == "UZ_CTrail" or o.Name == "UZ_CPunta1" or o.Name == "UZ_CPunta2" then quitar(o) end
            end
        end
        local function ctActualizar()
            local ch = miChar()
            if not ch then return end
            local c, t = ctColor(), ctOp()
            for _, o in ipairs(ch:GetDescendants()) do
                if o.Name == "UZ_CTrail" and o:IsA("Trail") then
                    pcall(function()
                        o.Color = ColorSequence.new(c)
                        o.Transparency = NumberSequence.new(t)
                        o.Lifetime = math.max(0.2, CT.vida / 10)
                    end)
                end
            end
        end
        local function ctPoner()
            ctLimpiar()
            local ch, hrp = miChar(), miHRP()
            if not ch or not hrp then return end
            for _, p in ipairs(ch:GetChildren()) do
                if p:IsA("BasePart") and p ~= hrp then
                    pcall(function()
                        local a0 = Instance.new("Attachment")
                        a0.Name = "UZ_CPunta1"
                        a0.Parent = p
                        local a1 = Instance.new("Attachment")
                        a1.Name = "UZ_CPunta2"
                        a1.Parent = hrp
                        local tr = Instance.new("Trail")
                        tr.Name = "UZ_CTrail"
                        tr.Texture = "rbxassetid://1390780157"
                        tr.Attachment0, tr.Attachment1 = a0, a1
                        tr.Parent = p
                    end)
                end
            end
            ctActualizar()
        end
        local function ctLoop()
            if CT.on and CT.col == "Arcoiris" then loopAlta("cuerpoCT", ctActualizar) else loopBaja("cuerpoCT") end
        end
        D(crearToggle(Pg, "Estela de cuerpo", false, function(v)
            CT.on = v
            if v then ctPoner() ctLoop() else ctLimpiar() loopBaja("cuerpoCT") end
        end))
        D(crearSelector(Pg, "Color estela de cuerpo", NOMS, function(o)
            CT.col = o
            if CT.on then ctActualizar() ctLoop() end
        end, "Cyan"))
        D(crearSlider(Pg, "Duracion estela de cuerpo (decimas)", 2, 30, 5, function(v) CT.vida = v if CT.on then ctActualizar() end end))
        D(crearSlider(Pg, "Transparencia estela de cuerpo", 0, 3, 0, function(v) CT.op = v if CT.on then ctActualizar() end end))

        LP.CharacterAdded:Connect(function()
            task.delay(1.5, function()
                if FF.on then ffAplicar() end
                if CT.on then ctPoner() end
            end)
        end)
    end

    -- ================================================================= EFECTO DUAL
    do
        _G.crearSeccion(Pg, "EFECTO DUAL")
        local LISTA = { "Vampiric2024", "SynthEffect2025", "Sunbeams2024", "Snowstorm2024", "Retro2025", "Radioactive", "Musical",
            "Heatwave2025", "Heartify", "Gifts2024", "Ghosts2024", "Ghostify", "FlamingoEffect2025", "Burn", "Cursed2024", "Coal2025",
            "Starry2024", "Bats2024", "Aquatic2025", "Treats2025", "Confetti2025", "Bokeh2025", "Lights2025", "Jellyfish2024",
            "Hearts26", "XmasGlow2025", "Cats2025", "Carrots2025", "BlueFire", "Rainbows2025", "Nightsky2025", "Frost2025", "Elitify",
            "Electric", "Abduction2025", "SweetEffect26", "UFOs2025", "Strawberries26", "Snowballs2025", "Nightlife26", "Leaves2025" }
        local DU = { on = false, sel = "Electric", conn = nil, tok = 0 }
        local function parar()
            DU.tok += 1
            if DU.conn then pcall(function() DU.conn:Disconnect() end) DU.conn = nil end
        end
        local function enganchar()
            parar()
            if not DU.on then return end
            pcall(function()
                local rem = RepStorage:FindFirstChild("Remotes")
                local gp = rem and rem:FindFirstChild("Gameplay")
                local rs = gp and gp:FindFirstChild("RoleSelect")
                local inv = rem and rem:FindFirstChild("Inventory")
                local eq = inv and inv:FindFirstChild("Equip")
                if not rs or not eq then
                    aviso("Efecto dual: no se encontro el remoto del juego")
                    return
                end
                local mio = DU.tok
                DU.conn = rs.OnClientEvent:Connect(function(rol)
                    if not DU.on or rol ~= "Murderer" then return end
                    pcall(function() eq:FireServer("Dual", "Effects") end)
                    task.delay(15, function()
                        if DU.on and mio == DU.tok then pcall(function() eq:FireServer(DU.sel, "Effects") end) end
                    end)
                end)
            end)
        end
        D(crearSelector(Pg, "Segundo efecto", LISTA, function(o) DU.sel = o end, "Electric"))
        D(crearToggle(Pg, "Equipar efecto dual al ser asesino", false, function(v) DU.on = v enganchar() end))
    end

    -- ================================================================= EFECTO VISUAL DE CUCHILLO
    do
        _G.crearSeccion(Pg, "EFECTO DE CUCHILLO (SOLO LO VES TU)")
        local RAW = "Abduction2025|Abduction (2025);Aquatic2025|Aquatic (2025);Arctic2022|Arctic (2022);Aurora2021|Aurora (2021);Aurora2024|Aurora Lights (2024);Bats|Bats;Bats2020|Batswarm (2020);Bats2024|Bat Swarm (2024);Bitsplosion|Bitsplosion;Blizzard|Blizzard;Bloom2025|Bloom (2025);BlueFire|Blue Flaming Knife;Bokeh2025|Bokeh (2025);Bubbly26|Bubbly (2026);Burn|Flaming Knife;Candies|Candies (2019);CandyCane|Candy Cane;CandyEffect2022|Candies (2022);CandyEffect2023|Candies (2023);Carrots2025|Carrots (2025);Cats2025|Cat Eyes (2025);Chilly2022|Chilly (2022);Coal2025|Coal (2025);CommonOrnamentEffect|Common Ornament (2018);Confetti2025|Confetti (2025);Cursed2024|Cursed (2024);Darkfire|Darkfire;Darkswirl|Darkswirl (2023);Doge|Doge;EasterGlow2023|Easter Glow (2023);Electric|Electric Knife;Elitify|Elite-ify;Ethereal|Ethereal;Fireworks2023|Fireworks (2023);FlamingoEffect2025|Flamingo (2025);Floral2023|Floral (2023);Flowers2024|Flowers (2024);Flowerwood|Flowerwood;Frost2025|Frost (2025);FrostbiteEffect|Frostbite;Frostfire2020|Frostfire (2020);GearStorm|Gear Storm;Ghostify|Ghostify;Ghosts2020|Ghosts (2020);Ghosts2023|Ghosts (2023);Ghosts2024|Ghosts (2024);Gifts2024|Gifts (2024);GingerbreadEffect|Gingerbread;Glisten2024|Glisten (2024);Glowy2023|Glowy (2023);GreenFire|Green Flaming Knife;HallowsBlaze|Hallow's Blaze;Heartify|Heartify;Hearts26|Hearts (2026);Heatwave2025|Heatwave (2025);IceMagic|Ice Magic;Jellyfish2024|Jellyfish (2024);Jingle2020|Jingle (2020);Knifeception|Knifeception;Leaves2025|Leaves (2025);LegendaryOrnamentEffect|Legendary Ornament (2018);Lights2025|Lights (2025);Matrix2024|Matrix (2024);Minty2022|Minty (2022);Money|Monify;Musical|Musical;Nightlife26|Nightlife (2026);Nightsky2025|Nightsky (2025);NorthernLights|Northern Lights (2018);Petals|Petals;Phantom|Phantom;PhantomEffect2022|Ghostly (2022);PinkFire|Pink Flaming Knife;PlasmaEffect|Plasma;Poison|Poison;Pumpkin|Pumpkin;Pumpkin2022|Pumpkin (2022);Radioactive|Radioactive;Rainbow|Rainbow Fire;RainbowEffect|Rainbow;Rainbows2025|Rainbows (2025);RareOrnamentEffect|Rare Ornament (2018);Retro2025|Retro (2025);Snowballs2025|Snowballs (2025);Snowfall2020|Snowfall (2020);Snowflake2021|Snowflake (2021);Snowflakes|Snowflakes;Snowflakes2|Snowflakes 2017;Snowstorm2024|Snowy (2024);Snowstorm2025|Snowstorm (2025);Starry2021|Starry (2021);Starry2024|Celestial (2024);Stars2023|Stars (2023);StickersX2022|Stickers (2022);Strawberries26|Strawberries (2026);Sunbeams2024|Sunbeams (2024);SweetEffect26|Pixie Dust (2026);Swirls2023|Swirls (2023);SynthEffect2025|Synthwave (2025);Toxic2022|Toxic (2022);Traveler2023|Traveler's Flame (2023);Treats2025|Treats (2025);UFOs2025|UFOs (2025);UncommonOrnamentEffect|Uncommon Ornament (2018);Vampire2020|Vampire (2020);Vampiric2024|Vampiric (2024);VersusEffect2022|Versus (2022);VoidRbxEffect|Void;Water2023|Flow (2023);Wraith2024|Wraith (2024);Wraithfire|Wraithfire;Wrapper|Knife Wrapper;XenoEffect|Xeno (2025);XmasGlow2025|Christmas Glow (2025)"
        local ids, opciones, porEtq = {}, { "Ninguno" }, {}
        for id, etq in string.gmatch(RAW, "([^|;]+)|([^;]+)") do
            table.insert(ids, id)
            table.insert(opciones, etq)
            porEtq[etq] = id
        end

        local VIS = { ParticleEmitter = true, Trail = true, Beam = true, Fire = true, Smoke = true, Sparkles = true,
            PointLight = true, SpotLight = true, SurfaceLight = true }
        local MARCA = "UZ_EfectoCuchillo"
        local KE = { on = false, sel = nil, tpl = {}, est = {}, aviso = {}, conn = nil, t = 0 }

        local function esVisual(o) return VIS[o.ClassName] == true end

        local function buscarPlantilla(id)
            if KE.tpl[id] ~= nil then return KE.tpl[id] or nil end
            local hallada = nil
            pcall(function()
                for _, nombre in ipairs({ "Effects", "KnifeEffects", "WeaponEffects", "EffectModels", "KnifeFX" }) do
                    local cont = RepStorage:FindFirstChild(nombre, true)
                    if cont and not hallada then hallada = cont:FindFirstChild(id, true) end
                end
                if not hallada then hallada = RepStorage:FindFirstChild(id, true) end
            end)
            if hallada then
                local ok = false
                pcall(function()
                    ok = esVisual(hallada)
                    if not ok then
                        for _, d in ipairs(hallada:GetDescendants()) do
                            if esVisual(d) then ok = true break end
                        end
                    end
                end)
                if not ok then hallada = nil end
            end
            KE.tpl[id] = hallada or false
            return hallada
        end

        local function limpiar(tool)
            local s = KE.est[tool]
            if not s then return end
            KE.est[tool] = nil
            for _, o in ipairs(s.out) do quitar(o) end
            for o, v in pairs(s.nat) do pcall(function() o.Enabled = v end) end
        end
        local function limpiarTodo()
            for tool in pairs(KE.est) do limpiar(tool) end
        end

        local function clonar(fuente, mango)
            local out = {}
            local ok, clon = pcall(function() return fuente:Clone() end)
            if not ok or not clon then return nil end
            local function montar(o)
                if o:IsA("Attachment") then
                    local tiene = false
                    for _, d in ipairs(o:GetDescendants()) do
                        if esVisual(d) then d.Enabled = true tiene = true end
                    end
                    if tiene then
                        o:SetAttribute(MARCA, true)
                        o.Parent = mango
                        table.insert(out, o)
                    end
                elseif esVisual(o) then
                    o:SetAttribute(MARCA, true)
                    o.Enabled = true
                    o.Parent = mango
                    table.insert(out, o)
                else
                    for _, h in ipairs(o:GetChildren()) do montar(h) end
                end
            end
            pcall(montar, clon)
            pcall(function() clon:Destroy() end)
            if #out == 0 then return nil end
            return out
        end

        local function mangoDe(tool)
            local h = tool:FindFirstChild("Handle")
            if h and h:IsA("BasePart") then return h end
            return tool:FindFirstChildWhichIsA("BasePart", true)
        end

        local function actualizar()
            if not KE.on or not KE.sel then limpiarTodo() return end
            local ch = miChar()
            if not ch then limpiarTodo() return end
            local hum = ch:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health <= 0 then limpiarTodo() return end
            local objetivo = {}
            for _, t in ipairs(ch:GetChildren()) do
                if t:IsA("Tool") and t.Name == "Knife" then objetivo[t] = true end
            end
            for tool, s in pairs(KE.est) do
                if not objetivo[tool] or s.id ~= KE.sel or s.mango ~= mangoDe(tool) then limpiar(tool) end
                if KE.est[tool] then
                    for _, o in ipairs(s.out) do
                        if not o.Parent then limpiar(tool) break end
                    end
                end
            end
            for tool in pairs(objetivo) do
                local mango = mangoDe(tool)
                if mango and not KE.est[tool] then
                    local fuente = buscarPlantilla(KE.sel)
                    local out = fuente and clonar(fuente, mango)
                    if out then
                        local s = { id = KE.sel, mango = mango, out = out, nat = {} }
                        for _, o in ipairs(tool:GetDescendants()) do
                            if esVisual(o) and not o:GetAttribute(MARCA) then
                                pcall(function() s.nat[o] = o.Enabled o.Enabled = false end)
                            end
                        end
                        KE.est[tool] = s
                    elseif not KE.aviso[KE.sel] then
                        KE.aviso[KE.sel] = true
                        aviso("Ese efecto no esta disponible en este juego")
                    end
                end
            end
        end

        local function reiniciar()
            if KE.conn then KE.conn:Disconnect() KE.conn = nil end
            limpiarTodo()
            if not KE.on or not KE.sel then return end
            pcall(actualizar)
            KE.conn = RunService.Heartbeat:Connect(function(dt)
                KE.t += dt
                if KE.t >= 0.25 then KE.t = 0 pcall(actualizar) end
            end)
        end

        D(crearToggle(Pg, "Efecto visual de cuchillo", false, function(v) KE.on = v reiniciar() end))
        D(crearSelector(Pg, "Efecto del cuchillo", opciones, function(o)
            KE.sel = porEtq[o]
            reiniciar()
        end, "Ninguno"))
    end

    -- ================================================================= TINTES (cuchillo, pistola, otras herramientas)
    do
        local TINTES = {}
        local sub = { Cuchillo = "Cuchillo", Pistola = "Pistola", Otras = "Otras herramientas" }
        local function esArma(t)
            local n = t.Name:lower()
            return n == "knife" or n == "gun"
        end

        local function herramientas(filtro)
            local r = {}
            local function barrer(c)
                if not c then return end
                for _, t in ipairs(c:GetChildren()) do
                    if t:IsA("Tool") and filtro(t) then table.insert(r, t) end
                end
            end
            barrer(miChar())
            barrer(LP:FindFirstChildOfClass("Backpack"))
            return r
        end

        local function crearTinte(clave, etiqueta, filtro, enMundo)
            _G.crearSeccion(Pg, "COLOR: " .. string.upper(etiqueta))
            local S = { on = false, col = "Morado", arco = false, vel = 3, op = 5, hl = setmetatable({}, { __mode = "k" }), filtro = filtro, clave = clave }
            TINTES[clave] = S
            local NOMBRE = "UZ_Tinte_" .. clave
            local function alfa() return 0.05 + ((math.clamp(S.op, 1, 10) - 1) / 9) * 0.85 end
            local function color()
                if S.arco then return Color3.fromHSV((os.clock() * S.vel * 0.1) % 1, 1, 1) end
                return colorDe(S.col)
            end
            local function quitarUno(t)
                local h = S.hl[t]
                if h then quitar(h) S.hl[t] = nil end
                if t then
                    local v = t:FindFirstChild(NOMBRE)
                    if v then quitar(v) end
                end
            end
            local function poner(t)
                if not S.on or not t or not t:IsA("Tool") then return end
                pcall(function()
                    local h = S.hl[t]
                    if not h or not h.Parent then
                        h = Instance.new("Highlight")
                        h.Name = NOMBRE
                        h.Adornee = t
                        h.DepthMode = Enum.HighlightDepthMode.Occluded
                        h.OutlineTransparency = 1
                        h.Parent = enMundo and workspace or t
                        S.hl[t] = h
                    end
                    h.FillColor = color()
                    h.FillTransparency = alfa()
                end)
            end
            local function todo()
                local vistos = {}
                for _, t in ipairs(herramientas(S.filtro)) do vistos[t] = true poner(t) end
                for t in pairs(S.hl) do
                    if not vistos[t] then quitarUno(t) end
                end
            end
            S.todo = todo
            S.limpiar = function()
                loopBaja("tinte" .. clave)
                for t in pairs(S.hl) do quitarUno(t) end
                for _, t in ipairs(herramientas(S.filtro)) do quitarUno(t) end
            end
            S.loop = function()
                if S.on and S.arco then loopAlta("tinte" .. clave, todo) else loopBaja("tinte" .. clave) end
            end
            D(crearToggle(Pg, "Tinte de " .. string.lower(etiqueta), false, function(v)
                S.on = v
                if v then todo() S.loop() else S.limpiar() end
            end))
            D(crearSelector(Pg, "Color de " .. string.lower(etiqueta), NOMS_FIJOS, function(o) S.col = o if S.on then todo() end end, "Morado"))
            D(crearToggle(Pg, "Arcoiris en " .. string.lower(etiqueta), false, function(v) S.arco = v if S.on then todo() S.loop() end end))
            D(crearSlider(Pg, "Velocidad arcoiris " .. string.lower(etiqueta), 1, 10, 3, function(v) S.vel = v end))
            D(crearSlider(Pg, "Transparencia " .. string.lower(etiqueta), 1, 10, 5, function(v) S.op = v if S.on then todo() end end))
        end

        crearTinte("cuchillo", sub.Cuchillo, function(t) return t.Name:lower() == "knife" end, false)
        crearTinte("pistola", sub.Pistola, function(t) return t.Name:lower() == "gun" end, false)
        crearTinte("otras", sub.Otras, function(t) return not esArma(t) end, true)

        -- reaplicar cuando cambian las herramientas
        local function vigilar(c)
            if not c then return end
            local function cambio(o)
                if not o:IsA("Tool") then return end
                task.defer(function()
                    for _, S in pairs(TINTES) do
                        if S.on then pcall(S.todo) end
                    end
                end)
            end
            c.ChildAdded:Connect(cambio)
            c.ChildRemoved:Connect(cambio)
        end
        vigilar(LP:FindFirstChildOfClass("Backpack"))
        vigilar(miChar())
        LP.CharacterAdded:Connect(function(c) vigilar(c) end)
    end

    -- ================================================================= EXTRAS DE PISTOLA (solo cosmetico)
    do
        _G.crearSeccion(Pg, "PISTOLA EXTRA")
        local G = { sonido = false, ff = false, fuego = false, anim = false, colFF = "Morado", colFuego = "Morado",
            snd = nil, vistas = setmetatable({}, { __mode = "k" }), orig = setmetatable({}, { __mode = "k" }),
            silenciadas = setmetatable({}, { __mode = "k" }), animConn = nil, dropConn = nil }
        local SONIDO = "rbxassetid://7158356564"
        local BLOQ = { ["123606547020560"] = true, ["134826825394657"] = true, ["124281955370937"] = true, ["127786188145385"] = true }
        local NOM_FF = "UZ_DropFF"

        -- sonido al equipar / guardar
        local function sonar()
            local hrp = miHRP()
            if not hrp then return end
            if G.snd then quitar(G.snd) G.snd = nil end
            pcall(function()
                local s = Instance.new("Sound")
                s.SoundId = SONIDO
                s.Volume = 1
                s.Parent = hrp
                pcall(function() s.TimePosition = 0.3 end)
                s:Play()
                G.snd = s
                s.Ended:Once(function()
                    if G.snd == s then G.snd = nil end
                    quitar(s)
                end)
            end)
        end
        local function enganchar(t)
            if not t or not t:IsA("Tool") or t.Name ~= "Gun" or G.vistas[t] then return end
            G.vistas[t] = true
            t.Equipped:Connect(function() if G.sonido then sonar() end end)
            t.Unequipped:Connect(function() if G.sonido then sonar() end end)
        end
        local function barrer(c)
            if not c then return end
            for _, o in ipairs(c:GetChildren()) do enganchar(o) end
            c.ChildAdded:Connect(enganchar)
        end
        barrer(LP:FindFirstChildOfClass("Backpack"))
        barrer(miChar())
        LP.CharacterAdded:Connect(barrer)

        -- gun drop: esfera ForceField y color del fuego
        local function esDrop(o) return o.Name == "GunDrop" and o:IsA("BasePart") end
        local function ponerFF(d)
            if not G.ff or not esDrop(d) then return end
            pcall(function()
                local e = d:FindFirstChild(NOM_FF)
                if not e then
                    e = Instance.new("Part")
                    e.Name = NOM_FF
                    e.Shape = Enum.PartType.Ball
                    e.Size = Vector3.new(3.5, 3.5, 3.5)
                    e.Material = Enum.Material.ForceField
                    e.Transparency = 0.3
                    e.CanCollide = false e.CanTouch = false e.CanQuery = false e.CastShadow = false e.Massless = true
                    e.CFrame = d.CFrame
                    e.Parent = d
                    local w = Instance.new("WeldConstraint")
                    w.Part0 = d w.Part1 = e w.Parent = e
                end
                e.Color = colorDe(G.colFF)
            end)
        end
        local function ponerFuego(f)
            if not G.fuego or not f or not f:IsA("Fire") or not f.Parent or f.Parent.Name ~= "GunDrop" then return end
            pcall(function()
                if not G.orig[f] then G.orig[f] = { f.Color, f.SecondaryColor } end
                local c = colorDe(G.colFuego)
                f.Color = c
                f.SecondaryColor = c
            end)
        end
        local function recorrerDrops(fn)
            for _, o in ipairs(workspace:GetDescendants()) do fn(o) end
        end
        local function aplicarDrops()
            recorrerDrops(function(o)
                if esDrop(o) then ponerFF(o) elseif o:IsA("Fire") then ponerFuego(o) end
            end)
        end
        local function quitarFF()
            recorrerDrops(function(o)
                if esDrop(o) then
                    local e = o:FindFirstChild(NOM_FF)
                    if e then quitar(e) end
                end
            end)
        end
        local function restaurarFuego()
            for f, c in pairs(G.orig) do
                pcall(function() f.Color = c[1] f.SecondaryColor = c[2] end)
                G.orig[f] = nil
            end
        end
        local function vigilarDrops()
            if G.dropConn then G.dropConn:Disconnect() G.dropConn = nil end
            if not G.ff and not G.fuego then return end
            G.dropConn = workspace.DescendantAdded:Connect(function(o)
                if esDrop(o) then task.defer(function() ponerFF(o) end)
                elseif o:IsA("Fire") then task.defer(function() ponerFuego(o) end) end
            end)
            aplicarDrops()
        end

        -- silenciar animaciones de la pistola (solo peso local de animacion)
        local function restaurarAnim()
            for tr, w in pairs(G.silenciadas) do
                pcall(function()
                    if tr.IsPlaying and tr.WeightTarget == 0 then tr:AdjustWeight(w, 0.1) end
                end)
                G.silenciadas[tr] = nil
            end
        end
        local function vigilarAnim()
            if G.animConn then G.animConn:Disconnect() G.animConn = nil end
            restaurarAnim()
            if not G.anim then return end
            G.animConn = RunService.RenderStepped:Connect(function()
                local ch = miChar()
                local arma = ch and ch:FindFirstChild("Gun")
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                if not hum or not arma or not arma:IsA("Tool") then restaurarAnim() return end
                for _, tr in ipairs(hum:GetPlayingAnimationTracks()) do
                    local a = tr.Animation
                    local id = a and a.AnimationId and a.AnimationId:match("%d+")
                    if id and BLOQ[id] then
                        if G.silenciadas[tr] == nil then G.silenciadas[tr] = tr.WeightTarget end
                        if tr.WeightTarget ~= 0 then tr:AdjustWeight(0, 0) end
                    end
                end
            end)
        end

        D(crearToggle(Pg, "Sonido al equipar pistola", false, function(v)
            G.sonido = v
            if not v and G.snd then quitar(G.snd) G.snd = nil end
        end))
        D(crearToggle(Pg, "ForceField en pistola caida", false, function(v)
            G.ff = v
            if not v then quitarFF() end
            vigilarDrops()
        end))
        D(crearSelector(Pg, "Color del ForceField caido", NOMS_FIJOS, function(o)
            G.colFF = o
            if G.ff then aplicarDrops() end
        end, "Morado"))
        D(crearToggle(Pg, "Color del fuego en pistola caida", false, function(v)
            G.fuego = v
            if not v then restaurarFuego() end
            vigilarDrops()
        end))
        D(crearSelector(Pg, "Color del fuego caido", NOMS_FIJOS, function(o)
            G.colFuego = o
            if G.fuego then aplicarDrops() end
        end, "Morado"))
        D(crearToggle(Pg, "Quitar animaciones de pistola", false, function(v) G.anim = v vigilarAnim() end))
    end
end)()

-- Port B: Sombreros multiples, Animaciones FE, Fuentes de texto, Estadisticas visuales.
-- Solo cosmetico/local. No toca disparos ni lanzamientos.
;(function()
    local Players_ = game:GetService("Players")
    local LP = Players_.LocalPlayer
    local X = _G.UZ_PX or {}
    local function D(f) pcall(function() if _G.UZ_DIAMANTE then _G.UZ_DIAMANTE(f) end end) return f end
    local function Sec(t) pcall(_G.crearSeccion, Pg, t) end
    local function notif(m) pcall(function() if X.notif then X.notif(m) end end) end
    local function texto(titulo, ph, cb)
        if X.crearTexto then pcall(X.crearTexto, titulo, ph, cb) end
    end
    local function cfg(k, def)
        local v = CONFIG and CONFIG[k]
        if v == nil then return def end
        return v
    end
    local function guardar(k, v)
        pcall(function() CONFIG[k] = v guardarConfig() end)
    end
    local function buscar(vals, v, def)
        for _, n in ipairs(vals) do if n == v then return v end end
        return def
    end

    -- =====================================================
    -- SOMBREROS MULTIPLES (3 ranuras)
    -- =====================================================
    Sec("SOMBREROS MULTIPLES")
    do
        local nombres = { "Ninguno", "Dominus Astra", "Valkyrie", "Clockwork", "Extreme Headphones",
            "Fiery Horns", "Frozen Horns", "Poisoned Horns", "Personalizado" }
        local ids = { ["Dominus Astra"] = 162067148, ["Valkyrie"] = 1365767, ["Clockwork"] = 1235488,
            ["Extreme Headphones"] = 96079043, ["Fiery Horns"] = 215718515, ["Frozen Horns"] = 74891470,
            ["Poisoned Horns"] = 1744060292 }
        local H = { on = false, sel = {}, custom = {}, activo = {} }
        for i = 1, 3 do
            H.sel[i] = buscar(nombres, cfg("PBHatSlot" .. i, "Ninguno"), "Ninguno")
            H.custom[i] = tonumber(cfg("PBHatCustom" .. i, 0)) or 0
        end
        local function limpiar(i)
            if H.activo[i] then pcall(function() H.activo[i]:Destroy() end) H.activo[i] = nil end
        end
        local function buscarAtt(raiz, nombre)
            for _, d in ipairs(raiz:GetDescendants()) do
                if d:IsA("Attachment") and d.Name == nombre then return d end
            end
            return nil
        end
        local function poner(i)
            limpiar(i)
            if not H.on then return end
            local id = (H.sel[i] == "Personalizado") and H.custom[i] or (ids[H.sel[i]] or 0)
            if id == 0 then return end
            local char = LP.Character
            local head = char and char:FindFirstChild("Head")
            if not head then return end
            local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
            if not ok or type(objs) ~= "table" or not objs[1] then notif("No se pudo cargar el sombrero") return end
            local acc = objs[1]
            local handle = acc:FindFirstChild("Handle")
            if not handle or not handle:IsA("BasePart") then pcall(function() acc:Destroy() end) return end
            pcall(function()
                acc.Name = "UZ_Sombrero" .. i
                handle.CanCollide = false handle.CanTouch = false handle.CanQuery = false handle.Massless = true
                acc.Parent = char
                local att = handle:FindFirstChildOfClass("Attachment")
                local w = Instance.new("Weld")
                w.Name = "UZ_SombreroWeld"
                w.Part0 = head w.Part1 = handle
                if att then
                    local pa = buscarAtt(head, att.Name)
                    if pa then w.C0 = pa.CFrame w.C1 = att.CFrame end
                else
                    w.C0 = CFrame.new(0, 0.5, 0) w.C1 = acc.AttachmentPoint
                end
                w.Parent = head
            end)
            H.activo[i] = acc
        end
        local function todos() for i = 1, 3 do poner(i) end end
        D(crearToggle(Pg, "Sombreros multiples", false, function(v)
            H.on = v
            if v then todos() else for i = 1, 3 do limpiar(i) end end
        end))
        for i = 1, 3 do
            D(crearSelector(Pg, "Sombrero " .. i, nombres, function(o)
                H.sel[i] = o guardar("PBHatSlot" .. i, o)
                if H.on then poner(i) end
            end, H.sel[i]))
            texto("ID de sombrero " .. i, "ID y Enter", function(t)
                local n = tonumber(t)
                if not n then return end
                H.custom[i] = n guardar("PBHatCustom" .. i, n)
                if H.on and H.sel[i] == "Personalizado" then poner(i) end
            end)
        end
        pcall(function()
            LP.CharacterAdded:Connect(function()
                task.wait(1.5)
                if H.on then todos() end
            end)
        end)
    end

    -- =====================================================
    -- ANIMACIONES FE (reemplazo de las del script Animate)
    -- =====================================================
    Sec("ANIMACIONES FE")
    do
        -- id1 idle, id2 idle2, walk, run, jump, climb, fall
        local DATOS = {
            {"OG Rthro Run","0,0,0,9801814462,0,0,0"},
    {"Vampire","1083445855,1083450166,1083473930,1083462077,1083455352,1083439238,1083443587"},
    {"Hero","616111295,616113536,616122287,616117076,616115533,616104706,616108001"},
    {"Zombie Classic","616158929,616160636,616168032,616163682,616161997,616156119,616157476"},
    {"Mage","707742142,707855907,707897309,707861613,707853694,707826056,707829716"},
    {"Ghost","616006778,616008087,616010382,616013216,616008936,616003713,616005863"},
    {"Elder","845397899,845400520,845403856,845386501,845398858,845392038,845396048"},
    {"Levitation","616006778,616008087,616013216,616010382,616008936,616003713,616005863"},
    {"Astronaut","891621366,891633237,891667138,891636393,891627522,891609353,891617961"},
    {"Ninja","656117400,656118341,656121766,656118852,656117878,656114359,656115606"},
    {"Werewolf","1083195517,1083214717,1083178339,1083216690,1083218792,1083182000,1083189019"},
    {"Cartoon","742637544,742638445,742640026,742638842,742637942,742636889,742637151"},
    {"Pirate","750781874,750782770,750785693,750783738,750782230,750779899,750780242"},
    {"Sneaky","1132473842,1132477671,1132510133,1132494274,1132489853,1132461372,1132469004"},
    {"Toy","782841498,782845736,782843345,782842708,782847020,782843869,782846423"},
    {"Knight","657595757,657568135,657552124,657564596,658409194,658360781,657600338"},
    {"Confident","1069977950,1069987858,1070017263,1070001516,1069984524,1069946257,1069973677"},
    {"Popstar","1212900985,1212900985,1212980338,1212980348,1212954642,1213044953,1212900995"},
    {"Princess","941003647,941013098,941028902,941015281,941008832,940996062,941000007"},
    {"Cowboy","1014390418,1014398616,1014421541,1014401683,1014394726,1014380606,1014384571"},
    {"Patrol","1149612882,1150842221,1151231493,1150967949,1150944216,1148811837,1148863382"},
    {"Zombie FE","3489171152,3489171152,3489174223,3489173414,616161997,616156119,616157476"},
    {"Catwalk Glam","133806214992291,133806214992291,109168724482748,81024476153754,116936326516985,119377220967554,92294537340807"},
    {"Amazon Unboxed","98281136301627,98281136301627,90478085024465,134824450619865,121454505477205,121145883950231,94788218468396"},
    {"Glow Motion","137764781910579,137764781910579,85809016093530,101925097435036,74159004634379,108236155509584,98070939608691"},
    {"Bubbly","10921054344,10921054344,10980888364,10921057244,10921062673,10921053544,10921061530"},
    {"Adidas Comm","122257458498464,122257458498464,122150855457006,82598234841035,75290611992385,88763136693023,98600215928904"},
    {"KATSEYE","108187809145790,108187809145790,99182913548783,73117360545482,103632305262747,106213237973858,127802717128367"},
    {"Wicked Popular","118832222982049,118832222982049,92072849924640,72301599441680,104325245285198,131326830509784,121152442762481"},
    {"Dizzy","132806359718468,132806359718468,110106034100313,138305342272849,108564434408211,93550710314258,138967706335414"},
    {"WDTL","92849173543269,92849173543269,73718308412641,135515454877967,78508480717326,129447497744818,78147885297412"},
    {"Billie Eilish","102934602884410,102934602884410,81877886552514,100920560634123,117602630922781,117873469361430,81072141180299"},
    {"Cute Bouncy","88464649697812,88464649697812,98713727778027,133955346539948,124147147418885,95542189442725,128620818122982"},
    {"Cute","85735421117197,85735421117197,140409718187215,118375157537412,132381016103721,86318575131600,77496925287217"},
    {"Jolly","136145727878709,136145727878709,83277136078444,124419804298310,122115816220842,107190574095036,85263802503331"},
    {"Cute Kawaii","72311682331639,72311682331639,107212872423561,118582510545072,112952548321695,126383408493776,83307333809322"},
    {"Doll 3.0","83032187271383,83032187271383,78434960966537,129768396663808,75369057994828,112371892133970,81027444073311"},
    {"Victoria Model","132069965396465,132069965396465,84814915379579,84814915379579,78163261581163,87772134905508,110073924253388"},
    {"Bike/Bicyclist","126390120399173,136791517336633,98707881660541,102775737211919,129144847881258,88267082364595,110684787086498"},
    {"Animal","128838183008466,99689776099970,112238064449133,97412731442167,123565665274439,75085836535654,124705831982259"},
    {"It-Girl Essential Model","132232079260125,102440789796215,86579666661215,83336349930143,103382156539106,77385815954046,127262648208409"},
    {"Oldschool","10921230744,10921232093,10921244891,10921240218,10921242013,10921229866,10921241244"},
    {"Spider","112316814377814,103439018552145,109976439277879,119985832593347,87979233462906,119278342251995,71112238570777"},
    {"Joy","119957475250242,101200477339169,112597572150963,96521659811743,82500357520736,110061716873830,132095139090357"},
    {"Flying Aura","122426844584505,122426844584505,83077254246622,77053251062908,125422018244301,95973965948476,109790195947848"},
    {"FHA V2","77320840005481,77320840005481,134493251445479,122214533401932,80078165493816,114562994724647,98383265864436"},
    {"Silent Nurse","111047244862844,111047244862844,94196382152901,94196382152901,106098057235980,108985375609705,131579609334755"},
    {"Supermodel","91917730726110,91917730726110,90320132970213,112051258179255,91931403363860,82728029306069,119173466228299"},
    {"Enchanted Fairy","73650178233095,73650178233095,94547195663763,76909584337943,120533712803667,140663406485180,100947971756348"},
    {"Furry","111821292044705,111821292044705,104011441852459,87770060317862,102635582722041,76660530164497,137079985547592"},
    {"Vlada Model","100139116433530,100139116433530,77983757225444,116717848244930,120751055172567,70966616077778,136118518255777"},
    {"R6 Converter","90040240627854,90040240627854,92149852708428,72259383092959,130519980521511,80369171706383,130011792193300"},
        }
        local P, nombresAll, nombresRun = {}, { "Predeterminada" }, { "Paquete", "OG Rthro Run" }
        for _, e in ipairs(DATOS) do
            local t = {}
            for n in string.gmatch(e[2], "%d+") do t[#t + 1] = n end
            P[e[1]] = t
            if e[1] ~= "OG Rthro Run" then
                nombresAll[#nombresAll + 1] = e[1]
                nombresRun[#nombresRun + 1] = e[1]
            end
        end
        local nombresSlot = { "Paquete" }
        for i = 2, #nombresAll do nombresSlot[#nombresSlot + 1] = nombresAll[i] end
        -- clave de UI -> lista de { carpeta, hijo, indice en paquete }
        local MAPA = {
            idle = { { "idle", "Animation1", 1 }, { "idle", "Animation2", 2 } },
            walk = { { "walk", "WalkAnim", 3 } },
            run = { { "run", "RunAnim", 4 } },
            jump = { { "jump", "JumpAnim", 5 } },
            climb = { { "climb", "ClimbAnim", 6 } },
            fall = { { "fall", "FallAnim", 7 } },
        }
        local ORDEN = { "idle", "walk", "run", "jump", "climb", "fall" }
        local ETQ = { idle = "Idle", walk = "Caminar", run = "Correr", jump = "Salto", climb = "Trepar", fall = "Caida" }
        local A = { on = false, global = buscar(nombresAll, cfg("PBAnimPack", "Predeterminada"), "Predeterminada"),
            sel = {}, custom = {}, orig = setmetatable({}, { __mode = "k" }) }
        for _, k in ipairs(ORDEN) do A.sel[k] = "Paquete" A.custom[k] = "" end

        local function limpioId(v)
            local s = tostring(v or ""):match("^%s*(.-)%s*$")
            if s == "" then return "" end
            return s:match("^(%d+)$") or s:match("^rbxassetid://(%d+)$") or s:match("[?&]id=(%d+)")
                or s:match("/catalog/(%d+)") or s:match("/library/(%d+)") or nil
        end
        local function resolver(k, slot)
            if A.custom[k] ~= "" then return A.custom[k] end
            local nombre = A.sel[k]
            if nombre == "Paquete" then nombre = A.global end
            if nombre == "Predeterminada" then return nil end
            local p = P[nombre]
            if not p then return nil end
            local id = p[slot]
            if (not id or id == "0") and slot == 2 then id = p[1] end
            if not id or id == "0" then return nil end
            return id
        end
        local function aplicar()
            local char = LP.Character
            local an = char and char:FindFirstChild("Animate")
            if not an then return end
            for _, k in ipairs(ORDEN) do
                for _, s in ipairs(MAPA[k]) do
                    pcall(function()
                        local carp = an:FindFirstChild(s[1])
                        local inst = carp and carp:FindFirstChild(s[2])
                        if inst then
                            if A.orig[inst] == nil then A.orig[inst] = inst.AnimationId end
                            local id = A.on and resolver(k, s[3]) or nil
                            inst.AnimationId = id and ("rbxassetid://" .. id) or A.orig[inst]
                        end
                    end)
                end
            end
            -- refrescar: reiniciar Animate y parar pistas en curso
            pcall(function()
                an.Disabled = true
                local h = char:FindFirstChildOfClass("Humanoid")
                local animator = h and h:FindFirstChildOfClass("Animator")
                if animator then
                    for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do pcall(function() tr:Stop(0) end) end
                end
                task.wait()
                an.Disabled = false
            end)
        end

        D(crearToggle(Pg, "Animaciones FE", false, function(v)
            A.on = v
            task.spawn(aplicar)
        end))
        D(crearSelector(Pg, "Paquete de animacion", nombresAll, function(o)
            A.global = o guardar("PBAnimPack", o)
            if A.on then task.spawn(aplicar) end
        end, A.global))
        for _, k in ipairs(ORDEN) do
            D(crearSelector(Pg, "Anim " .. ETQ[k], (k == "run") and nombresRun or nombresSlot, function(o)
                A.sel[k] = o
                if A.on then task.spawn(aplicar) end
            end, "Paquete"))
        end
        for _, k in ipairs(ORDEN) do
            texto("ID propio " .. ETQ[k], "ID de animacion y Enter", function(t)
                local id = limpioId(t)
                if id == nil then notif("ID no valido") return end
                A.custom[k] = id
                if A.on then task.spawn(aplicar) end
            end)
        end
        pcall(function()
            LP.CharacterAdded:Connect(function(c)
                pcall(function() c:WaitForChild("Animate", 8) end)
                task.wait(0.6)
                if A.on then aplicar() end
            end)
        end)
    end

    -- =====================================================
    -- FUENTES DE TEXTO (solo interfaz del juego)
    -- =====================================================
    Sec("FUENTES DE TEXTO")
    do
        local lista = { "SourceSansBold", "Gotham", "Arcade", "Arial", "ArialBold", "Cartoon", "Fantasy",
            "Highway", "Code", "Legacy", "Antique", "Bangers", "Creepster", "Fondamento", "FredokaOne",
            "GrenzeGotisch", "Jura", "LuckiestGuy", "Merriweather", "Michroma", "Oswald", "PermanentMarker",
            "SciFi", "SpecialElite", "Ubuntu" }
        local validas = {}
        for _, n in ipairs(lista) do
            local ok, e = pcall(function() return Enum.Font[n] end)
            if ok and e ~= nil then validas[#validas + 1] = n end
        end
        if #validas == 0 then validas[1] = "Gotham" end
        local F = { on = false, nombre = buscar(validas, cfg("PBFont", "Gotham"), validas[1]), gen = 0, con = nil,
            rec = setmetatable({}, { __mode = "k" }) }
        local function enumActual()
            local ok, e = pcall(function() return Enum.Font[F.nombre] end)
            return ok and e or nil
        end
        local function esTexto(o)
            return o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")
        end
        local function esIcono(o)
            local fam = ""
            pcall(function() fam = tostring(o.FontFace.Family):lower() end)
            if fam:find("icon", 1, true) or fam:find("symbol", 1, true) or fam:find("awesome", 1, true) then return true end
            local priv = false
            pcall(function()
                for _, c in utf8.codes(o.Text) do
                    if (c >= 0xE000 and c <= 0xF8FF) or (c >= 0xF0000 and c <= 0x10FFFD) then priv = true break end
                end
            end)
            return priv
        end
        local function tocar(o)
            local ok, t = pcall(esTexto, o)
            if not ok or not t then return end
            if X.gui and o:IsDescendantOf(X.gui) then return end
            local r = F.rec[o]
            if F.on then
                if not esIcono(o) then
                    if not r then
                        local ff
                        pcall(function() ff = o.FontFace end)
                        F.rec[o] = { f = o.Font, ff = ff }
                    end
                    local e = enumActual()
                    if e then pcall(function() o.Font = e end) end
                end
            elseif r then
                pcall(function()
                    if r.ff then o.FontFace = r.ff else o.Font = r.f end
                end)
                F.rec[o] = nil
            end
        end
        local function recorrer()
            F.gen += 1
            local mi = F.gen
            task.spawn(function()
                local pgui = LP:FindFirstChildOfClass("PlayerGui")
                if F.con then pcall(function() F.con:Disconnect() end) F.con = nil end
                if F.on and pgui then
                    pcall(function() F.con = pgui.DescendantAdded:Connect(function(o) pcall(tocar, o) end) end)
                    local n = 0
                    for _, o in ipairs(pgui:GetDescendants()) do
                        if mi ~= F.gen then return end
                        tocar(o)
                        n += 1
                        if n % 250 == 0 then task.wait() end
                    end
                else
                    for o in pairs(F.rec) do tocar(o) end
                end
            end)
        end
        D(crearToggle(Pg, "Fuente personalizada", false, function(v)
            F.on = v
            recorrer()
        end))
        D(crearSelector(Pg, "Fuente", validas, function(o)
            F.nombre = o guardar("PBFont", o)
            if F.on then recorrer() end
        end, F.nombre))
    end

    -- =====================================================
    -- ESTADISTICAS VISUALES (solo texto local en pantalla)
    -- =====================================================
    Sec("ESTADISTICAS VISUALES")
    do
        local S = { on = false, run = false, v = { "0", "0", "0" } }
        local function loop()
            if S.run then return end
            S.run = true
            task.spawn(function()
                local cache, ultimo = {}, 0
                while S.on do
                    task.wait(0.5)
                    pcall(function()
                        local pg = LP:FindFirstChildOfClass("PlayerGui")
                        if os.clock() - ultimo > 3 or #cache == 0 then
                            ultimo = os.clock()
                            cache = {}
                            local mg = pg and pg:FindFirstChild("MainGUI")
                            if mg then
                                for _, d in ipairs(mg:GetDescendants()) do
                                    if d.Name == "Season1Stats" or d.Name == "Stats" or d.Name == "Container" then
                                        local fila = {}
                                        local nombres = { "Eliminations", "Saves", "Survivals" }
                                        for j = 1, 3 do
                                            local c = d:FindFirstChild(nombres[j])
                                            local a = c and c:FindFirstChild("Amount")
                                            if a then fila[j] = a end
                                        end
                                        if fila[1] or fila[2] or fila[3] then cache[#cache + 1] = fila end
                                    end
                                end
                            end
                        end
                        for _, fila in ipairs(cache) do
                            for j = 1, 3 do
                                local a = fila[j]
                                if a and a.Parent then a.Text = S.v[j] end
                            end
                        end
                    end)
                end
                S.run = false
            end)
        end
        D(crearToggle(Pg, "Estadisticas falsas", false, function(v)
            S.on = v
            if v then loop() end
        end))
        local etq = { "Valor asesino", "Valor sheriff", "Valor inocente" }
        for j = 1, 3 do
            texto(etq[j], "Numero y Enter", function(t)
                S.v[j] = tostring(t or "0")
            end)
        end
    end
end)()

;(function()
-- Utilidades: Inventario ampliado (cliente) y Aura de monedas con radio ajustable
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local D = _G.UZ_DIAMANTE or function(f) return f end
local X = _G.UZ_PX

local EXE = {}
do
    local ok, g = pcall(getgenv)
    if not ok or type(g) ~= "table" then g = _G end
    for _, n in ipairs({"getgc", "firetouchinterest", "setupvalue", "getupvalue", "getupvalues", "getconstants", "getinfo"}) do
        local okv, v = pcall(function() return g[n] end)
        if okv and type(v) == "function" then EXE[n] = v end
    end
    local dbg = rawget(_G, "debug")
    if type(dbg) == "table" then
        EXE.getupvalues = dbg.getupvalues or EXE.getupvalues
        EXE.getupvalue = dbg.getupvalue or EXE.getupvalue
        EXE.setupvalue = dbg.setupvalue or EXE.setupvalue
        EXE.getconstants = dbg.getconstants or EXE.getconstants
        EXE.getinfo = dbg.getinfo or EXE.getinfo
    end
end

local function cfg(k, d)
    local ok, v = pcall(function() return CONFIG[k] end)
    if ok and v ~= nil then return v end
    return d
end
local function setCfg(k, v)
    pcall(function() CONFIG[k] = v end)
    pcall(guardarConfig)
end
local function aviso(m)
    if X and X.notif then pcall(X.notif, m) end
end

_G.crearSeccion(Pg, "UTILIDADES DE INVENTARIO")

----------------------------------------------------------------
-- INVENTARIO AMPLIADO (solo cliente)
----------------------------------------------------------------
do
    local INV = {
        on = false,
        limite = math.clamp(tonumber(cfg("uz_inv_max", 10)) or 10, 3, 10),
        objetivos = {},
        escaneado = false,
        escaneando = false,
        ultimoEscaneo = -math.huge,
        original = {},
        vivo = true,
        token = 0,
    }
    local NOMBRES = {
        maxitems = true, maxslots = true, maxtools = true, inventorylimit = true,
        inventorymaxitems = true, hotbarlimit = true, touchbindinglimit = true,
        maxitemcount = true, maxinventory = true, maxinventoryitems = true,
        maxtoolslots = true, hotbarsize = true, inventorysize = true,
        maxinventoryslots = true, maximumitems = true,
    }
    local function esNombreLimite(n)
        if type(n) ~= "string" then return false end
        local limpio = n:lower():gsub("[^%w]", "")
        return NOMBRES[limpio] == true
    end

    local function escanear(forzar)
        if INV.escaneando or (INV.escaneado and not forzar) then return end
        if os.clock() - INV.ultimoEscaneo < 2 then return end
        if not (EXE.getgc and EXE.getupvalues and EXE.setupvalue) then return end
        INV.escaneando = true
        INV.ultimoEscaneo = os.clock()
        local token = INV.token
        local ok, objs = pcall(EXE.getgc)
        if not ok or type(objs) ~= "table" then INV.escaneando = false return end
        local hallados = {}
        local corte = os.clock()
        for i, f in ipairs(objs) do
            if not INV.vivo or not INV.on or INV.token ~= token then INV.escaneando = false return end
            if type(f) == "function" then
                local nombre = ""
                if EXE.getinfo then
                    local okI, info = pcall(EXE.getinfo, f)
                    if okI and type(info) == "table" and info.name then nombre = tostring(info.name):lower() end
                end
                local objetivo = (nombre == "updateitemframe" or nombre == "onitemequipped")
                if not objetivo and EXE.getconstants then
                    local okC, consts = pcall(EXE.getconstants, f)
                    if okC and type(consts) == "table" then
                        local t, e = false, false
                        for _, v in pairs(consts) do
                            if v == "TouchBinding" then t = true elseif v == "EquipButton" then e = true end
                        end
                        objetivo = t and e
                    end
                end
                if objetivo then hallados[#hallados + 1] = f end
            end
            if i % 64 == 0 or os.clock() - corte >= 0.002 then
                task.wait()
                corte = os.clock()
            end
        end
        INV.objetivos = hallados
        INV.escaneado = #hallados > 0
        INV.escaneando = false
    end

    local function fijar(id, clave, leer, escribir)
        local ok, valor = pcall(leer)
        if not ok or type(valor) ~= "number" or valor < 2 or valor > 10 then return false end
        local reg = INV.original[id]
        if not reg then reg = {} INV.original[id] = reg end
        local r = reg[clave]
        if not r then
            r = {orig = valor, leer = leer, escribir = escribir}
            reg[clave] = r
        end
        if pcall(escribir, INV.limite) then
            local ok2, actual = pcall(leer)
            if ok2 and actual == INV.limite then r.aplicado = INV.limite return true end
        end
        return false
    end

    local function restaurar()
        for _, reg in pairs(INV.original) do
            for _, r in pairs(reg) do
                local ok, actual = pcall(r.leer)
                if ok and actual == r.aplicado then pcall(r.escribir, r.orig) end
            end
        end
        table.clear(INV.original)
    end

    local function aplicar(forzar)
        if not INV.on then return end
        escanear(forzar)
        for _, f in ipairs(INV.objetivos) do
            local ok, ups = pcall(EXE.getupvalues, f)
            if ok and type(ups) == "table" then
                for idx, valor in pairs(ups) do
                    if type(idx) == "number" and type(valor) == "number" then
                        local tieneNombre, nombre = false, nil
                        if EXE.getupvalue then
                            local okU, etiqueta, actual = pcall(EXE.getupvalue, f, idx)
                            local anonimo = type(etiqueta) == "string" and (etiqueta == "" or etiqueta == "?" or etiqueta == "_"
                                or etiqueta:match("^v_?u?_?%d+$") or etiqueta:lower():match("^upvalue_?%d*$"))
                            if okU and type(etiqueta) == "string" and actual == valor and not anonimo then
                                tieneNombre, nombre = true, etiqueta
                            end
                        end
                        local previo = INV.original[f] and INV.original[f][idx]
                        local legado = (not tieneNombre) and (valor == 3
                            or (previo and previo.orig == 3 and valor == previo.aplicado))
                        if (tieneNombre and esNombreLimite(nombre)) or legado then
                            fijar(f, idx, function() return EXE.getupvalues(f)[idx] end,
                                function(v) EXE.setupvalue(f, idx, v) end)
                        end
                    elseif type(valor) == "table" then
                        for clave, cap in pairs(valor) do
                            if esNombreLimite(clave) and type(cap) == "number" then
                                fijar(valor, clave, function() return valor[clave] end,
                                    function(v) valor[clave] = v end)
                            end
                        end
                    end
                end
            end
        end
    end

    local function bucle()
        INV.token += 1
        local mio = INV.token
        task.spawn(function()
            local inicio = os.clock()
            while INV.vivo and INV.on and INV.token == mio and os.clock() - inicio < 25 do
                pcall(aplicar, not INV.escaneado)
                task.wait(1)
            end
        end)
    end

    local function activar(v)
        INV.on = v and true or false
        setCfg("uz_inv_on", INV.on)
        if INV.on then
            if not EXE.getgc then aviso("Tu ejecutor no permite ampliar el inventario") end
            bucle()
        else
            INV.token += 1
            pcall(restaurar)
        end
    end

    D(crearToggle(Pg, "Inventario ampliado", false, function(v) activar(v) end))
    D(crearSlider(Pg, "Espacios de inventario", 3, 10, INV.limite, function(v)
        INV.limite = math.clamp(math.floor(tonumber(v) or 10), 3, 10)
        setCfg("uz_inv_max", INV.limite)
        if INV.on then bucle() end
    end))

    pcall(function()
        player.CharacterAdded:Connect(function()
            INV.escaneado = false
            INV.ultimoEscaneo = -math.huge
            if INV.on then bucle() end
        end)
    end)
end

----------------------------------------------------------------
-- AURA DE MONEDAS (radio ajustable, solo toque a distancia)
----------------------------------------------------------------
_G.crearSeccion(Pg, "AURA DE MONEDAS")
do
    local A = {
        on = false,
        radio = math.clamp(tonumber(cfg("uz_aura_radio", 8)) or 8, 1, 10),
        conn = nil, addC = nil, remC = nil,
        monedas = {}, indice = {}, proximo = {},
        cursor = 1, acum = 0,
    }
    local PASO, REINTENTO, MAX_REV, MAX_TOQUES = 0.1, 0.25, 256, 8

    local function esMoneda(p)
        if not p or not p:IsA("BasePart") or not p:FindFirstChild("TouchInterest") then return false end
        local a = p.Parent
        while a and a ~= workspace do
            if a.Name == "CoinContainer" then return true end
            a = a.Parent
        end
        return false
    end
    local function quitar(p)
        local i = A.indice[p]
        if not i then return end
        local ultimo = A.monedas[#A.monedas]
        A.monedas[i] = ultimo
        A.monedas[#A.monedas] = nil
        A.indice[p] = nil
        A.proximo[p] = nil
        if ultimo ~= p then A.indice[ultimo] = i end
        if A.cursor > #A.monedas then A.cursor = 1 end
    end
    local function agregar(p)
        if A.indice[p] or not esMoneda(p) then return end
        A.monedas[#A.monedas + 1] = p
        A.indice[p] = #A.monedas
    end
    local function descubrir(o)
        if o:IsA("BasePart") then agregar(o)
        elseif o.Name == "TouchInterest" and o.Parent then agregar(o.Parent) end
    end
    local function tocar(a, b)
        if not EXE.firetouchinterest then return false end
        local ok0 = pcall(EXE.firetouchinterest, a, b, 0)
        local ok1 = pcall(EXE.firetouchinterest, a, b, 1)
        return ok0 or ok1
    end

    local function paso(dt)
        if not A.on then return end
        A.acum += (tonumber(dt) or PASO)
        if A.acum < PASO then return end
        A.acum = A.acum % PASO
        local char = player.Character
        local raiz = char and char:FindFirstChild("HumanoidRootPart")
        if not raiz then return end
        local pos = raiz.Position
        local r2 = A.radio * A.radio
        local ahora = os.clock()
        local revisadas, tocadas = 0, 0
        local total = #A.monedas
        while #A.monedas > 0 and revisadas < total and revisadas < MAX_REV and tocadas < MAX_TOQUES do
            if A.cursor > #A.monedas then A.cursor = 1 end
            local p = A.monedas[A.cursor]
            A.cursor += 1
            revisadas += 1
            if p.Parent and p:FindFirstChild("TouchInterest") then
                if ahora >= (A.proximo[p] or 0) then
                    local d = p.Position - pos
                    if d.X * d.X + d.Y * d.Y + d.Z * d.Z <= r2 then
                        A.proximo[p] = ahora + REINTENTO
                        if tocar(raiz, p) then tocadas += 1 end
                    end
                end
            else
                quitar(p)
            end
        end
    end

    local function refrescar()
        if A.conn then A.conn:Disconnect() A.conn = nil end
        if A.addC then A.addC:Disconnect() A.addC = nil end
        if A.remC then A.remC:Disconnect() A.remC = nil end
        table.clear(A.monedas) table.clear(A.indice) table.clear(A.proximo)
        A.cursor, A.acum = 1, 0
        if not A.on then return end
        A.addC = workspace.DescendantAdded:Connect(descubrir)
        A.remC = workspace.DescendantRemoving:Connect(function(o)
            if A.indice[o] then quitar(o)
            elseif o.Name == "TouchInterest" and o.Parent then quitar(o.Parent) end
        end)
        task.spawn(function()
            local n = 0
            for _, o in ipairs(workspace:GetDescendants()) do
                if not A.on then return end
                descubrir(o)
                n += 1
                if n % 400 == 0 then task.wait() end
            end
        end)
        A.conn = RunService.Heartbeat:Connect(paso)
    end

    D(crearToggle(Pg, "Aura de monedas", false, function(v)
        A.on = v and true or false
        setCfg("uz_aura_on", A.on)
        if A.on and not EXE.firetouchinterest then
            aviso("Tu ejecutor no tiene firetouchinterest")
        end
        pcall(refrescar)
    end))
    D(crearSlider(Pg, "Radio de monedas", 1, 10, A.radio, function(v)
        A.radio = math.clamp(tonumber(v) or 8, 1, 10)
        setCfg("uz_aura_radio", A.radio)
    end))
end
end)()
