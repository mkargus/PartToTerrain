local StudioService = game:GetService('StudioService')

local LocalizationTable = script.LocalizationTable
local LocaleId = StudioService.StudioLocaleId

local Translator = LocalizationTable:GetTranslator(LocaleId)
local FallbackTranslator

if LocaleId ~= 'en_US' then
  FallbackTranslator = LocalizationTable:GetTranslator('en_US')
end

local function tryTranslate(translator: Translator?, key: string, args: { any }?): string?
  if not translator then
    return nil
  end

  local success, results = pcall(function()
    return translator:FormatByKey(key, args)
  end)

  if success and results ~= '' then
    return results
  end

  return nil
end

local function Localization(key: string, args: { any }?): string
  return tryTranslate(Translator, key, args) or tryTranslate(FallbackTranslator, key, args) or key
end

return Localization
