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
local MOD_NAME = require("scripts.AshVigil.ns")
local vfs      = require('openmw.vfs')
local markup     = require('openmw.markup')
local core       = require('openmw.core')
local types   = require('openmw.types')
local settings = require("scripts.AshVigil.settings.settings")
local collection = require("scripts.AshVigil.collection")

---@class Gear
---@field meshID string basename of mesh, lowercased.
---@field eyeProtection boolean true if eyes are protected

---@type {[string]: Gear}
local gear    = {}

local function normalizeMeshPath(path)
    path = path:lower():gsub("\\", "/")
    path = path:match("([^/]+)$") or path
    path = path:gsub("(%.[^%.]+)$", "")
    return path
end

local function load()
    local count = 0
    local function hasSuffix(str, suffix)
        if #suffix == 0 then return true end
        return str:sub(- #suffix) == suffix
    end

    ---@param v Gear
    local function loadGear(v)
        v.meshID = v.meshID:lower()
        v.eyeProtection = v.eyeProtection == true
        return v
    end

    local function loadFile(fileName)
        local result = markup.loadYaml(fileName)
        for _, v in ipairs(result.gear) do
            ---@cast v Gear
            local parsed = loadGear(v)
            if parsed then
                gear[normalizeMeshPath(v.meshID)] = v
                count = count + 1
            end
        end
    end


    for fileName in vfs.pathsWithPrefix("scripts\\" .. MOD_NAME .. "\\gear") do
        if hasSuffix(fileName:lower(), ".yaml") then
            loadFile(fileName)
        end
    end

    settings.debugPrint("Loaded " .. tostring(count) .. " gear entries.")
end

load()

---comment
---@param record table?
---@return Gear?
function GetGearInfo(record)
    if record and record.model then
        return normalizeMeshPath(record.model)
    end
    return nil
end

return {
    GetGearInfo = GetGearInfo
}
