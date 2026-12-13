---@meta
-- Editor-only types. Not listed in the .toc, not in releases.

---What the game may hand us.
---@alias LibWellFedValue string|number|table|nil

---The library, from LibStub("LibWellFed-1.0").
---@class LibWellFed
---@field kinds table<string, string> flask, food
---@field stats table<string, string> what a buff can give
---@field flaws table<string, string> wrong, weak
---@field GetKind fun(self: LibWellFed, spellID: number): string?
---@field GetBuffs fun(self: LibWellFed): table<number, string>
---@field GetStat fun(self: LibWellFed, spellID: number): string?
---@field GetLevel fun(self: LibWellFed, spellID: number, amount: number?): number?
---@field Helps fun(self: LibWellFed, spellID: number, class: string, specID: number?): boolean?
---@field Judge fun(self: LibWellFed, aura: AuraData, class: string, specID: number?, level: number?, behind: number?): string?
---@field GetAuraLevel fun(self: LibWellFed, aura: AuraData): number?
---@field GetSpecOfTree fun(self: LibWellFed, class: string, tree: number?): number?

---@class LibWellFedFood
---@field [1] string what it gives, a lib.stats value
---@field [2]? number|number[] the level it asks for, or what its buff gives at each level food comes in
