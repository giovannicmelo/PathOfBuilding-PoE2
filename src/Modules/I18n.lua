-- Path of Building
--
-- Module: I18n
-- Translates user interface text.
-- The English source text is the key: T("Options") returns the translation for the
-- current language, or "Options" itself when there is none.
-- Placeholders {1}, {2}, ... are replaced by the extra arguments, so a translation can
-- reorder them: T("Couldn't move '{1}' to '{2}'", src, dst)
--

i18n = {
	language = "en-US",
	-- Labels stay ASCII until the bundled fonts gain glyphs beyond it
	languages = {
		{ code = "en-US", label = "English" },
		{ code = "pt-BR", label = "Portugues (Brasil)" },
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
				i18n.strings = strings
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
