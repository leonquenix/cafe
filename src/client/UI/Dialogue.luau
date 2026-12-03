--!strict
-- Conversa com um cliente regular (histórias, shared/Stories): caixa de texto em pixel art embaixo da tela, com o
-- retrato, o nome e os corações de amizade. As falas aparecem letra por letra, uma de cada vez (um toque completa,
-- outro passa). Com conselhos, mostra os 3 botões em ordem embaralhada e espera a continuação do servidor.
-- Durante o expediente o jogo pausa enquanto a conversa está aberta (como o livro de receitas).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Characters = require(ReplicatedStorage.Shared.Characters)
local Stories = require(ReplicatedStorage.Shared.Stories)
local PixelArt = require(script.Parent.Parent.Art.PixelArt)
local Portrait = require(script.Parent.Parent.Art.Portrait)
local Sprites = require(script.Parent.Parent.Art.Sprites)
local Pause = require(script.Parent.Parent.Pause)
local Sfx = require(script.Parent.Parent.Sfx)
local State = require(script.Parent.Parent.State)
local Theme = require(script.Parent.Theme)

export type Beat = {
	customerId: number,
	regular: number,
	title: string,
	lines: { string },
	choices: { { id: string, text: string } },
	reply: boolean,
	hearts: number,
}

local Dialogue = {}

-- escolha feita (manda o StoryChoice)
Dialogue.onChoice = nil :: ((customerId: number, choice: string) -> ())?

local playerGui: PlayerGui
local pending: { Beat } = {}
local running = false
local rng = Random.new()

function Dialogue.init(gui: PlayerGui)
	playerGui = gui
end

function Dialogue.isOpen(): boolean
	return running
end

-- espera a conversa (se houver) fechar
function Dialogue.waitClosed()
	while running or #pending > 0 do
		task.wait(0.1)
	end
end

type Ui = {
	gui: ScreenGui,
	panel: TextButton,
	text: TextLabel,
	hint: TextLabel,
	name: TextLabel,
	portrait: Frame,
	hearts: Frame,
	choices: Frame,
	tapped: boolean,
	regular: number,
}

