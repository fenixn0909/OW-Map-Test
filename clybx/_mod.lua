--[[
	clybx <Collision Box>							last updated: Jun, 6th  2026
	clybx  <--  colibox <-- collide box

	Solar2d version (When Using Debug View)
	Lua version (No Debug)     by marugemon

	✳️ Body X Body => Probe X Mark <Roles> , via Mask <Flag>
	✳️ Any body can be Probe or Mark, depend on Collision setup

	✅ Probe collide Mark < none dynamic & static fashion like Box2D>

	Bubble: enclosive, boxes only probe others in the same bubble (as mte object level)
	Mask:    box probes targeting mark

	Further:
	Segment: box could have multiple aiSeg, ex: {1,2,9,10}.. detect only on matching segments

	❇️ kTag: for Listener Recognizing
	❇️ mdMask: serve as Flag / Mask
	❇️ respawn() must be called after 1 frame later from despawn() call

	✳️ Rect becomes Polygon if rotation applied
	✳️ Shape - Cheap: Circle, Rect, Line(Ray/Segment)
	✳️ Shape - Fair: Polygon, SymPoly
	✳️ Shape - Expansive: Capsule, Capsule+Rotate (Composite)
	❇️ Rect has different algorithm with Polygon, so Rect dosn't count as Polygon here

	onEnter, onCrossing, onExit
	out put result
	follow object

	-- Array Attribute
	<aAtr>(iShape==1 :: circle): 	r,sclX,sclY
	<aAtr>(iShape==2 :: rect): 		w,h

	<oHookup> must has 'level' property

	v3:
	- upd_shape[3]/[4] re-derive world points from aPntLocal (auto-snapshotted in M.new)
	- Grid-based spatial broadphase (mdGrid in cxGrid, 128px cells)
]]


----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
assert(not _G_CLYBX, "_G_CLYBX already exist!")
_G_CLYBX = {}
_G_CLYBX.mod_sup = function(sPth_, kMod_)
    local _strMatch = string.match(sPth_, "[.](%p?%w+_?%w*)$")
    assert(_strMatch, "_strMatch is nil! sPth_, kMod_: " .. sPth_ .. ", " .. kMod_)
    local _mod = require(sPth_:gsub(_strMatch, "") .. kMod_)
    assert(_mod, "failed to load mod, kMod_: " .. kMod_)
    return _mod
end
----------------------------------------------------------------------------------------------------
local fetch_mods = function(sPth_, tM_) sPth_ = sPth_..'.' local _t = {} for i = 1, #tM_ do local _bOk, _mod = pcall(require, sPth_..tM_[i])  	assert(_bOk, "failed loading " .. sPth_..tM_[i]) _t[tM_[i]] = _mod end return _t    end
local sync_mods_exFn = function(tM_, tP_) for _, v in next, tM_ do if v.Ex then  for k0, v0 in next, v.Ex do    assert(not tP_[k0], "duplicate Ex export") tP_[k0] = v0     end end end end   	-- Hoist M.Ex entries from each sub-module onto the top-level M.
local batch_run = function( dMod_, kCmd_, akSub_, xArg_ ) for i=1, #akSub_ do  assert( dMod_[akSub_[i]], "nil dMod_[akSub_[i]] key: "..akSub_[i])  assert( dMod_[akSub_[i]][kCmd_], "mod '"..akSub_[i].. "' has no kCmd_ key: "..kCmd_)    dMod_[akSub_[i]][kCmd_](xArg_)  end end --@xArgPassing
----------------------------------------------------------------------------------------------------
-- Sub-module load order. Later entries may depend on earlier ones; the order
-- roughly follows data flow: defaults -> low-level state -> per-frame drivers.
local mC_aFetch = {
    'cxDflt',
    'cxGrid', 'cxDbg',
    'cxShape', 'cxColi', 'cxCBox',
    'cxCmd', 'cxState',
    'cxUpdtr',
    '_modEx',
}

local mC_aInit = { 
	'cxGrid', 'cxColi', 'cxState',
}

local mC_aLogic = { 
	'cxUpdtr'
}

local mC_aCleanup = { 
	'cxState',
}

----------------------------------------------------------------------------------------------------
local mPath = (...)
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local M,m = {},{}
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
local mdMod
local mbStartup, mbInit
----------------------------------------------------------------------------------------------------
M.startup = function()	-- Call thie ONLY once for whole app life
    assert(not mbStartup, "clybx already been started!")
    mbStartup = true
    mdMod = fetch_mods(mPath, mC_aFetch)
    sync_mods_exFn(mdMod, M)
    _G_CLYBX = nil
end

M.init = function(t_)     assert( mbStartup, "call startup() first!")
    batch_run( mdMod, 'mod_init', mC_aInit, t_ )
    mbInit = true
end

M.logic = function(fDt_) 
	if not mbInit then return end
	batch_run( mdMod, 'mod_logic', mC_aLogic, fDt_  )
end

M.cleanup = function() 
	if not mbInit then return end
	mbInit = false
	batch_run( mdMod, 'mod_cleanup', mC_aCleanup )
end


----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
return M
