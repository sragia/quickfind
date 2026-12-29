local _, QF = ...

local HEARTH = 'hearthstone, home, inn'

local SHARED = {
    spells = {
        3561, -- Teleport: Stormwind
        10059, -- Portal: Stormwind
        3562, -- Teleport: Ironforge
        11416, -- Portal: Ironforge
        3565, -- Teleport: Darnassus
        11419, -- Portal: Darnassus
        3567, -- Teleport: Orgrimmar
        11417, -- Portal: Orgrimmar
        3563, -- Teleport: Undercity
        11418, -- Portal: Undercity
        3566, -- Teleport: Thunder Bluff
        11420, -- Portal: Thunder Bluff
        18960, -- Teleport: Moonglade
        556, -- Astral Recall
    },
    toys = {},
    items = {
        [6948] = 'home, inn', -- Hearthstone
        [22589] = 'Karazhan', -- Atiesh, Greatstaff of the Guardian
        [22630] = 'Karazhan', -- Atiesh, Greatstaff of the Guardian
        [22631] = 'Karazhan', -- Atiesh, Greatstaff of the Guardian
        [22632] = 'Karazhan', -- Atiesh, Greatstaff of the Guardian
        [21711] = 'Moonglade', -- Lunar Festival Invitation
        [18149] = 'Frostwolf Keep', -- Rune of Recall
        [18150] = 'Dun Baldar', -- Rune of Recall
    },
}

