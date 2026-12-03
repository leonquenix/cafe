--!strict
-- Metas semanais leves: 3 desafios por semana (semana UTC começando na segunda), sorteados a partir do número
-- da semana + UserId só entre o que o jogador já desbloqueou. Dá pra completar jogando normalmente.
-- O prêmio (completar as 3) é sempre exclusivo: decoração ou pelagem do gato (Catalog, campo Weekly), nunca
-- dinheiro. Quem já tem todos os prêmios ganha só o carimbo da semana (contador de semanas completas).
-- Compartilhado: o servidor sorteia, conta e valida o resgate; o cliente usa os textos e a contagem regressiva.

local Catalog = require(script.Parent.Catalog)
local Characters = require(script.Parent.Characters)
local Progression = require(script.Parent.Progression)
local Recipes = require(script.Parent.Recipes)

local WeeklyGoals = {}

export type Goal = { Kind: string, Item: string, Target: number, Progress: number }

WeeklyGoals.Count = 3
WeeklyGoals.WeekSeconds = 7 * 86400
-- 01/01/1970 foi uma quinta: a primeira segunda-feira (00:00 UTC) é 4 dias depois
local MONDAY_OFFSET = 4 * 86400

-- Número da semana (segunda 00:00 UTC até domingo 23:59 UTC)
function WeeklyGoals.weekAt(t: number): number
	return math.floor((t - MONDAY_OFFSET) / WeeklyGoals.WeekSeconds)
end

-- Quando a semana `week` termina (Unix, UTC)
function WeeklyGoals.weekEnd(week: number): number
	return (week + 1) * WeeklyGoals.WeekSeconds + MONDAY_OFFSET
end

