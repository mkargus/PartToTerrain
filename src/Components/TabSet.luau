local Plugin = script.Parent.Parent

local React = require(Plugin.Packages.React)

local Tab = require(Plugin.Components.Tab)

local createNextOrder = require(Plugin.Util.createNextOrder)

type Props = {
  LayoutOrder: number?,
  SelectedTab: string?,
  Tabs: {
    {
      Disabled: boolean?,
      Key: string,
      Icon: string,
      Text: string,
    }
  },

  OnTabSelected: (tab: string) -> ()?,
}

local function TabSet(props: Props)
  local onTabSelected = React.useCallback(function(key: string)
    if props.OnTabSelected then
      props.OnTabSelected(key)
    end
  end, {})

  local nextOrder = createNextOrder()

  local children = {
    UIListLayout = React.createElement('UIListLayout', {
      FillDirection = Enum.FillDirection.Horizontal,
      HorizontalAlignment = Enum.HorizontalAlignment.Center,
      SortOrder = Enum.SortOrder.LayoutOrder,
      Wraps = true,
    }),
  } :: any

  for _, tab in props.Tabs do
    children[tab.Key] = React.createElement(Tab, {
      Disabled = tab.Disabled,
      Icon = tab.Icon,
      LayoutOrder = nextOrder(),
      Selected = props.SelectedTab == tab.Key,
      Text = tab.Text,
      OnClick = function()
        onTabSelected(tab.Key)
      end,
    })
  end

  return React.createElement('Frame', {
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    LayoutOrder = props.LayoutOrder,
    Size = UDim2.fromScale(1, 0),
  }, {
    Elements = React.createElement(React.Fragment, nil, children),
  })
end

return TabSet
