return {
	Name = "storyStep",
	Aliases = { "historia" },
	Description = "Pula o arco de um regular para um passo (1 = começo; depois do último = arco fechado), com corações e escolhas (para testar).",
	Group = "CafeAdmin",
	Args = {
		{
			Type = "string",
			Name = "regular",
			Description = "Chave do regular (Maduda, Aretyssa, Leonardo, Zezo, Almeida, Cida, Bia, Juju)",
		},
		{
			Type = "integer",
			Name = "passo",
			Description = "Passo do arco que acontece no próximo dia",
		},
		{
			Type = "integer",
			Name = "coracoes",
			Description = "Corações mínimos (padrão: 1)",
			Optional = true,
		},
		{
			Type = "string",
			Name = "escolhas",
			Description = "Escolhas dos passos anteriores, separadas por vírgula (ex.: dino,canela)",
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
