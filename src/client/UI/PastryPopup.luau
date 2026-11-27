--!strict
-- Pop-up do forno: quando o cliente pede doce, abre no centro da tela ANTES do preparo da bebida.
-- O jogador escolhe na bandeja qualquer quitute e arrasta (ou toca) até o forno -> o ponteiro
-- corre pela barra -> "Tirar!" na hora certa. Se não for o quitute do pedido, o forno até assa,
-- mas na entrega conta como pedido errado (o servidor compara), não importa o ponto.
-- Zona verde = perfeito, amarela = ok, começo = cru, fim = queimado.
-- O ponteiro começa na velocidade base do quitute e acelera pela barra seguindo o perfil do
-- quitute (Shared.OvenSpeedProfiles: 5 curvas, 3 quitutes em cada).
-- Ao clicar "Tirar!" toca o som de acerto ou de erro, a mensagem aparece um instante e o doce é
-- entregue sozinho, seja qual for o resultado (não dá pra assar de novo). O servidor aplica a punição:
-- cru/queimado não paga o quitute; quitute errado conta como pedido errado.
-- O X (só antes de o doce entrar no forno) fecha sem o doce: o cliente paga só a bebida.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local OvenSpeedProfiles = require(ReplicatedStorage.Shared.OvenSpeedProfiles)
local PixelArt = require(script.Parent.Parent.Art.PixelArt)
local Sprites = require(script.Parent.Parent.Art.Sprites)
local Pause = require(script.Parent.Parent.Pause)
local Sfx = require(script.Parent.Parent.Sfx)
local State = require(script.Parent.Parent.State)
local Theme = require(script.Parent.Theme)

local Children, OnEvent, peek = Fusion.Children, Fusion.OnEvent, Fusion.peek
local Quality = Catalog.PastryQuality

-- zonas da barra (fração do tempo de forno)
local RAW_END = 0.5
local PERFECT_START, PERFECT_END = 0.62, 0.82
local BURN_START = 0.9
-- dificuldade: a velocidade do ponteiro sobe ao longo da barra conforme o perfil do quitute
-- (OvenSpeedProfiles), sempre partindo de 1.0x no começo de cada fornada

local AUTO_DELIVER_DELAY = 0.8 -- tempo para ler "Perfeito!" / "Tá bom!" antes de entregar sozinho
local BAD_DELIVER_DELAY = 1.6 -- cru, queimado ou quitute errado: um pouco mais pra ler o aviso

-- No celular (toque sem mouse) os doces da bandeja ficam 35% maiores. As cartas já ocupam
-- o máximo que cabe na bandeja, então o pop-up inteiro cresce 35% (sem passar da tela)
-- e a bandeja, proporcional, dá cartas 35% maiores. No computador fica igual.
local ICON_SCALE = if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then 1.35 else 1
local PANEL_MIN = Vector2.new(360, 260)
local TRAY_PAD = math.round(6 * ICON_SCALE) -- espaços da bandeja crescem junto, pra proporção ficar igual

type Status = "idle" | "flying" | "baking" | "done"

local PastryPopup = {}

local scope = Fusion.scoped(Fusion)
local visible = scope:Value(false)
local pastryId = scope:Value("") -- quitute que o cliente pediu
local bakedId = scope:Value("") -- quitute que o jogador escolheu e pôs no forno ("" = nenhum ainda)
local status = scope:Value("idle" :: Status)
local quality = scope:Value(Quality.Skipped)
local needle = scope:Value(0)
local message = scope:Value("")
local lastTick = 0 -- relógio (Pause.clock) do último passo do ponteiro
local bakeToken = 0 -- muda a cada fornada, invalida entregas automáticas antigas

local finishCallback: ((quality: number, baked: string) -> ())? = nil

local gui: ScreenGui
local dragGui: ScreenGui -- o doce arrastado fica numa tela própria, por cima de tudo
local panel: Frame
local ovenFrame: Frame
local tray: Frame
local trayGrid: UIGridLayout
local pastryHolder: Frame
local titleIcon: Frame -- imagem do quitute pedido, ao lado de "Pedido:"

