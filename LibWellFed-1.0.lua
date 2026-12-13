-- LibWellFed-1.0: knows flasks and food by the buff they leave on somebody: what it gives, for what level the
-- food is, and whether it does anything for how they play.
--
--   local flaw = LibStub("LibWellFed-1.0"):Judge(aura, "WARRIOR", nil, 60)
--   -- nil when it is fine, "wrong" when it does nothing for a warrior, "weak" when it is far below level 60

-- MINOR goes up by one with every new feature, and a release's tag is the MINOR it ships (README).
local MAJOR, MINOR = "LibWellFed-1.0", 2

---@type LibWellFed?
local lib = LibStub:NewLibrary(MAJOR, MINOR)
if not lib then return end

-- How far below somebody's own level their food may be when the addon doesn't say: at 60 it is food of 35 and up.
local BEHIND = 25
-- The levels food comes in, and what a buff that comes in all of them gives at each.
local LEVELS = { 1, 5, 15, 25, 35, 45 }
local STEPS = { 1, 3, 5, 10, 15, 20 }

---A table with each value under itself.
---@param values string[]
---@return table<string, string>
local function SelfKeyed(values)
    local enum = {}
    for _, value in ipairs(values) do
        enum[value] = value
    end
    return enum
end

-- What can be wrong with a flask or food: it does nothing for them, or it is too low a level.
lib.flaws = SelfKeyed({ "wrong", "weak" })

-- The most important thing a buff gives.
-- stylua: ignore
lib.stats = SelfKeyed({
    "stamina", "health", "armor", "resistance", "crit", "all",
    "strength", "agility", "attackPower",
    "intellect", "spirit", "mana",
    "spellDamage", "healing", "spellPower", -- spellPower: damage and healing
    "fishing", "herbalism", "speed", "nothing",
})
local stats = lib.stats

-- The specializations of the classes that can go more than one way, by LibSpecialization's IDs on WoW:
-- Forever, in the order of the talent trees.
---@type table<string, number[]>
local SPECS = {
    DRUID = { 11328, 11347, 11340 },
    PALADIN = { 11486, 11541, 11559 },
    PRIEST = { 11608, 11615, 11622 },
    SHAMAN = { 11326, 11363, 11362 },
}
local BALANCE, FERAL, RESTORATION_DRUID = unpack(SPECS.DRUID)
local HOLY_PALADIN, PROTECTION, RETRIBUTION = unpack(SPECS.PALADIN)
local DISCIPLINE, HOLY_PRIEST, SHADOW = unpack(SPECS.PRIEST)
local ELEMENTAL, ENHANCEMENT, RESTORATION_SHAMAN = unpack(SPECS.SHAMAN)

-- Whom a stat does nothing for: classes and specializations. Spell damage stays good for who hits things with
-- some spells in between: protection, retribution and enhancement.
---@type table<string|number, boolean>
local NO_WEAPON = {
    MAGE = true,
    PRIEST = true,
    WARLOCK = true,
    [BALANCE] = true,
    [RESTORATION_DRUID] = true,
    [HOLY_PALADIN] = true,
    [ELEMENTAL] = true,
    [RESTORATION_SHAMAN] = true,
}
---@type table<string|number, boolean>
local NO_MANA = { WARRIOR = true, ROGUE = true }
---@type table<string|number, boolean>
local NO_SPELLS = { WARRIOR = true, ROGUE = true, HUNTER = true, [FERAL] = true }
---@type table<string|number, boolean>
local NO_DAMAGE = {
    [RESTORATION_DRUID] = true,
    [HOLY_PALADIN] = true,
    [DISCIPLINE] = true,
    [HOLY_PRIEST] = true,
    [RESTORATION_SHAMAN] = true,
}
---@type table<string|number, boolean>
local NO_HEALING = {
    MAGE = true,
    WARLOCK = true,
    [BALANCE] = true,
    [PROTECTION] = true,
    [RETRIBUTION] = true,
    [SHADOW] = true,
    [ELEMENTAL] = true,
    [ENHANCEMENT] = true,
}
for who in pairs(NO_SPELLS) do
    NO_DAMAGE[who], NO_HEALING[who] = true, true
