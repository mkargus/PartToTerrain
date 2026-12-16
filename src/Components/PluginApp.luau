local ChangeHistoryService = game:GetService('ChangeHistoryService')
local Selection = game:GetService('Selection')
local UserInputService = game:GetService('UserInputService')

local Plugin = script.Parent.Parent

local React = require(Plugin.Packages.React)

local Util = Plugin.Util
local Constants = require(Util.Constants)
local Localization = require(Util.Localization)
local Settings = require(Util.Settings)
local Store = require(Util.Store)
local TerrainEnum = require(Util.TerrainEnum)
local TerrainUtil = require(Util.TerrainUtil)

local Components = Plugin.Components
local App = require(Components.App)
local Outline = require(Components.Outline)
local Tooltip = require(Components.Tooltip)
local StudioWidget = require(Components.StudioWidget)

local ERROR_CODE_MESSAGES = {
  [TerrainEnum.ConvertError.RegionTooLarge] = Localization('ErrorCode.RegionTooLarge'),
  [TerrainEnum.ConvertError.UnknownShape] = Localization('ErrorCode.UnknownShape'),
  [TerrainEnum.ConvertError.InvalidSize] = Localization('ErrorCode.InvalidSize'),
  [TerrainEnum.ConvertError.UnknownError] = Localization('ErrorCode.UnknownError'),
}

local raycastParams = RaycastParams.new()
raycastParams.IgnoreWater = true

local PluginApp = React.PureComponent:extend('PluginApp')

function PluginApp:init()
  self.state = {
    guiEnabled = false,
  }

  -- This is a fix for a unintended side effect when undoing,
  -- where it will select the part and give it a outline.
  ChangeHistoryService.OnUndo:Connect(function(waypoint)
    if waypoint == 'PartToTerrain' then
      Selection:Set({})
    end
  end)

  self.plugin = self.props.plugin :: Plugin

  self.plugin.Deactivation:Connect(function()
    self:setState({ guiEnabled = false })
  end)

  -- TODO: Make PluginToolbar & PluginToolbarButton into a Roact component
  self.toolbar = self.plugin:CreateToolbar('mkargus')

  self.button = self.toolbar:CreateButton(
    Localization('Plugin.Name') .. if Constants.IS_DEV_CHANNEL then '[DEV]' else '',
    Localization('Plugin.Desc'),
    Constants.PLUGIN_BUTTON_ICON
  )

  self.button.Click:Connect(function()
    if not self.state.guiEnabled then
      self.plugin:Activate(true)
      self:setState({ guiEnabled = true })
    else
      self.plugin:Deactivate()
    end
  end)

  ----------------------------------------
  -- Plugin Mouse
  ----------------------------------------
  self.pluginMouse = self.plugin:GetMouse()

  self.PluginMouseClickConnection = self.pluginMouse.Button1Down:Connect(function()
    local cameraPos = workspace.CurrentCamera.CFrame.Position
    local dir = self.pluginMouse.UnitRay.Direction
    local RaycastResults = workspace:Raycast(cameraPos, dir * Constants.RAYCAST_LENGTH, raycastParams)

    if not RaycastResults then
      return
    end

    local obj = RaycastResults.Instance

    -- Adds in Terrain Editor's shortcut to select material.
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) or UserInputService:IsKeyDown(Enum.KeyCode.RightAlt) then
      if obj:IsA('Terrain') then
        Store:Set('Material', RaycastResults.Material)
      end
      return
    end

    if not TerrainUtil:IsConvertibleToTerrain(obj) then
      return
    end

    if Settings:Get('IgnoreLockedParts') and obj.Locked then
      return
    end

    local shape, cframe, size = TerrainUtil:GetPartInfo(obj)
    local material = Store:Get('Material')
    local preserveTerrain = Settings:Get('PreserveTerrain')

    local chRecording = ChangeHistoryService:TryBeginRecording('PartToTerrain')

    local success, errorCode = TerrainUtil:ConvertToTerrain(shape, material, cframe, size, preserveTerrain)
    if success then
      if Settings:Get('DeletePart') then
        obj.Parent = nil
      end
      ChangeHistoryService:FinishRecording(chRecording, Enum.FinishRecordingOperation.Commit)
    else
      ChangeHistoryService:FinishRecording(chRecording, Enum.FinishRecordingOperation.Cancel)
      warn('[Part to Terrain]', ERROR_CODE_MESSAGES[errorCode] or errorCode)
    end
  end)
end

function PluginApp:componentDidUpdate()
  self.button:SetActive(self.state.guiEnabled)

  if self.state.guiEnabled then
    task.spawn(function()
      -- stylua: ignore
      raycastParams.ExcludeInstances = Settings:Get('IgnoreInvisibleParts') and workspace:QueryDescendants('BasePart [Transparency = 1]') or {}
    end)
  end
end

function PluginApp:render()
  local state = self.state

  return React.createElement(StudioWidget, {
    plugin = self.plugin,
    Id = 'PartToTerrain',
    Title = Localization('Plugin.Name') .. if Constants.IS_DEV_CHANNEL then '[DEV]' else '',

    Enabled = state.guiEnabled,

    OverridePreviousState = true,
    FloatingSize = Vector2.new(250, 330),
    MinimumSize = Vector2.new(250, 300),

    onClose = function()
      self.plugin:Deactivate()
    end,
  }, {
    App = React.createElement(App),

    Outline = state.guiEnabled and React.createElement(Outline, {
      PluginMouse = self.pluginMouse,
      RaycastParams = raycastParams,
    }),

    TooltipContainer = React.createElement(Tooltip.Container),
  })
end

function PluginApp:componentWillUnmount()
  self.toolbar:Destroy()
  self.button:Destroy()

  self.PluginMouseClickConnection:Disconnect()
end

return PluginApp
