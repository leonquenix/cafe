return {
	Name = "storySkip",
	Aliases = { "pularDias" },
	Description = "Adianta os dias de todos os arcos de história e libera outra conversa hoje (para testar).",
	Group = "CafeAdmin",
	Args = {
		{
			Type = "integer",
			Name = "dias",
			Description = "Quantos dias de jogo adiantar (padrão: 14)",
			Optional = true,
		},
		{
			Type = "player",
			Name = "jogador",
			Description = "Quem recebe (padrão: você)",
			Optional = true,
		},
	},
}
