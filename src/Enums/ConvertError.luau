export type ConvertError = 'RegionTooLarge' | 'UnknownShape' | 'InvalidSize' | 'UnknownError'

local ConvertError = table.freeze({
  RegionTooLarge = 'RegionTooLarge' :: 'RegionTooLarge',
  UnknownShape = 'UnknownShape' :: 'UnknownShape',
  InvalidSize = 'InvalidSize' :: 'InvalidSize',
  UnknownError = 'UnknownError' :: 'UnknownError',
})

return ConvertError
