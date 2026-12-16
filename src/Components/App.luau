local Plugin = script.Parent.Parent

local React = require(Plugin.Packages.React)

local createNextOrder = require(Plugin.Util.createNextOrder)
local Localization = require(Plugin.Util.Localization)

local TabSet = require(Plugin.Components.TabSet)
local UpdateNotice = require(Plugin.Components.UpdateNotice)

-- TODO: Put these in a separate folder
local MaterialPanel = require(Plugin.Components.MaterialPanel)
local SettingsPanel = require(Plugin.Components.SettingsPanel)

local useStore = require(Plugin.Hooks.useStore)
local useTheme = require(Plugin.Contexts.StudioTheme).useTheme

local function App()
  local nextOrder = createNextOrder()
  local theme = useTheme()
  local selectedPanel: string, setSelectedPanel = useStore('Panel')

  return React.createElement('Frame', {
    BackgroundColor3 = theme:GetColor(Enum.StudioStyleGuideColor.MainBackground),
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
  }, {
    UIListLayout = React.createElement('UIListLayout', {
      SortOrder = Enum.SortOrder.LayoutOrder,
    }),

    UpdateNotice = React.createElement(UpdateNotice),

    Navbar = React.createElement(TabSet, {
      AutomaticSize = Enum.AutomaticSize.Y,
      SelectedTab = selectedPanel,
      LayoutOrder = nextOrder(),
      Size = UDim2.fromScale(1, 0),
      Tabs = {
        { Key = 'Materials', Icon = 'rbxassetid://5741677639', Text = Localization('Button.Materials') },
        { Key = 'Settings', Icon = 'rbxassetid://5747147099', Text = Localization('Button.Settings') },
      },
      OnTabSelected = function(tabName)
        setSelectedPanel(tabName)
      end,
    }),

    Materials = selectedPanel == 'Materials' and React.createElement(MaterialPanel, {
      LayoutOrder = nextOrder(),
    }),

    Settings = selectedPanel == 'Settings' and React.createElement(SettingsPanel, {
      LayoutOrder = nextOrder(),
    }),
  })
end

return App
