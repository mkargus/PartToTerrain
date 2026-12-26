--!native
local Constants = require(script.Parent.Constants)
local GetAABBRegion = require(script.Parent.GetAABBRegion)

-- These types are workarounds as studio and luau-lsp doesn't have correct types for them.
type VoxelChannel = 'SolidMaterial' | 'SolidMaterialIndex' | 'SolidOccupancy' | 'LiquidOccupancy'
type VoxelChannelData<T> = { { { T } } }

-- All expect for Size can be nil but it causes makes alot of type error noise, so just leave them like this.
type ReadVoxelChannelData = {
  SolidMaterial: VoxelChannelData<Enum.Material>,
  SolidMaterialIndex: VoxelChannelData<number>,
  SolidOccupancy: VoxelChannelData<number>,
  LiquidOccupancy: VoxelChannelData<number>,
  Size: Vector3,
}

local RESOLUTION = Constants.VOXEL_RESOLUTION
local MIN_OCC = 1 / 256
local CHANNELS: { VoxelChannel } = { 'SolidMaterial', 'SolidOccupancy', 'LiquidOccupancy' }

local TerrainConverter = {}

local function processVoxels(
  cframe: CFrame,
  size: Vector3,
  material: Enum.Material,
  getCellOccupancy: (cellPosition: Vector3) -> number
)
  local region = GetAABBRegion(cframe, size)
  local regionMin = region.CFrame.Position - region.Size / 2

  local channels: ReadVoxelChannelData = workspace.Terrain:ReadVoxelChannels(region, RESOLUTION, CHANNELS)
  local matVoxels = channels.SolidMaterial
  local occVoxels = channels.SolidOccupancy
  local liquidVoxels = channels.LiquidOccupancy
  local regionSize = channels.Size

  local isWater = material == Enum.Material.Water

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

        if isWater then
          if targetOcc > liquidVoxels[x][y][z] then
            liquidVoxels[x][y][z] = targetOcc
          end
        else
          local cellMaterial = matVoxels[x][y][z]
          local cellOccupancy = occVoxels[x][y][z]

          if targetOcc > cellOccupancy then
            occVoxels[x][y][z] = targetOcc
          end

          if targetOcc >= MIN_OCC and cellMaterial == Enum.Material.Air then
            matVoxels[x][y][z] = material
          end
        end
      end
    end
  end

  workspace.Terrain:WriteVoxelChannels(region, RESOLUTION, {
    SolidMaterial = matVoxels,
    SolidOccupancy = occVoxels,
    LiquidOccupancy = liquidVoxels,
  })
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

    if distX <= 0 or distY <= 0 or distZ <= 0 then
      return 0
    end

    local factorX = math.min(distX, sizeCellClamped.X)
    local factorY = math.min(distY, sizeCellClamped.Y)
    local factorZ = math.min(distZ, sizeCellClamped.Z)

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
