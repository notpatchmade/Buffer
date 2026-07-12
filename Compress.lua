--!native
--!optimize 2
--!strict

local Codes = require("./Codes")
local NumberRanges = require("./NumberRanges")
local AllowedTypes = require("./AllowedTypes")

type CompressFunction<T> = (input: T, bufferToUse: buffer?, offset: number?) -> buffer

export type Compress = {
	Compress: (self: Compress, input: any, bufferToUse: buffer?, offset: number?) -> any,
	GetNumberMethod: (self: Compress, input: number) -> string,
	string: CompressFunction<string>,
	uint8: CompressFunction<number>,
	uint16: CompressFunction<number>,
	uint24: CompressFunction<number>,
	uint32: CompressFunction<number>,
	int8: CompressFunction<number>,
	int16: CompressFunction<number>,
	int24: CompressFunction<number>,
	int32: CompressFunction<number>,
	f32: CompressFunction<number>,
	f64: CompressFunction<number>,
	Color3: CompressFunction<Color3>,
	UDim: CompressFunction<UDim>,
	UDim2: CompressFunction<UDim2>,
	EmptyArray: CompressFunction<{ nil }>,
	Array: CompressFunction<{ [number]: any }>,
	Dictionary: CompressFunction<{ [any]: any }>,
	boolean: CompressFunction<boolean>,
	[any]: any,
}

local Compress = {} :: Compress

function Compress:Compress(input: any, bufferToUse: buffer?, offset: number?): any
	local bufferType = nil

	if typeof(input) == "string" then
		bufferType = "string"
	elseif typeof(input) == "number" then
		bufferType = Compress:GetNumberMethod(input)
	elseif typeof(input) == "table" then
		local function checkValidity(tbl)
			for i, v in pairs(tbl) do
				if not AllowedTypes[typeof(i)] or not AllowedTypes[typeof(v)] then
					return false
				elseif typeof(i) == "table" then
					if not checkValidity(i) then
						return false
					end
				elseif typeof(v) == "table" then
					if not checkValidity(v) then
						return false
					end
				end
			end
			return true
		end

		if not checkValidity(input) then
			return input
		end

		bufferType = #input == 0 and "EmptyArray" or "Array"
		for i, _ in pairs(input) do
			if typeof(i) ~= "number" or i < 0 or i % 1 ~= 0 then
				bufferType = "Dictionary"
				break
			end
		end
	elseif typeof(input) == "Color3" then
		bufferType = "Color3"
	elseif typeof(input) == "UDim" then
		bufferType = "UDim"
	elseif typeof(input) == "UDim2" then
		bufferType = "UDim2"
	elseif typeof(input) == "boolean" then
		bufferType = "boolean"
	end

	if not bufferType then
		return input
	end

	return Compress[bufferType](input, bufferToUse, offset)
end

function Compress:GetNumberMethod(input: number): string
	if input == math.floor(input) then
		-- Not a float
		if input < 0 then
			-- negative = signed
			for i = 8, 32, 8 do
				local name = string.format("int%s", tostring(i))
				if not NumberRanges[name] then
					continue
				end
				if NumberRanges[name] <= input then
					return name
				end
			end
		else
			-- not negative = unsigned
			for i = 8, 32, 8 do
				local name = string.format("uint%s", tostring(i))
				if not NumberRanges[name] then
					continue
				end
				if NumberRanges[name] >= input then
					return name
				end
			end
		end
	end
	return "f32" -- f32 | f64
end

