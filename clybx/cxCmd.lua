-- cxCmd <Clybx Command>
-- Deferred CBox commands. Boxes set kBxCmd to one of these keys; the logic
-- loop dispatches via M.do_cmd[key](tP_, i_) or M.do_cmd[key](t_) at the
-- start of the next frame so we never mutate the mdBox arrays mid-iteration.

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local CxDflt  = _G_CLYBX.mod_sup( (...), 'cxDflt')
local CxState = _G_CLYBX.mod_sup( (...), 'cxState')
local CxGrid  = _G_CLYBX.mod_sup( (...), 'cxGrid')
local CxDbg   = _G_CLYBX.mod_sup( (...), 'cxDbg')

local t_insert = CxDflt.lib.t_insert
local t_remove = CxDflt.lib.t_remove
----------------------------------------------------------------------------------------------------
local M = {}
----------------------------------------------------------------------------------------------------
--=== cmd_change_bubble: tP_[i_] moves from current iBbl to _t.iBbl_change.
-- Re-inserts into the destination bubble's box list and re-registers the box
-- in the spatial grid (cell membership may change due to position delta).
M.do_cmd = {}
M.do_cmd["cmd_change_bubble"] = function(tP_, i_)
    local _t = tP_[i_]
    _t.kBxCmd = nil
    CxGrid.grid_remove(_t)
    t_remove(tP_, i_)
    t_insert(CxState.mdBox[_t.iBbl_change][CxState.mtK2i[_t.kMask]], _t)
    _t.iBbl = _t.iBbl_change
    _t.iBbl_change = nil
    CxGrid.grid_insert(_t)
end

--=== cmd_remove: tP_[i_] is permanently deleted. No respawn.
M.do_cmd["cmd_remove"] = function(tP_, i_)
    local _t = tP_[i_]
    if CxDbg.is_debug() then    _t.dbDraw:removeSelf()    end
    _t.kBxCmd = nil
    CxGrid.grid_remove(_t)
    t_remove(tP_, i_)
end

--=== cmd_despawn: tP_[i_] is hidden (visual) and stashed in mdBoxDspwn for
-- later cmd_respawn. Removed from active box list and grid.
M.do_cmd["cmd_despawn"] = function(tP_, i_)
    local _t = tP_[i_]
    if CxDbg.is_debug() then    _t.dbDraw.isVisible = false    end
    _t.kBxCmd = nil
    _t.isActive = false
    CxGrid.grid_remove(_t)
    t_remove(tP_, i_)
    CxState.mdBoxDspwn[_t.NID] = _t
end

--=== cmd_respawn: re-activate a despawned box. Note: called with (t_) not
-- (tP_, i_) since the box lives in mdBoxDspwn (keyed by NID), not in mdBox.
-- Must be called at least one frame after cmd_despawn (asserted by
-- CBox.respawn at the call site).
M.do_cmd["cmd_respawn"] = function(t_)
    if CxDbg.is_debug() then    t_.dbDraw.isVisible = true    end
    t_.kBxCmd = nil
    t_.isActive = true
    CxState.mdBoxDspwn[t_.NID] = nil
    t_insert(CxState.mdBox[t_.iBbl][CxState.mtK2i[t_.kMask]], t_)
    CxGrid.grid_insert(t_)
end
----------------------------------------------------------------------------------------------------
return M
