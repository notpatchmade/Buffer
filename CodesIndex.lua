return table.freeze({
	[0] = "NullTerminator",
	[1] = "uint8",
	[2] = "uint16",
	[3] = "uint24",
	[4] = "uint32",

	[5] = "int8",
	[6] = "int16",
	[7] = "int24",
	[8] = "int32",

	[9] = "f32",
	[10] = "f64",

	[11] = "Color3",
	[12] = "Color3NoRed",
	[13] = "Color3NoRedAndGreen",
	[14] = "Color3NoGreen",
	[15] = "Color3Black",
	[16] = "Color3White",

	[17] = "UDim",
	[18] = "UDimScale",
	[19] = "UDimOffset",
	[20] = "UDimEmpty",

	[21] = "UDim2",
	[22] = "UDim2Scale",
	[23] = "UDim2Offset",
	[24] = "UDim2X",
	[25] = "UDim2Y",
	[26] = "UDim2Empty",

	[27] = "EmptyArray",
	[28] = "Array",
	[29] = "Dictionary",

	[30] = "string",

	[31] = "true",
	[32] = "false",
}) :: { string }
