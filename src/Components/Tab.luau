local Plugin = script.Parent.Parent

local React = require(Plugin.Packages.React)

local useTheme = require(Plugin.Contexts.StudioTheme).useTheme

type Props = {
  Disabled: boolean?,
  Icon: string?,
  LayoutOrder: number?,
  Selected: boolean?,
  Text: string?,

  OnClick: () -> ()?,
}

local function Tab(props: Props)
  local theme = useTheme()
  local guiState, setGuiState = React.useState(Enum.GuiState.Idle)

  local onGuiState = React.useCallback(function(rbx: ImageButton)
    setGuiState(rbx.GuiState)
  end, {})

  local onClick = React.useCallback(function()
    if not props.Disabled and props.OnClick then
      props.OnClick()
    end
  end, { props.OnClick, props.Disabled } :: { unknown })

  local iconSize = 20
  local textColor = Enum.StudioStyleGuideColor.MainText

  local modifier = Enum.StudioStyleGuideModifier.Default
  if props.Disabled then
    modifier = Enum.StudioStyleGuideModifier.Disabled
  elseif props.Selected then
    modifier = Enum.StudioStyleGuideModifier.Selected
    if theme.Name == 'Light' then
      textColor = Enum.StudioStyleGuideColor.BrightText
    end
  elseif guiState == Enum.GuiState.Press then
    modifier = Enum.StudioStyleGuideModifier.Pressed
  elseif guiState == Enum.GuiState.Hover then
    modifier = Enum.StudioStyleGuideModifier.Hover
  end

  return React.createElement('ImageButton', {
    AutoButtonColor = false,
    AutomaticSize = Enum.AutomaticSize.XY,
    BackgroundColor3 = theme:GetColor(Enum.StudioStyleGuideColor.RibbonTab, modifier),
    BorderSizePixel = 0,
    LayoutOrder = props.LayoutOrder,
    Interactable = not props.Disabled,
    [React.Event.MouseButton1Click] = onClick,
    [React.Change.GuiState] = onGuiState,
  }, {
    UIPadding = React.createElement('UIPadding', {
      PaddingBottom = UDim.new(0, 4),
      PaddingLeft = UDim.new(0, 8),
      PaddingRight = UDim.new(0, 8),
      PaddingTop = UDim.new(0, 4),
    }),

    UIFlexItem = React.createElement('UIFlexItem', {
      FlexMode = Enum.UIFlexMode.Fill,
      ItemLineAlignment = Enum.ItemLineAlignment.Stretch,
    }),

    UIListLayout = React.createElement('UIListLayout', {
      FillDirection = Enum.FillDirection.Horizontal,
      HorizontalAlignment = Enum.HorizontalAlignment.Center,
      Padding = UDim.new(0, 4),
      SortOrder = Enum.SortOrder.LayoutOrder,
      VerticalAlignment = Enum.VerticalAlignment.Center,
    }),

    Icon = props.Icon and React.createElement('ImageLabel', {
      BackgroundTransparency = 1,
      Image = props.Icon,
      ImageColor3 = theme:GetColor(textColor, modifier),
      LayoutOrder = 1,
      Size = UDim2.fromOffset(iconSize, iconSize),
    }),

    TextLabel = React.createElement('TextLabel', {
      AutomaticSize = Enum.AutomaticSize.X,
      BackgroundTransparency = 1,
      FontFace = Font.fromEnum(Enum.Font.BuilderSansBold),
      LayoutOrder = 2,
      Size = UDim2.fromOffset(0, 24),
      Text = props.Text,
      TextColor3 = theme:GetColor(textColor, modifier),
      TextSize = 16,
    }),
  })
end

return Tab
