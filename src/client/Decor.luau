--!strict
-- Decoração comprada na loja, construída com Parts só para o jogador (cada um tem o seu café).
-- Alguns itens têm animaçãozinha: gato respirando, disco girando, fogo piscando, lanternas balançando,
-- pisca-pisca de Natal, abóboras tremulando, fantasminhas flutuando, coelhinho espiando da planta, múmia passando
-- lá fora, mão de zumbi na janela, gorro no gato, duende espiando, sombrinhas girando, balões juninos.
-- Cada uma pode ser desligada na loja (Decor.setHidden).
-- Clicar no gato faz carinho: ele mia e solta um balãozinho de coração. O gato tem várias pelagens (Decor.CatCoats).
-- Prêmios das metas semanais: varal de estrelinhas, troféu na estante e coroinha do gato.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Layout = require(ReplicatedStorage.Shared.Layout)
local Sfx = require(script.Parent.Sfx)
local Bubble = require(script.Parent.UI.Bubble)

local rgb = Color3.fromRGB
local Decor = {}

local container: Folder
local built: { [string]: Model } = {}
local animators: { { Id: string, Fn: (t: number) -> () } } = {}
local appearing: { [string]: boolean } = {}
local currentId = ""
-- partes clicáveis no mundo: parte -> o que fazer no clique
local clickables: { [BasePart]: () -> () } = {}

local function addAnimator(fn: (t: number) -> ())
	table.insert(animators, { Id = currentId, Fn = fn })
end

-- Para onde a câmera olha quando a decoração é comprada: { câmera, alvo }
Decor.Focus = {
	Rug = { Vector3.new(7.5, 7.5, -3), Vector3.new(12.5, 0.5, -11.5) },
	HangingPlants = { Vector3.new(-3, 7.5, -8), Vector3.new(-3, 10, -19.8) },
	Paintings = { Vector3.new(7, 7.5, -12), Vector3.new(17.8, 7, -14) },
	Cat = { Vector3.new(0.5, 7.2, 5.5), Vector3.new(-2.6, 5.4, 0) },
	Lanterns = { Vector3.new(-1, 6.5, 3), Vector3.new(-1, 9.6, -10) },
	Record = { Vector3.new(10, 6, -7), Vector3.new(16.8, 3, -12.5) },
	Stove = { Vector3.new(-6, 5.5, -11), Vector3.new(-12, 2.2, -19.8) },
	ChristmasTree = { Vector3.new(-8, 6.5, -4), Vector3.new(-15.2, 3.8, -12.5) },
	ChristmasWreath = { Vector3.new(3.2, 8.5, 7), Vector3.new(0, 7.5, -16) },
	ChristmasGarland = { Vector3.new(2, 8, 2), Vector3.new(0, 12, -9) },
	ChristmasCandles = { Vector3.new(3, 6.6, 5.5), Vector3.new(2.9, 3.7, 1.1) },
	ChristmasRug = { Vector3.new(7.5, 7.5, -3), Vector3.new(12.5, 0.5, -11.5) },
	HalloweenPumpkins = { Vector3.new(10, 4.5, -13), Vector3.new(12.6, 1, -20.5) },
	HalloweenWall = { Vector3.new(3.2, 8.5, 7), Vector3.new(4, 9.5, -16) },
	HalloweenWebs = { Vector3.new(3.2, 8.5, 7), Vector3.new(2, 8, -12) },
	HalloweenGhosts = { Vector3.new(0.5, 8.5, 2), Vector3.new(-1.5, 11.2, -6.5) },
	EasterWreath = { Vector3.new(5, 6.5, -14), Vector3.new(5.45, 7.2, -21.8) },
	EasterBunting = { Vector3.new(1, 8, -3), Vector3.new(0, 12.2, -14) },
	EasterBasket = { Vector3.new(6, 6.2, 5), Vector3.new(7.55, 3.9, 0.55) },
	EasterWindowGarland = { Vector3.new(3.2, 8.5, 7), Vector3.new(0, 8.5, -16) },
	EasterPlantBunny = { Vector3.new(-6.5, 5.6, 6.5), Vector3.new(-9, 3.8, 1.5) },
	EasterFootprints = { Vector3.new(4, 9, 2), Vector3.new(5, 0, -13) },
	ChristmasCatHat = { Vector3.new(0.5, 7.2, 5.5), Vector3.new(-2.6, 5.8, 0) },
	HalloweenMummy = { Vector3.new(2, 8, 2), Vector3.new(-18, 6.5, -8) },
	HalloweenZombieHand = { Vector3.new(5, 7.5, 2), Vector3.new(18, 6.5, -5) },
	LoveCatTiara = { Vector3.new(0.5, 7.2, 5.5), Vector3.new(-2.6, 5.8, 0) },
	LoveCounterCards = { Vector3.new(2, 7, 5), Vector3.new(1.8, 3.5, -0.2) },
	LoveWallFrames = { Vector3.new(3.2, 8.5, 7), Vector3.new(-4, 8, -16) },
	LoveRug = { Vector3.new(7.5, 7.5, -3), Vector3.new(12.5, 0.5, -11.5) },
	LoveWindowHearts = { Vector3.new(3.2, 8.5, 7), Vector3.new(0, 8.5, -16) },
	LoveHeartBunting = { Vector3.new(2, 7.5, 5), Vector3.new(0, 12.3, -4) },
	PatrickCatHat = { Vector3.new(0.5, 7.2, 5.5), Vector3.new(-2.6, 5.8, 0) },
	PatrickCauldron = { Vector3.new(0.5, 6.8, 5), Vector3.new(-0.5, 3.8, 0) },
	PatrickCloverBunting = { Vector3.new(2, 8, 2), Vector3.new(0, 12, -11.5) },
	PatrickRug = { Vector3.new(7.5, 7.5, -3), Vector3.new(12.5, 0.5, -11.5) },
	PatrickWindowClovers = { Vector3.new(3.2, 8.5, 7), Vector3.new(0, 8, -16) },
	PatrickLeprechaun = { Vector3.new(2, 8, 2), Vector3.new(-18, 6.3, -14) },
	CarnivalCatMask = { Vector3.new(0.5, 7.2, 5.5), Vector3.new(-2.6, 5.8, 0) },
	CarnivalTambourine = { Vector3.new(1.5, 6.8, 5), Vector3.new(1, 3.6, 0.3) },
	CarnivalConfetti = { Vector3.new(4, 9, 2), Vector3.new(0, 0, -12) },
	CarnivalStreamers = { Vector3.new(1, 8, 2), Vector3.new(0, 12, -12) },
	CarnivalWindowMasks = { Vector3.new(3.2, 8.5, 7), Vector3.new(0, 7.5, -16) },
	CarnivalUmbrellas = { Vector3.new(2, 8, 2), Vector3.new(0, 11, -10) },
	JuninaCatHat = { Vector3.new(0.5, 7.2, 5.5), Vector3.new(-2.6, 5.8, 0) },
	JuninaCounterBasket = { Vector3.new(3.5, 6.8, 5), Vector3.new(3.2, 3.8, 0.2) },
	JuninaWallDaisies = { Vector3.new(3.2, 8.5, 7), Vector3.new(-2, 8, -16) },
	JuninaRug = { Vector3.new(7.5, 7.5, -3), Vector3.new(12.5, 0.5, -11.5) },
	JuninaFlags = { Vector3.new(2, 8, 4), Vector3.new(0, 12, -9.5) },
	JuninaWindowBalloons = { Vector3.new(3.2, 8.5, 7), Vector3.new(0, 8.5, -16) },
	LoveTablecloth = { Vector3.new(8.5, 6.8, 1.5), Vector3.new(14, 3.2, -5) },
	LoveCenterpiece = { Vector3.new(8.5, 6.8, 1.5), Vector3.new(14, 3.2, -5) },
	PatrickTablecloth = { Vector3.new(8.5, 6.8, 1.5), Vector3.new(14, 3.2, -5) },
	PatrickCenterpiece = { Vector3.new(8.5, 6.8, 1.5), Vector3.new(14, 3.2, -5) },
	JuninaTablecloth = { Vector3.new(8.5, 6.8, 1.5), Vector3.new(14, 3.2, -5) },
	JuninaCenterpiece = { Vector3.new(8.5, 6.8, 1.5), Vector3.new(14, 3.2, -5) },
	EasterTablecloth = { Vector3.new(8.5, 6.8, 1.5), Vector3.new(14, 3.2, -5) },
	EasterCenterpiece = { Vector3.new(8.5, 6.8, 1.5), Vector3.new(14, 3.2, -5) },
	HalloweenTablecloth = { Vector3.new(8.5, 6.8, 1.5), Vector3.new(14, 3.2, -5) },
	HalloweenCenterpiece = { Vector3.new(8.5, 6.8, 1.5), Vector3.new(14, 3.2, -5) },
	ChristmasTablecloth = { Vector3.new(8.5, 6.8, 1.5), Vector3.new(14, 3.2, -5) },
	ChristmasCenterpiece = { Vector3.new(8.5, 6.8, 1.5), Vector3.new(14, 3.2, -5) },
	CarnivalTablecloth = { Vector3.new(8.5, 6.8, 1.5), Vector3.new(14, 3.2, -5) },
	CarnivalCenterpiece = { Vector3.new(8.5, 6.8, 1.5), Vector3.new(14, 3.2, -5) },
	HalloweenCatHorns = { Vector3.new(0.5, 7.2, 5.5), Vector3.new(-2.6, 5.8, 0) },
	EasterCatEars = { Vector3.new(0.5, 7.2, 5.5), Vector3.new(-2.6, 5.8, 0) },
	WeeklyStarLights = { Vector3.new(2, 7.5, 7), Vector3.new(0, 11.4, -2) },
	WeeklyTrophy = { Vector3.new(-9.5, 8.2, -13), Vector3.new(-15.2, 8.7, -21.2) },
	WeeklyCatCrown = { Vector3.new(0.5, 7.2, 5.5), Vector3.new(-2.6, 5.8, 0) },
} :: { [string]: { Vector3 } }

local function part(parent: Instance, size: Vector3, cf: CFrame | Vector3, color: Color3, props: { [string]: any }?): BasePart
	local p = Instance.new("Part")
	if props and props.Shape then
		p.Shape = props.Shape
	end
	p.Anchored = true
	p.CanCollide = false
	p.Size = size
	p.CFrame = if typeof(cf) == "Vector3" then CFrame.new(cf) else cf
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if props then
		for k, v in props do
			if k ~= "Shape" then
				(p :: any)[k] = v
			end
		end
	end
	p.Parent = parent
	return p
end

local function upright(pos: Vector3): CFrame
	return CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
end

local BUILDERS: { [string]: (Model) -> () } = {}

BUILDERS.Rug = function(m)
	local c = Vector3.new(12.5, 0, -11.5)
	part(m, Vector3.new(7, 0.1, 5), c + Vector3.new(0, 0.05, 0), rgb(214, 110, 100))
	part(m, Vector3.new(6, 0.12, 4), c + Vector3.new(0, 0.06, 0), rgb(246, 210, 130))
	part(m, Vector3.new(5, 0.14, 3), c + Vector3.new(0, 0.07, 0), rgb(214, 110, 100))
	for i = -2, 2 do
		part(m, Vector3.new(0.6, 0.15, 0.6), c + Vector3.new(i * 0.9, 0.08, 0), rgb(250, 244, 230))
	end
	for x = -3, 3 do
		part(m, Vector3.new(0.2, 0.08, 0.5), c + Vector3.new(x, 0.04, 2.7), rgb(250, 244, 230))
		part(m, Vector3.new(0.2, 0.08, 0.5), c + Vector3.new(x, 0.04, -2.7), rgb(250, 244, 230))
	end
end

BUILDERS.HangingPlants = function(m)
	local greens = { rgb(96, 150, 84), rgb(134, 186, 104), rgb(66, 116, 64) }
	for i, x in { -10, -5.5, -1, 3.5 } do
		local top = Layout.Room.Height
		local y = 11.4 - (i % 2) * 0.6
		local z = Layout.Room.MinZ + 2.2
		part(m, Vector3.new(0.08, top - y, 0.08), Vector3.new(x, (top + y) / 2 + 0.4, z), rgb(60, 50, 44))
		part(m, Vector3.new(0.9, 1, 1), upright(Vector3.new(x, y, z)), rgb(196, 110, 76), { Shape = Enum.PartType.Cylinder })
		part(m, Vector3.new(1.2, 0.5, 1.2), Vector3.new(x, y + 0.6, z), greens[1])
		for v = 1, 4 do
			local dx = (v - 2.5) * 0.35
			local len = 1 + (v % 3) * 0.6
			part(m, Vector3.new(0.25, len, 0.25), Vector3.new(x + dx, y - 0.4 - len / 2, z + ((v % 2) - 0.5) * 0.4), greens[(v % 3) + 1])
		end
	end
end

BUILDERS.Paintings = function(m)
	local specs = {
		{ z = Layout.Room.MinZ + 3, color = rgb(170, 210, 230), accent = rgb(255, 210, 100) },
		{ z = -8, color = rgb(250, 214, 200), accent = rgb(214, 110, 100) },
	}
	for _, spec in specs do
		local x = Layout.Room.MaxX - 0.15
		local cf = CFrame.new(x, 7, spec.z) * CFrame.Angles(0, math.rad(-90), 0)
		part(m, Vector3.new(2.8, 2.2, 0.15), cf, rgb(92, 58, 40))
		part(m, Vector3.new(2.4, 1.8, 0.18), cf * CFrame.new(0, 0, 0.02), spec.color)
		part(m, Vector3.new(1.6, 0.6, 0.2), cf * CFrame.new(-0.2, -0.4, 0.03), rgb(120, 176, 100))
		part(m, Vector3.new(0.5, 0.5, 0.2), cf * CFrame.new(0.6, 0.4, 0.03), spec.accent)
	end
end

-- Pelagens do gatinho (ids em Catalog.CatColors). Fur = corpo/cabeça/orelhas; Stripes = listras (opcional);
-- Patches = manchas extras (tamanho, posição no espaço do gato, cor, se mexe com a cabeça).
type Patch = { Size: Vector3, At: Vector3, Color: Color3, Head: boolean? }
type Coat = {
	Fur: Color3,
	Stripes: Color3?,
	Tail: Color3,
	Muzzle: Color3,
	Paws: Color3,
	Eyes: Color3,
	Ears: { Color3 }?, -- cor de cada orelha (esquerda, direita); padrão = Fur
	Patches: { Patch }?,
	Swatch: { { Color3 } }, -- quadradinho do pop-up: faixas verticais de cor (cada faixa: cores de cima pra baixo)
}

local CAT_WHITE = rgb(246, 244, 240)
local CAT_BLACK = rgb(44, 42, 50)
local CAT_ORANGE = rgb(236, 150, 72)
local CAT_EYES = rgb(40, 30, 34)
local CAT_EYES_DARK = rgb(150, 140, 150) -- olhinhos fechados visíveis em pelo escuro

Decor.CatCoats = {
	Gray = {
		Fur = rgb(160, 160, 172),
		Stripes = rgb(96, 96, 110),
		Tail = rgb(96, 96, 110),
		Muzzle = CAT_WHITE,
		Paws = CAT_WHITE,
		Eyes = CAT_EYES,
		Swatch = { { rgb(160, 160, 172) }, { rgb(96, 96, 110) }, { rgb(160, 160, 172) }, { rgb(96, 96, 110) } },
	},
	Orange = {
		Fur = CAT_ORANGE,
		Stripes = rgb(200, 104, 44),
		Tail = rgb(200, 104, 44),
		Muzzle = CAT_WHITE,
		Paws = CAT_WHITE,
		Eyes = CAT_EYES,
		Swatch = { { CAT_ORANGE }, { rgb(200, 104, 44) }, { CAT_ORANGE }, { rgb(200, 104, 44) } },
	},
	Black = {
		Fur = CAT_BLACK,
		Tail = CAT_BLACK,
		Muzzle = rgb(62, 60, 70),
		Paws = CAT_BLACK,
		Eyes = CAT_EYES_DARK,
		Swatch = { { CAT_BLACK } },
	},
	White = {
		Fur = CAT_WHITE,
		Tail = CAT_WHITE,
		Muzzle = rgb(255, 255, 255),
		Paws = CAT_WHITE,
		Eyes = CAT_EYES,
		Swatch = { { CAT_WHITE } },
	},
	Calico = {
		Fur = CAT_WHITE,
		Tail = CAT_ORANGE,
		Muzzle = rgb(255, 255, 255),
		Paws = CAT_WHITE,
		Eyes = CAT_EYES,
		Ears = { CAT_BLACK, CAT_ORANGE },
		Patches = {
			{ Size = Vector3.new(0.55, 0.5, 0.94), At = Vector3.new(-0.5, 0.57, 0), Color = CAT_BLACK },
			{ Size = Vector3.new(0.45, 0.4, 0.94), At = Vector3.new(0.05, 0.62, 0), Color = CAT_ORANGE },
			{ Size = Vector3.new(0.4, 0.2, 0.79), At = Vector3.new(0.65, 1.04, 0.15), Color = CAT_BLACK, Head = true },
			{ Size = Vector3.new(0.4, 0.2, 0.79), At = Vector3.new(1.05, 1.04, 0.15), Color = CAT_ORANGE, Head = true },
		},
		Swatch = { { CAT_BLACK, CAT_WHITE }, { CAT_WHITE }, { CAT_ORANGE, CAT_WHITE } },
	},
	Tuxedo = {
		Fur = CAT_BLACK,
		Tail = CAT_BLACK,
		Muzzle = CAT_WHITE,
		Paws = CAT_WHITE,
		Eyes = CAT_EYES_DARK,
		Patches = {
			-- peitinho branco embaixo da carinha; a máscara preta é a própria cabeça
			{ Size = Vector3.new(0.7, 0.55, 0.1), At = Vector3.new(0.75, 0.3, 0.43), Color = CAT_WHITE },
			{ Size = Vector3.new(0.7, 0.2, 0.1), At = Vector3.new(0.85, 0.48, 0.5), Color = CAT_WHITE, Head = true },
		},
		Swatch = { { CAT_BLACK }, { CAT_BLACK, CAT_WHITE }, { CAT_BLACK } },
	},
	-- pelagens exclusivas das metas semanais (Catalog.CatColors[].Weekly)
	Siamese = {
		Fur = rgb(242, 228, 206),
		Tail = rgb(98, 68, 54),
		Muzzle = rgb(112, 80, 64),
		Paws = rgb(98, 68, 54),
		Eyes = CAT_EYES,
		Ears = { rgb(98, 68, 54), rgb(98, 68, 54) },
		Patches = {
			-- mascarinha escura em volta do focinho
			{ Size = Vector3.new(0.62, 0.36, 0.1), At = Vector3.new(0.85, 0.64, 0.52), Color = rgb(150, 112, 90), Head = true },
		},
		Swatch = { { rgb(98, 68, 54), rgb(242, 228, 206) }, { rgb(242, 228, 206) }, { rgb(98, 68, 54), rgb(242, 228, 206) } },
	},
	Cinnamon = {
		Fur = rgb(188, 114, 72),
		Stripes = rgb(136, 76, 46),
		Tail = rgb(136, 76, 46),
		Muzzle = rgb(246, 226, 200),
		Paws = rgb(246, 226, 200),
		Eyes = CAT_EYES,
		Swatch = { { rgb(188, 114, 72) }, { rgb(136, 76, 46) }, { rgb(188, 114, 72) }, { rgb(136, 76, 46) } },
	},
	Lavender = {
		Fur = rgb(204, 186, 238),
		Stripes = rgb(168, 146, 218),
		Tail = rgb(168, 146, 218),
		Muzzle = CAT_WHITE,
		Paws = CAT_WHITE,
		Eyes = CAT_EYES,
		Swatch = { { rgb(204, 186, 238) }, { rgb(168, 146, 218) }, { rgb(204, 186, 238) }, { rgb(168, 146, 218) } },
	},
} :: { [string]: Coat }

local catColor = "Gray" -- pelagem escolhida
local builtCatColor = "" -- pelagem do gato que está no balcão agora

local CAT_BASE = Vector3.new(-3, Layout.CounterHeight + 1.63, Layout.CounterZ - 0.1)
local CAT_S = 1.3
local CAT_HEAD = CFrame.new(CAT_BASE + Vector3.new(0.85, 0.75, 0.15) * CAT_S) -- cabeça do gato parada (o gorro vai nela)
local catHead: BasePart? = nil -- cabeça do gato que está no balcão agora (o gorro acompanha)

-- Monta o gatinho (pelagem `coatId`) em `m`, deitado em cima da vitrine. Retorna a cabeça e a animação de respirar.
local function buildCat(m: Model, coatId: string): (BasePart, (t: number) -> (), (x: number, y: number, z: number) -> Vector3)
	local coat = Decor.CatCoats[coatId] or Decor.CatCoats.Gray
	local base = CAT_BASE
	local S = CAT_S
	local fur = coat.Fur
	local function at(x: number, y: number, z: number): Vector3
		return base + Vector3.new(x, y, z) * S
	end
	local body = part(m, Vector3.new(1.6, 0.8, 0.9) * S, at(0, 0.4, 0), fur)
	local head = part(m, Vector3.new(0.85, 0.75, 0.75) * S, at(0.85, 0.75, 0.15), fur)
	local muzzle = part(m, Vector3.new(0.45, 0.25, 0.1) * S, at(0.85, 0.6, 0.55), coat.Muzzle)
	local nose = part(m, Vector3.new(0.12, 0.08, 0.06) * S, at(0.85, 0.7, 0.6), rgb(240, 140, 150))
	local eyes = {}
	for _, dx in { -0.2, 0.2 } do
		table.insert(eyes, part(m, Vector3.new(0.16, 0.05, 0.05) * S, at(0.85 + dx, 0.88, 0.54), coat.Eyes)) -- olhinhos fechados
	end
	local ears = {}
	for i, dx in { -0.25, 0.25 } do
		table.insert(ears, part(m, Vector3.new(0.22, 0.28, 0.2) * S, at(0.85 + dx, 1.25, 0.15), if coat.Ears then coat.Ears[i] else fur))
		table.insert(ears, part(m, Vector3.new(0.12, 0.16, 0.05) * S, at(0.85 + dx, 1.22, 0.26), rgb(240, 170, 180)))
	end
	if coat.Stripes then
		for i = -1, 1 do
			part(m, Vector3.new(0.2, 0.84, 0.94) * S, at(i * 0.35 - 0.1, 0.4, 0), coat.Stripes)
		end
	end
	local headParts = { head, muzzle, nose, eyes[1], eyes[2], ears[1], ears[2], ears[3], ears[4] }
	local bodyParts = { body }
	for _, patch in coat.Patches or {} do
		local p = part(m, patch.Size * S, at(patch.At.X, patch.At.Y, patch.At.Z), patch.Color)
		table.insert(if patch.Head then headParts else bodyParts, p)
	end
	part(m, Vector3.new(1.2, 0.1, 0.1) * S, at(-0.3, 0.1, 0.46), coat.Paws) -- patinhas
	local tail = part(m, Vector3.new(0.9, 0.22, 0.22) * S, at(-0.95, 0.2, 0.35), coat.Tail)

	local head0 = {}
	for i, p in headParts do
		head0[i] = p.CFrame
	end
	local body0 = {}
	for i, p in bodyParts do
		body0[i] = p.CFrame
	end
	local t0 = tail.CFrame
	local function animate(t: number)
		local breathe = math.sin(t * 1.6) * 0.04
		for i, p in bodyParts do
			p.CFrame = body0[i] + Vector3.new(0, breathe, 0)
		end
		for i, p in headParts do
			p.CFrame = head0[i] + Vector3.new(0, breathe * 0.6, 0)
		end
		tail.CFrame = t0 * CFrame.Angles(0, math.sin(t * 1.2) * 0.25, 0)
	end
	return head, animate, at
end

BUILDERS.Cat = function(m)
	-- gatinho dormindo em cima da vitrine de doces, carinha virada pra câmera (+Z), na pelagem escolhida
	local head, animate, at = buildCat(m, catColor)
	builtCatColor = catColor
	catHead = head
	local S = 1.3

	-- carinho: área invisível cobrindo o gato inteiro, clique = miado + coração
	local hitbox = part(m, Vector3.new(2.6, 1.7, 1.4) * S, at(0.05, 0.7, 0.15), head.Color, { Transparency = 1 })
	hitbox.Name = "PetArea"
	local heart: BillboardGui? = nil
	local lastPet = 0
	clickables[hitbox] = function()
		local now = os.clock()
		if now - lastPet < 0.4 or appearing.Cat then
			return
		end
		lastPet = now
		Sfx.play("Meow")
		if heart then
			Bubble.pop(heart)
		end
		local b = Bubble.love(head)
		heart = b
		task.delay(1.6, function()
			if heart == b then
				heart = nil
				Bubble.pop(b)
			end
		end)
	end

	addAnimator(animate)
end

