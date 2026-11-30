return {
	Name = "weeklyComplete",
	Aliases = { "metas" },
	Description = "Completa as metas da semana atual (para testar o resgate do prêmio).",
	Group = "CafeAdmin",
	Args = {
		{
			Type = "player",
			Name = "jogador",
			Description = "Quem recebe (padrão: você)",
			Optional = true,
		},
	},
}
