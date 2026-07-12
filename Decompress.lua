--!native
--!optimize 2
--!strict

local Codes = require("./Codes")
local CodesIndex = require("./CodesIndex")
local NumberRanges = require("./NumberRanges")
local Compress = require("./Compress")

type DecompressFunction<T> = (input: buffer, offset: number?) -> T

export type Decompress = {
	Decompress: (self: Decompress, input: any) -> any,
	GetBufferMethod: (self: Decompress, buff: buffer, offset: number?) -> string,
	string: DecompressFunction<string>,
	uint8: DecompressFunction<number>,
	uint16: DecompressFunction<number>,
	uint24: DecompressFunction<number>,
	uint32: DecompressFunction<number>,
	int8: DecompressFunction<number>,
	int16: DecompressFunction<number>,
	int24: DecompressFunction<number>,
	int32: DecompressFunction<number>,
	f32: DecompressFunction<number>,
	f64: DecompressFunction<number>,
	Color3: DecompressFunction<Color3>,
	Color3NoRed: DecompressFunction<Color3>,
	Color3NoRedAndGreen: DecompressFunction<Color3>,
	Color3NoGreen: DecompressFunction<Color3>,
	Color3Black: DecompressFunction<Color3>,
	Color3White: DecompressFunction<Color3>,
	UDim: DecompressFunction<UDim>,
	UDimScale: DecompressFunction<UDim>,
	UDimOffset: DecompressFunction<UDim>,
	UDimEmpty: DecompressFunction<UDim>,
	UDim2: DecompressFunction<UDim2>,
	UDim2Scale: DecompressFunction<UDim2>,
	UDim2Offset: DecompressFunction<UDim2>,
	UDim2X: DecompressFunction<UDim2>,
	UDim2Y: DecompressFunction<UDim2>,
	UDim2Empty: DecompressFunction<UDim2>,
	EmptyArray: DecompressFunction<{ nil }>,
	Array: DecompressFunction<{ [number]: any }>,
	Dictionary: DecompressFunction<{ [any]: any }>,
	NullTerminator: DecompressFunction<nil>,
	["true"]: DecompressFunction<true>,
	["false"]: DecompressFunction<false>,
	[any]: any,
}

local Decompress = {} :: Decompress

function Decompress:Decompress(input: any): any
	local bufferType = nil
	if typeof(input) == "buffer" then
		bufferType = Decompress:GetBufferMethod(input)
	elseif typeof(input) == "table" then
		local unserializedTable = {}

		for i, v in pairs(input) do
			local value = self:Decompress(v)
			unserializedTable[i] = value
		end

		return unserializedTable
	end

	if not bufferType then
		return input
	end

	return Decompress[bufferType](input)
end

function Decompress:GetBufferMethod(buff: buffer, offset: number): string
	if not offset then
		offset = 0
	end
	local code = buffer.readu8(buff, offset)
	return CodesIndex[code]
end

function Decompress.string(input: buffer, offset: number): string
	if not offset then
		offset = 0
	end
	offset += 1
	local result = ""
	repeat
		if buffer.readu8(input, offset) == Codes.NullTerminator then
			return result
		end
		local char = buffer.readstring(input, offset, 1)
		result = result .. char
		offset += 1
	until offset >= buffer.len(input)

	return result
end

function Decompress.uint8(input: buffer, offset: number): number
	if not offset then
		offset = 0
	end
	offset += 1
	return buffer.readu8(input, offset)
end

function Decompress.uint16(input: buffer, offset: number): number
	if not offset then
		offset = 0
	end
	offset += 1
	return buffer.readu16(input, offset)
end

function Decompress.uint24(input: buffer, offset: number): number
	if not offset then
		offset = 0
	end
	offset += 1
	-- selene: allow(incorrect_standard_library_use)
	return buffer.readbits(input, (offset * 8), 24)
end
function Decompress.uint32(input: buffer, offset: number): number
	if not offset then
		offset = 0
	end
	offset += 1
	return buffer.readu32(input, offset)
