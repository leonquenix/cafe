--!strict
-- Pedidos, pagamento, ciclo de dias, loja, cardápio e conquistas do livro (marcos por receita).
-- O servidor é a autoridade de receita, tempo, dinheiro e de quem aparece no dia.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Characters = require(ReplicatedStorage.Shared.Characters)
local Net = require(ReplicatedStorage.Shared.Net)
local Progression = require(ReplicatedStorage.Shared.Progression)
local Recipes = require(ReplicatedStorage.Shared.Recipes)
local Barista = require(script.Parent.Barista)
local DataService = require(script.Parent.DataService)
local StoryService = require(script.Parent.StoryService)
local WeeklyService = require(script.Parent.WeeklyService)

local Kind = Characters.Kind

-- amizade conta nas metas semanais (conversas e favoritas)
StoryService.onTalk = WeeklyService.onTalk
StoryService.onFavorite = WeeklyService.onFavorite

type PlanEntry = { kind: number, regular: number, status: string }
type Order = {
	orderId: number,
	customerId: number,
	drink: string,
	modifier: string,
	pastry: string,
	assignedAt: number,
	kind: number,
	pastryQuality: number, -- Catalog.PastryQuality; -1 = o pop-up do forno ainda está aberto
	pastryBaked: string, -- quitute que o jogador escolheu e assou ("" = nenhum / fechou no X)
	regular: number, -- índice em Characters.Regulars (0 = não é regular)
	favorite: boolean, -- pedido da favorita do regular (ou o alternativo/escolhido na história): vale coração
	tag: string, -- etiqueta do balão ("O de sempre!", "Dia de aventura!")
}
type Delivered = {
	drink: string,
	tier: number,
	earned: number,
	kind: number,
	wrong: boolean,
	problem: string,
	pastry: string, -- "" = pedido sem doce
	pastryOk: boolean, -- doce entregue ok/perfeito (cru, queimado ou não feito = false)
}

type Session = {
	dayActive: boolean,
	resolved: number,
	earned: number,
	tips: number,
	xp: number,
	delivered: { Delivered },
	plan: { PlanEntry },
	order: Order?,
	wrong: number,
	pausedAt: number?, -- livro de receitas aberto: o relógio do pedido está parado desde aqui
	forcePastry: boolean, -- dia do tutorial do forno: o primeiro cliente sempre pede um quitute
	story: StoryService.StorySession?, -- conversa de história de hoje (server/StoryService)
	awaiting: boolean, -- a conversa espera uma escolha: o atendimento só termina depois dela
	heartsUp: { number }, -- regulares que ganharam um coração inteiro hoje (resumo do dia)
}

local sessions: { [Player]: Session } = {}
local nextOrderId = 0
local rng = Random.new()

local CafeService = {}

local function newSession(): Session
	return {
		dayActive = false,
		resolved = 0,
		earned = 0,
		tips = 0,
		xp = 0,
		delivered = {},
		plan = {},
		order = nil,
		wrong = 0,
		pausedAt = nil,
		forcePastry = false,
		story = nil,
		awaiting = false,
		heartsUp = {},
	}
end

local function cozy(data: DataService.Data): number
	local total = 0
	for id in data.Decor do
		local d = Catalog.Decor[id]
		if d then
			total += d.Cozy
		end
	end
	return total
end

-- vaga exclusiva (Catalog.Decor.Slot: chapéu do gato, tapete): desliga as outras decorações compradas da mesma vaga
local function hideSlotMates(data: DataService.Data, id: string)
	local slot = Catalog.Decor[id] and Catalog.Decor[id].Slot
	if not slot then
		return
	end
	data.DecorHidden = data.DecorHidden or {}
	for other in data.Decor do
		local d = Catalog.Decor[other]
		if other ~= id and d and d.Slot == slot then
			data.DecorHidden[other] = true
		end
	end
end

local function menuOf(data: DataService.Data): { string }
	return Progression.effectiveMenu(data.Menu, data.Level)
end

-- O tutorial do forno aparece uma vez só, no primeiro dia começado com pelo menos um quitute comprado
-- (em qualquer nível; saves antigos com quitutes veem no próximo dia). Depois fica PastryTutorialSeen.
local function hasPastry(data: DataService.Data): boolean
	for _, id in Catalog.PastryOrder do
		if data.Pastries[id] then
			return true
		end
	end
	return false
end

local function pastryTutorialDue(data: DataService.Data): boolean
	return not data.PastryTutorialSeen and hasPastry(data)
end

