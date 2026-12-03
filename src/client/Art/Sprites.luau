--!strict
-- Sprites pixel-art desenhados como grids de caracteres.
-- Cada caractere mapeia para uma cor da paleta do sprite; "." é transparente.

export type Sprite = {
	Rows: { string },
	Palette: { [string]: Color3 },
}

local rgb = Color3.fromRGB
local OUTLINE = rgb(58, 36, 30)

local Sprites = {}

Sprites.Coffee = {
	Rows = {
		"...oooooooooo...",
		"...offffffffo...",
		"...oooooooooo...",
		"..oKKKKKKKKKko..",
		"..oKKKKKKKKKko..",
		"..oKKKoooKKKko..",
		"..oKKobbBoKKko..",
		"..oKobbbBBoKko..",
		"..oKobbobBoKko..",
		"..oKobbobBoKko..",
		"..oKKobobBoKko..",
		"..oKKKoooKKKko..",
		"..oKKKKKKKKKko..",
		"..oKKKKKKKKKko..",
		"..okkkkkkkkkko..",
		"...oooooooooo...",
	},
	Palette = {
		o = OUTLINE,
		f = rgb(214, 170, 120),
		K = rgb(196, 148, 98),
		k = rgb(160, 114, 72),
		b = rgb(92, 52, 34),
		B = rgb(128, 76, 46),
	},
} :: Sprite

Sprites.Milk = {
	Rows = {
		".....oooooo.....",
		"....oBBBBBBo....",
		"...oBBBBBBBBo...",
		"..oooooooooooo..",
		"..oWWWWWWWWWwo..",
		"..oWWWWWWWWWwo..",
		"..oBBBBBBBBBbo..",
		"..oBWWBWWBWWbo..",
		"..oBBBBBBBBBbo..",
		"..oWWWWWWWWWwo..",
		"..oWWWbbbWWWwo..",
		"..oWWbWWWbWWwo..",
		"..oWWWbbbWWWwo..",
		"..oWWWWWWWWWwo..",
		"..owwwwwwwwwwo..",
		"..oooooooooooo..",
	},
	Palette = {
		o = OUTLINE,
		W = rgb(252, 248, 238),
		w = rgb(214, 208, 196),
		B = rgb(120, 170, 220),
		b = rgb(80, 126, 180),
	},
} :: Sprite

Sprites.Chocolate = {
	Rows = {
		"................",
		"..oooooooooooo..",
		"..ohCChCChCCco..",
		"..oCCcCCcCCcco..",
		"..occcccccccco..",
		"..ohCChCChCCco..",
		"..oCCcCCcCCcco..",
		"..occcccccccco..",
		"..oRRRRRRRRRro..",
		"..oRYYYYYYYYro..",
		"..oRRRRRRRRRro..",
		"..oRRRRRRRRRro..",
		"..orrrrrrrrrro..",
		"..oooooooooooo..",
		"................",
		"................",
	},
	Palette = {
		o = OUTLINE,
		C = rgb(124, 70, 44),
		c = rgb(90, 48, 30),
		h = rgb(160, 100, 66),
		R = rgb(214, 80, 76),
		r = rgb(166, 52, 56),
		Y = rgb(246, 202, 96),
	},
} :: Sprite

Sprites.Caramel = {
	Rows = {
		".......oo.......",
		"....ooooo.......",
		".......oo.......",
		"......oPPo......",
		"......oPPo......",
		".....oooooo.....",
		"......oAAo......",
		".....oAAAAo.....",
		"....oAHAAAao....",
		"...oAHAAAAAao...",
		"...oLLLLLLLLo...",
		"...oLaaaaaaLo...",
		"...oLLLLLLLLo...",
		"...oAHAAAAAao...",
		"...oaaaaaaaao...",
		"....oooooooo....",
	},
	Palette = {
		o = OUTLINE,
		P = rgb(70, 60, 60),
		A = rgb(222, 150, 60),
		a = rgb(176, 104, 36),
		H = rgb(255, 214, 150),
		L = rgb(250, 238, 214),
	},
} :: Sprite

Sprites.Matcha = {
	Rows = {
		"................",
		"....oooooooo....",
		"...ollllllllo...",
		"...osssssssso...",
		"...oooooooooo...",
		"...oGGGGGGGgo...",
		"...oGGGGGGGgo...",
		"...oMMMMMMMmo...",
		"...oMMMFFMMmo...",
		"...oMMFFfMMmo...",
		"...oMMFfMMMmo...",
		"...oMfMMMMMmo...",
		"...oMMMMMMMmo...",
		"...oGGGGGGGgo...",
		"...oggggggggo...",
		"...oooooooooo...",
	},
	Palette = {
		o = OUTLINE,
		l = rgb(226, 226, 222),
		s = rgb(172, 172, 170),
		G = rgb(112, 160, 84),
		g = rgb(78, 122, 60),
		M = rgb(238, 232, 206),
		m = rgb(206, 198, 170),
		F = rgb(104, 168, 72),
		f = rgb(64, 118, 48),
	},
} :: Sprite

Sprites.Heart = {
	Rows = {
		".oo...oo.",
		"oRRo.oRRo",
		"oRWRoRRRo",
		"oRRRRRRRo",
		".oRRRRRo.",
		"..oRRRo..",
		"...oRo...",
		"....o....",
	},
	Palette = {
		o = rgb(120, 40, 50),
		R = rgb(240, 96, 110),
		W = rgb(255, 214, 220),
	},
} :: Sprite

Sprites.Star = {
	Rows = {
		"....o....",
		"...oYo...",
		"ooooYoooo",
		"oYYYYYYYo",
		".oYYWYYo.",
		"..oYYYo..",
		".oYYoYYo.",
		".oYo.oYo.",
		".oo...oo.",
	},
	Palette = {
		o = rgb(196, 136, 40),
		Y = rgb(255, 210, 90),
		W = rgb(255, 245, 210),
	},
} :: Sprite

Sprites.Trash = {
	Rows = {
		"....oooo....",
		"..oooooooo..",
		".oLLLLLLLLo.",
		".oooooooooo.",
		"..oBBBBBBo..",
		"..oBbBbBbo..",
		"..oBbBbBbo..",
		"..oBbBbBbo..",
		"..oBbBbBbo..",
		"..oBBBBBBo..",
		"...oooooo...",
	},
	Palette = {
		o = OUTLINE,
		L = rgb(200, 196, 190),
		B = rgb(170, 166, 160),
		b = rgb(130, 126, 122),
	},
} :: Sprite

Sprites.Spoon = {
	Rows = {
		"..o..",
		".oSo.",
		".oSo.",
		".oSo.",
		".oSo.",
		".oSo.",
		".oSo.",
		".oSo.",
		".oSo.",
		".oSo.",
		".oSo.",
		"oSSSo",
		"oSSSo",
		"oSSSo",
		".ooo.",
	},
	Palette = {
		o = rgb(90, 90, 100),
		S = rgb(214, 218, 226),
	},
} :: Sprite

Sprites.Cream = {
	Rows = {
		"......ooo.......",
		"......oNo.......",
		".....ooooo......",
		"....oPPPPPo.....",
		"....oPPPPpo.....",
		"...ooooooooo....",
		"...oBBBBBBbo....",
		"...oWWWWWWwo....",
		"...oWPPWPPwo....",
		"...oWWWWWWwo....",
		"...oWWPPWWwo....",
		"...oWWWWWWwo....",
		"...oBBBBBBbo....",
		"...oBBBBBBbo....",
		"...obbbbbbbo....",
		"...ooooooooo....",
	},
	Palette = {
		o = OUTLINE,
		N = rgb(230, 230, 236),
		P = rgb(240, 150, 170),
		p = rgb(206, 110, 134),
		B = rgb(150, 196, 226),
		b = rgb(106, 150, 190),
		W = rgb(252, 248, 240),
		w = rgb(216, 210, 200),
	},
} :: Sprite

Sprites.Cinnamon = {
	Rows = {
		"................",
		"....oo.oo.oo....",
		"...oCCoCCoCCo...",
		"...oCcoCcoCco...",
		"...oCcoCcoCco...",
		"...oCcoCcoCco...",
		"..oRRRRRRRRRRo..",
		"..orrrrrrrrrro..",
		"...oCcoCcoCco...",
		"...oCcoCcoCco...",
		"...oCcoCcoCco...",
		"...oCcoCcoCco...",
		"...oCcoCcoCco...",
		"...oCCoCCoCCo...",
		"....oo.oo.oo....",
		"................",
	},
	Palette = {
		o = OUTLINE,
		C = rgb(184, 108, 58),
		c = rgb(136, 74, 38),
		R = rgb(214, 80, 76),
		r = rgb(166, 52, 56),
	},
} :: Sprite

-- bandeja de especiarias (Recipes.TrayOrder) e o botão que abre a bandeja
Sprites.Vanilla = {
	Rows = {
		"......oooo......",
		".....oKKKKo.....",
		"......oooo......",
		"......oGGo......",
		"......oGGo......",
		".....oGGGGo.....",
		"....oVVVVVVo....",
		"...oVVPVVPVVo...",
		"...oVVPVVPVvo...",
		"...oLLLLLLLLo...",
		"...oLFFLLLLLo...",
		"...oLFYLLLLLo...",
		"...oLLLLLLLLo...",
		"...oVVPVVPVvo...",
		"...ovvvvvvvvo...",
		"....oooooooo....",
	},
	Palette = {
		o = OUTLINE,
		K = rgb(176, 128, 84),
		G = rgb(214, 232, 236),
		V = rgb(244, 222, 170),
		v = rgb(212, 184, 128),
		P = rgb(92, 56, 34),
		L = rgb(250, 238, 214),
		F = rgb(250, 214, 96),
		Y = rgb(130, 170, 80),
	},
} :: Sprite

Sprites.Honey = {
	Rows = {
		"................",
		"...oooooooooo...",
		"..oRWRWRWRWRWo..",
		"..oWRWRWRWRWRo..",
		"...oooooooooo...",
		"....oHHHHHHo....",
		"...oHHhHHHHHo...",
		"..oHHhHHHHHHHo..",
		"..oHhHLLLLHHHo..",
		"..oHhLLBBLLHHo..",
		"..oHhLLLLLLHHo..",
		"..oHhHLLLLHHao..",
		"..oHHHHHHHHHao..",
		"...oaaaaaaaao...",
		"....oooooooo....",
		"................",
	},
	Palette = {
		o = OUTLINE,
		R = rgb(214, 80, 76),
		W = rgb(250, 238, 214),
		H = rgb(240, 170, 40),
		h = rgb(255, 216, 110),
		a = rgb(196, 120, 24),
		L = rgb(250, 238, 214),
		B = rgb(90, 60, 30),
	},
} :: Sprite

Sprites.Hazelnut = {
	Rows = {
		"................",
		".......oo.......",
		"......oNNo......",
		".....oNHNNo.....",
		"....oNHNNNNo....",
		"...oNHNNNNNNo...",
		"...oNHNNNNNno...",
		"..oNHNNNNNNNno..",
		"..oNNNNNNNNNno..",
		"..oNNNNNNNNnno..",
		"..oCcCcCcCcCco..",
		"..oCCCCCCCCCCo..",
		"...oCcCcCcCco...",
		"....oCCCCCCo....",
		".....oooooo.....",
		"................",
	},
	Palette = {
		o = OUTLINE,
		N = rgb(168, 104, 56),
		H = rgb(214, 154, 98),
		n = rgb(126, 72, 36),
		C = rgb(232, 206, 160),
		c = rgb(204, 172, 120),
	},
} :: Sprite

Sprites.PumpkinSyrup = {
	Rows = {
		".......oo.......",
		"....ooooo.......",
		".......oo.......",
		"......oPPo......",
		"......oPPo......",
		".....oooooo.....",
		"......oAAo......",
		".....oAAAAo.....",
		"....oAHAAAao....",
		"...oAHAAAAAao...",
		"...oLLLgLLLLo...",
		"...oLKKKKKLLo...",
		"...oLKkKkKLLo...",
		"...oAHAAAAAao...",
		"...oaaaaaaaao...",
		"....oooooooo....",
	},
	Palette = {
		o = OUTLINE,
		P = rgb(70, 60, 60),
		A = rgb(234, 128, 40),
		a = rgb(186, 86, 24),
		H = rgb(255, 190, 110),
		L = rgb(250, 238, 214),
		g = rgb(96, 140, 60),
		K = rgb(240, 132, 34),
		k = rgb(190, 90, 22),
	},
} :: Sprite

