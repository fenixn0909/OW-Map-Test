-- cxShape <Clybx Shape>
-- Per-shape-type geometry: form_shape (initial world points),
-- upd_shape (re-derive world points from local space on move/rotate),
-- get_boundary (axis-aligned bounding box: L,R,T,B),
-- plus the v3 aPntLocal auto-snapshot for Polygon / SymPoly.

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local CxDflt = _G_CLYBX.mod_sup( (...), 'cxDflt')
local lib    = CxDflt.lib
local mtMsg  = CxDflt.msg
local m_pi   = lib.m_pi
local m_sin  = lib.m_sin
local m_cos  = lib.m_cos
local m_rad  = lib.m_rad
----------------------------------------------------------------------------------------------------
local M = {}
----------------------------------------------------------------------------------------------------
--=== Form Shape (initial) -------------------------------------------
-- Returns the world-space points list for the given iShape.
-- Circle (1) has no points list; returns empty table for consistency.
-- Rect (2) is a 4-vertex axis-aligned polygon; pre-baked here.
M.form_shape = {}

M.form_shape[1] = function()    return {}    end

M.form_shape[2] = function(d_)
    local _xL, _xR = d_.aPos[1] - d_.aAtr[1], d_.aPos[1] + d_.aAtr[1]
    local _yT, _yB = d_.aPos[2] - d_.aAtr[2], d_.aPos[2] + d_.aAtr[2]
    return { {_xL, _yT}, {_xR, _yT}, {_xR, _yB}, {_xL, _yB} }
end

