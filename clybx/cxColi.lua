-- cxColi <Clybx Collision>
-- Narrow-phase collision tests (is_coli by shape-pair key), broadphase query
-- (chk_coli uses grid from cxGrid), and the feedback event pipeline
-- (regi_coli_event + feedback_coli_info).

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local CxDflt = _G_CLYBX.mod_sup( (...), 'cxDflt')
local CxGrid = _G_CLYBX.mod_sup( (...), 'cxGrid')
local CxState = _G_CLYBX.mod_sup( (...), 'cxState')
----------------------------------------------------------------------------------------------------
local lib = CxDflt.lib
local mC_akCC = CxDflt.mC_akCC
local mC_akEP = CxDflt.mC_akEP
local mC_tiEP = CxDflt.mC_tiEP
----------------------------------------------------------------------------------------------------
local m_sqrt = lib.m_sqrt
local m_abs  = lib.m_abs
local m_min  = lib.m_min
local m_max  = lib.m_max
local next   = lib.next
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local M = {}
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local makFB    -- mArrKeyFeedBack
local mnCntFB
----------------------------------------------------------------------------------------------------------------
--=== Inter-Modular
----------------------------------------------------------------------------------------------------------------
M.mod_init = function()
    makFB = {}
    mnCntFB = 0
end
----------------------------------------------------------------------------------------------------
--=== Geometry helpers (used by narrow-phase) -----------------------
local get_project = function(aA_, dPoly_)
    local min = dPoly_[1][1] * aA_[1] + dPoly_[1][2] * aA_[2]
    local max = min
    for _, p in ipairs(dPoly_) do
        local projection = p[1] * aA_[1] + p[2] * aA_[2]
        min = m_min(min, projection)
        max = m_max(max, projection)
    end
    return min, max
end

local is_axis_overlap = function(aA_, aP1_, aP2_)
    local min1, max1 = get_project(aA_, aP1_)
    local min2, max2 = get_project(aA_, aP2_)
    return not (max1 < min2 or max2 < min1)
end

local dist_pnt2line = function(px, py, x1, y1, x2, y2)
    local _dx1, _dy1 = px - x1, py - y1
    local _len = m_sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
    if _len == 0 then    return m_sqrt(_dx1 ^ 2 + _dy1 ^ 2)    end

    local _t = ((px - x1) * (x2 - x1) + (py - y1) * (y2 - y1)) / (_len ^ 2)
    local nearestX, nearestY
    if     _t < 0 then    nearestX, nearestY = x1, y1
    elseif _t > 1 then    nearestX, nearestY = x2, y2
    else                    nearestX, nearestY = x1 + _t * (x2 - x1), y1 + _t * (y2 - y1)
    end
    return m_sqrt((px - nearestX) ^ 2 + (py - nearestY) ^ 2)
end

local is_pnt_in_poly = function(x_, y_, aP_)
    local _bInside = false
    local _j = #aP_
    for i = 1, #aP_ do
        local _xi, _yi = aP_[i][1], aP_[i][2]
        local _xj, _yj = aP_[_j][1], aP_[_j][2]
        local _cross = ((_yi > y_) ~= (_yj > y_)) and (x_ < (_xj - _xi) * (y_ - _yi) / (_yj - _yi) + _xi)
        if _cross then    _bInside = not _bInside    end
        _j = i
    end
    return _bInside
end
----------------------------------------------------------------------------------------------------
--=== Narrow-phase: shape-pair tests --------------------------------
-- All functions take (p_, m_) where p_ is probe, m_ is mark.
-- Coordinate convention: positions already include aOff.
local is_coli = {}

-- Circle vs Circle: AABB reject, then distance test.
is_coli["CxC"] = function(p_, m_)
    if not is_coli["RxR"](p_, m_) then    return false    end
    local _pX, _pY = p_.aPos[1] + p_.aOff[1], p_.aPos[2] + p_.aOff[2]
    local _mX, _mY = m_.aPos[1] + m_.aOff[1], m_.aPos[2] + m_.aOff[2]
    local _distCxC = m_sqrt((_mX - _pX) ^ 2 + (_mY - _pY) ^ 2)
    return _distCxC - (p_.aAtr[1] + m_.aAtr[1]) <= 0
end

-- Circle vs Rect: AABB reject, then closest-corner test.
is_coli["CxR"] = function(p_, m_)
    if not is_coli["RxR"](p_, m_) then    return false    end
    local _cx, _cy, _cr = p_.aPos[1] + p_.aOff[1], p_.aPos[2] + p_.aOff[2], p_.aAtr[1]
    local _rx, _ry, _rw, _rh = m_.aPos[1] + m_.aOff[1], m_.aPos[2] + m_.aOff[2], m_.aAtr[1], m_.aAtr[2]

    local _cirDistX, _cirDistY = m_abs(_cx - _rx), m_abs(_cy - _ry)
    if _cirDistX > (_rw + _cr) or _cirDistY > (_rh + _cr) then    return false    end
    if _cirDistX <= _rw       or _cirDistY <= _rh       then    return true     end

    local _cornerDist_sq = (_cirDistX - _rw) ^ 2 + (_cirDistY - _rh) ^ 2
    return _cornerDist_sq <= (_cr ^ 2)
end
is_coli["RxC"] = function(p_, m_)    return is_coli["CxR"](m_, p_)    end

-- Rect vs Rect: pure AABB overlap test.
is_coli["RxR"] = function(p_, m_)
    local _aP, _aM = p_.aBnd, m_.aBnd
    assert(_aP, "_aP is nil"); assert(_aM, "_aM is nil")
    if _aP[2] < _aM[1] then return false end   -- pR x mL
    if _aP[1] > _aM[2] then return false end   -- pL x mR
    if _aP[4] < _aM[3] then return false end   -- pB x mT
    if _aP[3] > _aM[4] then return false end   -- pT x mB
    return true
