-- cxCBox <Clybx Collision Box>
-- The CBox class (methods on every box) and the M.new factory that
-- returns a curried constructor: factory(config) -> CBox.

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local CxDflt = _G_CLYBX.mod_sup( (...), 'cxDflt')
local CxState = _G_CLYBX.mod_sup( (...), 'cxState')
local CxShape = _G_CLYBX.mod_sup( (...), 'cxShape')
local CxGrid  = _G_CLYBX.mod_sup( (...), 'cxGrid')
local CxDbg   = _G_CLYBX.mod_sup( (...), 'cxDbg')

local mC_tShapeK2I = CxDflt.mC_tShapeK2I
local mtMsg  = CxDflt.msg
local lib = CxDflt.lib
local t_insert = lib.t_insert
local next   = lib.next
----------------------------------------------------------------------------------------------------
local setMT = setmetatable
----------------------------------------------------------------------------------------------------
local M = {}
local CBox = {}
local CBox_mt = {__index = CBox}
----------------------------------------------------------------------------------------------------
--=== CBox Class ----------------------------------------------------

CBox.get_debug_aPnt  = function(self_)    assert(self_.aPnt, "self_.aPnt is nil")    return self_.aPnt    end
CBox.get_debug_draw  = function(self_)    return self_.dbDraw    end
CBox.toggle_sync_pos = function(self_, b_)    self_.isSyncPos = b_    end

CBox.remove   = function(self_)    self_.kBxCmd = "cmd_remove"    end
CBox.despawn  = function(self_)    self_.kBxCmd = "cmd_despawn"   end
CBox.respawn  = function(self_)
    if not CxState.mdBoxDspwn[self_.NID] then return end   -- already respawned or never despawned
    self_.kBxCmd = "cmd_respawn"
end

CBox.transform = function(self_, d_)
    self_.kMask  = d_.kMask  and d_.kMask  or self_.kMask
    self_.kTag   = d_.kTag   and d_.kTag   or self_.kTag
    self_.iShape = d_.kShape and mC_tShapeK2I[d_.kShape] or self_.iShape
    self_.aPos   = d_.aPos   and d_.aPos   or self_.aPos
    self_.aAtr   = d_.aAtr   and d_.aAtr   or self_.aAtr
    self_.aOff   = d_.aOff   and d_.aOff   or self_.aOff

    if self_.iShape == 3 then
        assert(d_.aPnt, "transform to Polygon requires d_.aPnt (local-space points)")
        self_.aPnt = d_.aPnt   -- form_shape[3] reads aPnt as local-space input
    end

    -- v3: snapshot aPntLocal BEFORE form_shape overwrites aPnt with world points.
    -- For Polygon this captures d_.aPnt (local input); for SymPoly it derives
    -- canonical local points from aAtr[1]/[2].
    CxShape.snapshot_aPntLocal(self_)

    CxGrid.grid_remove(self_)
    self_.aBnd = CxShape.get_boundary[self_.iShape](self_)
    self_.aPnt = CxShape.form_shape[self_.iShape](self_)

    CxGrid.grid_insert(self_)

    if CxDbg.is_debug() then
        if CxDbg.apnd_dbShp[self_.iShape] then
            self_.dbDraw = CxDbg.apnd_dbShp[self_.iShape](self_.aPos[1], self_.aPos[2], self_)
        else
            CxDbg.draw_dbShp[self_.iShape](self_)
        end
    end
end

CBox.set_active = function(self_, b_)    self_.isActive = b_    end
CBox.set_radius = function(self_, a_)    self_.aAtr[1], self_.aAtr[2] = a_[1], a_[1]    end
CBox.set_offset = function(self_, a_)    self_.aOff[1], self_.aOff[2] = a_[1], a_[2]    end

CBox.swap_bubble = function(self_, i_)
    assert(CxState.mdBox[i_], CxDflt.msg.notExist .. i_ .. "; " ..
        "call init_mask_list with more then " .. i_)
    self_.kBxCmd = "cmd_change_bubble"
    self_.iBbl_change = i_
end

----------------------------------------------------------------------------------------------------
--=== M.new factory ------------------------------------------------
-- Curried: clybx.new(iBbl_, oHkp_, fnFB_) returns a function
-- factory(config) that builds a CBox. This lets the user capture
-- iBbl/oHkp/fnFB once and create many boxes under the same context.
M.new = function(iBbl_, oHkp_, fnFB_)
    local _iBbl = iBbl_ or 1
    local _x, _y = (oHkp_ and oHkp_.x) or 0, (oHkp_ and oHkp_.y) or 0

    return function(d_) --d_: self_
        assert(CxState.mdMask[d_.kMask], CxDflt.msg.notExist .. d_.kMask)

        d_.iShape   = mC_tShapeK2I[d_.kShape]
        d_.isActive = d_.isStartActive
        d_.iBbl     = _iBbl
        d_.aPos     = { _x, _y, _x, _y }
        d_.fnFB     = fnFB_

        if oHkp_ then
            d_.oHkp      = oHkp_
            d_.aPos      = { oHkp_.x, oHkp_.y, oHkp_.x, oHkp_.y }
            d_.isSyncPos = true
        end

        -- v3: snapshot aPntLocal BEFORE form_shape (which overwrites d_.aPnt)
        CxShape.snapshot_aPntLocal(d_)
        d_.aPnt = CxShape.form_shape[d_.iShape](d_)
        d_.aBnd = CxShape.get_boundary[d_.iShape](d_)

        -- Debug draw (once)
        if CxDbg.is_debug() then
            if CxDbg.apnd_dbShp[d_.iShape] then
                d_.dbDraw = CxDbg.apnd_dbShp[d_.iShape](d_.aPos[1], d_.aPos[2], d_)
                CxDbg.upd_pos_dbDraw(d_)
                local _aClrDB = d_.aColorDB or CxDbg.get_maDbC()
                if d_.dbDraw.setFillColor then
                    d_.dbDraw:setFillColor(_aClrDB[1], _aClrDB[2], _aClrDB[3], _aClrDB[4])
                end
            else
                CxDbg.draw_dbShp[d_.iShape](d_)
            end
        end

        -- NID: unique per-mask serial for collision-event keying
        local _kNm = d_.kMask
        if not CxState.mtBoxSN[_kNm] then    CxState.mtBoxSN[_kNm] = 0    end
        CxState.mtBoxSN[_kNm] = CxState.mtBoxSN[_kNm] + 1
        d_.NID = _kNm .. "_" .. CxState.mtBoxSN[_kNm]

        -- Insert into box list and spatial grid
        local _iMask = CxState.mtK2i[d_.kMask]
        assert(CxState.mdBox[_iBbl][_iMask], CxDflt.msg.notExist .. _iMask)
        t_insert(CxState.mdBox[_iBbl][_iMask], d_)

        CxGrid.grid_insert(d_)

        return setMT( d_, CBox_mt )
    end
end
----------------------------------------------------------------------------------------------------
return M
