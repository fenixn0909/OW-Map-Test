--[[
    modEx <Module Exports>
    Aggregates the public API from sibling sub-modules. 
    Functions listed in M.Ex are hoisted to the top-level M by sync_mods_exFn in _mod.lua.
    Note: DO NOT declare new function here! this sub-module is only for putting fn from sub-mods into M.Ex!
]]
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local M = {}
M.Ex = {}
----------------------------------------------------------------------------------------------------
local CxState = _G_CLYBX.mod_sup( (...), 'cxState')
local CxCBox  = _G_CLYBX.mod_sup( (...), 'cxCBox')
local CxDbg   = _G_CLYBX.mod_sup( (...), 'cxDbg')
local CxGrid  = _G_CLYBX.mod_sup( (...), 'cxGrid')
local CxUpdtr = _G_CLYBX.mod_sup( (...), 'cxUpdtr')
----------------------------------------------------------------------------------------------------
--=== Lifecycle
M.Ex.new            = CxCBox.new

--=== Setup
M.Ex.set_debug_mode = CxDbg.set_debug_mode
M.Ex.init_mask_list = CxState.init_mask_list
M.Ex.set_probe_mask = CxState.set_probe_mask

M.Ex.query_rect = CxGrid.query_rect
M.Ex.update_box_pos = CxUpdtr.update_box_pos 



----------------------------------------------------------------------------------------------------
return M