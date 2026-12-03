--!strict
-- Histórias e amizade com os regulares (regras e falas em shared/Stories). O CafeService chama daqui:
-- quem conversa hoje (prioridade numa vaga de regular), o pedido do regular (favorita, alternativo, escolha do
-- passo Before), corações ao servir, as conversas (pacote StoryBeat) e as escolhas (StoryChoice, validadas aqui).
-- Tudo fica no perfil: Friends[Key], Mural, Secrets, StoryDay.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Characters = require(ReplicatedStorage.Shared.Characters)
local Net = require(ReplicatedStorage.Shared.Net)
local Recipes = require(ReplicatedStorage.Shared.Recipes)
local Stories = require(ReplicatedStorage.Shared.Stories)
local DataService = require(script.Parent.DataService)

local Unlock = Stories.Unlock
local Q = Stories.QuarterPerHeart
local MAX = Stories.MaxHearts * Q

local StoryService = {}
local rng = Random.new()

-- Conversa de história do dia (uma por dia, numa vaga de regular do plano)
export type StorySession = {
	slot: number, -- índice no plano do dia
	key: string, -- Regular.Key
	regular: number, -- índice em Characters.Regulars
	stage: string, -- "pending" | "awaitBefore" | "ordered" | "awaitAfter" | "done"
	chosen: string?, -- passo Before: escolha feita na chegada
	chosenDrink: string?,
}

-- avisos para o resto do jogo (metas semanais): conversou com alguém / serviu a favorita
StoryService.onTalk = nil :: ((player: Player, data: DataService.Data, key: string) -> ())?
StoryService.onFavorite = nil :: ((player: Player, data: DataService.Data, key: string) -> ())?

function StoryService.friend(data: DataService.Data, key: string): Stories.Friend
	data.Friends = data.Friends or {}
	local f = data.Friends[key]
	if not f then
		f = Stories.newFriend()
		data.Friends[key] = f
	end
	f.Choices = f.Choices or {}
	f.Hearts = f.Hearts or 0
	f.Step = f.Step or 0
	f.NextDay = f.NextDay or 0
	return f
end

-- Arcos já fechados (falas que lembram a história de outro regular)
local function doneSet(data: DataService.Data): { [string]: boolean }
	local set = {}
	for key, f in data.Friends or {} do
		if f.Done then
			set[key] = true
		end
	end
	return set
end

local function regularOf(key: string): Characters.Regular?
	local i = Characters.ByKey[key]
	return if i then Characters.Regulars[i] else nil
end

-- Época ativa: tema da fachada em uso ou alguma decoração do grupo comprada e ligada
function StoryService.seasonActive(data: DataService.Data, season: string): boolean
	local s = Stories.Seasons[season]
	if not s then
		return false
	end
	if s.Theme and data.Theme == s.Theme then
		return true
	end
	if s.Group then
		for id in data.Decor do
			local d = Catalog.Decor[id]
			if d and d.Group == s.Group and not (data.DecorHidden and data.DecorHidden[id]) then
				return true
			end
		end
	end
	return false
end

function StoryService.nextStep(data: DataService.Data, key: string): (Stories.Arc?, Stories.Step?, Stories.Friend)
	local f = StoryService.friend(data, key)
	local arc = Stories.Arcs[key]
	if not arc or f.Done then
		return arc, nil, f
	end
	return arc, arc.Steps[f.Step + 1], f
end

-- O próximo passo do arco pode acontecer hoje?
function StoryService.due(data: DataService.Data, key: string): boolean
	local arc, step, f = StoryService.nextStep(data, key)
	if not arc or not step or f.Hearts < Unlock.Name or data.Day < f.NextDay then
		return false
	end
	if step.Level and data.Level < step.Level then
		return false
	end
	if arc.Season and not StoryService.seasonActive(data, arc.Season) then
		return false
	end
	return true
end

-- Quem conversa hoje (entre os regulares que podem vir): nil se já teve conversa hoje ou ninguém está pronto
function StoryService.pick(data: DataService.Data, keys: { string }): string?
	StoryService.dayStart(data)
	if data.StoryDay == data.Day then
		return nil
	end
	local ready = {}
	for _, key in keys do
		if StoryService.due(data, key) then
			table.insert(ready, key)
		end
	end
	return if #ready > 0 then ready[rng:NextInteger(1, #ready)] else nil
