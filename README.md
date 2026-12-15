# LibWellFed-1.0

[![CI](https://github.com/Langmans/LibWellFed-1.0/actions/workflows/ci.yml/badge.svg)](https://github.com/Langmans/LibWellFed-1.0/actions/workflows/ci.yml)
![Coverage](https://img.shields.io/badge/coverage-100%25-brightgreen)
![WoW: Forever](https://img.shields.io/badge/WoW-Forever%20%2816001%29-c79c6e)
![WoW: Classic Era](https://img.shields.io/badge/WoW-Classic%20Era%20%2811509%29-c79c6e)
[![License: MIT](https://img.shields.io/badge/license-MIT-yellow)](https://github.com/Langmans/LibWellFed-1.0/blob/main/LICENSE)

Knows the flasks and food of World of Warcraft by the **buff** they leave on
somebody, for addons that check who came prepared.

> [!NOTE]
> **Inspiration:** the flask and well-fed checks I remember from raid tools like CTRaid and oRA3.
> Lightsworn needed one, so it became a library.

It answers:

- is this buff from a flask, or from food?
- what does it give, and for what level was the food?
- does that do anything for how they play?

A mage with Flask of Madness, or a level 60 with the food of level 5: both have
the buff, and both would do better with another.

## Judging what somebody has

```lua
local LibWellFed = LibStub("LibWellFed-1.0")

local aura = C_UnitAuras.GetAuraDataByIndex(unit, index, "HELPFUL")
if LibWellFed:GetKind(aura.spellId) then
    local _, class = UnitClass(unit)
    local flaw = LibWellFed:Judge(aura, class, specID, UnitLevel(unit))
    -- nil: fine. "wrong": does nothing for them. "weak": food far below their level.
end
```

- `specID` may be nil: then what any of the class may want counts. With it, a
  Feral druid's spell damage is *wrong* and a Balance druid's is fine.
- Food is *weak* more than 25 levels below theirs: at 60 that is food of below
  level 35. Give `Judge` another number as its last argument to be stricter or
  more lenient.
- What the client doesn't say, or hides, gets the benefit of the doubt.

## Everything else

| Call | Gives |
|---|---|
| `GetKind(spellID)` | `"flask"`, `"food"`, or nil for any other buff |
| `GetBuffs()` | all of them, spell ID → kind; to read only |
| `GetStat(spellID)` | the most important thing it gives, such as `"strength"` (`LibWellFed.stats`) |
| `GetLevel(spellID, amount)` | the level the food asks for |
| `GetAuraLevel(aura)` | the same, from the aura itself |
| `Helps(spellID, class, specID)` | whether it does anything for them |
| `GetSpecOfTree(class, tree)` | the `specID` of a talent tree |

On Forever one buff comes from food of all levels, and only how much it gives
tells them apart: `amount` is `aura.points[1]`. Without it `GetLevel` gives nil
for those.

The specialization IDs are those of
[LibSpecialization](https://github.com/BigWigsMods/LibSpecialization) on
Forever. Classic Era has talent trees instead: `GetSpecOfTree("DRUID", 2)` gives
the ID of Feral there. It knows the classes of which it matters here: druid,
paladin, priest and shaman.

## Embedding

In `.pkgmeta`:

```yaml
externals:
  Libs/LibWellFed-1.0:
    url: https://github.com/Langmans/LibWellFed-1.0.git
    tag: 2
```

and include `Libs\LibWellFed-1.0\lib.xml` after LibStub. The `.toc` also lets it
load on its own, from the AddOns folder.

## Versions

The major version is in the name: a change that breaks the API becomes
`LibWellFed-2.0`. Within it, `MINOR` (in `LibWellFed-1.0.lua`) goes up by one
with every new feature, and a release's tag is the MINOR it ships; CI fails on
another.

## Development

busted and luacov on Lua 5.1, StyLua, WoW Lua LS, all through
`lua tests/check.lua` (`tests\setup-lua.ps1` builds the tools on Windows). Line
and type coverage are held at 100%.

## License

MIT, see [LICENSE](https://github.com/Langmans/LibWellFed-1.0/blob/main/LICENSE).
The list is checked against the game's own spell data.
