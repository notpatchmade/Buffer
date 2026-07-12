return table.freeze({
	NullTerminator = 0,

	uint8 = 1,
	uint16 = 2,
	uint24 = 3,
	uint32 = 4,

	int8 = 5,
	int16 = 6,
	int24 = 7,
	int32 = 8,

	f32 = 9,
	f64 = 10,

	Color3 = 11,
	Color3NoRed = 12,
	Color3NoRedAndGreen = 13,
	Color3NoGreen = 14,
	Color3Black = 15,
	Color3White = 16,

	UDim = 17,
	UDimScale = 18,
	UDimOffset = 19,
	UDimEmpty = 20,

	UDim2 = 21,
	UDim2Scale = 22,
	UDim2Offset = 23,
	UDim2X = 24,
	UDim2Y = 25,
	UDim2Empty = 26,

	EmptyArray = 27,
	Array = 28,
	Dictionary = 29,

	string = 30,

	["true"] = 31,
	["false"] = 32,
}) :: { [string]: number }
