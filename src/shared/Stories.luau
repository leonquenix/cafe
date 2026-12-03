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

-- Fala: texto simples, condicionada a uma escolha feita antes no arco ("!id" = não escolheu) ou ao arco de
-- outro regular já fechado (Done = Regular.Key)
export type Line = string | { If: string?, Done: string?, Text: string }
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
	Event: boolean?, -- a conversa dispara o evento do desfecho (Ending.Event) no cliente
}
export type Ending = {
	Mural: string?, -- item preso no mural (desenho em client/Art/Sprites)
	Gift: string?, -- decoração de presente (Catalog.Decor, Gift = true), entra com 3 corações
	Alt: string?, -- pedido alternativo depois do arco (1 a cada 4 visitas)
	AltTag: string?, -- etiqueta do balão no pedido alternativo (padrão "Dia de aventura!")
	Secret: string?, -- bebida secreta que entra no livro (aba Segredos)
	Nick: string?, -- apelido novo
	Event: string?, -- evento no cliente na conversa final ("Concert" | "ConcertSlow": show no café)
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

-- Itens do mural que só aparecem na época (prefixo do id -> Stories.Seasons): cartões de Natal e o desenho de
-- Halloween. Natal: regulares com 3+ corações deixam um cartão (Card_<Key>).
Stories.MuralSeasons = { Card_ = "Christmas", Hw_ = "Halloween" } :: { [string]: string }
Stories.CardHearts = 12

function Stories.muralSeason(id: string): string?
	for prefix, season in Stories.MuralSeasons do
		if string.sub(id, 1, #prefix) == prefix then
			return season
		end
	end
	return nil
end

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

------------------------------------------------------------------ Aretyssa

Stories.Arcs.Aretyssa = {
	Key = "Aretyssa",
	Title = "A tela em branco",
	EndingFrom = 1,
	Steps = {
		{
			Title = "A tela em branco",
			Lines = {
				"Desculpa... posso perguntar uma coisa?",
				"Faz um tempo que eu não consigo pintar. Eu sento na frente da tela e... nada.",
				"Nem um rabisquinho. O pincel fica lá, me olhando.",
			},
			Choices = {
				{ Id = "xicaras", Good = true, Text = "Desenha coisas pequenas do dia a dia, tipo a xícara do seu cappuccino." },
				{ Id = "cantinho", Good = true, Text = "Pinta no seu cantinho favorito de casa, sem compromisso de ficar bonito." },
				{ Id = "exposicao", Good = false, Text = "Vai numa exposição bem cheia pra se inspirar!" },
			},
			Reply = { ["*"] = { "Obrigada... vou tentar. Acho." } },
		},
		{
			Title = "Umas quarenta xícaras",
			Lines = {
				{ If = "xicaras", Text = "Olha esse caderno. Acho que eu desenhei umas 40 xícaras." },
				{ If = "xicaras", Text = "Teve xícara feliz, xícara cansada, xícara de segunda-feira... Foi bom." },
				{ If = "cantinho", Text = "Num domingo de chuva eu pintei a janela da sala. De pijama." },
				{ If = "cantinho", Text = "Ficou torta e eu nem liguei. Foi a primeira coisa que eu gostei em meses." },
				{ If = "exposicao", Text = "Eu fui na exposição. Fiquei 3 minutos, não falei com ninguém e voltei pra casa." },
				{ If = "exposicao", Text = "Mas no caminho vi um pôr do sol bonito. Acho que a inspiração tava em casa mesmo." },
				{ Done = "Maduda", Text = "Ah, e eu vi o desenho da Maduda no mural. Ela disse que você ajudou." },
				{ Done = "Maduda", Text = "Me deu vontade de pintar de novo." },
				"Tô pensando em pintar uma coisa maior agora.",
			},
		},
		{
			Title = "Um quadro pro café",
			Final = true,
			Lines = {
				{ If = "!exposicao", Text = "Eu trouxe uma coisa. É o café. Pintei da mesinha do canto." },
				{ If = "!exposicao", Text = "Tem o balcão, as luzinhas... e você, bem pequenininho atrás do balcão." },
				{ If = "exposicao", Text = "Eu trouxe uma coisa. Lembra do pôr do sol do caminho?" },
				{ If = "exposicao", Text = "Pintei ele. Achei que ia ficar bonito na parede daqui." },
				"Pode pendurar? Eu fico com vergonha, mas pode.",
			},
		},
	},
	Endings = {
		xicaras = { Gift = "PaintingCafe" },
		cantinho = { Gift = "PaintingCafe" },
		exposicao = { Gift = "PaintingSunset" },
	},
}

------------------------------------------------------------------ Leonardo

Stories.Arcs.Leonardo = {
	Key = "Leonardo",
	Title = "O sábado em que ele quis fazer tudo",
	EndingFrom = 1,
	Steps = {
		{
			Title = "O sábado",
			Lines = {
				"No sábado eu tenho show à noite e prometi ajudar um amigo na mudança de manhã.",
				"Tem treino de jiu-jitsu e a apresentação da Maduda na escola.",
				"Mas tranquilo, eu dou conta! ...Né?",
			},
			Choices = {
				{ Id = "jiujitsu", Good = true, Text = "Pede ajuda pro pessoal do jiu-jitsu na mudança." },
				{ Id = "videogame", Good = true, Text = "Separa um tempinho só seu antes do show, nem que seja uma partida de videogame." },
				{ Id = "sozinho", Good = false, Text = "Você dá conta, faz tudo sozinho!" },
			},
			Reply = { ["*"] = { "Valeu! Depois eu te conto como foi." } },
		},
		{
			Title = "Como foi o sábado",
			Lines = {
				{ If = "jiujitsu", Text = "A turma do jiu-jitsu apareceu inteira na mudança! Terminamos em 1 hora." },
				{ If = "jiujitsu", Text = "Foi o melhor treino do mês." },
				{ If = "jiujitsu", Text = "Cheguei descansado e cantei com a Maduda na primeira fila." },
				{ If = "videogame", Text = "Antes do show eu joguei meia horinha. Aquele chefe que tava me travando? Caiu." },
				{ If = "videogame", Text = "Zerei um chefe e fiz o melhor show do ano no mesmo dia." },
				{ If = "sozinho", Text = "Fiz tudo sozinho. Cheguei no show quase sem voz." },
				{ If = "sozinho", Text = "Cantei sussurrando e o público achou que era um acústico intimista. Amaram." },
				{ If = "sozinho", Text = "Mas... talvez eu possa pedir ajuda às vezes." },
				"Ei, posso tocar aqui uma noite dessas? Só umas musiquinhas.",
			},
		},
		{
			Title = "Uma noite no café",
			Final = true,
			Event = true,
			Lines = {
				"Trouxe o violão! Hoje a música é por minha conta.",
				"Essa é pra Maduda e pra Aretyssa.",
				{ If = "sozinho", Text = "Vou tocar baixinho, a voz ainda tá voltando." },
				"Obrigado por deixar eu tocar aqui.",
			},
		},
	},
	Endings = {
		jiujitsu = { Gift = "GuitarWall", Event = "Concert" },
		videogame = { Gift = "GuitarWall", Event = "Concert" },
		sozinho = { Mural = "Pick", Event = "ConcertSlow" },
	},
}

------------------------------------------------------------------ Zezo (Halloween)

Stories.Arcs.Zezo = {
	Key = "Zezo",
	Title = "A tatuagem de palhaço",
	Season = "Halloween",
	EndingFrom = 1,
	Steps = {
		{
			Title = "O cliente do palhaço",
			Lines = {
				"Cara... um cliente marcou uma tatuagem de palhaço. Grande. Colorida.",
				"Eu tenho quase dois metros, braço fechado de tatuagem... e medo de palhaço.",
				"O que eu faço?",
			},
			Choices = {
				{ Id = "fofinho", Good = true, Text = "Desenha o palhaço bem fofinho, do seu jeito." },
				{ Id = "colega", Good = true, Text = "Fala a verdade pro cliente e indica um colega." },
				{ Id = "olhos", Good = false, Text = "Tatua de olhos fechados, aí você não vê." },
			},
			Reply = { ["*"] = { "Tá. Respira, Zezo. Respira." } },
		},
		{
			Title = "Depois da tatuagem",
			Lines = {
				{ If = "fofinho", Text = "Desenhei o palhaço com bochecha rosada e chapeuzinho." },
				{ If = "fofinho", Text = "Virou o desenho mais pedido do estúdio. Agora eu tenho medo de sucesso também." },
				{ If = "colega", Text = "Falei a verdade e indiquei um colega. O cliente riu e entendeu." },
				{ If = "colega", Text = "Ele voltou ontem pra fazer uma caveira. Ufa." },
				{ If = "olhos", Text = "Não fechei os olhos. Mas pisquei muito." },
				{ If = "olhos", Text = "Levei 6 horas em vez de 2 e sonhei com palhaço a semana inteira." },
				"Pelo menos o resto do Halloween vai ser tranquilo. ...Né?",
			},
		},
		{
			Title = "Halloween das fantasias",
			Final = true,
			Lines = {
				"Você viu? Entrou um monte de criança fantasiada de palhaço aqui!",
				"Eu me escondi atrás do seu balcão. Por uns dez minutos.",
				"Aí uma delas me deu um pirulito. No fim eu tirei foto com todas.",
				{ If = "!olhos", Text = "Trouxe uma coisa pro seu balcão. É de Halloween, mas é do bem." },
				{ If = "olhos", Text = "Fiz um desenho pra você. Sem palhaço. Juro." },
			},
		},
	},
	Endings = {
		fofinho = { Gift = "SkullCandles" },
		colega = { Gift = "SkullCandles" },
		olhos = { Mural = "Hw_Pumpkin" },
	},
}

------------------------------------------------------------------ Seu Almeida (Natal)

Stories.Arcs.Almeida = {
	Key = "Almeida",
	Title = "O dominó do irmão",
	Season = "Christmas",
	EndingFrom = 1,
	Steps = {
		{
			Title = "O dominó do irmão",
			Lines = {
				"Sabe por que eu jogo dominó sozinho? Rá! Pergunta difícil.",
				"Faz 10 anos que eu não falo com o Bento, meu irmão. Briga por causa de uma partida.",
				"Ele jura que eu escondi uma pedra. Eu não escondi. ...Acho.",
				"O Natal tá chegando e eu fico pensando nisso.",
			},
			Choices = {
				{ Id = "ligar", Good = true, Text = "Liga pra ele. Dez anos é muito tempo." },
				{ Id = "convidar", Good = true, Text = "Convida ele pra tomar um café aqui." },
				{ Id = "esperar", Good = false, Text = "Espera ele ligar primeiro, foi ele que começou." },
			},
			Reply = { ["*"] = { "Hmm. Vou pensar enquanto tomo meu espresso." } },
		},
		{
			Title = "Notícias do Bento",
			Lines = {
				{ If = "ligar", Text = "Liguei. Ficamos mudos uns dez segundos." },
				{ If = "ligar", Text = "Aí ele disse: \"ainda tá com a minha pedra?\". Rimos meia hora." },
				{ If = "convidar", Text = "Mandei o convite. Ele respondeu: \"só se tiver dominó\"." },
				{ If = "convidar", Text = "Tem dominó. Eu levo o meu." },
				{ If = "esperar", Text = "Esperei ele ligar. Não ligou." },
				{ If = "esperar", Text = "Mas minha sobrinha disse que ele perguntou de mim. Já é alguma coisa." },
				"Sabe qual o cúmulo do dominó? Ficar sem par no Natal. Rá!",
			},
		},
		{
			Title = "Natal em dupla",
			Final = true,
			Lines = {
				{ If = "!esperar", Text = "Olha quem veio comigo: o Bento!" },
				{ If = "!esperar", Text = "Ele toma espresso igual a mim. Só que com açúcar, o fraco." },
				{ If = "!esperar", Text = "A gente vai jogar uma partida ali na mesinha. Sem esconder pedra." },
				{ If = "esperar", Text = "Chegou um cartão de Natal pra mim. Assinado só \"B.\"." },
				{ If = "esperar", Text = "Dez anos e o homem economiza até no nome. Rá!" },
				{ If = "esperar", Text = "Vou deixar no seu mural. Fiquei feliz, sabe?" },
				"Trouxe meu dominó antigo pro café. Quem quiser jogar, pode.",
			},
		},
	},
	Endings = {
		ligar = { Gift = "Domino" },
		convidar = { Gift = "Domino" },
		esperar = { Gift = "Domino", Mural = "Card_Bento" },
	},
}

------------------------------------------------------------------ Dona Cida

Stories.Arcs.Cida = {
	Key = "Cida",
	Title = "Oi, netinha!",
	EndingFrom = 1,
	Steps = {
		{
			Title = "Oi, netinha!",
			Lines = {
				"Minha neta foi morar longe e quer fazer \"videochamada\".",
				"Eu nem sei onde fica a chamada nesse telefone. Tem mais botão que máquina de costura.",
				"Como é que eu faço?",
			},
			Choices = {
				{ Id = "vizinho", Good = true, Text = "Pede ajuda pro neto do vizinho." },
				{ Id = "papel", Good = true, Text = "Anota o passo a passo num papel." },
				{ Id = "botoes", Good = false, Text = "Aperta todos os botões até funcionar." },
			},
			Reply = { ["*"] = { "Ai, ai. Vou tentar, viu?" } },
		},
		{
			Title = "A videochamada",
			Lines = {
				{ If = "vizinho", Text = "O neto do vizinho me ensinou! Ganhou um pudim de presente." },
				{ If = "vizinho", Text = "Vi minha netinha de pertinho. Ela tá tão grande!" },
				{ If = "papel", Text = "Anotei tudinho num papel e colei na geladeira." },
				{ If = "papel", Text = "Passo 3: apertar o botão verde. Funcionou! Ela ficou tão feliz de me ver." },
				{ If = "botoes", Text = "Apertei todos os botões. Mandei uma figurinha de gatinho pra família inteira." },
				{ If = "botoes", Text = "E o celular ficou em japonês." },
				{ If = "botoes", Text = "Mas aí a neta ligou pra saber o que tava acontecendo. Conversamos uma hora!" },
				"Tô fazendo uma coisinha de crochê pra você.",
			},
		},
		{
			Title = "Um tapete de crochê",
			Final = true,
			Lines = {
				"Terminei! É um tapetinho de crochê pro café.",
				"Fiz no ritmo das videochamadas. Cada carreira, uma conversa.",
				"Põe debaixo da mesa. Pé quentinho é cliente feliz.",
			},
		},
	},
	Endings = {
		vizinho = { Gift = "CrochetRug" },
		papel = { Gift = "CrochetRug" },
		botoes = { Gift = "CrochetRug" },
	},
}

------------------------------------------------------------------ Titia Bia (Festa Junina)

Stories.Arcs.Bia = {
	Key = "Bia",
	Title = "A quadrilha mais organizada do mundo",
	Season = "Junina",
	EndingFrom = 1,
	Steps = {
		{
			Title = "A quadrilha",
			Lines = {
				"Me escolheram pra organizar a quadrilha da escola. Já fiz planilha, cronograma e mapa de passos.",
				"Só falta o principal: alguém que saiba puxar a dança.",
				"O que você faria?",
			},
			Choices = {
				{ Id = "almeida", Good = true, Text = "Chama o Seu Almeida pra puxar a dança." },
				{ Id = "pares", Good = true, Text = "Deixa as crianças escolherem os pares." },
				{ Id = "ensaio", Good = false, Text = "Ensaia 3 horas por dia, todo dia." },
			},
			Reply = { ["*"] = { "Anotado. Com caneta colorida." } },
		},
		{
			Title = "O ensaio",
			Lines = {
				{ If = "almeida", Text = "O Seu Almeida topou puxar a quadrilha!" },
				{ If = "almeida", Text = "Ele pisa no meu pé a dança toda. Mas conta piada entre um passo e outro e as crianças adoram." },
				{ If = "pares", Text = "Deixei as crianças escolherem os pares. Virou uma bagunça organizada." },
				{ If = "pares", Text = "A Maduda vai ser a noiva! Já ensaiou o \"sim\" umas 40 vezes." },
				{ If = "ensaio", Text = "Ensaiamos 3 horas por dia." },
				{ If = "ensaio", Text = "Ontem as crianças dormiram no meio do \"olha a chuva!\". Todas. Ao mesmo tempo." },
				"A festa é já já. Você vem, né?",
			},
		},
		{
			Title = "Olha a cobra!",
			Final = true,
			Lines = {
				"A quadrilha foi um sucesso! Ninguém caiu. Quase ninguém.",
				{ If = "almeida", Text = "O Seu Almeida até agora não tirou o chapéu de palha." },
				{ If = "pares", Text = "A Maduda disse \"sim\" tão alto que a escola inteira aplaudiu." },
				{ If = "ensaio", Text = "As crianças acordaram bem na hora do \"é mentira!\". No fim deu certo." },
				"Trouxe bandeirinhas pro café e a receita do meu latte junino. Segredo de família!",
			},
		},
	},
	Endings = {
		almeida = { Gift = "BiaFlags", Secret = "LatteJunino", Alt = "LatteJunino", AltTag = "Arraiá!" },
		pares = { Gift = "BiaFlags", Secret = "LatteJunino", Alt = "LatteJunino", AltTag = "Arraiá!" },
		ensaio = { Gift = "BiaFlags", Secret = "LatteJunino", Alt = "LatteJunino", AltTag = "Arraiá!" },
	},
}

------------------------------------------------------------------ Juju

Stories.Arcs.Juju = {
	Key = "Juju",
	Title = "A prova",
	EndingFrom = 1,
	Steps = {
		{
			Title = "A prova",
			Lines = {
				"Tenho prova de cálculo na sexta. A matéria é do tamanho de um prédio.",
				"Eu tô tomando latte de três em três horas.",
				"Me ajuda: como eu sobrevivo?",
			},
			Choices = {
				{ Id = "amigos", Good = true, Text = "Estuda com os amigos, um explica pro outro." },
				{ Id = "dormir", Good = true, Text = "Dorme cedo na véspera, cabeça descansada rende mais." },
				{ Id = "virar", Good = false, Text = "Vira a noite estudando, é só uma vez." },
			},
			Reply = { ["*"] = { "Tá. Anotei no canto do caderno." } },
		},
		{
			Title = "Saiu a nota",
			Lines = {
				{ If = "amigos", Text = "Estudei com a turma. Cada um explicou uma parte." },
				{ If = "amigos", Text = "Tirei 8! E agora a gente tem um grupo de estudo com nome e tudo." },
				{ If = "dormir", Text = "Dormi cedo, acordei inteira e lembrei de tudo na hora." },
				{ If = "dormir", Text = "Tirei 8,5! Quem diria que dormir funciona." },
				{ If = "virar", Text = "Virei a noite. Cochilei na prova. Acordei com a professora me cutucando." },
				{ If = "virar", Text = "Passei de raspão. Juro que nunca mais." },
				"Semestre que vem tem mais. Mas agora eu sei o caminho.",
			},
		},
		{
			Title = "Fim de semestre",
			Final = true,
			Lines = {
				"Terminei o semestre!",
				"Eu ia doar meus livros, mas pensei: o café precisa de leitura.",
				"Deixei uma pilha ali do lado da estante. Pode pegar emprestado, só não pode sublinhar.",
			},
		},
	},
	Endings = {
		amigos = { Gift = "BookPile" },
		dormir = { Gift = "BookPile" },
		virar = { Gift = "BookPile" },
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

-- Textos de uma lista de falas para as escolhas já feitas (done = arcos fechados, por Regular.Key)
function Stories.resolve(lines: { Line }?, f: Friend, extra: string?, done: { [string]: boolean }?): { string }
	local out = {}
	for _, line in lines or {} do
		if type(line) == "string" then
			table.insert(out, line)
		elseif line.Done then
			if done and done[line.Done] then
				table.insert(out, line.Text)
			end
		elseif line.If then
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