function Compress.string(input: string, bufferToUse: buffer, offset: number): buffer
	if not bufferToUse then
		bufferToUse = buffer.create(#input + 2)
	end
	if not offset then
		offset = 0
	end
	buffer.writeu8(bufferToUse, offset, Codes.string)
	offset += 1
	buffer.writestring(bufferToUse, offset, input)
	offset += #input
	buffer.writeu8(bufferToUse, offset, Codes.NullTerminator)
	return bufferToUse
end

function Compress.uint8(input: number, bufferToUse: buffer, offset: number): buffer
	if not bufferToUse then
		bufferToUse = buffer.create(2)
	end
	if not offset then
		offset = 0
	end
	buffer.writeu8(bufferToUse, 0 + offset, Codes.uint8)
	buffer.writeu8(bufferToUse, 1 + offset, input)
	return bufferToUse
end

function Compress.uint16(input: number, bufferToUse: buffer, offset: number): buffer
	if not bufferToUse then
		bufferToUse = buffer.create(3)
	end
	if not offset then
		offset = 0
	end
	buffer.writeu8(bufferToUse, 0 + offset, Codes.uint16)
	buffer.writeu16(bufferToUse, 1 + offset, input)
	return bufferToUse
end

function Compress.uint24(input: number, bufferToUse: buffer, offset: number): buffer
	if not bufferToUse then
		bufferToUse = buffer.create(4)
	end
	if not offset then
		offset = 0
	end
	buffer.writeu8(bufferToUse, 0 + offset, Codes.uint24)
	-- selene: allow(incorrect_standard_library_use)
	buffer.writebits(bufferToUse, 8 + (offset * 8), 24, input)
	return bufferToUse
end

function Compress.uint32(input: number, bufferToUse: buffer, offset: number): buffer
	if not bufferToUse then
		bufferToUse = buffer.create(5)
	end
	if not offset then
		offset = 0
	end
	buffer.writeu8(bufferToUse, 0 + offset, Codes.uint32)
	buffer.writeu32(bufferToUse, 1 + offset, input)
	return bufferToUse
end

function Compress.int8(input: number, bufferToUse: buffer, offset: number): buffer
	input -= NumberRanges.int8
	if not bufferToUse then
		bufferToUse = buffer.create(2)
	end
	if not offset then
		offset = 0
	end
	buffer.writeu8(bufferToUse, 0 + offset, Codes.int8)
	buffer.writeu8(bufferToUse, 1 + offset, input)
	return bufferToUse
end

function Compress.int16(input: number, bufferToUse: buffer, offset: number): buffer
	input -= NumberRanges.int16
	if not bufferToUse then
		bufferToUse = buffer.create(3)
	end
	if not offset then
		offset = 0
	end
	buffer.writeu8(bufferToUse, 0 + offset, Codes.int16)
	buffer.writeu16(bufferToUse, 1 + offset, input)
	return bufferToUse
end

function Compress.int24(input: number, bufferToUse: buffer, offset: number): buffer
	input -= NumberRanges.int24
	if not bufferToUse then
		bufferToUse = buffer.create(4)
	end
	if not offset then
		offset = 0
	end
	buffer.writeu8(bufferToUse, 0 + offset, Codes.int24)
	-- selene: allow(incorrect_standard_library_use)
	buffer.writebits(bufferToUse, 8 + (offset * 8), 24, input)
	return bufferToUse
end

function Compress.int32(input: number, bufferToUse: buffer, offset: number): buffer
	input -= NumberRanges.int32
	if not bufferToUse then
		bufferToUse = buffer.create(5)
	end
	if not offset then
		offset = 0
	end
	buffer.writeu8(bufferToUse, 0 + offset, Codes.int32)
	buffer.writeu32(bufferToUse, 1 + offset, input)
	return bufferToUse
end

function Compress.f32(input: number, bufferToUse: buffer, offset: number): buffer
	if not bufferToUse then
		bufferToUse = buffer.create(5)
	end
	if not offset then
		offset = 0
	end
	buffer.writeu8(bufferToUse, 0 + offset, Codes.f32)
	buffer.writef32(bufferToUse, 1 + offset, input)
	return bufferToUse
end

function Compress.f64(input: number, bufferToUse: buffer, offset: number): buffer
	if not bufferToUse then
		bufferToUse = buffer.create(9)
	end
	if not offset then
		offset = 0
	end
	buffer.writeu8(bufferToUse, 0 + offset, Codes.f64)
	buffer.writef64(bufferToUse, 1 + offset, input)
	return bufferToUse
end

function Compress.Color3(input: Color3, bufferToUse: buffer, offset: number): buffer
	local r, g, b = input.R, input.G, input.B
	local code

	if r == 0 and g == 0 and b == 0 then
		code = Codes.Color3Black
	elseif r == 0 and g == 0 then
		code = Codes.Color3NoRedAndGreen
	elseif r == 0 then
		code = Codes.Color3NoRed
	elseif g == 0 then
		code = Codes.Color3NoGreen
	elseif r == 1 and g == 1 and b == 1 then
		code = Codes.Color3White
	else
		code = Codes.Color3
	end

	if not bufferToUse then
		if code == Codes.Color3Black or code == Codes.Color3White then
			bufferToUse = buffer.create(1)
		elseif
			code == Codes.Color3NoRedAndGreen
			or (b == 0 and code == Codes.Color3NoRed)
			or (b == 0 and code == Codes.Color3NoGreen)
		then
			bufferToUse = buffer.create(2)
		elseif code == Codes.Color3NoRed or code == Codes.Color3NoGreen then
			bufferToUse = buffer.create(3)
		else
			bufferToUse = buffer.create(4)
		end
	end
	if not offset then
		offset = 0
	end
	buffer.writeu8(bufferToUse, offset, code)
	if code == Codes.Color3White or code == Codes.Color3Black then
		return bufferToUse
	end
	offset += 1
	if r > 0 then
		buffer.writeu8(bufferToUse, offset, math.round(r * 255))
		offset += 1
	end
	if g > 0 then
		buffer.writeu8(bufferToUse, offset, math.round(g * 255))
		offset += 1
	end
	if b > 0 then
		buffer.writeu8(bufferToUse, offset, math.round(b * 255))
	end

	return bufferToUse
end

function Compress.UDim(input: UDim, bufferToUse: buffer, offset: number): buffer
	local udimscale = input.Scale
	local udimoffset = input.Offset

	local code
	local sizeOfBuffer = 1

	local scaleMethod = Compress:GetNumberMethod(udimscale)
	local offsetMethod = Compress:GetNumberMethod(udimoffset)

	local scaleLength = buffer.len(Compress[scaleMethod](udimscale))
	local offsetLength = buffer.len(Compress[offsetMethod](udimoffset))

	if udimscale == 0 and udimoffset == 0 then
		code = Codes.UDimEmpty
	elseif udimscale == 0 then
		code = Codes.UDimOffset
		sizeOfBuffer += offsetLength
	elseif udimoffset == 0 then
		code = Codes.UDimScale
		sizeOfBuffer += scaleLength
	else
		code = Codes.UDim
		sizeOfBuffer += scaleLength + offsetLength
	end

	if not bufferToUse then
		bufferToUse = buffer.create(sizeOfBuffer)
	end
	if not offset then
		offset = 0
	end

	buffer.writeu8(bufferToUse, offset, code)
	offset += 1
	if code == Codes.UDim or code == Codes.UDimScale then
		Compress[scaleMethod](udimscale, bufferToUse, offset)
		offset += scaleLength
	end
	if code == Codes.UDim or code == Codes.UDimOffset then
		Compress[offsetMethod](udimoffset, bufferToUse, offset)
	end

	return bufferToUse
end

function Compress.UDim2(input: UDim2, bufferToUse: buffer, offset: number): buffer
	local xscale = input.X.Scale
	local xoffset = input.X.Offset
	local yscale = input.Y.Scale
	local yoffset = input.Y.Offset

	local code
	local sizeOfBuffer = 1

	local xscaleMethod = Compress:GetNumberMethod(xscale)
	local xoffsetMethod = Compress:GetNumberMethod(xoffset)
	local yscaleMethod = Compress:GetNumberMethod(yscale)
	local yoffsetMethod = Compress:GetNumberMethod(yoffset)

	local xscaleLength = buffer.len(Compress[xscaleMethod](xscale))
	local xoffsetLength = buffer.len(Compress[xoffsetMethod](xoffset))
	local yscaleLength = buffer.len(Compress[yscaleMethod](yscale))
	local yoffsetLength = buffer.len(Compress[yoffsetMethod](yoffset))

	if xscale == 0 and xoffset == 0 and yscale == 0 and yoffset == 0 then
		code = Codes.UDim2Empty
	elseif xscale == 0 and yscale == 0 then
		code = Codes.UDim2Offset
		sizeOfBuffer += xoffsetLength + yoffsetLength
	elseif xoffset == 0 and yoffset == 0 then
		code = Codes.UDim2Scale
		sizeOfBuffer += xscaleLength + yscaleLength
	elseif xscale == 0 and xoffset == 0 then
		code = Codes.UDim2Y
		sizeOfBuffer += yscaleLength + yoffsetLength
	elseif yscale == 0 and yoffset == 0 then
		code = Codes.UDim2X
		sizeOfBuffer += xscaleLength + xoffsetLength
	else
		code = Codes.UDim2
		sizeOfBuffer += xscaleLength + xoffsetLength + yscaleLength + yoffsetLength
	end

	if not bufferToUse then
		bufferToUse = buffer.create(sizeOfBuffer)
	end
	if not offset then
		offset = 0
	end

	buffer.writeu8(bufferToUse, offset, code)
	offset += 1
	-- xscale -> xoffset -> yscale -> yoffset
	if code == Codes.UDim2 or code == Codes.UDim2X or code == Codes.UDim2Scale then
		Compress[xscaleMethod](xscale, bufferToUse, offset)
		offset += xscaleLength
	end
	if code == Codes.UDim2 or code == Codes.UDim2X or code == Codes.UDim2Offset then
		Compress[xoffsetMethod](xoffset, bufferToUse, offset)
		offset += xoffsetLength
	end
	if code == Codes.UDim2 or code == Codes.UDim2Y or code == Codes.UDim2Scale then
		Compress[yscaleMethod](yscale, bufferToUse, offset)
		offset += yscaleLength
	end
	if code == Codes.UDim2 or code == Codes.UDim2Y or code == Codes.UDim2Offset then
		Compress[yoffsetMethod](yoffset, bufferToUse, offset)
		offset += yoffsetLength
	end
	return bufferToUse
end

function Compress.EmptyArray(_: { nil }, bufferToUse: buffer, offset: number): buffer
	if not bufferToUse then
		bufferToUse = buffer.create(1)
	end
	if not offset then
		offset = 0
	end
	buffer.writeu8(bufferToUse, offset, Codes.EmptyArray)
	return bufferToUse
end

function Compress.Array(input: { any }, bufferToUse: buffer, offset: number): buffer
	local buffers: { buffer } = {}
	local sizeOfBuffer = 2
	for _, v in pairs(input) do
		local newBuffer = Compress:Compress(v)
		sizeOfBuffer += buffer.len(newBuffer)
		table.insert(buffers, newBuffer)
	end

	if not bufferToUse then
		bufferToUse = buffer.create(sizeOfBuffer)
	end
	if not offset then
		offset = 0
	end
	buffer.writeu8(bufferToUse, offset, Codes.Array)
	offset += 1
	for _, v in buffers do
		buffer.copy(bufferToUse, offset, v, 0)
		offset += buffer.len(v)
	end
	buffer.writeu8(bufferToUse, offset, Codes.NullTerminator)
	return bufferToUse
end

function Compress.Dictionary(input: { any }, bufferToUse: buffer, offset: number): buffer
	local buffers: { buffer } = {}
	local sizeOfBuffer = 2
	for i, v in pairs(input) do
		local newBuffer1 = Compress:Compress(i)
		local newBuffer2 = Compress:Compress(v)
		sizeOfBuffer += buffer.len(newBuffer1) + buffer.len(newBuffer2)
		table.insert(buffers, newBuffer1)
		table.insert(buffers, newBuffer2)
	end

	if not bufferToUse then
		bufferToUse = buffer.create(sizeOfBuffer)
	end
	if not offset then
		offset = 0
	end
	buffer.writeu8(bufferToUse, offset, Codes.Dictionary)
	offset += 1
	for _, v in buffers do
		buffer.copy(bufferToUse, offset, v, 0)
		offset += buffer.len(v)
	end

	buffer.writeu8(bufferToUse, offset, Codes.NullTerminator)
	return bufferToUse
end

function Compress.boolean(input: boolean, bufferToUse: buffer, offset: number): buffer
	if not bufferToUse then
		bufferToUse = buffer.create(1)
	end
	if not offset then
		offset = 0
	end
	buffer.writeu8(bufferToUse, offset, input and Codes["true"] or Codes["false"])
	return bufferToUse
end

return table.freeze(Compress) :: Compress