Sprites.EggYolk = {
	Rows = {
		"................",
		"......oooo......",
		".....oYYYYo.....",
		"....oYyyYYYo....",
		"....oYyYYYYo....",
		"....oYYYYYdo....",
		".....oYYddo.....",
		"..oo..oooo..oo..",
		"..oWo.oWWo.oWo..",
		"..oWWooWWooWWo..",
		"..oWWWWWWWWWWo..",
		"..oWWWWWWWWWso..",
		"...oWWWWWWWso...",
		"....oWWWWWso....",
		".....oooooo.....",
		"................",
	},
	Palette = {
		o = OUTLINE,
		Y = rgb(250, 190, 40),
		y = rgb(255, 232, 140),
		d = rgb(222, 150, 24),
		W = rgb(252, 244, 226),
		s = rgb(220, 200, 170),
	},
} :: Sprite

Sprites.SpiceTray = {
	Rows = {
		"................",
		"................",
		"................",
		"..oo...oo...oo..",
		".oRRo.oYYo.oGGo.",
		".oooo.oooo.oooo.",
		".oJJo.oJJo.oJJo.",
		".oJjo.oJjo.oJjo.",
		".oJjo.oJjo.oJjo.",
		".oooo.oooo.oooo.",
		"oooooooooooooooo",
		"oTTTTTTTTTTTTTTo",
		"oTttttttttttttTo",
		".oTTTTTTTTTTTTo.",
		"..oooooooooooo..",
		"................",
	},
	Palette = {
		o = OUTLINE,
		R = rgb(214, 80, 76),
		Y = rgb(240, 176, 48),
		G = rgb(128, 170, 78),
		J = rgb(244, 226, 190),
		j = rgb(206, 174, 124),
		T = rgb(196, 140, 86),
		t = rgb(150, 100, 60),
	},
} :: Sprite

Sprites.Coin = {
	Rows = {
		"..oooooo..",
		".oYYYYYYo.",
		"oYWYYYYYyo",
		"oYYYyyYYyo",
		"oYYYyYYYyo",
		"oYYYyYYYyo",
		"oYYYyyYYyo",
		"oYYYYYYyyo",
		".oyyyyyyo.",
		"..oooooo..",
	},
	Palette = {
		o = rgb(150, 96, 30),
		Y = rgb(250, 200, 70),
		y = rgb(214, 150, 40),
		W = rgb(255, 244, 200),
	},
} :: Sprite

Sprites.Lock = {
	Rows = {
		"...oooo...",
		"..o....o..",
		"..o....o..",
		"..o....o..",
		"oooooooooo",
		"oGGGGGGGGo",
		"oGGGooGGGo",
		"oGGGooGGGo",
		"oGGGGoGGGo",
		"oGGGGGGGGo",
		"oggggggggo",
		"oooooooooo",
	},
	Palette = {
		o = OUTLINE,
		G = rgb(214, 210, 200),
		g = rgb(160, 154, 146),
	},
} :: Sprite

Sprites.Moon = {
	Rows = {
		"..oooo...",
		".oMMo....",
		"oMMo.....",
		"oMMo.....",
		"oMMo.....",
		"oMMMo....",
		".oMMMooo.",
		"..oMMMMo.",
		"...oooo..",
	},
	Palette = {
		o = rgb(90, 80, 120),
		M = rgb(250, 236, 170),
	},
} :: Sprite

Sprites.Sun = {
	Rows = {
		"....Y....",
		".Y.....Y.",
		"...ooo...",
		"..oSSSo..",
		"YYoSSSoYY",
		"..oSSSo..",
		"...ooo...",
		".Y.....Y.",
		"....Y....",
	},
	Palette = {
		o = rgb(230, 140, 60),
		S = rgb(255, 214, 110),
		Y = rgb(255, 190, 90),
	},
} :: Sprite

Sprites.StarOff = {
	Rows = Sprites.Star.Rows,
	Palette = {
		o = rgb(150, 136, 120),
		Y = rgb(206, 194, 180),
		W = rgb(220, 210, 196),
	},
} :: Sprite

Sprites.Cookie = {
	Rows = {
		"...oooooo...",
		"..oCCCCCCo..",
		".oCCcCCCCCo.",
		".oCCCCCcCCo.",
		"oCcCCCCCCCCo",
		"oCCCCcCCCCCo",
		"oCCCCCCCcCCo",
		"oCCcCCCCCCCo",
		".oCCCCCcCCo.",
		".oCCCCCCCCo.",
		"..oCCCCCCo..",
		"...oooooo...",
	},
	Palette = { o = OUTLINE, C = rgb(222, 170, 104), c = rgb(96, 56, 36) },
} :: Sprite

Sprites.Croissant = {
	Rows = {
		"....oooo....",
		"..ooCCCCoo..",
		".oCCcCCcCCo.",
		"oCCcCCCCcCCo",
		"oCcCCCCCCcCo",
		"oCCo....oCCo",
		".oo......oo.",
	},
	Palette = { o = OUTLINE, C = rgb(232, 170, 84), c = rgb(186, 116, 48) },
} :: Sprite

Sprites.Cupcake = {
	Rows = {
		".....oo.....",
		"....oRRo....",
		"..oooooooo..",
		".oPPPPPPPPo.",
		"oPPWPPPPPPPo",
		"oPPPPPPWPPPo",
		"oooooooooooo",
		".oBbBbBbBbo.",
		".oBbBbBbBbo.",
		"..oBbBbBbo..",
		"..oBbBbBbo..",
		"...oooooo...",
	},
	Palette = {
		o = OUTLINE,
		R = rgb(220, 50, 60),
		P = rgb(246, 170, 190),
		W = rgb(255, 236, 240),
		B = rgb(120, 170, 220),
		b = rgb(90, 136, 190),
	},
} :: Sprite

Sprites.Beliscao = {
	-- biscoitinho amanteigado com a massa beliscada em volta da goiabada
	Rows = {
		"....oooo....",
		"..ooDDDDoo..",
		".oDDdDDdDDo.",
		".oDdDrrDdDo.",
		"oDDDrGGrDDDo",
		"oDdrGGgGrdDo",
		"oDdrGGGGrdDo",
		"oDDDrGGrDDDo",
		".obdDrrDdbo.",
		".obbdbbdbbo.",
		"..oobbbboo..",
		"....oooo....",
	},
	Palette = {
		o = OUTLINE,
		D = rgb(248, 226, 176), -- massa
		d = rgb(214, 172, 106), -- dobrinhas do beliscão
		b = rgb(226, 184, 120), -- base mais assada
		G = rgb(180, 30, 52), -- goiabada
		g = rgb(236, 104, 112), -- brilho da goiabada
		r = rgb(120, 22, 40), -- borda da goiabada
	},
} :: Sprite

Sprites.Brownie = {
	Rows = {
		".oooooooooo.",
		"oTTtTTTTtTTo",
		"oTTTTtTTTTTo",
		"oooooooooooo",
		"oBBBBBBBBBBo",
		"oBbBBBBbBBBo",
		"oBBBBbBBBBBo",
		"oBBBBBBBBbBo",
		"oooooooooooo",
	},
	Palette = { o = OUTLINE, T = rgb(110, 66, 46), t = rgb(150, 98, 70), B = rgb(78, 44, 32), b = rgb(52, 28, 20) },
} :: Sprite

Sprites.Madeleines = {
	Rows = {
		"....oooo....",
		"..ooMMMMoo..",
		".oMMmMMmMMo.",
		"oMmMMmmMMmMo",
		"oMMmMMMMmMMo",
		"oMMMmMMmMMMo",
		".oMMMmmMMMo.",
		"..oMMMMMMo..",
		"...oooooo...",
	},
	Palette = { o = OUTLINE, M = rgb(236, 184, 96), m = rgb(200, 138, 60) },
} :: Sprite

Sprites.CornCake = {
	Rows = {
		"..........oo",
		"........ooTo",
		"......ooTTTo",
		"....ooTTTTTo",
		"..ooTTTTTTTo",
		"ooTTTTTTTTTo",
		"oFFFFFFFFFFo",
		"oFfFFFfFFFFo",
		"oFFFFFFFfFFo",
		"oooooooooooo",
	},
	Palette = { o = OUTLINE, T = rgb(212, 150, 60), F = rgb(248, 214, 110), f = rgb(230, 190, 90) },
} :: Sprite

Sprites.Strudel = {
	Rows = {
		"..oooooooo..",
		".oSSsSSsSSo.",
		"oSsWSsWSsWSo",
		"oSSsSSsSSsSo",
		"oAAaAAAaAAAo",
		"oSSSSSSSSSSo",
		".oooooooooo.",
	},
	Palette = {
		o = OUTLINE,
		S = rgb(222, 160, 84),
		s = rgb(176, 112, 52),
		W = rgb(255, 250, 240),
		A = rgb(214, 176, 90),
		a = rgb(170, 110, 60),
	},
} :: Sprite

Sprites.CarrotCake = {
	Rows = {
		"..........oo",
		"........ooTo",
		"......ooTTTo",
		"....ooTTTTTo",
		"..ooTTTTTTTo",
		"ooTTTTTTTTTo",
		"oTTFTFFTTFTo",
		"oFFFFFfFFFFo",
		"oFfFFFFFFfFo",
		"oooooooooooo",
	},
	Palette = { o = OUTLINE, T = rgb(96, 52, 34), F = rgb(240, 150, 60), f = rgb(220, 120, 40) },
} :: Sprite

Sprites.Pudim = {
	Rows = {
		"....oooo....",
		"...oCCCCo...",
		"..oCCCCCCo..",
		"..oYCYYCYo..",
		"..oYYYYYYo..",
		".oYYYYYYYYo.",
		".oYYWYYYYYo.",
		"oYYYYYYYYYYo",
		"oPPPPPPPPPPo",
		".oooooooooo.",
	},
	Palette = {
		o = OUTLINE,
		C = rgb(170, 92, 40),
		Y = rgb(244, 206, 120),
		W = rgb(255, 236, 190),
		P = rgb(236, 236, 240),
	},
} :: Sprite

Sprites.PaoDeQueijo = {
	-- três bolinhas de pão de queijo empilhadas, com casquinha tostada
	Rows = {
		"....oooo....",
		"...oWYYYo...",
		"...oYcYYo...",
		"...oYYYyo...",
		".ooooyyoooo.",
		"oWYYYooWYYYo",
		"oYYcYooYcYYo",
		"oYYYyooYYYyo",
		"oyyyyooyyyyo",
		".oooo..oooo.",
	},
	Palette = {
		o = OUTLINE,
		Y = rgb(244, 214, 130), -- queijo claro
		y = rgb(214, 160, 72), -- dourado
		W = rgb(255, 242, 200), -- brilho
		c = rgb(170, 104, 50), -- pontinhos tostados
	},
} :: Sprite

Sprites.Esfirra = {
	-- esfirra fechada triangular vista de cima: três costuras do centro para as pontas
	Rows = {
		"......o......",
		".....oDo.....",
		"....oDsDo....",
		"....oWsDo....",
		"...oDWsDDo...",
		"...oDDsDDo...",
		"..oDDDsDDDo..",
		".oDDDsDsDDDo.",
		".oDDsDDDsDDo.",
		"oDsDDDDDDDsDo",
		"obbbbbbbbbbbo",
		"ooooooooooooo",
	},
	Palette = {
		o = OUTLINE,
		D = rgb(228, 172, 92), -- massa dourada
		s = rgb(150, 90, 38), -- costuras/dobras
		b = rgb(196, 130, 60), -- base mais tostada
		W = rgb(255, 226, 150), -- brilho de gema
	},
} :: Sprite

