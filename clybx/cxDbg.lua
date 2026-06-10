-- cxDbg <Clybx Debug>
-- Owns the debug draw layer: set_debug_mode, append debug shape per shape type,
-- draw debug shape (for polygonal types that need re-rendering each frame),
-- and update position of appended debug shapes.

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local CxDflt = _G_CLYBX.mod_sup( (...), 'cxDflt')
local mtMsg  = CxDflt.msg
----------------------------------------------------------------------------------------------------
local M = {}
----------------------------------------------------------------------------------------------------
-- State
local mbIsDebug = false
local mGrpDebug = nil
local maDbC = { 0.75, 0.5, 0.25, 1 }   -- default debug fill color

-- Public: enable/disable debug mode. grp_ is a display.group where debug
-- shapes will be appended.
M.set_debug_mode = function(b_, grp_)
    assert(grp_ and grp_.removeSelf, "grp_ must be display.group")
    mbIsDebug = b_
    mGrpDebug = grp_
end

M.is_debug = function()    return mbIsDebug    end
M.get_grp  = function()    return mGrpDebug    end
M.get_maDbC = function()    return maDbC    end

-- Public: remove all debug draw children (called from cxState.cleanup).
M.cleanup = function()
    if mbIsDebug and mGrpDebug then
        for i = mGrpDebug.numChildren, 1, -1 do
            mGrpDebug[i]:removeSelf()
            mGrpDebug[i] = nil
        end
        mGrpDebug:removeSelf()
        mGrpDebug = nil
    end
    mbIsDebug = false
end
----------------------------------------------------------------------------------------------------
-- Append a new debug display object for a freshly created box.
-- Called once per box at creation time. Returns the display object so it
-- can be tracked on the box and updated.
M.apnd_dbShp = {}

-- Circle: scaled display.newCircle supports ellipse (aAtr[2], aAtr[3] = sclX, sclY)
M.apnd_dbShp[1] = function(x_, y_, d_)
    if d_.dbDraw then d_.dbDraw:removeSelf() end
    local _dbDraw = display.newCircle(mGrpDebug, x_, y_, d_.aAtr[1])
    _dbDraw.xScale, _dbDraw.yScale = d_.aAtr[2] or 1, d_.aAtr[3] or 1
    return _dbDraw
end

-- Rect: display.newRect
M.apnd_dbShp[2] = function(x_, y_, d_)
    if d_.dbDraw then d_.dbDraw:removeSelf() end
    return display.newRect(mGrpDebug, x_, y_, d_.aAtr[1] * 2, d_.aAtr[2] * 2)
end

-- Capsule placeholder (not implemented in v3)
M.apnd_dbShp['capsule'] = function() end
M.apnd_dbShp['ray']     = function() end
----------------------------------------------------------------------------------------------------
-- Draw a debug shape for polygonal types (called every frame for moving boxes).
-- Uses display.newLine so the polygon edges show in red.
M.draw_dbShp = {}

-- Polygon / SymPoly: stroke the outline with display.newLine.
-- We re-create the line each frame (removing the old one) because Line objects
-- don't expose a way to mutate the underlying points cleanly.
M.draw_dbShp[3] = function(d_)
    if d_.dbDraw then d_.dbDraw:removeSelf() end

    local _aP = d_.aPnt
    if not _aP or #_aP < 2 then return end

    d_.dbDraw = display.newLine(_aP[1][1], _aP[1][2], _aP[2][1], _aP[2][2])
    d_.dbDraw:setStrokeColor(1, 0, 0, 1)
    d_.dbDraw.strokeWidth = 2

    for i = 3, #_aP do
        d_.dbDraw:append(_aP[i][1], _aP[i][2])
    end
    d_.dbDraw:append(_aP[1][1], _aP[1][2])  -- close the polygon
end
M.draw_dbShp[4] = M.draw_dbShp[3]   -- Symmetric Polygon: same draw path
----------------------------------------------------------------------------------------------------
-- For non-polygonal shapes (Circle/Rect), the appended display object just
-- needs its position updated each frame.
M.upd_pos_dbDraw = function(d_)
    d_.dbDraw.x = d_.aPos[1] + d_.aOff[1]
    d_.dbDraw.y = d_.aPos[2] + d_.aOff[2]
end
----------------------------------------------------------------------------------------------------
return M
