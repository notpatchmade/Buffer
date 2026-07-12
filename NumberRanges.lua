return table.freeze({
	uint8 = 0xFF,
	uint16 = 0xFFFF,
	uint24 = 0xFFFFFF,
	uint32 = 0xFFFFFFFF,
	int8 = -0x80,
	int16 = -0x8000,
	int24 = -0x800000,
	int32 = -0x80000000,
}) :: { [string]: number }
