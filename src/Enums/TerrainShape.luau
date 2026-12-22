export type TerrainShape = 'Ball' | 'Block' | 'Cylinder' | 'CylinderRotate' | 'Wedge'

local TerrainShape = table.freeze({
  Ball = 'Ball' :: 'Ball',
  Block = 'Block' :: 'Block',

  --- Used by Parts that contain a `CylinderMesh`.
  Cylinder = 'Cylinder' :: 'Cylinder',

  --- Used by Parts using `Part.Shape` is `Enum.PartType.Cylinder`.
  CylinderRotate = 'CylinderRotate' :: 'CylinderRotate',

  Wedge = 'Wedge' :: 'Wedge',
})

return TerrainShape
