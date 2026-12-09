-- Path of Building
--
-- Class: Minion List
-- Minion list control.
--
local ipairs = ipairs
local t_insert = table.insert
local t_remove = table.remove
local s_format = string.format
local m_max = math.max

---@class MinionListControl: ListControl
local MinionListClass = newClass("MinionListControl", "ListControl")

function MinionListClass:MinionListControl(anchor, rect, data, list, dest, label, showCompanionStats)
	self:ListControl(anchor, rect, 16, "VERTICAL", not dest, list)
	self.data = data
	self.dest = dest
	self.showCompanionStats = showCompanionStats
	if dest then
		self.dragTargetList = { dest }
		self.label = label or "^7"..T("Available Spectres:")
		self.controls.add = new("ButtonControl"):ButtonControl({ "BOTTOMRIGHT", self, "TOPRIGHT" }, { 0, -2, 70, 18}, T("Add"), function()
			self:AddSel()
		end)
		self.controls.add.enabled = function()
			return self.selValue ~= nil and not isValueInArray(dest.list, self.selValue)
		end
	else
		self.label = label or "^7"..T("Spectres in Build:")
		self.controls.delete = new("ButtonControl"):ButtonControl({ "BOTTOMRIGHT", self, "TOPRIGHT" }, { 0, -2, 60, 18 }, T("Remove"), function()
			self:OnSelDelete(self.selIndex, self.selValue)
		end)
		self.controls.delete.enabled = function()
			return self.selValue ~= nil
		end
	end
	return self
end

function MinionListClass:AddSel()
	if self.dest and not isValueInArray(self.dest.list, self.selValue) then
		t_insert(self.dest.list, self.selValue)
	end
end

function MinionListClass:GetRowValue(column, index, minionId)
	local minion = self.data.minions[minionId]
	if column == 1 then
		return minion.name
	end
end

function MinionListClass:AddValueTooltip(tooltip, index, minionId)
	if tooltip:CheckForUpdate(minionId) then
		local minion = self.data.minions[minionId]
		local fireResist = self.showCompanionStats and minion.companionFireResist or minion.fireResist
		local coldResist = self.showCompanionStats and minion.companionColdResist or minion.coldResist
		local lightningResist = self.showCompanionStats and minion.companionLightningResist or minion.lightningResist
		local chaosResist = self.showCompanionStats and minion.companionChaosResist or minion.chaosResist
		tooltip.center = true
		tooltip:AddLine(20, "^7"..minion.name, "FONTIN SC")
		tooltip.center = false
		tooltip:AddSeparator(10)
		tooltip:AddLine(14, "^7"..T("Spectre Reservation: {1}", s_format("%s%d", colorCodes.SPIRIT, tostring(minion.spectreReservation))))
		tooltip:AddLine(14, "^7"..T("Companion Reservation: {1}", s_format("%s%s%%", colorCodes.SPIRIT, tostring(minion.companionReservation))))
		tooltip:AddLine(14, "^7"..T("Category: {1}", T(minion.monsterCategory)))
		tooltip:AddLine(14, "^7"..T("Life Multiplier: x{1}", s_format("%.2f", minion.life)))
		if minion.energyShield then
			tooltip:AddLine(14, "^7"..T("Energy Shield: {1}% of base Life", s_format("%d", minion.energyShield * 100)))
		end
		if minion.armour then
			tooltip:AddLine(14, "^7"..T("Armour Multiplier: x{1}", s_format("%.2f", 1 + minion.armour)))
		end
		if minion.evasion then
			tooltip:AddLine(14, "^7"..T("Evasion Multiplier: x{1}", s_format("%.2f", 1 + minion.evasion)))
		end
		tooltip:AddLine(14, s_format("^7"..T("Resistances:").." %s%d ^7/ %s%d ^7/ %s%d ^7/ %s%d",
			colorCodes.FIRE, fireResist,
			colorCodes.COLD, coldResist,
			colorCodes.LIGHTNING, lightningResist,
			colorCodes.CHAOS, chaosResist
		))
		tooltip:AddLine(14, "^7"..T("Base Damage: x{1}", s_format("%.2f", minion.damage)))
		tooltip:AddLine(14, "^7"..T("Base Attack Speed: {1}", s_format("%.2f", 1 / minion.attackTime)))
		tooltip:AddLine(14, "^7"..T("Base Movement Speed: {1}", s_format("%.2f", minion.baseMovementSpeed / 10)))
		if #minion.skillList > 0 then
			tooltip:AddSeparator(10)
			for _, skillId in ipairs(minion.skillList) do
				if self.data.skills[skillId] then
					local color = data.skillColorMap[self.data.skills[skillId].color] or colorCodes.NORMAL
					tooltip:AddLine(14, "^7"..T("Skill:").." " .. color .. self.data.skills[skillId].name)
				end
			end
		end
		tooltip:AddSeparator(10)
		if #minion.spawnLocation > 0 then
			local coloredLocations = {}
			for _, location in ipairs(minion.spawnLocation) do -- Print (Map) or (Act 7) in white, and map name in green.
				local mainText, bracket = location:match("^(.-)%s*(%b())%s*$")
				table.insert(coloredLocations, bracket and (colorCodes.RELIC .. mainText .. " " .. "^7" .. bracket) or (colorCodes.RELIC .. location))
			end
			for i, spawn in ipairs(coloredLocations) do
				if i == 1 then
					tooltip:AddLine(14, "^7"..T("Spawn: {1}", spawn))
				else
					tooltip:AddLine(14, s_format("^7%s%s", "            ", spawn)) -- Indented so all locations line up vertically in tooltip
				end
			end
		end
	end
