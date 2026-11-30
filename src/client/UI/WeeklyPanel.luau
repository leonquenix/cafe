--!strict
-- Painel das metas da semana (shared/WeeklyGoals): as 3 metas com barra de progresso, o prêmio exclusivo da
-- semana, a contagem até as próximas metas e o botão de resgatar (o servidor valida).
-- Abre pelo botão do calendário no menu "Antes de abrir" (ou pelos cards da aba Decoração > Metas da Semana).
-- No celular o card fica maior (botões e textos com área de toque boa).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local WeeklyGoals = require(ReplicatedStorage.Shared.WeeklyGoals)
local Decor = require(script.Parent.Parent.Decor)
local PixelArt = require(script.Parent.Parent.Art.PixelArt)
local Sfx = require(script.Parent.Parent.Sfx)
local Sprites = require(script.Parent.Parent.Art.Sprites)
local State = require(script.Parent.Parent.State)
local Theme = require(script.Parent.Theme)

local Children, OnEvent, peek = Fusion.Children, Fusion.OnEvent, Fusion.peek

local WeeklyPanel = {}

export type Options = {
	OnClaim: (reward: string) -> (), -- apertou Resgatar (o painel já fechou); reward = prêmio esperado ("" = carimbo)
	OnClose: (() -> ())?,
}

local IS_PHONE = UserInputService.TouchEnabled and not UserInputService.MouseEnabled

local playerGui: PlayerGui
local isOpen = false

function WeeklyPanel.init(gui: PlayerGui)
	playerGui = gui
end

function WeeklyPanel.isOpen(): boolean
	return isOpen
end

local function label(scope: any, text: any, props: { [string]: any }): TextLabel
	props.BackgroundTransparency = 1
	props.Font = props.Font or Theme.Font
	props.TextScaled = true
	props.TextColor3 = props.TextColor3 or Theme.Ink
	props.Text = text
	return scope:New("TextLabel")(props)
end

local function sprite(name: string, size: number?): Frame
	local art = PixelArt.draw((Sprites :: any)[name] or Sprites.Star)
	art.Size = UDim2.fromScale(size or 0.8, size or 0.8)
	return art
end

-- quadradinho da pelagem (faixas verticais, como no pop-up do gato)
local function coatSwatch(coatId: string): Frame
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromScale(0.72, 0.72)
	holder.ClipsDescendants = true
	local bands = Decor.CatCoats[coatId].Swatch
	for i, colors in bands do
		for j, color in colors do
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.BackgroundColor3 = color
			f.Position = UDim2.fromScale((i - 1) / #bands, (j - 1) / #colors)
			f.Size = UDim2.fromScale(1 / #bands, 1 / #colors)
			f.Parent = holder
		end
	end
	Theme.corner(holder, 0.15)
	return holder
end

local function rewardArt(id: string): Frame
	local kind = WeeklyGoals.rewardKind(id)
	if kind == "decor" then
		return sprite(Catalog.Decor[id].Icon)
	elseif kind == "catColor" then
		return coatSwatch(id)
	end
	return sprite("WeeklyGoals")
end

local function toGoal(g: any): WeeklyGoals.Goal
	return { Kind = g.kind, Item = g.item, Target = g.target, Progress = g.progress }
end

local function goalRow(scope: any, index: number): Frame
	local goal = scope:Computed(function(use)
		return use(State.Weekly).goals[index]
	end)
	local done = scope:Computed(function(use)
		local g = use(goal)
		return g ~= nil and g.progress >= g.target
	end)
	local iconHolder = scope:New("Frame")({
		Name = "Icon",
		BackgroundColor3 = Theme.Paper,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0.02, 0.5),
		Size = UDim2.fromScale(0.8, 0.8),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		[Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0.2, 0) }),
			scope:New("UIStroke")({ Thickness = 2, Color = Theme.Ink }),
		},
	}) :: Frame
	-- o ícone muda se as metas chegarem depois (ou virar a semana com o painel aberto)
	local art: Frame? = nil
	scope:Observer(goal):onBind(function()
		if art then
			art:Destroy()
			art = nil
		end
		local g = peek(goal)
		if g then
			art = sprite(WeeklyGoals.icon(toGoal(g)), 0.78)
			;(art :: Frame).Parent = iconHolder
		end
	end)

	return scope:New("Frame")({
		Name = `Goal{index}`,
		LayoutOrder = index,
		Size = UDim2.fromScale(1, 0.3),
		Visible = scope:Computed(function(use)
			return use(goal) ~= nil
		end),
		BackgroundColor3 = scope:Computed(function(use)
			return if use(done) then Color3.fromRGB(222, 236, 210) else Theme.PaperShade
		end),
		[Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0.2, 0) }),
			scope:New("UIStroke")({
				Thickness = 2,
				Color = scope:Computed(function(use)
					return if use(done) then Theme.SageDark else Theme.Ink
				end),
			}),
			iconHolder,
			label(scope, scope:Computed(function(use)
				local g = use(goal)
				return if g then WeeklyGoals.describe(toGoal(g)) else ""
			end), {
				Name = "Text",
				Position = UDim2.fromScale(0.15, 0.1),
				Size = UDim2.fromScale(0.62, 0.42),
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			-- barra de progresso
			scope:New("Frame")({
				Name = "Bar",
				BackgroundColor3 = Theme.Paper,
				Position = UDim2.fromScale(0.15, 0.6),
				Size = UDim2.fromScale(0.62, 0.26),
				ClipsDescendants = true,
				[Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
					scope:New("UIStroke")({ Thickness = 2, Color = Theme.Ink }),
					scope:New("Frame")({
						Name = "Fill",
						BorderSizePixel = 0,
						BackgroundColor3 = scope:Computed(function(use)
							return if use(done) then Theme.SageDark else Theme.Mustard
						end),
						Size = scope:Spring(
							scope:Computed(function(use)
								local g = use(goal)
								local k = if g and g.target > 0 then math.clamp(g.progress / g.target, 0, 1) else 0
								return UDim2.fromScale(k, 1)
							end),
							18,
							0.9
						),
						[Children] = { scope:New("UICorner")({ CornerRadius = UDim.new(0.5, 0) }) },
					}),
				},
			}),
			label(scope, scope:Computed(function(use)
				local g = use(goal)
				if not g then
					return ""
				end
				return if g.progress >= g.target then "Feito!" else `{g.progress}/{g.target}`
			end), {
				Name = "Count",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.fromScale(0.97, 0.5),
				Size = UDim2.fromScale(0.18, 0.5),
				TextColor3 = scope:Computed(function(use)
					return if use(done) then Theme.SageDark else Theme.Ink
				end),
			}),
		},
	}) :: Frame
