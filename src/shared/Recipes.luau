--!strict
-- Ingredientes, bebidas e validação de receitas (compartilhado cliente/servidor).
-- "Level" = nível do jogador em que o item é desbloqueado.

export type Ingredient = {
	Id: string,
	Name: string,
	Liquid: Color3, -- cor da camada no copo
	Level: number,
	Theme: string?, -- só aparece (na bandeja) com este tema da fachada em uso (Catalog.Themes)
}

export type Drink = {
	Id: string,
	Name: string,
	Ingredients: { [string]: number },
	Mix: boolean,
	Price: number,
	Level: number,
	Secret: boolean?, -- fora do cardápio/livro: só um cliente específico pede
	BookName: string?, -- nome na aba Segredos do livro (se for diferente do nome do pedido)
	Theme: string?, -- bebida da estação: só é pedida com este tema da fachada em uso (Catalog.Themes)
}

local Recipes = {}

Recipes.MaxPortions = 4

-- Ordem canônica de todos os ingredientes (camadas no copo, textos das receitas, desbloqueios)
Recipes.IngredientOrder = {
	"Coffee",
	"Milk",
	"Chocolate",
	"Caramel",
	"Matcha",
	"Cinnamon",
	"Cream",
	"Vanilla",
	"Honey",
	"Hazelnut",
	"PumpkinSyrup",
	"EggYolk",
}

-- Barra principal do preparo (a canela fica aqui: é usada desde o nível 17, antes da bandeja)
Recipes.BarOrder = { "Coffee", "Milk", "Chocolate", "Caramel", "Matcha", "Cinnamon", "Cream" }

-- Bandeja de especiarias: botão no fim da barra, liberado no nível TrayLevel. Os ingredientes com Theme
-- só aparecem nela enquanto aquele tema da fachada está em uso.
Recipes.TrayLevel = 27
Recipes.TrayOrder = { "Vanilla", "Honey", "Hazelnut", "PumpkinSyrup", "EggYolk" }

Recipes.Ingredients = {
	Coffee = { Id = "Coffee", Name = "Café", Liquid = Color3.fromRGB(74, 44, 30), Level = 1 },
	Milk = { Id = "Milk", Name = "Leite", Liquid = Color3.fromRGB(250, 243, 228), Level = 1 },
	Chocolate = { Id = "Chocolate", Name = "Chocolate", Liquid = Color3.fromRGB(110, 60, 38), Level = 1 },
	Caramel = { Id = "Caramel", Name = "Caramelo", Liquid = Color3.fromRGB(214, 142, 56), Level = 2 },
	Matcha = { Id = "Matcha", Name = "Matcha", Liquid = Color3.fromRGB(128, 170, 78), Level = 11 },
	Cinnamon = { Id = "Cinnamon", Name = "Canela", Liquid = Color3.fromRGB(176, 104, 58), Level = 16 },
	Cream = { Id = "Cream", Name = "Chantilly", Liquid = Color3.fromRGB(255, 250, 240), Level = 22 },
	Vanilla = { Id = "Vanilla", Name = "Baunilha", Liquid = Color3.fromRGB(240, 214, 160), Level = 27 },
	Honey = { Id = "Honey", Name = "Mel", Liquid = Color3.fromRGB(236, 168, 44), Level = 37 },
	Hazelnut = { Id = "Hazelnut", Name = "Avelã", Liquid = Color3.fromRGB(150, 94, 54), Level = 45 },
	PumpkinSyrup = {
		Id = "PumpkinSyrup",
		Name = "Calda de Abóbora",
		Liquid = Color3.fromRGB(232, 124, 40),
		Level = 27,
		Theme = "Halloween",
	},
	EggYolk = { Id = "EggYolk", Name = "Gema", Liquid = Color3.fromRGB(250, 200, 64), Level = 27, Theme = "Christmas" },
} :: { [string]: Ingredient }

Recipes.DrinkOrder = {
	"Espresso",
	"Macchiato",
	"HotChocolate",
	"Latte",
	"CaramelMacchiato",
	"Mocha",
	"MatchaLatte",
	"CinnamonCappuccino",
	"CinnamonChocolate",
	"Vienna",
	"SwissChocolate",
	"CaramelSupreme",
	"MatchaCloud",
	"HouseSpecial",
	"VanillaLatte",
	"VanillaCream",
	"HoneyMilk",
	"HoneyLatte",
	"HazelnutLatte",
	"HazelnutMocha",
}

-- Bebidas da estação (Drink.Theme): ficam fora do cardápio escolhido; com o tema em uso, entram sozinhas
-- nos pedidos (Progression.themedDrinks). Aparecem no fim do livro de receitas.
Recipes.ThemedDrinkOrder = { "PumpkinSpiceLatte", "Eggnog" }