Sprites.Empada = {
	-- empada vista de lado: tampa dourada com gema e lateral canelada
	Rows = {
		"....oooo....",
		"..ooGGWGoo..",
		".oGGGGGWGGo.",
		"oGgGGGGGGgGo",
		"oooooooooooo",
		"oTtTtTtTtTto",
		".oTtTtTtTto.",
		".oTtTtTtTto.",
		"..oTtTtTto..",
		"...oooooo...",
	},
	Palette = {
		o = OUTLINE,
		G = rgb(240, 184, 80), -- tampa pincelada com gema
		g = rgb(206, 140, 56), -- borda da tampa
		W = rgb(255, 232, 160), -- brilho
		T = rgb(196, 132, 62), -- massa da base
		t = rgb(150, 92, 40), -- caneluras mais escuras
	},
} :: Sprite

Sprites.StrawberryTart = {
	-- tortinha: morangos com folhinhas sobre creme e base de massa canelada
	Rows = {
		".LL..LL..LL.",
		"oRWooRWooRWo",
		"oRRooRRooRRo",
		"oCCCCCCCCCCo",
		"oCCCCCCCCCCo",
		"oooooooooooo",
		"oBbBbBbBbBbo",
		".oBbBbBbBbo.",
		"..oooooooo..",
	},
	Palette = {
		o = OUTLINE,
		L = rgb(90, 170, 70), -- folhinhas
		R = rgb(220, 48, 60), -- morango
		W = rgb(255, 150, 150), -- brilho do morango
		C = rgb(252, 238, 206), -- creme
		B = rgb(222, 160, 84), -- massa
		b = rgb(176, 112, 52), -- caneluras
	},
} :: Sprite

Sprites.Rocambole = {
	-- fatia de rocambole: espiral de massa e doce de leite, açúcar no topo
	Rows = {
		"...oooooo...",
		"..oWCWWCWo..",
		".oWMMMMMMWo.",
		"oCMFFFFFFMCo",
		"oCMFMMMMFMCo",
		"oCMFMFFMFMCo",
		"oCMFMFMMFMCo",
		"oCMFMMMMFMCo",
		"oCMMFFFFFMCo",
		".oCMMMMMMCo.",
		"..oCCCCCCo..",
		"...oooooo...",
	},
	Palette = {
		o = OUTLINE,
		C = rgb(206, 140, 64), -- casquinha
		M = rgb(248, 214, 120), -- massa amarela
		F = rgb(176, 104, 52), -- doce de leite
		W = rgb(255, 252, 244), -- açúcar polvilhado
	},
} :: Sprite

Sprites.Oven = {
	Rows = {
		"oooooooooooooo",
		"oSSSSSSSSSSSSo",
		"oSkSkSSSSSSSSo",
		"oooooooooooooo",
		"oSoWWWWWWWWoSo",
		"oSoWDDDDDDWoSo",
		"oSoWDDDDDDWoSo",
		"oSoWWWWWWWWoSo",
		"oSooooooooooSo",
		"oSSSSSSSSSSSSo",
		"oooooooooooooo",
		".oo........oo.",
	},
	Palette = {
		o = OUTLINE,
		S = rgb(230, 120, 100),
		k = rgb(250, 230, 200),
		W = rgb(80, 70, 70),
		D = rgb(255, 170, 80),
	},
} :: Sprite

Sprites.Cat = {
	Rows = {
		".o...o......",
		"oOo.oOo.....",
		"oOOoOOo.....",
		"oOeOeOo.....",
		"oOOpOOoooo..",
		".oOOOOOOOOo.",
		".oOOOOOOOOOo",
		".oOOOOOOOOOo",
		"..oooooooOo.",
		"........oo..",
	},
	Palette = { o = OUTLINE, O = rgb(236, 156, 82), e = rgb(40, 30, 30), p = rgb(240, 140, 150) },
} :: Sprite

Sprites.Painting = {
	Rows = {
		"oooooooooooo",
		"oFFFFFFFFFFo",
		"oFBBBBBBBBFo",
		"oFBBBBBBYBFo",
		"oFBBBBBBBBFo",
		"oFBGGBBBBBFo",
		"oFGGGGBGGBFo",
		"oFGGGGGGGGFo",
		"oFFFFFFFFFFo",
		"oooooooooooo",
	},
	Palette = {
		o = OUTLINE,
		F = rgb(196, 146, 98),
		B = rgb(170, 210, 230),
		Y = rgb(255, 210, 100),
		G = rgb(120, 176, 100),
	},
} :: Sprite

Sprites.Stove = {
	Rows = {
		"....oo......",
		"....oo......",
		"....oo......",
		"..oooooooo..",
		".oSSSSSSSSo.",
		".oSooooooSo.",
		".oSoFfFfoSo.",
		".oSofFfFoSo.",
		".oSooooooSo.",
		".oSSSSSSSSo.",
		".oooooooooo.",
		".oo......oo.",
	},
	Palette = { o = OUTLINE, S = rgb(80, 80, 90), F = rgb(255, 176, 70), f = rgb(240, 100, 50) },
} :: Sprite

Sprites.Rug = {
	Rows = {
		"oooooooooooo",
		"oRRRRRRRRRRo",
		"oRYYYYYYYYRo",
		"oRYRRYYRRYRo",
		"oRYRRYYRRYRo",
		"oRYYYYYYYYRo",
		"oRRRRRRRRRRo",
		"oooooooooooo",
	},
	Palette = { o = OUTLINE, R = rgb(214, 110, 100), Y = rgb(246, 210, 130) },
} :: Sprite

Sprites.Record = {
	Rows = {
		"............",
		".oooooooooo.",
		".oWWWWWWWWo.",
		".oWooooooWo.",
		".oWoDDDDoWo.",
		".oWoDRRDoWo.",
		".oWoDRRDoWo.",
		".oWoDDDDoWo.",
		".oWooooooWo.",
		".oWWWWWWWWo.",
		".oooooooooo.",
		"..oo....oo..",
	},
	Palette = { o = OUTLINE, W = rgb(176, 120, 80), D = rgb(40, 36, 40), R = rgb(220, 80, 80) },
} :: Sprite

Sprites.Lantern = {
	Rows = {
		"...oo...",
		"...oo...",
		"..oooo..",
		".oLLLLo.",
		"oLLlLLLo",
		"oLLlLLLo",
		"oLLlLLLo",
		"oLLlLLLo",
		".oLLLLo.",
		"..oooo..",
		"...oo...",
		"....o...",
	},
	Palette = { o = OUTLINE, L = rgb(250, 150, 120), l = rgb(255, 210, 170) },
} :: Sprite

Sprites.HangingPlant = {
	Rows = {
		".....oo.....",
		".....oo.....",
		"...oooooo...",
		"...oTTTTo...",
		"..oLLLLLLo..",
		".oLLlLLlLLo.",
		"oLLo.LL.oLLo",
		"oLo..Lo..oLo",
		".o...oL...o.",
		".....oL.....",
		"......o.....",
		"............",
	},
	Palette = { o = OUTLINE, T = rgb(196, 110, 76), L = rgb(110, 170, 90), l = rgb(150, 206, 120) },
} :: Sprite

Sprites.Book = {
	Rows = {
		"oooooooooo..",
		"oRRRRRRRRRo.",
		"oRYYYYYYRRo.",
		"oRYRRRRYRRo.",
		"oRYYYYYYRRo.",
		"oRRRRRRRRRo.",
		"oRRRRRRRRRo.",
		"oRRRRRRRRRWo",
		"oRRRRRRRRRWo",
		"oooooooooooo",
	},
	Palette = { o = OUTLINE, R = rgb(196, 90, 80), Y = rgb(246, 210, 130), W = rgb(250, 240, 220) },
} :: Sprite

Sprites.Radio = {
	Rows = {
		"..........o.",
		".........o..",
		"oooooooooooo",
		"oWWWWWWWWWWo",
		"oWSSSSWWKKWo",
		"oWSsSsWWKKWo",
		"oWSSSSWWWWWo",
		"oWSsSsWWDDWo",
		"oWWWWWWWWWWo",
		"oooooooooooo",
	},
	Palette = { o = OUTLINE, W = rgb(120, 176, 160), S = rgb(92, 60, 48), s = rgb(170, 128, 96), K = rgb(240, 190, 96), D = rgb(232, 132, 128) },
} :: Sprite

local function face(mouthTop: string, mouthBottom: string, brows: string, eyes: string, color: Color3): Sprite
	return {
		Rows = {
			"..ooooo..",
			".oFFFFFo.",
			brows,
			eyes,
			"oFFFFFFFo",
			mouthTop,
			mouthBottom,
			".oFFFFFo.",
			"..ooooo..",
		},
		Palette = { o = OUTLINE, F = color },
	}
end

Sprites.FaceHappy = face("oFoFFFoFo", "oFFoooFFo", "oFFFFFFFo", "oFoFFFoFo", rgb(150, 210, 120))
Sprites.FaceNeutral = face("oFFFFFFFo", "oFFoooFFo", "oFFFFFFFo", "oFoFFFoFo", rgb(250, 210, 100))
Sprites.FaceAngry = face("oFFoooFFo", "oFoFFFoFo", "oFoFFFoFo", "oFFoFoFFo", rgb(235, 110, 100))

Sprites.ArrowLeft = {
	Rows = {
		"....o.....",
		"...oPo....",
		"..oPPooooo",
		".oPPPPPPPo",
		"oPPPPPPPPo",
		".oPPPPPPPo",
		"..oPPooooo",
		"...oPo....",
		"....o.....",
	},
	Palette = { o = OUTLINE, P = rgb(252, 244, 228) },
} :: Sprite

-- Temas da fachada (ícones do pop-up de temas) e o card da loja
Sprites.ThemeSpring = {
	Rows = {
		"....PP.PP....",
		"...PPPPPPP...",
		"....PPYPP....",
		"...PPYYYPP...",
		"....PPYPP....",
		"...PPPPPPP...",
		"....PP.PP....",
		"......g......",
		"..LL..g......",
		"..LLL.g..LL..",
		"...LLgg.LLL..",
		"......gLL....",
		"......g......",
	},
	Palette = {
		P = rgb(244, 150, 176),
		Y = rgb(250, 212, 96),
		g = rgb(66, 116, 64),
		L = rgb(120, 176, 96),
	},
} :: Sprite

Sprites.ThemeWinter = {
	Rows = {
		"W.....W.....W",
		".W...WWW...W.",
		"..W...W...W..",
		"...W..W..W...",
		".W..W.W.W..W.",
		"WW...WWW...WW",
		"WWWWWWBWWWWWW",
		"WW...WWW...WW",
		".W..W.W.W..W.",
		"...W..W..W...",
		"..W...W...W..",
		".W...WWW...W.",
		"W.....W.....W",
	},
	Palette = {
		W = rgb(110, 160, 220),
		B = rgb(250, 252, 255),
	},
} :: Sprite

Sprites.ThemeAutumn = {
	Rows = {
		"......o......",
		".....oOo.....",
		"..o.oOOOo.o..",
		"..ooOOOOOoo..",
		"o.oOOOkOOOo.o",
		"ooOOOOkOOOOoo",
		".oOOkOkOkOOo.",
		"..oOOkkkOOo..",
		"ooOOOOkOOOOoo",
		".ooOOOkOOOoo.",
		"...ooookooo..",
		"......k......",
		"......k......",
	},
	Palette = {
		o = OUTLINE,
		O = rgb(232, 124, 52),
		k = rgb(150, 70, 36),
	},
} :: Sprite

Sprites.ThemeRain = {
	Rows = {
		"..............",
		".....oooo.....",
		"....oWWWWo....",
		"..ooWWWWWWoo..",
		".oWWWWWWWWWWo.",
		"oWWWWWWWWWWWWo",
		"oGGGGGGGGGGGGo",
		".oooooooooooo.",
		"..............",
		"..B...B...B...",
		".B...B...B....",
		"...B...B...B..",
		"..B...B...B...",
	},
	Palette = {
		o = OUTLINE,
		W = rgb(214, 220, 230),
		G = rgb(168, 176, 190),
		B = rgb(110, 160, 220),
	},
} :: Sprite

