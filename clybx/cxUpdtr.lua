-- cxUpdtr <Clybx Updater Loop>
-- The per-frame entry point. Drives sync_pos (for boxes following oHkp),
-- dispatches queued commands, runs broadphase + narrowphase collision
-- checks, then drains the feedback pipeline to user callbacks.

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local CxState = _G_CLYBX.mod_sup( (...), 'cxState')
local CxShape = _G_CLYBX.mod_sup( (...), 'cxShape')
local CxColi  = _G_CLYBX.mod_sup( (...), 'cxColi')
local CxCmd   = _G_CLYBX.mod_sup( (...), 'cxCmd')
local CxGrid  = _G_CLYBX.mod_sup( (...), 'cxGrid')
local CxDbg   = _G_CLYBX.mod_sup( (...), 'cxDbg')

local lib = _G_CLYBX.mod_sup( (...), 'cxDflt').lib
local next = lib.next
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local M,m,mm = {},{},{}
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
--=== Inter-Modular
----------------------------------------------------------------------------------------------------------------
M.mod_logic = function()
    m.update()
end

----------------------------------------------------------------------------------------------------------------
-- update_box_pos: manually re-register a box's grid cells from its oHkp.x/y.
-- Use this every frame for boxes that have isSyncPos = false (i.e. their
-- parent object is updated externally rather than driven by clybx's loop).
M.update_box_pos = function(box_)
    local _hkp = box_.oHkp
    if not _hkp then return end
    CxGrid.grid_remove(box_)
    box_.aPos[1] = _hkp.x
    box_.aPos[2] = _hkp.y
    box_.aBnd    = CxShape.get_boundary[box_.iShape](box_)
    CxGrid.grid_insert(box_)
end

----------------------------------------------------------------------------------------------------------------
m.update = function()
    CxState.miFS = CxState.miFS + 1

    -- For each bubble, for each mask slot, walk every box as a potential probe.
    for i = #CxState.mdBox, 1, -1 do
        for j = #CxState.mdBox[i], 1, -1 do
            local _tBoxP   = CxState.mdBox[i][j]                   -- probe list
            local _akMrkL  = CxState.mdMask[CxState.maI2k[j]]      -- probe's mark targets

            for q = #_tBoxP, 1, -1 do
                if _tBoxP[q].isSyncPos then    mm.sync_pos(_tBoxP[q])    end
                if _tBoxP[q].kBxCmd then
                    CxCmd.do_cmd[_tBoxP[q].kBxCmd](_tBoxP, q)
                elseif _tBoxP[q].isActive then
                    CxColi.chk_coli(i, _tBoxP[q], _akMrkL)
                end
            end
        end
    end

    CxColi.feedback_coli_info()

    -- Respawn pass: handles cmd_respawn queued during the probe pass.
    for k, v in next, CxState.mdBoxDspwn do
        if v.kBxCmd == "cmd_respawn" then    CxCmd.do_cmd[v.kBxCmd](v)    end
    end
end

-- Sync box geometry to its hookup display object (if isSyncPos).
-- Re-derives aPnt from aPntLocal (for Polygon/SymPoly) and refreshes aBnd
-- and the grid cell membership (position delta may have moved the box into
-- different cells).
mm.sync_pos = function(d_)
    if (d_.aPos[1] == d_.oHkp.x) and (d_.aPos[2] == d_.oHkp.y) then    return    end

    d_.aPos[3], d_.aPos[4] = d_.oHkp.x - d_.aPos[1], d_.oHkp.y - d_.aPos[2]
    d_.aPos[1], d_.aPos[2] = d_.oHkp.x, d_.oHkp.y

    CxGrid.grid_remove(d_)
    if CxShape.upd_shape[d_.iShape] then    CxShape.upd_shape[d_.iShape](d_)    end
    d_.aBnd = CxShape.get_boundary[d_.iShape](d_)
    CxGrid.grid_insert(d_)

    if CxDbg.is_debug() then
        if CxDbg.draw_dbShp[d_.iShape] then
            CxDbg.draw_dbShp[d_.iShape](d_)
        else
            CxDbg.upd_pos_dbDraw(d_)
        end
    end
end


----------------------------------------------------------------------------------------------------





----------------------------------------------------------------------------------------------------
return M
