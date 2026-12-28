--!nonstrict
local BasicState = require(script.Parent.Parent.Packages.BasicState)

local State = BasicState.new({
  Material = Enum.Material.Grass,
})

State.ProtectType = true

return State
