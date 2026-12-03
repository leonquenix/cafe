local ServerScriptService = game:GetService("ServerScriptService")

local DataService = require(ServerScriptService.Server.DataService)
local CafeService = require(ServerScriptService.Server.CafeService)
local StoryService = require(ServerScriptService.Server.StoryService)

return function(context, days: number?, target: Player?)
	local player = target or context.Executor
	local data = DataService.get(player)
	if not data then
		return "Dados ainda não carregados."
	end
	StoryService.skipDays(data, days or 14)
	CafeService.refresh(player)
	return `Arcos adiantados {days or 14} dias. Comece um dia novo para o regular com história aparecer.`
end
