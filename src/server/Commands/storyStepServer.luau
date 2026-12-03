local ServerScriptService = game:GetService("ServerScriptService")

local DataService = require(ServerScriptService.Server.DataService)
local CafeService = require(ServerScriptService.Server.CafeService)
local StoryService = require(ServerScriptService.Server.StoryService)

return function(context, key: string, step: number, hearts: number?, choices: string?, target: Player?)
	local player = target or context.Executor
	local data = DataService.get(player)
	if not data then
		return "Dados ainda não carregados."
	end
	local list = {}
	for id in string.gmatch(choices or "", "[^,%s]+") do
		table.insert(list, id)
	end
	local _, message = StoryService.setStep(data, key, step, hearts, list)
	CafeService.refresh(player)
	return message
end