-- Bebidas secretas (easter egg): não entram no cardápio, no livro nem na maestria
Recipes.SecretDrinkOrder = { "TripleMilk", "TripleMilkFancy", "LatteJunino" }

local function drink(id: string, name: string, level: number, price: number, mix: boolean, ingredients: { [string]: number }): Drink
	return { Id = id, Name = name, Level = level, Price = price, Mix = mix, Ingredients = ingredients }
end

Recipes.Drinks = {
	Espresso = drink("Espresso", "Espresso", 1, 8, false, { Coffee = 1 }),
	Macchiato = drink("Macchiato", "Macchiato", 1, 12, true, { Coffee = 1, Milk = 1 }),
	HotChocolate = drink("HotChocolate", "Chocolate Quente", 1, 12, true, { Chocolate = 1, Milk = 1 }),
	Latte = drink("Latte", "Latte", 4, 15, true, { Coffee = 1, Milk = 2 }),
	Mocha = drink("Mocha", "Mocha", 9, 18, true, { Coffee = 1, Chocolate = 1, Milk = 1 }),
	CaramelMacchiato = drink("CaramelMacchiato", "Caramel Macchiato", 3, 20, true, { Coffee = 1, Milk = 1, Caramel = 1 }),
	MatchaLatte = drink("MatchaLatte", "Matcha Latte", 12, 18, true, { Matcha = 1, Milk = 1 }),
	CinnamonCappuccino = drink("CinnamonCappuccino", "Cappuccino de Canela", 17, 22, true, { Coffee = 1, Milk = 1, Cinnamon = 1 }),
	CinnamonChocolate = drink("CinnamonChocolate", "Chocolate com Canela", 20, 22, true, { Chocolate = 1, Milk = 1, Cinnamon = 1 }),
	Vienna = drink("Vienna", "Café Vienense", 23, 24, false, { Coffee = 2, Cream = 1 }),
	SwissChocolate = drink("SwissChocolate", "Chocolate Suíço", 29, 26, true, { Chocolate = 2, Milk = 1, Cream = 1 }),
	CaramelSupreme = drink("CaramelSupreme", "Caramelo Supremo", 34, 30, true, { Coffee = 1, Milk = 1, Caramel = 1, Cream = 1 }),
	MatchaCloud = drink("MatchaCloud", "Matcha Nuvem", 43, 30, true, { Matcha = 1, Milk = 1, Cinnamon = 1, Cream = 1 }),
	HouseSpecial = drink("HouseSpecial", "Especial da Casa", 55, 36, true, { Coffee = 1, Chocolate = 1, Caramel = 1, Cream = 1 }),
	-- bandeja de especiarias
	VanillaLatte = drink("VanillaLatte", "Latte de Baunilha", 28, 24, true, { Coffee = 1, Milk = 1, Vanilla = 1 }),
	VanillaCream = drink("VanillaCream", "Creme de Baunilha", 31, 26, false, { Milk = 2, Vanilla = 1, Cream = 1 }),
	HoneyMilk = drink("HoneyMilk", "Leite com Mel", 39, 24, true, { Milk = 2, Honey = 1 }),
	HoneyLatte = drink("HoneyLatte", "Latte de Mel", 41, 30, true, { Coffee = 1, Milk = 2, Honey = 1 }),
	HazelnutLatte = drink("HazelnutLatte", "Latte de Avelã", 46, 30, true, { Coffee = 1, Milk = 1, Hazelnut = 1 }),
	HazelnutMocha = drink("HazelnutMocha", "Mocha de Avelã", 51, 34, true, { Coffee = 1, Chocolate = 1, Milk = 1, Hazelnut = 1 }),
	-- da estação
	PumpkinSpiceLatte = drink("PumpkinSpiceLatte", "Latte de Abóbora", 27, 34, true, { Coffee = 1, Milk = 1, PumpkinSyrup = 1, Cinnamon = 1 }),
	Eggnog = drink("Eggnog", "Gemada", 37, 36, true, { Milk = 1, EggYolk = 1, Honey = 1, Cinnamon = 1 }),
} :: { [string]: Drink }

Recipes.Drinks.PumpkinSpiceLatte.Theme = "Halloween"
Recipes.Drinks.Eggnog.Theme = "Christmas"

Recipes.Drinks.TripleMilk = drink("TripleMilk", "Leite Triplo", 1, 10, true, { Milk = 3 })
Recipes.Drinks.TripleMilk.Secret = true
-- Leite Triplo Fantasia: nasceu no arco da Maduda (shared/Stories), só ela pede. BookName = nome no livro
-- depois que ela dá o nome (no dia do desafio o balão mostra só "Leite Triplo com Canela")
Recipes.Drinks.TripleMilkFancy = drink("TripleMilkFancy", "Leite Triplo com Canela", 16, 12, true, { Milk = 3, Cinnamon = 1 })
Recipes.Drinks.TripleMilkFancy.Secret = true
Recipes.Drinks.TripleMilkFancy.BookName = "Leite Triplo Fantasia"
-- Latte Junino: receita de família da Titia Bia (fim do arco dela), só ela pede
Recipes.Drinks.LatteJunino = drink("LatteJunino", "Latte Junino", 16, 18, true, { Coffee = 1, Milk = 2, Cinnamon = 1 })
Recipes.Drinks.LatteJunino.Secret = true

