-- cxState <Clybx State>
-- Owns all global module state: mask registry, box lists, despawn list,
-- collision event registry, frame stamp.
-- Exposes init/cleanup, init_mask_list, set_probe_mask as the public API.
-- Other modules read state fields directly (CxState.mdBox etc).

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local CxDflt  = _G_CLYBX.mod_sup( (...), 'cxDflt')
local CxGrid  = _G_CLYBX.mod_sup( (...), 'cxGrid')
local CxDbg   = _G_CLYBX.mod_sup( (...), 'cxDbg')

local lib    = CxDflt.lib
local mtMsg  = CxDflt.msg
local next   = lib.next
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local M,m = {},{}
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
-- State (all reset by M.init)
M.mdRegiCE   = {}     -- active collision events: [probeNID .. " & " .. markNID] = {fnFB, boxP, boxM, iState}
M.mdMask     = {}     -- mask name -> array of mark mask names (probe targets), or {} for none
M.mtK2i      = {}     -- mask name -> index
M.maI2k      = {}     -- index   -> mask name
M.mdBox      = {}     -- mdBox[iBbl][iMask] = array of CBox
M.mdBoxDspwn = {}     -- NID -> CBox (despawned, awaiting respawn)
M.mtBoxSN    = {}     -- mask name -> next serial number (for unique NIDs)
M.miFS       = 0      -- frame stamp for listener-filtering
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------
--=== Inter-Modular
----------------------------------------------------------------------------------------------------------------
M.mod_init = function()
    M.mdRegiCE   = {}
    M.mdMask     = {}
    M.mtK2i, M.maI2k = {}, {}
    M.mdBox, M.mdBoxDspwn, M.mtBoxSN = {}, {}, {}
    M.miFS = 0
end

M.mod_cleanup = function()
    CxGrid.reset_grid()
    CxDbg.cleanup()
end
----------------------------------------------------------------------------------------------------------------
-- Allocate box lists for nBbl_ bubbles and a_ mask names.
-- After this call, mdBox[iBbl][iMask] is a valid (empty) array.
M.init_mask_list = function(nBbl_, a_)
    for i = 1, nBbl_ do    M.mdBox[i] = {}    end
    for i = 1, #a_ do 
        local _k = a_[i]    assert(not M.mtK2i[_k], "duplicate mask key: " .. _k)
        M.mdMask[_k] = {}
        M.maI2k[#M.maI2k + 1] = _k
        M.mtK2i[_k] = #M.maI2k
        for j = 1, nBbl_ do    M.mdBox[j][#M.maI2k] = {}    end
    end
end

-- Set probe targets: d_ = { maskName = { targetMask1, targetMask2, ... }, ... }
-- Pass {} (empty table) for marks that don't probe anything.
-- The "NA" string sentinel is supported for backward compat: a v[1] == "NA"
-- entry is treated as no-probes. Prefer {} for new code.
M.set_probe_mask = function(d_)
    for k, v in next, d_ do
        assert(M.mdMask[k], mtMsg.notExist .. k)
        -- Guard against v not being a table (e.g., v = false / v = "NA")
        if type(v) == "table" then
            M.mdMask[k] = v[1] ~= "NA" and v or {}
        else
            M.mdMask[k] = {}
        end
    end
end
----------------------------------------------------------------------------------------------------
return M
