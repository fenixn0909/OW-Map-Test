--[[
    modEx <Module Exports>
    Aggregates the public API from sibling sub-modules.
]]
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local M = {}
M.Ex = {}
----------------------------------------------------------------------------------------------------
local InvCore  = _G_INV.mod_sup( (...), 'invCore')
local InvView  = _G_INV.mod_sup( (...), 'invView')
----------------------------------------------------------------------------------------------------
--=== Inventory Data
M.Ex.define    = InvCore.define
M.Ex.add       = InvCore.add
M.Ex.remove    = InvCore.remove
M.Ex.has       = InvCore.has
M.Ex.count     = InvCore.count
M.Ex.use       = InvCore.use
M.Ex.trigger   = InvCore.trigger

--=== View
M.Ex.show      = InvView.show
M.Ex.hide      = InvView.hide
M.Ex.toggle    = InvView.toggle

----------------------------------------------------------------------------------------------------
return M
