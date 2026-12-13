-- Loaded once by busted before the spec files (see .busted), from the repository root. The library touches
-- the game only through LibStub and issecretvalue, so this is the whole test client.

-- A value the client hides from addons, as Forever does in combat.
SECRET = setmetatable({}, {
    __index = function()
        error("read a secret value")
    end,
    __lt = function()
        error("compared a secret value")
    end,
    __le = function()
        error("compared a secret value")
    end,
})

---Runs the library's file, as an addon that embeds it does.
function LoadLibrary()
    assert(loadfile("LibWellFed-1.0.lua"))("LibWellFed-1.0", {})
end

---A fresh client with the library loaded. era: it has no secret values.
---@param opts { era: boolean? }?
---@return LibWellFed
function NewClient(opts)
    LibStub = nil
    issecretvalue = nil
    if not (opts and opts.era) then
        function issecretvalue(value)
            return rawequal(value, SECRET)
        end
    end
    dofile("Libs/LibStub/LibStub.lua")
    LoadLibrary()
    return LibStub("LibWellFed-1.0") --[[@as LibWellFed]]
end
