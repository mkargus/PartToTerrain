local React = require(script.Parent.Parent.Parent.Packages.React)

local DEFAULT_COLOR = Color3.new(1, 1, 1)
local DEFAULT_AMBIENT_COLOR = Color3.fromRGB(120, 120, 135)
local DEFAULT_LIGHT_COLOR = Color3.fromRGB(316, 316, 331)

local DEFAULT_LIGHT_DIRECTION = Vector3.new(10, -10, 10)

local FOCUS_POSITION = Vector3.zero
local FOCUS_DIRECTION = Vector3.new(0, 0, -1)

export type ShapeType = 'Sphere' | 'Cube' | 'Plate'

local function buildPart(shape: ShapeType?): Part
  local part = Instance.new('Part')
  part.Anchored = true
  part.CanCollide = false
  part.CanQuery = false
  part.CanTouch = false

  part.TopSurface = Enum.SurfaceType.Smooth
  part.BottomSurface = Enum.SurfaceType.Smooth

  if shape == 'Sphere' then
    part.Size = Vector3.new(5, 5, 5)
    part.Shape = Enum.PartType.Ball
  elseif shape == 'Plate' then
    part.Size = Vector3.new(5, 5, 0.1)
  else
    part.Size = Vector3.new(5, 5, 5)
  end

  return part
end

local function frameCamera(extentsSize: Vector3, initialDistance: number?): CFrame
  local baseDistance = initialDistance or extentsSize.Magnitude
  local distance = baseDistance * 0.8
  return CFrame.new(FOCUS_POSITION + distance * FOCUS_DIRECTION.Unit, FOCUS_POSITION)
end

export type MaterialPreviewProps = {
  Material: Enum.Material,
  Variant: string?,
  Color: Color3?,
  Transparency: number?,
  Shape: ShapeType?,

  AmbientColor: Color3?,
  LightColor: Color3?,
  LightDirection: Vector3?,

  --- Base camera distance. Defaults to the part's extents magnitude,
  InitialDistance: number?,

  LayoutOrder: number?,
  Position: UDim2?,
  Size: UDim2?,
}

local function MaterialPreview(props: MaterialPreviewProps)
  local material = props.Material
  local variant = props.Variant
  local color = props.Color
  local transparency = props.Transparency or 0
  local shape = props.Shape

  local viewportRef = React.useRef(nil :: ViewportFrame?)

  React.useEffect(function()
    local viewport = viewportRef.current
    if viewport == nil then
      return
    end

    local part = buildPart(shape)
    part.Material = material
    part.MaterialVariant = variant or ''
    part.Color = color or DEFAULT_COLOR
    part.Transparency = transparency

    local framing = frameCamera(part.Size, props.InitialDistance)
    local camera = Instance.new('Camera')
    camera.CFrame = framing
    viewport.CurrentCamera = camera

    part.Parent = viewport

    return function()
      part:Destroy()
      camera:Destroy()
    end
  end, { material, variant, color, transparency, shape, props.InitialDistance } :: { any })

  return React.createElement('ViewportFrame', {
    Ambient = props.AmbientColor or DEFAULT_AMBIENT_COLOR,
    LightColor = props.LightColor or DEFAULT_LIGHT_COLOR,
    LightDirection = props.LightDirection or DEFAULT_LIGHT_DIRECTION,

    BackgroundTransparency = 1,
    LayoutOrder = props.LayoutOrder,
    Position = props.Position,
    Size = props.Size,
    ref = viewportRef,
  })
end

return MaterialPreview