end

-- Prende um item no mural (o mural aparece no café com o primeiro item)
function StoryService.pin(data: DataService.Data, id: string)
	data.Mural = data.Mural or {}
	if not table.find(data.Mural, id) then
		table.insert(data.Mural, id)
	end
	data.Decor.FriendMural = true
end

-- Começo do dia: no Natal, quem tem 3+ corações deixa um cartão no mural (só aparece na época)
function StoryService.dayStart(data: DataService.Data)
	if not StoryService.seasonActive(data, "Christmas") then
		return
	end
	for _, r in Characters.Regulars do
		local f = data.Friends and data.Friends[r.Key]
		if f and (f.Hearts or 0) >= Stories.CardHearts then
			StoryService.pin(data, `Card_{r.Key}`)
		end
	end
end

-- Libera o que os corações já alcançaram (idempotente)
function StoryService.applyUnlocks(data: DataService.Data, key: string)
	local f = StoryService.friend(data, key)
	local arc = Stories.Arcs[key]
	local regular = regularOf(key)
	if arc and f.Done and f.Hearts >= Unlock.Gift then
		local e = Stories.ending(arc, f)
		if e and e.Gift and Catalog.Decor[e.Gift] then
			data.Decor[e.Gift] = true
		end
	end
	if regular and f.Hearts >= Unlock.Recipe then
		local d = regular.Order and Recipes.Drinks[regular.Order]
		if d and d.Secret then
			data.Secrets[d.Id] = true
		end
	end
	if f.Hearts >= Unlock.Photo then
		StoryService.pin(data, `Photo_{key}`)
	end
end

-- Soma quartos de coração; anota em heartsUp (índices de regular) quem completou um coração inteiro
function StoryService.addHearts(data: DataService.Data, key: string, quarters: number, heartsUp: { number }?)
	local f = StoryService.friend(data, key)
	local before = f.Hearts
	f.Hearts = math.clamp(before + quarters, 0, MAX)
	if f.Hearts // Q > before // Q and heartsUp then
		local i = Characters.ByKey[key]
		if i and not table.find(heartsUp, i) then
			table.insert(heartsUp, i)
		end
	end
	StoryService.applyUnlocks(data, key)
end