BUILDERS.Lanterns = function(m)
	local colors = { rgb(250, 150, 120), rgb(246, 210, 130), rgb(170, 210, 150), rgb(200, 170, 230) }
	local lanterns = {}
	for i = 0, 6 do
		local x = -13 + i * 4
		local y = 9.4 + (i % 2) * 0.5
		local z = -10
		part(m, Vector3.new(0.06, Layout.Room.Height - y, 0.06), Vector3.new(x, (Layout.Room.Height + y) / 2, z), rgb(60, 50, 44))
		local body = part(m, Vector3.new(1.2, 1.3, 1.3), upright(Vector3.new(x, y, z)), colors[i % #colors + 1], {
			Shape = Enum.PartType.Cylinder,
			Transparency = 0.15,
		})
		local core = part(m, Vector3.new(0.5, 0.5, 0.5), Vector3.new(x, y, z), rgb(255, 214, 150), { Material = Enum.Material.Neon, Shape = Enum.PartType.Ball })
		if i % 2 == 0 then
			local l = Instance.new("PointLight")
			l.Range = 9
			l.Brightness = 0.5
			l.Color = colors[i % #colors + 1]
			l.Parent = core
		end
		table.insert(lanterns, { body = body, core = core, cf = body.CFrame, ccf = core.CFrame, phase = i })
	end
	addAnimator(function(t)
		for _, l in lanterns do
			local sway = CFrame.Angles(math.sin(t * 0.9 + l.phase) * 0.05, 0, 0)
			l.body.CFrame = l.cf * sway
			l.core.CFrame = l.ccf * sway
		end
	end)
end

BUILDERS.Record = function(m)
	local base = Vector3.new(Layout.Room.MaxX - 1.2, 0, -12.5)
	part(m, Vector3.new(1.8, 2.6, 2.8), base + Vector3.new(0, 1.3, 0), rgb(150, 98, 62))
	part(m, Vector3.new(1.9, 0.15, 2.9), base + Vector3.new(0, 2.65, 0), rgb(196, 146, 98))
	for _, dz in { -0.7, 0.7 } do
		part(m, Vector3.new(0.05, 1.8, 1.1), base + Vector3.new(-0.92, 1.2, dz), rgb(120, 78, 52))
	end
	part(m, Vector3.new(1.4, 0.3, 1.8), base + Vector3.new(0, 2.85, 0), rgb(92, 58, 40))
	local disc = part(m, Vector3.new(0.06, 1.3, 1.3), upright(base + Vector3.new(0, 3.03, 0)), rgb(30, 28, 32), { Shape = Enum.PartType.Cylinder })
	local label = part(m, Vector3.new(0.07, 0.4, 0.4), upright(base + Vector3.new(0, 3.04, 0)), rgb(220, 80, 80), { Shape = Enum.PartType.Cylinder })
	part(m, Vector3.new(0.12, 0.12, 0.9), base + Vector3.new(-0.5, 3.1, 0.4), rgb(210, 210, 214))
	-- corneta
	part(m, Vector3.new(0.15, 1.2, 0.15), base + Vector3.new(0.4, 3.6, -0.6), rgb(212, 170, 80))
	part(m, Vector3.new(0.9, 0.9, 0.9), upright(base + Vector3.new(0.4, 4.4, -0.6)) * CFrame.Angles(0, 0, math.rad(25)), rgb(236, 196, 100), {
		Shape = Enum.PartType.Cylinder,
	})
	local d0, l0 = disc.CFrame, label.CFrame
	addAnimator(function(t)
		local spin = CFrame.Angles(t * 3, 0, 0)
		disc.CFrame = d0 * spin
		label.CFrame = l0 * spin
	end)
	-- notinhas musicais subindo
	local note = part(m, Vector3.new(0.25, 0.25, 0.1), base + Vector3.new(0.4, 5, -0.6), rgb(60, 50, 60))
	local n0 = note.CFrame
	addAnimator(function(t)
		local a = (t * 0.5) % 1
		note.CFrame = n0 + Vector3.new(math.sin(t * 3) * 0.3, a * 2, 0)
		note.Transparency = a
	end)
end

BUILDERS.Stove = function(m)
	local base = Vector3.new(-12, 0, Layout.Room.MinZ + 2.2)
	local iron = rgb(76, 76, 86)
	part(m, Vector3.new(2.4, 2.4, 2), base + Vector3.new(0, 1.5, 0), iron)
	part(m, Vector3.new(2.6, 0.2, 2.2), base + Vector3.new(0, 2.8, 0), rgb(60, 60, 68))
	for _, dx in { -1, 1 } do
		for _, dz in { -0.8, 0.8 } do
			part(m, Vector3.new(0.3, 0.4, 0.3), base + Vector3.new(dx, 0.2, dz), rgb(50, 50, 56))
		end
	end
	part(m, Vector3.new(1.4, 1, 0.1), base + Vector3.new(0, 1.4, 1.02), rgb(40, 34, 36))
	local fire = part(m, Vector3.new(1.1, 0.7, 0.12), base + Vector3.new(0, 1.3, 1.03), rgb(255, 150, 60), { Material = Enum.Material.Neon })
	part(m, Vector3.new(0.5, Layout.Room.Height - 2.9, 0.5), base + Vector3.new(0, 2.9 + (Layout.Room.Height - 2.9) / 2, -0.3), iron)
	-- lenha ao lado
	for i = 0, 2 do
		part(m, Vector3.new(1.2, 0.35, 0.35), upright(base + Vector3.new(2, 0.2 + i * 0.35, 0.3 * (i % 2))) * CFrame.Angles(0, 0, math.rad(90)), rgb(120, 76, 50), {
			Shape = Enum.PartType.Cylinder,
		})
	end
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 150, 80)
	light.Range = 12
	light.Brightness = 1
	light.Parent = fire
	addAnimator(function(t)
		local flicker = 0.8 + math.noise(t * 3, 0.5) * 0.6
		light.Brightness = flicker
		fire.Color = rgb(255, 130 + math.floor(math.noise(t * 4) * 40), 60)
	end)
end

---------------------------------------------------------------- festas (Páscoa, Halloween, Natal)
-- Cada enfeite é um item separado: pode ser ligado/desligado na loja (Decor.setHidden).

local NEON = { Material = Enum.Material.Neon, CastShadow = false }
local BALL = { Shape = Enum.PartType.Ball }
local WALL_Z = Layout.Room.MinZ + 0.15 -- enfeites de parede: colados na parede da porta (fundo)
local BEAM_Y = Layout.Room.Height - 0.8 -- parte de baixo das vigas do teto

-- Janelas do café (as mesmas do Scenery). Frame: centro da janela na face de dentro da parede, com +X para a
-- direita de quem olha a janela de dentro e +Z apontando pra dentro da sala. São as que mais aparecem na tela
-- (inclusive no celular), então os enfeites de festa ficam nelas.
type Window = { Frame: CFrame, Width: number, Height: number }
local WINDOWS: { [string]: Window } = {}
-- da esquerda pra direita na tela: lateral esquerda (frente, fundo), fundo (esquerda, direita), lateral direita (fundo, frente)
local WINDOW_ORDER = { "LeftFront", "LeftBack", "BackLeft", "BackRight", "RightBack", "RightFront" }
do
	local R = Layout.Room
	local function add(id: string, center: Vector3, width: number, normal: Vector3)
		WINDOWS[id] = { Frame = CFrame.fromMatrix(center, Vector3.yAxis:Cross(normal), Vector3.yAxis), Width = width, Height = 6.5 }
	end
	add("BackLeft", Vector3.new(-7.5, 7.25, R.MinZ), 7, Vector3.zAxis)
	add("BackRight", Vector3.new(1, 7.25, R.MinZ), 6, Vector3.zAxis)
	add("LeftBack", Vector3.new(R.MinX, 7.25, -13), 6, Vector3.xAxis)
	add("LeftFront", Vector3.new(R.MinX, 7.25, -3), 6, Vector3.xAxis)
	add("RightBack", Vector3.new(R.MaxX, 7.25, -13), 6, -Vector3.xAxis)
	add("RightFront", Vector3.new(R.MaxX, 7.25, -3), 6, -Vector3.xAxis)
end

-- frame de parede (+Z pra dentro da sala) num ponto colado na parede lateral (side = -1 esquerda, 1 direita)
local function sideWall(side: number, y: number, z: number): CFrame
	local normal = Vector3.new(-side, 0, 0)
	return CFrame.fromMatrix(Vector3.new(side * (Layout.Room.MaxX - 0.15), y, z), Vector3.yAxis:Cross(normal), Vector3.yAxis)
end

-- peça fina entre dois pontos (cordões, fios, teias)
local function beam(parent: Instance, a: Vector3, b: Vector3, thick: number, color: Color3, props: { [string]: any }?): BasePart
	local d = b - a
	return part(parent, Vector3.new(thick, thick, d.Magnitude), CFrame.lookAt((a + b) / 2, b), color, props)
end

-- vira a frente (+Z) da peça para a câmera do café
local function faceCamera(pos: Vector3): CFrame
	local cam = Layout.Camera.Position
	return CFrame.new(pos) * CFrame.Angles(0, math.atan2(cam.X - pos.X, cam.Z - pos.Z), 0)
end

-- grupo de peças que se mexe junto em volta de um pivô: guarda a posição de cada uma relativa ao pivô
type Rig = { Pivot: CFrame, Parts: { BasePart }, Rel: { CFrame } }
local function rig(pivot: CFrame, parts: { BasePart }): Rig
	local rel = {}
	for i, p in parts do
		rel[i] = pivot:ToObjectSpace(p.CFrame)
	end
	return { Pivot = pivot, Parts = parts, Rel = rel }
end
local function moveRig(r: Rig, offset: CFrame)
	local pivot = r.Pivot * offset
	for i, p in r.Parts do
		p.CFrame = pivot * r.Rel[i]
	end
end

