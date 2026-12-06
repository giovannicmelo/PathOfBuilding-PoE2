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

-- the plain letter of each accent byte in ACCENT_BYTES
local PLAIN_LETTERS = {
	["\1"] = "a", ["\2"] = "a", ["\3"] = "a", ["\4"] = "a", ["\5"] = "e", ["\6"] = "e", ["\7"] = "i", ["\8"] = "o",
	["\11"] = "o", ["\12"] = "o", ["\14"] = "u", ["\15"] = "c",
	["\16"] = "A", ["\17"] = "A", ["\18"] = "A", ["\19"] = "A", ["\20"] = "E", ["\21"] = "E", ["\22"] = "I", ["\23"] = "O",
	["\24"] = "O", ["\25"] = "O", ["\26"] = "U", ["\27"] = "C",
}

--- Replaces the accented letters of a displayed text (font bytes) with plain ones, for searches
--- typed without accents.
---@param text string
---@return string
function StripAccents(text)
	return (text:gsub("[\1-\31]", PLAIN_LETTERS))
end

i18n = {
	language = "en-US",
	languages = {
		{ code = "en-US", label = "English" },
		{ code = "pt-BR", label = toFontText("Português (Brasil)") },
	},
	strings = { },
}

i18n.ToFontText = toFontText

--- Switches the active language. Unknown codes and locale files that fail to load fall back to English.
---@param code string|nil
function i18n.SetLanguage(code)
	i18n.language = "en-US"
	i18n.strings = { }
	i18n.formats = nil
	i18n.statPrefixes = nil
	i18n.breakdownCache = { }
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
	if name == "Unnamed build" or name == "Imported build" then
		return T(name)
	end
	return name
end

--- Returns the type of a modifier source ("Tree", "Skill", "Quest") for the Source column of a
--- breakdown. Its keys are prefixed, since words such as "Skill" are already tab names in the locale.
---@param sourceType string
---@return string
function DisplaySourceType(sourceType)
	return i18n.strings["Mod source: "..sourceType] or sourceType
end

--- Returns a class or ascendancy name for display. The English name is what builds save and the code
--- looks up, so only the shown text is translated; keys are prefixed with "Class: ".
---@param name string
---@return string
function DisplayClassName(name)
	return i18n.strings["Class: "..tostring(name)] or name
end

--- Returns a gem or skill name for display. Builds save the English name and the code looks gems up
--- by it, so only the shown text is translated; keys are prefixed with "Skill: ".
---@param name string
---@return string
function DisplaySkillName(name)
	name = tostring(name)
	local out = i18n.strings["Skill: "..name]
	if not out then
		-- "Spectre: Monster" and "Companion: Monster" keep the monster name
		local prefix, rest = name:match("^(%a+): (.+)$")
		local format = prefix and i18n.strings["Skill: "..prefix..": {0}"]
		out = format and format:gsub("{0}", function() return rest end)
	end
	return out or name
end

--- Returns the name of an item variant ("Current", "Pre 0.4.0", "Spirit (Pre 0.4.0)", a skill or a class)
--- for display; the variant is always picked by index, so only the shown text changes.
---@param name string
---@return string
function DisplayVariantName(name)
	name = tostring(name)
	local out = i18n.strings["Variant: "..name]
	if out then
		return out
	end
	local version = name:match("^Pre (%d[%d%.]*)$")
	if version and i18n.strings["Variant: Pre {1}"] then
		return (i18n.strings["Variant: Pre {1}"]:gsub("{1}", function() return version end))
	end
	local base, note = name:match("^(.-) %((Pre %d[%d%.]*)%)$")
	if base then
		return DisplayVariantName(base).." ("..DisplayVariantName(note)..")"
	end
	local skill = DisplaySkillName(name)
	if skill ~= name then
		return skill
	end
	return DisplayClassName(name)
end

--- Returns the label of a skill stat set ("Normal Strikes", "Buff") for display; a stat set without
--- its own label is named after its skill.
---@param label string
---@return string
function DisplayStatSetLabel(label)
	return i18n.strings["Stat set: "..tostring(label)] or DisplaySkillName(label)
end

--- Returns the description of a gem for its tooltip, from the game client's translation.
---@param description string
---@return string
function DisplaySkillDescription(description)
	return i18n.strings["Skill description: "..description] or description
