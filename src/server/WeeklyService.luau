--!strict
-- Metas semanais leves (regras em shared/WeeklyGoals): sorteia as 3 metas quando a semana vira, conta o
-- progresso nos eventos do café (entrega, forno, Relâmpago, fim do dia) e valida o resgate do prêmio exclusivo.
-- Tudo fica no perfil (Weekly, WeeklyRewards, WeeklyStamps). O CafeService chama as funções daqui.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Characters = require(ReplicatedStorage.Shared.Characters)
local Net = require(ReplicatedStorage.Shared.Net)
local Progression = require(ReplicatedStorage.Shared.Progression)
local WeeklyGoals = require(ReplicatedStorage.Shared.WeeklyGoals)
local Stories = require(ReplicatedStorage.Shared.Stories)
local DataService = require(script.Parent.DataService)
local StoryService = require(script.Parent.StoryService)

local Kind = Characters.Kind

local WeeklyService = {}

-- relógio (Unix UTC); dá pra trocar nos testes
WeeklyService.now = function(): number
	return os.time()
end

local function unlocksOf(data: DataService.Data): WeeklyGoals.Unlocks
	local pastries = {}
	for _, id in Catalog.PastryOrder do
		if data.Pastries[id] then
			table.insert(pastries, id)
		end
	end
	-- amizade: quem tem o próximo passo do arco chegando (até 4 dias de jogo) e quantos já conversam
	local friends, talkers = {}, 0
	for _, r in Characters.Regulars do
		local arc, step, f = StoryService.nextStep(data, r.Key)
		if arc and step and f.Hearts >= Stories.Unlock.Name then
			talkers += 1
			local seasonOk = not arc.Season or StoryService.seasonActive(data, arc.Season)
			if seasonOk and f.NextDay - data.Day <= 4 and (not step.Level or data.Level >= step.Level) then
				table.insert(friends, r.Key)
			end
		end
	end
	return {
		Level = data.Level,
		Menu = Progression.effectiveMenu(data.Menu, data.Level),
		Pastries = pastries,
		Friends = friends,
		Talkers = talkers,
	}
end

-- Garante que as metas são da semana atual: na virada sorteia novas (com os desbloqueios de agora) e zera
-- o progresso, a sequência de Relâmpagos e o resgate
function WeeklyService.ensure(player: Player, data: DataService.Data): DataService.Weekly
	local week = WeeklyGoals.weekAt(WeeklyService.now())
	local w = data.Weekly
	if w.Week ~= week or #w.Goals == 0 then
		w.Week = week
		w.Goals = WeeklyGoals.generate(week, player.UserId, unlocksOf(data))
		w.Claimed = false
		w.Streak = 0
		w.Talked = {}
	end
	return w
end

-- Soma `amount` nas metas do tipo `kind` (e item, quando a meta tem item)
local function add(w: DataService.Weekly, kind: string, item: string?, amount: number?)
	for _, g in w.Goals do
		if g.Kind == kind and (g.Item == "" or g.Item == item) and g.Progress < g.Target then
			g.Progress = math.min(g.Target, g.Progress + (amount or 1))
		end
	end
end

-- sequência de Relâmpagos: a meta guarda a melhor sequência da semana
local function setStreak(w: DataService.Weekly, streak: number)
	w.Streak = streak
	for _, g in w.Goals do
		if g.Kind == "FlashStreak" then
			g.Progress = math.min(g.Target, math.max(g.Progress, streak))
		end
	end
end

export type Delivery = {
	correct: boolean, -- bebida certa e quitute certo (pagou como entrega boa)
	drinkOk: boolean, -- a bebida contou (DrinkStats subiu)
	drink: string,
	modifier: string,
	tier: number,
	customerKind: number,
	pastry: string, -- "" = pedido sem quitute
	pastryOk: boolean, -- quitute entregue ok/perfeito
	pastryPerfect: boolean,
}

