--!strict
-- Retrato de um cliente regular (o mesmo boneco de blocos da fila) num ViewportFrame, enquadrando o rosto.
-- silhouette = só o contorno escuro (caderninho: quem você ainda não conhece).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Characters = require(ReplicatedStorage.Shared.Characters)
local CustomerModel = require(script.Parent.CustomerModel)

local Portrait = {}

function Portrait.new(regularIndex: number, silhouette: boolean?): ViewportFrame
	local view = Instance.new("ViewportFrame")
	view.Name = "Portrait"
	view.BackgroundTransparency = 1
	view.Size = UDim2.fromScale(1, 1)
	view.Ambient = if silhouette then Color3.new(0, 0, 0) else Color3.fromRGB(200, 190, 180)
	view.LightColor = if silhouette then Color3.new(0, 0, 0) else Color3.fromRGB(255, 244, 228)
	view.LightDirection = Vector3.new(-0.4, -0.6, -1)

	local r = Characters.Regulars[regularIndex]
	if not r then
		return view
	end
	local art = CustomerModel.build(Random.new(r.Seed), "Regular", r.Look)
	-- de frente pra câmera (+Z), parado
	local root = CFrame.Angles(0, math.pi, 0)
	for _, limb in art.Limbs do
		limb.Part.CFrame = root * limb.Pivot * limb.Offset
	end
	art.Cup.Transparency = 1
	if silhouette then
		for _, p in art.Model:GetDescendants() do
			if p:IsA("BasePart") then
				p.Color = Color3.fromRGB(46, 34, 30)
				p.Material = Enum.Material.SmoothPlastic
			elseif p:IsA("Decal") or p:IsA("Texture") or p:IsA("SurfaceGui") then
				p:Destroy()
			end
		end
	end
	art.Model.Parent = view

	local head = art.Head.Position
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	local size = art.Head.Size.Y
	camera.CFrame = CFrame.lookAt(head + Vector3.new(0, -size * 0.15, size * 5.4), head + Vector3.new(0, -size * 0.3, 0))
	camera.Parent = view
	view.CurrentCamera = camera
	return view
end

-- Retrato em pixel art (as cores do boneco de blocos), para lugares onde o ViewportFrame não aparece
-- (SurfaceGui no mural). Retorna o sprite pronto para o PixelArt.draw.
local FACE = {
	"..............",
	"....HHHHHH....",
	"...HHHHHHHHbb.",
	"..HHHHHHHHHHbb",
	"..HSSSSSSSSH..",
	"..HSkSSSSkSH..",
	"..HSkSSSSkSH..",
	"..HScSSSScSH..",
	"..HSSSSSSSSH..",
	"...SSSSSSSS...",
	"....TTTTTT....",
	"..TTTTTTTTTT..",
	"..TTTTTTTTTT..",
	"..TTTTTTTTTT..",
}
local GLASSES = { [5] = "..HSgggggggH..", [6] = "..HgkgSSgkgH..", [7] = "..HgggSSgggH.." }
local BEARD = { [8] = "..HSSmmmmSSH..", [9] = "...BBBBBBBB...", [10] = "....BBBBBB...." }

function Portrait.sprite(regularIndex: number): any
	local r = Characters.Regulars[regularIndex]
	local colors: { [string]: Color3 } = {
		S = Color3.fromRGB(243, 204, 170),
		H = Color3.fromRGB(64, 40, 28),
		T = Color3.fromRGB(250, 196, 206),
		k = Color3.fromRGB(40, 30, 30),
		c = Color3.fromRGB(240, 150, 150),
	}
	local parts: { [string]: BasePart } = {}
	if r then
		local art = CustomerModel.build(Random.new(r.Seed), "Regular", r.Look)
		for _, p in art.Model:GetDescendants() do
			if p:IsA("BasePart") and not parts[p.Name] then
				parts[p.Name] = p
			end
		end
		art.Model:Destroy()
	end
	local function take(key: string, name: string)
		if parts[name] then
			colors[key] = parts[name].Color
		end
	end
	take("S", "Head")
	take("H", "Hair")
	take("T", "Torso")
	take("b", "Bow")
	take("g", "GlassTop")
	take("B", "BeardChin")
	take("m", "Mustache")
	local rows = table.clone(FACE)
	if parts.GlassTop then
		for i, row in GLASSES do
			rows[i] = row
		end
	end
	if parts.BeardChin then
		for i, row in BEARD do
			rows[i] = row
		end
		if not parts.Mustache then
			rows[8] = "..HSSSSSSSSH.."
		end
	end
	if not parts.Bow then
		rows[3] = "...HHHHHHHH..."
		rows[4] = "..HHHHHHHHHH.."
	end
	return { Rows = rows, Palette = colors }
end

return Portrait
