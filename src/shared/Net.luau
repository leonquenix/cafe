-- Pacotes de rede (ByteNet). Precisa ser requerido tanto no servidor quanto no cliente.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ByteNet = require(ReplicatedStorage.Packages.ByteNet)

return ByteNet.defineNamespace("Cafe", function()
	return {
		-- cliente -> servidor: o cliente N do plano do dia chegou no balcão
		RequestOrder = ByteNet.definePacket({
			value = ByteNet.uint16,
		}),
		-- cliente -> servidor: entrar/sair do modo andar (só fora do expediente)
		WalkMode = ByteNet.definePacket({
			value = ByteNet.bool,
		}),
		-- cliente -> servidor: pausar/retomar o expediente (livro de receitas aberto); o relógio do pedido para
		Pause = ByteNet.definePacket({
			value = ByteNet.bool,
		}),
		-- cliente -> servidor: resgatar o próximo marco de conquista de uma bebida ou de um doce (id da receita)
		ClaimMastery = ByteNet.definePacket({
			value = ByteNet.string,
		}),
		-- servidor -> cliente: pedido gerado
		OrderAssigned = ByteNet.definePacket({
			value = ByteNet.struct({
				orderId = ByteNet.uint16,
				customerId = ByteNet.uint16,
				drink = ByteNet.string,
				modifier = ByteNet.string, -- "" = nenhum
				pastry = ByteNet.string, -- "" = nenhum
				tag = ByteNet.string, -- etiqueta do balão de regular ("O de sempre!", "Dia de aventura!"; "" = nenhuma)
				name = ByteNet.string, -- nome/apelido do regular amigo no balão ("" = ainda não conhece)
				talk = ByteNet.bool, -- regular quer conversar depois de ser servido (balãozinho de fala)
			}),
		}),
		-- servidor -> cliente: conversa de história com um regular (shared/Stories). Com choices, o cliente mostra os
		-- botões e responde com StoryChoice; reply = continuação da mesma conversa (depois da escolha)
		StoryBeat = ByteNet.definePacket({
			value = ByteNet.struct({
				customerId = ByteNet.uint16,
				regular = ByteNet.uint8, -- índice em Characters.Regulars
				title = ByteNet.string,
				lines = ByteNet.array(ByteNet.string),
				choices = ByteNet.array(ByteNet.struct({ id = ByteNet.string, text = ByteNet.string })),
				reply = ByteNet.bool,
				hearts = ByteNet.uint8, -- quartos de coração depois da conversa
				event = ByteNet.string, -- evento no cliente ao fim da conversa ("Concert" | "ConcertSlow"; "" = nenhum)
			}),
		}),
		-- cliente -> servidor: conselho escolhido na conversa (o servidor valida contra o passo atual)
		StoryChoice = ByteNet.definePacket({
			value = ByteNet.struct({
				customerId = ByteNet.uint16,
				choice = ByteNet.string,
			}),
		}),
		-- cliente -> servidor: entregar o pedido
		SubmitDrink = ByteNet.definePacket({
			value = ByteNet.struct({
				orderId = ByteNet.uint16,
				ingredients = ByteNet.array(ByteNet.string),
				mixed = ByteNet.bool, -- mistura completa
				stirred = ByteNet.bool, -- mexeu pelo menos um pouco
			}),
		}),
		-- cliente -> servidor: pop-up do forno terminou (Catalog.PastryQuality); a bebida começa a contar daqui
		PastryDone = ByteNet.definePacket({
			value = ByteNet.struct({
				orderId = ByteNet.uint16,
				quality = ByteNet.uint8,
				pastry = ByteNet.string, -- quitute que o jogador escolheu e assou ("" = fechou no X)
			}),
		}),
		-- servidor -> cliente: resultado da entrega
		OrderResult = ByteNet.definePacket({
			value = ByteNet.struct({
				orderId = ByteNet.uint16,
				success = ByteNet.bool, -- false = servido errado (o cliente leva, mas não paga)
				problem = ByteNet.string, -- o que estava errado (ver Recipes.orderProblem); com success: "NoPastry" | "RawPastry" | "BurntPastry"; sem success também "WrongPastry"
				earned = ByteNet.uint16,
				tip = ByteNet.uint16,
				tier = ByteNet.uint8,
			}),
		}),
		-- cliente -> servidor: 0 = pedir estado, 1 = começar o dia
		StartDay = ByteNet.definePacket({
			value = ByteNet.uint8,
		}),
		-- cliente -> servidor: comprar item da loja (id do catálogo)
		Buy = ByteNet.definePacket({
			value = ByteNet.string,
		}),
		-- cliente -> servidor: estação do rádio (1-6) e volume (0-100), salvos no perfil
		SetRadio = ByteNet.definePacket({
			value = ByteNet.struct({
				track = ByteNet.uint8,
				volume = ByteNet.uint8,
			}),
		}),
		-- cliente -> servidor: pelagem do gatinho da vitrine (Catalog.CatColors), salva no perfil
		SetCatColor = ByteNet.definePacket({
			value = ByteNet.string,
		}),
		-- cliente -> servidor: tema da fachada em uso (Catalog.Themes; precisa ter comprado), salvo no perfil
		SetTheme = ByteNet.definePacket({
			value = ByteNet.string,
		}),
		-- cliente -> servidor: cor das paredes de dentro (Catalog.WallColors; precisa do kit de tintas), salva no perfil
		SetWallColor = ByteNet.definePacket({
			value = ByteNet.string,
		}),
		-- cliente -> servidor: liga/desliga uma decoração já comprada (Catalog.Decor), salvo no perfil
		SetDecorShown = ByteNet.definePacket({
			value = ByteNet.struct({
				id = ByteNet.string,
				shown = ByteNet.bool,
			}),
		}),
		-- cliente -> servidor: cardápio do dia
		SetMenu = ByteNet.definePacket({
			value = ByteNet.array(ByteNet.string),
		}),
		-- servidor -> cliente: quem vai aparecer hoje (em ordem)
		DayPlan = ByteNet.definePacket({
			value = ByteNet.array(ByteNet.struct({
				kind = ByteNet.uint8,
				regular = ByteNet.uint8, -- índice em Characters.Regulars (visual fixo), 0 = nenhum
			})),
		}),
		-- servidor -> cliente: estado atual do jogador
		PlayerState = ByteNet.definePacket({
			value = ByteNet.struct({
				money = ByteNet.uint32,
				level = ByteNet.uint8,
				xp = ByteNet.uint32,
				day = ByteNet.uint16,
				served = ByteNet.uint8, -- clientes atendidos hoje (certos + errados)
				perDay = ByteNet.uint8,
				dayActive = ByteNet.bool,
				cozy = ByteNet.uint8,
				upgrades = ByteNet.array(ByteNet.struct({ id = ByteNet.string, level = ByteNet.uint8 })),
				owned = ByteNet.array(ByteNet.string), -- doces e decoração comprados
				hidden = ByteNet.array(ByteNet.string), -- decorações compradas que estão desligadas
				menu = ByteNet.array(ByteNet.string),
				stats = ByteNet.array(ByteNet.struct({ drink = ByteNet.string, count = ByteNet.uint16 })),
				pastryStats = ByteNet.array(ByteNet.struct({ drink = ByteNet.string, count = ByteNet.uint16 })), -- doces servidos (drink = id do doce)
				claims = ByteNet.array(ByteNet.struct({ id = ByteNet.string, count = ByteNet.uint8 })), -- marcos de conquista resgatados por receita
				mastered = ByteNet.array(ByteNet.string), -- bebidas dominadas (+10%)
				catColor = ByteNet.string, -- pelagem do gatinho da vitrine
				themes = ByteNet.array(ByteNet.string), -- temas da fachada comprados
				theme = ByteNet.string, -- tema da fachada em uso
				wallPaint = ByteNet.bool, -- comprou o kit de tintas
				wallColor = ByteNet.string, -- cor das paredes de dentro
				introSeen = ByteNet.bool, -- já viu a fala da vovó do primeiro dia
				pastryTutorialDue = ByteNet.bool, -- o próximo dia começa com o tutorial do forno
				-- amizade com os regulares (shared/Stories): quartos de coração, passos feitos, escolhas, arco fechado
				friends = ByteNet.array(ByteNet.struct({
					regular = ByteNet.uint8,
					hearts = ByteNet.uint8,
					step = ByteNet.uint8,
					done = ByteNet.bool,
					choices = ByteNet.array(ByteNet.string),
				})),
				mural = ByteNet.array(ByteNet.string), -- itens presos no mural de cortiça (em ordem)
				secrets = ByteNet.array(ByteNet.string), -- bebidas secretas ensinadas (aba Segredos do livro)
			}),
		}),
		-- cliente -> servidor: resgatar o prêmio das metas semanais (as 3 metas completas; o valor é ignorado)
		ClaimWeekly = ByteNet.definePacket({
			value = ByteNet.bool,
		}),
		-- servidor -> cliente: metas da semana (shared/WeeklyGoals), progresso e prêmios exclusivos ganhos
		WeeklyState = ByteNet.definePacket({
			value = ByteNet.struct({
				week = ByteNet.uint16, -- número da semana (segunda 00:00 UTC)
				secondsLeft = ByteNet.uint32, -- até a próxima semana
				goals = ByteNet.array(ByteNet.struct({
					kind = ByteNet.string,
					item = ByteNet.string, -- bebida/quitute da meta ("" = nenhum)
					target = ByteNet.uint16,
					progress = ByteNet.uint16,
				})),
				claimed = ByteNet.bool, -- prêmio desta semana já resgatado
				nextReward = ByteNet.string, -- prêmio do próximo resgate ("" = já tem todos: só o carimbo)
				rewards = ByteNet.array(ByteNet.string), -- prêmios exclusivos já ganhos
				stamps = ByteNet.uint16, -- semanas completas
			}),
		}),
		-- servidor -> cliente: resumo do dia que acabou
		DayEnded = ByteNet.definePacket({
			value = ByteNet.struct({
				day = ByteNet.uint16,
				earned = ByteNet.uint32,
				tips = ByteNet.uint32,
				wrong = ByteNet.uint8, -- pedidos servidos errado
				orders = ByteNet.array(ByteNet.struct({
					drink = ByteNet.string,
					tier = ByteNet.uint8,
					earned = ByteNet.uint16,
					kind = ByteNet.uint8,
					wrong = ByteNet.bool,
					problem = ByteNet.string,
					pastry = ByteNet.string, -- "" = pedido sem doce
					pastryOk = ByteNet.bool,
				})),
				xpGained = ByteNet.uint32,
				levelBefore = ByteNet.uint8,
				xpBefore = ByteNet.uint32,
				levelAfter = ByteNet.uint8,
				xpAfter = ByteNet.uint32,
				friendsUp = ByteNet.array(ByteNet.uint8), -- regulares que ganharam um coração inteiro hoje
			}),
		}),
	}
end)