end

function Decompress.int8(input: buffer, offset: number): number
	if not offset then
		offset = 0
	end
	offset += 1
	return NumberRanges.int8 + buffer.readi8(input, offset)
end

function Decompress.int16(input: buffer, offset: number): number
	if not offset then
		offset = 0
	end
	offset += 1
	return NumberRanges.int16 + buffer.readi16(input, offset)
end

function Decompress.int24(input: buffer, offset: number): number
	if not offset then
		offset = 0
	end
	offset += 1
	-- selene: allow(incorrect_standard_library_use)
	return NumberRanges.int24 + buffer.readbits(input, (offset * 8), 24)
end
function Decompress.int32(input: buffer, offset: number): number
	if not offset then
		offset = 0
	end
	offset += 1
	return NumberRanges.int32 + buffer.readi32(input, offset)
end

function Decompress.f32(input: buffer, offset: number): number
	if not offset then
		offset = 0
	end
	offset += 1
	return buffer.readf32(input, offset)
end

function Decompress.f64(input: buffer, offset: number): number
	if not offset then
		offset = 0
	end
	offset += 1
	return buffer.readf64(input, offset)
end

function Decompress.Color3(input: buffer, offset: number): Color3
	if not offset then
		offset = 0
	end
	offset += 1
	local r = buffer.readu8(input, offset)
	offset += 1
	local g = buffer.readu8(input, offset)
	local b = 0
	if buffer.len(input) > 3 then
		offset += 1
		b = buffer.readu8(input, offset)
	end
	return Color3.fromRGB(r, g, b)
end

function Decompress.Color3Black(_: buffer, _: number): Color3
	return Color3.fromRGB(0, 0, 0)
end

function Decompress.Color3White(_: buffer, _: number): Color3
	return Color3.fromRGB(255, 255, 255)
end

function Decompress.Color3NoRed(input: buffer, offset: number): Color3
	if not offset then
		offset = 0
	end
	offset += 1
	local g = buffer.readu8(input, offset)
	local b = 0
	if buffer.len(input) > 2 then
		offset += 1
		b = buffer.readu8(input, offset)
	end
	return Color3.fromRGB(0, g, b)
end

function Decompress.Color3NoGreen(input: buffer, offset: number): Color3
	if not offset then
		offset = 0
	end
	offset += 1
	local r = buffer.readu8(input, offset)
	local b = 0
	if buffer.len(input) > 2 then
		offset += 1
		b = buffer.readu8(input, offset)
	end
	return Color3.fromRGB(r, 0, b)
end

function Decompress.Color3NoRedAndGreen(input: buffer, offset: number): Color3
	if not offset then
		offset = 0
	end
	offset += 1
	local b = buffer.readu8(input, offset)
	return Color3.fromRGB(0, 0, b)
end

function Decompress.UDim(input: buffer, offset: number): UDim
	if not offset then
		offset = 0
	end
	offset += 1
	local udimscale = Decompress[Decompress:GetBufferMethod(input, offset)](input, offset)
	offset += buffer.len(Compress:Compress(udimscale))
	local udimoffset = Decompress[Decompress:GetBufferMethod(input, offset)](input, offset)

	return UDim.new(udimscale, udimoffset)
end

function Decompress.UDimEmpty(_: buffer, _: number): UDim
	return UDim.new(0, 0)
end

function Decompress.UDimScale(input: buffer, offset: number): UDim
	if not offset then
		offset = 0
	end
	offset += 1
	local udimscale = Decompress[Decompress:GetBufferMethod(input, offset)](input, offset)
	return UDim.new(udimscale, 0)
end

function Decompress.UDimOffset(input: buffer, offset: number): UDim
	if not offset then
		offset = 0
	end
	offset += 1
	local udimoffset = Decompress[Decompress:GetBufferMethod(input, offset)](input, offset)
	return UDim.new(0, udimoffset)
end

