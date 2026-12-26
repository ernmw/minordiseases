--[[
MinorDiseases for OpenMW.
Copyright (C) 2026 Erin Pentecost

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU Affero General Public License as
published by the Free Software Foundation, either version 3 of the
License, or (at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU Affero General Public License for more details.

You should have received a copy of the GNU Affero General Public License
along with this program.  If not, see <https://www.gnu.org/licenses/>.
]]
local MOD_NAME   = require("scripts.MinorDiseases.ns")
local types        = require("openmw.types")
local world        = require("openmw.world")

local function getRecord(entity)
    return entity.type.records[entity.recordId]
end

local function onAddItem(data)
    if data.actor:isValid() then
        local item = world.createObject(data.item, 1)
        item:moveInto(types.Actor.inventory(data.actor))
        print("Added "..tostring(data.item).." to "..tostring(getRecord(data.actor).id))
    end
end

return {
    eventHandlers = {
        [MOD_NAME .. "onAddItem"] = onAddItem,
    },
}
