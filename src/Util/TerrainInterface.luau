local ChangeHistoryService = game:GetService('ChangeHistoryService')

local Plugin = script.Parent.Parent

local Charm = require(Plugin.Packages.Charm)

local Localization = require(Plugin.Util.Localization)
local Settings = require(Plugin.Util.Settings)
local TerrainUtil = require(Plugin.Util.TerrainUtil)

export type TerrainInterface = {
  getCurrentMaterial: () -> Enum.Material,
  setCurrentMaterial: (material: Enum.Material) -> (),
  convertToTerrain: (part: BasePart) -> (),
}

local getCurrentMaterial, setCurrentMaterial = Charm.signal(Enum.Material.Grass)

local function convertToTerrain(part: BasePart)
  local shape, cframe, size = TerrainUtil:GetPartInfo(part)
  local material = getCurrentMaterial()
  local preserveTerrain = Settings:Get('PreserveTerrain')

  local recording = ChangeHistoryService:TryBeginRecording('PartToTerrain')
  if not recording then
    warn('[Part to Terrain] Unable to start recording.')
    return
  end

  local success, errorCode = TerrainUtil:ConvertToTerrain(shape, material, cframe, size, preserveTerrain)
  if not success then
    warn('[Part to Terrain]', Localization(`ErrorCode.{errorCode}`))
    ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Cancel)
    return
  end

  if Settings:Get('DeletePart') then
    part.Parent = nil
  end

  ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end

return {
  getCurrentMaterial = getCurrentMaterial,
  setCurrentMaterial = setCurrentMaterial,
  convertToTerrain = convertToTerrain,
} :: TerrainInterface