local function sendState(player: Player)
	local data = DataService.get(player)
	local session = sessions[player]
	if not data or not session then
		return
	end

	local upgrades = {}
	for _, id in Catalog.UpgradeOrder do
		table.insert(upgrades, { id = id, level = data.Upgrades[id] or 0 })
	end
	local owned = {}
	for id in data.Pastries do
		table.insert(owned, id)
	end
	for id in data.Decor do
		table.insert(owned, id)
	end
	local stats = {}
	for drink, count in data.DrinkStats do
		table.insert(stats, { drink = drink, count = math.clamp(count, 0, 65535) })
	end
	local pastryStats = {}
	for pastry, count in data.PastryStats do
		table.insert(pastryStats, { drink = pastry, count = math.clamp(count, 0, 65535) })
	end
	local claims = {}
	for _, list in { data.DrinkClaims, data.PastryClaims } do
		for id, n in list do
			table.insert(claims, { id = id, count = math.clamp(n, 0, 255) })
		end
	end
	local mastered = {}
	for drink in data.Mastered do
		table.insert(mastered, drink)
	end
	local themes = {}
	for id in data.Themes do
		table.insert(themes, id)
	end
	local hidden = {}
	for id in data.DecorHidden or {} do
		if data.Decor[id] then
			table.insert(hidden, id)
		end
	end
	local secrets = {}
	for id in data.Secrets or {} do
		table.insert(secrets, id)
	end

	Net.PlayerState.sendTo({
		money = math.clamp(data.Money, 0, 4294967295),
		level = math.clamp(data.Level, 1, 255),
		xp = data.XP,
		day = math.clamp(data.Day, 1, 65535),
		served = session.resolved,
		perDay = #session.plan > 0 and #session.plan or Progression.ordersForLevel(data.Level),
		dayActive = session.dayActive,
		cozy = math.clamp(cozy(data), 0, 255),
		upgrades = upgrades,
		owned = owned,
		hidden = hidden,
		menu = menuOf(data),
		stats = stats,
		pastryStats = pastryStats,
		claims = claims,
		mastered = mastered,
		catColor = if Catalog.CatColors[data.CatColor] then data.CatColor else Catalog.DefaultCatColor,
		themes = themes,
		theme = if Catalog.Themes[data.Theme] then data.Theme else Catalog.DefaultTheme,
		wallPaint = data.WallPaint == true,
		wallColor = if Catalog.WallColors[data.WallColor] then data.WallColor else Catalog.DefaultWallColor,
		introSeen = data.IntroSeen == true,
		pastryTutorialDue = pastryTutorialDue(data),
		friends = StoryService.payload(data),
		mural = data.Mural or {},
		secrets = secrets,
	}, player)
	WeeklyService.send(player, data)
end

-- Rádio salvo vai pros atributos do jogador; estação acima do nível (ex.: save antigo ou setLevel pra baixo)
-- ou que não existe mais volta para a bossa nova
local function syncRadio(player: Player, data: DataService.Data)
	if not Catalog.radioUnlocked(data.RadioTrack, data.Level) then
		data.RadioTrack = Catalog.DefaultRadioTrack
	end
	player:SetAttribute("RadioTrack", data.RadioTrack)
	player:SetAttribute("RadioVolume", data.RadioVolume)
end

------------------------------------------------------------------ plano do dia