end

function WeeklyPanel.show(options: Options)
	if isOpen then
		return
	end
	isOpen = true
	local scope = Fusion.scoped(Fusion)

	-- contagem até a próxima semana (atualiza a cada segundo enquanto o painel está aberto)
	local now = scope:Value(os.clock())
	local ticking = true
	task.spawn(function()
		while ticking do
			now:set(os.clock())
			task.wait(1)
		end
	end)

	local claimable = scope:Computed(function(use)
		return State.weeklyClaimable(use(State.Weekly))
	end)

	-- prêmio: ícone (recriado se o prêmio mudar) e textos
	local rewardIcon = scope:New("Frame")({
		Name = "RewardIcon",
		BackgroundColor3 = Theme.PaperShade,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0.03, 0.5),
		Size = UDim2.fromScale(0.78, 0.78),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		[Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0.2, 0) }),
			scope:New("UIStroke")({ Thickness = 2, Color = Theme.Ink }),
		},
	}) :: Frame
	local rewardArtFrame: Frame? = nil
	scope:Observer(State.Weekly):onBind(function()
		if rewardArtFrame then
			rewardArtFrame:Destroy()
		end
		rewardArtFrame = rewardArt(peek(State.Weekly).nextReward)
		;(rewardArtFrame :: Frame).Parent = rewardIcon
	end)

	local function button(name: string, text: any, color: any, textColor: any, x: number): TextButton
		return scope:New("TextButton")({
			Name = name,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(x, 0.965),
			Size = UDim2.fromScale(0.4, 0.12),
			BackgroundColor3 = color,
			Font = Theme.Font,
			TextScaled = true,
			TextColor3 = textColor,
			Text = text,
			[Children] = {
				scope:New("UICorner")({ CornerRadius = UDim.new(0.3, 0) }),
				scope:New("UIStroke")({ Thickness = 3, Color = Theme.Ink, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
				scope:New("UIPadding")({ PaddingTop = UDim.new(0.2, 0), PaddingBottom = UDim.new(0.2, 0) }),
			},
		}) :: TextButton
	end

	local back = button("Back", "Voltar", Theme.PaperShade, Theme.Ink, 0.27)
	local claim = button(
		"Claim",
		scope:Computed(function(use)
			local w = use(State.Weekly)
			if w.claimed then
				return "Resgatado!"
			end
			return if use(claimable) then "Resgatar!" else "Complete as metas"
		end),
		scope:Computed(function(use)
			return if use(claimable) then Theme.SageDark else Theme.PaperShade
		end),
		scope:Computed(function(use)
			return if use(claimable) then Theme.Paper else Theme.WoodDark
		end),
		0.73
	)
	claim:SetAttribute("NoClickSound", true) -- toca o som do resgate (ou de negado)

	local titleArt = sprite("WeeklyGoals", 1)
	local card = scope:New("Frame")({
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 1.6),
		Size = UDim2.fromScale(if IS_PHONE then 0.9 else 0.62, if IS_PHONE then 0.94 else 0.84),
		BackgroundColor3 = Theme.Paper,
		[Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, 16) }),
			scope:New("UIStroke")({ Thickness = 4, Color = Theme.Ink }),
			scope:New("UIAspectRatioConstraint")({ AspectRatio = 1.3 }),
			scope:New("UISizeConstraint")({ MaxSize = Vector2.new(900, 700) }),
			scope:New("Frame")({
				Name = "TitleIcon",
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.04, 0.035),
				Size = UDim2.fromScale(0.09, 0.09),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				[Children] = titleArt,
			}),
			label(scope, "Metas da Semana", {
				Name = "Title",
				Position = UDim2.fromScale(0.13, 0.035),
				Size = UDim2.fromScale(0.5, 0.09),
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			-- contagem até as próximas metas
			scope:New("Frame")({
				Name = "Countdown",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(0.96, 0.045),
				Size = UDim2.fromScale(0.33, 0.07),
				BackgroundColor3 = Theme.Mustard,
				[Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
					scope:New("UIStroke")({ Thickness = 2, Color = Theme.Ink }),
					label(scope, scope:Computed(function(use)
						local left = use(State.Weekly).endsAt - use(now)
						return `Novas metas em {WeeklyGoals.formatLeft(left)}`
					end), {
						Position = UDim2.fromScale(0.06, 0.18),
						Size = UDim2.fromScale(0.88, 0.64),
					}),
				},
			}),
			label(scope, "Sem pressa: dá pra completar jogando normalmente. As 3 metas valem um prêmio exclusivo!", {
				Name = "Hint",
				Position = UDim2.fromScale(0.05, 0.14),
				Size = UDim2.fromScale(0.9, 0.05),
				TextColor3 = Theme.WoodDark,
				Font = Enum.Font.Gotham,
			}),
			scope:New("Frame")({
				Name = "Goals",
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.05, 0.21),
				Size = UDim2.fromScale(0.9, 0.45),
				[Children] = {
					scope:New("UIListLayout")({
						Padding = UDim.new(0.05, 0),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					goalRow(scope, 1),
					goalRow(scope, 2),
					goalRow(scope, 3),
				},
			}),
			-- prêmio da semana
			scope:New("Frame")({
				Name = "Reward",
				Position = UDim2.fromScale(0.05, 0.685),
				Size = UDim2.fromScale(0.9, 0.15),
				BackgroundColor3 = Color3.fromRGB(255, 238, 200),
				[Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0.2, 0) }),
					scope:New("UIStroke")({ Thickness = 3, Color = Theme.Mustard }),
					rewardIcon,
					label(scope, scope:Computed(function(use)
						local w = use(State.Weekly)
						if w.claimed then
							return "Prêmio da semana resgatado!"
						end
						return if w.nextReward == "" then "Você já tem todos os prêmios!" else "Prêmio exclusivo da semana:"
					end), {
						Position = UDim2.fromScale(0.15, 0.12),
						Size = UDim2.fromScale(0.82, 0.32),
						TextXAlignment = Enum.TextXAlignment.Left,
						TextColor3 = Theme.WoodDark,
					}),
					label(scope, scope:Computed(function(use)
						local w = use(State.Weekly)
						local stamps = if w.stamps > 0 then `  ·  {w.stamps} semana{if w.stamps == 1 then "" else "s"} completa{if w.stamps == 1 then "" else "s"}` else ""
						if w.claimed then
							return `Volte na semana que vem pra novas metas{stamps}`
						elseif w.nextReward == "" then
							return `Complete a semana pelo carimbo{stamps}`
						end
						return WeeklyGoals.rewardName(w.nextReward) .. stamps
					end), {
						Position = UDim2.fromScale(0.15, 0.48),
						Size = UDim2.fromScale(0.82, 0.4),
						TextXAlignment = Enum.TextXAlignment.Left,
					}),
				},
			}),
			back,
			claim,
		},
	})

	local gui = scope:New("ScreenGui")({
		Name = "WeeklyPanel",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 26,
		Parent = playerGui,
		[Children] = {
			scope:New("TextButton")({
				Name = "Dim",
				Text = "",
				AutoButtonColor = false,
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.fromRGB(20, 14, 20),
				BackgroundTransparency = 0.45,
			}),
			card,
		},
	}) :: ScreenGui
	;(gui:FindFirstChild("Dim") :: TextButton):SetAttribute("NoClickSound", true)

	TweenService:Create(card, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.fromScale(0.5, 0.5),
	}):Play()

	local closed = false
	local function close(after: (() -> ())?)
		if closed then
			return
		end
		closed = true
		ticking = false
		local dim = gui:FindFirstChild("Dim") :: TextButton
		TweenService:Create(dim, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
		local t = TweenService:Create(card, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
			Position = UDim2.fromScale(0.5, 1.6),
		})
		t.Completed:Once(function()
			gui:Destroy()
			Fusion.doCleanup(scope)
			isOpen = false
			if after then
				after()
			end
		end)
		t:Play()
	end
	back.Activated:Connect(function()
		close(options.OnClose)
	end)
	claim.Activated:Connect(function()
		if not peek(claimable) then
			Sfx.play("Denied")
			return
		end
		local reward = peek(State.Weekly).nextReward
		close(function()
			options.OnClaim(reward)
		end)
	end)
	Sfx.play("CutePop")
end

return WeeklyPanel
