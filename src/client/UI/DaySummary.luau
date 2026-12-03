--!strict
-- Placar do fim do dia: faturamento, bebidas entregues, reviews divertidos,
-- XP subindo e — se subir de nível — uma tela de "você aprendeu receitas novas!".
-- Logo depois do Faturamento somar, toca um som de conquista (dia bom) ou um som triste, e depois os grilos da noite
-- (até o jogador clicar em "Começar Dia"); subir de nível toca uma fanfarra.

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Characters = require(ReplicatedStorage.Shared.Characters)
local Progression = require(ReplicatedStorage.Shared.Progression)
local Recipes = require(ReplicatedStorage.Shared.Recipes)
local Glass = require(script.Parent.Parent.Art.Glass)
local PixelArt = require(script.Parent.Parent.Art.PixelArt)
local Sprites = require(script.Parent.Parent.Art.Sprites)
local Sfx = require(script.Parent.Parent.Sfx)
local State = require(script.Parent.Parent.State)
local Reviews = require(script.Parent.Reviews)
local Theme = require(script.Parent.Theme)

local Children, OnEvent, peek = Fusion.Children, Fusion.OnEvent, Fusion.peek

export type Summary = {
	day: number,
	earned: number,
	tips: number,
	wrong: number,
	orders: { Reviews.DeliveredOrder },
	xpGained: number,
	levelBefore: number,
	xpBefore: number,
	levelAfter: number,
	xpAfter: number,
	friendsUp: { number }?, -- regulares que ganharam um coração inteiro hoje (shared/Stories)
}

local DaySummary = {}

-- dia bom = média das avaliações (estrelas do placar) a partir desta nota
DaySummary.GoodDayStars = 4
DaySummary.GoodSound = "rbxassetid://9048736215"
-- dia ruim: começo do "Sad Violin" (a faixa é longa: toca só BadLength s e some com fade)
DaySummary.BadSound = "rbxassetid://1844634063"
DaySummary.BadStart = 0.25 -- pula o silêncio do começo
DaySummary.BadLength = 6
DaySummary.GoodVolume = 0.292
DaySummary.BadVolume = 0.4
-- música do nível novo / receitas novas (aveludada: agudos abafados); a gravação é bem mais baixa que a
-- fanfarra antiga (1845399641), por isso o volume maior
DaySummary.LevelUpSound = "rbxassetid://140231021022259"
DaySummary.LevelUpVolume = 1
DaySummary.LevelUpSpeed = 1
-- ambiente noturno com grilos, em loop depois do som do fim do dia
-- (a gravação é bem mais baixa que as músicas, por isso o volume acima de 1)
DaySummary.NightSound = "rbxassetid://9112835836" -- grilo solitário, cricrilos espaçados e corujas
DaySummary.NightVolume = 5.1

local playerGui: PlayerGui

-- nota do dia (1-5): média das estrelas de cada pedido; pedido errado vale 1 estrela
function DaySummary.rating(summary: Summary): number
	local total = 0
	for _, o in summary.orders do
		total += if o.wrong then 1 else Reviews.stars(o.tier)
	end
	local rated = #summary.orders
	return if rated > 0 then math.floor(total / rated + 0.5) else 0
end

local function playSound(id: string, volume: number, speed: number?, soft: boolean?): Sound
	local sound = Instance.new("Sound")
	sound.Name = "DaySummarySound"
	sound.SoundId = id
	sound.Volume = volume
	sound.PlaybackSpeed = speed or 1
	if soft then
		local eq = Instance.new("EqualizerSoundEffect")
		eq.LowGain = -2
		eq.MidGain = 0
		eq.HighGain = -6
		eq.Parent = sound
	end
	sound.Parent = SoundService
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	sound:Play()
	return sound
end

local night: Sound? = nil
-- placar aberto esperando os grilos; o clique em "Começar Dia" cancela um início ainda pendente
local nightWanted = false

local function startNight()
	if night or not nightWanted then
		return
	end
	local sound = Instance.new("Sound")
	sound.Name = "NightAmbience"
	sound.SoundId = DaySummary.NightSound
	sound.Looped = true
	sound.Volume = 0
	sound.Parent = SoundService
	sound:Play()
	night = sound
	TweenService:Create(sound, TweenInfo.new(2.5, Enum.EasingStyle.Sine), { Volume = DaySummary.NightVolume }):Play()
end

-- some com os grilos (o jogador mandou começar o próximo dia)
function DaySummary.stopNight(fade: number?)
	nightWanted = false
	local sound = night
	if not sound then
		return
	end
	night = nil
	local t = TweenService:Create(sound, TweenInfo.new(fade or 2, Enum.EasingStyle.Sine), { Volume = 0 })
	t.Completed:Once(function()
		sound:Destroy()
	end)
	t:Play()
end