------------------------------------------------------------------ ponteiro

local function pointerPosition(input: InputObject): Vector2
	local inset = GuiService:GetGuiInset()
	return Vector2.new(input.Position.X, input.Position.Y) + inset
end

local function inside(g: GuiObject, p: Vector2, margin: number?): boolean
	local m = margin or 0
	local a, s = g.AbsolutePosition, g.AbsoluteSize
	return p.X >= a.X - m and p.Y >= a.Y - m and p.X <= a.X + s.X + m and p.Y <= a.Y + s.Y + m
end

-- Segue um ponteiro (mouse ou toque) até soltar. No toque escuta também o próprio
-- InputObject e os eventos Touch*, porque no celular nem sempre o InputChanged chega.
-- No toque só vale o dedo que começou o arrasto (cada dedo tem o seu InputObject):
-- outro dedo, ou o toque passando por outra carta, não mexe nem solta este doce.
local function trackPointer(input: InputObject, onMove: (Vector2) -> (), onEnd: (Vector2) -> ())
	local touch = input.UserInputType == Enum.UserInputType.Touch
	local last = pointerPosition(input)
	local finished = false
	local conns: { RBXScriptConnection } = {}
	local function move(i: InputObject)
		-- a posição do evento de soltar não é confiável no celular: fica a do último movimento
		if not finished and i.UserInputState ~= Enum.UserInputState.End and i.UserInputState ~= Enum.UserInputState.Cancel then
			last = pointerPosition(i)
			onMove(last)
		end
	end
	local function stop()
		if finished then
			return
		end
		finished = true
		for _, c in conns do
			c:Disconnect()
		end
		onEnd(last)
	end
	local function released(): boolean
		return input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel
	end
	table.insert(conns, UserInputService.InputChanged:Connect(function(i)
		if i == input or (not touch and i.UserInputType == Enum.UserInputType.MouseMovement) then
			move(i)
		end
	end))
	table.insert(conns, UserInputService.InputEnded:Connect(function(i)
		if i == input or (if touch then released() else i.UserInputType == Enum.UserInputType.MouseButton1) then
			stop()
		end
	end))
	if touch then
		table.insert(conns, UserInputService.TouchMoved:Connect(function(i)
			if i == input then
				move(i)
			end
		end))
		-- se o fim deste dedo se perder, qualquer toque soltando confere o estado dele
		table.insert(conns, UserInputService.TouchEnded:Connect(function(i)
			if i == input or released() then
				stop()
			end
		end))
		table.insert(conns, input.Changed:Connect(function(prop)
			if prop == "Position" then
				move(input)
			elseif prop == "UserInputState" and input.UserInputState ~= Enum.UserInputState.Begin and input.UserInputState ~= Enum.UserInputState.Change then
				stop()
			end
		end))
	end
end

