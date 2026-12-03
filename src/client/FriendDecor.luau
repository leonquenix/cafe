--!strict
-- Decoração das histórias dos clientes amigos (shared/Stories): o mural de cortiça numa parede (cada arco fechado
-- prende um item em pixel art, como um álbum de memórias) e os presentes (Catalog.Decor com Gift = true).
-- Os construtores entram no client/Decor (Decor.register); o mural se refaz quando State.Mural muda.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Characters = require(ReplicatedStorage.Shared.Characters)
local Layout = require(ReplicatedStorage.Shared.Layout)
local Stories = require(ReplicatedStorage.Shared.Stories)
local Decor = require(script.Parent.Decor)
local PixelArt = require(script.Parent.Art.PixelArt)
local Portrait = require(script.Parent.Art.Portrait)
local Sprites = require(script.Parent.Art.Sprites)
local Radio = require(script.Parent.UI.Radio)
local Sfx = require(script.Parent.Sfx)
local State = require(script.Parent.State)
local Theme = require(script.Parent.UI.Theme)

local peek = Fusion.peek
local rgb = Color3.fromRGB
local part = Decor.part

local FriendDecor = {}

-- Música do Leonardo (show no café e o violão da parede). FAIXA PROVISÓRIA: troque o Id pela melodia dele
FriendDecor.LeoSong = { Id = "rbxassetid://140331368291861" }
FriendDecor.LeoSongSlow = { Id = "rbxassetid://140331368291861", Speed = 0.85, Volume = 0.6 }

-- Época ativa no cliente (mesma regra do servidor, StoryService.seasonActive): tema da fachada em uso ou
-- alguma decoração do grupo comprada e ligada
function FriendDecor.seasonActive(season: string): boolean
	local s = Stories.Seasons[season]
	if not s then
		return false
	end
	if s.Theme and peek(State.Theme) == s.Theme then
		return true
	end
	if s.Group then
		local hidden = peek(State.Hidden) :: { [string]: boolean }
		for id in peek(State.Owned) :: { [string]: boolean } do
			local d = Catalog.Decor[id]
			if d and d.Group == s.Group and not hidden[id] then
				return true
			end
		end
	end
	return false
end

------------------------------------------------------------------ mural

-- Parede lateral esquerda, entre as duas janelas (a face de dentro fica em +X)
local MURAL_CENTER = Vector3.new(Layout.Room.MinX + 0.2, 6.6, -8)
local MURAL_W, MURAL_H = 3.4, 2.5
local CORK = rgb(206, 156, 100)
local FRAME = rgb(150, 100, 64)

-- posições dos itens no mural (fração da largura/altura) e inclinação, na ordem em que são presos
local SLOTS = {
	{ 0.2, 0.3, -6 },
	{ 0.5, 0.27, 4 },
	{ 0.8, 0.31, -3 },
	{ 0.2, 0.73, 5 },
	{ 0.5, 0.71, -4 },
	{ 0.8, 0.74, 7 },
	{ 0.35, 0.5, 2 },
	{ 0.65, 0.5, -5 },
}

