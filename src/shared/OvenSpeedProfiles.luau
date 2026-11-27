--!strict
-- Perfis de aceleração do ponteiro do forno (Client.UI.PastryPopup).
-- O ponteiro começa na velocidade base do quitute (1 / BakeTime por segundo, multiplicador 1.0)
-- e vai acelerando enquanto corre pela barra. Cada perfil é uma curva multiplier(p), onde p é a
-- posição do ponteiro na barra (0 = começo, 1 = queimou). O forno integra a posição frame a frame
-- (p += dt * multiplier(p) / BakeTime), então trocar de velocidade nunca faz o ponteiro pular.
-- Todas as curvas partem de 1.0 e não passam de MAX_MULTIPLIER, pra continuar justo no celular.
-- A cada fornada o ponteiro volta pro começo e a curva recomeça de 1.0.

local OvenSpeedProfiles = {}

export type Profile = {
	Id: string,
	Name: string, -- nome pra exibir
	Description: string,
	multiplier: (p: number) -> number,
}

OvenSpeedProfiles.MAX_MULTIPLIER = 2.0

local function clamp01(x: number): number
	return math.clamp(x, 0, 1)
end

-- passo suave de a até b (0 antes de a, 1 depois de b)
local function smoothstep(a: number, b: number, x: number): number
	local t = clamp01((x - a) / (b - a))
	return t * t * (3 - 2 * t)
end

local profiles: { [string]: Profile } = {
	-- 1) acelera sempre no mesmo ritmo, do começo ao fim
	Linear = {
		Id = "Linear",
		Name = "Constante",
		Description = "Acelera aos poucos, sempre no mesmo ritmo",
		multiplier = function(p)
			return 1 + 0.8 * p -- 1.0 -> 1.8
		end,
	},
	-- 2) quase igual no começo e dispara perto do fim (a zona verde ainda é tranquila, o queimado chega rápido)
	LateRamp = {
		Id = "LateRamp",
		Name = "Arrancada final",
		Description = "Calmo no começo, dispara perto do fim",
		multiplier = function(p)
			return 1 + 1.0 * p * p * p -- 1.0 -> 2.0
		end,
	},
	-- 3) sobe em degraus: a cada quarto da barra dá um salto de velocidade (transição curtinha, sem tranco)
	Steps = {
		Id = "Steps",
		Name = "Degraus",
		Description = "Ganha velocidade em saltos a cada trecho da barra",
		multiplier = function(p)
			local m = 1
			for _, edge in { 0.25, 0.5, 0.75 } do
				m += 0.25 * smoothstep(edge - 0.02, edge + 0.02, p)
			end
			return m -- 1.0 -> 1.25 -> 1.5 -> 1.75
		end,
	},
	-- 4) surto: acelera rápido logo no começo e depois estabiliza
	Surge = {
		Id = "Surge",
		Name = "Surto",
		Description = "Dá um tranco logo no começo e depois estabiliza",
		multiplier = function(p)
			return 1 + 0.65 * (1 - math.exp(-6 * p)) -- ~1.55 na metade, ~1.65 no fim
		end,
	},
	-- 5) ondas: acelera e desacelera, mas a tendência é sempre subir
	Waves = {
		Id = "Waves",
		Name = "Ondas",
		Description = "Acelera e desacelera em ondas, cada vez mais rápido",
		multiplier = function(p)
			local s = math.sin(p * 2 * math.pi) -- duas ondas ao longo da barra
			return 1 + 0.6 * p + 0.35 * s * s -- nunca abaixo de 1.0, ~1.6 no fim
		end,
	},
}
OvenSpeedProfiles.Profiles = profiles

OvenSpeedProfiles.Order = { "Linear", "LateRamp", "Steps", "Surge", "Waves" }

-- Cada quitute tem um perfil: 3 por perfil, misturando um do começo, um do meio e um do fim do
-- cardápio (os do fim já assam mais rápido, então cada perfil aparece em várias dificuldades).
OvenSpeedProfiles.ByPastry = {
	Cookie = "Linear",
	StrawberryTart = "Linear",
	Croissant = "Linear",

	Brownie = "LateRamp",
	Madeleines = "LateRamp",
	Strudel = "LateRamp",

	Cupcake = "Steps",
	Esfirra = "Steps",
	PaoDeQueijo = "Steps",

	Beliscao = "Surge",
	Empada = "Surge",
	Rocambole = "Surge",

	CornCake = "Waves",
	Pudim = "Waves",
	CarrotCake = "Waves",
} :: { [string]: string }

local DEFAULT = "Linear"

function OvenSpeedProfiles.forPastry(pastryId: string): Profile
	return profiles[OvenSpeedProfiles.ByPastry[pastryId] or DEFAULT] or profiles[DEFAULT]
end

-- multiplicador de velocidade do quitute na posição p da barra (sempre entre 1.0 e o teto)
function OvenSpeedProfiles.multiplier(pastryId: string, p: number): number
	local m = OvenSpeedProfiles.forPastry(pastryId).multiplier(clamp01(p))
	return math.clamp(m, 1, OvenSpeedProfiles.MAX_MULTIPLIER)
end

return OvenSpeedProfiles
