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
local util    = require("openmw.util")
return {
    --- non-beast-race only. get this when not fully covered in sunny weather.
    SUNBURN_SPELL = "md_sunburn",
    --- get this when sprinting with low fatigue. boots in poor condition make it worse.
    BLISTERFOOT_SPELL = "md_blisterfoot",
    --- non-beast-race only. get this when in ash storms without adequate eye protection.
    ASHEYE_SPELL = "md_asheye",
    --- khajiit only. get this when swimming or in rain.
    KNOTFUR_SPELL = "md_knotfur",
    --- argonian only. get this when out of the water for too long.
    THINSCALE_SPELL = "md_thinscale",
    --- get this when eating raw ingredients that have negative effects.
    CHURN_SPELL = "md_churn",
    --- get this when you fizzle a spellcast
    DREAMFALL_SPELL = "md_dreamfall",
    --- get this when you take too much damage across 4 seconds
    WOUNDED_SPELL = "md_wounded"
}
