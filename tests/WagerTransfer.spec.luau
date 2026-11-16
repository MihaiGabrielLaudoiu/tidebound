--!strict

local WagerTransfer = require("../src/server/Duels/WagerTransfer")

local first, second = WagerTransfer.Transfer(
  { Blade = 3, Potion = 1 },
  { Blade = 2 },
  { Shield = 1 },
  { Shield = 1 }
)
assert(first and first.Blade == 1 and first.Shield == 1 and first.Potion == 1)
assert(second and second.Shield == nil and second.Blade == 2)

local invalidFirst, invalidSecond = WagerTransfer.Transfer(
  { Blade = 1 },
  { Blade = 2 },
  { Shield = 1 },
  { Shield = 1 }
)
assert(invalidFirst == nil and invalidSecond == nil)