local RETAIL = {
    spells = {
        32271, -- Teleport: Exodar
        32266, -- Portal: Exodar
        32272, -- Teleport: Silvermoon (Burning Crusade)
        32267, -- Portal: Silvermoon (Burning Crusade)
        49359, -- Teleport: Theramore
        49360, -- Portal: Theramore
        49358, -- Teleport: Stonard
        49361, -- Portal: Stonard
        33690, -- Teleport: Shattrath
        33691, -- Portal: Shattrath
        35715, -- Teleport: Shattrath
        35717, -- Portal: Shattrath
        88342, -- Teleport: Tol Barad
        88345, -- Portal: Tol Barad
        88344, -- Teleport: Tol Barad
        88346, -- Portal: Tol Barad
        132621, -- Teleport: Vale of Eternal Blossoms
        132620, -- Portal: Vale of Eternal Blossoms
        132627, -- Teleport: Vale of Eternal Blossoms
        132626, -- Portal: Vale of Eternal Blossoms
        176248, -- Teleport: Stormshield
        176246, -- Portal: Stormshield
        176242, -- Teleport: Warspear
        176244, -- Portal: Warspear
        281403, -- Teleport: Boralus
        281400, -- Portal: Boralus
        281404, -- Teleport: Dazar'alor
        281402, -- Portal: Dazar'alor
        53140, -- Teleport: Dalaran - Northrend
        53142, -- Portal: Dalaran - Northrend
        224869, -- Teleport: Dalaran - Broken Isles
        224871, -- Portal: Dalaran - Broken Isles
        344587, -- Teleport: Oribos
        344597, -- Portal: Oribos
        395277, -- Teleport: Valdrakken
        395289, -- Portal: Valdrakken
        446540, -- Teleport: Dornogal
        446534, -- Portal: Dornogal
        1259190, -- Teleport: Silvermoon City
        1259194, -- Portal: Silvermoon City
        120145, -- Ancient Teleport: Dalaran
        120146, -- Ancient Portal: Dalaran
        193759, -- Teleport: Hall of the Guardian
        50977, -- Death Gate
        126892, -- Zen Pilgrimage
        193753, -- Dreamwalk
        265225, -- Mole Machine
        312372, -- Return to Camp
        1238686, -- Rootwalking
    },
    toys = {
        [54452] = HEARTH, -- Ethereal Portal
        [64488] = HEARTH, -- The Innkeeper's Daughter
        [93672] = HEARTH, -- Dark Portal
        [142542] = HEARTH, -- Tome of Town Portal
        [162973] = HEARTH, -- Greatfather Winter's Hearthstone
        [163045] = HEARTH, -- Headless Horseman's Hearthstone
        [165669] = HEARTH, -- Lunar Elder's Hearthstone
        [165670] = HEARTH, -- Peddlefeet's Lovely Hearthstone
        [165802] = HEARTH, -- Noble Gardener's Hearthstone
        [166746] = HEARTH, -- Fire Eater's Hearthstone
        [166747] = HEARTH, -- Brewfest Reveler's Hearthstone
        [168907] = HEARTH, -- Holographic Digitalization Hearthstone
        [172179] = HEARTH, -- Eternal Traveler's Hearthstone
        [180290] = HEARTH, -- Night Fae Hearthstone
        [182773] = HEARTH, -- Necrolord Hearthstone
        [183716] = HEARTH, -- Venthyr Sinstone
        [184353] = HEARTH, -- Kyrian Hearthstone
        [188952] = HEARTH, -- Dominated Hearthstone
        [190196] = HEARTH, -- Enlightened Hearthstone
        [190237] = HEARTH, -- Broker Translocation Matrix
        [193588] = HEARTH, -- Timewalker's Hearthstone
        [200630] = HEARTH, -- Ohn'ir Windsage's Hearthstone
        [206195] = HEARTH, -- Path of the Naaru
        [208704] = HEARTH, -- Deepdweller's Earthen Hearthstone
        [209035] = HEARTH, -- Hearthstone of the Flame
        [210455] = HEARTH, -- Draenic Hologem
        [212337] = HEARTH, -- Stone of the Hearth
        [228940] = HEARTH, -- Notorious Thread's Hearthstone
        [235016] = HEARTH, -- Redeployment Module
        [236687] = HEARTH, -- Explosive Hearthstone
        [245970] = HEARTH, -- P.O.S.T. Master's Express Hearthstone
        [246565] = HEARTH, -- Cosmic Hearthstone
        [257736] = HEARTH, -- Lightcalled Hearthstone
        [263489] = HEARTH, -- Naaru's Enfold
        [263933] = HEARTH, -- Preyseeker's Hearthstone
        [264367] = HEARTH, -- Mycomancer's Hearthspore
        [265100] = HEARTH, -- Corewarden's Hearthstone
        [281136] = HEARTH, -- Hiveborne Hearthstone
        [281615] = HEARTH, -- Shadeweaver's Hearthstone
        [288912] = HEARTH, -- Wood-Cursed Hearthstone
        [110560] = 'Garrison', -- Garrison Hearthstone
        [140192] = 'Dalaran, Broken Isles', -- Dalaran Hearthstone
        [253629] = 'The Arcantina', -- Personal Key to the Arcantina
        [30542] = 'Area 52, Netherstorm', -- Dimensional Ripper - Area 52
        [30544] = 'Toshley\'s Station, Blade\'s Edge', -- Ultrasafe Transporter: Toshley's Station
        [18984] = 'Everlook, Winterspring', -- Dimensional Ripper - Everlook
        [18986] = 'Gadgetzan, Tanaris', -- Ultrasafe Transporter: Gadgetzan
        [48933] = 'Northrend', -- Wormhole Generator: Northrend
        [87215] = 'Pandaria', -- Wormhole Generator: Pandaria
        [112059] = 'Draenor', -- Wormhole Centrifuge
        [151652] = 'Argus', -- Wormhole Generator: Argus
        [168807] = 'Kul Tiras', -- Wormhole Generator: Kul Tiras
        [168808] = 'Zandalar', -- Wormhole Generator: Zandalar
        [172924] = 'Shadowlands', -- Wormhole Generator: Shadowlands
        [198156] = 'Dragon Isles', -- Wyrmhole Generator: Dragon Isles
        [221966] = 'Khaz Algar', -- Wormhole Generator: Khaz Algar
        [248485] = 'Quel\'Thalas, Midnight', -- Wormhole Generator: Quel'Thalas
        [169297] = 'Dun Baldar', -- Stormpike Insignia
        [169298] = 'Frostwolf Keep', -- Frostwolf Insignia
        [211788] = 'Gilneas City', -- Tess's Peacebloom
        [64457] = '', -- The Last Relic of Argus
        [276371] = 'Naigtal, Val, Umbral Base Camp', -- Lightveil Recall Beacon
        [136849] = '', -- Nature's Beacon
        [230850] = 'Bountiful Delve', -- Delve-O-Bot 7001
        [243056] = 'Dornogal', -- Delver's Mana-Bound Ethergate
        [266370] = 'Abundance', -- Dundun's Abundant Travel Method
        [129929] = 'Draenor, Outland', -- Ever-Shifting Mirror
        [151016] = 'Black Temple', -- Fractured Necrolyte Skull
        [130199] = 'Legion worlds', -- Legion Pocket Portal
        [140324] = 'Shal\'aran', -- Mobile Telemancy Beacon
    },
    items = {
        [28585] = HEARTH, -- Ruby Slippers
        [142298] = HEARTH, -- Astonishingly Scarlet Slippers
        [169064] = HEARTH, -- Mountebank's Colorful Cloak
        [37118] = HEARTH, -- Scroll of Recall
        [44314] = HEARTH, -- Scroll of Recall II
        [44315] = HEARTH, -- Scroll of Recall III
        [142543] = HEARTH, -- Scroll of Town Portal
        [163694] = HEARTH, -- Scroll of Luxurious Recall
        [185764] = HEARTH, -- Tome of Town Portal
        [232575] = HEARTH, -- Tome of Town Portal
        [265802] = HEARTH, -- Tome of Town Portal
        [250411] = HEARTH, -- Timerunner's Hearthstone
        [167075] = 'Rustbolt, Mechagon', -- Ultrasafe Transporter: Mechagon
        [40585] = 'Dalaran, Northrend', -- Signet of the Kirin Tor
        [40586] = 'Dalaran, Northrend', -- Band of the Kirin Tor
        [44934] = 'Dalaran, Northrend', -- Loop of the Kirin Tor
        [44935] = 'Dalaran, Northrend', -- Ring of the Kirin Tor
        [45688] = 'Dalaran, Northrend', -- Inscribed Band of the Kirin Tor
        [45689] = 'Dalaran, Northrend', -- Inscribed Loop of the Kirin Tor
        [45690] = 'Dalaran, Northrend', -- Inscribed Ring of the Kirin Tor
        [45691] = 'Dalaran, Northrend', -- Inscribed Signet of the Kirin Tor
        [48954] = 'Dalaran, Northrend', -- Etched Band of the Kirin Tor
        [48955] = 'Dalaran, Northrend', -- Etched Loop of the Kirin Tor
        [48956] = 'Dalaran, Northrend', -- Etched Ring of the Kirin Tor
        [48957] = 'Dalaran, Northrend', -- Etched Signet of the Kirin Tor
        [51557] = 'Dalaran, Northrend', -- Runed Signet of the Kirin Tor
        [51558] = 'Dalaran, Northrend', -- Runed Loop of the Kirin Tor
        [51559] = 'Dalaran, Northrend', -- Runed Ring of the Kirin Tor
        [51560] = 'Dalaran, Northrend', -- Runed Band of the Kirin Tor
        [139599] = 'Dalaran, Broken Isles', -- Empowered Ring of the Kirin Tor
        [142469] = 'Karazhan', -- Violet Seal of the Grand Magus
        [95050] = 'Brawl\'gar Arena', -- The Brassiest Knuckle
        [95051] = 'Bizmo\'s Brawlpub', -- The Brassiest Knuckle
        [118907] = 'Bizmo\'s Brawlpub', -- Pit Fighter's Punching Ring
        [118908] = 'Brawl\'gar Arena', -- Pit Fighter's Punching Ring
        [144391] = 'Bizmo\'s Brawlpub', -- Pugilist's Powerful Punching Ring
        [144392] = 'Brawl\'gar Arena', -- Pugilist's Powerful Punching Ring
        [166559] = 'Dazar\'alor', -- Commander's Signet of Battle
        [166560] = 'Boralus', -- Captain's Signet of Command
        [63206] = 'Stormwind', -- Wrap of Unity
        [63207] = 'Orgrimmar', -- Wrap of Unity
        [63352] = 'Stormwind', -- Shroud of Cooperation
        [63353] = 'Orgrimmar', -- Shroud of Cooperation
        [65360] = 'Stormwind', -- Cloak of Coordination
        [65274] = 'Orgrimmar', -- Cloak of Coordination
        [63378] = 'Hellscream\'s Grasp, Tol Barad', -- Hellscream's Reach Tabard
        [63379] = 'Baradin Base Camp, Tol Barad', -- Baradin's Wardens Tabard
        [46874] = 'Argent Tournament Grounds', -- Argent Crusader's Tabard
        [50287] = 'Booty Bay', -- Boots of the Bay
        [32757] = 'Black Temple entrance', -- Blessed Medallion of Karabor
        [103678] = 'Timeless Isle', -- Time-Lost Artifact
        [193000] = '', -- Ring-Bound Hourglass
        [189827] = '', -- Cartel Xy's Proof of Initiation
        [58487] = 'Deepholm', -- Potion of Deepholm
        [52251] = 'Dalaran', -- Jaina's Locket
        [37863] = 'Grim Guzzler, Blackrock Depths', -- Direbrew's Remote
        [128353] = 'Garrison Shipyard', -- Admiral's Compass
        [87548] = 'Pandaria digsite', -- Lorewalker's Lodestone
        [117389] = 'Draenor digsite', -- Draenor Archaeologist's Lodestone
        [118662] = 'Bladespire Citadel', -- Bladespire Relic
        [118663] = 'Karabor', -- Relic of Karabor
        [138448] = 'Margoss\'s Retreat', -- Emblem of Margoss
        [139590] = 'Ravenholdt Manor', -- Scroll of Teleport: Ravenholdt
        [140493] = 'Broken Isles, ley line', -- Adept's Guide to Dimensional Rifting
        [129276] = 'Azsuna, ley line', -- Beginner's Guide to Dimensional Rifting
        [141013] = 'Shala\'nir', -- Scroll of Town Portal: Shala'nir
        [141014] = 'Sashj\'tar', -- Scroll of Town Portal: Sashj'tar
        [141015] = 'Kal\'delar', -- Scroll of Town Portal: Kal'delar
        [141016] = 'Faronaar', -- Scroll of Town Portal: Faronaar
        [141017] = 'Lian\'tril', -- Scroll of Town Portal: Lian'tril
        [140319] = 'Dalaran', -- Khadgar's Beacon
        [223988] = 'Dalaran', -- Dalaran Hearthstone
        [247894] = 'Dalaran, Deadwind Pass', -- Dalaran Hearthstone
        [132119] = 'Orgrimmar', -- Orgrimmar Portal Stone
        [132120] = 'Stormwind', -- Stormwind Portal Stone
        [146796] = 'Krasus\' Landing, Dalaran', -- Dalaran Portal Stone
        [147354] = 'Krasus\' Landing, Dalaran', -- Lightbound Runestone
        [147878] = 'Stormwind', -- Prophet's Guidestone
        [147879] = 'Orgrimmar', -- Prophet's Guidestone
        [159671] = 'Magni\'s Encampment, Silithus', -- Silithus Portal Stone
        [159224] = 'Zuldazar royal chambers', -- Zuldazar Hearthstone
        [167228] = 'Port of Zandalar', -- Charm of Returning
        [181163] = 'Theater of Pain', -- Scroll of Teleport: Theater of Pain
        [184500] = 'Bastion', -- Attendant's Pocket Portal: Bastion
        [184501] = 'Revendreth', -- Attendant's Pocket Portal: Revendreth
        [184502] = 'Maldraxxus', -- Attendant's Pocket Portal: Maldraxxus
        [184503] = 'Ardenweald', -- Attendant's Pocket Portal: Ardenweald
        [184504] = 'Oribos', -- Attendant's Pocket Portal: Oribos
        [180817] = 'Ve\'nari\'s Refuge', -- Cypher of Relocation
        [202046] = 'Jeweled Coast, Stormsong', -- Lucky Tortollan Charm
        [204481] = 'Morqut Village', -- Morqut Hearth Totem
        [204802] = 'Zskera Vaults', -- Scroll of Teleport: Zskera Vaults
        [205456] = 'capital city', -- Lost Dragonscale
        [205458] = 'capital city', -- Lost Dragonscale
        [228996] = '', -- Relic of Crystal Connections
        [238727] = 'Infinite Bazaar near Dalaran', -- Nostwin's Voucher
        [252607] = 'Loaknit Den, Zul\'Aman', -- Abundant Beacon
        [249229] = 'Black Temple', -- Black Temple Scroll
        [249230] = 'Temple of Zin-Malor', -- Temple of Zin-Malor Scroll
        [249699] = 'Shadow Point', -- Shadowguard Translocator
        [276372] = 'Umbral Base Camp, Naigtal', -- Lightveil Recall Beacon
        [276373] = 'Umbral Base Camp, Val', -- Lightveil Recall Beacon
        [219222] = 'Timeless Isle', -- Time-Lost Artifact
        [92510] = 'Den, Durotar', -- Vol'jin's Hearthstone
        [234389] = 'Incontinental', -- Gallagio Loyalty Rewards Card: Silver
        [234390] = 'Incontinental', -- Gallagio Loyalty Rewards Card: Gold
        [234391] = 'Incontinental', -- Gallagio Loyalty Rewards Card: Platinum
        [234392] = 'Incontinental', -- Gallagio Loyalty Rewards Card: Black
        [234393] = 'Incontinental', -- Gallagio Loyalty Rewards Card: Diamond
        [234394] = 'Incontinental', -- Gallagio Loyalty Rewards Card: Legendary
        [61379] = 'Light\'s Hope Chapel', -- Gidwin's Hearthstone
        [68808] = 'Golden Keg, Stormwind', -- Hero's Hearthstone
        [68809] = 'Valley of Wisdom, Orgrimmar', -- Veteran's Hearthstone
        [172203] = 'Tranquillien', -- Cracked Hearthstone
        [173373] = 'Faol\'s Rest', -- Faol's Hearthstone
        [173528] = 'Booty Bay', -- Gilded Hearthstone
        [173537] = 'Uther\'s Tomb', -- Glowing Hearthstone
        [173716] = 'Moonglade', -- Mossy Hearthstone
        [191029] = 'Brill', -- Lilian's Hearthstone
        [201957] = 'Broken Tusk, Orgrimmar', -- Thrall's Hearthstone
        [173430] = 'The Nexus, Borean Tundra', -- Nexus Teleport Scroll
        [173523] = 'Tirisfal', -- Tirisfal Camp Scroll
        [173526] = 'Caer Darrow', -- Caer Darrow Scroll
        [173527] = 'Duskwood', -- Duskwood Scroll
        [173530] = 'Duskwood', -- Duskwood Scroll
        [173531] = 'Blasted Lands', -- Blasted Lands Scroll
        [173532] = 'Elwynn Forest', -- Elwynn Forest Scroll
        [173698] = 'Karazhan, Blasted Lands', -- Karazhan Scroll
        [173699] = 'Blasted Lands', -- Blasted Lands Scroll
        [119183] = 'Ashran', -- Scroll of Risky Recall
        [128502] = 'Tanaan', -- Hunter's Seeking Crystal
        [128503] = 'Tanaan', -- Master Hunter's Seeking Crystal
        [104110] = 'Watcher Alundra, Timeless Isle', -- Curious Bronze Timepiece
        [104113] = 'Watcher Lara, Timeless Isle', -- Curious Bronze Timepiece
        [169114] = 'Mechagon', -- Personal Time Displacer
        [156927] = 'Great Hall', -- Great Hall Recall
        [156632] = '', -- Silas' Stone of Transportation
        [45705] = 'Argent Tournament Grounds', -- Argent Tournament Invitation
        [162515] = 'Kul Tiras, Zandalar, fishing', -- Midnight Salmon
        [200613] = 'Aylaag camp', -- Aylaag Windstone Fragment
        [132523] = 'wormhole', -- Reaves Battery
        [144341] = 'wormhole', -- Rechargeable Reaves Battery
    },
}