export type Modifier = {
	Id: string,
	Name: string,
	Level: number,
	Bonus: number, -- multiplicador extra no pagamento
}

-- Pedidos especiais que mudam a receita base
Recipes.ModifierOrder = { "NoMix", "Double", "ExtraCream" }
Recipes.Modifiers = {
	NoMix = { Id = "NoMix", Name = "Sem mexer", Level = 7, Bonus = 0.25 },
	Double = { Id = "Double", Name = "Dose dupla", Level = 13, Bonus = 0.25 },
	ExtraCream = { Id = "ExtraCream", Name = "Extra chantilly", Level = 25, Bonus = 0.25 },
} :: { [string]: Modifier }

local function totalPortions(ingredients: { [string]: number }): number
	local n = 0
	for _, c in ingredients do
		n += c
	end
	return n
end

function Recipes.modifierApplies(drinkId: string, modifierId: string): boolean
	local d = Recipes.Drinks[drinkId]
	local total = totalPortions(d.Ingredients)
	if modifierId == "NoMix" then
		return d.Mix
	elseif modifierId == "Double" then
		return d.Ingredients.Coffee ~= nil and total < Recipes.MaxPortions
	elseif modifierId == "ExtraCream" then
		return total < Recipes.MaxPortions
	end
	return false
end

-- Ingredientes exigidos e regra de mistura ("required" | "forbidden"): toda receita diz se mexe ou não
function Recipes.requirements(drinkId: string, modifierId: string?): ({ [string]: number }, string)
	local d = Recipes.Drinks[drinkId]
	local req = table.clone(d.Ingredients)
	local mixRule = if d.Mix then "required" else "forbidden"
	if modifierId == "NoMix" then
		mixRule = "forbidden"
	elseif modifierId == "Double" then
		req.Coffee = (req.Coffee or 0) + 1
	elseif modifierId == "ExtraCream" then
		req.Cream = (req.Cream or 0) + 1
	end
	return req, mixRule
end

function Recipes.countsMatch(req: { [string]: number }, list: { string }): boolean
	local counts = Recipes.count(list)
	for id, n in counts do
		if req[id] ~= n then
			return false
		end
	end
	for id, n in req do
		if counts[id] ~= n then
			return false
		end
	end
	return true
end

-- O que está errado num pedido: "" (nada) | "Ingredients" | "Unmixed" (pedia mexer) | "Stirred" (pedia sem mexer)
function Recipes.orderProblem(drinkId: string, modifierId: string?, list: { string }, mixed: boolean, stirred: boolean): string
	if not Recipes.Drinks[drinkId] then
		return "Ingredients"
	end
	local req, mixRule = Recipes.requirements(drinkId, modifierId)
	if not Recipes.countsMatch(req, list) then
		return "Ingredients"
	end
	if mixRule == "required" and not mixed then
		return "Unmixed"
	elseif mixRule == "forbidden" and stirred then
		return "Stirred"
	end
	return ""
end

-- Validação completa de um pedido (ingredientes + mistura)
function Recipes.matchesOrder(drinkId: string, modifierId: string?, list: { string }, mixed: boolean, stirred: boolean): boolean
	return Recipes.orderProblem(drinkId, modifierId, list, mixed, stirred) == ""
end

-- Porções na ordem canônica para um pedido (com modificador)
function Recipes.orderPortions(drinkId: string, modifierId: string?): { string }
	local req = Recipes.requirements(drinkId, modifierId)
	local list = {}
	for _, id in Recipes.IngredientOrder do
		for _ = 1, req[id] or 0 do
			table.insert(list, id)
		end
	end
	return list
end

-- Conquistas do livro de receitas: toda receita (bebida ou doce) tem marcos de "sirva N vezes",
-- cada um com recompensa em moedas. Os marcos são resgatados um de cada vez, do menor para o maior
-- (perfil: DrinkClaims / PastryClaims = quantos marcos daquela receita já foram resgatados).
-- Bebidas viram "Dominadas" (pagam +10% para sempre) ao resgatar o marco de 50 (MasteryMilestone).
Recipes.MasteryBonus = 0.1
Recipes.Milestones = {
	{ Count = 5, Reward = 20 },
	{ Count = 10, Reward = 30 },
	{ Count = 25, Reward = 50 },
	{ Count = 50, Reward = 100 },
	{ Count = 100, Reward = 200 },
} :: { { Count: number, Reward: number } }
Recipes.MasteryMilestone = 4

