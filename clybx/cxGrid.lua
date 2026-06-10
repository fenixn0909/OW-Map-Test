-- cxGrid <Clybx Grid>
-- Uniform-grid spatial broadphase. mdGrid is keyed by "x|y" cell coordinates.
-- Boxes register their cells in _aGrid so removal is O(area / cellSize^2).

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local CxDflt = _G_CLYBX.mod_sup( (...), 'cxDflt')
local lib = CxDflt.lib
local m_floor = lib.m_floor
local t_remove = lib.t_remove
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local M,m = {},{}
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local mdGrid
local mnGridSize   -- px per cell; tune for box size distribution
----------------------------------------------------------------------------------------------------------------
--=== Inter-Modular
----------------------------------------------------------------------------------------------------------------
M.mod_init = function(t_)
    mdGrid = {}
    mnGridSize = t_.nGridSz or 128
end
----------------------------------------------------------------------------------------------------------------
-- query_rect: return all active CBox tables whose kMask == kMask_ and whose
-- aBnd overlaps the axis-aligned rect (nL_, nT_, nR_, nB_).
-- aBnd layout inside clybx is {L, R, T, B} (indices 1..4).
-- Caller accesses box.oHkp for the underlying object and box.aBnd for bounds.
M.query_rect = function(kMask_, nL_, nT_, nR_, nB_)
    local _cand = M.grid_query({ nL_, nR_, nT_, nB_ })
    local _hits = {}
    for i = 1, #_cand do
        local _b = _cand[i]
        if _b.kMask == kMask_ and _b.isActive ~= false then
            local _bb = _b.aBnd   -- { L, R, T, B }
            if nL_ < _bb[2] and nR_ > _bb[1] and nT_ < _bb[4] and nB_ > _bb[3] then
                _hits[#_hits + 1] = _b
            end
        end
    end
    return _hits
end

----------------------------------------------------------------------------------------------------
-- Reset state (called by cxState.init)
M.reset_grid = function() mdGrid = {} end
M.get_grid_size = function()    return mnGridSize    end
----------------------------------------------------------------------------------------------------

-- Register box into all cells its aBnd overlaps. Records cells in box._aGrid
-- so grid_remove can find them later.
M.grid_insert = function(oBox_)
    local _x1,_x2,_y1,_y2 = m.get_coord( oBox_.aBnd )

    oBox_._aGrid = {}
    for y = _y1, _y2 do
        for x = _x1, _x2 do
            local _k = m.grid_hash(x,y)
            if not mdGrid[_k] then mdGrid[_k] = {} end
            local _cell = mdGrid[_k]
            _cell[#_cell + 1] = oBox_
            oBox_._aGrid[#oBox_._aGrid + 1] = _k
        end
    end
end

-- Unregister box from all cells it was inserted into. No-op if box was never
-- inserted (e.g., if a downstream call to grid_remove fires before the
-- corresponding grid_insert — defensive only).
M.grid_remove = function(oBox_)
    local _aGrid = oBox_._aGrid
    if not _aGrid then return end

    for i = 1, #_aGrid do
        local _cell = mdGrid[_aGrid[i]]
        if _cell then
            for j = #_cell, 1, -1 do
                if _cell[j] == oBox_ then
                    t_remove(_cell, j)
                    break
                end
            end
        end
    end

    oBox_._aGrid = nil
end

-- Return all boxes (deduped) whose aBnd overlaps the query bnd's cells.
-- Caller filters by iBbl / kMask / etc. before running shape tests.
M.grid_query = function(aBnd_)
    local _x1,_x2,_y1,_y2 = m.get_coord( aBnd_ )

    local _tRslt, _n = {}, 0    --@tResult
    local _aSeen = {}

    for y = _y1, _y2 do
        for x = _x1, _x2 do
            local _cell = mdGrid[ m.grid_hash(x,y) ]
            if _cell then
                for i = 1, #_cell do
                    local _oBx = _cell[i]
                    if not _aSeen[_oBx] then
                        _aSeen[_oBx] = true
                        _n = _n + 1
                        _tRslt[_n] = _oBx
                    end
                end
            end
        end
    end

return _tRslt    end



----------------------------------------------------------------------------------------------------
-- Internal: hash (x, y) world coords into cell key "x|y"
m.grid_hash = function(x_, y_) return x_ .. "|" .. y_ end

m.get_coord = function(aB_) --@aBnd
    local _x1 = m_floor(aB_[1] / mnGridSize)
    local _x2 = m_floor(aB_[2] / mnGridSize)
    local _y1 = m_floor(aB_[3] / mnGridSize)
    local _y2 = m_floor(aB_[4] / mnGridSize)
return _x1,_x2,_y1,_y2    end





----------------------------------------------------------------------------------------------------
return M