local function isPress(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function tween(inst: Instance, time: number, props: { [string]: any }): Tween
	local t = TweenService:Create(inst, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function shake(g: GuiObject)
	task.spawn(function()
		for _, a in { 4, -3, 2, 0 } do
			tween(g, 0.05, { Rotation = a })
			task.wait(0.05)
		end
	end)
end

------------------------------------------------------------------ forno

-- o quitute no forno não é o do pedido
local function wrongPick(): boolean
	local baked = peek(bakedId)
	return baked ~= "" and baked ~= peek(pastryId)
end

local function showInOven(id: string?)
	pastryHolder:ClearAllChildren()
	if id then
		PixelArt.draw((Sprites :: any)[Catalog.Pastries[id].Icon], 3).Parent = pastryHolder
	end
end

local close: (q: number) -> ()

local function finish(q: number)
	bakeToken += 1
	-- porta do forno abrindo para tirar o doce
	Sfx.play("OvenOut")
	quality:set(q)
	status:set("done")
	local wrong = wrongPick()
	if wrong then
		message:set("Não era esse quitute! Vai contar como pedido errado")
	elseif q == Quality.Perfect then
		message:set("Perfeito!")
	elseif q == Quality.Ok then
		message:set("Tá bom!")
	elseif q == Quality.Raw then
		message:set("Ainda cru... o cliente não vai pagar o quitute")
	else
		message:set("Queimou! O cliente não vai pagar o quitute")
	end
	shake(panel)
	-- som do resultado: acerto (perfeito/ok com o quitute certo) ou erro (cru/queimado/quitute errado)
	local bad = Catalog.isBadPastry(q) or wrong
	Sfx.play(if bad then "BakeBad" else "BakeGood")
	-- entrega sozinho depois de mostrar o resultado, certo ou errado
	local token = bakeToken
	task.delay(if bad then BAD_DELIVER_DELAY else AUTO_DELIVER_DELAY, function()
		if token == bakeToken and peek(status) == "done" then
			close(q)
		end
	end)
end

local function startBake(id: string)
	bakedId:set(id)
	showInOven(id)
	-- assadeira entra na grade e a porta fecha
	Sfx.play("OvenIn")
	task.delay(0.25, function()
		if peek(status) == "baking" then
			Sfx.play("OvenDoor")
		end
	end)
	needle:set(0)
	message:set("")
	lastTick = Pause.clock()
	status:set("baking")
end

local function takeOut()
	if peek(status) ~= "baking" then
		return
	end
	local t = peek(needle)
	if t >= PERFECT_START and t <= PERFECT_END then
		finish(Quality.Perfect)
	elseif t >= RAW_END and t < BURN_START then
		finish(Quality.Ok)
	elseif t < RAW_END then
		finish(Quality.Raw)
	else
		finish(Quality.Burnt)
	end
end

local function reset()
	bakeToken += 1
	status:set("idle")
	quality:set(Quality.Skipped)
	bakedId:set("")
	needle:set(0)
	message:set("Escolha o quitute e arraste até o forno")
	showInOven(nil)
end

function close(q: number)
	if not peek(visible) then
		return
	end
	visible:set(false)
	if q ~= Quality.Skipped then
		-- o doce vai pro prato no balcão (toca na hora do clique / da entrega automática)
		Sfx.play("Plate")
	end
	local cb = finishCallback
	finishCallback = nil
	if cb then
		cb(q, if q ~= Quality.Skipped then peek(bakedId) else "")
	end
end

------------------------------------------------------------------ bandeja de doces

local TAP_DISTANCE = 12 -- até aqui o arrasto conta como toque simples
local dragMoved = false
local dragCard: GuiObject? = nil -- carta sendo arrastada: um doce por vez

local function makeGhost(id: string, card: GuiObject): Frame
	local ghost = Instance.new("Frame")
	ghost.Name = "Ghost"
	ghost.BackgroundTransparency = 1
	ghost.AnchorPoint = Vector2.new(0.5, 0.5)
	ghost.Size = UDim2.fromOffset(card.AbsoluteSize.X * 0.9, card.AbsoluteSize.X * 0.9)
	ghost.ZIndex = 20
	PixelArt.draw((Sprites :: any)[Catalog.Pastries[id].Icon], 20).Parent = ghost
	ghost.Parent = dragGui
	return ghost
end

-- Toque simples numa carta: o doce escolhido voa sozinho até o forno (qualquer um, até o errado)
local function tapCard(id: string, card: GuiObject)
	if peek(status) ~= "idle" or dragMoved or (dragCard ~= nil and dragCard ~= card) then
		return
	end
	status:set("flying")
	local ghost = makeGhost(id, card)
	local from = card.AbsolutePosition + card.AbsoluteSize / 2
	local to = ovenFrame.AbsolutePosition + ovenFrame.AbsoluteSize / 2
	ghost.Position = UDim2.fromOffset(from.X, from.Y)
	tween(ghost, 0.25, { Position = UDim2.fromOffset(to.X, to.Y) }).Completed:Once(function()
		ghost:Destroy()
		if peek(status) == "flying" and peek(visible) then
			startBake(id)
		end
	end)
end

local function beginDrag(id: string, input: InputObject, card: GuiObject)
	-- só um toque novo começa arrasto, e nunca enquanto outro doce está na mão
	if peek(status) ~= "idle" or dragCard or input.UserInputState ~= Enum.UserInputState.Begin then
		return
	end
	dragCard = card
	local ghost = makeGhost(id, card)
	local start = pointerPosition(input)
	ghost.Position = UDim2.fromOffset(start.X, start.Y)
	dragMoved = false

	trackPointer(input, function(p)
		ghost.Position = UDim2.fromOffset(p.X, p.Y)
		if (p - start).Magnitude > TAP_DISTANCE then
			dragMoved = true
		end
	end, function(_p)
		-- libera depois do Activated desta mesma soltura (que ainda pode chegar)
		task.defer(function()
			if dragCard == card then
				dragCard = nil
			end
		end)
		-- decide pelo doce que o jogador está vendo (o fantasma), não pela posição do evento
		local p = ghost.AbsolutePosition + ghost.AbsoluteSize / 2
		if not dragMoved then
			-- foi só um toque: quem resolve é o Activated da carta
			ghost:Destroy()
			return
		end
		if peek(status) == "idle" and inside(ovenFrame, p, ovenFrame.AbsoluteSize.Y * 0.25) then
			ghost:Destroy()
			startBake(id)
			return
		end
		local home = card.AbsolutePosition + card.AbsoluteSize / 2
		tween(ghost, 0.2, { Position = UDim2.fromOffset(home.X, home.Y), Size = UDim2.fromOffset(0, 0) }).Completed:Once(function()
			ghost:Destroy()
		end)
	end)
end

local function makeCard(id: string, order: number): GuiObject
	local pastry = Catalog.Pastries[id]
	local art = PixelArt.draw((Sprites :: any)[pastry.Icon])
	art.Size = UDim2.fromScale(0.8, 0.8)
	local card
	card = scope:New("TextButton")({
		Name = id,
		Text = "",
		AutoButtonColor = true,
		LayoutOrder = order,
		BackgroundColor3 = Theme.Paper,
		[Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0.14, 0) }),
			scope:New("UIStroke")({ Thickness = 2, Color = Theme.Ink, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
			scope:New("Frame")({
				Name = "Art",
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.1, 0.04),
				Size = UDim2.fromScale(0.8, 0.66),
				[Children] = art,
			}),
			scope:New("TextLabel")({
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.05, 0.72),
				Size = UDim2.fromScale(0.9, 0.24),
				Font = Theme.Font,
				TextScaled = true,
				TextColor3 = Theme.Ink,
				Text = pastry.Name,
			}),
		},
		[OnEvent("InputBegan")] = function(input: InputObject)
			if isPress(input) then
				beginDrag(id, input, card)
			end
		end,
		[OnEvent("Activated")] = function()
			tapCard(id, card)
		end,
	})
	-- o doce é item de jogo: o som é o do forno
	card:SetAttribute("NoClickSound", true)
	return card