-- "3d 4h", "5h 12min", "8min"
function WeeklyGoals.formatLeft(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	local d = seconds // 86400
	local h = (seconds % 86400) // 3600
	local m = (seconds % 3600) // 60
	if d > 0 then
		return `{d}d {h}h`
	elseif h > 0 then
		return `{h}h {m}min`
	end
	return `{math.max(m, 1)}min`
end

-- Tipos de meta. Family: no máximo uma meta de cada família por semana (variedade).
-- Icon = sprite do painel (Item de bebida/quitute usa o próprio sprite do item quando existe).
export type Kind = { Id: string, Family: string, Icon: string }
WeeklyGoals.Kinds = {
	Drink = { Id = "Drink", Family = "drink", Icon = "Coffee" }, -- servir N de uma bebida do cardápio
	Customers = { Id = "Customers", Family = "general", Icon = "FaceHappy" }, -- atender N clientes certinho
	Days = { Id = "Days", Family = "general", Icon = "Sun" }, -- fechar N dias
	Flash = { Id = "Flash", Family = "flash", Icon = "Star" }, -- N entregas Relâmpago
	FlashStreak = { Id = "FlashStreak", Family = "flash", Icon = "Star" }, -- N Relâmpagos seguidos
	PerfectPastry = { Id = "PerfectPastry", Family = "pastry", Icon = "Oven" }, -- N quitutes no ponto perfeito
	Pastry = { Id = "Pastry", Family = "pastry", Icon = "Cookie" }, -- entregar N de um quitute
	Kid = { Id = "Kid", Family = "kid", Icon = "Heart" }, -- servir N pequenos clientes
	Critic = { Id = "Critic", Family = "critic", Icon = "FaceNeutral" }, -- agradar N críticos
	Modifier = { Id = "Modifier", Family = "modifier", Icon = "Spoon" }, -- acertar N pedidos especiais
	-- amizade (shared/Stories): nunca exigem um conselho específico
	Friend = { Id = "Friend", Family = "friends", Icon = "Heart" }, -- ajudar um regular (o próximo passo do arco dele)
	Favorite = { Id = "Favorite", Family = "friends", Icon = "Star" }, -- servir N favoritas para regulares
	Talk = { Id = "Talk", Family = "friends", Icon = "Talk" }, -- conversar com N regulares diferentes
} :: { [string]: Kind }

-- Texto da meta no painel
function WeeklyGoals.describe(goal: Goal): string
	local n = goal.Target
	local k = goal.Kind
	if k == "Drink" then
		local d = Recipes.Drinks[goal.Item]
		return `Sirva {n} {if d then d.Name else goal.Item}`
	elseif k == "Pastry" then
		local p = Catalog.Pastries[goal.Item]
		return `Entregue {n} {if p then p.Name else goal.Item}`
	elseif k == "PerfectPastry" then
		return `Tire {n} quitutes do forno no ponto perfeito`
	elseif k == "Flash" then
		return `Faça {n} entregas Relâmpago`
	elseif k == "FlashStreak" then
		return `Faça {n} Relâmpagos seguidos`
	elseif k == "Customers" then
		return `Atenda {n} clientes direitinho`
	elseif k == "Days" then
		return `Feche {n} dias de café`
	elseif k == "Kid" then
		return `Sirva {n} pequenos clientes`
	elseif k == "Critic" then
		return `Agrade {n} críticos`
	elseif k == "Modifier" then
		return `Acerte {n} pedidos especiais`
	elseif k == "Friend" then
		local i = Characters.ByKey[goal.Item]
		local r = i and Characters.Regulars[i]
		return if r then `Ajude {if r.She then "a" else "o"} {r.Name} nesta semana` else "Ajude um cliente amigo"
	elseif k == "Favorite" then
		return `Sirva {n} bebidas favoritas para regulares`
	elseif k == "Talk" then
		return `Converse com {n} clientes diferentes`
	end
	return k
end

-- Sprite da meta (bebida usa a xícara; quitute usa o desenho dele)
function WeeklyGoals.icon(goal: Goal): string
	if goal.Kind == "Pastry" and Catalog.Pastries[goal.Item] then
		return Catalog.Pastries[goal.Item].Icon
	end
	local kind = WeeklyGoals.Kinds[goal.Kind]
	return if kind then kind.Icon else "Star"
end

export type Unlocks = {
	Level: number,
	Menu: { string }, -- cardápio efetivo (bebidas que aparecem nos pedidos)
	Pastries: { string }, -- quitutes comprados (na ordem do catálogo)
	Friends: { string }?, -- regulares com o próximo passo do arco perto (dá pra ajudar nesta semana)
	Talkers: number?, -- regulares que já conversam (1+ coração e arco aberto)
}

type Candidate = { Kind: string, Item: string, Target: number, Weight: number }

-- Opções possíveis para o que o jogador já desbloqueou (quantidades modestas: uns 2-4 dias de jogo normal)
local function candidates(u: Unlocks, rng: Random): { Candidate }
	local list: { Candidate } = {}
	local perDay = Progression.ordersForLevel(u.Level)
	if #u.Menu > 0 then
		local drink = u.Menu[rng:NextInteger(1, #u.Menu)]
		local target = if #u.Menu <= 5 then 5 elseif #u.Menu <= 10 then 4 else 3
		table.insert(list, { Kind = "Drink", Item = drink, Target = target, Weight = 3 })
	end
	-- genéricas: sempre disponíveis (garantem as 3 metas mesmo no comecinho)
	table.insert(list, { Kind = "Customers", Item = "", Target = perDay * 2, Weight = 2 })
	table.insert(list, { Kind = "Days", Item = "", Target = 3, Weight = 1 })
	table.insert(list, { Kind = "Flash", Item = "", Target = perDay, Weight = 2 })
	table.insert(list, { Kind = "FlashStreak", Item = "", Target = 3, Weight = 2 })
	if #u.Pastries > 0 then
		table.insert(list, { Kind = "PerfectPastry", Item = "", Target = 5, Weight = 3 })
		local pastry = u.Pastries[rng:NextInteger(1, #u.Pastries)]
		table.insert(list, { Kind = "Pastry", Item = pastry, Target = if #u.Pastries <= 2 then 4 else 3, Weight = 2 })
	end
	if u.Level >= 2 then
		table.insert(list, { Kind = "Kid", Item = "", Target = 2, Weight = 1 })
	end
	if u.Level >= 3 then
		table.insert(list, { Kind = "Critic", Item = "", Target = 2, Weight = 1 })
	end
	local modifiers = 0
	for _, id in Recipes.ModifierOrder do
		if Recipes.Modifiers[id].Level <= u.Level then
			modifiers += 1
		end
	end
	if modifiers > 0 then
		table.insert(list, { Kind = "Modifier", Item = "", Target = 4, Weight = 1 })
	end
	-- amizade: favoritas sempre; ajudar alguém só quando o próximo passo dele cai na semana; conversar com 2+
	table.insert(list, { Kind = "Favorite", Item = "", Target = 3, Weight = 1 })
	local friends = u.Friends or {}
	if #friends > 0 then
		table.insert(list, { Kind = "Friend", Item = friends[rng:NextInteger(1, #friends)], Target = 1, Weight = 3 })
	end
	if (u.Talkers or 0) >= 2 then
		table.insert(list, { Kind = "Talk", Item = "", Target = 2, Weight = 2 })
	end
	return list
end

-- Semente fixa por (semana, jogador): o mesmo jogador vê as mesmas metas na semana inteira
function WeeklyGoals.seed(week: number, userId: number): number
	return (math.abs(userId) % 2147483647) * 7919 + week * 104729
end

-- Sorteia as metas da semana (mesma semana + jogador + desbloqueios = mesmas metas)
function WeeklyGoals.generate(week: number, userId: number, u: Unlocks): { Goal }
	local rng = Random.new(WeeklyGoals.seed(week, userId))
	local pool = candidates(u, rng)
	local goals: { Goal } = {}
	local usedFamily: { [string]: boolean } = {}
	while #goals < WeeklyGoals.Count and #pool > 0 do
		local total = 0
		for _, c in pool do
			total += c.Weight
		end
		local roll = rng:NextNumber() * total
		local pick = #pool
		for i, c in pool do
			roll -= c.Weight
			if roll <= 0 then
				pick = i
				break
			end
		end
		local c = table.remove(pool, pick) :: Candidate
		local family = WeeklyGoals.Kinds[c.Kind].Family
		if not usedFamily[family] then
			usedFamily[family] = true
			table.insert(goals, { Kind = c.Kind, Item = c.Item, Target = c.Target, Progress = 0 })
		end
	end
	return goals
end

function WeeklyGoals.allDone(goals: { Goal }): boolean
	if #goals == 0 then
		return false
	end
	for _, g in goals do
		if g.Progress < g.Target then
			return false
		end
	end
	return true
end

------------------------------------------------------------------ prêmios

-- Ordem dos prêmios exclusivos (decoração Catalog.Decor[].Weekly ou pelagem Catalog.CatColors[].Weekly)
WeeklyGoals.RewardOrder = {
	"WeeklyStarLights",
	"Siamese",
	"WeeklyTrophy",
	"Cinnamon",
	"WeeklyCatCrown",
	"Lavender",
}

function WeeklyGoals.rewardKind(id: string): string?
	if Catalog.Decor[id] and Catalog.Decor[id].Weekly then
		return "decor"
	elseif Catalog.CatColors[id] and Catalog.CatColors[id].Weekly then
		return "catColor"
	end
	return nil
end

function WeeklyGoals.rewardName(id: string): string
	local kind = WeeklyGoals.rewardKind(id)
	if kind == "decor" then
		return Catalog.Decor[id].Name
	elseif kind == "catColor" then
		return `Pelagem {Catalog.CatColors[id].Name}`
	end
	return id
end

-- Próximo prêmio: o primeiro da ordem que o jogador ainda não tem. Prefere o que dá pra ver agora
-- (pelagem e enfeite do gato precisam do gatinho); "" = já tem tudo (só o carimbo).
function WeeklyGoals.nextReward(owned: { [string]: boolean }, hasCat: boolean): string
	local fallback = ""
	for _, id in WeeklyGoals.RewardOrder do
		if not owned[id] then
			local needsCat = WeeklyGoals.rewardKind(id) == "catColor" or (Catalog.Decor[id] and Catalog.Decor[id].Requires == "Cat")
			if hasCat or not needsCat then
				return id
			elseif fallback == "" then
				fallback = id
			end
		end
	end
	return fallback
end

return WeeklyGoals