-- Índice do próximo marco a resgatar, se já foi alcançado (nil = nada pronto)
function Recipes.claimableMilestone(count: number, claimed: number): number?
	local index = claimed + 1
	local m = Recipes.Milestones[index]
	if m and count >= m.Count then
		return index
	end
	return nil
end

-- Quantos marcos a contagem já alcançou (resgatados ou não)
function Recipes.milestonesReached(count: number): number
	local n = 0
	for i, m in Recipes.Milestones do
		if count >= m.Count then
			n = i
		end
	end
	return n
end

-- Bebida que entra nas conquistas (as secretas ficam de fora)
function Recipes.hasMilestones(drinkId: string): boolean
	local d = Recipes.Drinks[drinkId]
	return d ~= nil and not d.Secret
end

-- Meta da maestria antiga (uma missão só por bebida, antes dos marcos). Usada só na migração do save:
-- quem tinha resgatado ganha como resgatados os marcos até essa meta.
-- A meta dependia do nível da bebida na época; os níveis ficam congelados aqui para a migração não mudar
-- quando a progressão for rebalanceada (ninguém perde maestria).
local LEGACY_DRINK_LEVELS = {
	Espresso = 1,
	Macchiato = 1,
	HotChocolate = 1,
	Latte = 2,
	CaramelMacchiato = 2,
	Mocha = 3,
	MatchaLatte = 4,
	CinnamonCappuccino = 5,
	CinnamonChocolate = 6,
	Vienna = 8,
	SwissChocolate = 10,
	CaramelSupreme = 12,
	MatchaCloud = 14,
	HouseSpecial = 16,
}

function Recipes.legacyMasteryTarget(drinkId: string): number
	local level = LEGACY_DRINK_LEVELS[drinkId] or Recipes.Drinks[drinkId].Level
	return if level <= 2 then 50 elseif level <= 4 then 35 else 25
end

function Recipes.count(list: { string }): { [string]: number }
	local counts = {}
	for _, id in list do
		counts[id] = (counts[id] or 0) + 1
	end
	return counts
end

-- Ingrediente que fica na bandeja de especiarias (não na barra principal)?
function Recipes.inTray(id: string): boolean
	return table.find(Recipes.TrayOrder, id) ~= nil
end

-- Ordem canônica das porções de uma bebida (usada pra desenhar ícones / o copo pronto)
function Recipes.portions(drinkId: string): { string }
	local d = Recipes.Drinks[drinkId]
	local list = {}
	for _, id in Recipes.IngredientOrder do
		for _ = 1, d.Ingredients[id] or 0 do
			table.insert(list, id)
		end
	end
	return list
end

-- Os ingredientes batem com a receita (ignorando a mistura)?
function Recipes.ingredientsMatch(drinkId: string, list: { string }): boolean
	local d = Recipes.Drinks[drinkId]
	if not d then
		return false
	end
	local counts = Recipes.count(list)
	for id, n in counts do
		if d.Ingredients[id] ~= n then
			return false
		end
	end
	for id, n in d.Ingredients do
		if counts[id] ~= n then
			return false
		end
	end
	return true
end

function Recipes.matches(drinkId: string, list: { string }, mixed: boolean): boolean
	local d = Recipes.Drinks[drinkId]
	if not d or not Recipes.ingredientsMatch(drinkId, list) then
		return false
	end
	return mixed or not d.Mix
end

-- Cor final (média) de uma lista de porções
function Recipes.blend(list: { string }): Color3
	if #list == 0 then
		return Color3.new(1, 1, 1)
	end
	local r, g, b = 0, 0, 0
	for _, id in list do
		local c = Recipes.Ingredients[id].Liquid
		r += c.R
		g += c.G
		b += c.B
	end
	local n = #list
	return Color3.new(r / n, g / n, b / n)
end

-- Cor da bebida pronta (misturada ou não)
function Recipes.finalColor(drinkId: string): Color3
	return Recipes.blend(Recipes.portions(drinkId))
end

-- Instrução de mistura em texto, sempre presente: "Mexer" | "Não mexer"
function Recipes.mixText(drinkId: string): string
	return if Recipes.Drinks[drinkId].Mix then "Mexer" else "Não mexer"
end

-- Lista de ingredientes em texto: "Café + Leite + Canela"
function Recipes.describe(drinkId: string): string
	local names = {}
	for _, id in Recipes.IngredientOrder do
		local n = Recipes.Drinks[drinkId].Ingredients[id]
		if n then
			table.insert(names, if n > 1 then `{n}x {Recipes.Ingredients[id].Name}` else Recipes.Ingredients[id].Name)
		end
	end
	return table.concat(names, " + ")
end

return Recipes