end

-- Bandeja sem rolagem (no celular a rolagem roubava o toque do arrastar):
-- escolhe o número de colunas que deixa as cartas maiores cabendo todas.
local CARD_ASPECT = 0.85
local CARD_SCALE = 0.9 -- cartas 10% menores que o máximo que cabe
local function layoutTray()
	local count = 0
	for _, c in tray:GetChildren() do
		if c:IsA("GuiObject") then
			count += 1
		end
	end
	local pad = TRAY_PAD
	local w, h = tray.AbsoluteSize.X - 2 * pad, tray.AbsoluteSize.Y - 2 * pad
	local best = 0
	for cols = 1, math.max(count, 1) do
		local rows = math.ceil(count / cols)
		local cw = (w - pad * (cols - 1)) / cols
		local ch = (h - pad * (rows - 1)) / rows
		best = math.max(best, math.min(cw, ch * CARD_ASPECT))
	end
	local cell = math.max(16, math.floor(best * CARD_SCALE))
	trayGrid.CellSize = UDim2.fromOffset(cell, math.floor(cell / CARD_ASPECT))
end

local function fillTray()
	for _, c in tray:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	local owned = peek(State.Owned)
	for i, id in Catalog.PastryOrder do
		if owned[id] or id == peek(pastryId) then
			makeCard(id, i).Parent = tray
		end
	end
	layoutTray()