-- Plano do dia + a conversa de história de hoje (regular com passo pendente e liberado tem prioridade numa vaga)
local function makePlan(data: DataService.Data): ({ PlanEntry }, StoryService.StorySession?)
	local n = Progression.ordersForLevel(data.Level)
	local plan: { PlanEntry } = {}
	for i = 1, n do
		plan[i] = { kind = Kind.Normal, regular = 0, status = "pending" }
	end
	local free = {}
	for i = 2, n do
		table.insert(free, i)
	end
	local function takeSlot(): number?
		if #free == 0 then
			return nil
		end
		return table.remove(free, rng:NextInteger(1, #free))
	end

	-- clientes de visual fixo (até 2 por dia); quem tem pedido fixo só aparece
	-- depois que você já sabe fazer a bebida dele
	local eligible = {}
	for _, r in Characters.Regulars do
		if not r.Order or Recipes.Drinks[r.Order].Level <= data.Level then
			table.insert(eligible, r)
		end
	end
	local keys = {}
	for _, r in eligible do
		table.insert(keys, r.Key)
	end
	local storyKey = StoryService.pick(data, keys)
	local story: StoryService.StorySession? = nil
	for k = 1, math.min(2, #eligible) do
		local pick = rng:NextInteger(1, #eligible)
		if k == 1 and storyKey then
			for i, r in eligible do
				if r.Key == storyKey then
					pick = i
				end
			end
		end
		local r = table.remove(eligible, pick) :: Characters.Regular
		local slot = takeSlot()
		if slot then
			plan[slot].kind = Kind.Regular
			plan[slot].regular = r.Id
			if k == 1 and storyKey then
				story = { slot = slot, key = r.Key, regular = r.Id, stage = "pending" }
			end
		end
	end

	if data.Level >= 3 and rng:NextNumber() < 0.6 then
		local slot = takeSlot()
		if slot then
			plan[slot].kind = Kind.Critic
		end
	end

	if data.Level >= 2 then
		for _, slot in table.clone(free) do
			if rng:NextNumber() < 0.12 then
				plan[slot].kind = Kind.Kid
			end
		end
	end
	return plan, story
end

-- Bebida sorteada do pedido (criança, época, crítico, cardápio): (bebida, etiqueta, favorita)
local function chooseDrinkFor(data: DataService.Data, entry: PlanEntry): (string, string, boolean)
	local menu = menuOf(data)
	if entry.kind == Kind.Kid then
		local choc = {}
		for _, id in Progression.drinksForLevel(data.Level) do
			if Recipes.Drinks[id].Ingredients.Chocolate and not Recipes.Drinks[id].Ingredients.Coffee then
				table.insert(choc, id)
			end
		end
		return choc[rng:NextInteger(1, #choc)], "", false
	end
	-- bebida da estação (Halloween, Natal...): com o tema da fachada em uso, 1 em cada 4 pedidos
	local seasonal = Progression.themedDrinks(data.Theme, data.Level)
	if #seasonal > 0 and rng:NextNumber() < 0.25 then
		return seasonal[rng:NextInteger(1, #seasonal)], "", false
	end
	if entry.kind == Kind.Critic then
		-- o crítico prefere o que tem de mais caro no cardápio
		local sorted = table.clone(menu)
		table.sort(sorted, function(a, b)
			return Recipes.Drinks[a].Price > Recipes.Drinks[b].Price
		end)
		local top = math.max(1, math.ceil(#sorted / 2))
		return sorted[rng:NextInteger(1, top)], "", false
	end
	return Progression.randomFrom(menu, data.Level, rng), "", false
end

-- Bebida do pedido + etiqueta do balão + se é a favorita do regular (story = conversa de hoje, se for este cliente).
-- Regular: pedido dele (favorita, alternativo, escolha da história); senão sorteado, mantendo a etiqueta do balão
local function chooseDrink(data: DataService.Data, entry: PlanEntry, story: StoryService.StorySession?): (string, string, boolean)
	local regular = if entry.kind == Kind.Regular then Characters.Regulars[entry.regular] else nil
	if regular then
		local drink, tag = StoryService.regularOrder(data, regular, story)
		if drink then
			return drink, tag, true
		end
		local other = chooseDrinkFor(data, entry)
		return other, tag, false
	end
	return chooseDrinkFor(data, entry)
end

local function chooseModifier(data: DataService.Data, entry: PlanEntry, drink: string): string
	local regular = if entry.kind == Kind.Regular then Characters.Regulars[entry.regular] else nil
	if regular and regular.Order then
		return "" -- pedido fixo: sempre do mesmo jeito
	end
	if entry.kind == Kind.Kid then
		return ""
	end
	local chance = if entry.kind == Kind.Critic then 0.5 else 0.25
	if rng:NextNumber() > chance then
		return ""
	end
	local options = {}
	for _, id in Recipes.ModifierOrder do
		if Recipes.Modifiers[id].Level <= data.Level and Recipes.modifierApplies(drink, id) then
			table.insert(options, id)
		end
	end
	if #options == 0 then
		return ""
	end
	return options[rng:NextInteger(1, #options)]
end

-- force: primeiro cliente do dia do tutorial do forno (sempre pede um quitute comprado)
local function choosePastry(data: DataService.Data, entry: PlanEntry, force: boolean?): string
	local regular = if entry.kind == Kind.Regular then Characters.Regulars[entry.regular] else nil
	if regular and regular.NoPastry then
		return ""
	end
	local owned = {}
	for _, id in Catalog.PastryOrder do
		if data.Pastries[id] then
			table.insert(owned, id)
		end
	end
	if #owned == 0 then
		return ""
	end
	if force then
		return owned[rng:NextInteger(1, #owned)]
	end
	local chance = if entry.kind == Kind.Kid then 0.5 else 0.3
	if rng:NextNumber() > chance then
		return ""
	end
	return owned[rng:NextInteger(1, #owned)]
end

------------------------------------------------------------------ fim do dia

local function endDay(player: Player, session: Session, data: DataService.Data)
	session.dayActive = false
	session.order = nil
	session.pausedAt = nil

	local gained = session.xp + Progression.DayBonusXp
	local levelBefore, xpBefore = data.Level, data.XP
	data.Level, data.XP = Progression.applyXp(data.Level, data.XP, gained)
	local day = data.Day
	data.Day += 1
	WeeklyService.onDayEnded(player, data)

	-- receitas novas entram no cardápio automaticamente
	if #data.Menu > 0 then
		local newDrinks = Progression.unlocksBetween(levelBefore, data.Level)
		for _, id in newDrinks do
			if not table.find(data.Menu, id) then
				table.insert(data.Menu, id)
			end
		end
	end

	Net.DayEnded.sendTo({
		day = day,
		earned = session.earned,
		tips = session.tips,
		wrong = session.wrong,
		orders = session.delivered,
		xpGained = gained,
		levelBefore = levelBefore,
		xpBefore = xpBefore,
		levelAfter = data.Level,
		xpAfter = data.XP,
		friendsUp = session.heartsUp,
	}, player)
	sendState(player)
end

local function resolve(player: Player, session: Session, data: DataService.Data)
	session.resolved += 1
	if session.resolved >= #session.plan then
		endDay(player, session, data)
	else
		sendState(player)
	end
end

-- Cliente atendido: corações e conversa de história (server/StoryService). Se a conversa espera um conselho, o
-- atendimento só termina com a escolha (ou depois de 3 min, se a resposta nunca vier)
local function finish(player: Player, session: Session, data: DataService.Data, order: Order, drinkOk: boolean)
	if StoryService.afterServe(player, session.story, data, order, drinkOk, session.heartsUp) then
		session.awaiting = true
		local story = session.story
		task.delay(180, function()
			if sessions[player] == session and session.awaiting and session.story == story then
				session.awaiting = false
				if story then
					story.stage = "done"
				end
				resolve(player, session, data)
			end
		end)
		return
	end
	resolve(player, session, data)
end

------------------------------------------------------------------ handlers

local function onStartDay(action: number, player: Player?)
	if not player then
		return
	end
	local session = sessions[player]
	local data = DataService.get(player)
	if not session or not data then
		return
	end
	if action == 0 or session.dayActive then
		if session.dayActive then
			Net.DayPlan.sendTo(session.plan, player)
		end
		sendState(player)
		return
	end
	Barista.setWalking(player, false)
	-- a fala da vovó (primeiro dia) já passou: o cliente só manda começar depois dela
	data.IntroSeen = true
	-- o cliente mostrou o tutorial do forno antes de mandar começar: marca já (não volta nem se cair no meio
	-- do dia) e o primeiro cliente de hoje pede um quitute pra praticar
	local tutorial = pastryTutorialDue(data)
	if tutorial then
		data.PastryTutorialSeen = true
	end
	local fresh = newSession()
	fresh.dayActive = true
	fresh.forcePastry = tutorial
	fresh.plan, fresh.story = makePlan(data)
	sessions[player] = fresh
	Net.DayPlan.sendTo(fresh.plan, player)
	sendState(player)
end

-- Cria o pedido do cliente `index` do plano (se ainda não tem) e manda pro jogador
local function assignOrder(player: Player, session: Session, data: DataService.Data, index: number)
	local entry = session.plan[index]
	local order = session.order
	if not order or order.customerId ~= index then
		nextOrderId = nextOrderId % 65535 + 1
		local story = if session.story and session.story.slot == index then session.story else nil
		local drink, tag, favorite = chooseDrink(data, entry, story)
		order = {
			orderId = nextOrderId,
			customerId = index,
			drink = drink,
			modifier = chooseModifier(data, entry, drink),
			pastry = "",
			assignedAt = os.clock(),
			kind = entry.kind,
			pastryQuality = 0,
			pastryBaked = "",
			regular = if entry.kind == Kind.Regular then entry.regular else 0,
			favorite = favorite,
			tag = tag,
		}
		order.pastry = choosePastry(data, entry, session.forcePastry and index == 1)
		order.pastryQuality = if order.pastry ~= "" then -1 else 0
		session.order = order
	end
	local o = order :: Order
	local regular = Characters.Regulars[o.regular]
	Net.OrderAssigned.sendTo({
		orderId = o.orderId,
		customerId = o.customerId,
		drink = o.drink,
		modifier = o.modifier,
		pastry = o.pastry,
		tag = o.tag,
		name = if regular then StoryService.displayName(data, regular) else "",
		talk = StoryService.wantsTalk(session.story, o.customerId),
	}, player)
end

local function onRequestOrder(index: number, player: Player?)
	if not player then
		return
	end
	local session = sessions[player]
	local data = DataService.get(player)
	if not session or not data or not session.dayActive then
		return
	end
	local entry = session.plan[index]
	if not entry or entry.status ~= "pending" then
		return
	end
	local order = session.order
	if not order or order.customerId ~= index then
		-- passo de história que conversa na chegada: o pedido sai depois da escolha (StoryChoice)
		if StoryService.beforeOrder(player, session.story, data, index) then
			return
		end
	end
	assignOrder(player, session, data, index)
end

-- O jogador assou outro quitute, não o pedido: conta como pedido errado, qualquer que seja o ponto
local function wrongPastry(order: Order): boolean
	local q = order.pastryQuality
	return order.pastry ~= "" and q ~= -1 and q ~= Catalog.PastryQuality.Skipped and order.pastryBaked ~= order.pastry
end

-- Como o doce saiu: "" (ok/perfeito ou sem doce no pedido) | "NoPastry" | "RawPastry" | "BurntPastry" | "WrongPastry"
local function pastryProblem(order: Order): string
	if order.pastry == "" then
		return ""
	end
	if wrongPastry(order) then
		return "WrongPastry"
	end
	local q = order.pastryQuality
	if q == Catalog.PastryQuality.Raw then
		return "RawPastry"
	elseif q == Catalog.PastryQuality.Burnt then
		return "BurntPastry"
	elseif q == Catalog.PastryQuality.Ok or q == Catalog.PastryQuality.Perfect then
		return ""
	end
	return "NoPastry"
end

-- Paga uma entrega correta e registra no dia/perfil. Retorna (ganho, gorjeta, tier, problema do doce).
local function grant(player: Player, session: Session, data: DataService.Data, order: Order, mult: number): (number, number, number, string)
	local d = Recipes.Drinks[order.drink]
	local modifier = if order.modifier ~= "" then order.modifier else nil
	local tier = Progression.tier(mult)
	local problem = pastryProblem(order)

	local value = d.Price * mult
	if modifier then
		value *= 1 + Recipes.Modifiers[modifier].Bonus
	end
	if order.pastry ~= "" and problem ~= "WrongPastry" then
		value += Catalog.pastryValue(order.pastry, math.max(order.pastryQuality, 0))
	end
	-- aconchego (decoração) e maestria da bebida
	value *= 1 + cozy(data) * Catalog.CozyBonus
	if data.Mastered[order.drink] then
		value *= 1 + Recipes.MasteryBonus
	end

	local xp = Progression.orderXp(tier)
	if order.kind == Kind.Kid then
		value *= 0.6
		xp *= 2
	elseif order.kind == Kind.Critic then
		value *= if tier == 3 then 2 else 1
		xp = math.floor(xp * 1.5)
	end
	local earned = math.max(1, math.floor(value + 0.5))

	local tip = 0
	local jar = data.Upgrades.TipJar or 0
	if tier == 3 and jar > 0 and problem == "" then
		tip = math.floor(d.Price * 0.12 * jar) + jar
	end

	session.order = nil
	local entry = session.plan[order.customerId]
	if entry then
		entry.status = "served"
	end
	session.earned += earned + tip
	session.tips += tip
	session.xp += xp
	table.insert(session.delivered, {
		drink = order.drink,
		tier = tier,
		earned = earned,
		kind = order.kind,
		wrong = false,
		problem = problem,
		pastry = order.pastry,
		pastryOk = order.pastry ~= "" and problem == "",
	})

	data.Money += earned + tip
	data.TotalEarned += earned + tip
	data.DrinksServed += 1
	data.DrinkStats[order.drink] = (data.DrinkStats[order.drink] or 0) + 1
	if order.pastry ~= "" and problem == "" then
		data.PastryStats[order.pastry] = (data.PastryStats[order.pastry] or 0) + 1
	end
	WeeklyService.onDelivered(player, data, {
		correct = problem == "", -- cru, queimado ou sem o quitute não conta como "direitinho"
		drinkOk = true,
		drink = order.drink,
		modifier = order.modifier,
		tier = tier,
		customerKind = order.kind,
		pastry = order.pastry,
		pastryOk = order.pastry ~= "" and problem == "",
		pastryPerfect = order.pastryQuality == Catalog.PastryQuality.Perfect,
	})

	return earned, tip, tier, problem
end

local function onSubmit(payload: any, player: Player?)
	if not player then
		return
	end
	local session = sessions[player]
	local data = DataService.get(player)
	local order = session and session.order
	if not session or not data or not order or order.orderId ~= payload.orderId then
		return
	end
	local modifier = if order.modifier ~= "" then order.modifier else nil
	local problem = if #payload.ingredients > Recipes.MaxPortions
		then "Ingredients"
		else Recipes.orderProblem(order.drink, modifier, payload.ingredients, payload.mixed, payload.stirred)
	-- o servidor confere o quitute assado com o pedido (o cliente só conta qual escolheu)
	local wrongPick = wrongPastry(order)

	if problem ~= "" or wrongPick then
		-- pedido errado: o cliente leva mesmo assim e só paga o que veio certo.
		-- Bebida errada: paga só o doce (cru/queimado continua pagando menos; quitute errado não paga).
		-- Bebida certa com quitute errado: paga só a bebida, sem bônus de rapidez nem gorjeta.
		session.order = nil
		local entry = session.plan[order.customerId]
		if entry then
			entry.status = "wrong"
		end
		local value = 0
		if problem ~= "" then
			if order.pastry ~= "" and not wrongPick then
				value = Catalog.pastryValue(order.pastry, math.max(order.pastryQuality, 0))
			end
		else
			problem = "WrongPastry"
			local d = Recipes.Drinks[order.drink]
			value = d.Price
			if modifier then
				value *= 1 + Recipes.Modifiers[modifier].Bonus
			end
			if data.Mastered[order.drink] then
				value *= 1 + Recipes.MasteryBonus
			end
			data.DrinksServed += 1
			data.DrinkStats[order.drink] = (data.DrinkStats[order.drink] or 0) + 1
		end
		value *= 1 + cozy(data) * Catalog.CozyBonus
		if order.kind == Kind.Kid then
			value *= 0.6
		end
		local earned = if value > 0 then math.max(1, math.floor(value + 0.5)) else 0
		session.wrong += 1
		session.xp += 2
		session.earned += earned
		data.Money += earned
		data.TotalEarned += earned
		local q = order.pastryQuality
		local pastryOk = order.pastry ~= "" and not wrongPick and (q == Catalog.PastryQuality.Ok or q == Catalog.PastryQuality.Perfect)
		-- o doce saiu certo mesmo com a bebida errada: conta para as conquistas do doce
		if pastryOk then
			data.PastryStats[order.pastry] = (data.PastryStats[order.pastry] or 0) + 1
		end
		-- pedido errado quebra a sequência de Relâmpagos; o que veio certo ainda conta pras metas
		WeeklyService.onDelivered(player, data, {
			correct = false,
			drinkOk = problem == "WrongPastry",
			drink = order.drink,
			modifier = order.modifier,
			tier = 0,
			customerKind = order.kind,
			pastry = order.pastry,
			pastryOk = pastryOk,
			pastryPerfect = pastryOk and q == Catalog.PastryQuality.Perfect,
		})
		table.insert(session.delivered, {
			drink = order.drink,
			tier = 0,
			earned = earned,
			kind = order.kind,
			wrong = true,
			problem = problem,
			pastry = order.pastry,
			pastryOk = pastryOk,
		})
		Net.OrderResult.sendTo({ orderId = payload.orderId, success = false, problem = problem, earned = earned, tip = 0, tier = 0 }, player)
		finish(player, session, data, order, problem == "WrongPastry")
		return
	end

	local elapsed = (session.pausedAt or os.clock()) - order.assignedAt - Progression.GraceTime
	local earned, tip, tier, pastry = grant(player, session, data, order, Progression.multiplier(elapsed))

	Net.OrderResult.sendTo({ orderId = payload.orderId, success = true, problem = pastry, earned = earned, tip = tip, tier = tier }, player)
	finish(player, session, data, order, true)
end

-- Pop-up do forno fechou: guarda como o doce saiu e o relógio da bebida começa agora
local function onPastryDone(payload: any, player: Player?)
	if not player then
		return
	end
	local session = sessions[player]
	local order = session and session.order
	if not order or order.orderId ~= payload.orderId or order.pastry == "" or order.pastryQuality ~= -1 then
		return
	end
	order.pastryQuality = math.clamp(payload.quality, 0, Catalog.PastryQuality.Burnt)
	-- qual quitute foi assado; se não for o do pedido, a entrega vira pedido errado (wrongPastry)
	order.pastryBaked = if order.pastryQuality == Catalog.PastryQuality.Skipped then "" else tostring(payload.pastry)
	order.assignedAt = os.clock()
end

-- Livro de receitas aberto/fechado no meio do dia: o tempo parado não conta para o pedido
local function onPause(on: boolean, player: Player?)
	local session = player and sessions[player]
	if not session then
		return
	end
	if on then
		if session.dayActive and not session.pausedAt then
			session.pausedAt = os.clock()
		end
	elseif session.pausedAt then
		local stopped = os.clock() - session.pausedAt
		session.pausedAt = nil
		if session.order then
			session.order.assignedAt += stopped
		end
	end
end

-- Resgata o próximo marco de conquista (Recipes.Milestones) de uma bebida ou de um doce
local function onClaimMastery(id: string, player: Player?)
	if not player then
		return
	end
	local data = DataService.get(player)
	if not data then
		return
	end
	local isDrink = Recipes.hasMilestones(id)
	local stats, claims
	if isDrink then
		stats, claims = data.DrinkStats, data.DrinkClaims
	elseif Catalog.Pastries[id] then
		stats, claims = data.PastryStats, data.PastryClaims
	else
		return
	end
	local index = Recipes.claimableMilestone(stats[id] or 0, claims[id] or 0)
	if index then
		local reward = Recipes.Milestones[index].Reward
		claims[id] = index
		data.Money += reward
		data.TotalEarned += reward
		if isDrink and index >= Recipes.MasteryMilestone then
			data.Mastered[id] = true
		end
	end
	sendState(player)
end

local function onBuy(id: string, player: Player?)
	if not player then
		return
	end
	local session = sessions[player]
	local data = DataService.get(player)
	if not session or not data or session.dayActive then
		return
	end

	local cost: number? = nil
	local apply: (() -> ())? = nil
	local upgrade = Catalog.Upgrades[id]
	local pastry = Catalog.Pastries[id]
	local decor = Catalog.Decor[id]
	local theme = Catalog.Themes[id]
	if upgrade then
		local lvl = data.Upgrades[id] or 0
		cost = if Catalog.upgradeTierLevel(id, lvl + 1) <= data.Level then upgrade.Costs[lvl + 1] else nil
		apply = function()
			data.Upgrades[id] = lvl + 1
		end
	elseif pastry and not data.Pastries[id] and pastry.Level <= data.Level then
		cost = pastry.Cost
		apply = function()
			data.Pastries[id] = true
		end
	elseif decor and not decor.Weekly and not decor.Gift and not data.Decor[id] and decor.Level <= data.Level and (not decor.Requires or data.Decor[decor.Requires]) then
		cost = decor.Cost
		apply = function()
			data.Decor[id] = true
			hideSlotMates(data, id)
		end
	elseif theme and theme.Cost > 0 and not data.Themes[id] and theme.Level <= data.Level then
		-- tema comprado já entra em uso
		cost = theme.Cost
		apply = function()
			data.Themes[id] = true
			data.Theme = id
		end
	elseif id == Catalog.WallPaint.Id and not data.WallPaint and Catalog.WallPaint.Level <= data.Level then
		cost = Catalog.WallPaint.Cost
		apply = function()
			data.WallPaint = true
		end
	end

	if cost and apply and data.Money >= cost then
		data.Money -= cost
		apply()
	end
	sendState(player)
end

local function onSetMenu(list: { string }, player: Player?)
	if not player then
		return
	end
	local session = sessions[player]
	local data = DataService.get(player)
	if not session or not data or session.dayActive then
		return
	end
	local clean = {}
	for _, id in list do
		local d = Recipes.Drinks[id]
		if d and d.Level <= data.Level and not table.find(clean, id) then
			table.insert(clean, id)
		end
	end
	if #clean >= math.min(Progression.MinMenu, #Progression.drinksForLevel(data.Level)) then
		data.Menu = clean
	end
	sendState(player)
end

------------------------------------------------------------------ API para comandos (Cmdr)

function CafeService.refresh(player: Player)
	local data = DataService.get(player)
	if data then
		syncRadio(player, data)
	end
	sendState(player)
end

-- Encerra o dia agora: todo cliente que faltava conta como entregue certinho ("Bom trabalho!")
function CafeService.forceEndDay(player: Player): (boolean, string)
	local session = sessions[player]
	local data = DataService.get(player)
	if not session or not data then
		return false, "Dados ainda não carregados"
	end
	if not session.dayActive then
		return false, "Nenhum dia em andamento"
	end
	local count = 0
	-- conversa esperando um conselho: fica sem resposta
	if session.awaiting then
		session.awaiting = false
		if session.story then
			session.story.stage = "done"
		end
	end
	for index, entry in session.plan do
		if entry.status == "pending" then
			local current = session.order
			local order: Order
			if current and current.customerId == index then
				order = current
			else
				local drink = chooseDrink(data, entry)
				order = {
					orderId = 0,
					customerId = index,
					drink = drink,
					modifier = "",
					pastry = "",
					assignedAt = os.clock(),
					kind = entry.kind,
					pastryQuality = 0,
					pastryBaked = "",
					regular = if entry.kind == Kind.Regular then entry.regular else 0,
					favorite = false,
					tag = "",
				}
			end
			if order.pastryQuality == -1 then
				order.pastryQuality = Catalog.PastryQuality.Ok
				order.pastryBaked = order.pastry
			end
			grant(player, session, data, order, 1)
			session.resolved += 1
			count += 1
		end
	end
	endDay(player, session, data)
	return true, `Dia encerrado ({count} pedidos concluídos automaticamente)`
end

-- Depois de apagar os dados: sessão zerada
function CafeService.resetSession(player: Player)
	sessions[player] = newSession()
end

function CafeService.start()
	DataService.onLoaded(function(player, data)
		sessions[player] = newSession()
		syncRadio(player, data)
		sendState(player)
	end)

	Net.StartDay.listen(onStartDay)
	Net.RequestOrder.listen(onRequestOrder)
	Net.ClaimMastery.listen(onClaimMastery)
	Net.ClaimWeekly.listen(function(_, player: Player?)
		local data = player and DataService.get(player)
		if not player or not data then
			return
		end
		WeeklyService.claim(player, data)
		sendState(player)
	end)
	Net.WalkMode.listen(function(on: boolean, player: Player?)
		local session = player and sessions[player]
		if not player or not session then
			return
		end
		-- durante o expediente o barista fica no balcão
		Barista.setWalking(player, on and not session.dayActive)
	end)
	Net.SubmitDrink.listen(onSubmit)
	-- conselho escolhido na conversa de história
	Net.StoryChoice.listen(function(value, player: Player?)
		local session = player and sessions[player]
		local data = player and DataService.get(player)
		if not player or not session or not data then
			return
		end
		local result = StoryService.onChoice(player, session.story, data, value.customerId, value.choice, session.heartsUp)
		if result == "before" then
			if session.dayActive then
				assignOrder(player, session, data, value.customerId)
			end
		elseif result == "after" then
			if session.awaiting then
				session.awaiting = false
				resolve(player, session, data)
			else
				sendState(player)
			end
		end
	end)
	Net.PastryDone.listen(onPastryDone)
	Net.Pause.listen(onPause)
	Net.Buy.listen(onBuy)
	Net.SetMenu.listen(onSetMenu)
	Net.SetCatColor.listen(function(id: string, player: Player?)
		local data = player and DataService.get(player)
		local coat = Catalog.CatColors[id]
		-- pelagem acima do nível só vale se já for a atual (quem tinha escolhido antes não perde)
		if not player or not data or not coat or (coat.Level > data.Level and data.CatColor ~= id) then
			return
		end
		-- pelagem exclusiva das metas semanais: só depois de ganhar
		if coat.Weekly and not WeeklyService.ownsReward(data, id) then
			return
		end
		data.CatColor = id
		sendState(player)
	end)
	Net.SetTheme.listen(function(id: string, player: Player?)
		local data = player and DataService.get(player)
		local theme = Catalog.Themes[id]
		if not player or not data or not theme or (theme.Cost > 0 and not data.Themes[id]) then
			return
		end
		data.Theme = id
		sendState(player)
	end)
	-- liga/desliga uma decoração já comprada (só visual: o aconchego continua valendo)
	Net.SetDecorShown.listen(function(value, player: Player?)
		local data = player and DataService.get(player)
		if not player or not data or not Catalog.Decor[value.id] or not data.Decor[value.id] then
			return
		end
		data.DecorHidden = data.DecorHidden or {}
		data.DecorHidden[value.id] = if value.shown then nil else true
		if value.shown then
			hideSlotMates(data, value.id)
		end
		sendState(player)
	end)
	Net.SetWallColor.listen(function(id: string, player: Player?)
		local data = player and DataService.get(player)
		local color = Catalog.WallColors[id]
		if not player or not data or not color or (id ~= Catalog.DefaultWallColor and not data.WallPaint) then
			return
		end
		-- cor acima do nível só vale se já for a atual (quem tinha escolhido antes não perde)
		if color.Level > data.Level and data.WallColor ~= id then
			return
		end
		data.WallColor = id
		sendState(player)
	end)
	Net.SetRadio.listen(function(value, player: Player?)
		local data = player and DataService.get(player)
		if not player or not data then
			return
		end
		-- estação bloqueada pelo nível: mantém a atual (o volume continua valendo)
		local track = math.clamp(value.track, 1, #Catalog.RadioStations)
		if Catalog.radioUnlocked(track, data.Level) then
			data.RadioTrack = track
		end
		data.RadioVolume = math.clamp(value.volume, 0, 100)
		player:SetAttribute("RadioTrack", data.RadioTrack)
		player:SetAttribute("RadioVolume", data.RadioVolume)
	end)

	Players.PlayerRemoving:Connect(function(player)
		sessions[player] = nil
	end)
end

return CafeService
