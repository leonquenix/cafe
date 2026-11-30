local ServerScriptService = game:GetService("ServerScriptService")

local DataService = require(ServerScriptService.Server.DataService)
local CafeService = require(ServerScriptService.Server.CafeService)
local WeeklyService = require(ServerScriptService.Server.WeeklyService)

return function(context, target: Player?)
	local player = target or context.Executor
	local data = DataService.get(player)
	if not data then
		return "Dados ainda não carregados."
	end
	local w = WeeklyService.ensure(player, data)
	for _, g in w.Goals do
		g.Progress = g.Target
	end
	CafeService.refresh(player)
	return `Metas da semana de {player.Name} completas. Resgate no menu "Antes de abrir".`
end