end

------------------------------------------------------------------ montagem

local function zone(x0: number, x1: number, color: Color3): Frame
	return scope:New("Frame")({
		BorderSizePixel = 0,
		Position = UDim2.fromScale(x0, 0),
		Size = UDim2.fromScale(x1 - x0, 1),
		BackgroundColor3 = color,
	})
end

local function button(props: { [any]: any }): TextButton
	local children = props[Children] or {}
	props[Children] = {
		scope:New("UICorner")({ CornerRadius = UDim.new(0.3, 0) }),
		scope:New("UIStroke")({ Thickness = 3, Color = Theme.Ink, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		scope:New("UIPadding")({ PaddingTop = UDim.new(0.16, 0), PaddingBottom = UDim.new(0.16, 0), PaddingLeft = UDim.new(0.04, 0), PaddingRight = UDim.new(0.04, 0) }),
		children,
	}
	props.AutoButtonColor = true
	props.Font = Theme.Font
	props.TextScaled = true
	props.TextColor3 = props.TextColor3 or Theme.Paper
	return scope:New("TextButton")(props) :: TextButton
end

function PastryPopup.init(playerGui: PlayerGui)
	local scale = scope:Spring(
		scope:Computed(function(use)
			return if use(visible) then 1 else 0.85
		end),
		28,
		0.7
	)
	local glow = scope:Computed(function(use)
		return if use(status) == "baking" then 0.35 else 1
	end)
	local bad = scope:Computed(function(use)
		local baked = use(bakedId)
		local wrong = baked ~= "" and baked ~= use(pastryId)
		return use(status) == "done" and (Catalog.isBadPastry(use(quality)) or wrong)
	end)

	local titleText = scope:Computed(function(use)
		return if use(pastryId) ~= "" then "Pedido:" else "Forno"
	end)
	-- largura do rótulo proporcional à altura, pra imagem do quitute ficar logo depois do texto
	local titleAspect = scope:Computed(function(use)
		local size = TextService:GetTextSize(use(titleText), 100, Theme.Font, Vector2.new(10000, 10000))
		return size.X / size.Y * 1.04
	end)
	titleIcon = scope:New("Frame")({
		Name = "Icon",
		LayoutOrder = 2,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		[Children] = scope:New("UIAspectRatioConstraint")({ AspectRatio = 1, DominantAxis = Enum.DominantAxis.Height }),
	}) :: Frame

	local ovenArt = PixelArt.draw(Sprites.Oven)
	pastryHolder = scope:New("Frame")({
		Name = "Pastry",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.56),
		Size = UDim2.fromScale(0.36, 0.36),
		ZIndex = 3,
	}) :: Frame

	ovenFrame = scope:New("Frame")({
		Name = "Oven",
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.44, 0.17),
		Size = UDim2.fromScale(0.52, 0.42),
		[Children] = {
			ovenArt,
			scope:New("Frame")({
				Name = "Glow",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.56),
				Size = UDim2.fromScale(0.34, 0.3),
				BackgroundColor3 = Color3.fromRGB(255, 200, 90),
				BackgroundTransparency = glow,
				ZIndex = 2,
			}),
			pastryHolder,
		},
		-- tocar no forno também tira o doce
		[OnEvent("InputBegan")] = function(input: InputObject)
			if isPress(input) then
				takeOut()
			end
		end,
	}) :: Frame

	tray = scope:New("Frame")({
		Name = "Tray",
		BackgroundColor3 = Theme.PaperShade,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.04, 0.17),
		Size = UDim2.fromScale(0.36, 0.79),
		[Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, 8) }),
			scope:New("UIPadding")({
				PaddingTop = UDim.new(0, TRAY_PAD),
				PaddingBottom = UDim.new(0, TRAY_PAD),
				PaddingLeft = UDim.new(0, TRAY_PAD),
				PaddingRight = UDim.new(0, TRAY_PAD),
			}),
		},
	}) :: Frame
	trayGrid = scope:New("UIGridLayout")({
		CellPadding = UDim2.fromOffset(TRAY_PAD, TRAY_PAD),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = tray,
	}) :: UIGridLayout
	tray:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutTray)

	-- tamanho mínimo do pop-up (no celular 35% maior, mas nunca maior que a tela)
	local minSize = scope:Value(PANEL_MIN)
	if ICON_SCALE ~= 1 then
		local function fitMin()
			local camera = workspace.CurrentCamera
			local view = if camera then camera.ViewportSize else Vector2.new(1e4, 1e4)
			local want = PANEL_MIN * ICON_SCALE
			minSize:set(Vector2.new(math.min(want.X, view.X * 0.96), math.min(want.Y, view.Y * 0.94)))
		end
		local viewConn: RBXScriptConnection?
		local function watchCamera()
			if viewConn then
				viewConn:Disconnect()
			end
			local camera = workspace.CurrentCamera
			viewConn = if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(fitMin) else nil
			fitMin()
		end
		workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
		watchCamera()
	end

	panel = scope:New("Frame")({
		Name = "Panel",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.6 * ICON_SCALE, 0.6 * ICON_SCALE),
		BackgroundColor3 = Theme.Wood,
		[Children] = {
			scope:New("UISizeConstraint")({ MinSize = minSize }),
			scope:New("UIScale")({ Scale = scale }),
			scope:New("UICorner")({ CornerRadius = UDim.new(0, 14) }),
			scope:New("UIStroke")({ Thickness = 4, Color = Theme.Ink }),
			scope:New("Frame")({
				Name = "Inner",
				BackgroundColor3 = Theme.Paper,
				Position = UDim2.fromOffset(8, 8),
				Size = UDim2.new(1, -16, 1, -16),
				[Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 10) }),
					-- "Pedido:" + a imagem do quitute na altura do texto: mais fácil de achar na bandeja
					scope:New("Frame")({
						Name = "Title",
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0.04, 0.03),
						Size = UDim2.fromScale(0.78, 0.11),
						[Children] = {
							scope:New("UIListLayout")({
								FillDirection = Enum.FillDirection.Horizontal,
								VerticalAlignment = Enum.VerticalAlignment.Center,
								SortOrder = Enum.SortOrder.LayoutOrder,
								Padding = UDim.new(0, 6),
							}),
							scope:New("TextLabel")({
								Name = "Label",
								LayoutOrder = 1,
								BackgroundTransparency = 1,
								Size = UDim2.fromScale(1, 1),
								Font = Theme.Font,
								TextScaled = true,
								TextXAlignment = Enum.TextXAlignment.Left,
								TextColor3 = Theme.Ink,
								Text = titleText,
								[Children] = scope:New("UIAspectRatioConstraint")({
									AspectRatio = titleAspect,
									DominantAxis = Enum.DominantAxis.Height,
								}),
							}),
							titleIcon,
						},
					}),
					button({
						Name = "Close",
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -6, 0, 6),
						Size = UDim2.fromScale(0.1, 0.12),
						BackgroundColor3 = Theme.Rose,
						Text = "X",
						-- depois que o doce entra no forno não dá pra desistir: o resultado vale
						Visible = scope:Computed(function(use)
							local s = use(status)
							return s == "idle" or s == "flying"
						end),
						[Children] = scope:New("UIAspectRatioConstraint")({ AspectRatio = 1 }),
						[OnEvent("Activated")] = function()
							local s = peek(status)
							if s == "idle" or s == "flying" then
								close(Quality.Skipped)
							end
						end,
					}),
					tray,
					ovenFrame,
					scope:New("Frame")({
						Name = "Bar",
						Position = UDim2.fromScale(0.46, 0.62),
						Size = UDim2.fromScale(0.48, 0.06),
						BackgroundColor3 = Theme.PaperShade,
						[Children] = {
							scope:New("UIStroke")({ Thickness = 2, Color = Theme.Ink }),
							zone(0, RAW_END, Color3.fromRGB(214, 206, 196)),
							zone(RAW_END, PERFECT_START, Theme.Mustard),
							zone(PERFECT_START, PERFECT_END, Theme.Sage),
							zone(PERFECT_END, BURN_START, Theme.Mustard),
							zone(BURN_START, 1, Color3.fromRGB(90, 60, 50)),
							scope:New("Frame")({
								Name = "Needle",
								BorderSizePixel = 0,
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = scope:Computed(function(use)
									return UDim2.fromScale(use(needle), 0.5)
								end),
								Size = UDim2.new(0, 6, 1.8, 0),
								BackgroundColor3 = Theme.Ink,
								ZIndex = 3,
								-- contorno claro: o ponteiro aparece até em cima da zona escura (queimado)
								[Children] = scope:New("UIStroke")({ Thickness = 2, Color = Theme.Paper, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
							}),
						},
					}),
					scope:New("TextLabel")({
						Name = "Message",
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0.44, 0.7),
						Size = UDim2.fromScale(0.52, 0.09),
						Font = Theme.Font,
						TextScaled = true,
						TextColor3 = scope:Computed(function(use)
							return if use(bad) then Theme.Rose else Theme.SageDark
						end),
						Text = message,
					}),
					button({
						Name = "Main",
						-- "Tirar!" tem a porta do forno e o som de acerto/erro: sem pop
						[Fusion.Attribute("NoClickSound")] = true,
						Position = UDim2.fromScale(0.44, 0.82),
						Size = UDim2.fromScale(0.52, 0.14),
						Visible = scope:Computed(function(use)
							return use(status) == "baking"
						end),
						BackgroundColor3 = Theme.Rose,
						Text = "Tirar!",
						[OnEvent("Activated")] = takeOut,
					}),
				},
			}),
		},
	}) :: Frame

	gui = scope:New("ScreenGui")({
		Name = "CafePastry",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 8,
		Enabled = visible,
		Parent = playerGui,
		[Children] = {
			-- escurece o fundo e segura os cliques
			scope:New("TextButton")({
				Name = "Dim",
				Text = "",
				AutoButtonColor = false,
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.5,
			}),
			panel,
		},
	}) :: ScreenGui
	dragGui = scope:New("ScreenGui")({
		Name = "CafePastryDrag",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 9,
		Enabled = visible,
		Parent = playerGui,
	}) :: ScreenGui
	-- o fundo escuro só segura os cliques: sem pop
	local dim = gui:FindFirstChild("Dim") :: GuiButton
	dim:SetAttribute("NoClickSound", true)

	RunService.RenderStepped:Connect(function()
		if peek(status) ~= "baking" then
			return
		end
		local id = peek(bakedId)
		if id == "" then
			return
		end
		-- integra a posição: velocidade base (1 / BakeTime) x multiplicador do perfil na posição atual
		local now = Pause.clock()
		local dt = math.max(now - lastTick, 0)
		lastTick = now
		local p = peek(needle)
		local t = p + dt * OvenSpeedProfiles.multiplier(id, p) / Catalog.Pastries[id].BakeTime
		needle:set(math.min(t, 1))
		if t >= 1 then
			finish(Quality.Burnt)
		end
	end)
end

------------------------------------------------------------------ API pública

-- Abre o pop-up para o doce pedido. onFinish recebe a Catalog.PastryQuality (Skipped = fechou no X)
-- e o id do quitute que o jogador assou ("" se fechou no X): o servidor decide se era o certo.
-- Depois de "Tirar!" a entrega é automática (não tem assar de novo).
function PastryPopup.open(id: string, onFinish: (quality: number, baked: string) -> ())
	pastryId:set(id)
	finishCallback = onFinish
	reset()
	fillTray()
	local oldIcon = titleIcon:FindFirstChild("Sprite")
	if oldIcon then
		oldIcon:Destroy()
	end
	PixelArt.draw((Sprites :: any)[Catalog.Pastries[id].Icon]).Parent = titleIcon
	panel.Rotation = 0
	visible:set(true)
end

function PastryPopup.isOpen(): boolean
	return peek(visible)
end

-- Fecha sem avisar ninguém (fim de dia forçado)
function PastryPopup.dismiss()
	dragCard = nil
	finishCallback = nil
	visible:set(false)
end

return PastryPopup
