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
local util = require("openmw.util")

return {
    DISEASES = {
        --- non-beast-race only. get this in sunny weather. clothes give more resistance.
        --- weaknesstofire 5
        --- drainattribute willpower 5
        SUNBURN_SPELL = "md_sunburn",
        --- get this when sprinting with low fatigue. boots in poor condition make it worse.
        --- drainskill athletics 5
        --- drainskill acrobatics 5
        BLISTERFOOT_SPELL = "md_blisterfoot",
        --- beast races have inherent resistance to this. get this when in ash storms without adequate eye protection.
        --- blind 10
        ASHEYE_SPELL = "md_asheye",
        --- khajiit only. get this when swimming or in rain.
        --- drainattribute agility 5
        --- drainattribute endurance 5
        KNOTFUR_SPELL = "md_knotfur",
        --- argonian only. get this when out of the water for too long.
        --- weaknesstocommondisease 15
        --- drainskill unarmored 15
        THINSCALE_SPELL = "md_thinscale",
        --- get this when eating raw ingredients that have negative effects.
        --- weaknesstopoison 20
        --- drainattribute personality 5
        CHURN_SPELL = "md_churn",
        --- get this when out in blizzard or snow.
        --- drainattribute strength 5
        --- drainattribute athletics 5
        FROSTBITE_SPELL = "md_frostbite",
        --- get this when you fizzle a spellcast.
        --- drainmagicka 15
        --- weaknesstomagicka 15
        DREAMFALL_SPELL = "md_dreamfall",
        --- get this when you take too much damage across 4 seconds.
        --- drainfatigue 30
        WOUNDED_SPELL = "md_wounded",
    },
    BOOK = "md_diseasebook"
}


--[[
<DIV ALIGN="CENTER"><FONT COLOR="000000" SIZE="3" FACE="Magic Cards"><BR>
Common Ailments<BR><BR>
<DIV ALIGN="CENTER"><BR>
Compiled by Pandra D'andran<BR>
Imperial Era 422<BR>
<DIV ALIGN="LEFT"><BR>
Asheye presents as eye irritation and gray tears. Commonly caught through exposure to ash-filled air. Advise patient to wear adequate eye protection.
<BR>
Blisterfoot presents as a red rash, occasionally accompanied by pus-filled boils, on the soles of the feet or between toes. Advise patient to wear boots in good condition, and to only run when not fatigued.
<BR>
Churn presents as stomach irritation, burping, and hives about the neck. Advise patient to only eat cooked food.
<BR>
Dreamfall presents as mild auditory hallucinations and sensitivity to magic. Commonly seen among apprentice mages. Advise patient to not attempt casting spells beyond their ability.
<BR>
Frostbite presents as red or black and numb tissue. Advise patient to stay out of blizzards.
<BR>
Knotfur is a Khajiit disease. Presents as knotted, clumpy fur that smells of rot. Advise patient to avoid spending long periods of time in wet conditions.
<BR>
Sunburn is a disease of men and mer. Presents as a burning red rash and sloughing skin. Advise patient to wear clothing on sunny days.
<BR>
Thinscale is an Argnonian disease. Presents as flaky, splitting scales, commonly about the chest and hands. Advise patient to moisturize adequately.
<BR>
Deathbrush may occur if a patient suffers a greivous wound. Presents as generalized malaise following an injury. Advise patient to seek out safer hobbies.
<BR>
]]