Sprites.ThemeChristmas = {
	Rows = {
		"......Y......",
		".....YYY.....",
		"......Y......",
		".....oGo.....",
		"....oGGGo....",
		"....oGRGo....",
		"...oGGGGGo...",
		"...oGGBGGo...",
		"..oGYGGGGGo..",
		"..oGGGGGRGo..",
		".oGGRGGGGGGo.",
		".oGGGGGBGGGo.",
		"ooooooooooooo",
		".....oko.....",
		".....oko.....",
	},
	Palette = {
		o = OUTLINE,
		Y = rgb(255, 206, 80),
		G = rgb(64, 140, 84),
		R = rgb(236, 64, 64),
		B = rgb(90, 150, 240),
		k = rgb(120, 76, 50),
	},
} :: Sprite

Sprites.ThemeHalloween = {
	Rows = {
		"......kk......",
		".....kk.......",
		"...oooooooo...",
		"..oOOoOOoOOo..",
		".oOOOoOOoOOOo.",
		".oOYYoOOoYYOo.",
		"oOOYYOOOOYYOOo",
		"oOOOOOYYOOOOOo",
		"oOYOYOYYOYOYOo",
		"oOOYYYYYYYYOOo",
		".oOOOOOOOOOOo.",
		"..oooooooooo..",
	},
	Palette = {
		o = OUTLINE,
		O = rgb(238, 132, 44),
		Y = rgb(255, 214, 90),
		k = rgb(96, 120, 56),
	},
} :: Sprite

Sprites.ThemeEaster = {
	Rows = {
		"....oooo....",
		"...oPPPPo...",
		"..oPPPPPPo..",
		".oPPPPPPPPo.",
		".oYYYYYYYYo.",
		"oPPPPPPPPPPo",
		"oBPBPBPBPBPo",
		"oPBPBPBPBPBo",
		"oPPPPPPPPPPo",
		"oGGGGGGGGGGo",
		".oPPPPPPPPo.",
		"..oPPPPPPo..",
		"...oooooo...",
	},
	Palette = {
		o = OUTLINE,
		P = rgb(250, 190, 212),
		Y = rgb(252, 236, 160),
		B = rgb(184, 216, 248),
		G = rgb(184, 230, 204),
	},
} :: Sprite

Sprites.Facade = {
	Rows = {
		".......oo.......",
		"......oRRo......",
		".....oRRRRo.....",
		"....oRRRRRRo....",
		"...oRRRRRRRRo...",
		"..oRRRRRRRRRRo..",
		".oooooooooooooo.",
		"..oCCCCCCCCCCo..",
		"..oCbbCCCCbbCo..",
		"..oCbbCooCbbCo..",
		"..oCCCCoGoCCCo..",
		"..oCCCCoGoCCCo..",
		"GGoCCCCoGoCCCoGG",
		"gggggggggggggggg",
	},
	Palette = {
		o = OUTLINE,
		R = rgb(196, 96, 76),
		C = rgb(248, 238, 216),
		b = rgb(170, 214, 236),
		G = rgb(120, 160, 136),
		g = rgb(110, 166, 90),
	},
} :: Sprite

-- Cor das paredes: três amostras de tinta lado a lado
Sprites.WallPaint = {
	Rows = {
		".....ooooo....",
		".....oLLLo....",
		".oooooLLLo....",
		".oPPPoLLLooooo",
		".oPPPoLLLoBBBo",
		".oPPPoLLLoBBBo",
		".oPPPoLLLoBBBo",
		".oPPPoLLLoBBBo",
		".oPPPoLLLoBBBo",
		".oWWWoWWWoWWWo",
		".oPPPoLLLoBBBo",
		".ooooooooooooo",
	},
	Palette = {
		o = OUTLINE,
		P = rgb(240, 186, 190),
		L = rgb(206, 186, 230),
		B = rgb(170, 204, 230),
		W = rgb(252, 248, 240),
	},
} :: Sprite

-- decorações de festas (Páscoa, Halloween, Natal)
Sprites.ChristmasTree = {
	Rows = {
		".....yY.....",
		"....yYYY....",
		".....YY.....",
		".....oo.....",
		"....oGGo....",
		"...oGRGGo...",
		"...ogGGgo...",
		"..oGGBGGGo..",
		"..oGgGGYgo..",
		".oGGGGRGGGo.",
		".oRGgGGGBgo.",
		"oGGGGYGGGGGo",
		"oooooooooooo",
		"....oTTo....",
		"...oPPPPo...",
		"...oooooo...",
	},
	Palette = { o = OUTLINE, G = rgb(84, 150, 92), g = rgb(54, 108, 70), R = rgb(220, 74, 74), B = rgb(120, 160, 230), Y = rgb(255, 214, 90), y = rgb(255, 240, 170), T = rgb(110, 70, 46), P = rgb(196, 70, 64) },
} :: Sprite

Sprites.ChristmasWreath = {
	Rows = {
		"...oooooo...",
		"..oGGYGGGo..",
		".oGgooooRGo.",
		"oGRo....oGGo",
		"oGGo....oYgo",
		"ogGo....oGGo",
		"oGYo....oRGo",
		".oGGooooGgo.",
		"..oGRRRRGo..",
		"...oRooRo...",
		"..oRo..oRo..",
		"..oo....oo..",
	},
	Palette = { o = OUTLINE, G = rgb(84, 150, 92), g = rgb(54, 108, 70), R = rgb(220, 74, 74), Y = rgb(255, 214, 90) },
} :: Sprite

Sprites.ChristmasGarland = {
	Rows = {
		"oo..........oo",
		"GGo........oGG",
		"oGGo......oGGo",
		".oGGoooooGGGo.",
		"..oGGRGGYGGo..",
		"...oooooooo...",
		"....o.....o...",
		"...oRo...oYo..",
		"..oRRRo.oYYYo.",
		"..oRrRo.oYyYo.",
		"...ooo...ooo..",
	},
	Palette = { o = OUTLINE, G = rgb(84, 150, 92), R = rgb(220, 74, 74), r = rgb(250, 160, 150), Y = rgb(240, 196, 90), y = rgb(255, 240, 170) },
} :: Sprite

Sprites.ChristmasCandles = {
	Rows = {
		"...F............",
		"..fFf...........",
		"...k....F.......",
		".ooooo.fFf......",
		".owWwo..k....F..",
		".oWWwoooooo.fFf.",
		".oWWwoowWwo..k..",
		".oWWwooWWwoooooo",
		".oWWwooWWwoowWwo",
		".oWWwooWWwooWWwo",
		".oWWwooWWwooWWwo",
		".oWWwooWWwooWWwo",
		"GgGWPpPWgGoPpPwG",
		"gGBGgPpGBgRGPpGg",
		".GgB.g.GgBG.gG..",
	},
	Palette = {
		o = OUTLINE,
		W = rgb(252, 244, 226),
		w = rgb(232, 218, 196),
		F = rgb(255, 206, 96),
		f = rgb(255, 150, 60),
		k = rgb(60, 44, 36),
		G = rgb(84, 150, 92),
		g = rgb(140, 184, 104),
		B = rgb(250, 250, 240),
		R = rgb(214, 64, 64),
		P = rgb(132, 84, 52),
		p = rgb(176, 126, 82),
	},
} :: Sprite

Sprites.ChristmasRug = {
	Rows = {
		"a..a......a..a",
		"aa.a......a.aa",
		".aaa......aaa.",
		"...a......a...",
		"EE.oooooooo.EE",
		".EoBBBBBBBBoE.",
		"..oBKBBBBKBo..",
		"..oBBBBBBBBo..",
		"..oBTTTTTTBo..",
		"..oTTTRRTTTo..",
		"...oTTRRTTo...",
		"....oTTTTo....",
		".....oooo.....",
	},
	Palette = {
		o = OUTLINE,
		a = rgb(232, 206, 156),
		E = rgb(112, 70, 44),
		B = rgb(156, 100, 62),
		T = rgb(226, 186, 136),
		K = rgb(44, 32, 30),
		R = rgb(220, 54, 58),
	},
} :: Sprite

Sprites.HalloweenPumpkins = {
	Rows = {
		".....oo.....",
		".....oS.....",
		"..oooooooo..",
		".oOOoOOoOOo.",
		"oOOOOOOOOOOo",
		"oOYYOOOOYYOo",
		"oOOOOYYOOOOo",
		"oOYOYYYYOYOo",
		"oOOYOYYOYOOo",
		".oOOOOOOOOo.",
		"..oooooooo..",
	},
	Palette = { o = OUTLINE, O = rgb(236, 138, 54), S = rgb(110, 140, 70), Y = rgb(255, 214, 110) },
} :: Sprite

Sprites.HalloweenWall = {
	Rows = {
		"....o..o....",
		"...ooKKoo...",
		"o..oKKKKo..o",
		"oo.KKYKYKo.o",
		"oKoKKKKKKoKo",
		"oKKKKKKKKKKo",
		".oKKKKKKKKo.",
		"..oKo..oKo..",
		"...o....o...",
	},
	Palette = { o = OUTLINE, K = rgb(96, 76, 120), Y = rgb(255, 214, 110), w = rgb(220, 216, 228) },
} :: Sprite

Sprites.HalloweenWebs = {
	Rows = {
		"wwwwwwwwwww.",
		"w..w...w....",
		"w.ww..w.....",
		"ww..www.....",
		"w..w..w..k..",
		"w.w..w...k..",
		"www.w...kKk.",
		"w..w...kKKKk",
		"w.w.....kKk.",
		"ww.....k.k.k",
	},
	Palette = { w = rgb(220, 216, 228), k = OUTLINE, K = rgb(70, 64, 84) },
} :: Sprite

Sprites.HalloweenGhosts = {
	Rows = {
		"...oooo...",
		"..oWWWWo..",
		".oWWWWWWo.",
		".oWkWWkWo.",
		".oWWWWWWo.",
		".oWpWWpWo.",
		"oWWWkkWWWo",
		"oWWWWWWWWo",
		"oWWWWWWWWo",
		"oWWoWWoWWo",
		".oo.oo.oo.",
	},
	Palette = { o = OUTLINE, W = rgb(248, 246, 252), k = rgb(58, 36, 30), p = rgb(246, 170, 190) },
} :: Sprite

Sprites.EasterWreath = {
	Rows = {
		"...oooooo...",
		"..oPPoYYYo..",
		".oPPooooYYo.",
		"oMMo.ww.oBBo",
		"oMMowwwwoBBo",
		"oooowkwkoooo",
		"oLLowwwwoPPo",
		"oLLo.pp.oPPo",
		".oLLooooMMo.",
		"..oYYoBBBo..",
		"...oooooo...",
	},
	Palette = { o = OUTLINE, P = rgb(246, 178, 200), p = rgb(240, 140, 170), Y = rgb(250, 226, 140), B = rgb(166, 206, 240), M = rgb(176, 226, 190), L = rgb(204, 182, 240), w = rgb(252, 250, 250), k = rgb(58, 36, 30) },
} :: Sprite

Sprites.EasterBunting = {
	Rows = {
		"ooooooooooooo",
		"oPPPoMMMoBBBo",
		".oPo.oMo.oBo.",
		"..o...o...o..",
		"......o......",
		".....oYo.....",
		"....oYYYo....",
		"....oLLLo....",
		"....oYYYo....",
		".....ooo.....",
	},
	Palette = { o = OUTLINE, P = rgb(246, 178, 200), M = rgb(176, 226, 190), B = rgb(166, 206, 240), Y = rgb(250, 226, 140), L = rgb(204, 182, 240) },
} :: Sprite

Sprites.EasterBasket = {
	Rows = {
		"...oooooo...",
		"..o......o..",
		".o.oPo.oBo.o",
		".ooPPooBBoo.",
		"oYYoooMMoLLo",
		"oooooooooooo",
		"oWwWwWwWwWwo",
		".owWwWwWwWo.",
		".oWwWwWwWwo.",
		"..oooooooo..",
	},
	Palette = { o = OUTLINE, P = rgb(246, 178, 200), B = rgb(166, 206, 240), Y = rgb(250, 226, 140), M = rgb(176, 226, 190), L = rgb(204, 182, 240), W = rgb(222, 178, 110), w = rgb(190, 142, 82) },
} :: Sprite