end

function MinionListClass:GetDragValue(index, value)
	return "MinionId", value
end

function MinionListClass:CanReceiveDrag(type, value)
	return type == "MinionId" and not isValueInArray(self.list, value)
end

function MinionListClass:ReceiveDrag(type, value, source)
	t_insert(self.list, self.selDragIndex or #self.list + 1, value)
end

function MinionListClass:OnSelClick(index, minionId, doubleClick)
	if doubleClick and self.dest then
		self:AddSel()
	end
end

function MinionListClass:OnSelDelete(index, minionId)
	if not self.dest then
		t_remove(self.list, index)
		self.selIndex = nil
		self.selValue = nil
	end
end

---@class SpawnListControl: ListControl
local SpawnListClass = newClass("SpawnListControl", "ListControl")

function SpawnListClass:SpawnListControl(anchor, rect, data, list, label)
	self:ListControl(anchor, rect, 16, "VERTICAL", false)
	self.data = data
	self.label = label or "^7"..T("Available Items:")
	return self
end

function SpawnListClass:GetRowValue(column, index, spawnLocation)
		return spawnLocation
end
function SpawnListClass:AddValueTooltip(tooltip, index, value)
	if tooltip:CheckForUpdate(value) then
		local foundArea = nil
		for _, area in pairs(data.worldAreas) do
			if area.name == value and #area .monsterVarieties > 0 then
				foundArea = area
				break
			end
		end
		if foundArea then
			tooltip:AddLine(18, foundArea.name)
			if foundArea.description and foundArea.description ~= "" then
				tooltip:AddLine(14, colorCodes.CURRENCY .. '"' .. foundArea.description .. '"')
			end
			if foundArea.bossVarieties and #foundArea.bossVarieties > 0 then
				tooltip:AddLine(14, colorCodes.UNIQUE.. T("Bosses:").." ^7" .. table.concat(foundArea.bossVarieties, ", "))
			end
			tooltip:AddLine(14, "^7"..T("Area Level: {1}", foundArea.level))
			local biomeNameMap = {
				water_biome = "Water",
				mountain_biome = "Mountain",
				grass_biome = "Grass",
				forest_biome = "Forest",
				swamp_biome = "Swamp",
				desert_biome = "Desert",
				faridun_city = "Faridun City",
				ezomyte_city = "Ezomyte City",
				vaal_city = "Vaal City",
			}
			if #foundArea.tags > 0 then
				local biomeNameList = {}
				for _, tag in ipairs(foundArea.tags) do
					local biomeName = biomeNameMap[tag]
					if biomeName then
						table.insert(biomeNameList, T(biomeName))
					end
				end
				if #biomeNameList > 0 then
					tooltip:AddLine(14, "^7"..T("Biome: {1}", table.concat(biomeNameList, ", ")))
				end
			end
			tooltip:AddSeparator(10)
			tooltip:AddLine(14, "^7"..T("Spectres:"))
			for _, monsterName in ipairs(foundArea.monsterVarieties) do
				tooltip:AddLine(14, " - " .. monsterName)
			end
		elseif value == "Found in Maps" then
			-- no tooltip
		else
			tooltip:AddLine(18, "^7"..T("World area not found: {1}", tostring(value)))
		end
	end
end