-- Arte de um item do mural (também usada no caderninho): desenho em pixel art, foto (polaroid com o retrato)
-- ou bilhete. Retorna um Frame do tamanho do pai.
function FriendDecor.itemArt(id: string): Frame
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromScale(1, 1)
	local key = string.match(id, "^Photo_(.+)$")
	local note = key and Stories.Notes and Stories.Notes[key]
	local cardKey = string.match(id, "^Card_(.+)$")
	if cardKey then
		-- cartão de Natal: vermelho, com a arvorezinha e a assinatura
		local paper = Instance.new("Frame")
		paper.Size = UDim2.fromScale(0.86, 1)
		paper.Position = UDim2.fromScale(0.07, 0)
		paper.BackgroundColor3 = rgb(196, 60, 60)
		paper.BorderSizePixel = 0
		paper.Parent = holder
		local inner = Instance.new("Frame")
		inner.Position = UDim2.fromScale(0.08, 0.06)
		inner.Size = UDim2.fromScale(0.84, 0.88)
		inner.BackgroundColor3 = rgb(255, 248, 236)
		inner.BorderSizePixel = 0
		inner.Parent = paper
		local tree = Instance.new("Frame")
		tree.BackgroundTransparency = 1
		tree.Position = UDim2.fromScale(0.2, 0.04)
		tree.Size = UDim2.fromScale(0.6, 0.5)
		tree.Parent = inner
		PixelArt.draw(Sprites.ChristmasTree).Parent = tree
		local i = Characters.ByKey[cardKey]
		local sign = if cardKey == "Bento" then "Feliz Natal. B." elseif i then `Feliz Natal!\n{Characters.Regulars[i].Name}` else "Feliz Natal!"
		local text = Theme.label(sign, rgb(150, 40, 40))
		text.Font = Enum.Font.IndieFlower
		text.TextWrapped = true
		text.Position = UDim2.fromScale(0.06, 0.56)
		text.Size = UDim2.fromScale(0.88, 0.4)
		text.Parent = inner
	elseif note then
		-- bilhete: papel amarelinho com a letra da pessoa
		local paper = Instance.new("Frame")
		paper.Size = UDim2.fromScale(1, 0.8)
		paper.Position = UDim2.fromScale(0, 0.1)
		paper.BackgroundColor3 = rgb(250, 238, 170)
		paper.BorderSizePixel = 0
		paper.Parent = holder
		local text = Theme.label(note, Theme.Ink)
		text.Font = Enum.Font.IndieFlower
		text.TextWrapped = true
		text.Position = UDim2.fromScale(0.08, 0.08)
		text.Size = UDim2.fromScale(0.84, 0.84)
		text.Parent = paper
	elseif key and Characters.ByKey[key] then
		-- foto: polaroid com o retrato
		local paper = Instance.new("Frame")
		paper.Size = UDim2.fromScale(0.86, 1)
		paper.Position = UDim2.fromScale(0.07, 0)
		paper.BackgroundColor3 = rgb(255, 252, 244)
		paper.BorderSizePixel = 0
		paper.Parent = holder
		local photo = Instance.new("Frame")
		photo.Position = UDim2.fromScale(0.08, 0.06)
		photo.Size = UDim2.fromScale(0.84, 0.7)
		photo.BackgroundColor3 = rgb(190, 216, 236)
		photo.BorderSizePixel = 0
		photo.Parent = paper
		PixelArt.draw(Portrait.sprite(Characters.ByKey[key])).Parent = photo
		local name = Theme.label(Characters.Regulars[Characters.ByKey[key]].Name, Theme.Ink)
		name.Font = Enum.Font.IndieFlower
		name.Position = UDim2.fromScale(0.05, 0.78)
		name.Size = UDim2.fromScale(0.9, 0.2)
		name.Parent = paper
	else
		local sprite = (Sprites :: any)[id]
		if sprite then
			PixelArt.draw(sprite).Parent = holder
		end
	end
	return holder
end