Sprites.EasterWindowGarland = {
	Rows = {
		"GgGgGgGgGgGgG",
		"PoG.gYgG.oGB.",
		".o.gGgGgG.o..",
		".o..oo.o..o..",
		"oGo..o.o.oMo.",
		"OOOo.oWo.MMMo",
		"oOOowWWwoMwMo",
		".oOowkWkoMMMo",
		".oOoWWpWo.oo.",
		"..oo.oo......",
	},
	Palette = { o = OUTLINE, G = rgb(134, 186, 104), g = rgb(96, 150, 84), P = rgb(246, 178, 200), Y = rgb(250, 226, 140), B = rgb(166, 206, 240), O = rgb(240, 140, 60), W = rgb(252, 250, 250), w = rgb(240, 160, 180), k = rgb(58, 36, 30), p = rgb(240, 140, 170), M = rgb(176, 226, 190) },
} :: Sprite

Sprites.EasterPlantBunny = {
	Rows = {
		"...oo..oo...",
		"..oWo.oWo...",
		"..oPo.oPWo..",
		"..oWooWWo...",
		".oWWWWWWWo..",
		".oWkWWWkWo..",
		".opWWPWWpo..",
		"oGoWWWWWoGo.",
		"GGGGoooGGGGo",
		"gGGgGGGgGGgo",
		".oTTTTTTTo..",
		"..oTTTTTo...",
		"...ooooo....",
	},
	Palette = { o = OUTLINE, W = rgb(252, 250, 250), P = rgb(240, 160, 180), p = rgb(246, 190, 200), k = rgb(58, 36, 30), G = rgb(96, 150, 84), g = rgb(66, 116, 64), T = rgb(196, 110, 76) },
} :: Sprite

Sprites.EasterFootprints = {
	Rows = {
		"......oo.oo.",
		".....oPPoPPo",
		".....oPPoPPo",
		"......oo.oo.",
		".......oPo..",
		"..oo.oo.o...",
		".oPPoPPo....",
		".oPPoPPo....",
		"..oo.oo.....",
		"...oPo......",
		"....o.......",
		"............",
	},
	Palette = { o = OUTLINE, P = rgb(240, 160, 180) },
} :: Sprite

Sprites.ChristmasCatHat = {
	Rows = {
		"........oo..",
		"......ooWWo.",
		"....ooRRoWo.",
		"...oRRRRo...",
		"..oRRRRRo...",
		".oWWWWWWWo..",
		".oWWWWWWWo..",
		".oGGGGGGGo..",
		".oGeGGGeGo..",
		".oGGGpGGGo..",
		"..oGGGGGo...",
		"...ooooo....",
	},
	Palette = { o = OUTLINE, R = rgb(214, 64, 64), W = rgb(252, 250, 250), G = rgb(160, 160, 172), e = rgb(40, 30, 30), p = rgb(240, 140, 150) },
} :: Sprite

Sprites.HalloweenMummy = {
	Rows = {
		"...oooooo...",
		"..oWWwWWWo..",
		"..owWWWwWo..",
		"..oWYoWYWo..",
		"..oWWWwWWo..",
		"oooowWWWoooo",
		"oWwWWWwWWWwo",
		"ooooWwWWoooo",
		"...oWWWwo...",
		"...owWWWo...",
		"...oWWoWWo..",
		"...ooo.ooo..",
	},
	Palette = { o = OUTLINE, W = rgb(236, 228, 206), w = rgb(196, 184, 156), Y = rgb(255, 214, 110) },
} :: Sprite

Sprites.HalloweenZombieHand = {
	Rows = {
		"..o.o.o.....",
		".oGoGoGo....",
		".oGoGoGo.o..",
		".oGoGoGooGo.",
		".oGGGGGGGGo.",
		".oGgGGGGGo..",
		"..oGGGGGo...",
		"..oGGgGGo...",
		"..oPPPPPo...",
		"bbbbbbbbbbbb",
		"BBBBBBBBBBBB",
	},
	Palette = { o = OUTLINE, G = rgb(150, 196, 120), g = rgb(110, 156, 90), P = rgb(120, 96, 140), b = rgb(150, 98, 62), B = rgb(110, 70, 46) },
} :: Sprite

---------------------------------------------------------------- festas novas (Dia do Amor, São Patrício, Carnaval, Festa Junina)

local LOVE_PAL = { o = OUTLINE, R = rgb(226, 74, 100), P = rgb(244, 140, 172), L = rgb(252, 200, 216), W = rgb(255, 246, 248) }
local CLOVER_PAL = { o = OUTLINE, G = rgb(96, 176, 92), g = rgb(56, 128, 70), L = rgb(156, 214, 124), Y = rgb(250, 206, 72), y = rgb(212, 160, 44) }

Sprites.ThemeLove = {
	Rows = {
		"..ooo...ooo..",
		".oRRRo.oRRRo.",
		"oRRWRRoRRRRRo",
		"oRWRRRRRRRRRo",
		"oRRRRRRRRRRRo",
		"oRRRRRRRRRRRo",
		".oRRRRRRRRRo.",
		"..oRRRRRRRo..",
		"...oRRRRRo...",
		"....oRRRo....",
		".....oRo.....",
		"......o......",
	},
	Palette = LOVE_PAL,
} :: Sprite

Sprites.ThemePatrick = {
	Rows = {
		"...ooo.ooo...",
		"..oGGGoGGGo..",
		"..oGLGGGLGo..",
		"...oGGGGGo...",
		".oooooGooooo.",
		"oGGGGoGoGGGGo",
		"oGLGGGGGGGLGo",
		"oGGGGoGoGGGGo",
		".oooo.g.oooo.",
		"......g......",
		".....g.......",
		"....oo.......",
	},
	Palette = CLOVER_PAL,
} :: Sprite

Sprites.ThemeCarnival = {
	Rows = {
		"....P.Y.B....",
		"....P.Y.B....",
		".....PYB.....",
		"oo...ooo...oo",
		"oMoooMMMoooMo",
		"oMMMMMMMMMMMo",
		"oMMookMMookMo",
		"oMMookMMookMo",
		".oMMMMoMMMMo.",
		"..oYYYooYYYo.",
		"...ooo..ooo..",
	},
	Palette = { o = OUTLINE, M = rgb(172, 112, 222), k = rgb(54, 40, 64), Y = rgb(250, 206, 72), P = rgb(240, 92, 120), B = rgb(80, 190, 232) },
} :: Sprite

Sprites.ThemeJunina = {
	Rows = {
		"kkkkkkkkkkkkk",
		"oooo.ooo.oooo",
		"oRRo.oYo.oBBo",
		"oRRo.oYo.oBBo",
		"oRRo.oYo.oBBo",
		"oRRo.oYo.oBBo",
		"o.Ro.o.o.oB.o",
		".....ooo.....",
		".....oGo.....",
		".....oGo.....",
		".....oGo.....",
		".....o.o.....",
	},
	Palette = { o = OUTLINE, k = rgb(150, 110, 80), R = rgb(232, 76, 76), Y = rgb(250, 200, 60), B = rgb(80, 150, 230), G = rgb(110, 196, 110) },
} :: Sprite

Sprites.LoveCatTiara = {
	Rows = {
		"oRo......oRo",
		"RRRo....oRRR",
		"oRo......oRo",
		".oPo....oPo.",
		"..oPo..oPo..",
		".oRRRRRRRRo.",
		".oGGGGGGGGo.",
		".oGeGGGGeGo.",
		".oGGGpGGGGo.",
		"..oGGGGGGo..",
		"...oooooo...",
	},
	Palette = { o = OUTLINE, R = rgb(226, 74, 100), P = rgb(250, 226, 232), G = rgb(160, 160, 172), e = rgb(40, 30, 30), p = rgb(240, 140, 150) },
} :: Sprite

Sprites.LoveCounterCards = {
	Rows = {
		"..oo.oo.........",
		".oWWoWWo........",
		"oWRRWRRWo.......",
		"oWRRRRRWo.......",
		".oWRRRWo........",
		"..oWRWo.ooo.ooo.",
		"...oWo.oPPPoPPPo",
		"....o..oPLPPPPPo",
		".......oPbbbbbPo",
		"........oPPPPPo.",
		".........oPPPo..",
		"..........oPo...",
		"...........o....",
	},
	Palette = { o = OUTLINE, W = rgb(255, 246, 248), R = rgb(226, 74, 100), P = rgb(244, 140, 172), L = rgb(252, 200, 216), b = rgb(255, 255, 255) },
} :: Sprite

Sprites.LoveWallFrames = {
	Rows = {
		"......o.....",
		".....o.o....",
		"....o...o...",
		".ooo.o.ooo..",
		"oKKKoKoKKKo.",
		"oKLLKKKLLKo.",
		"oKLLLRLLLKo.",
		".oKLRRRLKo..",
		"..oKLRLKo...",
		"...oKLKo....",
		"....oKo.....",
		".....o......",
	},
	Palette = { o = OUTLINE, K = rgb(150, 92, 62), L = rgb(252, 200, 216), R = rgb(226, 74, 100) },
} :: Sprite

Sprites.LoveRug = {
	Rows = {
		"..oooo..oooo..",
		".oRRRRooRRRRo.",
		"oRPPPPRRPPPPRo",
		"oRPLLPPPPLLPRo",
		"oRPLLLRRLLLPRo",
		".oRPLRRRRLPRo.",
		"..oRPLRRLPRo..",
		"...oRPLLPRo...",
		"....oRPPRo....",
		".....oRRo.....",
		"......oo......",
	},
	Palette = LOVE_PAL,
} :: Sprite

Sprites.LoveWindowHearts = {
	Rows = {
		"oooooooooooo",
		"o.k...k...ko",
		"o.k...k...ko",
		"oRRR..k..RRo",
		"o.R..PPP..Ro",
		"o.k...P...ko",
		"o.k...k...ko",
		"oPPP..k..PPo",
		"o.P..RRR..Po",
		"o.....R.....",
		"oooooooooooo",
	},
	Palette = { o = OUTLINE, k = rgb(236, 220, 196), R = rgb(226, 74, 100), P = rgb(244, 140, 172) },
} :: Sprite

Sprites.LoveHeartBunting = {
	Rows = {
		"oo..........oo",
		"WWWo......oWWW",
		"o.oWWo..oWWo.o",
		"....oWWWWo....",
		"..R....P......",
		".RRR..PPP..R..",
		"RRRRR..P..RRR.",
		".RRR.......R..",
		"..R...........",
	},
	Palette = { o = OUTLINE, W = rgb(255, 246, 248), R = rgb(226, 74, 100), P = rgb(244, 140, 172) },
} :: Sprite

Sprites.PatrickCatHat = {
	Rows = {
		"...oooooo...",
		"...oGGGGo...",
		"...oGGGGo...",
		"...oGGLGo...",
		"...okYYko...",
		".oggggggggo.",
		".oCCCCCCCCo.",
		".oCeCCCCeCo.",
		".oCCCpCCCCo.",
		"..oCCCCCCo..",
		"...oooooo...",
	},
	Palette = { o = OUTLINE, G = rgb(62, 156, 84), g = rgb(40, 116, 64), L = rgb(156, 214, 124), k = rgb(44, 38, 44), Y = rgb(250, 206, 72), C = rgb(160, 160, 172), e = rgb(40, 30, 30), p = rgb(240, 140, 150) },
} :: Sprite

Sprites.PatrickCauldron = {
	Rows = {
		"....oooo....",
		"..ooYYyYoo..",
		".oYyYYYYyYo.",
		"oooooooooooo",
		"okkkkkkkkkko",
		".oKKKKKKKKo.",
		".oKKKKKKkKo.",
		".oKKKKKKKKo.",
		"..oKKKKKKo..",
		"..oooooooo.o",
		".ok......oYo",
		"oYo.......o.",
	},
	Palette = { o = OUTLINE, Y = rgb(250, 206, 72), y = rgb(212, 160, 44), K = rgb(64, 62, 72), k = rgb(44, 42, 50) },
} :: Sprite

