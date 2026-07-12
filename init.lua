--!native
--!optimize 2
--!strict

local Compress = require("@self/Compress")
local Decompress = require("@self/Decompress")

local module = {}

module.Killswitch = false

type module = typeof(module)

function module.Compress(self: module, input: any): any
	if self.Killswitch then
		return input
	end

	return Compress:Compress(input)
end

function module.Decompress(self: module, input: any): any
	if self.Killswitch then
		return input
	end
	return Decompress:Decompress(input)
end

return table.freeze(module)
