-- cxDflt <Clybx Defaults>
-- Constants, error messages, library imports.
-- Sibling modules reference these via CxDflt.* .

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local M = {}
----------------------------------------------------------------------------------------------------
-- Library (cached)
local type    = type
local next    = next
local t_insert = table.insert
local t_remove = table.remove

local m_pi   = math.pi
local m_min  = math.min
local m_max  = math.max
local m_abs  = math.abs
local m_sin  = math.sin
local m_cos  = math.cos
local m_rad  = math.rad
local m_sqrt = math.sqrt
local m_floor = math.floor

M.lib = {
    type = type, next = next,
    t_insert = t_insert, t_remove = t_remove,
    m_pi = m_pi, m_min = m_min, m_max = m_max, m_abs = m_abs,
    m_sin = m_sin, m_cos = m_cos, m_rad = m_rad, m_sqrt = m_sqrt, m_floor = m_floor,
}
----------------------------------------------------------------------------------------------------
-- Assertion messages
local mtMsg = {}
mtMsg.isExist   = "Entry already exist! key: "
mtMsg.notExist  = "Entry not exist! key: "

M.msg = mtMsg
----------------------------------------------------------------------------------------------------
-- Shape constants
M.mC_tShapeK2I = { Circle= 1, Rect= 2, Polygon= 3, SymPoly= 4 }

-- arrKeyCrossCheck: [probeShape][markShape] -> is_coli key
M.mC_akCC = {
    {'CxC','CxR','CxP','CxP'},
    {'RxC','RxR','RxP','RxP'},
    {'PxC','PxR','PxP','PxP'}, -- Polygon
    {'PxC','PxR','PxP','PxP'}, -- Symetric Polygon, same as Polygon
}

-- Event-phase ordering: onEnter (3) -> onCrossing (2) -> onExit (1) -> removed
M.mC_akEP = { 'onExit', 'onCrossing', 'onEnter' }        -- arrKeyEventPhase
M.mC_tiEP = { onExit= 1, onCrossing= 2, onEnter= 3 }     -- tblIdxEventPhase
----------------------------------------------------------------------------------------------------
return M