end
---@type table<string|number, boolean>
local EVERYBODY = setmetatable({}, {
    __index = function()
        return true
    end,
})

---A stat that is not in here is good for everybody.
---@type table<string, table<string|number, boolean>>
local uselessFor = {
    [stats.strength] = NO_WEAPON,
    [stats.agility] = NO_WEAPON,
    [stats.attackPower] = NO_WEAPON,
    [stats.intellect] = NO_MANA,
    [stats.spirit] = NO_MANA,
    [stats.mana] = NO_MANA,
    [stats.spellDamage] = NO_DAMAGE,
    [stats.healing] = NO_HEALING,
    [stats.spellPower] = NO_SPELLS,
    [stats.fishing] = EVERYBODY,
    [stats.herbalism] = EVERYBODY,
    [stats.speed] = EVERYBODY,
    [stats.nothing] = EVERYBODY,
}

---Buff -> what the flask gives.
---@type table<number, string>
local flasks = {
    [17626] = stats.health, -- the Titans
    [17627] = stats.mana, -- Distilled Wisdom
    [17628] = stats.spellDamage, -- Supreme Power
    [17629] = stats.resistance, -- Chromatic Resistance
    [1213886] = stats.spellPower, -- Unyielding Sorrow
    [1213892] = stats.spellDamage, -- Ancient Knowledge
    [1213897] = stats.attackPower, -- Madness
    [1213901] = stats.stamina, -- the Old Gods
    -- Stamina, and something else in Hyjal
    [1293740] = stats.stamina, -- Natural Accuracy
    [1293741] = stats.stamina, -- Natural Aggression
    [1293742] = stats.stamina, -- Natural Precision
    [1293743] = stats.stamina, -- Natural Swiftness
}

---Buff -> what the food gives, and the level it asks for. Nearly every one is called "Well Fed". A buff that
---comes from food of all levels, on WoW: Forever, has what it gives at each of LEVELS instead.
---@type table<number, LibWellFedFood>
local foods = {
    -- Stamina and Spirit
    [19705] = { stats.stamina, 1 },
    [19706] = { stats.stamina, 5 },
    [19708] = { stats.stamina, 15 },
    [24870] = { stats.stamina, 15 },
    [19709] = { stats.stamina, 25 },
    [19710] = { stats.stamina, 35 },
    [19711] = { stats.stamina, 45 },
    -- One stat
    [25694] = { stats.mana, 10 },
    [25941] = { stats.mana, 30 },
    [18194] = { stats.mana, 35 },
    [18191] = { stats.stamina, 35 },
    [18192] = { stats.agility, 35 },
    [18193] = { stats.spirit, 35 },
    [18222] = { stats.health, 35 },
    [470367] = { stats.healing, 35 },
    [18125] = { stats.strength, 45 }, -- Blessed Sunfruit
    [18141] = { stats.spirit, 45 }, -- Blessed Sunfruit Juice
    [22730] = { stats.intellect, 45 },
    [24799] = { stats.strength, 45 },
    [470361] = { stats.spellDamage, 45 },
    [25661] = { stats.stamina, 55 },
    -- Stamina and something else
    [1225778] = { stats.strength, 55 },
    [1225779] = { stats.agility, 55 },
    [1225780] = { stats.spellPower, 55 },
    [1225782] = { stats.all, 55 },
    -- WoW: Forever's
    [1248406] = { stats.stamina, STEPS },
    [1248420] = { stats.agility, STEPS },
    [1248421] = { stats.intellect, STEPS },
    [1248422] = { stats.strength, STEPS },
    [1302064] = { stats.strength, STEPS },
    [1249926] = { stats.spirit, STEPS },
    [1249519] = { stats.attackPower, { 2, 6, 10, 20, 30, 40 } },
    [1249520] = { stats.spellDamage, { 1, 4, 7, 14, 22, 28 } },
    [1249927] = { stats.healing, { 2, 7, 11, 22, 33, 44 } },
    [1249523] = { stats.crit, 35 },
    [1319310] = { stats.armor, 35 },
    [1249521] = { stats.fishing },
    [1249907] = { stats.herbalism },
    [1248688] = { stats.speed }, -- in Westfall
    [1294007] = { stats.speed }, -- in Hyjal
    [1283082] = { stats.nothing }, -- full of boar meat
}