local function buildMural(m: Model)
	local cf = CFrame.lookAt(MURAL_CENTER, MURAL_CENTER + Vector3.xAxis)
	-- moldura de madeira + cortiça
	part(m, Vector3.new(MURAL_W + 0.3, MURAL_H + 0.3, 0.12), cf, FRAME)
	local cork = part(m, Vector3.new(MURAL_W, MURAL_H, 0.16), cf * CFrame.new(0, 0, -0.03), CORK, { Material = Enum.Material.Sand })

	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 60
	gui.LightInfluence = 0.6
	gui.Parent = cork
	-- pintinhas da cortiça (embaixo dos itens)
	local rng = Random.new(7)
	for _ = 1, 26 do
		local dot = Instance.new("Frame")
		dot.BorderSizePixel = 0
		dot.BackgroundColor3 = rgb(170, 120, 74)
		dot.Size = UDim2.fromOffset(4, 4)
		dot.Position = UDim2.fromScale(rng:NextNumber(0.03, 0.97), rng:NextNumber(0.04, 0.96))
		dot.Parent = gui
	end

	local items = {}
	for _, id in peek(State.Mural) :: { string } do
		-- cartões de Natal e o desenho de Halloween só aparecem na época
		local season = Stories.muralSeason(id)
		if season and not FriendDecor.seasonActive(season) then
			continue
		end
		table.insert(items, id)
	end
	-- até 8 itens: espalhados nos SLOTS; mais que isso (cartões de Natal, fotos): grade com itens menores
	local cols = if #items <= 12 then 4 elseif #items <= 20 then 5 else 6
	local rows = math.ceil(#items / cols)
	for i, id in items do
		local slot = SLOTS[(i - 1) % #SLOTS + 1]
		local card = Instance.new("Frame")
		card.Name = id
		card.BackgroundTransparency = 1
		card.AnchorPoint = Vector2.new(0.5, 0.5)
		if #items <= #SLOTS then
			card.Position = UDim2.fromScale(slot[1], slot[2])
			card.Size = UDim2.fromScale(0.26, 0.38)
		else
			local c, r = (i - 1) % cols, (i - 1) // cols
			card.Position = UDim2.fromScale((c + 0.5) / cols, (r + 0.5) / rows)
			card.Size = UDim2.fromScale(0.9 / cols, 0.9 / rows)
		end
		card.Rotation = slot[3]
		card.ZIndex = 2
		card.Parent = gui
		local aspect = Instance.new("UIAspectRatioConstraint")
		aspect.AspectRatio = 1
		aspect.Parent = card
		FriendDecor.itemArt(id).Parent = card
		-- tachinha
		local pin = Instance.new("Frame")
		pin.AnchorPoint = Vector2.new(0.5, 0.5)
		pin.Position = UDim2.fromScale(0.5, 0.04)
		pin.Size = UDim2.fromScale(0.13, 0.13)
		pin.BackgroundColor3 = ({ rgb(214, 70, 70), rgb(80, 150, 220), rgb(250, 200, 60), rgb(110, 190, 110) })[(i - 1) % 4 + 1]
		pin.ZIndex = 5
		pin.Parent = card
		Theme.corner(pin, 0.5)
		Theme.stroke(pin, 1)
	end
end

------------------------------------------------------------------ presentes

-- Rex, o dinossauro de pelúcia da Maduda: no balcão, do lado do barista, ao lado da caixa registradora
local REX_POS = Vector3.new(4.05, Layout.CounterHeight, 1.15)
local REX_GREEN = rgb(120, 196, 110)
local REX_BELLY = rgb(214, 236, 150)

local function buildRex(m: Model)
	local cam = Layout.Camera.Position
	-- de três quartos: a cabeça pro lado da caixa, olhando pra câmera
	local base = CFrame.new(REX_POS) * CFrame.Angles(0, math.atan2(cam.X - REX_POS.X, cam.Z - REX_POS.Z) - math.rad(55), 0)
	local s = 0.9
	local function at(x: number, y: number, z: number): CFrame
		return base * CFrame.new(x * s, y * s, z * s)
	end
	local function blob(size: Vector3, cf: CFrame, color: Color3)
		return part(m, size * s, cf, color)
	end
	-- corpo, barriga, pernas, rabo
	blob(Vector3.new(0.62, 0.5, 0.46), at(0, 0.38, 0), REX_GREEN)
	blob(Vector3.new(0.42, 0.36, 0.06), at(0, 0.36, 0.24), REX_BELLY)
	for _, x in { -0.17, 0.17 } do
		blob(Vector3.new(0.18, 0.16, 0.26), at(x, 0.08, 0.04), REX_GREEN)
	end
	blob(Vector3.new(0.3, 0.2, 0.22), at(-0.42, 0.3, -0.04), REX_GREEN)
	blob(Vector3.new(0.2, 0.12, 0.14), at(-0.6, 0.24, -0.08), REX_GREEN)
	-- cabeça grandona (pelúcia) com olhinhos e dentinhos de feltro
	local head = at(0.28, 0.82, 0.04)
	blob(Vector3.new(0.5, 0.42, 0.42), head, REX_GREEN)
	blob(Vector3.new(0.3, 0.16, 0.36), head * CFrame.new(0.2 * s, -0.12 * s, 0), REX_GREEN)
	for _, z in { -0.14, 0.14 } do
		blob(Vector3.new(0.08, 0.1, 0.04), head * CFrame.new(0.06 * s, 0.06 * s, (z + 0.07 * math.sign(z)) * s), rgb(40, 30, 34))
		blob(Vector3.new(0.04, 0.04, 0.045), head * CFrame.new(0.08 * s, 0.09 * s, (z + 0.075 * math.sign(z)) * s), rgb(255, 255, 255))
	end
	for i = 0, 2 do
		blob(Vector3.new(0.05, 0.05, 0.05), head * CFrame.new((0.22 + i * 0.07) * s, -0.2 * s, 0.17 * s), rgb(255, 252, 244))
	end
	-- bracinhos e espinhos
	for _, z in { -0.2, 0.2 } do
		blob(Vector3.new(0.14, 0.06, 0.06), at(0.3, 0.5, z), REX_GREEN)
	end
	for i, x in { -0.3, -0.08, 0.14 } do
		local h = 0.12 - math.abs(i - 2) * 0.03
		blob(Vector3.new(0.1, h, 0.1), at(x, 0.66 + h / 2 - (if i == 1 then 0.04 else 0), 0) * CFrame.Angles(0, math.rad(45), 0), rgb(240, 130, 160))
	end
	-- lacinho rosa no pescoço (presente da Maduda)
	blob(Vector3.new(0.08, 0.1, 0.1), at(0.18, 0.6, 0.26), rgb(240, 130, 160))
end

-- Quadro da Aretyssa: parede lateral esquerda, perto da frente (espelho dos quadros da Galeria na direita)
local PAINTING_POS = Vector3.new(Layout.Room.MinX + 0.15, 7, Layout.Room.MinZ + 3.9)

local function buildPainting(sprite: any): (Model) -> ()
	return function(m: Model)
		local cf = CFrame.new(PAINTING_POS) * CFrame.Angles(0, math.rad(90), 0)
		part(m, Vector3.new(3, 2.4, 0.15), cf, rgb(92, 58, 40))
		local canvas = part(m, Vector3.new(2.6, 2, 0.18), cf * CFrame.new(0, 0, 0.02), rgb(250, 240, 226))
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Back
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 50
		gui.LightInfluence = 0.7
		gui.Parent = canvas
		local art = PixelArt.draw(sprite)
		-- centralizado e maior que a tela: a moldura do próprio sprite fica de fora (a SurfaceGui corta)
		art.AnchorPoint = Vector2.new(0.5, 0.5)
		art.Position = UDim2.fromScale(0.5, 0.5)
		art.Size = UDim2.fromScale(1.34, 1.55)
		art.Parent = gui
	end
end

-- Violão do Leonardo: parede da frente, entre a janela e a porta. Tocar nele = a música dele no rádio
local GUITAR_POS = Vector3.new(5.75, 4.6, Layout.Room.MinZ + 0.25)

local function buildGuitar(m: Model)
	local cf = CFrame.new(GUITAR_POS) * CFrame.Angles(0, 0, math.rad(8))
	local wood, dark, light = rgb(214, 150, 80), rgb(110, 70, 46), rgb(240, 214, 170)
	part(m, Vector3.new(1.3, 1.1, 0.35), cf * CFrame.new(0, -0.75, 0), wood)
	part(m, Vector3.new(1.05, 0.9, 0.35), cf * CFrame.new(0, 0.15, 0), wood)
	part(m, Vector3.new(0.36, 0.36, 0.37), cf * CFrame.new(0, -0.35, 0), dark) -- boca
	part(m, Vector3.new(0.5, 0.08, 0.37), cf * CFrame.new(0, -1.05, 0), dark) -- cavalete
	part(m, Vector3.new(0.18, 1.5, 0.16), cf * CFrame.new(0, 1.3, 0.03), dark) -- braço
	part(m, Vector3.new(0.3, 0.36, 0.18), cf * CFrame.new(0, 2.2, 0.02), dark) -- cabeça
	for _, x in { -0.05, 0.05 } do
		part(m, Vector3.new(0.02, 2.9, 0.02), cf * CFrame.new(x, 0.45, 0.19), light) -- cordas
	end
	part(m, Vector3.new(0.12, 0.12, 0.3), cf * CFrame.new(0, 2.45, -0.05), rgb(70, 60, 56)) -- prego na parede
	local hit = part(m, Vector3.new(1.5, 3.4, 0.6), cf * CFrame.new(0, 0.6, 0), wood, { Transparency = 1 })
	hit.Name = "PlayArea"
	local last = 0
	Decor.addClick(hit, function()
		if os.clock() - last < 2 then
			return
		end
		last = os.clock()
		Sfx.play("CutePop")
		Radio.play()
		Radio.special(FriendDecor.LeoSong)
	end)
end

-- Caveira com velinhas do Zezo: no balcão, só no Halloween
local SKULL_POS = Vector3.new(7.5, Layout.CounterHeight, 0.7)

local function buildSkull(m: Model)
	if not FriendDecor.seasonActive("Halloween") then
		return
	end
	local cam = Layout.Camera.Position
	local base = CFrame.new(SKULL_POS) * CFrame.Angles(0, math.atan2(cam.X - SKULL_POS.X, cam.Z - SKULL_POS.Z), 0)
	local bone, dark = rgb(245, 238, 224), rgb(40, 30, 34)
	part(m, Vector3.new(0.62, 0.5, 0.56), base * CFrame.new(0, 0.42, 0), bone) -- crânio
	part(m, Vector3.new(0.42, 0.2, 0.44), base * CFrame.new(0, 0.12, 0.02), bone) -- maxilar
	for _, x in { -0.14, 0.14 } do
		part(m, Vector3.new(0.16, 0.16, 0.04), base * CFrame.new(x, 0.42, 0.28), dark) -- olhos
	end
	part(m, Vector3.new(0.06, 0.1, 0.04), base * CFrame.new(0, 0.28, 0.28), dark) -- nariz
	for i = -1, 1 do
		part(m, Vector3.new(0.05, 0.08, 0.04), base * CFrame.new(i * 0.09, 0.14, 0.24), dark) -- dentes
	end
	part(m, Vector3.new(0.8, 0.06, 0.66), base * CFrame.new(0, 0.03, 0), rgb(120, 80, 60)) -- pratinho
	-- velinhas dos lados, com chama que tremula
	local flames = {}
	for _, x in { -0.55, 0.55 } do
		part(m, Vector3.new(0.14, 0.4, 0.14), base * CFrame.new(x, 0.2, 0), rgb(250, 240, 220), { Shape = Enum.PartType.Cylinder })
		local flame = part(m, Vector3.new(0.08, 0.14, 0.08), base * CFrame.new(x, 0.47, 0), rgb(255, 200, 80), { Material = Enum.Material.Neon, CastShadow = false })
		table.insert(flames, { flame, flame.CFrame })
	end
	Decor.addAnimator(function(t: number)
		for i, f in flames do
			local k = 1 + 0.15 * math.sin(t * 9 + i * 2)
			f[1].Size = Vector3.new(0.08, 0.14 * k, 0.08)
		end
	end)
end

-- Dominó antigo do Seu Almeida: na mesinha rosa da esquerda
local DOMINO_POS = Vector3.new(-13.2, 3.02, -5.7)

local function buildDomino(m: Model)
	local white, dot = rgb(250, 242, 222), rgb(40, 30, 34)
	local pieces = { { 0, 0, 0 }, { 0.42, 0.05, 90 }, { 0.84, 0.0, 0 }, { -0.2, -0.45, 20 }, { 0.3, -0.5, -10 } }
	for i, pc in pieces do
		local flat = i >= 4 -- as do monte ficam deitadas
		local cf = CFrame.new(DOMINO_POS + Vector3.new(pc[1], 0, pc[2])) * CFrame.Angles(0, math.rad(pc[3]), 0)
		if flat then
			part(m, Vector3.new(0.18, 0.06, 0.36), cf * CFrame.new(0, 0.03, 0), white)
		else
			part(m, Vector3.new(0.18, 0.06, 0.36), cf * CFrame.new(0, 0.03, 0), white)
			part(m, Vector3.new(0.14, 0.01, 0.02), cf * CFrame.new(0, 0.065, 0), dot)
			part(m, Vector3.new(0.04, 0.01, 0.04), cf * CFrame.new(0, 0.065, 0.09), dot)
			part(m, Vector3.new(0.04, 0.01, 0.04), cf * CFrame.new(0.04, 0.065, -0.09), dot)
			part(m, Vector3.new(0.04, 0.01, 0.04), cf * CFrame.new(-0.04, 0.065, -0.09), dot)
		end
	end
end

-- Tapete de crochê da Dona Cida: redondo, debaixo da mesa amarela do fundo
local RUG_POS = Vector3.new(-10, 0.02, -14.5)

-- altura do chão (ou do tapete grande, se tiver um ali) na beirada do tapetinho, sem contar mesa e cadeiras
local function floorTop(): number
	local params = RaycastParams.new()
	local skip = {}
	for _ = 1, 6 do
		params.FilterDescendantsInstances = skip
		local hit = workspace:Raycast(RUG_POS + Vector3.new(1.9, 4, 0.6), Vector3.new(0, -8, 0), params)
		if not hit then
			break
		end
		local model = hit.Instance:FindFirstAncestorOfClass("Model")
		if not model or model.Name == "Rug" or model.Name == "Floor" then
			return hit.Position.Y
		end
		table.insert(skip, model)
	end
	return 0
end

local function buildCrochetRug(m: Model)
	local rings = { { 4.4, rgb(214, 110, 120) }, { 3.6, rgb(250, 240, 226) }, { 2.7, rgb(250, 210, 110) }, { 1.8, rgb(250, 240, 226) }, { 1, rgb(150, 190, 220) } }
	local base = Vector3.new(RUG_POS.X, floorTop(), RUG_POS.Z)
	for i, r in rings do
		part(m, Vector3.new(0.04, r[1], r[1]), CFrame.new(base + Vector3.new(0, 0.01 + i * 0.008, 0)) * CFrame.Angles(0, 0, math.rad(90)), r[2], {
			Shape = Enum.PartType.Cylinder,
			Material = Enum.Material.Fabric,
		})
	end
end

-- Bandeirinhas da Tia Bia: em cima da porta, só na Festa Junina
local function buildBiaFlags(m: Model)
	if not FriendDecor.seasonActive("Junina") then
		return
	end
	local z = Layout.Room.MinZ + 0.3
	local x0, x1, y = Layout.DoorX - 2.6, Layout.DoorX + 2.6, 10
	local colors = { rgb(214, 70, 70), rgb(250, 200, 60), rgb(80, 150, 220), rgb(110, 190, 110), rgb(240, 130, 160) }
	local n = 11
	for i = 0, n - 1 do
		local t = (i + 0.5) / n
		local x = x0 + (x1 - x0) * t
		local sag = 0.6 * math.sin(math.pi * t)
		local cf = CFrame.new(x, y - sag - 0.25, z) * CFrame.Angles(0, 0, math.rad(45))
		part(m, Vector3.new(0.36, 0.36, 0.03), cf, colors[i % #colors + 1])
	end
	for i = 0, 9 do
		local t0, t1 = i / 10, (i + 1) / 10
		local a = Vector3.new(x0 + (x1 - x0) * t0, y - 0.6 * math.sin(math.pi * t0), z)
		local b = Vector3.new(x0 + (x1 - x0) * t1, y - 0.6 * math.sin(math.pi * t1), z)
		part(m, Vector3.new(0.03, 0.03, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), rgb(90, 70, 60))
	end
end

-- Pilha de livros da Juju: no chão, do lado da estante do fundo
local BOOKS_POS = Vector3.new(-11.9, 0, Layout.Room.MinZ + 0.9)

local function buildBookPile(m: Model)
	local colors = { rgb(214, 90, 90), rgb(110, 150, 210), rgb(240, 200, 90), rgb(110, 170, 110), rgb(200, 140, 200), rgb(230, 150, 90), rgb(150, 120, 200) }
	local y = 0
	local rng = Random.new(42)
	for _, c in colors do
		local h = rng:NextNumber(0.18, 0.28)
		local w, d = rng:NextNumber(0.85, 1.1), rng:NextNumber(0.6, 0.75)
		local cf = CFrame.new(BOOKS_POS + Vector3.new(rng:NextNumber(-0.08, 0.08), y + h / 2, 0)) * CFrame.Angles(0, math.rad(rng:NextNumber(-14, 14)), 0)
		part(m, Vector3.new(w, h, d), cf, c)
		part(m, Vector3.new(0.02, h - 0.06, d - 0.06), cf * CFrame.new(w / 2 + 0.005, 0, 0), rgb(250, 242, 222)) -- páginas
		y += h
	end
end

------------------------------------------------------------------

function FriendDecor.start()
	Decor.Focus.FriendMural = { Vector3.new(-6, 7.5, -3), MURAL_CENTER }
	Decor.Focus.RexPlush = { Vector3.new(3.8, 6, 5.2), REX_POS + Vector3.new(0, 0.4, 0) }
	Decor.Focus.PaintingCafe = { Vector3.new(-8, 7.5, -9), PAINTING_POS }
	Decor.Focus.PaintingSunset = Decor.Focus.PaintingCafe
	Decor.Focus.GuitarWall = { Vector3.new(4, 6, -12), GUITAR_POS + Vector3.new(0, 0.6, 0) }
	Decor.Focus.SkullCandles = { Vector3.new(6.5, 6, 5.2), SKULL_POS + Vector3.new(0, 0.4, 0) }
	Decor.Focus.Domino = { Vector3.new(-9, 6.5, -1), DOMINO_POS }
	Decor.Focus.CrochetRug = { Vector3.new(-5, 7.5, -6), RUG_POS }
	Decor.Focus.BiaFlags = { Vector3.new(6, 7, -12), Vector3.new(Layout.DoorX, 9.6, Layout.Room.MinZ) }
	Decor.Focus.BookPile = { Vector3.new(-9, 5, -15), BOOKS_POS + Vector3.new(0, 0.6, 0) }
	Decor.register("FriendMural", buildMural)
	Decor.register("RexPlush", buildRex)
	Decor.register("PaintingCafe", buildPainting(Sprites.PaintingCafe))
	Decor.register("PaintingSunset", buildPainting(Sprites.PaintingSunset))
	Decor.register("GuitarWall", buildGuitar)
	Decor.register("SkullCandles", buildSkull)
	Decor.register("Domino", buildDomino)
	Decor.register("CrochetRug", buildCrochetRug)
	Decor.register("BiaFlags", buildBiaFlags)
	Decor.register("BookPile", buildBookPile)
	-- item novo no mural ou época ligada/desligada (tema da fachada ou decoração do grupo): refaz o mural e os
	-- presentes que só aparecem na época
	local last = ""
	local function refresh()
		local seasons = {}
		for name in Stories.Seasons do
			if FriendDecor.seasonActive(name) then
				table.insert(seasons, name)
			end
		end
		table.sort(seasons)
		local key = table.concat(peek(State.Mural) :: { string }, ",") .. "|" .. table.concat(seasons, ",")
		if key ~= last then
			last = key
			Decor.rebuild("FriendMural")
			Decor.rebuild("SkullCandles")
			Decor.rebuild("BiaFlags")
		end
	end
	State.scope:Observer(State.Mural):onChange(refresh)
	State.scope:Observer(State.Theme):onChange(refresh)
	State.scope:Observer(State.Owned):onChange(refresh)
	State.scope:Observer(State.Hidden):onChange(refresh)
end

-- Show do Leonardo no café (conversa final do arco): a música dele até o fim do expediente
function FriendDecor.concert(event: string)
	if event == "Concert" then
		Radio.special(FriendDecor.LeoSong)
	elseif event == "ConcertSlow" then
		Radio.special(FriendDecor.LeoSongSlow)
	end
end

return FriendDecor