local function build(): Ui
	local gui = Instance.new("ScreenGui")
	gui.Name = "Dialogue"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 25

	local ui = {} :: Ui
	ui.gui = gui
	ui.tapped = false
	ui.regular = 0

	local dim = Instance.new("TextButton")
	dim.Name = "Dim"
	dim.Text = ""
	dim.AutoButtonColor = false
	dim.Size = UDim2.fromScale(1, 1)
	dim.BackgroundColor3 = Color3.fromRGB(20, 14, 20)
	dim.BackgroundTransparency = 0.7
	dim:SetAttribute("NoClickSound", true)
	dim.Parent = gui

	local panel = Instance.new("TextButton")
	panel.Name = "Panel"
	panel.Text = ""
	panel.AutoButtonColor = false
	panel.AnchorPoint = Vector2.new(0.5, 1)
	panel.Position = UDim2.fromScale(0.5, 1.5)
	panel.Size = UDim2.fromScale(0.86, 0.3)
	panel.BackgroundColor3 = Theme.Paper
	panel:SetAttribute("NoClickSound", true)
	panel.Parent = gui
	Theme.corner(panel, 0, 16)
	Theme.stroke(panel, 4)
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(1040, 250)
	limit.Parent = panel

	-- retrato numa moldura de madeira
	local frame = Instance.new("Frame")
	frame.Name = "PortraitFrame"
	frame.SizeConstraint = Enum.SizeConstraint.RelativeYY
	frame.Size = UDim2.fromScale(0.82, 0.82)
	frame.AnchorPoint = Vector2.new(0, 0.5)
	frame.Position = UDim2.new(0, 14, 0.5, 0)
	frame.BackgroundColor3 = Color3.fromRGB(246, 214, 196)
	frame.Parent = panel
	Theme.corner(frame, 0.12)
	Theme.stroke(frame, 4, Theme.WoodDark)
	ui.portrait = frame

	local name = Theme.label("", Theme.Paper)
	local tag = Instance.new("Frame")
	tag.Name = "NameTag"
	tag.AnchorPoint = Vector2.new(0, 0.65)
	tag.Position = UDim2.fromScale(0.03, 0)
	tag.Size = UDim2.fromScale(0.22, 0.2)
	tag.BackgroundColor3 = Theme.Rose
	tag.Parent = panel
	Theme.corner(tag, 0.5)
	Theme.stroke(tag, 3)
	name.Position = UDim2.fromScale(0.06, 0.14)
	name.Size = UDim2.fromScale(0.88, 0.72)
	name.Parent = tag
	ui.name = name

	-- corações de amizade (5)
	local hearts = Instance.new("Frame")
	hearts.Name = "Hearts"
	hearts.AnchorPoint = Vector2.new(1, 0.65)
	hearts.Position = UDim2.fromScale(0.97, 0)
	hearts.Size = UDim2.fromScale(0.2, 0.2)
	hearts.BackgroundColor3 = Theme.Paper
	hearts.Parent = panel
	Theme.corner(hearts, 0.5)
	Theme.stroke(hearts, 3)
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0.02, 0)
	list.Parent = hearts
	ui.hearts = hearts

	local text = Theme.label("", Theme.Ink)
	text.Name = "Text"
	text.TextWrapped = true
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextYAlignment = Enum.TextYAlignment.Top
	text.Position = UDim2.fromScale(0.25, 0.17)
	text.Size = UDim2.fromScale(0.72, 0.6)
	text.Parent = panel
	local textLimit = Instance.new("UITextSizeConstraint")
	textLimit.MaxTextSize = 30
	textLimit.MinTextSize = 12
	textLimit.Parent = text
	ui.text = text

	local hint = Theme.label("toque para continuar  >", Theme.WoodDark)
	hint.Name = "Hint"
	hint.AnchorPoint = Vector2.new(1, 1)
	hint.Position = UDim2.fromScale(0.97, 0.94)
	hint.Size = UDim2.fromScale(0.3, 0.13)
	hint.TextXAlignment = Enum.TextXAlignment.Right
	hint.TextTransparency = 1
	hint.Parent = panel
	ui.hint = hint

	-- conselhos: botões empilhados em cima da caixa
	local choices = Instance.new("Frame")
	choices.Name = "Choices"
	choices.BackgroundTransparency = 1
	choices.AnchorPoint = Vector2.new(0.5, 1)
	choices.Position = UDim2.fromScale(0.56, 0.6)
	choices.Size = UDim2.fromScale(0.64, 0.36)
	choices.Visible = false
	choices.Parent = gui
	local clist = Instance.new("UIListLayout")
	clist.Padding = UDim.new(0.05, 0)
	clist.VerticalAlignment = Enum.VerticalAlignment.Bottom
	clist.SortOrder = Enum.SortOrder.LayoutOrder
	clist.Parent = choices
	local climit = Instance.new("UISizeConstraint")
	climit.MaxSize = Vector2.new(760, 300)
	climit.Parent = choices
	ui.choices = choices

	local function tap()
		ui.tapped = true
	end
	dim.Activated:Connect(tap)
	panel.Activated:Connect(tap)

	ui.panel = panel
	gui.Parent = playerGui
	return ui
end

local function setHearts(ui: Ui, quarters: number)
	for _, c in ui.hearts:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	local full = quarters // Stories.QuarterPerHeart
	for i = 1, Stories.MaxHearts do
		local holder = Instance.new("Frame")
		holder.BackgroundTransparency = 1
		holder.SizeConstraint = Enum.SizeConstraint.RelativeYY
		holder.Size = UDim2.fromScale(0.72, 0.72)
		holder.LayoutOrder = i
		holder.Parent = ui.hearts
		local heart = PixelArt.draw(Sprites.Heart)
		heart.Parent = holder
		if i > full then
			-- coração vazio (o que está enchendo fica meio apagado)
			local partial = i == full + 1 and quarters % Stories.QuarterPerHeart > 0
			for _, px in heart:GetChildren() do
				if px:IsA("Frame") then
					px.BackgroundTransparency = if partial then 0.6 else 0.82
				end
			end
		end
	end
end

local function setSpeaker(ui: Ui, regular: number)
	if ui.regular == regular then
		return
	end
	ui.regular = regular
	for _, c in ui.portrait:GetChildren() do
		if c:IsA("ViewportFrame") then
			c:Destroy()
		end
	end
	local view = Portrait.new(regular)
	view.Parent = ui.portrait
	local r = Characters.Regulars[regular]
	ui.name.Text = if r then r.Name else ""