lib.kinds = SelfKeyed({ "flask", "food" })
---@type table<number, string>
local kindBySpell = {}
for id in pairs(flasks) do
    kindBySpell[id] = lib.kinds.flask
end
for id in pairs(foods) do
    kindBySpell[id] = lib.kinds.food
end

---Whether a value the game gave is there and may be read: WoW: Forever hides some ("secret values").
---@param value LibWellFedValue
---@return boolean
local function Readable(value)
    return value ~= nil and not (issecretvalue and issecretvalue(value))
end

---What a buff is from; nil for any other buff.
---@param spellID number
---@return string? kind a lib.kinds value
function lib:GetKind(spellID)
    return kindBySpell[spellID]
end

---All buffs of flasks and food. The library's own table, to read only.
---@return table<number, string> kinds spell ID -> a lib.kinds value
function lib:GetBuffs()
    return kindBySpell
end

---The most important thing a flask or food gives; nil for any other buff.
---@param spellID number
---@return string? stat a lib.stats value
function lib:GetStat(spellID)
    local food = foods[spellID]
    return food and food[1] or flasks[spellID]
end

---The level the food of a buff asks for. nil for what is no food, helps nobody fight, or comes in all levels
---while the amount is not given or hidden.
---@param spellID number
---@param amount number? how much the buff gives: aura.points[1]
---@return number?
function lib:GetLevel(spellID, amount)
    local food = foods[spellID]
    local steps = food and food[2]
    if type(steps) ~= "table" then return steps end
    if not Readable(amount) then return nil end
    local level = LEVELS[1]
    for step, given in ipairs(steps) do
        if amount >= given then level = LEVELS[step] end
    end
    return level
end

---Whether a flask or food does anything for how somebody plays; nil for any other buff. While the
---specialization is not known, what any of the class may want does.
---@param spellID number
---@param class string "WARRIOR"
---@param specID number? LibSpecialization's, or from GetSpecOfTree
---@return boolean?
function lib:Helps(spellID, class, specID)
    local stat = self:GetStat(spellID)
    if not stat then return nil end
    local useless = uselessFor[stat]
    return not (useless and (useless[class] or useless[specID or 0]))
end

---The level the food behind an aura asks for; nil as with GetLevel, or when the client hides the aura.
---@param aura AuraData from C_UnitAuras
---@return number?
function lib:GetAuraLevel(aura)
    if not Readable(aura.spellId) then return nil end
    -- What is in it may be hidden as well, and a hidden value can't even be tested: GetLevel looks.
    ---@type number?
    local amount
    if Readable(aura.points) then amount = aura.points[1] end
    return self:GetLevel(aura.spellId, amount)
end

---What is wrong with the flask or food somebody has; nil when it is fine, when that can't be told, or for any
---other buff.
---@param aura AuraData from C_UnitAuras
---@param class string
---@param specID number?
---@param level number? theirs
---@param behind number? how far below that the food may be, instead of 25
---@return string? flaw a lib.flaws value
function lib:Judge(aura, class, specID, level, behind)
    if not Readable(aura.spellId) then return nil end
    if self:Helps(aura.spellId, class, specID) == false then return self.flaws.wrong end
    local asks = self:GetAuraLevel(aura)
    if asks and level and asks < level - (behind or BEHIND) then return self.flaws.weak end
    return nil
end

---The specialization that goes with a talent tree, for clients that know trees only, such as Classic Era; nil
---for a class of which it makes no difference here.
---@param class string
---@param tree number? 1 to 3
---@return number? specID
function lib:GetSpecOfTree(class, tree)
    local specs = SPECS[class]
    return specs and specs[tree or 0]
end