Sprites.PatrickCloverBunting = {
	Rows = {
		"oo..........oo",
		"kkko......okkk",
		"o.okko..okko.o",
		"....okkkko....",
		".o..o...o..o..",
		"oGo.o..oGo.o..",
		"GGGoGo.GGGoGo.",
		".gGGGG..gGGGG.",
		".g.oGo..g.oGo.",
		"g....o.g....o.",
	},
	Palette = { o = OUTLINE, k = rgb(240, 236, 200), G = rgb(96, 176, 92), g = rgb(56, 128, 70) },
} :: Sprite

Sprites.PatrickRug = {
	Rows = {
		"...ooo.ooo....",
		"..oGGGoGGGo...",
		"..oGLGGGLGo...",
		"oooGGGGGGGooo.",
		"oGGGoGGGoGGGo.",
		"oGLGGGYGGGLGo.",
		"oGGGoGGGoGGGo.",
		"oooGGGGGGGooo.",
		"..oGLGGGLGo...",
		"..oGGGoGGGo..g",
		"...ooo.ooo.gg.",
		"..........g...",
	},
	Palette = { o = OUTLINE, G = rgb(96, 176, 92), L = rgb(156, 214, 124), Y = rgb(200, 236, 160), g = rgb(56, 128, 70) },
} :: Sprite

Sprites.PatrickWindowClovers = {
	Rows = {
		"GG.o.....GG.",
		"GGooooooGGGo",
		".gW..W...Wgo",
		"oW...W....Wo",
		"oW...W....GG",
		"ooooooooooGG",
		"oW...W....go",
		"GG...W....Wo",
		"GG...W....Wo",
		"goooooooooGG",
		"..........GG",
	},
	Palette = { o = OUTLINE, G = rgb(96, 176, 92), g = rgb(56, 128, 70), W = rgb(190, 222, 240) },
} :: Sprite

Sprites.PatrickLeprechaun = {
	Rows = {
		"...oooooo...",
		"...oGGGGo...",
		"...oGGGGo...",
		"...okYYko...",
		".oggggggggo.",
		"..oSSSSSSo..",
		"..oSeSSeSo..",
		"..oBSppSBo..",
		"..oBBBBBBo..",
		"...oBBBBo...",
		"WWWWoBBoWWWW",
		"KKKKKKKKKKKK",
	},
	Palette = { o = OUTLINE, G = rgb(62, 156, 84), g = rgb(40, 116, 64), k = rgb(44, 38, 44), Y = rgb(250, 206, 72), S = rgb(250, 210, 180), e = rgb(58, 36, 30), p = rgb(240, 170, 150), B = rgb(232, 120, 52), W = rgb(190, 222, 240), K = rgb(150, 98, 62) },
} :: Sprite

Sprites.CarnivalCatMask = {
	Rows = {
		"...P.Y.B....",
		"...P.Y.B....",
		"oo.oMMMo..oo",
		"oMoMkMkMooMo",
		".oMMMMMMMMo.",
		".oYYYYYYYYo.",
		".oGGGGGGGGo.",
		".oGeGGGGeGo.",
		".oGGGpGGGGo.",
		"..oGGGGGGo..",
		"...oooooo...",
	},
	Palette = { o = OUTLINE, M = rgb(172, 112, 222), k = rgb(54, 40, 64), Y = rgb(250, 206, 72), P = rgb(240, 92, 120), B = rgb(80, 190, 232), G = rgb(160, 160, 172), e = rgb(40, 30, 30), p = rgb(240, 140, 150) },
} :: Sprite

Sprites.CarnivalTambourine = {
	Rows = {
		"....oooooo....",
		"..ooBBBBBBoo..",
		".oBBCCCCCCBBo.",
		"oSBCCCCCCCCBSo",
		"oBCCCCbbCCCCBo",
		"oBCCCbbbbCCCBo",
		"oBCCCCbbCCCCBo",
		"oSBCCCCCCCCBSo",
		".oBBCCCCCCBBo.",
		"..ooBBBBBBoo..",
		"P...oooooo..Y.",
		"..G.......R...",
	},
	Palette = { o = OUTLINE, B = rgb(150, 210, 246), b = rgb(110, 176, 222), C = rgb(250, 242, 222), S = rgb(220, 222, 230), P = rgb(240, 92, 120), Y = rgb(250, 200, 60), G = rgb(120, 210, 110), R = rgb(172, 112, 222) },
} :: Sprite

Sprites.CarnivalConfetti = {
	Rows = {
		"P....B....Y.",
		"....Y....G..",
		".G.....R....",
		"......P...B.",
		"..Y.B....P..",
		"R......Y....",
		"...P.....G..",
		".B....G...R.",
		"....R.....Y.",
		"..G....B....",
		"bbbbbbbbbbbb",
		"kkkkkkkkkkkk",
	},
	Palette = { P = rgb(240, 92, 120), B = rgb(80, 190, 232), Y = rgb(250, 200, 60), G = rgb(120, 210, 110), R = rgb(172, 112, 222), b = rgb(214, 170, 120), k = rgb(186, 132, 88) },
} :: Sprite

Sprites.CarnivalStreamers = {
	Rows = {
		"kkkkkkkkkkkk",
		".P...B...Y..",
		"..P.B...Y...",
		".P...B...Y..",
		"..P.B...Y...",
		".P...B...Y..",
		"..P..B..Y...",
		".P....B..Y..",
		"..P...B.Y...",
		"......B.....",
	},
	Palette = { k = rgb(120, 78, 52), P = rgb(240, 92, 120), B = rgb(80, 190, 232), Y = rgb(250, 200, 60) },
} :: Sprite

Sprites.CarnivalWindowMasks = {
	Rows = {
		"oooooooooooo",
		"oW.oo.oo..Wo",
		"oWoMkMkMo.Wo",
		"oW.oMMMo..Wo",
		"oW..o.o...Wo",
		"ooooooooooo.",
		"oW...oo.oo.o",
		"oW..oYkYkYoo",
		"oW...oYYYo.o",
		"oW....o.o..o",
		"oooooooooooo",
	},
	Palette = { o = OUTLINE, W = rgb(190, 222, 240), M = rgb(240, 92, 120), Y = rgb(80, 190, 232), k = rgb(54, 40, 64) },
} :: Sprite

Sprites.CarnivalUmbrellas = {
	Rows = {
		".....oo.....",
		"...ooYYoo...",
		"..oRRYYGGo..",
		".oRRRYYGGGo.",
		"oBBRRYYGGRRo",
		"oooooooooooo",
		".....W......",
		".....W......",
		".....W......",
		".....W.R....",
		"......RR....",
	},
	Palette = { o = OUTLINE, R = rgb(232, 64, 72), Y = rgb(250, 204, 60), G = rgb(70, 170, 90), B = rgb(70, 140, 230), W = rgb(240, 236, 230) },
} :: Sprite

Sprites.JuninaCatHat = {
	Rows = {
		"....oooo....",
		"...oSSSSo...",
		"...oRRRRo...",
		"ooooSSSSoooo",
		"oSSSSsSSSSSo",
		".oooooooooo.",
		".oGGGGGGGGo.",
		".oGeGGGGeGo.",
		".oGGGpGGGGo.",
		"..oGGGGGGo..",
		"...oooooo...",
	},
	Palette = { o = OUTLINE, S = rgb(236, 200, 120), s = rgb(200, 158, 86), R = rgb(220, 64, 64), G = rgb(160, 160, 172), e = rgb(40, 30, 30), p = rgb(240, 140, 150) },
} :: Sprite

Sprites.JuninaCounterBasket = {
	Rows = {
		"....oooo....",
		"...o....o...",
		"..o.YgYg.o..",
		"..oYYgYYgo..",
		".oooooooooo.",
		".oSsSsSsSSo.",
		".oSSsSsSsSo.",
		"..oSSSSSSo..",
		"BWBWBWBWBWBW",
		"WBWBWBWBWBWB",
		"BWBWBWBWBWBW",
	},
	Palette = { o = OUTLINE, Y = rgb(250, 210, 80), g = rgb(130, 186, 96), S = rgb(236, 200, 120), s = rgb(200, 158, 86), B = rgb(96, 150, 220), W = rgb(250, 250, 246) },
} :: Sprite

Sprites.JuninaWallDaisies = {
	Rows = {
		".....YYY.....",
		".....YbY.....",
		".....YYY.....",
		".............",
		"..Y.Y........",
		".YYYYY...YYY.",
		"YYBBBYY.YBBBY",
		".YBbBY..YBbBY",
		"YYBBBYY.YBBBY",
		".YYYYY...YYY.",
		"..Y.Y........",
	},
	Palette = { Y = rgb(252, 204, 52), B = rgb(122, 76, 40), b = rgb(84, 50, 30) },
} :: Sprite

Sprites.JuninaRug = {
	Rows = {
		"YYYYYYYYYYYYYY",
		"YRRRRRRRRRRRRY",
		"YRBBRRRRRWWRRY",
		"YBYYBRGRRWYWRY",
		"YRBBRRRRRRWWRY",
		"YRRRRWWRRRRRRY",
		"YRGRWYWRRBBRRY",
		"YRRRRWWRRBYBRY",
		"YRRRRRRRRRBBRY",
		"YYYYYYYYYYYYYY",
	},
	Palette = { Y = rgb(250, 200, 60), R = rgb(214, 56, 64), B = rgb(90, 150, 230), W = rgb(252, 250, 246), G = rgb(70, 150, 90) },
} :: Sprite

Sprites.JuninaFlags = {
	Rows = {
		"kkkkkkkkkkkkkk",
		"oooo.oooo.oooo",
		"oRRo.oYYo.oBBo",
		"oRRo.oYYo.oBBo",
		"oRRo.oYYo.oBBo",
		"oRRo.oYYo.oBBo",
		"oooo.oooo.oooo",
		"o..o.o..o.o..o",
	},
	Palette = { o = OUTLINE, k = rgb(150, 110, 80), R = rgb(232, 76, 76), Y = rgb(250, 200, 60), B = rgb(80, 150, 230) },
} :: Sprite

Sprites.JuninaWindowBalloons = {
	Rows = {
		"oooooooooooo",
		"o..k....k..o",
		"o..o....o..o",
		"o.oRo..oBo.o",
		"ooRYRooBYBoo",
		"o.oRo..oBo.o",
		"o..o....o..o",
		"o..F....F..o",
		"o..........o",
		"oooooooooooo",
	},
	Palette = { o = OUTLINE, k = rgb(236, 220, 196), R = rgb(232, 76, 76), Y = rgb(250, 200, 60), B = rgb(80, 150, 230), F = rgb(255, 170, 70) },
} :: Sprite

-- toalhas e arranjos de mesa das festas: mesinha redonda vista de lado (tampo, barra e pé)
local TABLE_LEG = rgb(120, 76, 50)

Sprites.LoveTablecloth = {
	Rows = {
		"...oooooo...",
		".ooAARAAAoo.",
		"oAAAAAAARAAo",
		"oARAAAAAAAAo",
		"oBAAAARAAABo",
		"oBBAAAAAABBo",
		"oBBBBBBBBBBo",
		"oWBWBWBWBWBo",
		".oooooooooo.",
		".....kk.....",
		".....kk.....",
		"...kkkkkk...",
	},
	Palette = { o = OUTLINE, A = rgb(252, 204, 222), B = rgb(244, 170, 198), W = rgb(255, 246, 248), R = rgb(214, 40, 66), k = TABLE_LEG },
} :: Sprite

Sprites.LoveCenterpiece = {
	Rows = {
		"...oRRRo....",
		"..oRRrRRo...",
		"..oRrRRRo...",
		"...oRRRo....",
		"....oGo.....",
		"..LLoGo..F..",
		"....oGoLLf..",
		"...oooooo.c.",
		"...oWWWWo.c.",
		"..oWWWWWWoc.",
		"..oWwWWWWWWW",
		"...oooooo...",
	},
	Palette = { o = OUTLINE, R = rgb(226, 54, 78), r = rgb(150, 16, 36), G = rgb(70, 140, 80), L = rgb(110, 180, 96), W = rgb(250, 248, 244), w = rgb(220, 216, 214), c = rgb(252, 244, 226), F = rgb(255, 214, 96), f = rgb(255, 150, 60) },
} :: Sprite