end

local function waitTap(ui: Ui)
	ui.tapped = false
	while not ui.tapped do
		task.wait()
	end
end

-- digita a fala letra por letra (um toque completa)
local function typeLine(ui: Ui, line: string)
	ui.hint.TextTransparency = 1
	ui.text.Text = line
	ui.text.MaxVisibleGraphemes = 0
	ui.tapped = false
	local shown = 0
	for _, code in utf8.codes(line) do
		if ui.tapped then
			break
		end
		shown += 1
		ui.text.MaxVisibleGraphemes = shown
		local ch = utf8.char(code)
		task.wait(if ch == "," or ch == "." or ch == "?" or ch == "!" then 0.12 else 0.025)
	end
	ui.text.MaxVisibleGraphemes = -1
	task.wait(0.15)
	ui.tapped = false
end

local function ask(ui: Ui, beat: Beat): string
	local options = table.clone(beat.choices)
	-- ordem embaralhada (o jogo não mostra qual conselho é "ruim")
	for i = #options, 2, -1 do
		local j = rng:NextInteger(1, i)
		options[i], options[j] = options[j], options[i]
	end
	for _, c in ui.choices:GetChildren() do
		if c:IsA("GuiButton") then
			c:Destroy()
		end
	end
	local picked: string? = nil
	for i, opt in options do
		local b = Instance.new("TextButton")
		b.Name = `Choice{i}`
		b.LayoutOrder = i
		b.Size = UDim2.fromScale(1, 0.3)
		b.BackgroundColor3 = Theme.Paper
		b.AutoButtonColor = true
		b.Font = Theme.Font
		b.TextScaled = true
		b.TextWrapped = true
		b.TextColor3 = Theme.Ink
		b.Text = opt.text
		b.Parent = ui.choices
		Theme.corner(b, 0.3)
		Theme.stroke(b, 3)
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0.14, 0)
		pad.PaddingBottom = UDim.new(0.14, 0)
		pad.PaddingLeft = UDim.new(0.03, 0)
		pad.PaddingRight = UDim.new(0.03, 0)
		pad.Parent = b
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = 24
		limit.Parent = b
		b.Activated:Connect(function()
			if not picked then
				picked = opt.id
				b.BackgroundColor3 = Theme.Mustard
			end
		end)
	end
	ui.choices.Visible = true
	while not picked do
		task.wait()
	end
	task.wait(0.25)
	ui.choices.Visible = false
	return picked :: string
end

local function run()
	running = true
	local paused = Fusion.peek(State.DayActive) == true
	if paused then
		Pause.set(true)
	end
	local ui = build()
	Sfx.play("CutePop")
	TweenService:Create(ui.panel, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.fromScale(0.5, 0.97),
	}):Play()
	task.wait(0.3)

	while #pending > 0 do
		local beat = table.remove(pending, 1) :: Beat
		setSpeaker(ui, beat.regular)
		setHearts(ui, beat.hearts)
		for i, line in beat.lines do
			typeLine(ui, line)
			local last = i == #beat.lines
			if not (last and #beat.choices > 0) then
				TweenService:Create(ui.hint, TweenInfo.new(0.3), { TextTransparency = 0 }):Play()
				waitTap(ui)
				Sfx.play("Click")
			end
		end
		if #beat.choices > 0 then
			local id = ask(ui, beat)
			ui.text.Text = "..."
			if Dialogue.onChoice then
				Dialogue.onChoice(beat.customerId, id)
			end
			-- a continuação vem do servidor (falas depois da escolha)
			local t0 = os.clock()
			while #pending == 0 and os.clock() - t0 < 6 do
				task.wait()
			end
		end
	end

	local t = TweenService:Create(ui.panel, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
		Position = UDim2.fromScale(0.5, 1.5),
	})
	t:Play()
	t.Completed:Wait()
	ui.gui:Destroy()
	if paused then
		Pause.set(false)
	end
	running = false
end

-- Nova conversa (ou continuação dela): abre a caixa se estiver fechada
function Dialogue.push(beat: Beat)
	-- continuação vazia só serve pra destravar a espera de uma conversa aberta
	if #beat.lines == 0 and #beat.choices == 0 and not (beat.reply and running) then
		return
	end
	table.insert(pending, beat)
	if not running then
		task.spawn(run)
	end
end

return Dialogue
