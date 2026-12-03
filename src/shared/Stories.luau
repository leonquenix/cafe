--!strict
-- Histórias e amizade com os clientes regulares (Characters.Regulars). Compartilhado: o servidor decide quem
-- conversa, valida as escolhas e guarda tudo no perfil (Friends, Mural, Secrets); o cliente usa os textos.
--
-- Amizade: 5 corações por regular, contados em quartos (Hearts 0-20). Servir a favorita certa = 1/4;
-- servir errado não tira nada; cada conselho dado = 1/2 (qualquer escolha); fechar o arco completa o coração atual.
-- Corações liberam: 1 = chama pelo nome e o arco começa; 2 = etiqueta do apelido; 3 = o presente vira decoração;
-- 4 = ensina a receita (aba Segredos do livro); 5 = foto ou bilhete no mural.
--
-- Arco = passos (uma conversa por visita, no máximo uma conversa de história por dia). Cada conversa com escolhas
-- tem 2 conselhos bons e 1 "ruim" (Good = false), sem punição: muda só o desfecho e o presente. O jogo não mostra
-- qual é qual. Entre um passo e outro passa um intervalo sorteado de dias de jogo (Interval, ou SeasonInterval nos
-- arcos de época, que só andam com a época ativa).

local Stories = {}

-- Fala: texto simples ou condicionada a uma escolha feita antes no arco ("!id" = não escolheu)
export type Line = string | { If: string, Text: string }
export type Choice = {
	Id: string,
	Text: string,
	Good: boolean,
	Drink: string?, -- passo Before: o pedido do dia vira esta bebida
}
export type Step = {
	Title: string,
	Lines: { Line },
	Choices: { Choice }?,
	Reply: { [string]: { Line } }?, -- logo depois da escolha (por id; "*" = qualquer)
	Before: boolean?, -- conversa quando chega no balcão (antes do pedido); a escolha troca o pedido (Choice.Drink)
	Verdict: { [string]: { Line } }?, -- passo Before: falas depois de servir, pela escolha
	Wrong: Line?, -- passo Before: falou isso antes do veredito se a receita veio diferente
	Level: number?, -- nível mínimo do jogador para o passo acontecer
	Final: boolean?, -- fecha o arco
}
export type Ending = {
	Mural: string?, -- item preso no mural (desenho em client/Art/Sprites)
	Gift: string?, -- decoração de presente (Catalog.Decor, Gift = true), entra com 3 corações
	Alt: string?, -- pedido alternativo depois do arco (1 a cada 4 visitas)
	AltTag: string?, -- etiqueta do balão no pedido alternativo (padrão "Dia de aventura!")
	Secret: string?, -- bebida secreta que entra no livro (aba Segredos)
	Nick: string?, -- apelido novo
}
export type Arc = {
	Key: string, -- Regular.Key
	Title: string,
	Season: string?, -- época (Stories.Seasons): só anda com ela ativa
	EndingFrom: number, -- passo cuja escolha decide o desfecho
	Steps: { Step },
	Endings: { [string]: Ending },
	Nicks: { [string]: string }?, -- apelido conforme uma escolha (senão Regular.Nick)
}

Stories.QuarterPerHeart = 4
Stories.MaxHearts = 5
Stories.FavoriteQuarters = 1
Stories.AdviceQuarters = 2
Stories.Interval = { 7, 14 }
Stories.SeasonInterval = { 2, 4 }
Stories.AltChance = 0.25

-- Marcos dos corações (em quartos)
Stories.Unlock = {
	Name = 4,
	Nick = 8,
	Gift = 12,
	Recipe = 16,
	Photo = 20,
}

-- Épocas: ativa com o tema da fachada (Catalog.Themes) ou com alguma decoração do grupo ligada
Stories.Seasons = {
	Halloween = { Theme = "Halloween", Group = "Halloween", Name = "Halloween" },
	Christmas = { Theme = "Christmas", Group = "Christmas", Name = "Natal" },
	Junina = { Group = "Junina", Name = "Festa Junina" },
} :: { [string]: { Theme: string?, Group: string?, Name: string } }