Sprites.JuninaTablecloth = {
	Rows = {
		"...oooooo...",
		".ooRWRWRWoo.",
		"oWRWRWRWRWRo",
		"oRMRMRMRMRMo",
		"oWRWRWRWRWRo",
		"oRMRMRMRMRMo",
		"oMRMRMRMRMRo",
		"oRWRWRWRWRWo",
		".oooooooooo.",
		".....kk.....",
		".....kk.....",
		"...kkkkkk...",
	},
	Palette = { o = OUTLINE, R = rgb(210, 46, 54), M = rgb(238, 140, 140), W = rgb(255, 250, 238), k = TABLE_LEG },
} :: Sprite

Sprites.JuninaCenterpiece = {
	Rows = {
		"..Y.Y.Y.....",
		".YYYYYYY....",
		"YYYbbbYYY...",
		".YYbdbYY....",
		"YYYbbbYYY...",
		".YYYYYYY....",
		"..Y.G.Y.....",
		"..LLG.......",
		"...oGo...F..",
		"..oBBBo.FfF.",
		"..oBvBo.KfK.",
		"..ooooo.KKK.",
	},
	Palette = { o = OUTLINE, Y = rgb(252, 204, 52), b = rgb(122, 76, 40), d = rgb(84, 50, 30), B = rgb(70, 124, 214), v = rgb(46, 92, 176), G = rgb(84, 150, 70), L = rgb(110, 180, 90), F = rgb(255, 196, 70), f = rgb(255, 120, 40), K = rgb(120, 76, 46) },
} :: Sprite

Sprites.PatrickTablecloth = {
	Rows = {
		"...oooooo...",
		".ooGGYGGGoo.",
		"oGGGGGGGYGGo",
		"oGYGGGGGGGGo",
		"oDGGGGYGGGDo",
		"oDDGGGGGGDDo",
		"oDDDDDDDDDDo",
		"oYDYDYDYDYDo",
		".oooooooooo.",
		".....kk.....",
		".....kk.....",
		"...kkkkkk...",
	},
	Palette = { o = OUTLINE, G = rgb(80, 172, 100), D = rgb(50, 128, 72), Y = rgb(250, 206, 72), k = TABLE_LEG },
} :: Sprite

Sprites.PatrickCenterpiece = {
	Rows = {
		"....ooo.....",
		"...oGGGo....",
		".oooGLGooo..",
		"oGGGoGoGGGo.",
		"oGLGGgGGLGo.",
		".oGGGgGGGo..",
		"..ooo.ooo...",
		".....g......",
		"...ooooo....",
		"...oKYKo....",
		"..oKKKKKo...",
		"...ooooo....",
	},
	Palette = { o = OUTLINE, G = rgb(96, 176, 92), L = rgb(156, 214, 124), g = rgb(56, 128, 70), K = rgb(44, 42, 50), Y = rgb(250, 206, 72) },
} :: Sprite

Sprites.HalloweenTablecloth = {
	Rows = {
		"...oooooo...",
		".ooOOOOOOoo.",
		"oOOPPPPPPOOo",
		"oOPPPPPPPPOo",
		"oOOPPPPPPOOo",
		"oPOOOOOOOOPo",
		"oPPPPPPPPPPo",
		"oOOOOOOOOOOo",
		".oooooooooo.",
		".....kk.....",
		".....kk.....",
		"...kkkkkk...",
	},
	Palette = { o = OUTLINE, O = rgb(246, 140, 50), P = rgb(122, 72, 176), k = TABLE_LEG },
} :: Sprite

Sprites.HalloweenCenterpiece = {
	Rows = {
		"...s..s.....",
		"..sSs.Ss....",
		"...sSsS.s...",
		"....sSs.....",
		".oooooooooo.",
		"oKgGGgGGgGKo",
		".oKKKKKKKKo.",
		"oKKKKKKKKKKo",
		"oKKKKKKKkKKo",
		".oKKKKKKKKo.",
		"..oooooooo..",
		"..oK....Ko..",
	},
	Palette = { o = OUTLINE, K = rgb(64, 62, 72), k = rgb(96, 94, 106), G = rgb(120, 230, 90), g = rgb(190, 255, 150), s = rgb(170, 230, 150), S = rgb(120, 200, 110) },
} :: Sprite

Sprites.ChristmasTablecloth = {
	Rows = {
		"...oooooo...",
		".ooGGGGGGoo.",
		"oGGRRRRRRGGo",
		"oGRRRRRRRRGo",
		"oGGRRRRRRGGo",
		"oRGGGGGGGGRo",
		"oRRRRRRRRRRo",
		"oGGGGGGGGGGo",
		".oooooooooo.",
		".....kk.....",
		".....kk.....",
		"...kkkkkk...",
	},
	Palette = { o = OUTLINE, G = rgb(84, 150, 92), R = rgb(204, 52, 58), k = TABLE_LEG },
} :: Sprite

Sprites.ChristmasCenterpiece = {
	Rows = {
		".....Y......",
		"....YyY.....",
		".....Y......",
		"....oGo.....",
		"...oGRGo....",
		"...oGGGo....",
		"..oGLLYGo...",
		"..oGGGGGo...",
		".oGBGGGRGo..",
		".ooooKoooo..",
		"...oRRRo....",
		"...ooooo....",
	},
	Palette = { o = OUTLINE, G = rgb(84, 150, 92), L = rgb(140, 184, 104), R = rgb(220, 60, 60), B = rgb(110, 160, 230), Y = rgb(250, 206, 72), y = rgb(255, 248, 200), K = rgb(120, 80, 50) },
} :: Sprite

Sprites.EasterTablecloth = {
	Rows = {
		"...oooooo...",
		".ooBGYLPBoo.",
		"oPBGYLPBGYLo",
		"oPBGYLPBGYLo",
		"oPBGYLPBGYLo",
		"oPBGYLPBGYLo",
		"oPBGYLPBGYLo",
		"oPBGYLPBGYLo",
		".oooooooooo.",
		".....kk.....",
		".....kk.....",
		"...kkkkkk...",
	},
	Palette = { o = OUTLINE, P = rgb(244, 160, 196), B = rgb(140, 186, 240), G = rgb(150, 214, 166), Y = rgb(250, 220, 110), L = rgb(190, 160, 240), k = TABLE_LEG },
} :: Sprite

Sprites.EasterCenterpiece = {
	Rows = {
		"....oWo.....",
		"...oWwWo....",
		"..oPPoPPo...",
		"..oPpPpPo...",
		"...oPoPo....",
		"..oWWWWWo...",
		".oWWWWwWWo..",
		".oWhWWwWWo..",
		".oWhWWwWWo..",
		".oWWWWWWWo..",
		"..oWWWWWo...",
		"...ooooo....",
	},
	Palette = { o = OUTLINE, W = rgb(252, 252, 250), w = rgb(220, 222, 230), h = rgb(255, 255, 255), P = rgb(248, 172, 202), p = rgb(222, 120, 160) },
} :: Sprite

Sprites.CarnivalTablecloth = {
	Rows = {
		"...oooooo...",
		".ooPPYPPPoo.",
		"oPPbPPPPYPPo",
		"oPYPPgPPPPPo",
		"oDPPPPYPPrDo",
		"oDDPPPPPPDDo",
		"oDDDDDDDDDDo",
		"orYbgrYbgrYo",
		".oooooooooo.",
		".....kk.....",
		".....kk.....",
		"...kkkkkk...",
	},
	Palette = { o = OUTLINE, P = rgb(244, 140, 190), D = rgb(222, 110, 166), Y = rgb(255, 214, 60), b = rgb(80, 190, 232), g = rgb(120, 210, 110), r = rgb(240, 92, 120), k = TABLE_LEG },
} :: Sprite

Sprites.CarnivalCenterpiece = {
	Rows = {
		"....ooo.....",
		".oo.oBo.oo..",
		"oBGooGooGBo.",
		".ooYYkYYoo..",
		"..oYkYkYo...",
		"...kYkYk....",
		"....kkk.....",
		"....oko.....",
		"...oTTTo....",
		"..oTYYYTo...",
		"..oTTTTTo...",
		"...ooooo....",
	},
	Palette = { o = OUTLINE, B = rgb(40, 110, 200), G = rgb(60, 150, 100), Y = rgb(70, 150, 96), k = rgb(196, 176, 120), T = rgb(36, 128, 140) },
} :: Sprite

Sprites.HalloweenCatHorns = {
	Rows = {
		"..o......o..",
		".oRo....oRo.",
		".oRo....oRo.",
		"..oRo..oRo..",
		".oooooooooo.",
		".oGGGGGGGGo.",
		".oGeGGGGeGo.",
		".oGGGpGGGGo.",
		"..oGGGGGGo..",
		"...oooooo...",
	},
	Palette = { o = OUTLINE, R = rgb(220, 40, 48), G = rgb(160, 160, 172), e = rgb(40, 30, 30), p = rgb(240, 140, 150) },
} :: Sprite

Sprites.EasterCatEars = {
	Rows = {
		"...oo..oo...",
		"..oWWooWWo..",
		"..oWPooPWo..",
		"..oWPooPWo..",
		"..oWPooPWo..",
		".oooooooooo.",
		".oGGGGGGGGo.",
		".oGeGGGGeGo.",
		".oGGGpGGGGo.",
		"..oGGGGGGo..",
		"...oooooo...",
	},
	Palette = { o = OUTLINE, W = rgb(252, 250, 248), P = rgb(246, 176, 196), G = rgb(160, 160, 172), e = rgb(40, 30, 30), p = rgb(240, 140, 150) },
} :: Sprite

-- Metas da semana (botão e título do grupo na loja): calendário com estrela
Sprites.WeeklyGoals = {
	Rows = {
		"...o....o...",
		"oooRooooRooo",
		"oRRRRRRRRRRo",
		"oRRRRRRRRRRo",
		"oooooooooooo",
		"oWWWWYYWWWWo",
		"oWWWYYYYWWWo",
		"oWYYYYYYYYWo",
		"oWWYYYYYYWWo",
		"oWWYYWWYYWWo",
		"oWWWWWWWWWWo",
		"oooooooooooo",
	},
	Palette = { o = OUTLINE, R = rgb(232, 132, 128), W = rgb(252, 244, 228), Y = rgb(255, 200, 80) },
} :: Sprite

Sprites.WeeklyStarLights = {
	Rows = {
		"o..........o",
		".oo......oo.",
		"...oooooo...",
		"..s..s...s..",
		"..Y..s...Y..",
		".YWY.s..YWY.",
		"..Y..Y...Y..",
		"....YWY.....",
		".....Y......",
	},
	Palette = { o = rgb(120, 86, 62), s = rgb(200, 180, 150), Y = rgb(255, 200, 80), W = rgb(255, 244, 200) },
} :: Sprite

Sprites.WeeklyTrophy = {
	Rows = {
		"..oooooooo..",
		"ooYYWYYYYYoo",
		"oYoYWYYYYoYo",
		"oYoYYYYYYoYo",
		".ooYYYYYYoo.",
		"...oYYYYo...",
		"....oYYo....",
		"....oYYo....",
		"...oYYYYo...",
		"..oBBBBBBo..",
		"..oBBBBBBo..",
		"..oooooooo..",
	},
	Palette = { o = OUTLINE, Y = rgb(250, 206, 72), W = rgb(255, 246, 210), B = rgb(150, 96, 60) },
} :: Sprite

Sprites.WeeklyCatCrown = {
	Rows = {
		".o...oo...o.",
		"oYo.oYYo.oYo",
		"oYYoYYYYoYYo",
		"oYBYYRRYYGYo",
		"oooooooooooo",
		".oFFFFFFFFo.",
		".oFeFFFFeFo.",
		".oFFFpFFFFo.",
		"..oFFFFFFo..",
		"...oooooo...",
	},
	Palette = {
		o = OUTLINE,
		Y = rgb(250, 206, 72),
		R = rgb(220, 60, 80),
		B = rgb(90, 150, 230),
		G = rgb(110, 200, 130),
		F = rgb(160, 160, 172),
		e = rgb(40, 30, 30),
		p = rgb(240, 140, 150),
	},
} :: Sprite

