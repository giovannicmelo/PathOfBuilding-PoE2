describe("I18n", function()
	after_each(function()
		i18n.SetLanguage("en-US")
	end)

	describe("T", function()
		it("returns the English text when there is no translation", function()
			i18n.SetLanguage("en-US")
			assert.are.equals("Options", T("Options"))
		end)

		it("fills placeholders in order", function()
			assert.are.equals("Version 1.2 (today)", T("Version {1} ({2})", "1.2", "today"))
		end)

		it("fills placeholders in the order the translation uses", function()
			i18n.strings = { ["{1} to {2}"] = "{2} de {1}" }
			assert.are.equals("b de a", T("{1} to {2}", "a", "b"))
		end)

		it("keeps percent signs in arguments", function()
			assert.are.equals("Error: 50% done", T("Error: {1}", "50% done"))
		end)
	end)

	describe("SetLanguage", function()
		it("loads the pt-BR translations", function()
			i18n.SetLanguage("pt-BR")
			assert.are.equals("pt-BR", i18n.language)
			-- "Opções", with ç and õ converted to their font bytes
			assert.are.equals("Op\15\12es", T("Options"))
		end)

		it("translates breakdown lines by label, format and captured value", function()
			i18n.SetLanguage("pt-BR")
			-- a label in parentheses built by concatenation, matched by the key "base %s cost"
			assert.are.equals("129.00 ^8(custo base de mana)", TranslateBreakdownLine("129.00 ^8(base mana cost)"))
			-- a whole line with a value
			assert.are.equals("Chance combinada:", TranslateBreakdownLine("Combined chance:"))
			-- text the locale does not have stays as it is
			assert.are.equals("x 2 ^8(not a known label)", TranslateBreakdownLine("x 2 ^8(not a known label)"))
			-- a combat buff list item, a trigger message and a drained resource line with its colour code
			assert.are.equals("3 cargas de poder", TranslateBreakdownLine("3 Power Charges"))
			assert.are.equals("Acionador de Frostbolt: Spark", TranslateBreakdownLine("Frostbolt's Trigger: Spark"))
			assert.are.equals("\t120 ^xE05030Vida ^7(30 restante)", TranslateBreakdownLine("\t120 ^xE05030Life ^7(30 remaining)"))
			-- table cells: a conversion with a damage type and the labels of an ailment effect
			assert.are.equals("50% como Fogo", TranslateBreakdownLine("50% as Fire"))
			assert.are.equals("20.00% ^8(atual, desejado)", TranslateBreakdownLine("20.00% ^8(current, desired)"))
			-- a table label with a value appended by the Calc modules
			assert.are.equals("Efeito de afli\15\4o resultante ^8(com ^720% ^8de eletrifica\15\4o no inimigo)^7", TranslateBreakdownLine("Resulting ailment effect ^8(with a ^720% ^8Shock on the enemy)^7"))
			i18n.SetLanguage("en-US")
			assert.are.equals("129.00 ^8(base mana cost)", TranslateBreakdownLine("129.00 ^8(base mana cost)"))
		end)

		it("translates modifier source types apart from tab names", function()
			i18n.SetLanguage("pt-BR")
			assert.are.equals("Habilidade", DisplaySourceType("Skill"))
			assert.are.equals("Thorns", DisplaySourceType("Thorns"))
			i18n.SetLanguage("en-US")
			assert.are.equals("Skill", DisplaySourceType("Skill"))
		end)

		it("translates class and ascendancy names for display only", function()
			i18n.SetLanguage("pt-BR")
			assert.are.equals("Estrategista", DisplayClassName("Tactician"))
			assert.are.equals("Unknown Class", DisplayClassName("Unknown Class"))
			i18n.SetLanguage("en-US")
			assert.are.equals("Tactician", DisplayClassName("Tactician"))
		end)

		it("translates gem and skill names for display only", function()
			i18n.SetLanguage("pt-BR")
			assert.are.equals("Arco Voltaico", DisplaySkillName("Arc"))
			-- a spectre keeps the monster name
			assert.are.equals("Espectro: Some Monster", DisplaySkillName("Spectre: Some Monster"))
			assert.are.equals("Not A Gem", DisplaySkillName("Not A Gem"))
			-- stat set labels have their own names; one named after its skill falls back to the skill name
			assert.are.equals("Golpes Normais", DisplayStatSetLabel("Normal Strikes"))
			assert.are.equals("B\11nus", DisplayStatSetLabel("Buff"))
			assert.are.equals("Arco Voltaico", DisplayStatSetLabel("Arc"))
			-- searches typed without accents match the displayed name
			assert.are.equals("Investida com Escudo", StripAccents(DisplaySkillName("Shield Charge")))
			assert.are.equals("Nova Glacial", StripAccents(DisplaySkillName("Ice Nova")))
			assert.are.equals("cancao", StripAccents("can\15\4o"))
			assert.are.equals("Area, Projetil, Fogo", StripAccents(DisplayGemTags("AoE, Projectile, Fire")))
			assert.are.equals("Ataque", DisplayGemTags("Attack"))
			assert.are.equals("Selo, Area de Efeito Aumentada", StripAccents(DisplayGemFamily("Seal, Increased Area of Effect")))
			i18n.SetLanguage("en-US")
			assert.are.equals("Arc", DisplaySkillName("Arc"))
		end)

		it("describes gem stats with the game client's text", function()
			local stats = { ["%_chance_to_gain_frenzy_charge_on_mine_detonated_targeting_an_enemy"] = 50 }
			i18n.SetLanguage("pt-BR")
			local lines = data.describeStats(stats, "gem_stat_descriptions")
			assert.are.equals("50% de chance de ganhar 1 carga de frenesi quando uma mina de habilidade\nreforcada e detonada contra um inimigo", StripAccents(lines[1]))
			i18n.SetLanguage("en-US")
			lines = data.describeStats(stats, "gem_stat_descriptions")
			assert.are.equals("50% chance to gain a Frenzy Charge when a Mine from Supported\nSkills is Detonated targeting an Enemy", lines[1])
		end)

		it("translates passive tree names and stat lines by template", function()
			i18n.SetLanguage("pt-BR")
			assert.are.equals("Imolacao", StripAccents(DisplayPassiveName("Immolation")))
			-- an ascendancy start node is named after its ascendancy
			assert.are.equals("Estrategista", DisplayPassiveName("Tactician"))
			assert.are.equals("Chance de eletrificar aumentada em 15%", TranslateStatLine("15% increased chance to Shock"))
			-- a value scaled by a jewel still matches the template
			assert.are.equals("Dano eletrico aumentado em 12.5%", StripAccents(TranslateStatLine("12.5% increased Lightning Damage")))
			assert.are.equals("Not a stat line 5", TranslateStatLine("Not a stat line 5"))
			i18n.SetLanguage("en-US")
			assert.are.equals("15% increased chance to Shock", TranslateStatLine("15% increased chance to Shock"))
		end)

		it("translates item names and mod lines", function()
			i18n.SetLanguage("pt-BR")
			assert.are.equals("A Bigorna", DisplayUniqueName("The Anvil"))
			assert.are.equals("Couraca Abissal", StripAccents(DisplayItemBase("Abyssal Cuirass")))
			assert.are.equals("+37 de vida maxima", StripAccents(TranslateStatLine("+37 to maximum Life")))
			-- a range of the unique database counts as one value
			assert.are.equals("+(30-40) de vida maxima", StripAccents(TranslateStatLine("+(30-40) to maximum Life")))
			-- lines the game composes from a prefix or a skill name
			assert.are.equals("Vinculado: +37 de vida maxima", StripAccents(TranslateStatLine("Bonded: +37 to maximum Life")))
			assert.are.equals("Concede a Habilidade: Nivel 5 Arco Voltaico", StripAccents(TranslateStatLine("Grants Skill: Level 5 Arc")))
			assert.are.equals("+2 ao nivel de todas as habilidades Golpe Perfeito", StripAccents(TranslateStatLine("+2 to Level of all Perfect Strike Skills")))
			assert.are.equals("+(1-3) ao nivel de todas as habilidades Golpe Perfeito", StripAccents(TranslateStatLine("+(1-3) to Level of all Perfect Strike Skills")))
			assert.are.equals("Bonded: not a stat", TranslateStatLine("Bonded: not a stat"))
			-- an affix list entry shows a tier range as "#"; its lines are joined by "/"
			assert.are.equals("+# de vida maxima", StripAccents(TranslateStatLine("+# to maximum Life")))
			assert.are.equals("+# de vida maxima/+# de vida maxima", StripAccents(DisplayModLabel("+# to maximum Life/+# to maximum Life")))
			assert.are.equals("do Bruto", DisplayAffixName("of the Brute"))
			-- quest rewards of the config tab; stat lines keep their line breaks and indents
			assert.are.equals("Ato 2", DisplayQuestText("act", "Act 2"))
			assert.are.equals("Not a quest", DisplayQuestText("name", "Not a quest"))
			local lines = TranslateStatLines("+5 to Strength\n\t+1 Charm Slot")
			assert.is_truthy(lines:find("\n\t", 1, true))
			assert.are_not.equals("+5 to Strength\n\t+1 Charm Slot", lines)
			assert.are.same({ "Forje sua perseveran\15a na Bigorna da F\5." }, DisplayUniqueFlavour({ "Forge your Perseverance on the Anvil of Faith." }))
			-- list names of a unique and of a normal item; a magic name keeps its English affixes
			assert.are.equals("A Bigorna, Couraca Abissal", StripAccents(DisplayItemName({ title = "The Anvil", baseName = "Abyssal Cuirass", name = "The Anvil, Abyssal Cuirass" })))
			assert.are.equals("Couraca Abissal", StripAccents(DisplayItemName({ baseName = "Abyssal Cuirass", name = "Abyssal Cuirass" })))
			assert.are.equals("Heavy Abyssal Cuirass", DisplayItemName({ baseName = "Abyssal Cuirass", name = "Heavy Abyssal Cuirass" }))
			-- a magic name is base, prefix (agreeing with the base), suffix; an unknown affix keeps the English name
			local magic = { rarity = "MAGIC", baseName = "Abyssal Cuirass", name = "Robust Abyssal Cuirass of the Brute", namePrefix = "Robust ", nameSuffix = " of the Brute" }
			assert.are.equals("Couraca Abissal Robusta do Bruto", StripAccents(DisplayItemName(magic)))
			assert.are.equals("Couraca Abissal do Bruto", StripAccents(DisplayMagicName({ baseName = "Abyssal Cuirass", namePrefix = "", nameSuffix = " of the Brute" })))
			assert.is_nil(DisplayMagicName({ baseName = "Abyssal Cuirass", namePrefix = "Nonexistent ", nameSuffix = "" }))
			i18n.SetLanguage("en-US")
			assert.is_nil(DisplayMagicName(magic))
			i18n.SetLanguage("pt-BR")
			-- mod tags and item variants; internal tags and unknown variants stay as they are
			assert.are.equals("dano fisico, dano, unveiled_mod", StripAccents(DisplayModTags({ "physical_damage", "damage", "unveiled_mod" })))
			assert.are.equals("Atual", DisplayVariantName("Current"))
			assert.are.equals("Antes da 0.4.0", DisplayVariantName("Pre 0.4.0"))
			assert.are.equals("Espirito (Antes da 0.4.0)", StripAccents(DisplayVariantName("Spirit (Pre 0.4.0)")))
			assert.are.equals("Weird Variant", DisplayVariantName("Weird Variant"))
			-- the origin follows the type and agrees with it
			assert.are.equals("Patu\1 Ezomyta", DisplayItemOrigin("Ezomyte", "Patu\1"))
			assert.are.equals("Ma\15a Kalguurana", DisplayItemOrigin("Kalguuran", "Ma\15a"))
			assert.are.equals("Escudo Kalguurano", DisplayItemOrigin("Kalguuran", "Escudo"))
			i18n.SetLanguage("en-US")
			assert.are.equals("The Anvil", DisplayUniqueName("The Anvil"))
			assert.are.equals("Ezomyte Charm", DisplayItemOrigin("Ezomyte", "Charm"))
		end)

		it("falls back to English for an unknown language", function()
			i18n.SetLanguage("xx-XX")
			assert.are.equals("en-US", i18n.language)
			assert.are.equals("Options", T("Options"))
		end)
	end)

	describe("locale files", function()
		local function sortedMatches(text, pattern)
			local found = { }
			for match in text:gmatch(pattern) do
				table.insert(found, match)
			end
			table.sort(found)
			return table.concat(found, " ")
		end

		for _, language in ipairs(i18n.languages) do
			if language.code ~= "en-US" then
				local strings = LoadModule("Locales/"..language.code)

				it(language.code.." keeps placeholders and color codes of every key", function()
					for key, translation in pairs(strings) do
						assert.are.equals(sortedMatches(key, "{%d+}"), sortedMatches(translation, "{%d+}"), key)
						assert.are.equals(sortedMatches(key, "%^x%x%x%x%x%x%x"), sortedMatches(translation, "%^x%x%x%x%x%x%x"), key)
						-- ^7 only resets to the default colour; a translation may need extra ones after reordering words
						assert.are.equals(sortedMatches(key, "%^[0-689]"), sortedMatches(translation, "%^[0-689]"), key)
					end
				end)

				it(language.code.." keeps printf specifiers of every key in order", function()
					-- breakdown keys are matched against formatted text and refilled in this order
					local function specifiers(text)
						local found = { }
						for spec in text:gmatch("%%[-+%d.]*[%%dfgs]") do
							table.insert(found, spec)
						end
						return table.concat(found, " ")
					end
					for key, translation in pairs(strings) do
						assert.are.equals(specifiers(key), specifiers(translation), key)
					end
				end)

				it(language.code.." uses only characters the fonts can draw", function()
					-- accented letters become control bytes when the language is loaded; nothing else may stay beyond ASCII
					i18n.SetLanguage(language.code)
					local converted = i18n.strings
					i18n.SetLanguage("en-US")
					assert.are.equals(language.code, converted["Options"] and language.code)
					for key, translation in pairs(converted) do
						assert.is_nil(translation:find("[\128-\255]"), key)
					end
				end)
			end
		end
	end)
end)