-- pisca-pisca: cada luzinha passa pelas cores da lista, em passos (só troca quando muda o passo)
local function twinkle(bulbs: { BasePart }, colors: { Color3 }, speed: number)
	local last = -1
	addAnimator(function(t)
		local step = math.floor(t * speed)
		if step == last then
			return
		end
		last = step
		for i, b in bulbs do
			b.Color = colors[(i + step) % #colors + 1]
		end
	end)
end

local XMAS_LIGHTS = { rgb(255, 214, 140), rgb(255, 120, 120), rgb(140, 220, 150), rgb(150, 190, 255) }
local PASTELS = { rgb(246, 178, 200), rgb(250, 226, 140), rgb(166, 206, 240), rgb(176, 226, 190), rgb(204, 182, 240) }

local function gift(m: Model, pos: Vector3, size: Vector3, color: Color3, ribbon: Color3)
	local c = pos + Vector3.new(0, size.Y / 2, 0)
	part(m, size, c, color)
	part(m, Vector3.new(size.X + 0.04, size.Y + 0.02, 0.14), c, ribbon)
	part(m, Vector3.new(0.14, size.Y + 0.02, size.Z + 0.04), c, ribbon)
	part(m, Vector3.new(0.34, 0.18, 0.34), CFrame.new(pos + Vector3.new(0, size.Y + 0.09, 0)) * CFrame.Angles(0, math.rad(45), 0), ribbon)
end

-- Árvore de Natal: no canto da esquerda, na frente da janela de trás (longe do caminho dos clientes)
BUILDERS.ChristmasTree = function(m)
	local base = Vector3.new(-15.2, 0, -12.5)
	part(m, Vector3.new(1.7, 1, 1.7), base + Vector3.new(0, 0.5, 0), rgb(196, 70, 64)) -- vaso
	part(m, Vector3.new(1.9, 0.2, 1.9), base + Vector3.new(0, 1.05, 0), rgb(236, 220, 196))
	part(m, Vector3.new(0.6, 0.7, 0.6), base + Vector3.new(0, 1.45, 0), rgb(110, 70, 46)) -- tronco
	local greens = { rgb(66, 130, 80), rgb(84, 150, 92) }
	local balls = { rgb(214, 70, 70), rgb(240, 196, 90), rgb(110, 150, 220), rgb(236, 236, 240) }
	local faces = { Vector3.new(0, 0, 1), Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, -1) }
	local bulbs = {}
	-- andares (largura, altura, centro Y), do maior pro menor
	local tiers = { { 3.3, 1.3, 2.4 }, { 2.7, 1.2, 3.5 }, { 2.1, 1.1, 4.5 }, { 1.5, 1, 5.4 }, { 0.8, 0.9, 6.2 } }
	for i, tier in tiers do
		local w, h, y = tier[1], tier[2], tier[3]
		part(m, Vector3.new(w, h, w), base + Vector3.new(0, y, 0), greens[i % 2 + 1])
		-- galhos mais largos embaixo de cada andar: dá a silhueta de pinheirinho
		part(m, Vector3.new(w + 0.5, 0.3, w + 0.5), base + Vector3.new(0, y - h / 2 + 0.15, 0), rgb(54, 108, 70))
		if i == #tiers then
			continue
		end
		for k, dir in faces do
			local side = Vector3.new(dir.Z, 0, -dir.X)
			local off = ((k + i) % 3 - 1) * w * 0.25
			local at = base + Vector3.new(0, y - 0.15, 0) + dir * (w / 2 + 0.08) + side * off
			part(m, Vector3.new(0.38, 0.38, 0.38), at, balls[(i + k) % #balls + 1], BALL)
			for _, s in { -1, 1 } do
				local b = part(m, Vector3.new(0.2, 0.2, 0.2), base + Vector3.new(0, y + h * 0.25, 0) + dir * (w / 2 + 0.06) + side * (s * w * 0.3), XMAS_LIGHTS[1], NEON)
				table.insert(bulbs, b)
			end
		end
	end
	-- estrela no topo (dois quadrados girando devagar) com luz
	local starAt = base + Vector3.new(0, 7.15, 0)
	local star1 = part(m, Vector3.new(0.75, 0.75, 0.2), CFrame.new(starAt) * CFrame.Angles(0, 0, math.rad(45)), rgb(255, 214, 90), NEON)
	local star2 = part(m, Vector3.new(0.75, 0.75, 0.2), starAt, rgb(255, 236, 150), NEON)
	local glow = Instance.new("PointLight")
	glow.Color = rgb(255, 214, 140)
	glow.Range = 10
	glow.Brightness = 0.7
	glow.Parent = star1
	-- presentes embaixo
	gift(m, base + Vector3.new(1.9, 0, 1.2), Vector3.new(0.9, 0.7, 0.9), rgb(214, 90, 90), rgb(250, 230, 160))
	gift(m, base + Vector3.new(1.1, 0, 2.2), Vector3.new(0.7, 0.5, 0.7), rgb(120, 170, 220), rgb(246, 246, 246))
	gift(m, base + Vector3.new(-0.4, 0, 2.1), Vector3.new(0.6, 0.6, 0.6), rgb(150, 200, 130), rgb(214, 90, 90))

	twinkle(bulbs, XMAS_LIGHTS, 1.5)
	addAnimator(function(t)
		local spin = CFrame.Angles(0, t * 0.8, 0)
		star1.CFrame = CFrame.new(starAt) * spin * CFrame.Angles(0, 0, math.rad(45))
		star2.CFrame = CFrame.new(starAt) * spin
		glow.Brightness = 0.6 + math.sin(t * 2) * 0.2
	end)
end

-- guirlanda pendurada por uma fita no meio da janela (na frente do vidro); as luzinhas vão para `bulbs`
local function xmasWreath(m: Model, frame: CFrame, bulbs: { BasePart })
	local c = frame * CFrame.new(0, 1.05, 0.5)
	local function at(x: number, y: number, z: number): CFrame
		return c * CFrame.new(x, y, z)
	end
	part(m, Vector3.new(0.22, 0.9, 0.06), at(0, 1.65, 0), rgb(214, 64, 64)) -- fita até o topo da janela
	part(m, Vector3.new(0.5, 0.16, 0.2), at(0, 2.05, 0), rgb(186, 50, 54))
	local greens = { rgb(66, 130, 80), rgb(84, 150, 92), rgb(54, 108, 70) }
	local red = rgb(214, 64, 64)
	for i = 0, 11 do
		local a = i / 12 * math.pi * 2
		local dx, dy = math.cos(a), math.sin(a)
		part(m, Vector3.new(0.75, 0.55, 0.3), at(dx, dy, 0) * CFrame.Angles(0, 0, a + math.pi / 2), greens[i % 3 + 1])
		part(m, Vector3.new(0.45, 0.35, 0.32), at(dx * 1.3, dy * 1.3, 0) * CFrame.Angles(0, 0, a + 0.5), greens[(i + 1) % 3 + 1])
		if i % 3 == 0 then
			part(m, Vector3.new(0.2, 0.2, 0.2), at(dx * 0.85 + 0.08, dy * 0.85, 0.2), red, BALL)
			part(m, Vector3.new(0.2, 0.2, 0.2), at(dx * 0.85 - 0.08, dy * 0.85 - 0.12, 0.2), red, BALL)
		elseif i % 3 == 1 then
			table.insert(bulbs, part(m, Vector3.new(0.18, 0.18, 0.18), at(dx * 1.08, dy * 1.08, 0.2), XMAS_LIGHTS[1], NEON))
		end
	end
	-- laço vermelho embaixo
	local b = at(0, -1.05, 0.25)
	part(m, Vector3.new(0.34, 0.34, 0.22), b, red)
	part(m, Vector3.new(0.6, 0.45, 0.16), b * CFrame.new(-0.42, 0.05, 0) * CFrame.Angles(0, 0, math.rad(-15)), red)
	part(m, Vector3.new(0.6, 0.45, 0.16), b * CFrame.new(0.42, 0.05, 0) * CFrame.Angles(0, 0, math.rad(15)), red)
	part(m, Vector3.new(0.2, 0.7, 0.14), b * CFrame.new(-0.18, -0.45, 0) * CFrame.Angles(0, 0, math.rad(-15)), rgb(186, 50, 54))
	part(m, Vector3.new(0.2, 0.7, 0.14), b * CFrame.new(0.18, -0.45, 0) * CFrame.Angles(0, 0, math.rad(15)), rgb(186, 50, 54))
end

-- Guirlandas de Natal: uma em cada janela do café, com laço vermelho e pisca-pisca
BUILDERS.ChristmasWreath = function(m)
	local bulbs = {}
	for _, id in WINDOW_ORDER do
		xmasWreath(m, WINDOWS[id].Frame, bulbs)
	end
	twinkle(bulbs, XMAS_LIGHTS, 2)
end

-- Festão de Natal: pendurado na viga do meio da sala, com bolinhas balançando entre as lanternas
BUILDERS.ChristmasGarland = function(m)
	local z = Layout.Room.MinZ + 13 -- viga em z = -9
	local anchors = { -17.5, -15, -11, -7, -3, 1, 5, 9, 13, 17.5 }
	local greens = { rgb(66, 130, 80), rgb(84, 150, 92), rgb(54, 108, 70) }
	local bulbs = {}
	local ornaments: { Rig } = {}
	local ballColors = { rgb(214, 70, 70), rgb(240, 196, 90), rgb(110, 150, 220), rgb(236, 236, 240) }
	for s = 1, #anchors - 1 do
		local a, b = anchors[s], anchors[s + 1]
		local n = math.max(4, math.floor((b - a) / 0.4))
		for k = 0, n do
			local u = k / n
			local p = Vector3.new(a + (b - a) * u, BEAM_Y - 0.15 - 0.8 * math.sin(math.pi * u), z)
			part(m, Vector3.new(0.5, 0.42, 0.42), CFrame.new(p) * CFrame.Angles(k * 0.7, k * 1.3, k * 0.4), greens[k % 3 + 1])
			if k % 3 == 1 then
				table.insert(bulbs, part(m, Vector3.new(0.17, 0.17, 0.17), p + Vector3.new(0, -0.18, 0.24), XMAS_LIGHTS[1], NEON))
			end
		end
	end
	-- lacinho em cada ponto de apoio + bolinha pendurada (entre as lanternas)
	for i = 2, #anchors - 1 do
		local top = Vector3.new(anchors[i], BEAM_Y - 0.15, z)
		part(m, Vector3.new(0.5, 0.3, 0.2), top + Vector3.new(0, 0, 0.3), rgb(214, 64, 64))
		local len = 0.7 + (i % 3) * 0.3
		local pivot = CFrame.new(top)
		local thread = part(m, Vector3.new(0.04, len, 0.04), top - Vector3.new(0, len / 2, 0), rgb(210, 200, 170))
		local cap = part(m, Vector3.new(0.16, 0.12, 0.16), top - Vector3.new(0, len + 0.05, 0), rgb(220, 190, 110))
		local ball = part(m, Vector3.new(0.5, 0.5, 0.5), top - Vector3.new(0, len + 0.34, 0), ballColors[i % #ballColors + 1], BALL)
		local shine = part(m, Vector3.new(0.12, 0.12, 0.05), top - Vector3.new(0.1, len + 0.24, -0.25), rgb(255, 255, 255))
		table.insert(ornaments, rig(pivot, { thread, cap, ball, shine }))
	end
	twinkle(bulbs, XMAS_LIGHTS, 1.6)
	addAnimator(function(t)
		for i, o in ornaments do
			moveRig(o, CFrame.Angles(math.sin(t * 1.1 + i) * 0.08, 0, math.sin(t * 0.9 + i * 1.7) * 0.06))
		end
	end)
end

-- abóbora com carinha acesa virada pra câmera; retorna a carinha e a luz (para tremular)
local function pumpkin(m: Model, pos: Vector3, s: number): ({ BasePart }, PointLight)
	local cf = faceCamera(pos)
	local orange, dark = rgb(236, 138, 54), rgb(206, 108, 40)
	part(m, Vector3.new(1.3, 1, 1.2) * s, cf * CFrame.new(0, 0.5 * s, 0), orange)
	for _, sx in { -1, 1 } do
		part(m, Vector3.new(0.35, 0.85, 1.05) * s, cf * CFrame.new(sx * 0.75 * s, 0.45 * s, 0), dark)
		part(m, Vector3.new(0.12, 0.96, 1.22) * s, cf * CFrame.new(sx * 0.5 * s, 0.5 * s, 0), dark) -- gomos
	end
	part(m, Vector3.new(0.22, 0.32, 0.22) * s, cf * CFrame.new(0, 1.12 * s, 0) * CFrame.Angles(0, 0, 0.25), rgb(100, 130, 60)) -- cabinho
	local glow = rgb(255, 200, 90)
	local face = {}
	for _, dx in { -0.28, 0.28 } do
		table.insert(face, part(m, Vector3.new(0.24, 0.22, 0.05) * s, cf * CFrame.new(dx * s, 0.66 * s, 0.61 * s), glow, NEON))
	end
	table.insert(face, part(m, Vector3.new(0.12, 0.1, 0.05) * s, cf * CFrame.new(0, 0.5 * s, 0.61 * s), glow, NEON)) -- narizinho
	table.insert(face, part(m, Vector3.new(0.66, 0.14, 0.05) * s, cf * CFrame.new(0, 0.3 * s, 0.61 * s), glow, NEON)) -- boca
	for _, dx in { -0.14, 0.14 } do
		part(m, Vector3.new(0.1, 0.07, 0.06) * s, cf * CFrame.new(dx * s, 0.35 * s, 0.615 * s), orange) -- dentinhos
	end
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 150, 60)
	light.Range = 5 + s * 2
	light.Brightness = 0.8
	light.Parent = face[#face]
	return face, light
end

-- Abóboras: três do lado direito da porta (na frente do quadro-negro) e uma pequenininha do lado esquerdo
BUILDERS.HalloweenPumpkins = function(m)
	local z = Layout.Room.MinZ
	local spots = {
		{ Vector3.new(12.6, 0, z + 1.5), 1.25 },
		{ Vector3.new(14.6, 0, z + 1.2), 0.9 },
		{ Vector3.new(13.4, 0, z + 2.8), 0.65 },
		{ Vector3.new(5.95, 0, z + 1.6), 0.6 },
	}
	local lit = {}
	for i, spot in spots do
		local face, light = pumpkin(m, spot[1], spot[2])
		table.insert(lit, { face = face, light = light, seed = i * 3.7 })
	end
	addAnimator(function(t)
		for _, l in lit do
			local n = math.noise(t * 3, l.seed)
			l.light.Brightness = 0.75 + n * 0.6
			local c = rgb(255, 180 + math.floor(n * 50), 70 + math.floor(n * 30))
			for _, p in l.face do
				p.Color = c
			end
		end
	end)
end

-- teia num canto de cima da janela: `side` = -1 canto esquerdo (abre pra direita), 1 canto direito; r = tamanho.
-- Retorna o canto (no mundo) e as direções dos fios (no mundo)
local function web(m: Model, win: Window, side: number, r: number): (Vector3, { Vector3 })
	local col = rgb(236, 232, 240)
	local props = { Transparency = 0.15, CastShadow = false }
	local f = win.Frame
	local corner = f:PointToWorldSpace(Vector3.new(side * (win.Width / 2 + 0.1), win.Height / 2 + 0.1, 0.4))
	local dirs = {}
	for i, a in { -6, -30, -55, -82 } do
		dirs[i] = f:VectorToWorldSpace(Vector3.new(-side * math.cos(math.rad(a)), math.sin(math.rad(a)), 0))
		beam(m, corner, corner + dirs[i] * r, 0.09, col, props)
	end
	for _, k in { 0.3, 0.58, 0.85 } do
		for i = 1, #dirs - 1 do
			beam(m, corner + dirs[i] * r * k, corner + dirs[i + 1] * r * k, 0.08, col, props)
		end
	end
	return corner, dirs
end

-- aranhinha pendurada num fio que desce e sobe; `normal` = pra dentro da sala (ela fica na frente da teia)
local function spider(m: Model, hang: Vector3, normal: Vector3, phase: number)
	local thread = part(m, Vector3.new(0.03, 1, 0.03), hang, rgb(236, 232, 240), { CastShadow = false })
	local face = CFrame.lookAt(hang, hang - normal) -- +Z da aranha = pra dentro da sala
	local body = { part(m, Vector3.new(0.3, 0.3, 0.3), hang, rgb(44, 40, 52), BALL) }
	for _, sx in { -1, 1 } do
		for _, dy in { -0.05, 0.08 } do
			table.insert(body, part(m, Vector3.new(0.34, 0.05, 0.05), face * CFrame.new(sx * 0.22, dy, 0), rgb(44, 40, 52)))
		end
		table.insert(body, part(m, Vector3.new(0.06, 0.06, 0.04), face * CFrame.new(sx * 0.06, 0.04, 0.15), rgb(255, 255, 255)))
	end
	local spiderRig = rig(face, body)
	addAnimator(function(t)
		local len = 1.1 + math.sin(t * 0.7 + phase) * 0.5
		thread.Size = Vector3.new(0.03, len, 0.03)
		thread.CFrame = CFrame.new(hang - Vector3.new(0, len / 2, 0))
		moveRig(spiderRig, CFrame.new(0, -len - 0.12, 0))
	end)
end

-- Teias de Aranha: na primeira janela da esquerda e na segunda da direita (as duas que aparecem inteiras
-- na tela, inclusive no celular): uma teia grande e uma pequena em cada, e uma aranhinha descendo e subindo
BUILDERS.HalloweenWebs = function(m)
	-- { janela, canto da teia grande, canto da pequena }: os cantos que a luminária e o festão menos cobrem
	for i, spec in { { "LeftBack", 1, -1 }, { "RightFront", -1, 1 } } do
		local win = WINDOWS[spec[1]]
		local corner, dirs = web(m, win, spec[2], 2.7)
		web(m, win, spec[3], 1.5)
		local normal = win.Frame.LookVector * -1
		spider(m, corner + dirs[3] * 1.6 + normal * 0.1, normal, i * 2.3)
	end
end

-- morceguinho de parede (frame com +Z pra dentro da sala); as asas batem devagar (pivô no ombro)
local function bat(m: Model, cf: CFrame, s: number, flaps: { any }, phase: number)
	local dark, darker = rgb(96, 76, 120), rgb(70, 56, 92)
	part(m, Vector3.new(0.4, 0.5, 0.2) * s, cf, dark)
	part(m, Vector3.new(0.36, 0.3, 0.22) * s, cf * CFrame.new(0, 0.36 * s, 0), dark)
	for _, sx in { -1, 1 } do
		part(m, Vector3.new(0.1, 0.16, 0.18) * s, cf * CFrame.new(sx * 0.12 * s, 0.56 * s, 0), dark) -- orelhinha
		part(m, Vector3.new(0.07, 0.07, 0.05) * s, cf * CFrame.new(sx * 0.08 * s, 0.38 * s, 0.12 * s), rgb(255, 214, 110), NEON) -- olhinho
		local shoulder = cf * CFrame.new(sx * 0.2 * s, 0.1 * s, 0)
		local wing = {
			part(m, Vector3.new(0.45, 0.3, 0.12) * s, shoulder * CFrame.new(sx * 0.22 * s, 0, 0), darker),
			part(m, Vector3.new(0.4, 0.22, 0.12) * s, shoulder * CFrame.new(sx * 0.6 * s, 0.07 * s, 0), darker),
			part(m, Vector3.new(0.22, 0.14, 0.12) * s, shoulder * CFrame.new(sx * 0.32 * s, -0.17 * s, 0), darker),
			part(m, Vector3.new(0.2, 0.14, 0.12) * s, shoulder * CFrame.new(sx * 0.68 * s, -0.1 * s, 0), darker),
		}
		table.insert(flaps, { r = rig(shoulder, wing), side = sx, phase = phase })
	end
end

-- Morceguinhos: em cima do quadro-negro, em cima da estante e nas paredes laterais (entre as janelas e em
-- cima delas), batendo as asas devagar
BUILDERS.HalloweenWall = function(m)
	local flaps = {}
	local spots: { { any } } = {
		{ CFrame.new(12.4, 10.6, WALL_Z), 1.1 },
		{ CFrame.new(14.2, 11.7, WALL_Z), 1 },
		{ CFrame.new(16, 10.5, WALL_Z), 1.1 },
		{ CFrame.new(-13.6, 10.9, WALL_Z), 1 },
		{ sideWall(-1, 9.6, -7.2), 1.2 },
		{ sideWall(-1, 11, -8.6), 1 },
		{ sideWall(-1, 11.6, -14.2), 1 },
		{ sideWall(1, 9.6, -8.6), 1.2 },
		{ sideWall(1, 10.9, -7.1), 1 },
		{ sideWall(1, 11.6, -12), 1 },
	}
	for i, b in spots do
		bat(m, b[1], b[2], flaps, i * 1.3)
	end
	addAnimator(function(t)
		for _, f in flaps do
			local amount = 0.5 + 0.5 * math.sin(t * 0.6 + f.phase)
			moveRig(f.r, CFrame.Angles(0, 0, f.side * math.sin(t * 5 + f.phase) * 0.35 * amount))
		end
	end)
end

-- fantasminha pendurado num fio, carinha pra câmera; retorna as peças com o pivô no topo
local function ghost(m: Model, top: Vector3, s: number): Rig
	local white = rgb(248, 246, 252)
	local cf = faceCamera(top)
	local props = { Transparency = 0.08 }
	local parts = {
		-- o fio entra no teto: quando o fantasma flutua pra baixo não aparece buraco
		part(m, Vector3.new(0.04, Layout.Room.Height + 0.5 - top.Y, 0.04), top + Vector3.new(0, (Layout.Room.Height + 0.5 - top.Y) / 2, 0), rgb(210, 200, 190)),
		part(m, Vector3.new(0.8, 0.3, 0.7) * s, cf * CFrame.new(0, -0.15 * s, 0), white, props),
		part(m, Vector3.new(1.1, 1, 0.9) * s, cf * CFrame.new(0, -0.8 * s, 0), white, props),
	}
	for i, dx in { -0.385, 0, 0.385 } do
		local h = if i == 2 then 0.18 else 0.32
		table.insert(parts, part(m, Vector3.new(0.33, h, 0.9) * s, cf * CFrame.new(dx * s, (-1.3 - h / 2) * s, 0), white, props))
	end
	for _, sx in { -1, 1 } do
		table.insert(parts, part(m, Vector3.new(0.25, 0.3, 0.3) * s, cf * CFrame.new(sx * 0.65 * s, -0.85 * s, 0.1 * s), white, props)) -- bracinho
		table.insert(parts, part(m, Vector3.new(0.14, 0.2, 0.05) * s, cf * CFrame.new(sx * 0.2 * s, -0.6 * s, 0.46 * s), rgb(58, 36, 30))) -- olho
		table.insert(parts, part(m, Vector3.new(0.16, 0.08, 0.05) * s, cf * CFrame.new(sx * 0.38 * s, -0.8 * s, 0.46 * s), rgb(246, 170, 190))) -- bochecha
	end
	table.insert(parts, part(m, Vector3.new(0.16, 0.12, 0.05) * s, cf * CFrame.new(0, -0.86 * s, 0.46 * s), rgb(120, 70, 80))) -- boquinha "o"
	return rig(cf, parts)
end

-- Fantasminhas: entre as vigas da frente, flutuando devagar (longe das luminárias)
BUILDERS.HalloweenGhosts = function(m)
	local z = -6.5
	local ghosts = {}
	for i, g in { { -15.5, 11.6, 1 }, { -8, 12, 0.9 }, { -1.5, 11.4, 1 }, { 8, 11.8, 0.9 }, { 15.8, 11.5, 1 } } do
		table.insert(ghosts, ghost(m, Vector3.new(g[1], g[2], z), g[3]))
	end
	addAnimator(function(t)
		for i, g in ghosts do
			moveRig(g, CFrame.new(0, math.sin(t * 1.3 + i * 1.9) * 0.25, 0) * CFrame.Angles(0, math.sin(t * 0.8 + i) * 0.18, 0))
		end
	end)
end

-- Guirlanda de Páscoa: na parede da porta, entre a janela e a porta; o coelhinho mexe a orelha de vez em quando
BUILDERS.EasterWreath = function(m)
	local c = Vector3.new(5.45, 7.3, WALL_Z)
	for i = 0, 9 do
		local a = i / 10 * math.pi * 2
		local dir = Vector3.new(math.cos(a), math.sin(a), 0)
		local leaf = a + math.pi / 10
		part(m, Vector3.new(0.36, 0.22, 0.24), CFrame.new(c + Vector3.new(math.cos(leaf), math.sin(leaf), 0) * 0.74) * CFrame.Angles(0, 0, leaf + math.pi / 2), rgb(134, 186, 104))
		local cf = CFrame.new(c + dir * 0.72) * CFrame.Angles(0, 0, a - math.pi / 2)
		part(m, Vector3.new(0.36, 0.48, 0.28), cf, PASTELS[i % #PASTELS + 1])
		part(m, Vector3.new(0.37, 0.08, 0.29), cf, rgb(252, 250, 250)) -- listrinha
	end
	-- coelhinho no meio
	local white, pink = rgb(252, 250, 250), rgb(240, 160, 180)
	local h = c + Vector3.new(0, -0.08, 0.06)
	part(m, Vector3.new(0.55, 0.45, 0.25), h, white)
	for _, sx in { -1, 1 } do
		part(m, Vector3.new(0.07, 0.07, 0.04), h + Vector3.new(sx * 0.12, 0.05, 0.14), rgb(58, 36, 30))
		part(m, Vector3.new(0.12, 0.06, 0.04), h + Vector3.new(sx * 0.2, -0.08, 0.14), rgb(246, 190, 200))
	end
	part(m, Vector3.new(0.08, 0.06, 0.04), h + Vector3.new(0, -0.05, 0.14), pink)
	local ears = {}
	for _, sx in { -1, 1 } do
		local base = CFrame.new(h + Vector3.new(sx * 0.14, 0.2, 0))
		local ear = {
			part(m, Vector3.new(0.14, 0.42, 0.2), base * CFrame.new(0, 0.21, 0), white),
			part(m, Vector3.new(0.07, 0.3, 0.04), base * CFrame.new(0, 0.2, 0.1), pink),
		}
		table.insert(ears, { r = rig(base, ear), side = sx })
	end
	-- lacinho lilás embaixo
	local b = c + Vector3.new(0, -0.95, 0.15)
	part(m, Vector3.new(0.24, 0.24, 0.16), b, rgb(184, 160, 230))
	part(m, Vector3.new(0.4, 0.3, 0.12), CFrame.new(b + Vector3.new(-0.28, 0.03, 0)) * CFrame.Angles(0, 0, math.rad(-15)), rgb(204, 182, 240))
	part(m, Vector3.new(0.4, 0.3, 0.12), CFrame.new(b + Vector3.new(0.28, 0.03, 0)) * CFrame.Angles(0, 0, math.rad(15)), rgb(204, 182, 240))
	addAnimator(function(t)
		for i, e in ears do
			local cycle = (t + i * 0.9) % 3.4
			local flick = if cycle < 0.3 then math.sin(cycle / 0.3 * math.pi) * 0.5 else 0
			moveRig(e.r, CFrame.Angles(0, 0, -e.side * flick))
		end
	end)
end

-- Bandeirinhas de Páscoa: varal de bandeirinhas pastel pendurado na viga do fundo, com ovinhos nos apoios
BUILDERS.EasterBunting = function(m)
	local z = Layout.Room.MinZ + 8 -- viga em z = -14
	local anchors = { -17.5, -12, -6, 0, 6, 12, 17.5 }
	local rope = rgb(236, 220, 196)
	local flags: { Rig } = {}
	local eggs: { Rig } = {}
	local count = 0
	for s = 1, #anchors - 1 do
		local a, b = anchors[s], anchors[s + 1]
		local function at(u: number): Vector3
			return Vector3.new(a + (b - a) * u, BEAM_Y - 0.1 - 0.9 * math.sin(math.pi * u), z)
		end
		for k = 0, 7 do
			beam(m, at(k / 8), at((k + 1) / 8), 0.06, rope)
		end
		local n = math.floor((b - a) / 0.9)
		for f = 1, n - 1 do
			count += 1
			local p = at(f / n)
			local color = PASTELS[count % #PASTELS + 1]
			local pieces = {}
			for row, w in { 0.7, 0.46, 0.22 } do
				table.insert(pieces, part(m, Vector3.new(w, 0.2, 0.05), p - Vector3.new(0, row * 0.2 - 0.06, 0), color))
			end
			table.insert(flags, rig(CFrame.new(p), pieces))
		end
	end
	for i = 2, #anchors - 1 do
		local top = Vector3.new(anchors[i], BEAM_Y - 0.1, z)
		local len = 0.6 + (i % 2) * 0.35
		local color = PASTELS[(i + 2) % #PASTELS + 1]
		local thread = part(m, Vector3.new(0.04, len, 0.04), top - Vector3.new(0, len / 2, 0), rope)
		local egg = part(m, Vector3.new(0.42, 0.56, 0.42), top - Vector3.new(0, len + 0.28, 0), color)
		local band = part(m, Vector3.new(0.44, 0.1, 0.44), top - Vector3.new(0, len + 0.3, 0), rgb(252, 250, 250))
		local dot = part(m, Vector3.new(0.12, 0.12, 0.05), top - Vector3.new(0, len + 0.12, -0.22), PASTELS[(i + 4) % #PASTELS + 1])
		table.insert(eggs, rig(CFrame.new(top), { thread, egg, band, dot }))
	end
	addAnimator(function(t)
		for i, f in flags do
			moveRig(f, CFrame.Angles(math.sin(t * 1.4 + i * 0.6) * 0.14, 0, 0))
		end
		for i, e in eggs do
			moveRig(e, CFrame.Angles(math.sin(t * 1 + i) * 0.07, 0, math.sin(t * 0.8 + i * 2) * 0.06))
		end
	end)
end

-- Cesta de Ovinhos: no canto direito do balcão, atrás do pote de gorjetas; o pintinho espia de vez em quando
BUILDERS.EasterBasket = function(m)
	local base = Vector3.new(7.55, Layout.CounterHeight, Layout.CounterZ + 0.55)
	local straw, strawDark = rgb(222, 178, 110), rgb(190, 142, 82)
	part(m, Vector3.new(1.2, 0.55, 0.8), base + Vector3.new(0, 0.28, 0), straw)
	for i = -2, 2 do
		part(m, Vector3.new(0.12, 0.57, 0.82), base + Vector3.new(i * 0.24, 0.28, 0), strawDark) -- trançado
	end
	part(m, Vector3.new(1.28, 0.12, 0.88), base + Vector3.new(0, 0.58, 0), strawDark) -- borda
	part(m, Vector3.new(1.1, 0.1, 0.7), base + Vector3.new(0, 0.64, 0), rgb(150, 200, 110)) -- palhinha
	local last = base + Vector3.new(0.55, 0.62, 0)
	for k = 1, 8 do
		local a = k / 8 * math.pi
		local p = base + Vector3.new(math.cos(a) * 0.55, 0.62 + math.sin(a) * 0.6, 0)
		beam(m, last, p, 0.1, strawDark)
		last = p
	end
	for i, e in { { -0.36, 0.1, 0 }, { -0.05, -0.12, 0.3 }, { 0.12, 0.16, -0.25 } } do
		part(m, Vector3.new(0.26, 0.34, 0.26), CFrame.new(base + Vector3.new(e[1], 0.82, e[2])) * CFrame.Angles(0, 0, e[3]), PASTELS[i * 2 % #PASTELS + 1])
	end
	-- pintinho
	local chickAt = base + Vector3.new(0.36, 0.7, 0.05)
	local yellow = rgb(250, 220, 90)
	local chick = {
		part(m, Vector3.new(0.3, 0.26, 0.28), chickAt + Vector3.new(0, 0.13, 0), yellow),
		part(m, Vector3.new(0.24, 0.22, 0.22), chickAt + Vector3.new(0, 0.36, 0.02), yellow),
		part(m, Vector3.new(0.09, 0.06, 0.08), chickAt + Vector3.new(0, 0.34, 0.15), rgb(240, 150, 60)),
		part(m, Vector3.new(0.05, 0.05, 0.03), chickAt + Vector3.new(-0.06, 0.4, 0.13), rgb(58, 36, 30)),
		part(m, Vector3.new(0.05, 0.05, 0.03), chickAt + Vector3.new(0.06, 0.4, 0.13), rgb(58, 36, 30)),
	}
	local chickRig = rig(faceCamera(chickAt), chick)
	addAnimator(function(t)
		local cycle = t % 4
		local pop = if cycle < 0.6 then math.sin(cycle / 0.6 * math.pi) * 0.12 else 0
		moveRig(chickRig, CFrame.new(0, pop, 0) * CFrame.Angles(0, 0, math.sin(t * 2) * 0.08))
	end)
end

-- penduricalhos do festão de Páscoa: montados a partir do ponto onde o fio prende (cf), pendurados pra baixo.
-- Cada um devolve as peças (para balançar junto com o fio)
local CARROT, CARROT_DARK, LEAF = rgb(240, 140, 60), rgb(214, 108, 40), rgb(120, 180, 90)
local BUNNY_WHITE, BUNNY_PINK, EYE = rgb(252, 250, 250), rgb(240, 160, 180), rgb(58, 36, 30)

local function carrot(m: Model, cf: CFrame, len: number): { BasePart }
	local ps = { part(m, Vector3.new(0.04, len, 0.04), cf * CFrame.new(0, -len / 2, 0), rgb(236, 220, 196)) }
	local top = cf * CFrame.new(0, -len, 0)
	for i, dx in { -0.09, 0, 0.09 } do
		table.insert(ps, part(m, Vector3.new(0.09, 0.26, 0.08), top * CFrame.new(dx, -0.1, 0) * CFrame.Angles(0, 0, -dx * 3), if i == 2 then LEAF else rgb(96, 150, 84)))
	end
	for row, w in { 0.36, 0.3, 0.22, 0.14 } do
		local y = -0.3 - (row - 1) * 0.16
		table.insert(ps, part(m, Vector3.new(w, 0.17, 0.2), top * CFrame.new(0, y, 0), CARROT))
		if row < 4 then
			table.insert(ps, part(m, Vector3.new(w * 0.45, 0.04, 0.21), top * CFrame.new((row % 2 - 0.5) * w * 0.3, y - 0.04, 0), CARROT_DARK)) -- risquinho
		end
	end
	return ps
end

local function bunnyHead(m: Model, cf: CFrame, len: number): { BasePart }
	local ps = { part(m, Vector3.new(0.04, len, 0.04), cf * CFrame.new(0, -len / 2, 0), rgb(236, 220, 196)) }
	local top = cf * CFrame.new(0, -len, 0)
	for _, sx in { -1, 1 } do
		table.insert(ps, part(m, Vector3.new(0.13, 0.4, 0.16), top * CFrame.new(sx * 0.12, -0.2, 0) * CFrame.Angles(0, 0, sx * 0.15), BUNNY_WHITE))
		table.insert(ps, part(m, Vector3.new(0.06, 0.28, 0.04), top * CFrame.new(sx * 0.12, -0.2, 0.08) * CFrame.Angles(0, 0, sx * 0.15), BUNNY_PINK))
	end
	local h = top * CFrame.new(0, -0.6, 0)
	table.insert(ps, part(m, Vector3.new(0.52, 0.42, 0.22), h, BUNNY_WHITE))
	for _, sx in { -1, 1 } do
		table.insert(ps, part(m, Vector3.new(0.07, 0.07, 0.04), h * CFrame.new(sx * 0.12, 0.05, 0.12), EYE))
		table.insert(ps, part(m, Vector3.new(0.1, 0.05, 0.04), h * CFrame.new(sx * 0.19, -0.07, 0.12), rgb(246, 190, 200)))
	end
	table.insert(ps, part(m, Vector3.new(0.08, 0.06, 0.04), h * CFrame.new(0, -0.04, 0.12), BUNNY_PINK))
	return ps
end

local function eggCharm(m: Model, cf: CFrame, len: number, color: Color3, dots: Color3): { BasePart }
	local ps = { part(m, Vector3.new(0.04, len, 0.04), cf * CFrame.new(0, -len / 2, 0), rgb(236, 220, 196)) }
	local e = cf * CFrame.new(0, -len - 0.3, 0)
	table.insert(ps, part(m, Vector3.new(0.26, 0.1, 0.2), e * CFrame.new(0, 0.24, 0), color))
	table.insert(ps, part(m, Vector3.new(0.38, 0.4, 0.22), e, color))
	table.insert(ps, part(m, Vector3.new(0.28, 0.1, 0.2), e * CFrame.new(0, -0.24, 0), color))
	table.insert(ps, part(m, Vector3.new(0.39, 0.08, 0.23), e * CFrame.new(0, 0.02, 0), rgb(252, 250, 250))) -- faixa
	for _, d in { { -0.1, 0.13 }, { 0.1, -0.12 } } do
		table.insert(ps, part(m, Vector3.new(0.08, 0.08, 0.24), e * CFrame.new(d[1], d[2], 0), dots))
	end
	return ps
end

-- Festão de Páscoa: em todas as janelas, um festão de folhinhas com florzinhas pastel no alto da janela e
-- cenouras, coelhinhos e ovinhos pendurados balançando
BUILDERS.EasterWindowGarland = function(m)
	local charms: { Rig } = {}
	local count = 0
	for w, id in WINDOW_ORDER do
		local win = WINDOWS[id]
		local f = win.Frame
		local half, topY = win.Width / 2 + 0.15, win.Height / 2 + 0.05
		-- duas barrigas (da ponta até o meio da janela e do meio até a outra ponta)
		local anchors = { -half, 0, half }
		for s = 1, 2 do
			local a, b = anchors[s], anchors[s + 1]
			local function at(u: number): CFrame
				return f * CFrame.new(a + (b - a) * u, topY - 0.7 * math.sin(math.pi * u), 0.45)
			end
			local n = math.floor((b - a) / 0.38)
			for k = 0, n do
				local cf = at(k / n)
				part(m, Vector3.new(0.42, 0.34, 0.3), cf * CFrame.Angles(k * 0.7, k * 1.3, k * 0.5), if k % 2 == 0 then rgb(134, 186, 104) else rgb(96, 150, 84))
				if k % 3 == 1 then
					part(m, Vector3.new(0.2, 0.2, 0.12), cf * CFrame.new(0, 0.06, 0.18), PASTELS[(k + w) % #PASTELS + 1]) -- florzinha
				end
			end
			-- penduricalhos no meio de cada barriga: cenoura, coelhinho, ovinho (vai alternando de janela pra janela)
			for j, u in { 0.3, 0.7 } do
				count += 1
				local hang = at(u) * CFrame.new(0, -0.12, 0.05)
				local len = 0.25 + ((count % 3) * 0.12)
				local kind = (count + w) % 3
				local ps = if kind == 0
					then carrot(m, hang, len)
					elseif kind == 1 then bunnyHead(m, hang, len)
					else eggCharm(m, hang, len, PASTELS[(count + j) % #PASTELS + 1], PASTELS[(count + j + 2) % #PASTELS + 1])
				table.insert(charms, rig(hang, ps))
			end
		end
		-- lacinhos nos três pontos de apoio
		for i, x in anchors do
			local b = f * CFrame.new(x, topY + 0.05, 0.55)
			local color = PASTELS[(i + w) % #PASTELS + 1]
			part(m, Vector3.new(0.2, 0.2, 0.14), b, color)
			part(m, Vector3.new(0.3, 0.24, 0.1), b * CFrame.new(-0.2, 0.02, 0) * CFrame.Angles(0, 0, math.rad(-15)), color)
			part(m, Vector3.new(0.3, 0.24, 0.1), b * CFrame.new(0.2, 0.02, 0) * CFrame.Angles(0, 0, math.rad(15)), color)
		end
	end
	addAnimator(function(t)
		for i, c in charms do
			moveRig(c, CFrame.Angles(math.sin(t * 1.2 + i * 0.8) * 0.08, 0, math.sin(t * 0.9 + i * 1.7) * 0.12))
		end
	end)
end

-- Coelhinho Espião: mora dentro da planta do lado esquerdo do balcão; de tempos em tempos sobe pra espiar
-- por cima das folhas, olha pros lados, mexe a orelha e se esconde de novo (tudo com tweens).
-- Tocar nele faz ele se esconder na hora.
BUILDERS.EasterPlantBunny = function(m)
	local id = currentId
	local RISE = 1.05 -- quanto ele desce pra sumir no meio das folhas
	local peek = Vector3.new(-9, 4.12, 1.55) -- centro da cabeça quando está espiando
	local cf = faceCamera(peek)
	local ps = {}
	local function add(size: Vector3, at: CFrame, color: Color3): BasePart
		local p = part(m, size, cf * at, color)
		table.insert(ps, p)
		return p
	end
	local head = add(Vector3.new(0.66, 0.52, 0.5), CFrame.new(), BUNNY_WHITE)
	add(Vector3.new(0.5, 0.14, 0.04), CFrame.new(0, -0.14, 0.26), rgb(246, 238, 236)) -- focinho
	add(Vector3.new(0.1, 0.07, 0.04), CFrame.new(0, -0.06, 0.28), BUNNY_PINK)
	local eyes = {}
	for _, sx in { -1, 1 } do
		table.insert(eyes, add(Vector3.new(0.09, 0.11, 0.04), CFrame.new(sx * 0.15, 0.06, 0.26), EYE))
		add(Vector3.new(0.12, 0.06, 0.04), CFrame.new(sx * 0.24, -0.1, 0.26), rgb(246, 190, 200)) -- bochecha
		add(Vector3.new(0.16, 0.12, 0.14), CFrame.new(sx * 0.2, -0.3, 0.22), BUNNY_WHITE) -- patinha segurando a folha
	end
	-- orelhas: a da direita dobra de vez em quando
	local ears: { { Base: CFrame, R: Rig } } = {}
	for _, sx in { -1, 1 } do
		local base = CFrame.new(sx * 0.17, 0.24, 0) -- pé da orelha, no espaço da cabeça
		local e = {
			part(m, Vector3.new(0.16, 0.56, 0.16), cf * base * CFrame.new(0, 0.28, 0), BUNNY_WHITE),
			part(m, Vector3.new(0.08, 0.4, 0.04), cf * base * CFrame.new(0, 0.28, 0.08), BUNNY_PINK),
		}
		table.insert(ears, { Base = base, R = rig(cf * base, e) })
	end
	local body = rig(cf, ps)

	-- tweens mexem nesses valores; o rig acompanha
	local up = Instance.new("NumberValue") -- 1 = espiando, 0 = escondido
	up.Value = 1
	up.Parent = m
	local turn = Instance.new("NumberValue") -- vira a cabecinha (radianos)
	turn.Parent = m
	local ear = Instance.new("NumberValue") -- dobra a orelha (radianos)
	ear.Parent = m
	local function pose()
		local offset = CFrame.new(0, (up.Value - 1) * RISE, 0) * CFrame.Angles(0, turn.Value, 0)
		moveRig(body, offset)
		for i, e in ears do
			local target = cf * offset * e.Base * CFrame.Angles(0, 0, if i == 2 then -ear.Value else 0)
			moveRig(e.R, e.R.Pivot:Inverse() * target)
		end
	end
	for _, v in { up, turn, ear } do
		v.Changed:Connect(function()
			if not appearing[id] then
				pose()
			end
		end)
	end

	local function tween(v: NumberValue, goal: number, time: number, style: Enum.EasingStyle?, dir: Enum.EasingDirection?)
		local tw = TweenService:Create(v, TweenInfo.new(time, style or Enum.EasingStyle.Sine, dir or Enum.EasingDirection.InOut), { Value = goal })
		tw:Play()
		task.wait(time)
	end
	local function alive(): boolean
		return built[id] == m
	end
	local hiding = false
	clickables[head] = function()
		if hiding or appearing[id] or up.Value < 0.5 then
			return
		end
		hiding = true
		Sfx.play("CutePop")
		TweenService:Create(turn, TweenInfo.new(0.15), { Value = 0 }):Play()
		TweenService:Create(up, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Value = 0 }):Play()
	end
	task.spawn(function()
		local t0 = os.clock()
		repeat
			task.wait(0.2)
		until (built[id] == m and not appearing[id]) or os.clock() - t0 > 30
		task.wait(1.2)
		while alive() do
			-- escondido
			if not hiding then
				tween(up, 0, 0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			end
			task.wait(2.5 + math.random() * 3)
			hiding = false
			if not alive() then
				break
			end
			-- sobe devagarinho até os olhos, para, e aparece de vez
			tween(up, 0.72, 0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			task.wait(0.5)
			if hiding or not alive() then
				continue
			end
			tween(up, 1, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			-- olha pros lados e mexe a orelha
			for _, a in { 0.45, -0.45, 0 } do
				if hiding or not alive() then
					break
				end
				tween(turn, a, 0.3)
				task.wait(0.45)
			end
			if not hiding and alive() then
				tween(ear, 0.8, 0.15)
				tween(ear, 0, 0.2)
				task.wait(0.9)
			end
		end
	end)
end

-- Pegadas de Coelhinho: um caminho de pegadinhas cor-de-rosa da porta até o balcão (entre a fila e a saída).
-- Uma "pegada fresca" (mais clarinha) vai pulando da porta até o balcão, como se um coelhinho invisível passasse.
BUILDERS.EasterFootprints = function(m)
	-- curva do caminho (no chão), da porta até a frente do balcão
	local pts = {
		Vector3.new(8.9, 0, -21.4),
		Vector3.new(8.4, 0, -19.2),
		Vector3.new(6.6, 0, -16.6),
		Vector3.new(4.2, 0, -14.4),
		Vector3.new(2.9, 0, -11.2),
		Vector3.new(2.6, 0, -7.6),
		Vector3.new(2.5, 0, -3.4),
	}
	-- amostra a curva (Catmull-Rom) bem fininha e anda por ela de pulo em pulo
	local samples = {}
	for i = 1, #pts - 1 do
		local p0, p1, p2, p3 = pts[math.max(i - 1, 1)], pts[i], pts[i + 1], pts[math.min(i + 2, #pts)]
		for k = 0, 19 do
			local u = k / 20
			local u2, u3 = u * u, u * u * u
			table.insert(samples, 0.5 * ((2 * p1) + (-p0 + p2) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u2 + (-p0 + 3 * p1 - 3 * p2 + p3) * u3))
		end
	end
	table.insert(samples, pts[#pts])
	local HOP = 2.1
	local hops: { CFrame } = {}
	local walked, nextHop = 0, 0.6
	for i = 2, #samples do
		local a, b = samples[i - 1], samples[i]
		local d = (b - a).Magnitude
		while walked + d >= nextHop do
			local p = a:Lerp(b, (nextHop - walked) / d)
			table.insert(hops, CFrame.lookAt(p, p + (b - a)))
			nextHop += HOP
		end
		walked += d
	end

	local PINK, FRESH = rgb(226, 120, 152), rgb(255, 196, 214)
	local F = 1.6 -- tamanho das pegadas
	local Y = 0.03 -- em cima do chão (o tapete não fica no caminho)
	local prints: { { BasePart } } = {}
	local function pad(list: { BasePart }, cf: CFrame, size: Vector3)
		table.insert(list, part(m, Vector3.new(size.X * F, 0.04, size.Z * F), cf + Vector3.new(0, Y, 0), PINK, { CastShadow = false, CanQuery = false }))
	end
	for i, cf in hops do
		local list = {}
		local wiggle = CFrame.Angles(0, math.rad(((i * 37) % 11) - 5), 0) -- cada pulo um tiquinho torto
		local hop = cf * wiggle
		-- patas de trás (compridas, na frente: o coelho pousa com elas à frente das da frente)
		for _, sx in { -1, 1 } do
			local foot = hop * CFrame.new(sx * 0.2 * F, 0, -0.15 * F) * CFrame.Angles(0, sx * 0.12, 0)
			pad(list, foot, Vector3.new(0.2, 0, 0.44))
			for _, tx in { -0.075, 0, 0.075 } do
				pad(list, foot * CFrame.new(tx * F, 0, (-0.32 - (if tx == 0 then 0.03 else 0)) * F), Vector3.new(0.07, 0, 0.08))
			end
		end
		-- patinhas da frente (redondinhas, atrás, uma na frente da outra)
		pad(list, hop * CFrame.new(-0.07 * F, 0, 0.42 * F), Vector3.new(0.17, 0, 0.17))
		pad(list, hop * CFrame.new(0.08 * F, 0, 0.66 * F), Vector3.new(0.17, 0, 0.17))
		prints[i] = list
	end

	-- a pegada fresca pula 4 vezes por segundo; depois do balcão dá uma pausa e recomeça da porta
	local lit = 0
	addAnimator(function(t)
		local step = math.floor(t * 4) % (#prints + 10) + 1
		if step == lit then
			return
		end
		if prints[lit] then
			for _, p in prints[lit] do
				p.Color = PINK
			end
		end
		lit = step
		if prints[lit] then
			for _, p in prints[lit] do
				p.Color = FRESH
			end
		end
	end)
end

-- Gorro do Gatinho: gorro de Papai Noel na cabeça do gato da vitrine, meio de lado, com o pompom caindo pro lado
-- do rabo. Acompanha a cabeça dele (respirando, montando, trocando de pelagem) e some quando o gato não está lá.
BUILDERS.ChristmasCatHat = function(m)
	local S = CAT_S
	local head = CAT_HEAD * CFrame.Angles(0, 0, math.rad(12)) -- inclinadinho pro lado do rabo
	local red, redDark, white = rgb(214, 64, 64), rgb(186, 50, 54), rgb(252, 250, 250)
	local function at(x: number, y: number, z: number): CFrame
		return head * CFrame.new(x * S, y * S, z * S)
	end
	local ps = {
		part(m, Vector3.new(0.98, 0.2, 0.86) * S, at(0, 0.4, 0.02), white), -- barra branca
		part(m, Vector3.new(0.8, 0.22, 0.68) * S, at(0, 0.58, 0), red),
		part(m, Vector3.new(0.64, 0.2, 0.54) * S, at(-0.04, 0.76, 0), red),
		part(m, Vector3.new(0.48, 0.18, 0.42) * S, at(-0.12, 0.92, 0), redDark),
		part(m, Vector3.new(0.34, 0.16, 0.3) * S, at(-0.26, 1.02, 0), red),
		part(m, Vector3.new(0.24, 0.14, 0.22) * S, at(-0.42, 1.0, 0), redDark),
		part(m, Vector3.new(0.18, 0.18, 0.18) * S, at(-0.56, 0.92, 0), red),
		part(m, Vector3.new(0.3, 0.3, 0.3) * S, at(-0.66, 0.78, 0.02), white, BALL), -- pompom
		-- pontinhos de pelúcia na barra (dão o ar fofinho)
		part(m, Vector3.new(0.16, 0.16, 0.06) * S, at(-0.3, 0.42, 0.45), rgb(240, 236, 236)),
		part(m, Vector3.new(0.16, 0.16, 0.06) * S, at(0.28, 0.4, 0.45), rgb(240, 236, 236)),
	}
	local hat = rig(CAT_HEAD, ps)
	local goal = {}
	for i, p in ps do
		goal[i] = p.Transparency
	end
	local showing = true
	addAnimator(function()
		local h = catHead
		local on = h ~= nil and h.Parent ~= nil and h:IsDescendantOf(container)
		if on ~= showing then
			showing = on
			for i, p in ps do
				p.Transparency = if on then goal[i] else 1
			end
		end
		if on and h then
			moveRig(hat, CAT_HEAD:ToObjectSpace(h.CFrame))
		end
	end)
end

-- Múmia Passeando: lá fora, do lado de fora das janelas da esquerda, uma múmia passa andando devagar de um lado
-- pro outro (braços esticados, perninhas duras). Ela vira nas pontas, escondida atrás da parede.
BUILDERS.HalloweenMummy = function(m)
	local X = Layout.Room.MinX - 2.8 -- colada na parede de fora (perto do vidro: aparece maior)
	-- passa pela janela de trás da esquerda (a da frente quase não aparece na tela, nem no celular): vai do canto
	-- do café até o pedaço de parede entre as janelas e vira escondida nas duas pontas. Da câmera, o que aparece
	-- pela janela é a faixa de altura entre a luminária e a floreira, por isso ela é do tamanho de uma pessoa.
	local Z0, Z1 = Layout.Room.MinZ - 0.5, -9.5
	local SPEED, TURN = 1.5, 1.2
	local S = 1.15
	local wrap, wrapDark = rgb(236, 228, 206), rgb(196, 184, 156)
	local root0 = CFrame.new(X, 0, Z0)

	-- cada pedaço do corpo gira em volta de uma junta (pivô no espaço da múmia, frente = -Z)
	type Limb = { Joint: CFrame, Parts: { BasePart }, Rel: { CFrame } }
	local limbs: { [string]: Limb } = {}
	local function limb(name: string, joint: Vector3, build: (add: (size: Vector3, at: Vector3, color: Color3, props: { [string]: any }?) -> BasePart) -> ())
		local jcf = CFrame.new(joint * S)
		local l: Limb = { Joint = jcf, Parts = {}, Rel = {} }
		build(function(size, at, color, props)
			local p = part(m, size * S, root0 * CFrame.new(at * S), color, props)
			table.insert(l.Parts, p)
			table.insert(l.Rel, jcf:Inverse() * CFrame.new(at * S))
			return p
		end)
		limbs[name] = l
	end
	limb("Body", Vector3.new(0, 3, 0), function(add)
		add(Vector3.new(1.5, 2.3, 0.95), Vector3.new(0, 4.05, 0), wrap) -- tronco
		for i, y in { 3.2, 3.75, 4.3, 4.85 } do
			add(Vector3.new(1.54, 0.13, 0.99), Vector3.new(0, y + (i % 2) * 0.08, 0), wrapDark) -- faixas
		end
		add(Vector3.new(1.15, 1.15, 1.05), Vector3.new(0, 5.85, -0.05), wrap) -- cabeça
		add(Vector3.new(1.19, 0.14, 1.09), Vector3.new(0, 6.25, -0.05), wrapDark)
		add(Vector3.new(1.19, 0.12, 1.09), Vector3.new(0, 5.45, -0.05), wrapDark)
		add(Vector3.new(1.0, 0.26, 0.1), Vector3.new(0, 5.92, -0.6), rgb(60, 44, 40)) -- frestinha dos olhos
		for _, sx in { -1, 1 } do
			add(Vector3.new(0.18, 0.16, 0.08), Vector3.new(sx * 0.24, 5.92, -0.64), rgb(255, 214, 110), NEON) -- olhinhos
		end
		add(Vector3.new(0.3, 1.0, 0.1), Vector3.new(0.35, 3.6, 0.52), wrapDark) -- ponta de faixa solta nas costas
	end)
	for _, sx in { -1, 1 } do
		limb(if sx < 0 then "ArmL" else "ArmR", Vector3.new(sx * 0.95, 4.8, 0), function(add)
			add(Vector3.new(0.45, 0.45, 1.7), Vector3.new(sx * 0.95, 4.8, -0.75), wrap)
			add(Vector3.new(0.49, 0.1, 0.4), Vector3.new(sx * 0.95, 4.83, -0.4), wrapDark)
			add(Vector3.new(0.49, 0.1, 0.35), Vector3.new(sx * 0.95, 4.77, -1.15), wrapDark)
		end)
		limb(if sx < 0 then "LegL" else "LegR", Vector3.new(sx * 0.38, 2.9, 0), function(add)
			add(Vector3.new(0.6, 2.9, 0.62), Vector3.new(sx * 0.38, 1.45, 0), wrap)
			add(Vector3.new(0.64, 0.12, 0.66), Vector3.new(sx * 0.38, 2.0, 0), wrapDark)
			add(Vector3.new(0.64, 0.12, 0.66), Vector3.new(sx * 0.38, 0.9, 0), wrapDark)
		end)
	end
	-- faixa solta pendurada no braço direito (balança)
	limb("Strip", Vector3.new(0.95, 4.6, -1.3), function(add)
		add(Vector3.new(0.12, 0.8, 0.22), Vector3.new(0.95, 4.2, -1.3), wrapDark)
	end)

	local function pose(l: Limb, root: CFrame, rot: CFrame)
		local j = root * l.Joint * rot
		for i, p in l.Parts do
			p.CFrame = j * l.Rel[i]
		end
	end
	local walkTime = (Z1 - Z0) / SPEED
	local period = (walkTime + TURN) * 2
	addAnimator(function(t)
		local c = t % period
		local z, yaw, walking
		if c < walkTime then
			z, yaw, walking = Z0 + c * SPEED, math.pi, true -- indo pra frente (+Z)
		elseif c < walkTime + TURN then
			z, yaw, walking = Z1, math.pi - (c - walkTime) / TURN * math.pi, false
		elseif c < walkTime * 2 + TURN then
			z, yaw, walking = Z1 - (c - walkTime - TURN) * SPEED, 0, true -- voltando (-Z)
		else
			z, yaw, walking = Z0, -(c - walkTime * 2 - TURN) / TURN * math.pi, false
		end
		local stride = if walking then math.sin(t * 3.2) else 0
		local bob = math.abs(stride) * 0.12
		local root = CFrame.new(X, bob, z) * CFrame.Angles(0, yaw, 0)
		pose(limbs.Body, root, CFrame.Angles(0, 0, stride * 0.06))
		pose(limbs.LegL, root, CFrame.Angles(stride * 0.38, 0, 0))
		pose(limbs.LegR, root, CFrame.Angles(-stride * 0.38, 0, 0))
		pose(limbs.ArmL, root, CFrame.Angles(math.sin(t * 1.6) * 0.06 - 0.05, 0, 0))
		pose(limbs.ArmR, root, CFrame.Angles(math.sin(t * 1.6 + 1) * 0.06 - 0.05, 0, 0))
		pose(limbs.Strip, root, CFrame.Angles(math.sin(t * 2.4) * 0.3, 0, math.sin(t * 1.7) * 0.15))
	end)
end

-- Mão de Zumbi: lá fora, na segunda janela da parede da direita (a da frente), uma mão verde sobe devagar por trás
-- da floreira, abre e fecha os dedos, dá um tchauzinho e afunda de novo. Em loop, com uma pausa escondida.
BUILDERS.HalloweenZombieHand = function(m)
	local win = WINDOWS.RightFront
	-- do lado de fora, atrás do vidro de trás da janela: é o pedaço dela que a câmera vê (a janela fica na beirada
	-- direita da tela do celular; o vidro da frente já sai da tela)
	local base = Vector3.new(Layout.Room.MaxX + 1.9, 0, win.Frame.Position.Z - 3.2)
	local HS = 1.05 -- tamanho da mão
	local skin, skinDark = rgb(190, 224, 150), rgb(122, 166, 98) -- verde clarinho: destaca das árvores lá fora
	local sleeve, sleeveDark = rgb(120, 96, 140), rgb(92, 72, 110)
	-- espaço da mão: +Y pra cima, palma virada pra dentro do café (-X), dedos abertos ao longo de Z
	local wrist0 = CFrame.new(base + Vector3.new(0, 6.6, 0))
	local ps: { BasePart } = {}
	local rel: { CFrame } = {}
	-- `at` no tamanho 1 (a posição é escalada por HS)
	local function scaled(at: CFrame): CFrame
		return at - at.Position + at.Position * HS
	end
	local function add(size: Vector3, at0: CFrame, color: Color3): BasePart
		local at = scaled(at0)
		local p = part(m, size * HS, wrist0 * at, color)
		table.insert(ps, p)
		table.insert(rel, at)
		return p
	end
	add(Vector3.new(0.75, 3, 0.75), CFrame.new(0, -1.7, 0), sleeve) -- manga
	add(Vector3.new(0.8, 0.3, 0.8), CFrame.new(0, -0.3, 0), sleeveDark) -- punho rasgado
	add(Vector3.new(0.3, 0.35, 0.25), CFrame.new(-0.2, -0.55, 0.42), sleeveDark) -- farrapo
	add(Vector3.new(0.6, 0.6, 0.65), CFrame.new(0, 0.05, 0), skin) -- pulso
	add(Vector3.new(0.4, 0.95, 1.0), CFrame.new(0, 0.7, 0), skin) -- palma
	add(Vector3.new(0.06, 0.3, 0.3), CFrame.new(-0.22, 0.55, 0.15), skinDark) -- manchinha
	add(Vector3.new(0.3, 0.5, 0.26), CFrame.new(0, 0.55, -0.62) * CFrame.Angles(math.rad(-35), 0, 0), skin) -- dedão
	-- dedos: cada um dobra na junta (rodando em Z: a ponta vai pra dentro do café)
	type Finger = { Knuckle: CFrame, Parts: { BasePart }, Rel: { CFrame }, Phase: number }
	local fingers: { Finger } = {}
	for i, z in { -0.36, -0.12, 0.12, 0.36 } do
		local len = if i == 2 or i == 3 then 0.72 else 0.6
		local knuckle = scaled(CFrame.new(0, 1.18, z) * CFrame.Angles(math.rad(z * 18), 0, 0))
		local f: Finger = { Knuckle = knuckle, Parts = {}, Rel = {}, Phase = i * 0.5 }
		for _, spec in { { Vector3.new(0.2, len, 0.18), len / 2, skin }, { Vector3.new(0.21, 0.12, 0.19), len * 0.55, skinDark } } do
			local at = knuckle * CFrame.new(0, spec[2] * HS, 0)
			local p = part(m, spec[1] * HS, wrist0 * at, spec[3])
			table.insert(f.Parts, p)
			table.insert(f.Rel, CFrame.new(0, spec[2] * HS, 0))
		end
		table.insert(fingers, f)
	end

	-- ciclo: escondida -> sobe -> mexe os dedos e acena -> afunda
	local HIDE, RISE, WAVE, SINK = 3.2, 1.6, 2.6, 0.9
	local period = HIDE + RISE + WAVE + SINK
	local DOWN = -4 -- quanto ela afunda pra sumir atrás da parede
	local function smooth(a: number): number
		return a * a * (3 - 2 * a)
	end
	addAnimator(function(t)
		local c = t % period
		local up, curl, sway
		if c < HIDE then
			up, curl, sway = 0, 0.9, 0
		elseif c < HIDE + RISE then
			local a = (c - HIDE) / RISE
			up, curl, sway = smooth(a), 0.9 * (1 - a), math.sin(a * math.pi * 3) * 0.08
		elseif c < HIDE + RISE + WAVE then
			local a = (c - HIDE - RISE) / WAVE
			up = 1
			curl = math.max(0, math.sin(a * math.pi * 4)) * 0.9 -- abre e fecha (agarrando o ar)
			sway = math.sin(a * math.pi * 2) * 0.22 -- tchauzinho
		else
			local a = (c - HIDE - RISE - WAVE) / SINK
			up, curl, sway = 1 - smooth(a), 0.9 * a, 0
		end
		local wobble = math.sin(t * 7) * 0.03 * up
		local wrist = wrist0 * CFrame.new(0, (1 - up) * DOWN, 0) * CFrame.Angles(sway + wobble, 0, 0)
		for i, p in ps do
			p.CFrame = wrist * rel[i]
		end
		for _, f in fingers do
			local bend = curl + math.sin(t * 9 + f.Phase) * 0.08 * up
			local k = wrist * f.Knuckle * CFrame.Angles(0, 0, bend)
			for i, p in f.Parts do
				p.CFrame = k * f.Rel[i]
			end
		end
	end)
end

---------------------------------------------------------------- festas novas (Dia do Amor, São Patrício, Carnaval, Festa Junina)
-- Mesma ideia das outras festas: cada enfeite é um item separado. Os enfeites do gatinho e os tapetes são
-- "vagas" exclusivas (Catalog.Decor.Slot): o servidor deixa só um ligado por vez.

local LOVE_RED, LOVE_PINK, LOVE_LIGHT, LOVE_WHITE = rgb(226, 74, 100), rgb(244, 140, 172), rgb(252, 200, 216), rgb(255, 246, 248)
local CLOVER, CLOVER_DARK, CLOVER_LIGHT = rgb(96, 176, 92), rgb(56, 128, 70), rgb(156, 214, 124)
local GOLD, GOLD_DARK = rgb(250, 206, 72), rgb(212, 160, 44)
local FESTA = { rgb(240, 92, 120), rgb(250, 200, 60), rgb(80, 190, 232), rgb(120, 210, 110), rgb(172, 112, 222), rgb(250, 140, 60) }
local THREAD = rgb(236, 220, 196)
local CYL = { Shape = Enum.PartType.Cylinder }

local function merge(a: { [string]: any }?, b: { [string]: any }?): { [string]: any }
	local t = {}
	for k, v in a or {} do
		t[k] = v
	end
	for k, v in b or {} do
		t[k] = v
	end
	return t
end

-- disco (cilindro achatado) com a face virada pro +Z do frame
local function disc(m: Model, cf: CFrame, d: number, thick: number, color: Color3, props: { [string]: any }?): BasePart
	return part(m, Vector3.new(thick, d, d), cf * CFrame.Angles(0, math.rad(90), 0), color, merge(CYL, props))
end

-- disco deitado (face pra cima), centro em `pos`
local function flatDisc(m: Model, pos: Vector3, d: number, thick: number, color: Color3, props: { [string]: any }?): BasePart
	return part(m, Vector3.new(thick, d, d), upright(pos), color, merge(CYL, props))
end

-- frame deitado no chão/balcão: +Z do frame = pra cima, +Y do frame = pro fundo (-Z do mundo), girado `yaw` graus
local function lying(pos: Vector3, yaw: number?): CFrame
	return CFrame.new(pos) * CFrame.Angles(0, math.rad(yaw or 0), 0) * CFrame.Angles(-math.pi / 2, 0, 0)
end

-- coração no plano XY do frame (frente = +Z), `s` = largura (a altura é quase igual); o meio fica em (0, -0.1s)
local function heart(m: Model, cf: CFrame, s: number, color: Color3, thick: number, props: { [string]: any }?): { BasePart }
	return {
		part(m, Vector3.new(0.6 * s, 0.6 * s, thick), cf * CFrame.new(0, -0.16 * s, 0) * CFrame.Angles(0, 0, math.rad(45)), color, props),
		disc(m, cf * CFrame.new(-0.22 * s, 0.12 * s, 0), 0.52 * s, thick, color, props),
		disc(m, cf * CFrame.new(0.22 * s, 0.12 * s, 0), 0.52 * s, thick, color, props),
	}
end

-- babadinho em volta de um coração (bolinhas na borda de um coração de tamanho `s`), atrás dele
local function ruffle(m: Model, cf: CFrame, s: number, color: Color3, thick: number): { BasePart }
	local ps = heart(m, cf, s, color, thick)
	for _, sx in { -1, 1 } do
		for _, a in { -10, 40, 90 } do
			local r = math.rad(a)
			table.insert(ps, disc(m, cf * CFrame.new(sx * (0.22 + math.cos(r) * 0.27) * s, (0.12 + math.sin(r) * 0.27) * s, 0), 0.15 * s, thick, color))
		end
		for _, u in { 0.3, 0.65 } do
			table.insert(ps, disc(m, cf * CFrame.new(sx * 0.44 * s * (1 - u), -0.16 * s - 0.44 * s * u, 0), 0.15 * s, thick, color))
		end
	end
	return ps
end

-- trevinho de 3 folhas redondas (frente = +Z), `s` = tamanho
local function clover(m: Model, cf: CFrame, s: number, color: Color3, thick: number): { BasePart }
	local ps = {}
	for i = 0, 2 do
		local a = math.rad(90 + i * 120)
		table.insert(ps, disc(m, cf * CFrame.new(math.cos(a) * 0.27 * s, math.sin(a) * 0.27 * s, 0), 0.56 * s, thick, if i == 0 then color else color:Lerp(CLOVER_DARK, 0.25)))
	end
	table.insert(ps, part(m, Vector3.new(0.08 * s, 0.5 * s, thick * 0.8), cf * CFrame.new(0.12 * s, -0.42 * s, 0) * CFrame.Angles(0, 0, math.rad(25)), CLOVER_DARK))
	return ps
end

-- moedinha de ouro deitada
local function coin(m: Model, pos: Vector3, tilt: number?, yaw: number?): BasePart
	return part(m, Vector3.new(0.05, 0.24, 0.24), CFrame.new(pos) * CFrame.Angles(0, math.rad(yaw or 0), math.rad(90 + (tilt or 0))), GOLD, CYL)
end

-- máscara de carnaval (frente = +Z), `s` = largura
local function carnivalMask(m: Model, cf: CFrame, s: number, color: Color3, trim: Color3): { BasePart }
	local ps = {}
	local t = 0.08 * s
	for _, sx in { -1, 1 } do
		local eye = cf * CFrame.new(sx * 0.24 * s, 0, 0) * CFrame.Angles(0, 0, math.rad(sx * 12))
		table.insert(ps, part(m, Vector3.new(0.46 * s, 0.32 * s, t), eye, color))
		table.insert(ps, part(m, Vector3.new(0.2 * s, 0.16 * s, t), cf * CFrame.new(sx * 0.5 * s, 0.12 * s, 0) * CFrame.Angles(0, 0, math.rad(sx * 35)), color)) -- pontinha
		table.insert(ps, part(m, Vector3.new(0.17 * s, 0.1 * s, t * 1.2), eye * CFrame.new(-sx * 0.01 * s, 0.01 * s, 0), rgb(54, 40, 64))) -- olho vazado
		table.insert(ps, part(m, Vector3.new(0.46 * s, 0.05 * s, t * 1.15), eye * CFrame.new(0, -0.16 * s, 0), trim)) -- debrum
	end
	table.insert(ps, part(m, Vector3.new(0.18 * s, 0.14 * s, t), cf * CFrame.new(0, 0.06 * s, 0), color)) -- ponte do nariz
	table.insert(ps, disc(m, cf * CFrame.new(0, 0.17 * s, 0.01 * s), 0.12 * s, t * 1.3, trim)) -- pedrinha
	return ps
end

-- enfeite na cabeça do gato da vitrine (montado em cima de CAT_HEAD): acompanha a cabeça (respirando, montando,
-- trocando de pelagem) e some quando o gato não está lá
local function followCatHead(ps: { BasePart })
	local r = rig(CAT_HEAD, ps)
	local goal = {}
	for i, p in ps do
		goal[i] = p.Transparency
	end
	local showing = true
	addAnimator(function()
		local h = catHead
		local on = h ~= nil and h.Parent ~= nil and h:IsDescendantOf(container)
		if on ~= showing then
			showing = on
			for i, p in ps do
				p.Transparency = if on then goal[i] else 1
			end
		end
		if on and h then
			moveRig(r, CAT_HEAD:ToObjectSpace(h.CFrame))
		end
	end)
end

-- animação mais leve: só roda `hz` vezes por segundo (enfeites com muitas peças balançando devagar)
local function addSlowAnimator(hz: number, fn: (t: number) -> ())
	local last = -1
	addAnimator(function(t)
		local step = math.floor(t * hz)
		if step ~= last then
			last = step
			fn(t)
		end
	end)
end

-- varal entre âncoras (x) na altura `y` e profundidade `z`, com barriga `sag`; devolve a curva de cada vão
local function rope(m: Model, anchors: { number }, y: number, z: number, sag: number, color: Color3): { (u: number) -> Vector3 }
	local spans = {}
	for s = 1, #anchors - 1 do
		local a, b = anchors[s], anchors[s + 1]
		local function at(u: number): Vector3
			return Vector3.new(a + (b - a) * u, y - sag * math.sin(math.pi * u), z)
		end
		for k = 0, 5 do
			beam(m, at(k / 6), at((k + 1) / 6), 0.06, color)
		end
		spans[s] = at
	end
	return spans
end

local CAT_TOP = CAT_HEAD -- espaço da cabeça do gato: +X pro lado da carinha, +Z pra câmera

------------------------------------------------ Natal (balcão e tapete)

local XMAS_GREEN, XMAS_GREEN_LIGHT = rgb(84, 150, 92), rgb(140, 184, 104)
local WAX, WAX_SHADE = rgb(252, 244, 226), rgb(232, 218, 196)
-- no lado do barista do balcão, na frente da toalhinha junina (entre as cartinhas e o caixa), fora do meio do balcão
local CANDLES_X, CANDLES_Z = 2.9, 1.12

-- pinha deitada no balcão (+Y do frame = do cabo pra ponta): camadas de escamas giradas, mais finas na ponta
local function pinecone(m: Model, cf: CFrame, s: number)
	local browns = { rgb(132, 84, 52), rgb(104, 64, 40) }
	for i, w in { 0.2, 0.26, 0.26, 0.21, 0.14 } do
		local y = (i - 3) * 0.075 * s
		part(m, Vector3.new(w * s, 0.08 * s, w * s), cf * CFrame.new(0, y, 0) * CFrame.Angles(0, math.rad(i * 45), 0), browns[i % 2 + 1])
		if i <= 4 then
			-- pontinha clara das escamas
			part(m, Vector3.new(w * 0.7 * s, 0.03 * s, w * 0.7 * s), cf * CFrame.new(0, y + 0.045 * s, 0) * CFrame.Angles(0, math.rad(i * 45 + 22), 0), rgb(176, 126, 82))
		end
	end
	part(m, Vector3.new(0.04 * s, 0.08 * s, 0.04 * s), cf * CFrame.new(0, -0.22 * s, 0), rgb(90, 60, 40)) -- cabinho
end

-- raminho de visgo deitado (frame lying: +Y = pra onde o raminho aponta): pares de folhas compridas e um cachinho
-- de frutinhas (brancas, com uma vermelha de vez em quando)
local function mistletoe(m: Model, cf: CFrame, s: number, red: boolean)
	part(m, Vector3.new(0.035 * s, 0.5 * s, 0.035 * s), cf * CFrame.new(0, 0.1 * s, 0.03 * s), rgb(118, 140, 76)) -- galhinho
	for k, y in { 0.28, 0.0 } do
		for _, sx in { -1, 1 } do
			local leaf = cf * CFrame.new(sx * 0.12 * s, y * s, 0.025 * s) * CFrame.Angles(0, 0, math.rad(sx * (52 + k * 8)))
			part(m, Vector3.new(0.12 * s, 0.32 * s, 0.035 * s), leaf, if (k + sx) % 2 == 0 then XMAS_GREEN else XMAS_GREEN_LIGHT)
		end
	end
	for i, b in { { 0, 0.38 }, { -0.06, 0.32 }, { 0.06, 0.33 } } do
		local color = if red and i == 1 then rgb(214, 64, 64) else rgb(250, 250, 240)
		part(m, Vector3.new(0.085, 0.085, 0.085) * s, cf * CFrame.new(b[1] * s, b[2] * s, 0.07 * s), color, BALL)
	end
end

-- vela de pé no balcão: corpo de cera, escorridinhos, pavio e chama (a chama volta pra piscar)
local function candle(m: Model, base: Vector3, d: number, h: number): BasePart
	part(m, Vector3.new(h, d, d), upright(base + Vector3.new(0, h / 2, 0)), WAX, CYL)
	part(m, Vector3.new(0.04, d + 0.01, d + 0.01), upright(base + Vector3.new(0, h - 0.02, 0)), WAX_SHADE, CYL) -- borda derretida
	for _, a in { 0.9, 2.6 } do
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		part(m, Vector3.new(0.05, 0.12, 0.04), CFrame.lookAt(base + dir * d / 2 + Vector3.new(0, h - 0.07, 0), base + dir * 2 + Vector3.new(0, h - 0.07, 0)), WAX) -- escorrido
	end
	part(m, Vector3.new(0.025, 0.07, 0.025), base + Vector3.new(0, h + 0.035, 0), rgb(60, 44, 36)) -- pavio
	local flame = part(m, Vector3.new(0.06, 0.11, 0.06), CFrame.new(base + Vector3.new(0, h + 0.11, 0)) * CFrame.Angles(0, math.rad(45), 0), rgb(255, 206, 96), NEON)
	return flame
end

-- Velas de Natal: três velinhas (pequena, média e grande) no balcão, com pinhas e raminhos de visgo em volta da
-- base; as chamas tremulam e soltam uma luz bem fraquinha
BUILDERS.ChristmasCandles = function(m)
	local top = Layout.CounterHeight
	local c = Vector3.new(CANDLES_X, top, CANDLES_Z)
	-- { x, z, diâmetro, altura }: grande atrás à esquerda, média atrás à direita, pequena na frente
	local specs = { { -0.12, -0.06, 0.24, 0.62 }, { 0.14, -0.02, 0.21, 0.44 }, { 0.02, 0.16, 0.18, 0.28 } }
	local flames = {}
	for _, sp in specs do
		table.insert(flames, candle(m, c + Vector3.new(sp[1], 0, sp[2]), sp[3], sp[4]))
	end
	-- raminhos de visgo em volta, apontando pra fora
	for i, a in { -15, 50, 105, 160, 215 } do
		local r = math.rad(a)
		local p = c + Vector3.new(math.cos(r) * 0.27, 0, math.sin(r) * 0.24)
		mistletoe(m, lying(p, -a - 90), 0.62, i % 2 == 1)
	end
	-- pinhas deitadas no meio dos raminhos
	for _, pc in { { -0.3, 0.12, 70 }, { 0.3, 0.16, -40 }, { 0.1, -0.26, 15 } } do
		pinecone(m, CFrame.new(c + Vector3.new(pc[1], 0.085, pc[2])) * CFrame.Angles(0, math.rad(pc[3]), 0) * CFrame.Angles(0, 0, math.rad(90)), 0.72)
	end
	local glow = Instance.new("PointLight")
	glow.Color = rgb(255, 196, 130)
	glow.Range = 4
	glow.Brightness = 0.4
	glow.Shadows = false
	glow.Parent = flames[1]
	local rest = {}
	for i, f in flames do
		rest[i] = f.CFrame
	end
	addSlowAnimator(15, function(t)
		for i, f in flames do
			local n = math.noise(t * 2.5, i * 3.1)
			f.Size = Vector3.new(0.06, 0.11 + n * 0.03, 0.06)
			f.CFrame = rest[i] * CFrame.new(0, n * 0.02, 0) * CFrame.Angles(0, 0, math.noise(t * 1.7, i) * 0.15)
			f.Color = rgb(255, 196 + math.floor(n * 40), 96)
		end
		glow.Brightness = 0.35 + math.noise(t * 2, 9) * 0.12
	end)
end

-- Tapete de rena: carinha marrom deitada no chão (chifres pro fundo da sala), focinho clarinho e nariz vermelho;
-- no lugar do tapete de lã (só um tapete fica ligado)
BUILDERS.ChristmasRug = function(m)
	local c = Vector3.new(12.5, 0, -11.2)
	local frame = lying(c) -- +X = direita, +Y = pro fundo (topo da carinha), +Z = pra cima
	local function at(x: number, y: number, z: number): CFrame
		return frame * CFrame.new(x, y, z)
	end
	local brown, brownDark, tan = rgb(156, 100, 62), rgb(112, 70, 44), rgb(226, 186, 136)
	local antler = rgb(232, 206, 156)
	-- retângulo entre dois pontos do plano do tapete
	local function seg(a: Vector2, b: Vector2, w: number, z: number, color: Color3)
		local mid = (a + b) / 2
		local d = b - a
		part(m, Vector3.new(w, d.Magnitude + w * 0.6, 0.1), at(mid.X, mid.Y, z) * CFrame.Angles(0, 0, math.atan2(-d.X, d.Y)), color)
	end
	-- chifres (galhada com três pontas de cada lado), por baixo da cabeça
	for _, sx in { -1, 1 } do
		local root = Vector2.new(sx * 0.75, 0.9)
		local bend = Vector2.new(sx * 1.35, 2.0)
		local tip = Vector2.new(sx * 1.05, 2.95)
		seg(root, bend, 0.36, 0.05, antler)
		seg(bend, tip, 0.3, 0.05, antler)
		seg(Vector2.new(sx * 1.2, 1.7), Vector2.new(sx * 2.05, 2.25), 0.28, 0.05, antler)
		seg(Vector2.new(sx * 1.85, 2.1), Vector2.new(sx * 2.1, 2.75), 0.24, 0.05, antler)
		seg(Vector2.new(sx * 1.3, 2.3), Vector2.new(sx * 0.6, 2.7), 0.24, 0.05, antler)
		-- orelhas
		local ear = at(sx * 1.75, 0.55, 0.06) * CFrame.Angles(0, 0, math.rad(sx * 60))
		part(m, Vector3.new(0.62, 1.15, 0.1), ear, brownDark)
		part(m, Vector3.new(0.34, 0.72, 0.1), ear * CFrame.new(0, 0.05, 0.03), rgb(236, 160, 150))
	end
	-- cabeça: contorno escuro, rosto marrom
	disc(m, at(0, -0.35, 0.06), 3.75, 0.1, brownDark)
	disc(m, at(0, -0.35, 0.08), 3.45, 0.12, brown)
	-- focinho clarinho
	for _, sx in { -1, 1 } do
		disc(m, at(sx * 0.4, -1.15, 0.1), 1.55, 0.12, tan)
	end
	disc(m, at(0, -0.95, 0.1), 1.3, 0.12, tan)
	-- olhos com brilhinho
	for _, sx in { -1, 1 } do
		disc(m, at(sx * 0.72, 0.15, 0.12), 0.56, 0.12, rgb(44, 32, 30))
		disc(m, at(sx * 0.72 - 0.1, 0.25, 0.14), 0.17, 0.1, rgb(252, 250, 246))
		disc(m, at(sx * 1.15, -0.55, 0.1), 0.46, 0.12, rgb(232, 140, 130)) -- bochechas
	end
	-- boquinha
	seg(Vector2.new(-0.28, -1.62), Vector2.new(0, -1.75), 0.08, 0.13, brownDark)
	seg(Vector2.new(0, -1.75), Vector2.new(0.28, -1.62), 0.08, 0.13, brownDark)
	-- nariz vermelho (mais alto, fofinho) com brilho
	disc(m, at(0, -0.72, 0.15), 0.95, 0.18, rgb(220, 54, 58))
	disc(m, at(-0.16, -0.58, 0.2), 0.24, 0.1, rgb(255, 170, 170))
end

------------------------------------------------ Dia do Amor

-- Tiara do gatinho: anteninhas de mola com um coração de babadinho em cada ponta
BUILDERS.LoveCatTiara = function(m)
	local S = CAT_S
	local function at(x: number, y: number, z: number): CFrame
		return CAT_TOP * CFrame.new(x * S, y * S, z * S)
	end
	local ps = {
		part(m, Vector3.new(0.86, 0.09, 0.16) * S, at(0, 0.42, -0.02), LOVE_RED), -- tiara
		part(m, Vector3.new(0.09, 0.26, 0.16) * S, at(-0.44, 0.3, -0.02), LOVE_RED),
		part(m, Vector3.new(0.09, 0.26, 0.16) * S, at(0.44, 0.3, -0.02), LOVE_RED),
	}
	for _, sx in { -1, 1 } do
		local base = at(sx * 0.16, 0.46, -0.02).Position
		local tip = at(sx * 0.34, 1.05, 0.02).Position
		table.insert(ps, beam(m, base, tip, 0.05 * S, rgb(250, 226, 232)))
		local h = at(sx * 0.36, 1.17, 0.04) * CFrame.Angles(0, 0, math.rad(-sx * 12))
		for _, p in ruffle(m, h * CFrame.new(0, 0, -0.03 * S), 0.44 * S, LOVE_WHITE, 0.06 * S) do
			table.insert(ps, p)
		end
		for _, p in heart(m, h, 0.34 * S, LOVE_RED, 0.1 * S) do
			table.insert(ps, p)
		end
	end
	followCatHead(ps)
end

-- Cartinhas de coração espalhadas pelo balcão: umas com babado, outras escrito "be mine"
BUILDERS.LoveCounterCards = function(m)
	local top = Layout.CounterHeight
	local z0 = Layout.CounterZ
	-- { x, z, giro, tamanho, cor, babado, "be mine" }
	local cards = {
		{ 1.95, z0 + 0.95, 20, 0.62, LOVE_RED, true, false },
		{ 1.7, z0 - 0.85, -15, 0.72, LOVE_PINK, false, true },
		{ 0.15, z0 - 1.05, 10, 0.5, LOVE_LIGHT, true, false },
		{ 2.95, z0 - 1.0, -25, 0.7, LOVE_RED, false, true },
		{ 4.85, z0 - 1.15, 30, 0.45, LOVE_PINK, true, false },
		{ -0.75, z0 - 1.05, -8, 0.66, LOVE_RED, false, true },
	}
	for _, c in cards do
		local cf = lying(Vector3.new(c[1], top, c[2]), c[3])
		local s = c[4]
		if c[6] then
			ruffle(m, cf * CFrame.new(0, 0, 0.015), s * 1.3, LOVE_WHITE, 0.03)
		end
		heart(m, cf * CFrame.new(0, 0, 0.035), s, c[5], 0.03)
		if c[7] then
			local card = part(m, Vector3.new(0.78 * s, 0.36 * s, 0.01), cf * CFrame.new(0, -0.1 * s, 0.055), c[5], { Transparency = 1, CanQuery = false })
			local gui = Instance.new("SurfaceGui")
			gui.Face = Enum.NormalId.Back -- a face de cima (+Z do frame)
			gui.PixelsPerStud = 200
			gui.LightInfluence = 1
			gui.Parent = card
			local label = Instance.new("TextLabel")
			label.BackgroundTransparency = 1
			label.Size = UDim2.fromScale(1, 1)
			label.Text = "be mine"
			label.TextScaled = true
			label.Font = Enum.Font.FredokaOne
			label.TextColor3 = if c[5] == LOVE_RED then LOVE_WHITE else LOVE_RED
			label.Parent = gui
		end
	end
end

-- quadrinho de coração na parede (frame com +Z pra dentro da sala): moldura, fundo, coraçãozinho e fio no prego
local function heartFrame(m: Model, cf: CFrame, s: number, inner: Color3)
	heart(m, cf, s, rgb(150, 92, 62), 0.12)
	heart(m, cf * CFrame.new(0, 0.01 * s, 0.05), s * 0.8, inner, 0.06)
	heart(m, cf * CFrame.new(0, 0, 0.09), s * 0.34, LOVE_RED, 0.05)
	local nail = cf * CFrame.new(0, 0.62 * s, 0.02)
	part(m, Vector3.new(0.1, 0.1, 0.1), nail, rgb(120, 110, 100))
	for _, sx in { -1, 1 } do
		beam(m, nail.Position, (cf * CFrame.new(sx * 0.26 * s, 0.36 * s, 0.02)).Position, 0.04, THREAD)
	end
end

-- Quadros de coração: na parede da esquerda (entre as janelas e no fundo), na parede da porta (entre as janelas,
-- em cima da estante e perto da porta) e na parede da direita
BUILDERS.LoveWallFrames = function(m)
	local spots = {
		{ sideWall(-1, 6.7, -8), 1.9, LOVE_LIGHT },
		{ sideWall(-1, 7.2, -19.2), 1.5, LOVE_PINK },
		{ CFrame.new(-3, 8.2, WALL_Z), 1.05, LOVE_PINK },
		{ CFrame.new(-15.6, 10.6, WALL_Z), 1.4, LOVE_LIGHT },
		{ CFrame.new(6.4, 10.4, WALL_Z), 1.1, LOVE_LIGHT },
		{ sideWall(1, 10.2, -19.3), 1.3, LOVE_PINK },
	}
	for _, spec in spots do
		heartFrame(m, spec[1], spec[2], spec[3])
	end
end

-- Tapete de coração: no lugar do tapete de lã (só um tapete fica ligado)
BUILDERS.LoveRug = function(m)
	local c = Vector3.new(12.5, 0, -11.2)
	heart(m, lying(c + Vector3.new(0, 0.05, 0)), 6.1, LOVE_RED, 0.1)
	heart(m, lying(c + Vector3.new(0, 0.07, -0.05)), 5.3, LOVE_PINK, 0.12)
	heart(m, lying(c + Vector3.new(0, 0.09, -0.15)), 3.5, LOVE_LIGHT, 0.12)
	heart(m, lying(c + Vector3.new(0, 0.11, -0.3)), 1.5, LOVE_RED, 0.12)
	-- pontinhos brancos de costura em volta do coração do meio
	for i = 0, 9 do
		local a = i / 10 * math.pi * 2
		flatDisc(m, c + Vector3.new(math.cos(a) * 2.25, 0.1, -0.5 + math.sin(a) * 2.0), 0.3, 0.12, LOVE_WHITE)
	end
end

-- Pendentes de coração: em todas as janelas, fios pendurados no alto da janela com corações (pequeno e grande)
BUILDERS.LoveWindowHearts = function(m)
	local charms: { Rig } = {}
	local colors = { LOVE_RED, LOVE_PINK, LOVE_LIGHT }
	local count = 0
	for _, id in WINDOW_ORDER do
		local win = WINDOWS[id]
		local topY = win.Height / 2 + 0.05
		for j, u in { -0.32, 0, 0.32 } do
			count += 1
			local len = 1.2 + ((count % 3) * 0.45)
			local hang = win.Frame * CFrame.new(u * win.Width, topY, 0.5)
			local ps = { part(m, Vector3.new(0.04, len + 0.9, 0.04), hang * CFrame.new(0, -(len + 0.9) / 2, 0), THREAD) }
			local big = (count + j) % 2 == 0
			for k, spec in { { len * 0.45, if big then 0.45 else 0.7 }, { len + 0.55, if big then 0.75 else 0.45 } } do
				local color = colors[(count + k) % #colors + 1]
				for _, p in heart(m, hang * CFrame.new(0, -spec[1], 0.03), spec[2], color, 0.1) do
					table.insert(ps, p)
				end
			end
			table.insert(charms, rig(hang, ps))
		end
	end
	addSlowAnimator(30, function(t)
		for i, c in charms do
			moveRig(c, CFrame.Angles(math.sin(t * 1.1 + i * 0.9) * 0.06, 0, math.sin(t * 0.8 + i * 1.6) * 0.08))
		end
	end)
end

-- Varal de corações no teto: na viga da frente (z = -4), alternando coração pequeno e grande
BUILDERS.LoveHeartBunting = function(m)
	local z = Layout.Room.MinZ + 18.5 -- frente da viga em z = -4
	local spans = rope(m, { -17.5, -11.5, -5.8, 0, 5.8, 11.5, 17.5 }, BEAM_Y - 0.1, z, 0.75, LOVE_WHITE)
	local colors = { LOVE_RED, LOVE_PINK, LOVE_RED, LOVE_LIGHT }
	local hearts: { Rig } = {}
	local count = 0
	for _, at in spans do
		for k = 1, 4 do
			count += 1
			local p = at(k / 5)
			local s = if count % 2 == 0 then 0.85 else 0.5
			local cf = faceCamera(p) * CFrame.new(0, -0.5 * s, 0)
			table.insert(hearts, rig(CFrame.new(p), heart(m, cf, s, colors[count % #colors + 1], 0.12)))
		end
	end
	-- lacinhos nos apoios
	for _, x in { -11.5, -5.8, 0, 5.8, 11.5 } do
		heart(m, faceCamera(Vector3.new(x, BEAM_Y - 0.15, z + 0.1)), 0.35, LOVE_RED, 0.1)
	end
	addSlowAnimator(30, function(t)
		for i, h in hearts do
			moveRig(h, CFrame.Angles(math.sin(t * 1.2 + i * 0.7) * 0.1, 0, math.sin(t * 0.9 + i) * 0.07))
		end
	end)
end

------------------------------------------------ Dia de São Patrício

-- Cartola de duende: verde, com fivela dourada e um trevinho na fita
BUILDERS.PatrickCatHat = function(m)
	local S = CAT_S
	local head = CAT_TOP * CFrame.Angles(0, 0, math.rad(-10)) -- inclinadinha pro lado da carinha
	local function at(x: number, y: number, z: number): CFrame
		return head * CFrame.new(x * S, y * S, z * S)
	end
	local green, greenDark = rgb(62, 156, 84), rgb(40, 116, 64)
	local ps = {
		part(m, Vector3.new(1.02, 0.08, 0.88) * S, at(0, 0.42, 0), greenDark), -- aba
		part(m, Vector3.new(0.62, 0.66, 0.54) * S, at(0, 0.78, 0), green), -- copa
		part(m, Vector3.new(0.64, 0.05, 0.56) * S, at(0, 1.1, 0), greenDark),
		part(m, Vector3.new(0.65, 0.15, 0.57) * S, at(0, 0.54, 0), rgb(44, 38, 44)), -- fita
		part(m, Vector3.new(0.22, 0.17, 0.04) * S, at(0, 0.54, 0.29), GOLD), -- fivela
		part(m, Vector3.new(0.11, 0.08, 0.05) * S, at(0, 0.54, 0.29), rgb(44, 38, 44)),
	}
	for _, p in clover(m, at(0.24, 0.66, 0.29) * CFrame.Angles(0, 0, math.rad(-15)), 0.3 * S, CLOVER_LIGHT, 0.04 * S) do
		table.insert(ps, p)
	end
	followCatHead(ps)
end

-- Caldeirão de moedas: no balcão, entre a vitrine e o caixa, com moedinhas caídas em volta (uma brilha de vez em quando)
BUILDERS.PatrickCauldron = function(m)
	local top = Layout.CounterHeight
	local c = Vector3.new(-0.55, top, Layout.CounterZ + 0.25)
	local iron, ironDark = rgb(64, 62, 72), rgb(44, 42, 50)
	for i = 0, 2 do
		local a = i / 3 * math.pi * 2 + 0.4
		part(m, Vector3.new(0.12, 0.16, 0.12), c + Vector3.new(math.cos(a) * 0.3, 0.08, math.sin(a) * 0.3), ironDark) -- perninhas
	end
	part(m, Vector3.new(0.5, 0.86, 0.86), upright(c + Vector3.new(0, 0.42, 0)), iron, CYL) -- panela
	part(m, Vector3.new(0.2, 0.7, 0.7), upright(c + Vector3.new(0, 0.12, 0)), iron, CYL) -- fundo arredondado
	part(m, Vector3.new(0.12, 0.98, 0.98), upright(c + Vector3.new(0, 0.7, 0)), ironDark, CYL) -- borda
	for _, sx in { -1, 1 } do
		part(m, Vector3.new(0.08, 0.2, 0.2), CFrame.new(c + Vector3.new(sx * 0.5, 0.55, 0)) * CFrame.Angles(0, 0, math.rad(90)), ironDark, CYL) -- alcinhas
	end
	-- montinho de ouro
	flatDisc(m, c + Vector3.new(0, 0.75, 0), 0.8, 0.12, GOLD_DARK)
	flatDisc(m, c + Vector3.new(0, 0.86, 0), 0.6, 0.14, GOLD)
	flatDisc(m, c + Vector3.new(0.02, 0.97, 0.02), 0.36, 0.12, GOLD)
	local shine = {}
	for i, spec in { { -0.22, 0.98, 0.12, 20 }, { 0.18, 1.0, -0.1, -25 }, { 0.05, 1.1, 0.16, 35 }, { -0.1, 1.08, -0.18, -10 }, { 0.26, 0.93, 0.2, 15 } } do
		local p = coin(m, c + Vector3.new(spec[1], spec[2], spec[3]), spec[4], i * 50)
		if i % 2 == 1 then
			table.insert(shine, p)
		end
	end
	-- moedas caídas no balcão
	for i, spec in { { 0.35, -0.75 }, { -0.7, 0.95 }, { 0.05, -0.45 }, { 0.15, 0.85 }, { -0.35, -0.6 } } do
		local p = coin(m, Vector3.new(c.X + spec[1], top + 0.03, c.Z + spec[2]), 0, i * 70)
		if i == 2 or i == 4 then
			table.insert(shine, p)
		end
	end
	-- moeda em pé, encostada
	coin(m, c + Vector3.new(0.62, 0.13, 0.35), 75, 30)
	local last = -1
	addAnimator(function(t)
		local step = math.floor(t * 1.5)
		if step == last then
			return
		end
		last = step
		for i, p in shine do
			p.Color = if (i + step) % #shine == 0 then rgb(255, 246, 190) else GOLD
		end
	end)
end

-- Varal de trevos: entre as vigas do fundo (z = -11.5), trevinhos de tamanhos diferentes balançando
BUILDERS.PatrickCloverBunting = function(m)
	local z = -11.6
	local y = Layout.Room.Height - 1.1
	local anchors = { -17.5, -12, -6.5, -1, 4.5, 10, 17.5 }
	for i = 2, #anchors - 1 do
		part(m, Vector3.new(0.05, 1.1, 0.05), Vector3.new(anchors[i], y + 0.55, z), THREAD) -- fio até o teto
		disc(m, faceCamera(Vector3.new(anchors[i], y - 0.05, z + 0.08)), 0.36, 0.08, GOLD) -- moedinha no nó
	end
	local spans = rope(m, anchors, y, z, 0.7, rgb(240, 236, 200))
	local greens = { CLOVER, CLOVER_LIGHT, rgb(110, 190, 100) }
	local charms: { Rig } = {}
	local count = 0
	for _, at in spans do
		for k = 1, 3 do
			count += 1
			local p = at(k / 4)
			local s = if count % 2 == 0 then 0.8 else 0.5
			local len = 0.15 + (count % 3) * 0.15
			local thread = part(m, Vector3.new(0.03, len, 0.03), p - Vector3.new(0, len / 2, 0), THREAD)
			local ps = clover(m, faceCamera(p - Vector3.new(0, len + 0.3 * s, 0)), s, greens[count % #greens + 1], 0.1)
			table.insert(ps, thread)
			table.insert(charms, rig(CFrame.new(p), ps))
		end
	end
	addSlowAnimator(30, function(t)
		for i, c in charms do
			moveRig(c, CFrame.Angles(math.sin(t * 1.1 + i * 0.8) * 0.1, 0, math.sin(t * 0.9 + i * 1.3) * 0.12))
		end
	end)
end

-- Tapete de trevo de quatro folhas (no lugar do tapete de lã)
BUILDERS.PatrickRug = function(m)
	local c = Vector3.new(12.5, 0, -11.5)
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		local leaf = lying(c, 0) * CFrame.Angles(0, 0, a)
		heart(m, leaf * CFrame.new(0, 0.58 * 2.75 - 0.05, 0.05), 2.75, CLOVER_DARK, 0.1)
		heart(m, leaf * CFrame.new(0, 0.58 * 2.75 + 0.08, 0.07), 2.3, CLOVER, 0.12)
		part(m, Vector3.new(0.14, 1.5, 0.12), leaf * CFrame.new(0, 1.0, 0.09), CLOVER_LIGHT) -- nervura
	end
	flatDisc(m, c + Vector3.new(0, 0.09, 0), 0.9, 0.14, CLOVER_LIGHT)
	-- cabinho saindo pra frente
	local last = c + Vector3.new(0.3, 0.1, 0.6)
	for _, p in { Vector3.new(0.7, 0.1, 1.5), Vector3.new(0.6, 0.1, 2.4), Vector3.new(0.2, 0.1, 3.1) } do
		beam(m, last, c + p, 0.3, CLOVER_DARK)
		last = c + p
	end
end

-- trevos em volta da janela (frame da janela, na frente da moldura): { u (largura), v (altura), tamanho, giro }
local CLOVER_RING = {
	{ -0.55, 0.52, 0.95, 15 },
	{ -0.18, 0.55, 0.55, -10 },
	{ 0.22, 0.54, 0.75, 20 },
	{ 0.56, 0.4, 0.6, -25 },
	{ 0.57, -0.1, 0.8, 10 },
	{ 0.5, -0.5, 0.5, -15 },
	{ -0.56, -0.45, 0.7, 25 },
	{ -0.58, 0.05, 0.5, -20 },
}

-- Trevos nas janelas: trevinhos de vários tamanhos em volta de todas as janelas
BUILDERS.PatrickWindowClovers = function(m)
	local greens = { CLOVER, CLOVER_LIGHT, rgb(110, 190, 100) }
	for w, id in WINDOW_ORDER do
		local win = WINDOWS[id]
		for i, spec in CLOVER_RING do
			local cf = win.Frame * CFrame.new(spec[1] * win.Width, spec[2] * win.Height, 0.4) * CFrame.Angles(0, 0, math.rad(spec[4]))
			clover(m, cf, spec[3], greens[(i + w) % #greens + 1], 0.1)
		end
	end
end

-- Duende Espião: lá fora, na janela de trás da esquerda, um duende pequeno sobe devagar pra espiar dentro do café,
-- olha pros lados e se esconde de novo (tudo com tweens). Tocar nele faz ele se esconder na hora.
BUILDERS.PatrickLeprechaun = function(m)
	local id = currentId
	local DOWN = 3.6 -- quanto ele desce pra sumir atrás da parede
	local peek = Vector3.new(Layout.Room.MinX - 1.4, 6.3, -14.6) -- centro da cabeça quando está espiando
	local cf = faceCamera(peek)
	local ps = {}
	local function add(size: Vector3, at: CFrame, color: Color3, props: { [string]: any }?): BasePart
		local p = part(m, size, cf * at, color, props)
		table.insert(ps, p)
		return p
	end
	local skin, beard = rgb(250, 210, 180), rgb(232, 120, 52)
	local green, greenDark = rgb(62, 156, 84), rgb(40, 116, 64)
	local head = add(Vector3.new(0.9, 0.8, 0.8), CFrame.new(), skin)
	add(Vector3.new(1.0, 0.45, 0.82), CFrame.new(0, -0.38, 0.05), beard) -- barba
	add(Vector3.new(0.62, 0.32, 0.6), CFrame.new(0, -0.7, 0.08), beard)
	add(Vector3.new(0.5, 0.12, 0.08), CFrame.new(0, -0.18, 0.42), rgb(200, 96, 40)) -- bigodinho
	add(Vector3.new(0.2, 0.18, 0.12), CFrame.new(0, -0.04, 0.44), rgb(240, 170, 150)) -- nariz
	for _, sx in { -1, 1 } do
		add(Vector3.new(0.11, 0.13, 0.05), CFrame.new(sx * 0.19, 0.12, 0.41), EYE) -- olhinho
		add(Vector3.new(0.13, 0.07, 0.04), CFrame.new(sx * 0.3, -0.06, 0.41), rgb(246, 170, 170)) -- bochecha
		add(Vector3.new(0.14, 0.24, 0.2), CFrame.new(sx * 0.5, 0.02, 0), skin) -- orelha
		add(Vector3.new(0.3, 0.22, 0.3), CFrame.new(sx * 0.62, -0.95, 0.45), green) -- mãozinha segurando a janela
	end
	add(Vector3.new(1.3, 0.1, 1.15), CFrame.new(0, 0.44, 0), greenDark) -- aba da cartola
	add(Vector3.new(0.82, 0.75, 0.72), CFrame.new(0, 0.85, 0), green)
	add(Vector3.new(0.84, 0.16, 0.74), CFrame.new(0, 0.56, 0), rgb(44, 38, 44)) -- fita
	add(Vector3.new(0.26, 0.2, 0.05), CFrame.new(0, 0.56, 0.38), GOLD) -- fivela
	local body = rig(cf, ps)

	-- tweens mexem nesses valores; o rig acompanha
	local up = Instance.new("NumberValue") -- 1 = espiando, 0 = escondido
	up.Value = 1
	up.Parent = m
	local turn = Instance.new("NumberValue") -- inclina a cabecinha (radianos)
	turn.Parent = m
	local function pose()
		moveRig(body, CFrame.new(0, (up.Value - 1) * DOWN, 0) * CFrame.Angles(0, 0, turn.Value))
	end
	for _, v in { up, turn } do
		v.Changed:Connect(function()
			if not appearing[id] then
				pose()
			end
		end)
	end
	local function tween(v: NumberValue, goal: number, time: number, style: Enum.EasingStyle?, dir: Enum.EasingDirection?)
		TweenService:Create(v, TweenInfo.new(time, style or Enum.EasingStyle.Sine, dir or Enum.EasingDirection.InOut), { Value = goal }):Play()
		task.wait(time)
	end
	local function alive(): boolean
		return built[id] == m
	end
	local hiding = false
	clickables[head] = function()
		if hiding or appearing[id] or up.Value < 0.5 then
			return
		end
		hiding = true
		Sfx.play("CutePop")
		TweenService:Create(turn, TweenInfo.new(0.15), { Value = 0 }):Play()
		TweenService:Create(up, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Value = 0 }):Play()
	end
	task.spawn(function()
		local t0 = os.clock()
		repeat
			task.wait(0.2)
		until (built[id] == m and not appearing[id]) or os.clock() - t0 > 30
		task.wait(1.5)
		while alive() do
			if not hiding then
				tween(up, 0, 0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			end
			task.wait(3 + math.random() * 3)
			hiding = false
			if not alive() then
				break
			end
			-- sobe devagarinho até os olhos, para, e aparece de vez
			tween(up, 0.8, 0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			task.wait(0.6)
			if hiding or not alive() then
				continue
			end
			tween(up, 1, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			for _, a in { 0.25, -0.25, 0 } do
				if hiding or not alive() then
					break
				end
				tween(turn, a, 0.35)
				task.wait(0.5)
			end
			if not hiding and alive() then
				task.wait(1.2)
			end
		end
	end)
end

------------------------------------------------ Carnaval

-- Tiara de máscara: tiara dourada com uma maskinha de carnaval e três peninhas em cima
BUILDERS.CarnivalCatMask = function(m)
	local S = CAT_S
	local function at(x: number, y: number, z: number): CFrame
		return CAT_TOP * CFrame.new(x * S, y * S, z * S)
	end
	local ps = {
		part(m, Vector3.new(0.86, 0.09, 0.16) * S, at(0, 0.42, -0.04), GOLD),
		part(m, Vector3.new(0.09, 0.26, 0.16) * S, at(-0.44, 0.3, -0.04), GOLD),
		part(m, Vector3.new(0.09, 0.26, 0.16) * S, at(0.44, 0.3, -0.04), GOLD),
	}
	for i, spec in { { -0.16, -20, FESTA[1] }, { 0, 0, FESTA[3] }, { 0.16, 20, FESTA[2] } } do
		table.insert(ps, part(m, Vector3.new(0.1, 0.55, 0.05) * S, at(spec[1], 0.9 + (if i == 2 then 0.06 else 0), -0.08) * CFrame.Angles(0, 0, math.rad(spec[2])), spec[3]))
	end
	for _, p in carnivalMask(m, at(0, 0.66, 0.02), 0.82 * S, FESTA[5], GOLD) do
		table.insert(ps, p)
	end
	followCatHead(ps)
end

-- confetes deitados em volta de um ponto (balcão ou chão), `n` pedacinhos num raio entre r0 e r1
local function confetti(m: Model, rng: Random, center: Vector3, r0: number, r1: number, n: number, size: number)
	for i = 1, n do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(r0, r1)
		local pos = center + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
		local shape = if i % 3 == 0 then CYL else nil
		if shape then
			flatDisc(m, pos + Vector3.new(0, 0.015, 0), size, 0.03, FESTA[i % #FESTA + 1], { CastShadow = false, CanQuery = false })
		else
			part(m, Vector3.new(size, 0.03, size * 0.6), CFrame.new(pos + Vector3.new(0, 0.015, 0)) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0), FESTA[i % #FESTA + 1], {
				CastShadow = false,
				CanQuery = false,
			})
		end
	end
end

-- Pandeiro azul clarinho deitado no balcão (um pouco inclinado), com confetes em volta
BUILDERS.CarnivalTambourine = function(m)
	local top = Layout.CounterHeight
	local c = Vector3.new(0.95, top, Layout.CounterZ + 0.45)
	local cf = CFrame.new(c + Vector3.new(0, 0.2, 0)) * CFrame.Angles(math.rad(10), math.rad(20), 0)
	local blue, blueDark = rgb(150, 210, 246), rgb(110, 176, 222)
	part(m, Vector3.new(0.26, 1.0, 1.0), cf * CFrame.Angles(0, 0, math.rad(90)), blue, CYL) -- aro
	part(m, Vector3.new(0.27, 0.86, 0.86), cf * CFrame.Angles(0, 0, math.rad(90)), rgb(250, 242, 222), CYL) -- couro
	part(m, Vector3.new(0.28, 0.3, 0.3), cf * CFrame.Angles(0, 0, math.rad(90)), blueDark, CYL) -- estrelinha pintada
	for _, y in { -0.1, 0.1 } do
		part(m, Vector3.new(0.03, 1.02, 1.02), cf * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.rad(90)), blueDark, CYL) -- frisos
	end
	-- platinelas (as chapinhas) em volta do aro
	for i = 0, 4 do
		local a = i / 5 * math.pi * 2 + 0.3
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		part(m, Vector3.new(0.04, 0.17, 0.17), cf * CFrame.new(dir * 0.5) * CFrame.Angles(0, -a, 0), rgb(220, 222, 230), CYL)
	end
	-- fitinhas coloridas
	for i, dz in { -0.08, 0.08 } do
		local p0 = (cf * CFrame.new(0.5, 0, dz)).Position
		beam(m, p0, Vector3.new(p0.X + 0.55, top + 0.03, p0.Z + dz * 4 + 0.15), 0.05, FESTA[i * 2])
	end
	confetti(m, Random.new(7), Vector3.new(c.X, top, c.Z), 0.62, 0.95, 12, 0.13)
end

-- Confetes espalhados pelo chão do salão (em cima dos tapetes, quando caem neles)
BUILDERS.CarnivalConfetti = function(m)
	local rng = Random.new(42)
	local function y(x: number, z: number): number
		-- tapete das mesas (Scenery) e o tapete da loja, um pouco mais altos que o chão
		if (x > -17 and x < -6 and z > -17.5 and z < -4.5) or (x > 9 and x < 16 and z > -14.5 and z < -8.5) then
			return 0.17
		end
		return 0.02
	end
	for i = 1, 150 do
		local x, z
		if i % 3 == 0 then
			-- lado do barista (o chão que mais aparece na tela), sem entrar embaixo dos balcões
			x = rng:NextNumber(-12, 12)
			z = rng:NextNumber(2.2, 8.5)
		else
			x = rng:NextNumber(Layout.Room.MinX + 0.8, Layout.Room.MaxX - 0.8)
			z = rng:NextNumber(Layout.Room.MinZ + 0.8, Layout.CounterZ - 2)
		end
		local pos = Vector3.new(x, y(x, z), z)
		local color = FESTA[i % #FESTA + 1]
		if i % 4 == 0 then
			flatDisc(m, pos + Vector3.new(0, 0.015, 0), 0.3, 0.03, color, { CastShadow = false, CanQuery = false })
		else
			part(m, Vector3.new(0.36, 0.03, 0.22), CFrame.new(pos + Vector3.new(0, 0.015, 0)) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0), color, {
				CastShadow = false,
				CanQuery = false,
			})
		end
	end
	-- pedacinhos de serpentina no chão
	for i = 1, 8 do
		local start = Vector3.new(rng:NextNumber(-15, 15), 0, rng:NextNumber(-19, -4))
		local start2 = Vector3.new(start.X, y(start.X, start.Z) + 0.03, start.Z)
		local last = start2
		local a = rng:NextNumber(0, math.pi * 2)
		for k = 1, 4 do
			a += 1.4
			local p = start2 + Vector3.new(math.cos(a) * 0.3 + k * 0.25, 0, math.sin(a) * 0.3)
			beam(m, last, p, 0.06, FESTA[(i + 2) % #FESTA + 1], { CastShadow = false, CanQuery = false })
			last = p
		end
	end
end

-- serpentina caindo do teto: uma espiral de pedacinhos; devolve as peças (pivô no teto)
local function streamer(m: Model, top: Vector3, len: number, color: Color3, phase: number): { BasePart }
	local ps = {}
	local n = 9
	local last = top
	for k = 1, n do
		local u = k / n
		local a = phase + u * math.pi * 4
		local r = 0.18 + u * 0.12
		local p = top + Vector3.new(math.cos(a) * r, -u * len, math.sin(a) * r)
		table.insert(ps, beam(m, last, p, 0.1, color, { CastShadow = false }))
		last = p
	end
	return ps
end

-- Serpentinas: espirais coloridas caindo do teto entre as vigas, girando devagar
BUILDERS.CarnivalStreamers = function(m)
	local spots = {
		{ -15.5, -12 },
		{ -12, -16.5 },
		{ -7, -12.2 },
		{ -3, -16.8 },
		{ 1, -12.4 },
		{ 5.5, -16.5 },
		{ 9, -12 },
		{ 13, -16.6 },
		{ 16, -11.8 },
		{ -10.5, -6.8 },
		{ 1.5, -6.5 },
		{ 11, -7 },
	}
	local twirls: { Rig } = {}
	for i, s in spots do
		local top = Vector3.new(s[1], Layout.Room.Height, s[2])
		local len = 1.8 + (i % 3) * 0.6
		table.insert(twirls, rig(CFrame.new(top), streamer(m, top, len, FESTA[i % #FESTA + 1], i * 1.3)))
	end
	addSlowAnimator(30, function(t)
		for i, r in twirls do
			moveRig(r, CFrame.Angles(0, math.sin(t * 0.7 + i) * 0.6, math.sin(t * 1.1 + i * 1.7) * 0.05))
		end
	end)
end

-- Máscaras nas janelas: máscaras coloridas de vários tamanhos coladas no vidro, com fitinhas
BUILDERS.CarnivalWindowMasks = function(m)
	-- { u (largura), v (altura), tamanho, giro }
	local layouts = {
		{ { -0.3, 0.12, 1.5, -12 }, { 0.28, -0.08, 1.0, 15 }, { 0.1, 0.32, 0.8, -5 } },
		{ { 0.26, 0.15, 1.4, 10 }, { -0.28, -0.05, 1.1, -15 } },
	}
	local count = 0
	for w, id in WINDOW_ORDER do
		local win = WINDOWS[id]
		for _, spec in layouts[w % 2 + 1] do
			count += 1
			local cf = win.Frame * CFrame.new(spec[1] * win.Width, spec[2] * win.Height, 0.35) * CFrame.Angles(0, 0, math.rad(spec[4]))
			local color = FESTA[count % #FESTA + 1]
			carnivalMask(m, cf, spec[3], color, if color == FESTA[2] then FESTA[5] else GOLD)
			-- fitinhas penduradas nas pontas
			for k, sx in { -1, 1 } do
				local p0 = (cf * CFrame.new(sx * 0.55 * spec[3], 0.1 * spec[3], 0)).Position
				beam(m, p0, p0 + Vector3.new(0, -0.6 * spec[3], 0) + win.Frame.RightVector * sx * 0.1, 0.05, FESTA[(count + k * 2) % #FESTA + 1])
			end
		end
	end
end

-- sombrinha de frevo pendurada num fio que desce `drop` do teto (`top`); gomos coloridos, inclinada pra câmera ver
local function frevoUmbrella(m: Model, top: Vector3, drop: number, s: number): { BasePart }
	local colors = { rgb(232, 64, 72), rgb(250, 204, 60), rgb(70, 170, 90), rgb(70, 140, 230) }
	local c = top - Vector3.new(0, drop, 0)
	local ps = { part(m, Vector3.new(0.04, drop, 0.04), top - Vector3.new(0, drop / 2, 0), THREAD) } -- fio
	local tilt = CFrame.new(c) * CFrame.Angles(math.rad(28), 0, 0)
	for k = 0, 7 do
		local a = k / 8 * math.pi * 2
		local seg = tilt * CFrame.Angles(0, a, 0) * CFrame.new(0, -0.2 * s, -0.48 * s) * CFrame.Angles(math.rad(-26), 0, 0)
		table.insert(ps, part(m, Vector3.new(0.62 * s, 0.05, 1.0 * s), seg, colors[k % #colors + 1]))
	end
	table.insert(ps, part(m, Vector3.new(0.2, 0.2, 0.2) * s, tilt * CFrame.new(0, 0.05 * s, 0), GOLD, BALL)) -- pontinha
	table.insert(ps, part(m, Vector3.new(0.06, 1.1 * s, 0.06), tilt * CFrame.new(0, -0.55 * s, 0), rgb(240, 236, 230))) -- cabo
	table.insert(ps, part(m, Vector3.new(0.08, 0.08, 0.3 * s), tilt * CFrame.new(0, -1.1 * s, 0.12 * s), rgb(232, 64, 72))) -- ganchinho
	return ps
end

-- Sombrinhas de frevo: penduradas no teto entre as luminárias, girando devagar
BUILDERS.CarnivalUmbrellas = function(m)
	-- { x, z, quanto desce, tamanho }
	local spots = { { -11.5, -7.4, 1.6, 1.1 }, { 5.2, -7.2, 1.7, 1 }, { -4.5, -15.5, 1.5, 1 }, { 12.6, -15.2, 1.5, 1.1 } }
	local umbrellas: { Rig } = {}
	for _, s in spots do
		local top = Vector3.new(s[1], Layout.Room.Height, s[2])
		table.insert(umbrellas, rig(CFrame.new(top), frevoUmbrella(m, top, s[3], s[4])))
	end
	addSlowAnimator(30, function(t)
		for i, u in umbrellas do
			moveRig(u, CFrame.Angles(math.sin(t * 0.9 + i) * 0.04, t * 0.5 + i, 0))
		end
	end)
end

------------------------------------------------ Festa Junina

local STRAW, STRAW_DARK = rgb(236, 200, 120), rgb(200, 158, 86)
local CHITA_RED = rgb(214, 56, 64)

-- Chapéu de palha: aba larga redondinha, fita vermelha com remendo xadrez e fiapos de palha
BUILDERS.JuninaCatHat = function(m)
	local S = CAT_S
	local head = CAT_TOP * CFrame.Angles(math.rad(-6), 0, math.rad(8))
	local function at(x: number, y: number, z: number): CFrame
		return head * CFrame.new(x * S, y * S, z * S)
	end
	local ps = {
		part(m, Vector3.new(0.07, 1.4, 1.4) * S, at(0, 0.42, 0) * CFrame.Angles(0, 0, math.rad(90)), STRAW, CYL), -- aba
		part(m, Vector3.new(0.4, 0.72, 0.72) * S, at(0, 0.62, 0) * CFrame.Angles(0, 0, math.rad(90)), STRAW, CYL), -- copa
		part(m, Vector3.new(0.1, 0.6, 0.6) * S, at(0, 0.84, 0) * CFrame.Angles(0, 0, math.rad(90)), STRAW_DARK, CYL),
		part(m, Vector3.new(0.12, 0.74, 0.74) * S, at(0, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)), rgb(220, 64, 64), CYL), -- fita
		part(m, Vector3.new(0.18, 0.16, 0.04) * S, at(0.12, 0.62, 0.35), rgb(90, 150, 230)), -- remendo
		part(m, Vector3.new(0.08, 0.08, 0.045) * S, at(0.08, 0.66, 0.35), rgb(250, 250, 250)),
		part(m, Vector3.new(0.08, 0.08, 0.045) * S, at(0.16, 0.58, 0.35), rgb(250, 250, 250)),
	}
	-- trançado da aba e fiapos
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2 + 0.2
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		table.insert(ps, part(m, Vector3.new(0.05, 0.08, 0.3) * S, at(dir.X * 0.52, 0.43, dir.Z * 0.52) * CFrame.Angles(0, -a, 0), STRAW_DARK))
		if i % 2 == 0 then
			table.insert(ps, part(m, Vector3.new(0.04, 0.04, 0.16) * S, at(dir.X * 0.74, 0.42, dir.Z * 0.74) * CFrame.Angles(0, -a + 0.3, 0), STRAW_DARK)) -- fiapo
		end
	end
	followCatHead(ps)
end

-- espiga de milho (deitada ao longo do +Z do frame): grãos amarelos e palha verde
local function corn(m: Model, cf: CFrame, len: number)
	part(m, Vector3.new(0.2, 0.2, len), cf, rgb(250, 210, 80))
	for _, dz in { -0.3, 0, 0.3 } do
		part(m, Vector3.new(0.21, 0.21, 0.05), cf * CFrame.new(0, 0, dz * len), rgb(226, 176, 52)) -- fileiras de grãos
	end
	for _, sx in { -1, 1 } do
		part(m, Vector3.new(0.08, 0.16, len * 0.7), cf * CFrame.new(sx * 0.12, -0.03, -len * 0.42) * CFrame.Angles(0, sx * 0.3, 0), rgb(130, 186, 96)) -- palha
	end
end

-- Cestinha de milho: toalhinha xadrez azul no balcão (perto do caixa) com uma cestinha de espigas em cima
BUILDERS.JuninaCounterBasket = function(m)
	local top = Layout.CounterHeight
	local c = Vector3.new(3.2, top, Layout.CounterZ + 0.25)
	local cloth = CFrame.new(c) * CFrame.Angles(0, math.rad(8), 0)
	local W, D, N, M = 1.5, 1.1, 6, 4
	part(m, Vector3.new(W, 0.02, D), cloth * CFrame.new(0, 0.01, 0), rgb(250, 250, 246))
	for i = 0, N - 1 do
		for j = 0, M - 1 do
			if (i + j) % 2 == 0 then
				part(m, Vector3.new(W / N, 0.025, D / M), cloth * CFrame.new(-W / 2 + (i + 0.5) * W / N, 0.0125, -D / 2 + (j + 0.5) * D / M), rgb(96, 150, 220))
			end
		end
	end
	-- cestinha redonda
	local b = cloth * CFrame.new(0.05, 0.03, 0)
	part(m, Vector3.new(0.42, 0.85, 0.85), b * CFrame.new(0, 0.21, 0) * CFrame.Angles(0, 0, math.rad(90)), STRAW, CYL)
	for _, y in { 0.1, 0.26 } do
		part(m, Vector3.new(0.05, 0.87, 0.87), b * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.rad(90)), STRAW_DARK, CYL) -- trançado
	end
	part(m, Vector3.new(0.1, 0.92, 0.92), b * CFrame.new(0, 0.44, 0) * CFrame.Angles(0, 0, math.rad(90)), STRAW_DARK, CYL) -- borda
	local last = (b * CFrame.new(-0.42, 0.44, 0)).Position
	for k = 1, 6 do
		local a = k / 6 * math.pi
		local p = (b * CFrame.new(-math.cos(a) * 0.42, 0.44 + math.sin(a) * 0.55, 0)).Position
		beam(m, last, p, 0.07, STRAW_DARK) -- alça
		last = p
	end
	-- espigas saindo da cesta
	corn(m, b * CFrame.new(-0.12, 0.55, 0.05) * CFrame.Angles(math.rad(-25), math.rad(30), 0), 0.6)
	corn(m, b * CFrame.new(0.14, 0.58, -0.05) * CFrame.Angles(math.rad(-30), math.rad(-40), 0), 0.55)
	corn(m, b * CFrame.new(0.02, 0.5, 0.18) * CFrame.Angles(math.rad(-10), math.rad(95), 0), 0.5)
	-- uma espiga deitada do lado de fora, ao lado da cesta (em cima da toalhinha), com a palha aberta embaixo
	local lyingCorn = cloth * CFrame.new(0.66, 0.125, 0.12) * CFrame.Angles(0, math.rad(-20), 0)
	corn(m, lyingCorn, 0.62)
	part(m, Vector3.new(0.2, 0.04, 0.34), lyingCorn * CFrame.new(0.02, -0.08, -0.3) * CFrame.Angles(0, 0.25, 0), rgb(110, 166, 84))
end

-- girassol na parede (frame com +Z pra fora da parede): só a flor, sem caule; pétalas amarelas em duas camadas
-- e miolo marrom. `s` = tamanho (o diâmetro fica perto de 1.1 * s)
local function sunflower(m: Model, cf: CFrame, s: number)
	for i = 0, 3 do
		part(m, Vector3.new(1.1 * s, 0.26 * s, 0.05), cf * CFrame.Angles(0, 0, i * math.pi / 4), rgb(252, 204, 52))
		part(m, Vector3.new(0.92 * s, 0.24 * s, 0.05), cf * CFrame.new(0, 0, 0.02) * CFrame.Angles(0, 0, i * math.pi / 4 + math.pi / 8), rgb(242, 168, 40))
	end
	disc(m, cf * CFrame.new(0, 0, 0.05), 0.5 * s, 0.07, rgb(122, 76, 40))
	disc(m, cf * CFrame.new(0, 0, 0.08), 0.28 * s, 0.05, rgb(84, 50, 30))
end

-- trio em triângulo: grande embaixo à esquerda, médio embaixo à direita, pequeno em cima (posição, tamanho)
local SUNFLOWER_TRIO = { { -0.5, -0.3, 1.15 }, { 0.55, -0.25, 0.85 }, { 0.05, 0.6, 0.6 } }

-- Girassóis (id antigo JuninaWallDaisies, eram margaridas): um trio em cada ponto das paredes que aparece na tela
-- (entre as janelas das laterais, no fundo das laterais, entre as janelas do fundo e ao lado da porta, abaixo das
-- luminárias)
BUILDERS.JuninaWallDaisies = function(m)
	local spots: { { any } } = {
		{ sideWall(-1, 10.2, -8), 1 },
		{ sideWall(-1, 10.4, -19.2), 0.9 },
		{ sideWall(1, 9.7, -8), 0.9 },
		{ sideWall(1, 10.4, -17.4), 0.8 },
		{ CFrame.new(-3, 5.9, WALL_Z + 0.02), 0.55 },
		{ CFrame.new(6.2, 5.6, WALL_Z + 0.02), 0.85 },
	}
	for _, spot in spots do
		local k = spot[2]
		for i, f in SUNFLOWER_TRIO do
			sunflower(m, spot[1] * CFrame.new(f[1] * k, f[2] * k, i * 0.03) * CFrame.Angles(0, 0, math.rad(i * 17)), f[3] * k)
		end
	end
end

-- Tapete de chita: florido (vermelho, com flores grandes amarelas, azuis e brancas), no lugar do tapete de lã
BUILDERS.JuninaRug = function(m)
	local c = Vector3.new(12.5, 0, -11.5)
	part(m, Vector3.new(7, 0.1, 5), c + Vector3.new(0, 0.05, 0), rgb(250, 200, 60)) -- debrum amarelo
	part(m, Vector3.new(6.6, 0.12, 4.6), c + Vector3.new(0, 0.06, 0), CHITA_RED)
	-- flores grandes: { x, z, tamanho, pétala, miolo }
	local flowers = {
		{ -2.2, -1.2, 1.5, rgb(250, 210, 70), rgb(214, 56, 64) },
		{ 0.3, 0.6, 1.8, rgb(90, 150, 230), rgb(250, 230, 120) },
		{ 2.3, -1.0, 1.3, rgb(252, 250, 246), rgb(250, 200, 60) },
		{ -2.4, 1.3, 1.1, rgb(252, 250, 246), rgb(90, 150, 230) },
		{ 2.5, 1.35, 1.0, rgb(250, 210, 70), rgb(90, 150, 230) },
		{ 0.0, -1.5, 0.8, rgb(246, 150, 190), rgb(250, 230, 120) },
	}
	for i, f in flowers do
		local p = c + Vector3.new(f[1], 0.13, f[2])
		-- folhinhas verdes atrás
		for _, a in { 0.6, 3.6 } do
			local dir = Vector3.new(math.cos(a + i), 0, math.sin(a + i))
			part(m, Vector3.new(f[3] * 0.55, 0.12, f[3] * 0.25), CFrame.lookAt(p + dir * f[3] * 0.5, p + dir * 2) * CFrame.Angles(0, math.rad(90), 0), rgb(70, 150, 90))
		end
		for k = 0, 4 do
			local a = k / 5 * math.pi * 2 + i
			flatDisc(m, p + Vector3.new(math.cos(a) * f[3] * 0.28, 0.02, math.sin(a) * f[3] * 0.28), f[3] * 0.42, 0.12, f[4])
		end
		flatDisc(m, p + Vector3.new(0, 0.04, 0), f[3] * 0.3, 0.12, f[5])
	end
	-- franjas nas pontas
	for _, sx in { -1, 1 } do
		for k = -4, 4 do
			part(m, Vector3.new(0.5, 0.06, 0.16), c + Vector3.new(sx * 3.7, 0.03, k * 0.5), rgb(252, 246, 230))
		end
	end
end

-- Bandeirinhas: dois varais cruzando o teto em X, com bandeirinhas coloridas (recorte em "V" embaixo)
BUILDERS.JuninaFlags = function(m)
	local y = Layout.Room.Height - 1.0
	local lines = {
		{ Vector3.new(Layout.Room.MinX + 0.3, y, -3.4), Vector3.new(Layout.Room.MaxX - 0.3, y, -15.6) },
		{ Vector3.new(Layout.Room.MinX + 0.3, y, -15.6), Vector3.new(Layout.Room.MaxX - 0.3, y, -3.4) },
	}
	local flags: { Rig } = {}
	local count = 0
	for li, line in lines do
		local a, b = line[1], line[2]
		local spans = 4
		for sIdx = 0, spans - 1 do
			local p0 = a:Lerp(b, sIdx / spans)
			local p1 = a:Lerp(b, (sIdx + 1) / spans)
			local function at(u: number): Vector3
				return p0:Lerp(p1, u) - Vector3.new(0, 0.7 * math.sin(math.pi * u), 0)
			end
			for k = 0, 5 do
				beam(m, at(k / 6), at((k + 1) / 6), 0.05, THREAD)
			end
			if sIdx > 0 then
				part(m, Vector3.new(0.04, Layout.Room.Height - y, 0.04), p0 + Vector3.new(0, (Layout.Room.Height - y) / 2, 0), THREAD) -- fio até o teto
			end
			local dir = (p1 - p0).Unit
			local n = math.floor((p1 - p0).Magnitude / 0.95)
			for f = 1, n - 1 do
				count += 1
				local p = at(f / n)
				-- bandeirinha virada pra câmera, de lado pro varal
				local cf = CFrame.fromMatrix(p, dir, Vector3.yAxis)
				local color = FESTA[(count + li) % #FESTA + 1]
				local pieces = {
					part(m, Vector3.new(0.56, 0.36, 0.04), cf * CFrame.new(0, -0.2, 0), color),
					part(m, Vector3.new(0.22, 0.24, 0.04), cf * CFrame.new(-0.17, -0.48, 0), color),
					part(m, Vector3.new(0.22, 0.24, 0.04), cf * CFrame.new(0.17, -0.48, 0), color),
				}
				table.insert(flags, rig(CFrame.new(p), pieces))
			end
		end
	end
	addSlowAnimator(24, function(t)
		for i, f in flags do
			moveRig(f, CFrame.Angles(math.sin(t * 1.5 + i * 0.5) * 0.12, 0, 0))
		end
	end)
end

-- balão junino de papel (pendurado a partir de `cf`, pra baixo): gomos coloridos e uma chaminha embaixo
local function balloon(m: Model, cf: CFrame, len: number, s: number, colors: { Color3 }): ({ BasePart }, BasePart)
	local ps = { part(m, Vector3.new(0.04, len, 0.04), cf * CFrame.new(0, -len / 2, 0), THREAD) }
	local c = cf * CFrame.new(0, -len - 0.62 * s, 0) * CFrame.Angles(0, math.rad(45), 0)
	-- do topo pra baixo: { largura, altura, y }
	for i, tier in { { 0.32, 0.18, 0.55 }, { 0.62, 0.26, 0.34 }, { 0.82, 0.3, 0.06 }, { 0.6, 0.26, -0.22 }, { 0.3, 0.16, -0.42 } } do
		table.insert(ps, part(m, Vector3.new(tier[1], tier[2], tier[1]) * s, c * CFrame.new(0, tier[3] * s, 0), colors[(i - 1) % #colors + 1]))
	end
	table.insert(ps, part(m, Vector3.new(0.86, 0.06, 0.86) * s, c * CFrame.new(0, 0.2 * s, 0), rgb(252, 250, 246))) -- frisos
	table.insert(ps, part(m, Vector3.new(0.86, 0.06, 0.86) * s, c * CFrame.new(0, -0.08 * s, 0), rgb(252, 250, 246)))
	local flame = part(m, Vector3.new(0.14, 0.2, 0.14) * s, c * CFrame.new(0, -0.58 * s, 0), rgb(255, 170, 70), NEON)
	table.insert(ps, flame)
	return ps, flame
end

-- Balões juninos: dois balõezinhos de papel pendurados no alto de cada janela, balançando, com chaminha piscando
BUILDERS.JuninaWindowBalloons = function(m)
	local sets = {
		{ FESTA[1], FESTA[2] },
		{ FESTA[3], FESTA[2] },
		{ FESTA[4], FESTA[6] },
		{ FESTA[5], FESTA[2] },
	}
	local charms: { Rig } = {}
	local flames = {}
	local count = 0
	for _, id in WINDOW_ORDER do
		local win = WINDOWS[id]
		for _, u in { -0.27, 0.27 } do
			count += 1
			local hang = win.Frame * CFrame.new(u * win.Width, win.Height / 2 + 0.05, 0.6)
			local len = 0.8 + (count % 2) * 0.5
			local ps, flame = balloon(m, hang, len, 1.1, sets[count % #sets + 1])
			table.insert(charms, rig(hang, ps))
			table.insert(flames, flame)
		end
	end
	addSlowAnimator(30, function(t)
		for i, c in charms do
			moveRig(c, CFrame.Angles(math.sin(t * 1 + i * 0.9) * 0.05, 0, math.sin(t * 0.8 + i * 1.4) * 0.07))
		end
		for i, f in flames do
			f.Color = rgb(255, 150 + math.floor(math.noise(t * 3, i) * 60), 60)
		end
	end)
end

------------------------------------------------ Mesas (toalhas e arranjos de cada festa)

-- Mesas redondas do salão (as mesmas do Scenery.buildFurniture): o fundo à esquerda e a da direita aparecem na
-- câmera; a da frente à esquerda fica quase toda atrás da vitrine. As toalhas e os arranjos vão nas três.
-- Toalhas e arranjos são "vagas" exclusivas (Slot Tablecloth / TableCenter): só uma festa por vez em cada.
local DINING_TABLES = { Vector3.new(-10, 0, -14.5), Vector3.new(14, 0, -5), Vector3.new(-13, 0, -6.5) }
local TABLE_TOP = 3.0 -- tampo (em cima do pé), igual em todas
local CLOTH_R, CLOTH_DROP, CLOTH_CELL = 2.02, 0.5, 0.4 -- raio da toalha, quanto cai pela borda, quadradinho da estampa
local CLOTH_PANELS = 32 -- tiras em volta da borda (a barra pode ter estampa)
local CLOTH_TOP = TABLE_TOP + 0.04
-- o que já fica em cima de cada mesa (Scenery): xícara em (0.6, 0.4) e vasinho em (-0.5, -0.3) do centro.
-- O arranjo vai no meio e esconde o vasinho; o enfeite "ao lado" fica do lado esquerdo, na frente.
local SIDE_SPOT = Vector3.new(-0.62, 0, 0.18)

-- tira as peças do raycast e do toque: cliques e toques passam direto pela mesa
local function passThrough(m: Model)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanQuery = false
			p.CanTouch = false
		end
	end
end

-- o vasinho de cada mesa (peças do Scenery) some enquanto algum arranjo estiver montado
local vaseHiders = 0
local function setTableVases(visible: boolean)
	local cafe = workspace:FindFirstChild("Cafe")
	local furniture = cafe and cafe:FindFirstChild("Furniture")
	if not furniture then
		return
	end
	for _, t in furniture:GetChildren() do
		if t.Name ~= "Table" then
			continue
		end
		for _, p in t:GetChildren() do
			if not p:IsA("BasePart") then
				continue
			end
			for _, tp in DINING_TABLES do
				local rel = p.Position - tp
				if math.abs(rel.X + 0.5) < 0.05 and math.abs(rel.Z + 0.3) < 0.05 and rel.Y > TABLE_TOP then
					p.LocalTransparencyModifier = if visible then 0 else 1
				end
			end
		end
	end
end
local function hideTableVases(m: Model)
	vaseHiders += 1
	setTableVases(false)
	m.Destroying:Connect(function()
		vaseHiders = math.max(vaseHiders - 1, 0)
		if vaseHiders == 0 then
			setTableVases(true)
		end
	end)
end

type ClothSpec = {
	Base: Color3, -- tecido (tampo e barra)
	Cell: ((i: number, j: number, r: number) -> Color3?)?, -- estampa do tampo por quadradinho (nil = tecido)
	Skirt: ((k: number, row: number, x: number, z: number) -> Color3?)?, -- estampa da barra (row 1 = em cima, 2 = bainha)
	Ring: Color3?, -- faixa em volta da beirada do tampo
}

-- toalha redonda cobrindo o tampo e caindo um pouco pela borda; a estampa é feita de quadradinhos (pixel art)
local function tablecloth(m: Model, pos: Vector3, spec: ClothSpec)
	local c = Vector3.new(pos.X, pos.Y + CLOTH_TOP, pos.Z)
	part(m, Vector3.new(CLOTH_DROP, CLOTH_R * 2, CLOTH_R * 2), upright(c - Vector3.new(0, CLOTH_DROP / 2, 0)), spec.Base, CYL)
	local cellFn = spec.Cell
	if cellFn then
		local inside = (CLOTH_R - 0.02) ^ 2
		for j = -5, 4 do
			local z = (j + 0.5) * CLOTH_CELL
			-- junta os quadradinhos seguidos da mesma cor numa peça só
			local runStart, runColor = 0, nil :: Color3?
			for i = -5, 5 do
				local color: Color3? = nil
				if i <= 4 then
					local x = (i + 0.5) * CLOTH_CELL
					local cx, cz = math.abs(x) + CLOTH_CELL / 2, math.abs(z) + CLOTH_CELL / 2
					if cx * cx + cz * cz <= inside then
						color = cellFn(i, j, math.sqrt(x * x + z * z))
					end
				end
				if color ~= runColor then
					if runColor then
						local x0, x1 = runStart * CLOTH_CELL, i * CLOTH_CELL
						part(m, Vector3.new(x1 - x0, 0.03, CLOTH_CELL), c + Vector3.new((x0 + x1) / 2, 0.015, z), runColor)
					end
					runStart, runColor = i, color
				end
			end
		end
	end
	local ring = spec.Ring
	if ring then
		local r = CLOTH_R - 0.2
		local len = 2 * r * math.tan(math.pi / CLOTH_PANELS) + 0.03
		for k = 0, CLOTH_PANELS - 1 do
			local a = (k + 0.5) / CLOTH_PANELS * math.pi * 2
			local dir = Vector3.new(math.cos(a), 0, math.sin(a))
			local p = c + dir * r + Vector3.new(0, 0.015, 0)
			part(m, Vector3.new(len, 0.03, 0.34), CFrame.lookAt(p, p + dir), ring)
		end
	end
	local skirtFn = spec.Skirt
	if skirtFn then
		local r = CLOTH_R + 0.03
		local w = 2 * r * math.tan(math.pi / CLOTH_PANELS) + 0.01
		for k = 0, CLOTH_PANELS - 1 do
			local a = (k + 0.5) / CLOTH_PANELS * math.pi * 2
			local dir = Vector3.new(math.cos(a), 0, math.sin(a))
			for row = 1, 2 do
				local color = skirtFn(k, row, dir.X * r, dir.Z * r)
				if color then
					local h = CLOTH_DROP / 2 + (if row == 2 then 0.01 else 0.005)
					local y = if row == 1 then -CLOTH_DROP / 4 + 0.0025 else -CLOTH_DROP * 3 / 4 - 0.005
					local p = c + dir * r + Vector3.new(0, y, 0)
					part(m, Vector3.new(w, h, 0.04), CFrame.lookAt(p, p + dir), color)
				end
			end
		end
	end
end

-- pétala/moeda etc. espalhadas no tampo (fora do meio, da xícara e do enfeite do lado): { x, z, giro }
local CLOTH_SCATTER = {
	{ -1.2, -0.6, 20 },
	{ -0.95, 0.95, 75 },
	{ 0.15, 1.35, 130 },
	{ 1.3, -0.3, 40 },
	{ 0.8, -1.15, 160 },
	{ -0.3, -1.3, 100 },
	{ 1.35, 0.85, 10 },
	{ -1.55, 0.3, 140 },
	{ 0.2, -0.72, 60 },
	{ -0.75, -0.5, 15 },
	{ 0.55, 1.0, 95 },
	{ -0.4, 0.9, 50 },
}

-- xadrez de toalha de piquenique: quadrado escuro onde linha e coluna são pares, branco onde as duas são
-- ímpares e o tom do meio (tecido) no resto
local function gingham(dark: Color3, white: Color3): (a: number, b: number) -> Color3?
	return function(a, b)
		local ea, eb = a % 2 == 0, b % 2 == 0
		if ea and eb then
			return dark
		elseif not ea and not eb then
			return white
		end
		return nil
	end
end

-- toalha com borda: tecido `inner`, faixa `edge` em volta do tampo e na bainha
local function borderedCloth(inner: Color3, edge: Color3): ClothSpec
	return {
		Base = inner,
		Ring = edge,
		Skirt = function(_, row)
			return if row == 2 then edge else nil
		end,
	}
end

local function forTables(m: Model, fn: (pos: Vector3, index: number) -> ())
	for i, pos in DINING_TABLES do
		fn(pos, i)
	end
	passThrough(m)
end

-- vaso de bloquinhos (base, barriga, ombro, gargalo e boca) no centro `base`; `s` = escala. Retorna a boca.
local function blockVase(m: Model, base: Vector3, s: number, color: Color3, shade: Color3): Vector3
	part(m, Vector3.new(0.34, 0.06, 0.34) * s, base + Vector3.new(0, 0.03, 0) * s, shade)
	part(m, Vector3.new(0.44, 0.34, 0.44) * s, base + Vector3.new(0, 0.23, 0) * s, color)
	part(m, Vector3.new(0.46, 0.06, 0.46) * s, base + Vector3.new(0, 0.2, 0) * s, shade) -- faixinha
	part(m, Vector3.new(0.34, 0.08, 0.34) * s, base + Vector3.new(0, 0.44, 0) * s, color)
	part(m, Vector3.new(0.22, 0.14, 0.22) * s, base + Vector3.new(0, 0.55, 0) * s, color)
	part(m, Vector3.new(0.3, 0.06, 0.3) * s, base + Vector3.new(0, 0.65, 0) * s, shade)
	return base + Vector3.new(0, 0.66, 0) * s
end

-- chaminhas que tremulam (com luz fraquinha numa delas por mesa)
local function flicker(flames: { BasePart }, lights: { PointLight }, base: Color3)
	local rest = {}
	for i, f in flames do
		rest[i] = { f.CFrame, f.Size }
	end
	addSlowAnimator(15, function(t)
		for i, f in flames do
			local n = math.noise(t * 2.6, i * 3.1)
			f.Size = rest[i][2] * Vector3.new(1, 1 + n * 0.3, 1)
			f.CFrame = rest[i][1] * CFrame.new(0, n * rest[i][2].Y * 0.15, 0) * CFrame.Angles(0, 0, math.noise(t * 1.7, i) * 0.15)
			f.Color = base:Lerp(rgb(255, 236, 150), 0.3 + n * 0.5)
		end
		for i, l in lights do
			l.Brightness = 0.45 + math.noise(t * 2, i * 7) * 0.15
		end
	end)
end

local function softLight(parent: BasePart, color: Color3, range: number): PointLight
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = range
	light.Brightness = 0.45
	light.Shadows = false
	light.Parent = parent
	return light
end

-- Dia do Amor: toalhas rosa clarinho com pétalas de rosa vermelha
BUILDERS.LoveTablecloth = function(m)
	local petal = { LOVE_RED, rgb(196, 36, 60), rgb(214, 54, 78) }
	forTables(m, function(pos, ti)
		tablecloth(m, pos, {
			Base = rgb(248, 184, 208),
			Skirt = function(k, row)
				return if row == 2 and k % 2 == 0 then LOVE_WHITE else nil -- bainha de rendinha
			end,
		})
		for i, s in CLOTH_SCATTER do
			local p = pos + Vector3.new(s[1], CLOTH_TOP + 0.02, s[2])
			local cf = CFrame.new(p) * CFrame.Angles(0, math.rad(s[3] + ti * 37), 0) * CFrame.Angles(math.rad((i % 3 - 1) * 6), 0, 0)
			local color = petal[(i + ti) % #petal + 1]
			part(m, Vector3.new(0.26, 0.03, 0.17), cf, color)
			part(m, Vector3.new(0.14, 0.03, 0.2), cf * CFrame.new(0.08, 0.004, 0), color)
			part(m, Vector3.new(0.1, 0.034, 0.08), cf * CFrame.new(-0.04, 0.004, 0.02), color:Lerp(rgb(255, 160, 170), 0.35)) -- brilho
		end
	end)
end

-- Festa Junina: toalhas xadrez, amarela (fundo), vermelha (direita) e verde (frente)
BUILDERS.JuninaTablecloth = function(m)
	local white = rgb(255, 250, 238)
	local yellow = { Base = rgb(250, 214, 110), Dark = rgb(238, 172, 28) }
	local red = { Base = rgb(238, 140, 140), Dark = rgb(210, 46, 54) }
	local green = { Base = rgb(150, 210, 140), Dark = rgb(58, 148, 78) }
	forTables(m, function(pos, ti)
		local c = ({ yellow, red, green })[ti]
		local check = gingham(c.Dark, white)
		tablecloth(m, pos, {
			Base = c.Base,
			Cell = function(i, j)
				return check(i, j)
			end,
			Skirt = function(k, row)
				return check(k, row)
			end,
		})
	end)
end

-- São Patrício: toalhas verdes com moedinhas de ouro
BUILDERS.PatrickTablecloth = function(m)
	forTables(m, function(pos, ti)
		tablecloth(m, pos, {
			Base = rgb(70, 160, 92),
			Skirt = function(k, row)
				return if row == 2 then (if k % 2 == 0 then rgb(48, 124, 70) else GOLD) else nil
			end,
		})
		for i, s in CLOTH_SCATTER do
			if (i + ti) % 3 ~= 0 then
				coin(m, pos + Vector3.new(s[1], CLOTH_TOP + 0.03, s[2]), 0, s[3])
			end
		end
		-- montinho de moedas
		local stack = pos + Vector3.new(1.05, CLOTH_TOP, -0.75)
		for k = 0, 2 do
			coin(m, stack + Vector3.new(k * 0.02, 0.03 + k * 0.05, -k * 0.015), 0, k * 40)
		end
	end)
end

-- Halloween: toalhas roxas com borda laranja
BUILDERS.HalloweenTablecloth = function(m)
	forTables(m, function(pos)
		tablecloth(m, pos, borderedCloth(rgb(122, 72, 176), rgb(246, 140, 50)))
	end)
end

-- Natal: toalhas vermelhas com borda verde
BUILDERS.ChristmasTablecloth = function(m)
	forTables(m, function(pos)
		tablecloth(m, pos, borderedCloth(rgb(204, 52, 58), XMAS_GREEN))
	end)
end

-- Páscoa: toalhas listradas em tons pastel (rosa, azul, verde, amarelo e lilás)
BUILDERS.EasterTablecloth = function(m)
	local stripes = { rgb(244, 160, 196), rgb(140, 186, 240), rgb(150, 214, 166), rgb(250, 220, 110), rgb(190, 160, 240) }
	forTables(m, function(pos)
		tablecloth(m, pos, {
			Base = rgb(255, 250, 244),
			Cell = function(_, j)
				return stripes[j % #stripes + 1]
			end,
			Skirt = function(_, _, _, z)
				return stripes[math.floor(z / CLOTH_CELL) % #stripes + 1]
			end,
		})
	end)
end

-- Dia do Amor: vaso branco com uma rosa vermelha e uma velinha branca acesa ao lado
BUILDERS.LoveCenterpiece = function(m)
	hideTableVases(m)
	local flames, lights = {}, {}
	forTables(m, function(pos)
		local base = pos + Vector3.new(0, TABLE_TOP, 0)
		local mouth = blockVase(m, base, 1, rgb(250, 248, 244), rgb(226, 222, 220))
		local head = mouth + Vector3.new(0.03, 0.55, 0)
		beam(m, mouth - Vector3.new(0, 0.1, 0), head, 0.05, rgb(70, 140, 80))
		for _, sx in { -1, 1 } do
			local leaf = mouth + Vector3.new(sx * 0.1, 0.22 + sx * 0.06, 0)
			part(m, Vector3.new(0.2, 0.04, 0.1), CFrame.new(leaf) * CFrame.Angles(0, 0, math.rad(sx * 25)), rgb(96, 170, 90))
		end
		-- rosa de bloquinhos: miolo escuro, pétalas em volta e uma camada de fora mais aberta
		local cf = faceCamera(head)
		part(m, Vector3.new(0.18, 0.16, 0.18), cf, rgb(170, 22, 44))
		for k = 0, 3 do
			local a = k * math.pi / 2
			part(m, Vector3.new(0.15, 0.18, 0.06), cf * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, 0.1), LOVE_RED)
			part(m, Vector3.new(0.16, 0.12, 0.06), cf * CFrame.Angles(0, a + math.pi / 4, 0) * CFrame.new(0, -0.05, 0.14) * CFrame.Angles(math.rad(-20), 0, 0), rgb(206, 42, 66))
		end
		part(m, Vector3.new(0.08, 0.04, 0.08), cf * CFrame.new(0, 0.09, 0), rgb(130, 14, 34)) -- miolinho
		part(m, Vector3.new(0.3, 0.05, 0.3), cf * CFrame.new(0, -0.11, 0) * CFrame.Angles(0, math.rad(45), 0), rgb(80, 150, 84)) -- sépalas
		-- velinha num pires
		local cb = pos + Vector3.new(SIDE_SPOT.X, TABLE_TOP, SIDE_SPOT.Z)
		flatDisc(m, cb + Vector3.new(0, 0.06, 0), 0.3, 0.04, rgb(250, 248, 244))
		local flame = candle(m, cb + Vector3.new(0, 0.08, 0), 0.13, 0.22)
		table.insert(flames, flame)
		table.insert(lights, softLight(flame, rgb(255, 196, 130), 5))
	end)
	flicker(flames, lights, rgb(255, 196, 96))
end

-- Festa Junina: vaso azul com um girassol grande e uma mini fogueira ao lado
BUILDERS.JuninaCenterpiece = function(m)
	hideTableVases(m)
	local flames, lights = {}, {}
	forTables(m, function(pos)
		local base = pos + Vector3.new(0, TABLE_TOP, 0)
		local mouth = blockVase(m, base, 1.05, rgb(70, 124, 214), rgb(46, 92, 176))
		local head = mouth + Vector3.new(0, 0.75, 0)
		beam(m, mouth - Vector3.new(0, 0.1, 0), head, 0.07, rgb(84, 150, 70))
		for _, sx in { -1, 1 } do
			local leaf = mouth + Vector3.new(sx * 0.14, 0.3 + sx * 0.08, 0)
			part(m, Vector3.new(0.28, 0.05, 0.16), CFrame.new(leaf) * CFrame.Angles(0, 0, math.rad(sx * 20)), rgb(100, 172, 80))
		end
		sunflower(m, faceCamera(head) * CFrame.Angles(math.rad(-20), 0, 0), 0.72)
		-- mini fogueira: toras cruzadas em quadradinho, brasas e chamas
		local fb = pos + Vector3.new(SIDE_SPOT.X, TABLE_TOP, SIDE_SPOT.Z)
		flatDisc(m, fb + Vector3.new(0, 0.02, 0), 0.42, 0.04, rgb(150, 140, 130)) -- pedrinhas
		local wood, woodDark = rgb(140, 90, 56), rgb(104, 64, 40)
		for layer = 0, 2 do
			for _, s in { -1, 1 } do
				local off = if layer % 2 == 0 then Vector3.new(s * 0.1, 0, 0) else Vector3.new(0, 0, s * 0.1)
				local size = if layer % 2 == 0 then Vector3.new(0.07, 0.07, 0.34) else Vector3.new(0.34, 0.07, 0.07)
				part(m, size, fb + off + Vector3.new(0, 0.075 + layer * 0.065, 0), if (layer + s) % 2 == 0 then wood else woodDark)
			end
		end
		part(m, Vector3.new(0.16, 0.04, 0.16), fb + Vector3.new(0, 0.07, 0), rgb(255, 120, 40), NEON) -- brasa
		local f1 = part(m, Vector3.new(0.2, 0.28, 0.2), CFrame.new(fb + Vector3.new(0, 0.25, 0)) * CFrame.Angles(0, math.rad(45), 0), rgb(255, 140, 40), NEON)
		local f2 = part(m, Vector3.new(0.13, 0.24, 0.13), CFrame.new(fb + Vector3.new(0.02, 0.42, 0)) * CFrame.Angles(0, math.rad(20), 0), rgb(255, 196, 70), NEON)
		table.insert(flames, f1)
		table.insert(flames, f2)
		table.insert(lights, softLight(f1, rgb(255, 160, 80), 6))
	end)
	flicker(flames, lights, rgb(255, 150, 50))
end

-- São Patrício: vaso preto com um trevo dentro
BUILDERS.PatrickCenterpiece = function(m)
	hideTableVases(m)
	forTables(m, function(pos)
		local base = pos + Vector3.new(0, TABLE_TOP, 0)
		local mouth = blockVase(m, base, 1, rgb(40, 38, 44), rgb(24, 22, 28))
		part(m, Vector3.new(0.47, 0.03, 0.47), base + Vector3.new(0, 0.235, 0), GOLD) -- filete dourado
		local head = mouth + Vector3.new(0, 0.62, 0)
		beam(m, mouth - Vector3.new(0, 0.1, 0), head - Vector3.new(0, 0.2, 0), 0.05, CLOVER_DARK)
		clover(m, faceCamera(head) * CFrame.Angles(math.rad(-15), 0, 0), 0.78, CLOVER, 0.06)
		-- trevinho pequeno do lado
		local small = mouth + Vector3.new(-0.16, 0.28, 0.04)
		beam(m, mouth - Vector3.new(0, 0.1, 0), small - Vector3.new(0, 0.1, 0), 0.04, CLOVER_DARK)
		clover(m, faceCamera(small) * CFrame.Angles(0, 0, math.rad(20)), 0.4, CLOVER_LIGHT, 0.05)
	end)
end

-- Páscoa: ovo de Páscoa embrulhado em papel branco, com laço rosa clarinho, no meio da mesa
BUILDERS.EasterCenterpiece = function(m)
	hideTableVases(m)
	local S = 1.3
	local white, shade = rgb(252, 252, 250), rgb(226, 228, 234)
	local bow, bowDark = rgb(248, 172, 202), rgb(232, 136, 172)
	forTables(m, function(pos)
		local cf = faceCamera(pos + Vector3.new(0, TABLE_TOP, 0))
		local function at(x: number, y: number, z: number): CFrame
			return cf * CFrame.new(x * S, y * S, z * S)
		end
		-- ovo embrulhado: camadas de baixo pra cima { largura, altura }
		local y = 0
		for _, l in { { 0.36, 0.06 }, { 0.54, 0.12 }, { 0.64, 0.2 }, { 0.62, 0.16 }, { 0.52, 0.14 }, { 0.38, 0.1 }, { 0.22, 0.08 } } do
			part(m, Vector3.new(l[1], l[2], l[1] * 0.92) * S, at(0, y + l[2] / 2, 0), white)
			y += l[2]
		end
		-- dobrinhas do papel (vincos em pé) e um brilho
		for _, dx in { -0.2, 0.06, 0.24 } do
			part(m, Vector3.new(0.04, 0.42, 0.04) * S, at(dx, 0.36, 0.27 - math.abs(dx) * 0.25), shade)
		end
		part(m, Vector3.new(0.08, 0.16, 0.03) * S, at(-0.12, 0.48, 0.27), rgb(255, 255, 255))
		-- franzido em cima do laço: o papel abre em leque
		local neck = at(0, y + 0.04, 0)
		part(m, Vector3.new(0.12, 0.08, 0.12) * S, neck, white)
		for k = -2, 2 do
			part(m, Vector3.new(0.1, 0.24, 0.05) * S, neck * CFrame.Angles(0, 0, math.rad(k * 22)) * CFrame.new(0, 0.14 * S, 0), if k % 2 == 0 then white else shade)
		end
		-- laço rosa: fita em volta, nozinho, duas alças e duas pontas caindo
		local knot = neck * CFrame.new(0, 0, 0.07 * S)
		part(m, Vector3.new(0.18, 0.06, 0.18) * S, neck, bow)
		part(m, Vector3.new(0.08, 0.08, 0.06) * S, knot, bowDark)
		for _, sx in { -1, 1 } do
			part(m, Vector3.new(0.18, 0.12, 0.05) * S, knot * CFrame.new(sx * 0.12 * S, 0.03 * S, 0) * CFrame.Angles(0, 0, math.rad(sx * 20)), bow)
			part(m, Vector3.new(0.06, 0.06, 0.055) * S, knot * CFrame.new(sx * 0.16 * S, 0.04 * S, 0), bowDark) -- furinho da alça
			part(m, Vector3.new(0.05, 0.18, 0.04) * S, knot * CFrame.new(sx * 0.06 * S, -0.12 * S, 0) * CFrame.Angles(0, 0, math.rad(sx * 15)), bow)
		end
	end)
end

-- Halloween: caldeirãozinho com poção verde borbulhando e fumacinha verde subindo
BUILDERS.HalloweenCenterpiece = function(m)
	hideTableVases(m)
	local S = 1.3
	local bubbles: { { BasePart } } = {}
	forTables(m, function(pos)
		local c = pos + Vector3.new(0, TABLE_TOP, 0)
		local function at(x: number, y: number, z: number): Vector3
			return c + Vector3.new(x, y, z) * S
		end
		local iron, ironDark = rgb(64, 62, 72), rgb(44, 42, 50)
		for i = 0, 2 do
			local a = i / 3 * math.pi * 2 + 0.4
			part(m, Vector3.new(0.08, 0.1, 0.08) * S, at(math.cos(a) * 0.2, 0.05, math.sin(a) * 0.2), ironDark) -- perninhas
		end
		part(m, Vector3.new(0.36, 0.6, 0.6) * S, upright(at(0, 0.3, 0)), iron, CYL) -- panela
		part(m, Vector3.new(0.14, 0.48, 0.48) * S, upright(at(0, 0.1, 0)), iron, CYL) -- fundo
		part(m, Vector3.new(0.08, 0.68, 0.68) * S, upright(at(0, 0.5, 0)), ironDark, CYL) -- borda
		for _, sx in { -1, 1 } do
			part(m, Vector3.new(0.06, 0.14, 0.14) * S, CFrame.new(at(sx * 0.35, 0.4, 0)) * CFrame.Angles(0, 0, math.rad(90)), ironDark, CYL) -- alcinhas
		end
		local potion = flatDisc(m, at(0, 0.52, 0), 0.52 * S, 0.04, rgb(120, 230, 90), NEON)
		local bs = {}
		for _, o in { { -0.1, 0.06 }, { 0.12, -0.04 }, { 0.0, -0.14 } } do
			table.insert(bs, part(m, Vector3.new(0.08, 0.08, 0.08) * S, at(o[1], 0.56, o[2]), rgb(170, 250, 130), NEON))
		end
		table.insert(bubbles, bs)
		-- fumacinha verde suave
		local smoke = Instance.new("ParticleEmitter")
		smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
		smoke.Color = ColorSequence.new(rgb(140, 240, 110), rgb(90, 190, 90))
		smoke.LightEmission = 0.3
		smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.4, 0.35), NumberSequenceKeypoint.new(1, 1) })
		smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0.9) })
		smoke.Lifetime = NumberRange.new(1.8, 2.6)
		smoke.Rate = 7
		smoke.Speed = NumberRange.new(0.5, 0.8)
		smoke.SpreadAngle = Vector2.new(12, 12)
		smoke.RotSpeed = NumberRange.new(-20, 20)
		smoke.Rotation = NumberRange.new(0, 360)
		smoke.EmissionDirection = Enum.NormalId.Top
		smoke.Parent = potion
		softLight(potion, rgb(130, 240, 110), 4).Brightness = 0.35
	end)
	-- bolhinhas crescem e estouram
	addSlowAnimator(15, function(t)
		for ti, bs in bubbles do
			for k, b in bs do
				local u = (t * 0.7 + k * 0.37 + ti * 0.21) % 1
				b.Size = Vector3.new(0.08, 0.08, 0.08) * S * (0.6 + u * 0.7)
				b.Transparency = if u > 0.85 then 1 else 0
			end
		end
	end)
end

-- Natal: mini árvore de Natal de bloquinhos com bolinhas e estrela dourada no topo
BUILDERS.ChristmasCenterpiece = function(m)
	hideTableVases(m)
	local S = 1.35
	local stars, lights = {}, {}
	forTables(m, function(pos)
		local cf = faceCamera(pos + Vector3.new(0, TABLE_TOP, 0))
		local function at(x: number, y: number, z: number): CFrame
			return cf * CFrame.new(x * S, y * S, z * S)
		end
		part(m, Vector3.new(0.3, 0.14, 0.3) * S, at(0, 0.07, 0), rgb(200, 60, 60)) -- vasinho
		part(m, Vector3.new(0.34, 0.04, 0.34) * S, at(0, 0.15, 0), rgb(240, 210, 120)) -- borda
		part(m, Vector3.new(0.1, 0.12, 0.1) * S, at(0, 0.22, 0), rgb(120, 80, 50)) -- tronquinho
		-- andares { largura, altura, y }
		local tiers = { { 0.66, 0.2, 0.36 }, { 0.5, 0.18, 0.54 }, { 0.36, 0.16, 0.7 }, { 0.2, 0.14, 0.84 } }
		local balls = { rgb(220, 60, 60), rgb(250, 206, 72), rgb(110, 160, 230), rgb(255, 250, 250) }
		for ti, tier in tiers do
			part(m, Vector3.new(tier[1], tier[2], tier[1]) * S, at(0, tier[3], 0), if ti % 2 == 0 then XMAS_GREEN_LIGHT else XMAS_GREEN)
			if ti < #tiers then
				for k, sx in { -1, 1 } do
					local b = part(m, Vector3.new(0.07, 0.07, 0.07) * S, at(sx * tier[1] * 0.3, tier[3] - tier[2] * 0.25, tier[1] / 2 + 0.01), balls[(ti + k) % #balls + 1], BALL)
					b.CastShadow = false
				end
			end
		end
		-- estrela dourada: dois quadrados girados + miolo brilhante
		local sc = at(0, 1.03, 0)
		part(m, Vector3.new(0.16, 0.16, 0.04) * S, sc, GOLD)
		part(m, Vector3.new(0.16, 0.16, 0.04) * S, sc * CFrame.Angles(0, 0, math.rad(45)), GOLD_DARK)
		local star = part(m, Vector3.new(0.09, 0.09, 0.05) * S, sc * CFrame.Angles(0, 0, math.rad(45)), rgb(255, 236, 140), NEON)
		table.insert(stars, star)
		table.insert(lights, softLight(star, rgb(255, 220, 140), 4))
	end)
	addSlowAnimator(10, function(t)
		for i, s in stars do
			local n = 0.5 + math.sin(t * 2 + i) * 0.5
			s.Color = rgb(255, 214, 90):Lerp(rgb(255, 248, 200), n)
			lights[i].Brightness = 0.3 + n * 0.25
		end
	end)
end

-- Carnaval: toalhas rosa (fundo), verde (direita) e azul (frente) com estrelinhas amarelas e confetes coloridos
BUILDERS.CarnivalTablecloth = function(m)
	local cloths = { rgb(244, 140, 190), rgb(110, 200, 130), rgb(110, 170, 240) }
	local star = rgb(255, 214, 60)
	forTables(m, function(pos, ti)
		tablecloth(m, pos, {
			Base = cloths[ti],
			Skirt = function(k, row)
				return if row == 2 then FESTA[k % #FESTA + 1] else nil -- barra colorida
			end,
		})
		-- estrelinhas deitadas: cruz grande + cruz girada menor + miolo (brilho de 8 pontas, em bloquinhos)
		for i, s in CLOTH_SCATTER do
			if (i + ti) % 2 == 0 then
				local cf = CFrame.new(pos + Vector3.new(s[1], CLOTH_TOP + 0.02, s[2])) * CFrame.Angles(0, math.rad(s[3]), 0)
				part(m, Vector3.new(0.34, 0.03, 0.09), cf, star)
				part(m, Vector3.new(0.09, 0.03, 0.34), cf, star)
				part(m, Vector3.new(0.2, 0.034, 0.06), cf * CFrame.Angles(0, math.rad(45), 0), star)
				part(m, Vector3.new(0.06, 0.034, 0.2), cf * CFrame.Angles(0, math.rad(45), 0), star)
				part(m, Vector3.new(0.1, 0.038, 0.1), cf, rgb(255, 244, 170))
			end
		end
		-- confetes: quadradinhos e bolinhas coloridas espalhados (fora do meio, onde fica o arranjo)
		local rng = Random.new(ti * 17)
		for i = 1, 26 do
			local a = rng:NextNumber(0, math.pi * 2)
			local r = rng:NextNumber(0.5, 1.8)
			local p = pos + Vector3.new(math.cos(a) * r, CLOTH_TOP + 0.015, math.sin(a) * r)
			local color = FESTA[i % #FESTA + 1]
			if i % 3 == 0 then
				flatDisc(m, p, 0.1, 0.03, color)
			else
				part(m, Vector3.new(0.09, 0.03, 0.09), CFrame.new(p) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0), color)
			end
		end
	end)
end

-- pena de pavão em pé num frame (frente = +Z): haste fininha, franjinha verde e o "olho" (verde, azul e miolo)
local function peacockFeather(m: Model, base: Vector3, tip: Vector3)
	beam(m, base, tip, 0.035, rgb(196, 176, 120))
	local cf = faceCamera(tip)
	local up = (tip - base).Unit
	-- franjinha verde ao longo da parte de cima da haste
	for k = 1, 3 do
		local p = tip - up * (0.12 + k * 0.1)
		local f = faceCamera(p)
		part(m, Vector3.new(0.2 - k * 0.03, 0.06, 0.03), f, rgb(70, 150, 96))
	end
	disc(m, cf * CFrame.new(0, 0.05, 0), 0.3, 0.03, rgb(60, 150, 100)) -- verde de fora
	disc(m, cf * CFrame.new(0, 0.05, 0.02), 0.2, 0.03, rgb(240, 196, 70)) -- anel dourado
	disc(m, cf * CFrame.new(0, 0.04, 0.04), 0.14, 0.03, rgb(40, 110, 200)) -- azul
	disc(m, cf * CFrame.new(0, 0.03, 0.06), 0.07, 0.03, rgb(30, 40, 90)) -- miolo
end

-- Carnaval: vaso com penas de pavão abertas em leque, no meio da mesa
BUILDERS.CarnivalCenterpiece = function(m)
	hideTableVases(m)
	forTables(m, function(pos)
		local base = pos + Vector3.new(0, TABLE_TOP, 0)
		local mouth = blockVase(m, base, 1.05, rgb(36, 128, 140), rgb(24, 92, 104))
		part(m, Vector3.new(0.49, 0.04, 0.49), base + Vector3.new(0, 0.21, 0), GOLD) -- faixa dourada
		local cf = faceCamera(mouth)
		-- { inclinação pro lado, altura }: a do meio é a mais alta
		for _, f in { { -0.42, 0.85 }, { -0.2, 1.05 }, { 0, 1.2 }, { 0.2, 1.05 }, { 0.42, 0.85 } } do
			local tip = (cf * CFrame.new(f[1], f[2], -0.04 + math.abs(f[1]) * 0.1)).Position
			peacockFeather(m, mouth - Vector3.new(0, 0.08, 0), tip)
		end
	end)
end

-- Tiara de capetinha: tiara vermelha com dois chifrinhos nas pontas da tiara, do lado de fora das orelhas (sem
-- encostar nelas): grossos na base, subindo e afinando até a ponta, que curva de leve pra dentro
BUILDERS.HalloweenCatHorns = function(m)
	local S = CAT_S
	local red, dark = rgb(220, 40, 48), rgb(150, 20, 30)
	local function at(x: number, y: number, z: number): CFrame
		return CAT_TOP * CFrame.new(x * S, y * S, z * S)
	end
	local ps = {
		part(m, Vector3.new(0.86, 0.09, 0.16) * S, at(0, 0.42, -0.02), dark), -- tiara
		part(m, Vector3.new(0.09, 0.26, 0.16) * S, at(-0.44, 0.3, -0.02), dark),
		part(m, Vector3.new(0.09, 0.26, 0.16) * S, at(0.44, 0.3, -0.02), dark),
	}
	-- pontos do chifre (x a partir do meio da cabeça, y) e a grossura de cada trecho: da base (na tiara) até a ponta
	local points = { { 0.41, 0.44 }, { 0.42, 0.56 }, { 0.415, 0.66 }, { 0.395, 0.75 } }
	local widths = { 0.09, 0.075, 0.045 }
	for _, sx in { -1, 1 } do
		for i = 1, #widths do
			local a, b = points[i], points[i + 1]
			local dx, dy = (b[1] - a[1]) * sx, b[2] - a[2]
			local len = math.sqrt(dx * dx + dy * dy)
			local cf = at(sx * (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, 0.02) * CFrame.Angles(0, 0, -math.atan2(dx, dy))
			table.insert(ps, part(m, Vector3.new(widths[i], len * 1.15, widths[i]) * S, cf, if i == #widths then dark else red))
		end
	end
	followCatHead(ps)
end

-- Tiara de coelhinho: tiara branca com duas orelhas compridas atrás das orelhas do gato (a da direita dobradinha)
BUILDERS.EasterCatEars = function(m)
	local S = CAT_S
	local white, pink = rgb(252, 250, 248), rgb(246, 176, 196)
	local function at(x: number, y: number, z: number): CFrame
		return CAT_TOP * CFrame.new(x * S, y * S, z * S)
	end
	local ps = {
		part(m, Vector3.new(0.86, 0.09, 0.16) * S, at(0, 0.42, -0.04), white), -- tiara
		part(m, Vector3.new(0.09, 0.26, 0.16) * S, at(-0.44, 0.3, -0.04), white),
		part(m, Vector3.new(0.09, 0.26, 0.16) * S, at(0.44, 0.3, -0.04), white),
	}
	for _, sx in { -1, 1 } do
		-- orelha atrás da orelha do gato (z < -0.12), um pouco inclinada pra fora
		local root = at(sx * 0.13, 0.5, -0.18) * CFrame.Angles(0, 0, math.rad(-sx * 10))
		table.insert(ps, part(m, Vector3.new(0.16, 0.5, 0.08) * S, root * CFrame.new(0, 0.25 * S, 0), white))
		table.insert(ps, part(m, Vector3.new(0.08, 0.36, 0.02) * S, root * CFrame.new(0, 0.27 * S, 0.05 * S), pink))
		if sx == 1 then
			-- pontinha dobrada pra frente
			local fold = root * CFrame.new(0, 0.5 * S, 0) * CFrame.Angles(math.rad(70), 0, 0)
			table.insert(ps, part(m, Vector3.new(0.16, 0.22, 0.08) * S, fold * CFrame.new(0, 0.1 * S, 0), white))
		else
			table.insert(ps, part(m, Vector3.new(0.12, 0.14, 0.08) * S, root * CFrame.new(0, 0.55 * S, 0), white))
		end
	end
	followCatHead(ps)
end

------------------------------------------------ prêmios das metas semanais

-- estrelinha de 5 pontas no plano XY do frame (frente = +Z), `s` = largura
local function star(m: Model, cf: CFrame, s: number, color: Color3, thick: number, props: { [string]: any }?): { BasePart }
	local ps = { disc(m, cf, 0.42 * s, thick, color, props) }
	for i = 0, 4 do
		local a = math.rad(i * 72)
		table.insert(ps, part(m, Vector3.new(0.17 * s, 0.34 * s, thick), cf * CFrame.Angles(0, 0, a) * CFrame.new(0, 0.3 * s, 0), color, props))
		table.insert(ps, part(m, Vector3.new(0.08 * s, 0.12 * s, thick), cf * CFrame.Angles(0, 0, a) * CFrame.new(0, 0.5 * s, 0), color, props))
	end
	return ps
end

local STAR_GOLD, STAR_PALE = rgb(255, 214, 96), rgb(255, 244, 200)

-- Varal de estrelinhas: um cordão de parede a parede perto do balcão (z = -1.8), com estrelas douradas penduradas
-- em fios de tamanhos diferentes; cada uma brilha devagar no seu ritmo
BUILDERS.WeeklyStarLights = function(m)
	local spans = rope(m, { Layout.Room.MinX + 0.2, -9, 0, 9, Layout.Room.MaxX - 0.2 }, 12.6, -1.8, 0.55, rgb(120, 86, 62))
	local stars: { { parts: { BasePart }, phase: number } } = {}
	local drops = { 0.55, 0.95, 0.7 }
	for si, at in spans do
		for k, u in { 0.2, 0.5, 0.8 } do
			local top = at(u)
			local drop = drops[(si + k) % #drops + 1]
			local center = top - Vector3.new(0, drop + 0.3, 0)
			beam(m, top, center + Vector3.new(0, 0.28, 0), 0.03, rgb(200, 180, 150))
			local s = if k == 2 then 0.75 else 0.6
			table.insert(stars, { parts = star(m, faceCamera(center), s, STAR_GOLD, 0.1, NEON), phase = si * 1.7 + k * 2.3 })
		end
	end
	addSlowAnimator(10, function(t)
		for _, st in stars do
			local glow = (math.sin(t * 1.3 + st.phase) + 1) / 2
			local color = STAR_GOLD:Lerp(STAR_PALE, glow * 0.8)
			for _, p in st.parts do
				p.Color = color
			end
		end
	end)
	passThrough(m)
end

-- Troféu de barista: tacinha dourada em cima da estante de livros (Scenery, canto do fundo à esquerda), virada pra
-- câmera, com uma estrelinha na frente e um brilho que passa de vez em quando
local SHELF_TOP = Vector3.new(-15.2, 8.15, Layout.Room.MinZ + 0.8)
BUILDERS.WeeklyTrophy = function(m)
	local base = faceCamera(SHELF_TOP)
	local function at(x: number, y: number, z: number): CFrame
		return base * CFrame.new(x, y, z)
	end
	part(m, Vector3.new(0.9, 0.28, 0.6), at(0, 0.14, 0), rgb(110, 70, 46)) -- pedestal de madeira
	part(m, Vector3.new(0.5, 0.06, 0.04), at(0, 0.14, 0.31), GOLD) -- plaquinha
	part(m, Vector3.new(0.12, 0.6, 0.6), at(0, 0.34, 0) * CFrame.Angles(0, 0, math.rad(90)), GOLD_DARK, CYL) -- pé
	part(m, Vector3.new(0.42, 0.14, 0.14), at(0, 0.6, 0) * CFrame.Angles(0, 0, math.rad(90)), GOLD, CYL) -- haste
	part(m, Vector3.new(0.12, 0.34, 0.34), at(0, 0.78, 0) * CFrame.Angles(0, 0, math.rad(90)), GOLD_DARK, CYL)
	part(m, Vector3.new(0.62, 0.78, 0.78), at(0, 1.15, 0) * CFrame.Angles(0, 0, math.rad(90)), GOLD, CYL) -- taça
	part(m, Vector3.new(0.08, 0.84, 0.84), at(0, 1.46, 0) * CFrame.Angles(0, 0, math.rad(90)), GOLD_DARK, CYL) -- borda
	for _, sx in { -1, 1 } do
		-- alças
		part(m, Vector3.new(0.1, 0.4, 0.1), at(sx * 0.5, 1.18, 0), GOLD)
		part(m, Vector3.new(0.16, 0.08, 0.1), at(sx * 0.44, 1.36, 0), GOLD)
		part(m, Vector3.new(0.16, 0.08, 0.1), at(sx * 0.44, 1.0, 0), GOLD)
	end
	star(m, at(0, 1.15, 0.4), 0.36, rgb(250, 250, 240), 0.05)
	-- brilho: uma faixinha clara que acende e apaga na taça
	local shine = part(m, Vector3.new(0.07, 0.42, 0.03), at(-0.2, 1.17, 0.4) * CFrame.Angles(0, 0, math.rad(-12)), rgb(255, 255, 240), NEON)
	shine.Transparency = 1
	addSlowAnimator(15, function(t)
		local k = t % 4
		shine.Transparency = if k < 0.6 then 0.2 + k else 1
	end)
	passThrough(m)
end

-- Coroinha dourada: coroa pequena entre as orelhas do gato, com pedrinhas na frente (inclinadinha)
BUILDERS.WeeklyCatCrown = function(m)
	local S = CAT_S
	local head = CAT_TOP * CFrame.Angles(0, 0, math.rad(-8))
	local function at(x: number, y: number, z: number): CFrame
		return head * CFrame.new(x * S, y * S, z * S)
	end
	local ps = {
		part(m, Vector3.new(0.48, 0.05, 0.44) * S, at(0, 0.4, 0), GOLD_DARK), -- aro de baixo
		part(m, Vector3.new(0.46, 0.14, 0.42) * S, at(0, 0.48, 0), GOLD), -- faixa
	}
	-- pontas: frente, trás e laterais
	for _, z in { -0.19, 0.19 } do
		for _, x in { -0.17, 0, 0.17 } do
			table.insert(ps, part(m, Vector3.new(0.1, 0.1, 0.05) * S, at(x, 0.6, z) * CFrame.Angles(0, 0, math.rad(45)), GOLD))
		end
	end
	for _, x in { -0.21, 0.21 } do
		table.insert(ps, part(m, Vector3.new(0.05, 0.1, 0.1) * S, at(x, 0.6, 0) * CFrame.Angles(math.rad(45), 0, 0), GOLD))
	end
	-- pedrinhas na frente da faixa e bolinha no topo das pontas da frente
	table.insert(ps, part(m, Vector3.new(0.09, 0.09, 0.09) * S, at(0, 0.48, 0.21), rgb(220, 60, 80), BALL))
	table.insert(ps, part(m, Vector3.new(0.07, 0.07, 0.07) * S, at(-0.14, 0.48, 0.21), rgb(90, 150, 230), BALL))
	table.insert(ps, part(m, Vector3.new(0.07, 0.07, 0.07) * S, at(0.14, 0.48, 0.21), rgb(110, 200, 130), BALL))
	table.insert(ps, part(m, Vector3.new(0.06, 0.06, 0.06) * S, at(0, 0.68, 0.19), rgb(255, 250, 230), BALL))
	followCatHead(ps)
end

local function build(id: string): Model
	local m = Instance.new("Model")
	m.Name = id
	currentId = id
	BUILDERS[id](m)
	currentId = ""
	m.Parent = container
	built[id] = m
	return m
end

-- Desmonta uma decoração (sem animação): tira as animações e os cliques dela
local function unbuild(id: string)
	local old = built[id]
	if not old then
		return
	end
	for i = #animators, 1, -1 do
		if animators[i].Id == id then
			table.remove(animators, i)
		end
	end
	for p in clickables do
		if p:IsDescendantOf(old) then
			clickables[p] = nil
		end
	end
	old:Destroy()
	built[id] = nil
	if id == "Cat" then
		catHead = nil
	end
end

-- decorações compradas que o jogador desligou na loja (não aparecem no café)
local hidden: { [string]: boolean } = {}

function Decor.setHidden(list: { [string]: boolean })
	hidden = list
end

-- Deixa o café igual ao que foi comprado e está ligado: constrói (sem animação) o que falta, exceto os ids
-- em `skip`, e desmonta o que foi desligado
function Decor.apply(owned: { [string]: boolean }, skip: { [string]: boolean }?)
	for id in BUILDERS do
		local wanted = owned[id] and not hidden[id]
		if wanted and not built[id] and not (skip and skip[id]) then
			build(id)
		elseif not wanted and built[id] and not appearing[id] then
			unbuild(id)
		end
	end
end

function Decor.isBuilt(id: string): boolean
	return built[id] ~= nil
end

-- Constrói com animação: as peças caem no lugar uma a uma, com brilhinhos. Retorna a duração.
function Decor.reveal(id: string): number
	if built[id] or not BUILDERS[id] then
		return 0
	end
	appearing[id] = true
	local m = build(id)
	local parts = {}
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			table.insert(parts, p)
		end
	end
	table.sort(parts, function(a, b)
		return a.Position.Y < b.Position.Y
	end)

	local step = math.min(0.06, 1.2 / math.max(#parts, 1))
	local center = m:GetPivot().Position
	for i, p in parts do
		local goalCF, goalT = p.CFrame, p.Transparency
		p.CFrame = goalCF + Vector3.new(0, 2.5, 0)
		p.Transparency = 1
		task.delay((i - 1) * step, function()
			TweenService:Create(p, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				CFrame = goalCF,
				Transparency = goalT,
			}):Play()
		end)
	end

	local total = (#parts - 1) * step + 0.4

	-- brilhinhos no final
	task.delay(total, function()
		local anchor = Instance.new("Part")
		anchor.Anchored = true
		anchor.CanCollide = false
		anchor.Transparency = 1
		anchor.Size = Vector3.new(1, 1, 1)
		anchor.Position = center
		anchor.Parent = container
		local emitter = Instance.new("ParticleEmitter")
		emitter.Color = ColorSequence.new(rgb(255, 230, 150), rgb(255, 180, 200))
		emitter.LightEmission = 1
		emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
		emitter.Speed = NumberRange.new(4, 9)
		emitter.SpreadAngle = Vector2.new(180, 180)
		emitter.Lifetime = NumberRange.new(0.6, 1.1)
		emitter.Rate = 0
		emitter.Parent = anchor
		emitter:Emit(40)
		appearing[id] = nil
		if id == "Cat" then
			Decor.setCatColor(catColor)
		end
		task.delay(2, function()
			anchor:Destroy()
		end)
	end)
	return total
end

-- Gatinho solto (fora do café) para a prévia do pop-up de cores. Retorna o modelo, a animação e
-- o ponto da carinha (para a câmera mirar).
function Decor.catPreview(coatId: string): (Model, (t: number) -> (), Vector3)
	local m = Instance.new("Model")
	m.Name = "CatPreview"
	local head, animate = buildCat(m, coatId)
	return m, animate, head.Position
end

-- Troca a pelagem do gato do balcão (reconstrói na hora, sem animação de montar)
function Decor.setCatColor(coatId: string)
	if not Decor.CatCoats[coatId] then
		return
	end
	catColor = coatId
	local old = built.Cat
	-- montando agora: a troca acontece quando terminar (ver Decor.reveal)
	if not old or appearing.Cat or builtCatColor == coatId then
		return
	end
	unbuild("Cat")
	build("Cat")
end

-- Decorações construídas fora daqui (client/FriendDecor: presentes dos clientes amigos e o mural)
function Decor.register(id: string, builder: (Model) -> ())
	BUILDERS[id] = builder
end

-- Reconstrói na hora uma decoração montada (ex.: mural com um item novo)
function Decor.rebuild(id: string)
	if built[id] and not appearing[id] then
		unbuild(id)
		build(id)
	end
end

Decor.part = part
Decor.addAnimator = addAnimator
-- clique/toque numa peça da decoração montada (sai junto quando ela é desmontada)
function Decor.addClick(p: BasePart, fn: () -> ())
	clickables[p] = fn
end

function Decor.start()
	container = Instance.new("Folder")
	container.Name = "ClientDecor"
	container.Parent = workspace
	RunService.Heartbeat:Connect(function()
		local t = os.clock()
		for _, a in animators do
			if not appearing[a.Id] then
				a.Fn(t)
			end
		end
	end)

	-- clique/toque no mundo (fora da UI): vê se acertou algo clicável da decoração
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local camera = workspace.CurrentCamera
		local ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { Players.LocalPlayer.Character :: any }
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 200, params)
		local fn = hit and clickables[hit.Instance :: BasePart]
		if fn then
			fn()
		end
	end)
end

return Decor