local FOREVER = {
    spells = {
        1297659, -- Teleport: Dalaran
    },
    toys = {},
    items = {
        [18984] = 'Everlook, Winterspring', -- Dimensional Ripper - Everlook
        [18986] = 'Gadgetzan, Tanaris', -- Ultrasafe Transporter: Gadgetzan
        [17690] = 'Frostwolf Keep', -- Frostwolf Insignia Rank 1
        [17905] = 'Frostwolf Keep', -- Frostwolf Insignia Rank 2
        [17906] = 'Frostwolf Keep', -- Frostwolf Insignia Rank 3
        [17907] = 'Frostwolf Keep', -- Frostwolf Insignia Rank 4
        [17908] = 'Frostwolf Keep', -- Frostwolf Insignia Rank 5
        [17909] = 'Frostwolf Keep', -- Frostwolf Insignia Rank 6
        [17691] = 'Dun Baldar', -- Stormpike Insignia Rank 1
        [17900] = 'Dun Baldar', -- Stormpike Insignia Rank 2
        [17901] = 'Dun Baldar', -- Stormpike Insignia Rank 3
        [17902] = 'Dun Baldar', -- Stormpike Insignia Rank 4
        [17903] = 'Dun Baldar', -- Stormpike Insignia Rank 5
        [17904] = 'Dun Baldar', -- Stormpike Insignia Rank 6
        [260819] = 'Gadgetzan', -- EZ-Thro Field Transporter: Gadgetzan
        [260820] = 'Everlook', -- SAF-T Emergency Ripper: Everlook
        [260821] = 'Mount Hyjal', -- EZ and SAF Field Transporter: Mt. Hyjal
        [260823] = 'Mount Hyjal', -- Dimensional Transporter - Mt. Hyjal
        [282006] = 'Orgrimmar, Stormwind', -- Crumbling Hearthstone
        [17191] = 'Maraudon', -- Scepter of Celebras
        [213548] = 'party member', -- Scroll of Liminal Passage
        [191267] = 'Naxxramas Antechamber', -- Rune of Teleportation: Antechamber
        [191288] = 'Naxxramas Frostwyrm\'s Lair', -- Rune of Teleportation: Frostwyrm's Lair
    },
}

local function append(entries, group)
    for _, id in ipairs(group.spells) do
        table.insert(entries, { type = QF.LOOKUP_TYPE.SPELL, presetID = tostring(id) })
    end
    for _, kind in ipairs({ { group.toys, QF.LOOKUP_TYPE.TOY }, { group.items, QF.LOOKUP_TYPE.ITEM } }) do
        for id, words in pairs(kind[1]) do
            table.insert(entries, { type = kind[2], itemId = id, presetID = 'item:' .. id, tags = words })
        end
    end
end

QF.createPreset({
    name = 'Portals',
    description = 'Instance portals, and the teleports, portals and hearthstones you have',
    list = true,
    getData = function ()
        local entries = {}
        if not QF.IsForever() then
            for _, id in ipairs(QF.getInstancePortals()) do
                table.insert(entries, { type = QF.LOOKUP_TYPE.SPELL, presetID = id, always = true })
            end
        end
        append(entries, SHARED)
        append(entries, QF.IsForever() and FOREVER or RETAIL)
        return entries
    end
})