-- Conclui o passo atual (com a escolha, se teve): avança, sorteia o intervalo e fecha o arco no último passo
local function complete(player: Player, data: DataService.Data, key: string, choiceId: string?, heartsUp: { number }?)
	local arc, step, f = StoryService.nextStep(data, key)
	if not arc or not step then
		return
	end
	if choiceId then
		f.Choices[tostring(f.Step + 1)] = choiceId
		StoryService.addHearts(data, key, Stories.AdviceQuarters, heartsUp)
	end
	f.Step += 1
	data.StoryDay = data.Day
	local range = if arc.Season then Stories.SeasonInterval else Stories.Interval
	f.NextDay = data.Day + rng:NextInteger(range[1], range[2])
	if step.Final or f.Step >= #arc.Steps then
		f.Done = true
		local e = Stories.ending(arc, f)
		if e then
			if e.Mural then
				StoryService.pin(data, e.Mural)
			end
			if e.Secret then
				data.Secrets[e.Secret] = true
			end
		end
		-- fechar o arco completa o coração atual
		StoryService.addHearts(data, key, (f.Hearts // Q + 1) * Q - f.Hearts, heartsUp)
	end
	StoryService.applyUnlocks(data, key)
	if StoryService.onTalk then
		StoryService.onTalk(player, data, key)
	end
end

------------------------------------------------------------------ pedido do regular

-- Pedido do regular: (bebida, etiqueta). Bebida nil = pedido normal (sorteado pelo café).
-- A escolha do passo Before vale primeiro; quem tem pedido fixo pede ele ("O de sempre!") ou, com o arco fechado,
-- o alternativo 1 em cada 4 visitas; os outros pedem a favorita em 60% das visitas (se já sabe fazer).
function StoryService.regularOrder(data: DataService.Data, regular: Characters.Regular, story: StorySession?): (string?, string)
	if story and story.chosenDrink then
		return story.chosenDrink, "Dia de aventura!"
	end
	local f = StoryService.friend(data, regular.Key)
	local arc = Stories.Arcs[regular.Key]
	-- arco fechado: pedido alternativo do desfecho (ex.: Leite Triplo Fantasia, Latte Junino)
	local e = if arc and f.Done then Stories.ending(arc, f) else nil
	if e and e.Alt and Recipes.Drinks[e.Alt] and Recipes.Drinks[e.Alt].Level <= data.Level and rng:NextNumber() < Stories.AltChance then
		return e.Alt, e.AltTag or "Dia de aventura!"
	end
	local drink, tag = nil, ""
	if regular.Order then
		drink, tag = regular.Order, "O de sempre!"
	else
		local fav = regular.Favorite
		if fav and Recipes.Drinks[fav] and Recipes.Drinks[fav].Level <= data.Level and rng:NextNumber() < 0.6 then
			drink, tag = fav, "O de sempre!"
		end
	end
	-- Festa Junina depois da quadrilha da Titia Bia: os regulares comentam no balão
	local bia = data.Friends and data.Friends.Bia
	if bia and bia.Done and rng:NextNumber() < 0.35 and StoryService.seasonActive(data, "Junina") then
		tag = "Que quadrilha!"
	end
	return drink, tag
end

-- Nome no balão: "" até 1 coração, o nome com 1, o apelido com 2
function StoryService.displayName(data: DataService.Data, regular: Characters.Regular): string
	local f = StoryService.friend(data, regular.Key)
	if f.Hearts >= Unlock.Nick then
		return Stories.nick(Stories.Arcs[regular.Key], f, regular.Nick)
	elseif f.Hearts >= Unlock.Name then
		return regular.Name
	end
	return ""
end

------------------------------------------------------------------ conversas

local function send(player: Player, s: StorySession, step: Stories.Step, lines: { string }, choices: { Stories.Choice }?, reply: boolean, hearts: number, event: string?)
	local list = {}
	for _, c in choices or {} do
		table.insert(list, { id = c.Id, text = c.Text })
	end
	Net.StoryBeat.sendTo({
		customerId = s.slot,
		regular = s.regular,
		title = step.Title,
		lines = lines,
		choices = list,
		reply = reply,
		hearts = math.clamp(hearts, 0, 255),
		event = event or "",
	}, player)
end

-- Regular quer conversar (balãozinho de fala no pedido)
function StoryService.wantsTalk(s: StorySession?, customerId: number): boolean
	return s ~= nil and s.slot == customerId and s.stage ~= "done"
end

-- Chegou no balcão: passo Before conversa antes do pedido. true = o pedido só sai depois da escolha
function StoryService.beforeOrder(player: Player, s: StorySession?, data: DataService.Data, customerId: number): boolean
	if not s or s.slot ~= customerId or s.chosen or s.stage == "done" then
		return false
	end
	local _, step, f = StoryService.nextStep(data, s.key)
	if not step or not step.Before or not step.Choices then
		return false
	end
	s.stage = "awaitBefore"
	send(player, s, step, Stories.resolve(step.Lines, f, nil, doneSet(data)), step.Choices, false, f.Hearts)
	return true
end

-- Depois de servir (certo ou errado): corações da favorita e a conversa do dia.
-- Retorna true quando a conversa espera uma escolha (o fim do atendimento fica para depois dela).
function StoryService.afterServe(player: Player, s: StorySession?, data: DataService.Data, order: any, correct: boolean, heartsUp: { number }?): boolean
	local regular = if order.kind == Characters.Kind.Regular then Characters.Regulars[order.regular] else nil
	if regular and order.favorite and correct then
		StoryService.addHearts(data, regular.Key, Stories.FavoriteQuarters, heartsUp)
		if StoryService.onFavorite then
			StoryService.onFavorite(player, data, regular.Key)
		end
	end
	if not s or s.slot ~= order.customerId or s.stage == "done" or s.stage == "awaitAfter" then
		return false
	end
	local _, step, f = StoryService.nextStep(data, s.key)
	if not step then
		s.stage = "done"
		return false
	end
	if step.Before then
		if not s.chosen then
			return false
		end
		local lines = {}
		if not correct and step.Wrong then
			lines = Stories.resolve({ step.Wrong }, f, s.chosen)
		end
		for _, line in Stories.resolve(step.Verdict and step.Verdict[s.chosen], f, s.chosen) do
			table.insert(lines, line)
		end
		complete(player, data, s.key, s.chosen, heartsUp)
		s.stage = "done"
		send(player, s, step, lines, nil, false, f.Hearts)
		return false
	end
	local lines = Stories.resolve(step.Lines, f, nil, doneSet(data))
	if step.Choices then
		s.stage = "awaitAfter"
		send(player, s, step, lines, step.Choices, false, f.Hearts)
		return true
	end
	complete(player, data, s.key, nil, heartsUp)
	s.stage = "done"
	-- conversa final com evento (show do Leonardo): o desfecho escolhe a versão
	local arc = Stories.Arcs[s.key]
	local e = if step.Event and arc then Stories.ending(arc, f) else nil
	send(player, s, step, lines, nil, false, f.Hearts, if e then e.Event else nil)
	return false
end

-- Escolha do jogador. Retorna "before" (o pedido sai agora com a bebida escolhida), "after" (conversa encerrada)
-- ou nil (escolha inválida/fora de hora)
function StoryService.onChoice(player: Player, s: StorySession?, data: DataService.Data, customerId: number, choiceId: string, heartsUp: { number }?): string?
	if not s or s.slot ~= customerId or (s.stage ~= "awaitBefore" and s.stage ~= "awaitAfter") then
		return nil
	end
	local _, step, f = StoryService.nextStep(data, s.key)
	local choice = step and Stories.choice(step, choiceId)
	if not step or not choice then
		return nil
	end
	local replies = step.Reply and (step.Reply[choiceId] or step.Reply["*"])
	local lines = Stories.resolve(replies, f, choiceId)
	if s.stage == "awaitBefore" then
		s.chosen = choiceId
		s.chosenDrink = choice.Drink
		s.stage = "ordered"
		send(player, s, step, lines, nil, true, f.Hearts)
		return "before"
	end
	complete(player, data, s.key, choiceId, heartsUp)
	s.stage = "done"
	send(player, s, step, lines, nil, true, f.Hearts)
	return "after"
end

------------------------------------------------------------------ estado e testes

-- Amizade para o PlayerState
function StoryService.payload(data: DataService.Data): { any }
	local list = {}
	for i, r in Characters.Regulars do
		local f = data.Friends and data.Friends[r.Key]
		if f then
			local choices = {}
			for n = 1, 16 do
				local c = f.Choices[tostring(n)]
				if c then
					table.insert(choices, c)
				end
			end
			table.insert(list, {
				regular = i,
				hearts = math.clamp(f.Hearts or 0, 0, 255),
				step = math.clamp(f.Step or 0, 0, 255),
				done = f.Done == true,
				choices = choices,
			})
		end
	end
	return list
end

-- Teste (Cmdr storySkip): adianta os dias de todos os arcos e libera outra conversa hoje
function StoryService.skipDays(data: DataService.Data, days: number)
	for _, f in data.Friends or {} do
		f.NextDay = (f.NextDay or 0) - days
	end
	data.StoryDay = 0
end

-- Teste (Cmdr storyStep): coloca o arco do regular no passo `step` (1 = começo), com as escolhas dadas
-- (na ordem dos passos com escolha) e pelo menos `hearts` corações; o passo fica liberado hoje
function StoryService.setStep(data: DataService.Data, key: string, step: number, hearts: number?, choices: { string }?): (boolean, string)
	local arc = Stories.Arcs[key]
	if not arc then
		return false, `Sem arco para "{key}"`
	end
	local f = StoryService.friend(data, key)
	step = math.clamp(step, 1, #arc.Steps + 1)
	f.Step = step - 1
	f.Done = step > #arc.Steps
	f.NextDay = 0
	f.Choices = {}
	local queue = table.clone(choices or {})
	for n = 1, step - 1 do
		local st = arc.Steps[n]
		if st.Choices then
			local id = table.remove(queue, 1) or st.Choices[1].Id
			f.Choices[tostring(n)] = id
		end
	end
	f.Hearts = math.max(f.Hearts, math.clamp((hearts or 1) * Q, 0, MAX))
	data.StoryDay = 0
	StoryService.applyUnlocks(data, key)
	return true, `{key}: passo {step} de {#arc.Steps}, {f.Hearts / Q} corações`
end

return StoryService
