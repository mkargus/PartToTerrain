local Charm = require(script.Parent.Parent.Packages.Charm)

export type TerrainInterface = {
  getCurrentMaterial: () -> Enum.Material,
  setCurrentMaterial: (material: Enum.Material) -> (),
}

local getCurrentMaterial, setCurrentMaterial = Charm.signal(Enum.Material.Grass)

return {
  getCurrentMaterial = getCurrentMaterial,
  setCurrentMaterial = setCurrentMaterial,
} :: TerrainInterface
