-- Path of Building
--
-- Module: I18n
-- Translates user interface text.
-- The English source text is the key: T("Options") returns the translation for the
-- current language, or "Options" itself when there is none.
-- Placeholders {1}, {2}, ... are replaced by the extra arguments, so a translation can
-- reorder them: T("Couldn't move '{1}' to '{2}'", src, dst)
--

-- The bitmap fonts only have glyphs 0-127 and the renderer draws text byte by byte, so
-- accented letters are drawn from glyphs stored in the unused control-byte slots.
-- Keep in sync with ACCENT_SLOTS in pob-i18n-tools/fonts/make_accents.py.
local ACCENT_BYTES = {
	["á"] = 1, ["à"] = 2, ["â"] = 3, ["ã"] = 4, ["é"] = 5, ["ê"] = 6, ["í"] = 7, ["ó"] = 8,
	["ô"] = 11, ["õ"] = 12, ["ú"] = 14, ["ç"] = 15,
	["Á"] = 16, ["À"] = 17, ["Â"] = 18, ["Ã"] = 19, ["É"] = 20, ["Ê"] = 21, ["Í"] = 22, ["Ó"] = 23,
	["Ô"] = 24, ["Õ"] = 25, ["Ú"] = 26, ["Ç"] = 27,
}
for letter, byte in pairs(ACCENT_BYTES) do
	ACCENT_BYTES[letter] = string.char(byte)
end

--- Converts the accented letters of a UTF-8 text to the bytes the fonts draw them with.
--- Other non-ASCII characters are left as they are.
---@param text string
---@return string
local function toFontText(text)
	return (text:gsub("\195[\128-\191]", ACCENT_BYTES))
end

i18n = {
	language = "en-US",
	languages = {
		{ code = "en-US", label = "English" },
		{ code = "pt-BR", label = toFontText("Português (Brasil)") },
	},
	strings = { },
}

--- Switches the active language. Unknown codes and locale files that fail to load fall back to English.
---@param code string|nil
function i18n.SetLanguage(code)
	i18n.language = "en-US"
	i18n.strings = { }
	if not code or code == "en-US" then
		return
	end
	for _, language in ipairs(i18n.languages) do
		if language.code == code then
			local errMsg, strings = PLoadModule("Locales/"..code)
			if errMsg then
				ConPrintf("Failed to load language '%s': %s", code, errMsg)
			elseif type(strings) == "table" then
				i18n.language = code
				i18n.strings = { }
				for key, value in pairs(strings) do
					i18n.strings[key] = toFontText(value)
				end
			end
			return
		end
	end
end

--- Returns the translation of an English UI text, with {n} placeholders filled in.
---@param text string
---@return string
function T(text, ...)
	local out = i18n.strings[text] or text
	if select("#", ...) > 0 then
		local args = { ... }
		out = out:gsub("{(%d+)}", function(index)
			local value = args[tonumber(index)]
			if value ~= nil then
				return tostring(value)
			end
		end)
	end
	return out
end

--- Returns the title of a set for display. New sets are saved with the title "Default"
--- (or none), which shows translated; the saved title itself must stay as it is.
---@param title string|nil
---@return string
function DisplaySetTitle(title)
	if not title or title == "Default" then
		return T("Default")
	end
	return title
end

--- Returns the name of a build for display. A new build is named "Unnamed build", which is
--- also the file name "Save As" offers, so only the displayed text is translated.
---@param name string
---@return string
function DisplayBuildName(name)
	if name == "Unnamed build" then
		return T("Unnamed build")
	end
	return name
end