end

-- Circle vs Polygon: AABB reject, point-in-poly, then per-edge distance.
is_coli["CxP"] = function(p_, m_)
    if not is_coli["RxR"](p_, m_) then return false end
    local _cx, _cy, _r = p_.aPos[1]+p_.aOff[1], p_.aPos[2]+p_.aOff[2], p_.aAtr[1]
    local _aP = m_.aPnt
    if is_pnt_in_poly(_cx, _cy, _aP) then return true end
    for i = 1, #_aP do
        local _p1, _p2 = _aP[i], _aP[(i % #_aP) + 1]
        if dist_pnt2line(_cx, _cy, _p1[1], _p1[2], _p2[1], _p2[2]) <= _r then
            return true
        end
    end
    return false
end
is_coli["PxC"] = function(p_, m_)    return is_coli["CxP"](m_, p_)    end

-- Polygon vs Polygon: Separating Axis Theorem.
is_coli["PxP"] = function(p_, m_)
    assert(p_.aPnt, "p_ has no aPnt"); assert(m_.aPnt, "m_ has no aPnt")
    if not is_coli["RxR"](p_, m_) then    return false    end

    local _aPp, _aPm = p_.aPnt, m_.aPnt
    local _aEdges, _p1, _p2 = {}, nil, nil
    for i = 1, #_aPp do
        _p1, _p2 = _aPp[i], _aPp[(i % #_aPp) + 1]
        _aEdges[#_aEdges + 1] = { _p2[2] - _p1[2], _p1[1] - _p2[1] }   -- perpendicular (axis)
    end
    for i = 1, #_aPm do
        _p1, _p2 = _aPm[i], _aPm[(i % #_aPm) + 1]
        _aEdges[#_aEdges + 1] = { _p2[2] - _p1[2], _p1[1] - _p2[1] }
    end
    
    local _aAxis, _lng
    for i = 1, #_aEdges do
        _aAxis = _aEdges[i]
        _lng = m_sqrt(_aAxis[1] * _aAxis[1] + _aAxis[2] * _aAxis[2])
        _aAxis[1], _aAxis[2] = _aAxis[1] / _lng, _aAxis[2] / _lng
        if not is_axis_overlap(_aAxis, _aPp, _aPm) then    return false    end
    end
return true    end

-- Rect vs Polygon / Polygon vs Rect: defer to PxP (rect's aPnt is rectangular).
is_coli["RxP"] = function(p_, m_)    return is_coli["PxP"](p_, m_)    end
is_coli["PxR"] = function(p_, m_)    return is_coli["PxP"](p_, m_)    end
----------------------------------------------------------------------------------------------------
--=== Register a colliding probe/mark pair. -------------------------
-- First contact -> onEnter (3), subsequent -> onCrossing (2).
-- feedback_coli_info decrements iState each frame so
-- onEnter -> onCrossing -> onExit -> removed over 3 frames.
local regi_coli_event = function(boxP_, boxM_)
    local _k = boxP_.NID .. " & " .. boxM_.NID
    if not CxState.mdRegiCE[_k] then
        CxState.mdRegiCE[_k] = {
            fnFB = boxP_.fnFB,
            boxP = boxP_,
            boxM = boxM_,
            iState = mC_tiEP["onEnter"],
        }
    else
        CxState.mdRegiCE[_k].iState = mC_tiEP["onCrossing"]
    end
end
----------------------------------------------------------------------------------------------------
--=== Broadphase: spatial query + mask/bubble filter ----------------
-- Build a set of valid mark mask indices for fast filter, then walk the
-- grid's candidates. Replaces the old O(N_per_mask) walk.
M.chk_coli = function(iBbl_, tBoxP_, akMrkL_)
    local _akMrkIdx = {}
    for j = 1, #akMrkL_ do    _akMrkIdx[CxState.mtK2i[akMrkL_[j]]] = true    end

    local _cand = CxGrid.grid_query(tBoxP_.aBnd)
    for i = 1, #_cand do
        local _m = _cand[i]
        if _m ~= tBoxP_ and _m.iBbl == iBbl_ and _akMrkIdx[CxState.mtK2i[_m.kMask]] then
            local _kCC = mC_akCC[tBoxP_.iShape][_m.iShape]
            if is_coli[_kCC](tBoxP_, _m) then
                regi_coli_event(tBoxP_, _m)
            end
        end
    end
end

-- Drain all registered collision events into the caller's fnFB callbacks.
-- Snapshot keys first so nulling entries doesn't skip later ones.


M.feedback_coli_info = function()
    if not next(CxState.mdRegiCE) then    return    end

    for k in next, CxState.mdRegiCE do    mnCntFB = mnCntFB + 1; makFB[mnCntFB] = k    end

    local _fnFB, _kMask
    for i = 1, mnCntFB do
        local k, v = makFB[i], CxState.mdRegiCE[makFB[i]]
        if v then
            _fnFB, _kMask = v.fnFB, v.boxM.kMask
            if type(_fnFB) == "function" then
                _fnFB(mC_akEP[v.iState], v.boxP.oHkp, v.boxM.oHkp)
            elseif (_fnFB or {})[_kMask] then
                _fnFB[_kMask](mC_akEP[v.iState], v.boxP.oHkp, v.boxM.oHkp, CxState.miFS)
            end
            v.iState = v.iState - 1
            if v.iState == 0 then    CxState.mdRegiCE[k] = nil    end
        end
    end
    -- Cleanup
    for i = mnCntFB+1, #makFB do makFB[i] = nil end
    mnCntFB = 0

end
----------------------------------------------------------------------------------------------------
return M