-- 5 corações: bilhete no mural no lugar da foto (Regular.Key -> texto)
Stories.Notes = {
	Aretyssa = "Obrigada por me ouvir. A.",
} :: { [string]: string }

Stories.Arcs = {} :: { [string]: Arc }

------------------------------------------------------------------ Maduda

Stories.Arcs.Maduda = {
	Key = "Maduda",
	Title = "Operação Paladar Aventureiro",
	EndingFrom = 3,
	Nicks = { dino = "Tiranossaura" },
	Steps = {
		{
			Title = "O de sempre, por favor",
			Lines = {
				"Leite triplo. Mexido. Bem mexido, tá? Se ficar um pedacinho de leite sem mexer, ele fica triste.",
				"Sabia que no almoço da vó vai ter BRÓCOLIS?",
				"Eu só como coisa que eu já conheço. Comida nova pode ter gosto de meia. Ou de segunda-feira.",
				"O que eu faço?",
			},
			Choices = {
				{ Id = "dino", Good = true, Text = "Finge que é uma arvorezinha e você é um dinossauro gigante." },
				{ Id = "cozinhar", Good = true, Text = "Pede pra ajudar a sua vó a cozinhar." },
				{ Id = "guardanapo", Good = false, Text = "Esconde no guardanapo, ninguém vai perceber." },
			},
			Reply = { ["*"] = { "Hmm... vou pensar. Mas o leite continua triplo, hein." } },
		},
		{
			Title = "O almoço do brócolis",
			Lines = {
				{ If = "dino", Text = "Lembra da arvorezinha? EU COMI A FLORESTA INTEIRA! ROOOAR!" },
				{ If = "dino", Text = "Agora a vó me chama de Tiranossaura. Eu comi até a salsinha da decoração. Essa eu não recomendo." },
				{ If = "cozinhar", Text = "Eu ajudei a vó igual você falou! A gente colocou queijo em cima. Brócolis com queijo é tipo brócolis de casaquinho." },
				{ If = "cozinhar", Text = "Eu comi dois casaquinhos." },
				{ If = "guardanapo", Text = "Eu escondi o brócolis no guardanapo. Plano perfeito. Ninguém viu." },
				{ If = "guardanapo", Text = "Aí o Snow, o cachorro da vó, comeu o guardanapo. Com brócolis e tudo." },
				{ If = "guardanapo", Text = "Agora ele AMA brócolis e eu ainda não sei que gosto tem. O Snow ficou mais aventureiro que eu!" },
				"Aí eu pensei... e se eu experimentasse uma coisa nova AQUI? Mas só se você escolher. Você que entende de bebida.",
				{ If = "guardanapo", Text = "Não posso perder pro Snow." },
			},
		},
		{
			Title = "O desafio",
			Before = true,
			Level = 16, -- canela desbloqueada (Recipes.Ingredients.Cinnamon)
			Lines = {
				"Hoje é o dia. Nada de leite triplo.",
				"Eu vou provar uma bebida NOVA. Você escolhe. Mas escolhe direito, tá?",
			},
			Choices = {
				{ Id = "chocolate", Good = true, Drink = "HotChocolate", Text = "Começa por um clássico, é doce e quentinho." },
				{ Id = "canela", Good = true, Drink = "TripleMilkFancy", Text = "O seu de sempre, mas com uma roupa nova." },
				{ Id = "espresso", Good = false, Drink = "Espresso", Text = "Bebida de gente grande, igual à do seu pai!" },
			},
			Reply = {
				chocolate = { "Chocolate quente... tá bom. Eu tô pronta. Acho." },
				canela = { "Leite triplo com canela? Ele vai ficar chique? Pode fazer!" },
				espresso = { "Igual ao do papai?! Tá. Eu sou corajosa. Pode fazer." },
			},
			Wrong = "Hmm, isso parece meio diferente do que você falou... mas eu vou provar mesmo assim. Sou aventureira agora.",
			Verdict = {
				chocolate = {
					"(com bigode de chocolate) ...",
					"O Leite Triplo continua sendo meu melhor amigo. Mas o chocolate pode ser meu amigo de fim de semana.",
				},
				canela = {
					"O leite ficou chique! Parece que ele foi numa festa.",
					"Vou chamar de Leite Triplo Fantasia. Eu que inventei. Tá, foi você. Mas eu dei o nome.",
				},
				espresso = {
					"(um golinho bem pequeno) ...",
					"(careta enorme) Isso tem gosto de... de reunião!",
					"Isso é bebida do meu pai. Ele toma e fica feliz. Gente grande é muito estranha.",
					"Pode me dar um leite triplo pra tirar o gosto? Bem mexido. Urgente.",
				},
			},
		},
		{
			Title = "Meu cardápio",
			Final = true,
			Lines = {
				{ If = "!espresso", Text = "Eu fiz um desenho pra você. É o meu cardápio." },
				{ If = "!espresso", Text = "Tem o Leite Triplo, tem a bebida nova, e tem um brócolis de casaquinho, que é de enfeite." },
				{ If = "!espresso", Text = "Pode pendurar no mural. Mas não deixa ninguém pedir o brócolis, ele é só meu." },
				{ If = "espresso", Text = "Eu trouxe o Rex. Ele é um dinossauro e não gosta de café, igual a mim." },
				{ If = "espresso", Text = "Ele vai morar no balcão pra cuidar do leite triplo." },
			},
		},
	},
	Endings = {
		chocolate = { Mural = "MaduMenuChoco", Alt = "HotChocolate" },
		canela = { Mural = "MaduMenuParty", Alt = "TripleMilkFancy", Secret = "TripleMilkFancy" },
		espresso = { Gift = "RexPlush", Alt = "TripleMilk", AltTag = "Igual ao papai!" },
	},
}