------------------------------------------------------------------ amizade e histórias (shared/Stories)

-- balãozinho de fala: regular quer conversar
Sprites.Talk = {
	Rows = {
		"..oooooooo..",
		".oWWWWWWWWo.",
		"oWWWWWWWWWWo",
		"oWkkWkkWkkWo",
		"oWWWWWWWWWWo",
		".oWWWWWWWWo.",
		"..ooWWoooo..",
		"...oWo......",
		"...oo.......",
	},
	Palette = { o = OUTLINE, W = rgb(255, 252, 244), k = rgb(232, 132, 128) },
} :: Sprite

-- Rex, o dinossauro de pelúcia da Maduda
Sprites.RexPlush = {
	Rows = {
		"................",
		"........oooo....",
		".......oGGGGo...",
		".......oGkGGGo..",
		".......oGGGGGo..",
		".......oGGwwo...",
		"..o.o..oGGGo....",
		".oGoGooGGGGo....",
		"oGGGGGGGGGGGo...",
		"oGGGGGGGGGGGoo..",
		".oGGLLLLLGGGGGo.",
		"..oGLLLLLGGoooo.",
		"...oGGoGGGo.....",
		"...oGGooGGo.....",
		"...oooo.ooo.....",
		"................",
	},
	Palette = { o = OUTLINE, G = rgb(120, 196, 110), L = rgb(214, 236, 150), k = rgb(40, 30, 34), w = rgb(255, 252, 244) },
} :: Sprite

-- mural de cortiça (ícone da loja)
Sprites.FriendMural = {
	Rows = {
		"oooooooooooooooo",
		"offffffffffffffo",
		"ofccccccccccccfo",
		"ofcpppcccyyyccfo",
		"ofcprpcccyryccfo",
		"ofcpppcccyyyccfo",
		"ofcppcccccccccfo",
		"ofcccqqqqcccccfo",
		"ofcccqqrqqccccfo",
		"ofcccqqqqqccppfo",
		"ofccccccccccprfo",
		"ofccccccccccppfo",
		"offffffffffffffo",
		"oooooooooooooooo",
	},
	Palette = {
		o = OUTLINE,
		f = rgb(150, 100, 64),
		c = rgb(206, 156, 100),
		p = rgb(255, 252, 244),
		y = rgb(250, 226, 140),
		q = rgb(246, 190, 206),
		r = rgb(214, 70, 70),
	},
} :: Sprite

-- desenho da Maduda (caminho do chocolate): ela de laço rosa com bigode de chocolate e uma xícara
Sprites.MaduMenuChoco = {
	Rows = {
		"pppppppppppppppp",
		"pppRRppppppRRppp",
		"ppRRRRbbbbRRRRpp",
		"pppRRbHHHHbRRppp",
		"ppppbHHHHHHbpppp",
		"ppppbSSSSSSbpppp",
		"ppppbSkSSkSbpppp",
		"ppppbSSSSSSbpppp",
		"ppppbSccccSbpppp",
		"pppppbSSSSbppppp",
		"pppppRRRRRRppppp",
		"ppppRRRRRRRRpCCp",
		"ppppRRRRRRRRCmmC",
		"ppppRRRRRRRRpCCp",
		"pppppqqppqqppppp",
		"pppppppppppppppp",
	},
	Palette = {
		p = rgb(255, 252, 244),
		R = rgb(240, 130, 160),
		b = rgb(64, 40, 28),
		H = rgb(110, 72, 48),
		S = rgb(243, 204, 170),
		k = rgb(40, 30, 34),
		c = rgb(110, 60, 38),
		C = rgb(150, 170, 220),
		m = rgb(110, 60, 38),
		q = rgb(120, 150, 204),
	},
} :: Sprite

-- desenho da Maduda (caminho da canela): o Leite Triplo de chapéu de festa
Sprites.MaduMenuParty = {
	Rows = {
		"pppppppypppppppp",
		"ppppppyRyppppppp",
		"pppppRyRyRpppppp",
		"ppppyRyRyRyppppp",
		"pppRyRyRyRyRpppp",
		"ppoooooooooooppp",
		"ppoWWWWWWWWWoopp",
		"ppoWkWWWWWkWopop",
		"ppoWWWWWWWWWoppo",
		"ppoWWWmmmWWWoppo",
		"ppoWWWWWWWWWopop",
		"ppoccWWcWWccoopp",
		"ppoWWWWWWWWWoppp",
		"pppoooooooooppcp",
		"pcppppppppppppcp",
		"pppppcppppcppppp",
	},
	Palette = {
		p = rgb(255, 252, 244),
		o = rgb(90, 70, 60),
		W = rgb(250, 243, 228),
		k = rgb(40, 30, 34),
		m = rgb(232, 132, 128),
		c = rgb(176, 104, 58),
		R = rgb(240, 130, 160),
		y = rgb(250, 200, 60),
	},
} :: Sprite

-- presentes dos clientes amigos (ícones da loja e itens do mural)
-- quadro do café pintado pela Aretyssa: balcão, luzinhas e o barista pequenininho
Sprites.PaintingCafe = {
	Rows = {
		"oooooooooooooooo",
		"offffffffffffffo",
		"ofwwwwwwwwwwwwfo",
		"ofwywwywwywwywfo",
		"ofwwwwwwwwwwwwfo",
		"ofwwwwwkkwwwwwfo",
		"ofwwwwwssswwwwfo",
		"ofwwwwwrrrwwwwfo",
		"ofbbbbbbbbbbbbfo",
		"ofBBBBBBBBBBBBfo",
		"ofBBBBBBBBBBBBfo",
		"ofddddddddddddfo",
		"offffffffffffffo",
		"oooooooooooooooo",
	},
	Palette = {
		o = OUTLINE,
		f = rgb(170, 120, 70),
		w = rgb(250, 226, 190),
		y = rgb(255, 214, 110),
		k = rgb(64, 40, 28),
		s = rgb(243, 204, 170),
		r = rgb(214, 110, 100),
		b = rgb(232, 170, 90),
		B = rgb(176, 104, 58),
		d = rgb(196, 110, 70),
	},
} :: Sprite

-- pôr do sol (o caminho de volta da exposição)
Sprites.PaintingSunset = {
	Rows = {
		"oooooooooooooooo",
		"offffffffffffffo",
		"ofppppppppppppfo",
		"ofppppppppppppfo",
		"ofpppppyyyypppfo",
		"ofppppyyyyyyppfo",
		"ofrrrryyyyyyrrfo",
		"ofrrrrryyyyrrrfo",
		"ofmmmmmmmmmmmmfo",
		"ofggggmmmmggggfo",
		"ofggggggggggggfo",
		"ofggggggggggggfo",
		"offffffffffffffo",
		"oooooooooooooooo",
	},
	Palette = {
		o = OUTLINE,
		f = rgb(170, 120, 70),
		p = rgb(170, 140, 210),
		y = rgb(255, 214, 110),
		r = rgb(240, 130, 110),
		m = rgb(230, 160, 90),
		g = rgb(110, 150, 100),
	},
} :: Sprite

-- violão do Leonardo
Sprites.Guitar = {
	Rows = {
		"..........oo",
		".........oko",
		"........oko.",
		".......oko..",
		"......oko...",
		"..ooooko....",
		".oWWWWo.....",
		"oWWkkWWo....",
		"oWkkkkWo....",
		"oWWkkWWo....",
		"oWWWWWWo....",
		".oooooo.....",
	},
	Palette = { o = OUTLINE, k = rgb(110, 70, 46), W = rgb(214, 150, 80) },
} :: Sprite

-- caveira com velinhas (Zezo, Halloween)
Sprites.SkullCandles = {
	Rows = {
		"..y.......y.",
		"..o..oooo.o.",
		".ocooWWWWooc",
		".oc.oWWWWWoc",
		".ocoWkkWkkWo",
		".ocoWkkWkkWo",
		".ocoWWWkWWWo",
		".oc.oWWWWWo.",
		".oc..okokoo.",
		".oc..oooooc.",
		"oooooooooooo",
		"obbbbbbbbbbo",
	},
	Palette = { o = OUTLINE, y = rgb(255, 210, 90), c = rgb(250, 240, 220), W = rgb(245, 238, 224), k = rgb(40, 30, 34), b = rgb(120, 80, 60) },
} :: Sprite

-- dominó antigo do Seu Almeida
Sprites.Domino = {
	Rows = {
		"............",
		".oooo.......",
		".oWWo..oooo.",
		".okWo..oWWo.",
		".oWko..oWko.",
		".oooo..oooo.",
		".oWWo..okWo.",
		".okko..oWko.",
		".oWWo..okWo.",
		".oooo..oooo.",
		"............",
		"............",
	},
	Palette = { o = OUTLINE, W = rgb(250, 242, 222), k = rgb(40, 30, 34) },
} :: Sprite

-- tapete de crochê da Dona Cida
Sprites.CrochetRug = {
	Rows = {
		"....oooo....",
		"..oorrrroo..",
		".orrwwwwrro.",
		".orwwyywwro.",
		"orwwyppywwro",
		"orwypppypwro",
		"orwypppypwro",
		"orwwyppywwro",
		".orwwyywwro.",
		".orrwwwwrro.",
		"..oorrrroo..",
		"....oooo....",
	},
	Palette = { o = OUTLINE, r = rgb(214, 110, 120), w = rgb(250, 240, 226), y = rgb(250, 210, 110), p = rgb(150, 190, 220) },
} :: Sprite

-- pilha de livros da Juju
Sprites.BookPile = {
	Rows = {
		"............",
		"...oooooo...",
		"...oggggo...",
		"..oooooooo..",
		"..obbbbbbo..",
		".ooooooooo..",
		".orrrrrrro..",
		"..ooooooooo.",
		"..oyyyyyyyo.",
		".ooooooooooo",
		".oppppppppo.",
		".oooooooooo.",
	},
	Palette = { o = OUTLINE, g = rgb(110, 170, 110), b = rgb(110, 150, 210), r = rgb(214, 90, 90), y = rgb(240, 200, 90), p = rgb(200, 140, 200) },
} :: Sprite

-- palheta do Leonardo (mural)
Sprites.Pick = {
	Rows = {
		"pppppppppppppppp",
		"pppppppppppppppp",
		"ppppoooooooopppp",
		"pppoRRRRRRRRoppp",
		"pppoRRwwRRRRoppp",
		"pppoRwRRRRRRoppp",
		"ppppoRRRRRRopppp",
		"ppppoRRRRRRopppp",
		"pppppoRRRRoppppp",
		"pppppoRRRRoppppp",
		"ppppppoRRopppppp",
		"pppppppooppppppp",
		"pppppppppppppppp",
		"pppkkpkpkkpkpkpp",
		"pppppppppppppppp",
		"pppppppppppppppp",
	},
	Palette = { p = rgb(255, 252, 244), o = OUTLINE, R = rgb(214, 70, 70), w = rgb(250, 160, 150), k = rgb(120, 100, 90) },
} :: Sprite

-- desenho de abóbora do Zezo (mural, só no Halloween)
Sprites.Hw_Pumpkin = {
	Rows = {
		"pppppppppppppppp",
		"pppppppgpppppppp",
		"ppppppggpppppppp",
		"pppoooogoooopppp",
		"ppoOOOoOoOOOoppp",
		"poOOOOoOoOOOOopp",
		"poOkkOOOOOkkOopp",
		"poOkkOOOOOkkOopp",
		"poOOOOOkOOOOOopp",
		"poOkOkOkOkOkOopp",
		"poOOkOkOkOkOOopp",
		"ppoOOOOOOOOOoppp",
		"pppooooooooopppp",
		"pppppppppppppppp",
		"ppkkpkkkpkkpkkpp",
		"pppppppppppppppp",
	},
	Palette = { p = rgb(255, 252, 244), o = OUTLINE, O = rgb(240, 140, 50), k = rgb(40, 30, 34), g = rgb(90, 150, 80) },
} :: Sprite

return Sprites
