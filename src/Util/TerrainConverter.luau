--!native
local Constants = require(script.Parent.Constants)
local GetAABBRegion = require(script.Parent.GetAABBRegion)

local RESOLUTION = Constants.VOXEL_RESOLUTION

local TerrainConverter = {}

local function processVoxels(
  cframe: CFrame,
  size: Vector3,
  material: Enum.Material,
  getCellOccupancy: (cellPosition: Vector3) -> number
)
  local region = GetAABBRegion(cframe, size)
  local regionMin = region.CFrame.Position - region.Size / 2

  local materialVoxels, occupancyVoxels = workspace.Terrain:ReadVoxels(region, RESOLUTION)
  local regionSize = materialVoxels.Size

  for x = 1, regionSize.X do
    local cellX = regionMin.X + (x - 0.5) * RESOLUTION

    for y = 1, regionSize.Y do
      local cellY = regionMin.Y + (y - 0.5) * RESOLUTION

      for z = 1, regionSize.Z do
        local cellZ = regionMin.Z + (z - 0.5) * RESOLUTION

        local targetOcc = getCellOccupancy(Vector3.new(cellX, cellY, cellZ))

        if targetOcc <= 0 then
          continue
        end

        local cellMaterial = materialVoxels[x][y][z]
        local cellOccupancy = occupancyVoxels[x][y][z]

        if targetOcc > cellOccupancy then
          occupancyVoxels[x][y][z] = targetOcc
        end

        if targetOcc >= 0.1 and cellMaterial == Enum.Material.Air then
          materialVoxels[x][y][z] = material
        end
      end
    end
  end

  workspace.Terrain:WriteVoxels(region, RESOLUTION, materialVoxels, occupancyVoxels)
end

function TerrainConverter:FillBall(material: Enum.Material, cframe: CFrame, radius: number, preserveTerrain: boolean?)
  local center = cframe.Position

  if not preserveTerrain or material == Enum.Material.Air then
    workspace.Terrain:FillBall(center, radius, material)
    return
  end

  local size = Vector3.new(radius, radius, radius) * 2

  local maxDistance = radius + 0.5 * RESOLUTION
  local maxDistanceSq = maxDistance * maxDistance

  processVoxels(cframe, size, material, function(cellPosition)
    local offset = cellPosition - center
    local distanceSquared = offset:Dot(offset)

    if distanceSquared > maxDistanceSq then
      return 0
    end

    local distance = math.sqrt(distanceSquared)
    return math.min(1, (maxDistance - distance) / RESOLUTION)
  end)
end

function TerrainConverter:FillBlock(material: Enum.Material, cframe: CFrame, size: Vector3, preserveTerrain: boolean?)
  if not preserveTerrain or material == Enum.Material.Air then
    workspace.Terrain:FillBlock(cframe, size, material)
    return
  end

  local sizeCellClamped = (size / RESOLUTION):Min(Vector3.one)
  local sizeCellsHalfOffset = size * (0.5 / RESOLUTION) + Vector3.new(0.5, 0.5, 0.5)

  processVoxels(cframe, size, material, function(cellPosition)
    local offset = cframe:PointToObjectSpace(cellPosition) / RESOLUTION

    local distX = sizeCellsHalfOffset.X - math.abs(offset.X)
    local distY = sizeCellsHalfOffset.Y - math.abs(offset.Y)
    local distZ = sizeCellsHalfOffset.Z - math.abs(offset.Z)

    local factorX = math.max(0, math.min(distX, sizeCellClamped.X))
    local factorY = math.max(0, math.min(distY, sizeCellClamped.Y))
    local factorZ = math.max(0, math.min(distZ, sizeCellClamped.Z))

    return math.min(factorX, factorY, factorZ)
  end)
end

function TerrainConverter:FillCylinder(material: Enum.Material, cframe: CFrame, height: number, radius: number)
  workspace.Terrain:FillCylinder(cframe, height, radius, material)
end

function TerrainConverter:FillWedge(material: Enum.Material, cframe: CFrame, size: Vector3)
  workspace.Terrain:FillWedge(cframe, size, material)
end

return TerrainConverter
