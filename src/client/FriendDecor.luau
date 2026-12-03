--!strict
-- Decoração das histórias dos clientes amigos (shared/Stories): o mural de cortiça numa parede (cada arco fechado
-- prende um item em pixel art, como um álbum de memórias) e os presentes (Catalog.Decor com Gift = true).
-- Os construtores entram no client/Decor (Decor.register); o mural se refaz quando State.Mural muda.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Characters = require(ReplicatedStorage.Shared.Characters)
local Layout = require(ReplicatedStorage.Shared.Layout)
local Stories = require(ReplicatedStorage.Shared.Stories)
local Decor = require(script.Parent.Decor)
local PixelArt = require(script.Parent.Art.PixelArt)
local Portrait = require(script.Parent.Art.Portrait)
local Sprites = require(script.Parent.Art.Sprites)
local State = require(script.Parent.State)
local Theme = require(script.Parent.UI.Theme)

local peek = Fusion.peek
local rgb = Color3.fromRGB
local part = Decor.part

local FriendDecor = {}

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
	if note then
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

	local christmas = peek(State.Theme) == "Christmas"
	local items = {}
	for _, id in peek(State.Mural) :: { string } do
		-- cartões de Natal só aparecem com o tema de Natal
		if string.match(id, "^Card_") and not christmas then
			continue
		end
		table.insert(items, id)
	end
	for i, id in items do
		local slot = SLOTS[(i - 1) % #SLOTS + 1]
		local card = Instance.new("Frame")
		card.Name = id
		card.BackgroundTransparency = 1
		card.AnchorPoint = Vector2.new(0.5, 0.5)
		card.Position = UDim2.fromScale(slot[1], slot[2])
		card.Size = UDim2.fromScale(0.26, 0.38)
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

------------------------------------------------------------------

function FriendDecor.start()
	Decor.Focus.FriendMural = { Vector3.new(-6, 7.5, -3), MURAL_CENTER }
	Decor.Focus.RexPlush = { Vector3.new(3.8, 6, 5.2), REX_POS + Vector3.new(0, 0.4, 0) }
	Decor.register("FriendMural", buildMural)
	Decor.register("RexPlush", buildRex)
	-- item novo no mural (ou o tema de Natal ligado/desligado): refaz o mural montado
	local last = ""
	local function refresh()
		local key = table.concat(peek(State.Mural) :: { string }, ",") .. "|" .. tostring(peek(State.Theme))
		if key ~= last then
			last = key
			Decor.rebuild("FriendMural")
		end
	end
	State.scope:Observer(State.Mural):onChange(refresh)
	State.scope:Observer(State.Theme):onChange(refresh)
end

return FriendDecor