local function tween(inst: Instance, time: number, props: { [string]: any }, style: Enum.EasingStyle?, dir: Enum.EasingDirection?): Tween
	local t = TweenService:Create(inst, TweenInfo.new(time, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function popIn(inst: GuiObject, delay: number?)
	local scale = inst:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Scale = 0
	scale.Parent = inst
	task.delay(delay or 0, function()
		tween(scale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	end)
end

local function drinkGlass(drinkId: string): Frame
	local d = Recipes.Drinks[drinkId]
	local glass = Glass.new()
	glass:setPortions(Recipes.portions(drinkId))
	glass:setMix(if d.Mix then 1 else 0, 0)
	glass:setLevel(glass:targetLevel())
	return glass.Root
end

local function starsRow(count: number, height: UDim2, align: Enum.HorizontalAlignment?): Frame
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Size = height
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.Padding = UDim.new(0, 2)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.HorizontalAlignment = align or Enum.HorizontalAlignment.Left
	list.Parent = row
	for i = 1, 5 do
		-- quadrado que cabe tanto na altura quanto na largura da linha (5 estrelas nunca vazam)
		local holder = Instance.new("Frame")
		holder.BackgroundTransparency = 1
		holder.Size = UDim2.fromScale(0.18, 1)
		holder.LayoutOrder = i
		local square = Instance.new("UIAspectRatioConstraint")
		square.AspectRatio = 1
		square.Parent = holder
		PixelArt.draw(if i <= count then Sprites.Star else Sprites.StarOff).Parent = holder
		holder.Parent = row
	end
	return row
end

-- Xícara de XP: só o contorno, com o nível dentro; o verde enche conforme o XP,
-- com a superfície balançando como líquido (colunas finas seguindo uma onda).
local WAVE_COLUMNS = 28
local function xpCup(scope: any, fill: any, level: any, scale: UIScale): Frame
	local liquid = {}
	for i = 1, WAVE_COLUMNS do
		local col = Instance.new("Frame")
		col.BorderSizePixel = 0
		col.BackgroundColor3 = Theme.Sage
		col.AnchorPoint = Vector2.new(0, 1)
		col.Position = UDim2.fromScale((i - 1) / WAVE_COLUMNS, 1)
		liquid[i] = col
	end
	local body = scope:New("Frame")({
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.04, 0.1),
		Size = UDim2.fromScale(0.7, 0.84),
		ClipsDescendants = true,
		ZIndex = 2,
		[Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0.14, 0) }),
			scope:New("UIStroke")({ Thickness = 4, Color = Theme.Ink }),
			liquid,
		},
	})
	table.insert(
		scope,
		RunService.RenderStepped:Connect(function()
			local f = math.clamp(peek(fill) :: number, 0, 1)
			-- onda mais forte no meio do copo, quase parada vazio ou cheio
			local amp = 0.05 * math.sin(math.pi * f)
			local t = os.clock()
			for i, col in liquid do
				local h = if f <= 0.001 then 0 else math.clamp(f + amp * math.sin(t * 3.2 + i * 0.45), 0, 1)
				col.Size = UDim2.new(1 / WAVE_COLUMNS, 1, h, 0)
			end
		end)
	)
	return scope:New("Frame")({
		Name = "Cup",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0.03, 0.5),
		Size = UDim2.fromScale(1.1, 0.86),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		[Children] = {
			scale,
			body,
			-- asa
			scope:New("Frame")({
				Name = "Handle",
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.74, 0.3),
				Size = UDim2.fromScale(0.22, 0.38),
				[Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
					scope:New("UIStroke")({ Thickness = 4, Color = Theme.Ink }),
				},
			}),
			scope:New("TextLabel")({
				Name = "Level",
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.12, 0.3),
				Size = UDim2.fromScale(0.54, 0.5),
				ZIndex = 3,
				Font = Theme.Font,
				TextScaled = true,
				TextColor3 = Theme.Ink,
				Text = scope:Computed(function(use)
					return tostring(use(level))
				end),
				[Children] = scope:New("UIStroke")({ Thickness = 2, Color = Theme.Paper }),
			}),
		},
	})
end

local function panel(scope: any, props: { [string]: any }): Frame
	local children = props[Children] or {}
	props[Children] = {
		scope:New("UICorner")({ CornerRadius = UDim.new(0, 10) }),
		scope:New("UIStroke")({ Thickness = 3, Color = Theme.Ink }),
		children,
	}
	props.BackgroundColor3 = props.BackgroundColor3 or Theme.PaperShade
	return scope:New("Frame")(props)
end

local function label(scope: any, text: any, props: { [string]: any }): TextLabel
	props.BackgroundTransparency = 1
	props.Font = props.Font or Theme.Font
	props.TextScaled = true
	props.TextColor3 = props.TextColor3 or Theme.Ink
	props.Text = text
	return scope:New("TextLabel")(props)
end

------------------------------------------------------------------ tela de desbloqueio

