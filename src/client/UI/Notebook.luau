--!strict
-- Caderninho dos clientes: aba "Clientes" do livro de receitas (client/UI/RecipeBook). Um cartão por regular com
-- retrato, corações de amizade, apelido, bebida favorita, a história (capítulo atual ou fechada) e a lembrança que
-- ficou dela. Quem você ainda não conhece (nenhum coração) aparece só como silhueta.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Characters = require(ReplicatedStorage.Shared.Characters)
local Recipes = require(ReplicatedStorage.Shared.Recipes)
local Stories = require(ReplicatedStorage.Shared.Stories)
local FriendDecor = require(script.Parent.Parent.FriendDecor)
local PixelArt = require(script.Parent.Parent.Art.PixelArt)
local Portrait = require(script.Parent.Parent.Art.Portrait)
local Sprites = require(script.Parent.Parent.Art.Sprites)
local State = require(script.Parent.Parent.State)
local Theme = require(script.Parent.Theme)

local peek = Fusion.peek
local Q = Stories.QuarterPerHeart

local Notebook = {}

type Friend = { hearts: number, step: number, done: boolean, choices: { string } }

-- Alguém já tem um cartão pra mostrar (a aba só aparece depois do primeiro regular)
function Notebook.hasAny(): boolean
	return next(peek(State.Friends) :: { [string]: Friend }) ~= nil
end

local function text(str: string, color: Color3, props: { [string]: any }): TextLabel
	local l = Theme.label(str, color)
	l.TextXAlignment = Enum.TextXAlignment.Left
	for k, v in props do
		(l :: any)[k] = v
	end
	return l
end

local function heartRow(quarters: number): Frame
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.Padding = UDim.new(0.02, 0)
	list.Parent = row
	local full = quarters // Q
	for i = 1, Stories.MaxHearts do
		local holder = Instance.new("Frame")
		holder.BackgroundTransparency = 1
		holder.SizeConstraint = Enum.SizeConstraint.RelativeYY
		holder.Size = UDim2.fromScale(1, 1)
		holder.LayoutOrder = i
		holder.Parent = row
		local heart = PixelArt.draw(Sprites.Heart)
		heart.Parent = holder
		if i > full then
			local partial = i == full + 1 and quarters % Q > 0
			for _, px in heart:GetChildren() do
				if px:IsA("Frame") then
					px.BackgroundTransparency = if partial then 0.6 else 0.82
				end
			end
		end
	end
	return row
end

-- Lembrança do arco fechado: o item do mural ou o ícone do presente
-- (f.choices vem só com as escolhas feitas, em ordem: conta os passos com conselho até o que decide o desfecho)
local function memento(arc: Stories.Arc, f: Friend): Frame?
	local n = 0
	for i = 1, arc.EndingFrom do
		if arc.Steps[i] and arc.Steps[i].Choices then
			n += 1
		end
	end
	local id = f.choices[n]
	local e = id and arc.Endings[id]
	if not e then
		return nil
	end
	if e.Mural then
		return FriendDecor.itemArt(e.Mural)
	elseif e.Gift and Catalog.Decor[e.Gift] then
		local sprite = (Sprites :: any)[Catalog.Decor[e.Gift].Icon]
		return if sprite then PixelArt.draw(sprite) else nil
	end
	return nil
end

local function card(index: number, r: Characters.Regular, f: Friend?): Frame
	local quarters = if f then f.hearts else 0
	local known = quarters > 0
	local frame = Instance.new("Frame")
	frame.Name = r.Key
	frame.LayoutOrder = index
	frame.BackgroundColor3 = if known then Theme.Paper else Theme.PaperShade
	Theme.corner(frame, 0, 10)
	Theme.stroke(frame, 3)

	-- retrato (silhueta para quem você ainda não conhece)
	local photo = Instance.new("Frame")
	photo.Name = "Photo"
	photo.SizeConstraint = Enum.SizeConstraint.RelativeYY
	photo.AnchorPoint = Vector2.new(0, 0.5)
	photo.Position = UDim2.new(0, 10, 0.5, 0)
	photo.Size = UDim2.fromScale(0.8, 0.8)
	photo.BackgroundColor3 = if known then Color3.fromRGB(246, 214, 196) else Color3.fromRGB(214, 200, 190)
	photo.Parent = frame
	Theme.corner(photo, 0.12)
	Theme.stroke(photo, 3, Theme.WoodDark)
	Portrait.new(index, not known).Parent = photo

	local x = 0.36
	local name = if known then r.Name else "???"
	text(name, Theme.Ink, { Position = UDim2.fromScale(x, 0.08), Size = UDim2.fromScale(0.6, 0.2) }).Parent = frame

	local arc = Stories.Arcs[r.Key]
	local nick = if f and quarters >= Stories.Unlock.Nick then Stories.nick(arc, { Hearts = quarters, Step = f.step, Choices = f.choices :: any, NextDay = 0, Done = f.done }, r.Nick) else nil
	local lines = {}
	if nick then
		table.insert(lines, `Apelido: {nick}`)
	end
	local fav = r.Order or r.Favorite
	local drink = fav and Recipes.Drinks[fav]
	table.insert(lines, if drink and quarters >= Stories.Unlock.Name then `Favorita: {drink.BookName or drink.Name}` else "Favorita: ???")
	if not arc then
		table.insert(lines, "")
	elseif quarters < Stories.Unlock.Name then
		table.insert(lines, "Ainda não se abriu com você")
	elseif f and f.done then
		table.insert(lines, `{arc.Title}: história completa!`)
	else
		local step = if f then f.step else 0
		local season = arc.Season and Stories.Seasons[arc.Season]
		local where = if season and not FriendDecor.seasonActive(arc.Season :: string) then ` (volta no {season.Name})` else ""
		table.insert(lines, `{arc.Title}: capítulo {math.min(step + 1, #arc.Steps)} de {#arc.Steps}{where}`)
	end

	local row = heartRow(quarters)
	row.Position = UDim2.fromScale(x, 0.31)
	row.Size = UDim2.fromScale(0.5, 0.14)
	row.Parent = frame

	local info = text(table.concat(lines, "\n"), Theme.WoodDark, {
		Position = UDim2.fromScale(x, 0.5),
		Size = UDim2.fromScale(0.62, 0.42),
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Font = Enum.Font.Gotham,
	})
	info.Parent = frame

	-- lembrança do arco fechado, no cantinho
	if arc and f and f.done then
		local m = memento(arc, f)
		if m then
			local box = Instance.new("Frame")
			box.Name = "Memento"
			box.BackgroundTransparency = 1
			box.SizeConstraint = Enum.SizeConstraint.RelativeYY
			box.AnchorPoint = Vector2.new(1, 0)
			box.Position = UDim2.new(1, -8, 0, 8)
			box.Size = UDim2.fromScale(0.36, 0.36)
			box.Rotation = 6
			box.Parent = frame
			m.Parent = box
		end
	end
	return frame
end

-- Cartões de todos os regulares, na ordem de Characters.Regulars
function Notebook.cards(): { Frame }
	local friends = peek(State.Friends) :: { [string]: Friend }
	local list = {}
	for i, r in Characters.Regulars do
		table.insert(list, card(i, r, friends[r.Key]))
	end
	return list
end

return Notebook