-- Um pedido foi entregue (certo ou errado)
function WeeklyService.onDelivered(player: Player, data: DataService.Data, d: Delivery)
	local w = WeeklyService.ensure(player, data)
	if d.drinkOk then
		add(w, "Drink", d.drink)
	end
	if d.pastryOk then
		add(w, "Pastry", d.pastry)
		if d.pastryPerfect then
			add(w, "PerfectPastry")
		end
	end
	if d.correct then
		add(w, "Customers")
		if d.customerKind == Kind.Kid then
			add(w, "Kid")
		elseif d.customerKind == Kind.Critic then
			add(w, "Critic")
		end
		if d.modifier ~= "" then
			add(w, "Modifier")
		end
	end
	if d.correct and d.tier == 3 then
		add(w, "Flash")
		setStreak(w, w.Streak + 1)
	else
		setStreak(w, 0)
	end
end

-- Amizade (avisos do StoryService): passo de arco concluído com alguém / favorita servida certinho
function WeeklyService.onTalk(player: Player, data: DataService.Data, key: string)
	local w = WeeklyService.ensure(player, data)
	add(w, "Friend", key)
	w.Talked = w.Talked or {}
	if not table.find(w.Talked :: { string }, key) then
		table.insert(w.Talked :: { string }, key)
		add(w, "Talk")
	end
	WeeklyService.send(player, data)
end

function WeeklyService.onFavorite(player: Player, data: DataService.Data, _key: string)
	add(WeeklyService.ensure(player, data), "Favorite")
end

function WeeklyService.onDayEnded(player: Player, data: DataService.Data)
	add(WeeklyService.ensure(player, data), "Days")
end

-- Resgate (validado aqui): as 3 metas completas e ainda não resgatado nesta semana.
-- Retorna o prêmio dado ("" = só o carimbo) ou nil se não pôde resgatar.
function WeeklyService.claim(player: Player, data: DataService.Data): string?
	local w = WeeklyService.ensure(player, data)
	if w.Claimed or not WeeklyGoals.allDone(w.Goals) then
		return nil
	end
	local reward = WeeklyGoals.nextReward(data.WeeklyRewards, data.Decor.Cat == true)
	w.Claimed = true
	data.WeeklyStamps += 1
	if reward ~= "" then
		data.WeeklyRewards[reward] = true
		if WeeklyGoals.rewardKind(reward) == "decor" then
			data.Decor[reward] = true
			-- enfeite novo do gato entra no lugar do atual (vaga exclusiva)
			local slot = Catalog.Decor[reward].Slot
			if slot then
				data.DecorHidden = data.DecorHidden or {}
				for other in data.Decor do
					local o = Catalog.Decor[other]
					if other ~= reward and o and o.Slot == slot then
						data.DecorHidden[other] = true
					end
				end
				data.DecorHidden[reward] = nil
			end
		end
	end
	return reward
end

-- Pelagem exclusiva só vale depois de ganha
function WeeklyService.ownsReward(data: DataService.Data, id: string): boolean
	return data.WeeklyRewards[id] == true
end

function WeeklyService.send(player: Player, data: DataService.Data)
	local w = WeeklyService.ensure(player, data)
	local goals = {}
	for _, g in w.Goals do
		table.insert(goals, {
			kind = g.Kind,
			item = g.Item,
			target = math.clamp(g.Target, 0, 65535),
			progress = math.clamp(g.Progress, 0, 65535),
		})
	end
	local rewards = {}
	for id in data.WeeklyRewards do
		table.insert(rewards, id)
	end
	Net.WeeklyState.sendTo({
		week = math.clamp(w.Week, 0, 65535),
		secondsLeft = math.max(0, WeeklyGoals.weekEnd(w.Week) - WeeklyService.now()),
		goals = goals,
		claimed = w.Claimed,
		nextReward = WeeklyGoals.nextReward(data.WeeklyRewards, data.Decor.Cat == true),
		rewards = rewards,
		stamps = math.clamp(data.WeeklyStamps, 0, 65535),
	}, player)
end

return WeeklyService