function Decompress.UDim2(input: buffer, offset: number): UDim2
	if not offset then
		offset = 0
	end
	offset += 1
	local xscale = Decompress[Decompress:GetBufferMethod(input, offset)](input, offset)
	offset += buffer.len(Compress:Compress(xscale))
	local xoffset = Decompress[Decompress:GetBufferMethod(input, offset)](input, offset)
	offset += buffer.len(Compress:Compress(xoffset))
	local yscale = Decompress[Decompress:GetBufferMethod(input, offset)](input, offset)
	offset += buffer.len(Compress:Compress(yscale))
	local yoffset = Decompress[Decompress:GetBufferMethod(input, offset)](input, offset)

	return UDim2.new(xscale, xoffset, yscale, yoffset)
end

function Decompress.UDim2Empty(_: buffer, _: number): UDim2
	return UDim2.fromScale(0, 0)
end

function Decompress.UDim2Scale(input: buffer, offset: number): UDim2
	if not offset then
		offset = 0
	end
	offset += 1
	local xscale = Decompress[Decompress:GetBufferMethod(input, offset)](input, offset)
	offset += buffer.len(Compress:Compress(xscale))
	local yscale = Decompress[Decompress:GetBufferMethod(input, offset)](input, offset)
	return UDim2.fromScale(xscale, yscale)
end

function Decompress.UDim2Offset(input: buffer, offset: number): UDim2
	if not offset then
		offset = 0
	end
	offset += 1
	local xoffset = Decompress[Decompress:GetBufferMethod(input, offset)](input, offset)
	offset += buffer.len(Compress:Compress(xoffset))
	local yoffset = Decompress[Decompress:GetBufferMethod(input, offset)](input, offset)
	return UDim2.fromOffset(xoffset, yoffset)
end

function Decompress.UDim2X(input: buffer, offset: number): UDim2
	if not offset then
		offset = 0
	end
	offset += 1
	local xscale = Decompress[Decompress:GetBufferMethod(input, offset)](input, offset)
	offset += buffer.len(Compress:Compress(xscale))
	local xoffset = Decompress[Decompress:GetBufferMethod(input, offset)](input, offset)
	return UDim2.new(xscale, xoffset, 0, 0)
end

function Decompress.UDim2Y(input: buffer, offset: number): UDim2
	if not offset then
		offset = 0
	end
	offset += 1
	local yscale = Decompress[Decompress:GetBufferMethod(input, offset)](input, offset)
	offset += buffer.len(Compress:Compress(yscale))
	local yoffset = Decompress[Decompress:GetBufferMethod(input, offset)](input, offset)
	return UDim2.new(0, 0, yscale, yoffset)
end

function Decompress.EmptyArray(_: buffer, _: number): { nil }
	return {}
end

function Decompress.Array(input: buffer, offset: number): { any }
	if not offset then
		offset = 0
	end
	offset += 1
	local result = {}
	repeat
		local method = Decompress:GetBufferMethod(input, offset)
		if method == "NullTerminator" then
			return result
		end
		local x = Decompress[method](input, offset)
		table.insert(result, x)
		offset += buffer.len(Compress:Compress(x))
	until offset >= buffer.len(input)
	return result
end

function Decompress.Dictionary(input: buffer, offset: number): { [any]: any }
	if not offset then
		offset = 0
	end
	offset += 1
	local result = {}
	local onKey = true
	local lastKeyStored = nil
	repeat
		local method = Decompress:GetBufferMethod(input, offset)
		if method == "NullTerminator" then
			return result
		end
		local x = Decompress[method](input, offset)
		if onKey then
			lastKeyStored = x
		else
			result[lastKeyStored] = x
		end
		offset += buffer.len(Compress:Compress(x))
		onKey = not onKey
	until offset >= buffer.len(input)
	return result
end

function Decompress.NullTerminator(_: buffer, _: number)
	return nil
end

Decompress["true"] = function(_: buffer, _: number?): true
	return true
end

Decompress["false"] = function(_: buffer, _: number?): false
	return false
end

return table.freeze(Decompress) :: Decompress