------------------------------------------------------------------ helpers

-- Estado de amizade de um regular no perfil (Friends[Key])
export type Friend = {
	Hearts: number, -- quartos de coração (0-20)
	Step: number, -- passos do arco já concluídos
	Choices: { [string]: string }, -- passo (texto) -> escolha
	NextDay: number, -- dia de jogo a partir do qual o próximo passo pode acontecer
	Done: boolean, -- arco fechado
}

function Stories.newFriend(): Friend
	return { Hearts = 0, Step = 0, Choices = {}, NextDay = 0, Done = false }
end

function Stories.chose(f: Friend, id: string): boolean
	for _, c in f.Choices do
		if c == id then
			return true
		end
	end
	return false
end

-- Textos de uma lista de falas para as escolhas já feitas
function Stories.resolve(lines: { Line }?, f: Friend, extra: string?): { string }
	local out = {}
	for _, line in lines or {} do
		if type(line) == "string" then
			table.insert(out, line)
		else
			local id = line.If
			local negate = string.sub(id, 1, 1) == "!"
			if negate then
				id = string.sub(id, 2)
			end
			local has = Stories.chose(f, id) or extra == id
			if has ~= negate then
				table.insert(out, line.Text)
			end
		end
	end
	return out
end

function Stories.choice(step: Step, id: string): Choice?
	for _, c in step.Choices or {} do
		if c.Id == id then
			return c
		end
	end
	return nil
end

-- Escolha que decide o desfecho do arco
function Stories.endingChoice(arc: Arc, f: Friend): string?
	return f.Choices[tostring(arc.EndingFrom)]
end

function Stories.ending(arc: Arc, f: Friend): Ending?
	local id = Stories.endingChoice(arc, f)
	return if id then arc.Endings[id] else nil
end

-- Apelido do regular (com 2 corações)
function Stories.nick(arc: Arc?, f: Friend, default: string): string
	if arc and arc.Nicks then
		for _, c in f.Choices do
			if arc.Nicks[c] then
				return arc.Nicks[c]
			end
		end
	end
	return default
end

function Stories.hearts(f: Friend): number
	return f.Hearts // Stories.QuarterPerHeart
end

return Stories