end

--- Returns the tag list of a gem ("AoE, Projectile, Fire") or its type ("Attack") for display.
---@param tags string
---@return string
function DisplayGemTags(tags)
	return (tags:gsub("[^,%s][^,]*", function(tag)
		return i18n.strings["Gem tag: "..tag]
	end))
end

--- Returns the family list of a support gem ("Seal, Increased Area of Effect") for display.
---@param families string
---@return string
function DisplayGemFamily(families)
	return (families:gsub("[^,%s][^,]*", function(family)
		return i18n.strings["Gem family: "..family]
	end))
end

--- Returns the name of a passive tree node for display; ascendancy start nodes are named after their ascendancy.
---@param name string
---@return string
function DisplayPassiveName(name)
	return i18n.strings["Passive: "..tostring(name)] or DisplayClassName(name)
end

--- Returns the flavour text of a passive tree node for display.
---@param text string
---@return string
function DisplayPassiveFlavour(text)
	return i18n.strings["Passive flavour: "..text] or text
end

local translateComposedStatLine

--- Returns a stat line ("15% increased chance to Shock") for display, from the game client's text.
--- The key is the line with each number replaced by {1}, {2}... in order, so scaled or summed values
--- still match; the translation puts them back where its language needs them.
---@param line string
---@return string
function TranslateStatLine(line)
	if i18n.language == "en-US" or type(line) ~= "string" then
		return line
	end
	-- a range "(10-20)" of an item mod counts as one value
	-- a "#" (an affix list entry shows a range of tiers as one) stands for a value too
	local values, parts, pos = { }, { }, 1
	while true do
		local first, last, whole, fraction = line:find("(%d+)(%.?%d*)", pos)
		local hash = line:find("#", pos, true)
		if hash and (not first or hash < first) then
			first, last, whole, fraction = hash, hash, "#", ""
		end
		if not first then
			break
		end
		local open = line:sub(first - 1, first - 1) == "-" and first - 2 or first - 1
		local rangeFirst, rangeLast = line:find("^%(%-?%d+%.?%d*%-%-?%d+%.?%d*%)", math.max(open, 1))
		if rangeFirst then
			first, last, whole, fraction = rangeFirst, rangeLast, line:sub(rangeFirst, rangeLast), ""
		elseif fraction == "." then
			-- a full stop after a number ends the sentence
			last, fraction = last - 1, ""
		end
		values[#values + 1] = whole..fraction
		parts[#parts + 1] = line:sub(pos, first - 1).."{"..#values.."}"
		pos = last + 1
	end
	parts[#parts + 1] = line:sub(pos)
	local key = table.concat(parts)
	local out = i18n.strings["Stat: "..key]
	if not out then
		return translateComposedStatLine(line) or line
	end
	return (out:gsub("{(%d+)}", function(index)
		return values[tonumber(index)]
	end))
end

--- Returns an affix list entry ("+# to maximum Life/#% increased Armour") for display, translating each line.
---@param label string
---@return string
function DisplayModLabel(label)
	if i18n.language == "en-US" then
		return label
	end
	local out = { }
	for line in (label.."/"):gmatch("(.-)/") do
		out[#out + 1] = TranslateStatLine(line)
	end
	return table.concat(out, "/")
end

--- Returns the tags of a mod ("physical_damage", "damage") joined by commas, translated for display;
--- internal tags without a translation stay as they are.
---@param tags string[]
---@return string
function DisplayModTags(tags)
	local out = { }
	for i, tag in ipairs(tags) do
		out[i] = i18n.strings["Mod tag: "..tag] or tag
	end
	return table.concat(out, ", ")
end

--- Returns the name of an affix ("of the Brute") for display.
---@param name string
---@return string
function DisplayAffixName(name)
	return i18n.strings["Affix: "..tostring(name)] or name
end

-- Lines the game composes from a prefix and another stat line ("Bonded: +10 to Armour",
-- "Notable Passive Skills in Radius also grant ...") or from a skill name ("Grants Skill: Level 5 Blink").
function translateComposedStatLine(line)
	local level, skill = line:match("^Grants Skill: Level (%S+) (.+)$")
	if level then
		return T("Grants Skill: Level {1} {2}", level, DisplaySkillName(skill))
	end
	skill = line:match("^Grants Skill: (.+)$")
	if skill then
		return T("Grants Skill: {1}", DisplaySkillName(skill))
	end
	-- "+(1-3) to Level of all Perfect Strike Skills" (Prism of Belief): the client names the skill after "habilidades"
	local amount, levelSkill = line:match("^([+-]?[%d%.%(%)%-]+) to Level of all (.+) Skills$")
	if amount and i18n.strings["Skill: "..levelSkill] then
		return T("{1} to Level of all {2} Skills", amount, DisplaySkillName(levelSkill))
	end
	if not i18n.statPrefixes then
		i18n.statPrefixes = { }
		for key, value in pairs(i18n.strings) do
			local prefix = key:match("^Stat prefix: (.+)$")
			if prefix then
				table.insert(i18n.statPrefixes, { prefix = prefix, value = value })
			end
		end
	end
	for _, entry in ipairs(i18n.statPrefixes) do
		if line:sub(1, #entry.prefix) == entry.prefix then
			local rest = line:sub(#entry.prefix + 1)
			local translated = TranslateStatLine(rest)
			if translated ~= rest then
				return entry.value..translated
			end
		end
	end
end

--- Returns the short name of an emotion ("Ire") shown beside the title of a notable passive for display.
---@param name string
---@return string
function DisplayEmotionName(name)
	return i18n.strings["Emotion: "..tostring(name)] or name
end

--- Returns a text of the quest rewards ("act", "area" or "name") for display.
---@param kind string
---@param text string
---@return string
function DisplayQuestText(kind, text)
	return i18n.strings["Quest "..kind..": "..tostring(text)] or text
end

--- Returns stat lines separated by line breaks, each one translated, for display.
---@param text string
---@return string
function TranslateStatLines(text)
	return (tostring(text):gsub("[^\r\n]+", function(line)
		local indent, rest = line:match("^(%s*)(.-)%s*$")
		return indent..TranslateStatLine(rest)
	end))
end

--- Returns the name of an item base type ("Expert Iron Cuirass") for display.
---@param name string
---@return string
function DisplayItemBase(name)
	return i18n.strings["Item base: "..tostring(name)] or name
end

--- Returns the flavour text lines of a unique item for display; the translation may break lines elsewhere.
---@param lines string[]
---@return string[]
function DisplayUniqueFlavour(lines)
	local translated = i18n.strings["Unique flavour: "..table.concat(lines, "\n")]
	if not translated then
		return lines
	end
	local out = { }
	for line in translated:gmatch("[^\n]+") do
		table.insert(out, line)
	end
	return out
end

--- Returns the name of an item for lists ("Title, Base"): unique names and bases translated.
--- Magic names keep their English affixes, which the base name sits between.
---@param item table
---@return string
function DisplayItemName(item)
	if item.title and item.baseName then
		return DisplayUniqueName(item.title)..", "..DisplayItemBase((item.baseName:gsub(" %(.+%)", "")))
	elseif item.baseName and item.name == item.baseName then
		return DisplayItemBase(item.name)
	elseif item.baseName and item.rarity == "MAGIC" then
		return DisplayMagicName(item) or item.name
	end
	return item.name
end

-- Index (1 = masculine, 2 = feminine singular; 3, 4 = plurals) of the form a prefix takes to agree with a base name.
local function baseAgreement(base)
	local word = base:match("^%S+") or base
	if word:match("as$") then
		return 4
	elseif word:match("os$") or word:match("ais$") or word:match("es$") then
		return 3
	elseif word:match("a$") or word:match("dade$") or word == "Corrente" or word == "Chave" or word == "Tese" or word == "Veste" then
		return 2
	end
	return 1
end

--- Returns the name of a normal or magic item for display, or nil when the name cannot be translated
--- (the English affixes are then shown as they are). The game writes the base first and the prefix agrees
--- with it in gender and number: "Sturdy Iron Cuirass of the Brute" becomes "Peitoral de Ferro Robusto do Bruto".
---@param item table
---@return string?
function DisplayMagicName(item)
	if i18n.language == "en-US" or not item.baseName then
		return nil
	end
	local base = DisplayItemBase((item.baseName:gsub(" %(.+%)", "")))
	local prefix = (item.namePrefix or ""):match("^%s*(.-)%s*$")
	local suffix = (item.nameSuffix or ""):match("^%s*(.-)%s*$")
	local parts = { base }
	if prefix ~= "" then
		local forms = i18n.strings["Affix forms: "..prefix]
		local word
		if forms then
			local index = baseAgreement(base)
			for form in (forms.."|"):gmatch("(.-)|") do
				index = index - 1
				if index == 0 then
					word = form
					break
				end
			end
		else
			word = i18n.strings["Affix: "..prefix]
		end
		if not word then
			return nil
		end
		parts[#parts + 1] = word
	end
	if suffix ~= "" then
		local word = i18n.strings["Affix: "..suffix]
		if not word then
			return nil
		end
		parts[#parts + 1] = word
	end
	return table.concat(parts, " ")
end

--- Returns the item type line with the origin of a unique ("Ezomyte Charm"); in Portuguese the
--- origin follows the type and agrees with its first word.
---@param origin string
---@param typeLabel string the translated type
---@return string
function DisplayItemOrigin(origin, typeLabel)
	local format = i18n.strings["Item origin: {1} {2}"]
	if not format then
		return origin.." "..typeLabel
	end
	local feminine = (typeLabel:match("^%S+") or ""):match("a$")
	local adjective = feminine and i18n.strings["Item origin: "..origin.." (f)"] or i18n.strings["Item origin: "..origin] or origin
	return (format:gsub("{(%d+)}", function(index)
		return index == "1" and adjective or typeLabel
	end))
end

--- Returns the name of a unique item for display.
---@param name string
---@return string
function DisplayUniqueName(name)
	return i18n.strings["Unique: "..tostring(name)] or name
end

-- Breakdown lines of the Calcs tab are built in English by the Calc modules (a spec reads them),
-- so they are translated only when shown. A key holding printf specifiers (%d, %.2f, %s) matches
-- the text with any value in their place; its translation keeps the specifiers in the same order.
local formatSpec = "%%[-+%d.]*[%%dfgs]"

local function formatToPattern(key)
	local parts = { "^" }
	local pos = 1
	for first, spec, after in key:gmatch("()("..formatSpec..")()") do
		parts[#parts + 1] = (key:sub(pos, first - 1):gsub("%W", "%%%0"))
		parts[#parts + 1] = spec == "%%" and "%%" or "(.-)"
		pos = after
	end
	parts[#parts + 1] = (key:sub(pos):gsub("%W", "%%%0"))
	parts[#parts + 1] = "$"
	return table.concat(parts)
end

local function translateFormatted(text)
	if not i18n.formats then
		i18n.formats = { }
		for key, value in pairs(i18n.strings) do
			if key:find(formatSpec) then
				table.insert(i18n.formats, { key = key, pattern = formatToPattern(key), value = value })
			end
		end
		-- the longest key is the most specific one
		table.sort(i18n.formats, function(a, b)
			return #a.key > #b.key
		end)
	end
	for _, format in ipairs(i18n.formats) do
		local captures = { text:match(format.pattern) }
		if captures[1] then
			local index = 0
			return (format.value:gsub(formatSpec, function(spec)
				if spec == "%%" then
					return "%"
				end
				index = index + 1
				-- a value may be English text chosen by the Calc modules, such as "overridden from"
				return i18n.strings[captures[index]] or captures[index]
			end))
		end
	end
end

local function translateBreakdownText(text)
	return i18n.strings[text] or translateFormatted(text)
end

--- Returns a breakdown line of the Calcs tab for display: the whole line if the locale has it,
--- otherwise each part in parentheses, such as "^8(base mana cost)".
---@param line string
---@return string
function TranslateBreakdownLine(line)
	if i18n.language == "en-US" or type(line) ~= "string" then
		return line
	end
	local out = i18n.breakdownCache[line]
	if not out then
		out = translateBreakdownText(line) or line:gsub("%(([^()]*)%)", function(inner)
			local translated = translateBreakdownText(inner)
			return translated and "("..translated..")"
		end)
		i18n.breakdownCache[line] = out
	end
	return out
end
