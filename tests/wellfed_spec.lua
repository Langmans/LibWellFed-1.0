-- What the library says of a flask or food, by the buff it leaves.

describe("LibWellFed", function()
    ---@type LibWellFed
    local lib
    local TITANS, WISDOM, SUPREME_POWER, SORROW, MADNESS = 17626, 17627, 17628, 1213886, 1213897
    local STAMINA, AGILITY, HEALING, SPELL_DAMAGE = 1248406, 1248420, 1249927, 1249520
    local FISHING, HYJAL = 1249521, 1294007
    local SMOKED_DESERT_DUMPLINGS, SPICED_WOLF_MEAT, NIGHTFIN_SOUP = 24799, 19705, 18194
    local SUNFRUIT, SUNFRUIT_JUICE = 18125, 18141
    local ARCANE_INTELLECT = 10157

    before_each(function()
        lib = NewClient()
    end)

    it("tells flasks and food from any other buff", function()
        assert.are.equal("flask", lib:GetKind(TITANS))
        assert.are.equal("food", lib:GetKind(SPICED_WOLF_MEAT))
        assert.are.equal("food", lib:GetKind(SUNFRUIT))
        assert.are.equal("food", lib:GetKind(SUNFRUIT_JUICE))
        assert.is_nil(lib:GetKind(ARCANE_INTELLECT))
    end)

    it("lists them all, with their kind", function()
        local counts = { flask = 0, food = 0 }
        for spellID, kind in pairs(lib:GetBuffs()) do
            assert.are.equal(kind, lib:GetKind(spellID))
            assert.is_string(lib:GetStat(spellID))
            counts[kind] = counts[kind] + 1
        end
        assert.are.equal(12, counts.flask)
        assert.is_true(counts.food > 30)
    end)

    it("says what a buff gives", function()
        assert.are.equal("health", lib:GetStat(TITANS))
        assert.are.equal("mana", lib:GetStat(WISDOM))
        assert.are.equal("strength", lib:GetStat(SMOKED_DESERT_DUMPLINGS))
        assert.are.equal("spirit", lib:GetStat(SUNFRUIT_JUICE))
        assert.is_nil(lib:GetStat(ARCANE_INTELLECT))
    end)

    describe("the level of food", function()
        it("is that of the food when the buff comes from one level", function()
            assert.are.equal(1, lib:GetLevel(SPICED_WOLF_MEAT))
            assert.are.equal(45, lib:GetLevel(SMOKED_DESERT_DUMPLINGS))
        end)

        it("goes by how much it gives when the buff comes in all levels", function()
            assert.are.equal(1, lib:GetLevel(STAMINA, 1))
            assert.are.equal(25, lib:GetLevel(STAMINA, 10))
            assert.are.equal(25, lib:GetLevel(STAMINA, 14))
            assert.are.equal(45, lib:GetLevel(STAMINA, 20))
            assert.are.equal(45, lib:GetLevel(HEALING, 44))
            assert.are.equal(35, lib:GetLevel(SPELL_DAMAGE, 22))
        end)

        it("is unknown without that amount, and for what is no food", function()
            assert.is_nil(lib:GetLevel(STAMINA))
            assert.is_nil(lib:GetLevel(STAMINA, SECRET))
            assert.is_nil(lib:GetLevel(TITANS))
            assert.is_nil(lib:GetLevel(ARCANE_INTELLECT))
        end)
    end)

    describe("whether it helps somebody", function()
        it("goes by the class", function()
            assert.is_false(lib:Helps(WISDOM, "WARRIOR"))
            assert.is_false(lib:Helps(SUPREME_POWER, "ROGUE"))
            assert.is_false(lib:Helps(SORROW, "HUNTER"))
            assert.is_false(lib:Helps(MADNESS, "MAGE"))
            assert.is_false(lib:Helps(AGILITY, "PRIEST"))
            assert.is_false(lib:Helps(NIGHTFIN_SOUP, "WARRIOR"))
            assert.is_false(lib:Helps(HEALING, "WARLOCK"))
            assert.is_true(lib:Helps(SUPREME_POWER, "MAGE"))
            assert.is_true(lib:Helps(WISDOM, "HUNTER"))
            assert.is_true(lib:Helps(MADNESS, "WARRIOR"))
            assert.is_true(lib:Helps(TITANS, "MAGE"))
            assert.is_true(lib:Helps(STAMINA, "WARRIOR"))
        end)

        it("gives a class that can go more than one way the benefit of the doubt", function()
            for _, spellID in ipairs({ WISDOM, SUPREME_POWER, MADNESS, HEALING }) do
                assert.is_true(lib:Helps(spellID, "DRUID"))
            end
        end)

        it("goes by the specialization when that is known", function()
            local BALANCE, FERAL, RESTORATION = 11328, 11347, 11340
            assert.is_false(lib:Helps(SUPREME_POWER, "DRUID", FERAL))
            assert.is_false(lib:Helps(SUPREME_POWER, "DRUID", RESTORATION))
            assert.is_true(lib:Helps(SUPREME_POWER, "DRUID", BALANCE))
            assert.is_false(lib:Helps(MADNESS, "DRUID", BALANCE))
            assert.is_true(lib:Helps(MADNESS, "DRUID", FERAL))
            assert.is_true(lib:Helps(SORROW, "DRUID", RESTORATION))
        end)

        it("is never for what helps nobody fight", function()
            for _, class in ipairs({ "WARRIOR", "MAGE", "DRUID" }) do
                assert.is_false(lib:Helps(FISHING, class))
                assert.is_false(lib:Helps(HYJAL, class))
            end
        end)

        it("is unknown for any other buff", function()
            assert.is_nil(lib:Helps(ARCANE_INTELLECT, "WARRIOR"))
        end)
    end)

    it("gives the specialization of a talent tree, for who has no IDs of them", function()
        assert.are.equal(11347, lib:GetSpecOfTree("DRUID", 2))
        assert.are.equal(11559, lib:GetSpecOfTree("PALADIN", 3))
        assert.is_nil(lib:GetSpecOfTree("WARRIOR", 1))
        assert.is_nil(lib:GetSpecOfTree("DRUID", nil))
    end)

    describe("judging an aura", function()
        ---@return AuraData
        local function aura(spellID, amount)
            return { spellId = spellID, points = amount and { amount } } --[[@as AuraData]]
        end

        it("finds one that does nothing for them", function()
            assert.are.equal(lib.flaws.wrong, lib:Judge(aura(SUPREME_POWER), "WARRIOR", nil, 60))
            assert.are.equal("wrong", lib:Judge(aura(MADNESS), "DRUID", 11328, 60))
            assert.are.equal("wrong", lib:Judge(aura(FISHING, 8), "WARRIOR", nil, 1))
        end)

        it("finds food more than 25 levels below theirs", function()
            assert.are.equal(lib.flaws.weak, lib:Judge(aura(SPICED_WOLF_MEAT), "WARRIOR", nil, 60))
            assert.are.equal("weak", lib:Judge(aura(STAMINA, 10), "WARRIOR", nil, 60), "of level 25")
            assert.is_nil(lib:Judge(aura(STAMINA, 15), "WARRIOR", nil, 60), "of level 35")
            assert.is_nil(lib:Judge(aura(STAMINA, 1), "WARRIOR", nil, 20))
        end)

        it("allows food as far below as the addon says", function()
            assert.is_nil(lib:Judge(aura(STAMINA, 10), "WARRIOR", nil, 60, 35), "of level 25")
            assert.are.equal("weak", lib:Judge(aura(STAMINA, 10), "WARRIOR", nil, 60, 34))
            assert.are.equal("weak", lib:Judge(aura(STAMINA, 15), "WARRIOR", nil, 60, 15), "of level 35")
            assert.is_nil(lib:Judge(aura(SPICED_WOLF_MEAT), "WARRIOR", nil, 60, 60))
        end)

        it("tells the level of its food", function()
            assert.are.equal(25, lib:GetAuraLevel(aura(STAMINA, 10)))
            assert.are.equal(1, lib:GetAuraLevel(aura(SPICED_WOLF_MEAT)))
            assert.is_nil(lib:GetAuraLevel(aura(STAMINA, SECRET)))
            assert.is_nil(lib:GetAuraLevel({ spellId = STAMINA, points = SECRET }))
            assert.is_nil(lib:GetAuraLevel(aura(SECRET)))
            assert.is_nil(lib:GetAuraLevel(aura(TITANS)))
        end)

        it("finds nothing wrong with a good one, or any other buff", function()
            assert.is_nil(lib:Judge(aura(TITANS), "WARRIOR", nil, 60))
            assert.is_nil(lib:Judge(aura(SMOKED_DESERT_DUMPLINGS), "WARRIOR", nil, 60))
            assert.is_nil(lib:Judge(aura(ARCANE_INTELLECT), "WARRIOR", nil, 60))
        end)

        it("gives the benefit of the doubt when something is not known or hidden", function()
            assert.is_nil(lib:Judge(aura(STAMINA), "WARRIOR", nil, 60))
            assert.is_nil(lib:Judge(aura(STAMINA, SECRET), "WARRIOR", nil, 60))
            assert.is_nil(lib:Judge({ spellId = STAMINA, points = SECRET }, "WARRIOR", nil, 60))
            assert.is_nil(lib:Judge(aura(SECRET), "WARRIOR", nil, 60))
            assert.is_nil(lib:Judge(aura(SPICED_WOLF_MEAT), "WARRIOR"))
        end)

        it("also works where the client hides nothing, as on Era", function()
            lib = NewClient({ era = true })
            assert.are.equal("weak", lib:Judge(aura(SPICED_WOLF_MEAT), "WARRIOR", nil, 60))
        end)
    end)

    it("stays the same when an older or equal copy loads after it", function()
        LoadLibrary()
        assert.are.equal(lib, LibStub("LibWellFed-1.0"))
        assert.are.equal("flask", lib:GetKind(TITANS))
    end)
end)