-- Polygon with angle & scale: caller passed aPnt as local-space points
-- (relative to position 0,0). Apply scale and rotation to produce world points.
M.form_shape[3] = function(d_)
    local _x, _y = d_.aPos[1], d_.aPos[2]
    local _aP    = d_.aPnt                            assert(#d_.aPnt > 1, "aPnt must > 1")
    local _fAng, _fSclX, _fSclY = d_.aAtr[1] or 0, d_.aAtr[2] or 1, d_.aAtr[3] or 1
    _fAng = m_rad(_fAng)

    local _aPN = {}
    for i = 1, #_aP do
        local _px, _py = _x + _aP[i][1], _y + _aP[i][2]
        local _sclX = _x + (_px - _x) * _fSclX
        local _sclY = _y + (_py - _y) * _fSclY
        _aPN[#_aPN + 1] = {
            _x + (_sclX - _x) * m_cos(_fAng) - (_sclY - _y) * m_sin(_fAng),
            _y + (_sclX - _x) * m_sin(_fAng) + (_sclY - _y) * m_cos(_fAng),
        }
    end
    return _aPN
end

-- Symmetric Polygon: radius + nSides + base angle. No input aPnt; generated.
M.form_shape[4] = function(d_)
    local _x, _y = d_.aPos[1], d_.aPos[2]
    local _fRadi, _nSides, _fAng = d_.aAtr[1], d_.aAtr[2], d_.aAtr[3]
    assert(_fRadi, "SymPoly needs radius (aAtr[1])")
    assert(_nSides and _nSides >= 3, "SymPoly needs nSides >= 3 (aAtr[2])")
    _fAng = (_fAng ~= nil) and m_rad(_fAng - 90) or m_rad(-90)

    local _aP = {}
    for i = 0, _nSides - 1 do
        local _rad = (i / _nSides) * 2 * m_pi
        local _sclX = _fRadi * m_sin(_rad)
        local _sclY = _fRadi * m_cos(_rad)
        _aP[#_aP + 1] = {
            _x + _sclX * m_sin(_fAng) - _sclY * m_cos(_fAng),
            _y + _sclX * m_cos(_fAng) + _sclY * m_sin(_fAng),
        }
    end
    return _aP
end
----------------------------------------------------------------------------------------------------
--=== Upd Shape (per-frame re-derive from aPntLocal) ----------------
-- v3: upd_shape[3]/[4] reads d_.aPntLocal (untransformed local-space points)
-- and re-applies scale + rotation + position to produce new world points.
-- Snapshot is done in M.snapshot_aPntLocal, called by M.new.
M.upd_shape = {}

M.upd_shape[3] = function(d_)
    local _x, _y = d_.aPos[1], d_.aPos[2]
    local _ang = m_rad(d_.aAtr[1] or 0)
    local _sx  = d_.aAtr[2] or 1
    local _sy  = d_.aAtr[3] or 1
    local _cos, _sin = m_cos(_ang), m_sin(_ang)

    local _src = d_.aPntLocal
    local _dst = d_.aPnt

    for i = 1, #_src do
        local _px = _src[i][1] * _sx
        local _py = _src[i][2] * _sy
        _dst[i] = _dst[i] or {}
        _dst[i][1] = _x + (_px * _cos - _py * _sin)
        _dst[i][2] = _y + (_px * _sin + _py * _cos)
    end
end

M.upd_shape[4] = function(d_)
    local _x, _y = d_.aPos[1], d_.aPos[2]
    local _ang = m_rad(d_.aAtr[3] or 0)   -- rotation is aAtr[3] for SymPoly
    local _cos, _sin = m_cos(_ang), m_sin(_ang)
    local _src, _dst = d_.aPntLocal, d_.aPnt
    for i = 1, #_src do
        local _px, _py = _src[i][1], _src[i][2]
        _dst[i] = _dst[i] or {}
        _dst[i][1] = _x + (_px * _cos - _py * _sin)
        _dst[i][2] = _y + (_px * _sin + _py * _cos)
    end
end

----------------------------------------------------------------------------------------------------
--=== Get Boundary (axis-aligned LRTB) -------------------------------
-- Returns 4-element table {L, R, T, B} for the given iShape.
M.get_boundary = {}

M.get_boundary[1] = function(d_)   -- Circle
    local _r = d_.aAtr[1]
    return {
        d_.aPos[1] - _r + d_.aOff[1],
        d_.aPos[1] + _r + d_.aOff[1],
        d_.aPos[2] - _r + d_.aOff[2],
        d_.aPos[2] + _r + d_.aOff[2],
    }
end

M.get_boundary[2] = function(d_)   -- Rect
    return {
        d_.aPos[1] - d_.aAtr[1] + d_.aOff[1],
        d_.aPos[1] + d_.aAtr[1] + d_.aOff[1],
        d_.aPos[2] - d_.aAtr[2] + d_.aOff[2],
        d_.aPos[2] + d_.aAtr[2] + d_.aOff[2],
    }
end

-- Polygon / SymPoly: scan aPnt to find AABB. In-place update of d_.aBnd
-- (reusing the table to avoid per-frame allocation).
M.get_boundary[3] = function(d_)
    local _aP = d_.aPnt
    local _minX, _maxX = _aP[1][1], _aP[1][1]
    local _minY, _maxY = _aP[1][2], _aP[1][2]

    for i = 2, #_aP do
        local _x, _y = _aP[i][1], _aP[i][2]
        if _x < _minX then _minX = _x end
        if _x > _maxX then _maxX = _x end
        if _y < _minY then _minY = _y end
        if _y > _maxY then _maxY = _y end
    end

    local _offX, _offY = d_.aOff[1], d_.aOff[2]
    local _b = d_.aBnd or {}
    _b[1] = _minX + _offX
    _b[2] = _maxX + _offX
    _b[3] = _minY + _offY
    _b[4] = _maxY + _offY
    return _b
end

M.get_boundary[4] = M.get_boundary[3]
----------------------------------------------------------------------------------------------------
--=== Private: canonical local points for SymPoly (radius R_, N_ sides) at baseAng 0.
local sympoly_local_pts = function(R_, N_)
    local _aP = {}
    local _sin, _cos = m_sin(m_rad(-90)), m_cos(m_rad(-90))
    for i = 0, N_ - 1 do
        local _rad  = (i / N_) * 2 * m_pi
        local _sclX = R_ * m_sin(_rad)
        local _sclY = R_ * m_cos(_rad)
        _aP[i + 1] = {
            _sclX * _sin - _sclY * _cos,
            _sclX * _cos + _sclY * _sin,
        }
    end
    return _aP
end
----------------------------------------------------------------------------------------------------
--=== aPntLocal Auto-Snapshot (v3) -----------------------------------
-- Must run BEFORE form_shape (which overwrites d_.aPnt with world points).
--
-- Polygon (iShape 3): caller passed aPnt as local-space points. Deep-copy
-- so subsequent aPnt mutations don't corrupt aPntLocal.
--
-- SymPoly (iShape 4): no input aPnt. Derive canonical local points from
-- aAtr (radius, nSides) at baseAng 0, matching form_shape[4]'s initial frame.
-- The caller drives rotation by setting aAtr[1] each frame in the
-- upd_shape[3] sign convention (opposite of form_shape[4]).
M.snapshot_aPntLocal = function(d_)
    if d_.iShape == 3 then
        d_.aPntLocal = {}
        for i, p in ipairs(d_.aPnt or {}) do
            d_.aPntLocal[i] = { p[1], p[2] }
        end
    elseif d_.iShape == 4 then
        assert(d_.aAtr[1], "SymPoly needs radius (aAtr[1])")
        assert(d_.aAtr[2] and d_.aAtr[2] >= 3, "SymPoly needs nSides >= 3 (aAtr[2])")
        d_.aPntLocal = sympoly_local_pts(d_.aAtr[1], d_.aAtr[2])
    else
        d_.aPntLocal = nil
    end
end
----------------------------------------------------------------------------------------------------
return M