local function confetti(parent: GuiObject, amount: number)
	local rng = Random.new()
	local colors = { Theme.Mustard, Theme.Rose, Theme.Sage, Theme.Paper, Color3.fromRGB(150, 196, 226) }
	for i = 1, amount do
		task.delay(i * 0.02, function()
			local c = Instance.new("Frame")
			c.BorderSizePixel = 0
			c.BackgroundColor3 = colors[rng:NextInteger(1, #colors)]
			c.Size = UDim2.fromOffset(rng:NextInteger(8, 14), rng:NextInteger(8, 14))
			c.AnchorPoint = Vector2.new(0.5, 0.5)
			local x = rng:NextNumber(0.05, 0.95)
			c.Position = UDim2.fromScale(x, -0.05)
			c.ZIndex = 40
			c.Parent = parent
			local t = TweenService:Create(c, TweenInfo.new(rng:NextNumber(1.6, 2.6), Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.fromScale(x + rng:NextNumber(-0.1, 0.1), 1.05),
				Rotation = rng:NextNumber(-540, 540),
			})
			t.Completed:Once(function()
				c:Destroy()
			end)
			t:Play()
		end)
	end
end

type UnlockKind = "drink" | "ingredient" | "shop" | "modifier" | "upgradeTier" | "radio" | "catColor" | "wallColor"

local UNLOCK_TAGS = {
	drink = { "NOVA RECEITA!", Theme.Rose },
	ingredient = { "NOVO INGREDIENTE!", Theme.Sage },
	shop = { "NA LOJA!", Theme.Mustard },
	modifier = { "PEDIDO ESPECIAL!", Color3.fromRGB(150, 130, 200) },
	upgradeTier = { "MELHORIA!", Theme.Mustard },
	radio = { "NOVA ESTAÇÃO!", Color3.fromRGB(110, 160, 200) },
	catColor = { "NOVA PELAGEM!", Theme.Rose },
	wallColor = { "NOVA COR!", Theme.Sage },
}

-- amostra da parede (faixa de cima + reboco) para o card de cor nova
local function wallSwatch(id: string): Frame
	local color = Catalog.WallColors[id]
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.Size = UDim2.fromScale(0.8, 0.8)
	f.SizeConstraint = Enum.SizeConstraint.RelativeYY
	f.BackgroundColor3 = color.Plaster
	f.BorderSizePixel = 0
	Theme.corner(f, 0.15)
	Theme.stroke(f, 3)
	local shade = Instance.new("Frame")
	shade.BorderSizePixel = 0
	shade.Size = UDim2.fromScale(1, 0.2)
	shade.BackgroundColor3 = color.Shade
	shade.Parent = f
	return f
end

local function unlockCard(scope: any, kind: UnlockKind, id: string, order: number, width: number, tier: number?): Frame
	local art: GuiObject
	local title: string
	local subtitle: string
	if kind == "drink" then
		art = drinkGlass(id)
		title = Recipes.Drinks[id].Name
		subtitle = Recipes.describe(id) .. " · " .. Recipes.mixText(id)
	elseif kind == "ingredient" then
		art = PixelArt.ingredient(id)
		title = Recipes.Ingredients[id].Name
		subtitle = if Recipes.inTray(id) then "Novo na bandeja de especiarias!" else "Novo ingrediente na bancada!"
	elseif kind == "modifier" then
		art = PixelArt.draw(Sprites.Spoon)
		title = Recipes.Modifiers[id].Name
		subtitle = "Clientes vão pedir. Paga +25%!"
	elseif kind == "upgradeTier" then
		local u = Catalog.Upgrades[id]
		art = PixelArt.draw((Sprites :: any)[u.Icon])
		title = u.Name
		subtitle = `Degrau {tier} liberado na loja!`
	elseif kind == "radio" then
		art = PixelArt.draw(Sprites.Radio)
		title = Catalog.RadioStations[tonumber(id) :: number].Name
		subtitle = "Nova estação no rádio!"
	elseif kind == "catColor" then
		art = PixelArt.draw(Sprites.Cat)
		title = `Gatinho {string.lower(Catalog.CatColors[id].Name)}`
		subtitle = "Nova cor no pop-up do gatinho!"
	elseif kind == "wallColor" then
		art = wallSwatch(id)
		title = Catalog.WallColors[id].Name
		subtitle = "Nova cor para as paredes!"
	else
		local item: any = Catalog.Upgrades[id]
			or Catalog.Pastries[id]
			or Catalog.Decor[id]
			or Catalog.Themes[id]
			or (if id == Catalog.WallPaint.Id then Catalog.WallPaint else nil)
		art = PixelArt.draw((Sprites :: any)[item.Icon])
		title = item.Name
		subtitle = "Disponível na loja!"
	end

	local card = panel(scope, {
		Name = id,
		LayoutOrder = order,
		BackgroundColor3 = Theme.Paper,
		Size = UDim2.fromScale(width, 1),
		[Children] = {
			scope:New("UIAspectRatioConstraint")({ AspectRatio = 0.72 }),
			scope:New("Frame")({
				Name = "Tag",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.fromScale(0.8, 0.11),
				BackgroundColor3 = UNLOCK_TAGS[kind][2],
				ZIndex = 3,
				[Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
					scope:New("UIStroke")({ Thickness = 3, Color = Theme.Ink }),
					label(scope, UNLOCK_TAGS[kind][1], {
						Position = UDim2.fromScale(0.05, 0.15),
						Size = UDim2.fromScale(0.9, 0.7),
						TextColor3 = Theme.Paper,
						ZIndex = 4,
					}),
				},
			}),
			scope:New("Frame")({
				Name = "Art",
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.12, 0.1),
				Size = UDim2.fromScale(0.76, 0.52),
				[Children] = art,
			}),
			label(scope, title, {
				Position = UDim2.fromScale(0.06, 0.64),
				Size = UDim2.fromScale(0.88, 0.13),
			}),
			label(scope, subtitle, {
				Position = UDim2.fromScale(0.06, 0.79),
				Size = UDim2.fromScale(0.88, 0.14),
				TextColor3 = Theme.WoodDark,
				TextWrapped = true,
			}),
		},
	})
	return card
end

local function showLevelUp(scope: any, parent: GuiObject, levelBefore: number, levelAfter: number, onClose: () -> ())
	playSound(DaySummary.LevelUpSound, DaySummary.LevelUpVolume, DaySummary.LevelUpSpeed, true)

	local rays = scope:New("Frame")({
		Name = "Rays",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromScale(1.6, 1.6),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
	})
	for i = 0, 11 do
		local r = Instance.new("Frame")
		r.BorderSizePixel = 0
		r.AnchorPoint = Vector2.new(0.5, 0.5)
		r.Position = UDim2.fromScale(0.5, 0.5)
		r.Size = UDim2.fromScale(0.05, 1)
		r.Rotation = i * 15
		r.BackgroundColor3 = if i % 2 == 0 then Theme.Mustard else Theme.Paper
		r.BackgroundTransparency = 0.82
		r.Parent = rays
	end

	-- tudo o que o novo nível liberou: receitas, ingredientes, pedidos especiais, loja (inclui temas e o kit
	-- de tintas), degraus de melhoria, estações do rádio, pelagens do gatinho e cores das paredes
	local entries = Progression.rewardsBetween(levelBefore, levelAfter)
	local width = math.min(0.22, 0.95 / math.max(#entries, 1) - 0.02)
	local cards = {}
	for i, e in entries do
		table.insert(cards, unlockCard(scope, e.kind :: UnlockKind, e.id, i, width, e.tier))
	end

	local banner = label(scope, `NÍVEL {levelAfter}!`, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.13),
		Size = UDim2.fromScale(0.6, 0.13),
		TextColor3 = Theme.Mustard,
		ZIndex = 5,
		[Children] = scope:New("UIStroke")({ Thickness = 5, Color = Theme.Ink }),
	})
	local caption = label(scope, if #cards > 0 then "Você aprendeu coisas novas:" else "Continue assim, barista!", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.23),
		Size = UDim2.fromScale(0.6, 0.05),
		TextColor3 = Theme.Paper,
		ZIndex = 5,
	})

	local closeButton = scope:New("TextButton")({
		Name = "Close",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.88),
		Size = UDim2.fromScale(0.2, 0.09),
		BackgroundColor3 = Theme.SageDark,
		Font = Theme.Font,
		Text = "Oba!",
		TextScaled = true,
		TextColor3 = Theme.Paper,
		ZIndex = 6,
		[Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0.3, 0) }),
			scope:New("UIStroke")({ Thickness = 3, Color = Theme.Ink, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
			scope:New("UIPadding")({ PaddingTop = UDim.new(0.15, 0), PaddingBottom = UDim.new(0.15, 0) }),
		},
	})

	local overlay = scope:New("Frame")({
		Name = "LevelUp",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(30, 20, 24),
		BackgroundTransparency = 1,
		ZIndex = 30,
		ClipsDescendants = true,
		Parent = parent,
		[Children] = {
			rays,
			banner,
			caption,
			scope:New("Frame")({
				Name = "Cards",
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.54),
				Size = UDim2.fromScale(0.94, 0.5),
				ZIndex = 5,
				[Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0.025, 0),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					cards,
				},
			}),
			closeButton,
		},
	})

	tween(overlay, 0.3, { BackgroundTransparency = 0.25 })
	popIn(banner, 0.1)
	popIn(caption, 0.35)
	for i, card in cards do
		popIn(card, 0.6 + i * 0.25)
		card.Rotation = -8
		task.delay(0.6 + i * 0.25, function()
			tween(card, 0.5, { Rotation = 0 }, Enum.EasingStyle.Back)
		end)
	end
	popIn(closeButton, 0.9 + #cards * 0.25)
	confetti(overlay, 60)

	local spin = RunService.RenderStepped:Connect(function(dt)
		rays.Rotation += dt * 12
	end)

	local closed = false
	closeButton.Activated:Connect(function()
		if closed then
			return
		end
		closed = true
		spin:Disconnect()
		overlay:Destroy()
		onClose()
	end)
end

------------------------------------------------------------------ placar

function DaySummary.init(gui: PlayerGui)
	playerGui = gui
	-- carrega as músicas do placar já na entrada e deixa os Sounds parados no SoundService: sem isso cada
	-- som novo só começava a baixar/carregar quando o placar abria e a música entrava atrasada
	local folder = Instance.new("Folder")
	folder.Name = "DaySummaryPreload"
	local list = {}
	for _, id in { DaySummary.GoodSound, DaySummary.BadSound, DaySummary.LevelUpSound, DaySummary.NightSound, Sfx.Sounds.CoinsCount.Id } do
		local sound = Instance.new("Sound")
		sound.SoundId = id
		sound.Volume = 0
		sound.Parent = folder
		table.insert(list, sound)
	end
	folder.Parent = SoundService
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(list)
		end)
	end)
end

function DaySummary.show(summary: Summary, onContinue: () -> ())
	local scope = Fusion.scoped(Fusion)

	local avgStars = DaySummary.rating(summary)
	local good = avgStars >= DaySummary.GoodDayStars
	nightWanted = true
	-- clique em "Começar Dia" com a animação rodando: pula tudo (inclusive a música)
	local wantContinue = false
	-- música do placar (dia bom ou ruim): entra logo depois do som do Faturamento somando
	local musicStarted = false
	local function startMusic()
		if musicStarted or not nightWanted or wantContinue then
			return
		end
		musicStarted = true
		local sting = playSound(if good then DaySummary.GoodSound else DaySummary.BadSound, if good then DaySummary.GoodVolume else DaySummary.BadVolume, 1, true)
		if not good then
			sting.TimePosition = DaySummary.BadStart
			-- corte manual: o Ended não dispara, então os grilos entram depois do fade
			task.delay(DaySummary.BadLength, function()
				if sting.Parent then
					local fade = TweenService:Create(sting, TweenInfo.new(0.6), { Volume = 0 })
					fade.Completed:Once(function()
						sting:Destroy()
						startNight()
					end)
					fade:Play()
				end
			end)
		end
		-- grilos depois do som (ou logo, se o som não carregar)
		sting.Ended:Once(startNight)
		task.delay(9, startNight)
	end

	-- saldo total: começa no que havia antes do dia e recebe vendas e gorjetas
	local totalMoney = peek(State.Money) :: number
	local moneyBefore = math.max(0, totalMoney - summary.earned)
	local shownMoney = scope:Value(moneyBefore)
	local gainText = scope:Value("")
	local gainScale = scope:New("UIScale")({ Scale = 0 })
	local xpLevel = scope:Value(summary.levelBefore)
	local xpFill = scope:Value(summary.xpBefore / Progression.xpToNext(summary.levelBefore))
	local xpText = scope:Value("")
	local continueVisible = scope:Value(false)

	-- bebidas e doces entregues, um card por item na ordem dos pedidos (os errados/incompletos num card avermelhado)
	local tiles = {}
	local tileOrder = 0
	local function addTile(id: string, wrong: boolean, art: Frame, name: string)
		tileOrder += 1
		local tile = panel(scope, {
			Name = if wrong then `{id}Wrong` else id,
			LayoutOrder = tileOrder,
			BackgroundColor3 = if wrong then Theme.Paper:Lerp(Theme.Rose, 0.35) else Theme.Paper,
			[Children] = {
				scope:New("Frame")({
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.1, 0.04),
					Size = UDim2.fromScale(0.8, 0.58),
					[Children] = art,
				}),
				label(scope, name, {
					Position = UDim2.fromScale(0.05, 0.64),
					Size = UDim2.fromScale(0.9, 0.3),
					TextWrapped = true,
					TextColor3 = if wrong then Color3.fromRGB(180, 40, 40) else nil,
				}),
			},
		})
		table.insert(tiles, tile)
	end
	local function pastryArt(id: string): Frame
		local art = PixelArt.draw((Sprites :: any)[Catalog.Pastries[id].Icon])
		art.Size = UDim2.fromScale(0.85, 0.85)
		return art
	end
	for _, o in summary.orders do
		if Recipes.Drinks[o.drink] then
			-- quitute errado com a bebida certa: só o card do quitute fica vermelho
			addTile(o.drink, o.wrong and o.problem ~= "WrongPastry", drinkGlass(o.drink), Recipes.Drinks[o.drink].Name)
		end
		if o.pastry and Catalog.Pastries[o.pastry] then
			addTile(o.pastry, not o.pastryOk, pastryArt(o.pastry), Catalog.Pastries[o.pastry].Name)
		end
	end
	-- 7 por linha em até 3 linhas (a grade desce até o fim do card: o nível fica embaixo dos comentários);
	-- com mais itens, mais colunas e cards menores até tudo caber
	local gridCols = 7
	while math.ceil(#tiles / gridCols) * 0.311 * 7 / gridCols > 1 do
		gridCols += 1
	end
	local gridShrink = 7 / gridCols

	-- reviews (com coração novo de amizade, a primeira linha é dele: "A Maduda gosta mais de você")
	local reviewCards = {}
	local friends = {}
	for _, i in summary.friendsUp or {} do
		local r = Characters.Regulars[i]
		if r then
			table.insert(friends, `{if r.She then "a" else "o"} {r.Name}`)
		end
	end
	if #friends > 0 then
		local names = table.concat(friends, ", ", 1, #friends - 1) .. (if #friends > 1 then " e " else "") .. friends[#friends]
		local text = string.upper(string.sub(names, 1, 1)) .. string.sub(names, 2) .. (if #friends > 1 then " gostam" else " gosta") .. " mais de você"
		local heart = PixelArt.draw(Sprites.Heart)
		heart.AnchorPoint = Vector2.new(0, 0.5)
		heart.Position = UDim2.fromScale(0.04, 0.5)
		heart.Size = UDim2.fromScale(0.5, 0.5)
		heart.SizeConstraint = Enum.SizeConstraint.RelativeYY
		table.insert(
			reviewCards,
			panel(scope, {
				Name = "Friends",
				LayoutOrder = 0,
				BackgroundColor3 = Color3.fromRGB(253, 236, 240),
				Size = UDim2.fromScale(1, 0.31),
				[Children] = {
					heart,
					label(scope, text, {
						Position = UDim2.fromScale(0.2, 0.18),
						Size = UDim2.fromScale(0.76, 0.4),
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),
					label(scope, "Um coração de amizade a mais", {
						Position = UDim2.fromScale(0.2, 0.6),
						Size = UDim2.fromScale(0.76, 0.22),
						TextXAlignment = Enum.TextXAlignment.Left,
						TextColor3 = Theme.WoodDark,
					}),
				},
			})
		)
	end
	for i, review in Reviews.generate(summary.orders, if #friends > 0 then 2 else 3) do
		local stars = starsRow(review.Stars, UDim2.fromScale(0.5, 0.22))
		stars.Position = UDim2.fromScale(0.04, 0.08)
		local tag = nil
		if review.Tag then
			tag = scope:New("Frame")({
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(0.97, 0.06),
				Size = UDim2.fromScale(0.26, 0.24),
				BackgroundColor3 = if review.Tag == "CRÍTICO" then Color3.fromRGB(150, 40, 60) else Theme.Sage,
				[Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0.4, 0) }),
					scope:New("UIStroke")({ Thickness = 2, Color = Theme.Ink }),
					label(scope, review.Tag, {
						Position = UDim2.fromScale(0.06, 0.12),
						Size = UDim2.fromScale(0.88, 0.76),
						TextColor3 = Theme.Paper,
					}),
				},
			})
		end
		local card = panel(scope, {
			Name = `Review{i}`,
			LayoutOrder = i,
			BackgroundColor3 = Theme.Paper,
			Size = UDim2.fromScale(1, 0.31),
			[Children] = {
				stars,
				tag or {},
				label(scope, `"{review.Text}"`, {
					Position = UDim2.fromScale(0.04, 0.32),
					Size = UDim2.fromScale(0.92, 0.42),
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					Font = Enum.Font.Gotham,
				}),
				label(scope, `— {review.Name}`, {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.fromScale(0.96, 0.76),
					Size = UDim2.fromScale(0.6, 0.18),
					TextXAlignment = Enum.TextXAlignment.Right,
					TextColor3 = Theme.WoodDark,
				}),
			},
		})
		table.insert(reviewCards, card)
	end

	local moon = PixelArt.draw(Sprites.Moon)
	moon.AnchorPoint = Vector2.new(0, 0)
	moon.Position = UDim2.fromScale(0, 0)
	moon.Size = UDim2.fromScale(1, 1)
	moon.SizeConstraint = Enum.SizeConstraint.RelativeYY

	local ratingStars = starsRow(avgStars, UDim2.fromScale(0.9, 0.26), Enum.HorizontalAlignment.Center)
	ratingStars.AnchorPoint = Vector2.new(0.5, 0)
	ratingStars.Position = UDim2.fromScale(0.5, 0.56)

	local coin = PixelArt.draw(Sprites.Coin)
	coin.AnchorPoint = Vector2.new(0, 0.5)
	coin.Position = UDim2.fromScale(0.06, 0.68)
	coin.Size = UDim2.fromScale(0.3, 0.3)
	coin.SizeConstraint = Enum.SizeConstraint.RelativeYY

	local function stat(title: string, order: number, content: { any }): Frame
		return panel(scope, {
			Name = title,
			LayoutOrder = order,
			BackgroundColor3 = Theme.Paper,
			Size = UDim2.fromScale(0.4825, 1),
			[Children] = {
				label(scope, title, {
					Position = UDim2.fromScale(0.05, 0.1),
					Size = UDim2.fromScale(0.9, 0.3),
					TextColor3 = Theme.WoodDark,
				}),
				content,
			},
		})
	end

	local levelBadgeScale = scope:New("UIScale")({ Scale = 1 })
	local nextButton = scope:New("TextButton")({
		Name = "Next",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromScale(0.26, 0.72),
		BackgroundColor3 = Theme.SageDark,
		Font = Theme.Font,
		TextScaled = true,
		TextColor3 = Theme.Paper,
		Text = `Começar Dia {summary.day + 1}  >`,
		Visible = continueVisible,
		[Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0.3, 0) }),
			scope:New("UIStroke")({ Thickness = 3, Color = Theme.Ink, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
			scope:New("UIPadding")({
				PaddingTop = UDim.new(0.22, 0),
				PaddingBottom = UDim.new(0.22, 0),
				PaddingLeft = UDim.new(0.06, 0),
				PaddingRight = UDim.new(0.06, 0),
			}),
		},
	})

	local card = scope:New("Frame")({
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 1.6),
		Size = UDim2.fromScale(0.84, 0.88),
		BackgroundColor3 = Theme.Wood,
		[Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, 16) }),
			scope:New("UIStroke")({ Thickness = 4, Color = Theme.Ink }),
			scope:New("UISizeConstraint")({ MaxSize = Vector2.new(1180, 780) }),
			scope:New("Frame")({
				Name = "Inner",
				Position = UDim2.fromOffset(12, 12),
				Size = UDim2.new(1, -24, 1, -24),
				BackgroundColor3 = Theme.WoodLight,
				[Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 12) }),
					scope:New("UIPadding")({
						PaddingTop = UDim.new(0.03, 0),
						PaddingBottom = UDim.new(0.03, 0),
						PaddingLeft = UDim.new(0.025, 0),
						PaddingRight = UDim.new(0.025, 0),
					}),
					-- cabeçalho
					scope:New("Frame")({
						Name = "Header",
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 0.1),
						[Children] = {
							moon,
							label(scope, `Fim do Dia {summary.day}`, {
								Position = UDim2.fromScale(0.07, 0),
								Size = UDim2.fromScale(0.5, 1),
								TextXAlignment = Enum.TextXAlignment.Left,
							}),
							label(scope, "O café fechou. Hora de descansar!", {
								AnchorPoint = Vector2.new(1, 0.5),
								Position = UDim2.fromScale(1, 0.55),
								Size = UDim2.fromScale(0.42, 0.45),
								TextXAlignment = Enum.TextXAlignment.Right,
								TextColor3 = Theme.WoodDark,
							}),
						},
					}),
					-- coluna esquerda: números + bebidas
					scope:New("Frame")({
						Name = "Left",
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0, 0.14),
						Size = UDim2.fromScale(0.48, 0.64),
						[Children] = {
							scope:New("Frame")({
								Name = "Stats",
								BackgroundTransparency = 1,
								Size = UDim2.fromScale(1, 0.3),
								[Children] = {
									scope:New("UIListLayout")({
										FillDirection = Enum.FillDirection.Horizontal,
										Padding = UDim.new(0.035, 0),
										SortOrder = Enum.SortOrder.LayoutOrder,
									}),
									stat("Faturamento", 1, {
										coin,
										-- o que está entrando agora: vendas, depois gorjetas
										label(scope, gainText, {
											Position = UDim2.fromScale(0.05, 0.84),
											Size = UDim2.fromScale(0.9, 0.13),
											TextColor3 = Theme.SageDark,
											[Children] = gainScale,
										}),
										label(scope, scope:Computed(function(use)
											return `${use(shownMoney)}`
										end), {
											Position = UDim2.fromScale(0.34, 0.45),
											Size = UDim2.fromScale(0.62, 0.45),
											TextXAlignment = Enum.TextXAlignment.Left,
										}),
									}),
									stat("Avaliação", 2, { ratingStars }),
								},
							}),
							label(scope, "Bebidas e quitutes entregues", {
								Position = UDim2.fromScale(0, 0.35),
								Size = UDim2.fromScale(1, 0.08),
								TextXAlignment = Enum.TextXAlignment.Left,
							}),
							scope:New("Frame")({
								Name = "Drinks",
								BackgroundTransparency = 1,
								Position = UDim2.fromScale(0, 0.46),
								-- passa da coluna e vai até o fim do card (o rodapé da esquerda ficou livre)
								Size = UDim2.fromScale(1, 0.884),
								[Children] = {
									scope:New("UIGridLayout")({
										CellSize = UDim2.fromScale(0.13 * gridShrink, 0.287 * gridShrink),
										CellPadding = UDim2.fromScale(0.015 * gridShrink, 0.024 * gridShrink),
										SortOrder = Enum.SortOrder.LayoutOrder,
									}),
									tiles,
								},
							}),
						},
					}),
					-- coluna direita: reviews
					scope:New("Frame")({
						Name = "Right",
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0.52, 0.14),
						Size = UDim2.fromScale(0.48, 0.64),
						[Children] = {
							label(scope, "O que os clientes disseram", {
								Size = UDim2.fromScale(1, 0.08),
								TextXAlignment = Enum.TextXAlignment.Left,
							}),
							scope:New("Frame")({
								Name = "Reviews",
								BackgroundTransparency = 1,
								Position = UDim2.fromScale(0, 0.1),
								Size = UDim2.fromScale(1, 0.9),
								[Children] = {
									scope:New("UIListLayout")({
										Padding = UDim.new(0.02, 0),
										SortOrder = Enum.SortOrder.LayoutOrder,
									}),
									reviewCards,
								},
							}),
						},
					}),
					-- rodapé: XP + botão, os dois embaixo dos comentários (mesmo começo e mesmo fim da coluna da
					-- direita), deixando o lado esquerdo livre para a grade de entregues
					scope:New("Frame")({
						Name = "Footer",
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0, 0.82),
						Size = UDim2.fromScale(1, 0.18),
						[Children] = {
							panel(scope, {
								Name = "XP",
								BackgroundColor3 = Theme.Paper,
								AnchorPoint = Vector2.new(0, 0.5),
								Position = UDim2.fromScale(0.52, 0.5),
								Size = UDim2.fromScale(0.2, 0.86),
								[Children] = {
									xpCup(scope, xpFill, xpLevel, levelBadgeScale),
									label(scope, scope:Computed(function(use)
										return `Nível {use(xpLevel)}`
									end), {
										Position = UDim2.fromScale(0.54, 0.16),
										Size = UDim2.fromScale(0.42, 0.36),
										TextXAlignment = Enum.TextXAlignment.Left,
									}),
									label(scope, xpText, {
										Position = UDim2.fromScale(0.54, 0.56),
										Size = UDim2.fromScale(0.42, 0.28),
										TextXAlignment = Enum.TextXAlignment.Left,
										TextColor3 = Theme.SageDark,
									}),
								},
							}),
							nextButton,
						},
					}),
				},
			}),
		},
	})

	local gui = scope:New("ScreenGui")({
		Name = "DaySummary",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 20,
		Parent = playerGui,
		[Children] = {
			scope:New("Frame")({
				Name = "Dim",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.fromRGB(20, 14, 20),
				BackgroundTransparency = 0.45,
			}),
			card,
		},
	}) :: ScreenGui

	-- esconde os itens que vão aparecer em sequência
	for _, item in { tiles, reviewCards } do
		for _, inst in item do
			local s = Instance.new("UIScale")
			s.Scale = 0
			s.Parent = inst
		end
	end

	-- O botão aparece assim que o placar entra (antes ele só surgia no fim de toda a animação, ~10 s,
	-- e se algo travasse a sequência nunca aparecia). Clicar com a animação ainda rodando pula direto
	-- pro fim: mostra a tela de nível novo (se houver) e, ao fechá-la, começa o dia.
	local skipping = false
	local sequenceDone = false
	local levelUpOpen = false
	local continued = false
	local function continueDay()
		if continued then
			return
		end
		continued = true
		DaySummary.stopNight(2)
		tween(card, 0.4, { Position = UDim2.fromScale(0.5, 1.6) }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		task.delay(0.35, function()
			onContinue()
			task.delay(1, function()
				gui:Destroy()
				Fusion.doCleanup(scope)
			end)
		end)
	end
	local function revealNext()
		if not peek(continueVisible) then
			continueVisible:set(true)
			popIn(nextButton)
		end
	end
	nextButton.Activated:Connect(function()
		if levelUpOpen then
			return
		end
		if sequenceDone then
			continueDay()
		else
			skipping = true
			wantContinue = true
		end
	end)

	-- espera que some quando o jogador pula a animação (task.wait roda mesmo com a janela sem renderizar)
	local function pause(t: number)
		if not skipping then
			task.wait(t)
		end
	end

	-- sequência de animação
	local function sequence()
		tween(card, 0.6, { Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Back)
		task.wait(0.6)
		revealNext()

		-- faturamento: o saldo recebe as vendas e depois as gorjetas
		local function countUp(from: number, amount: number, text: string, duration: number)
			gainText:set(text)
			if skipping then
				shownMoney:set(from + amount)
				gainScale.Scale = 1
				return
			end
			if amount > 0 then
				-- o valor entra no caixa junto com a contagem (abaixo do som de êxito/dia ruim)
				Sfx.play("CoinsCount")
			end
			gainScale.Scale = 0
			tween(gainScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
			local t0 = os.clock()
			while true do
				local a = if skipping then 1 else math.min(1, (os.clock() - t0) / duration)
				shownMoney:set(from + math.floor(amount * (1 - (1 - a) ^ 3)))
				if a >= 1 then
					break
				end
				task.wait()
			end
			pause(0.35)
		end
		local sales = summary.earned - summary.tips
		countUp(moneyBefore, sales, `+${sales} em vendas`, 1.2)
		if summary.tips > 0 then
			countUp(moneyBefore + sales, summary.tips, `+${summary.tips} em gorjetas`, 0.7)
		end
		startMusic()

		for i, t in tiles do
			local s = t:FindFirstChildOfClass("UIScale") :: UIScale
			if skipping then
				s.Scale = 1
			else
				task.delay((i - 1) * 0.08, function()
					tween(s, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
				end)
			end
		end
		pause(0.3 + #tiles * 0.08)

		for _, r in reviewCards do
			local s = r:FindFirstChildOfClass("UIScale") :: UIScale
			if skipping then
				s.Scale = 1
			else
				tween(s, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
				pause(0.7)
			end
		end

		-- XP enchendo (pode atravessar vários níveis)
		xpText:set(`+{summary.xpGained} XP`)
		local level, xp, remaining = summary.levelBefore, summary.xpBefore, summary.xpGained
		while remaining > 0 and not skipping do
			local need = Progression.xpToNext(level)
			local step = math.min(remaining, need - xp)
			local from, to = xp / need, (xp + step) / need
			local dur = 0.4 + 0.8 * (to - from)
			local s0 = os.clock()
			while true do
				local a = if skipping then 1 else math.min(1, (os.clock() - s0) / dur)
				xpFill:set(from + (to - from) * a)
				if a >= 1 then
					break
				end
				task.wait()
			end
			xp += step
			remaining -= step
			if xp >= need then
				level += 1
				xp = 0
				xpLevel:set(level)
				xpFill:set(0)
				levelBadgeScale.Scale = 1.5
				tween(levelBadgeScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
				pause(0.25)
			end
		end
		-- valores finais (também cobre o pulo no meio da conta)
		xpLevel:set(summary.levelAfter)
		xpFill:set(summary.xpAfter / Progression.xpToNext(summary.levelAfter))

		pause(0.4)
	end

	task.spawn(function()
		local ok, err = xpcall(sequence, debug.traceback)
		if not ok then
			warn("[DaySummary] animação do placar falhou:", err)
			card.Position = UDim2.fromScale(0.5, 0.5)
		end
		startMusic()
		sequenceDone = true
		local function afterLevelUp()
			levelUpOpen = false
			revealNext()
			if wantContinue then
				continueDay()
			end
		end
		if summary.levelAfter > summary.levelBefore then
			levelUpOpen = true
			local shown = pcall(showLevelUp, scope, gui :: any, summary.levelBefore, summary.levelAfter, afterLevelUp)
			if not shown then
				afterLevelUp()
			end
		else
			afterLevelUp()
		end
	end)
end

return DaySummary
