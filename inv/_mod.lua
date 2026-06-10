--[[
	inv <Inventory Module>							last updated: Jun, 9th  2026

	Horizontal-scroller inventory bar for Solar2D.
	- Active items: tap to use (consumable on use)
	- Passive items: trigger when matching game events fire
	- Show / hide toggle
]]

assert(not _G_INV, "_G_INV already exist!")
_G_INV = {}
_G_INV.mod_sup = function(sPth_, kMod_)
	local _strMatch = string.match(sPth_, "[.](%p?%w+_?%w*)$")
	assert(_strMatch, "_strMatch is nil! sPth_, kMod_: " .. sPth_ .. ", " .. kMod_)
	local _mod = require(sPth_:gsub(_strMatch, "") .. kMod_)
	assert(_mod, "failed to load mod, kMod_: " .. kMod_)
	return _mod
end
----------------------------------------------------------------------------------------------------
local fetch_mods = function(sPth_, tM_) sPth_ = sPth_..'.' local _t = {} for i = 1, #tM_ do local _bOk, _mod = pcall(require, sPth_..tM_[i])	assert(_bOk, "failed loading " .. sPth_..tM_[i]) _t[tM_[i]] = _mod end return _t	end
local sync_mods_exFn = function(tM_, tP_) for _, v in next, tM_ do if v.Ex then for k0, v0 in next, v.Ex do assert(not tP_[k0], "duplicate Ex export") tP_[k0] = v0 end end end end
local batch_run = function(dMod_, kCmd_, akSub_, xArg_) for i=1, #akSub_ do assert(dMod_[akSub_[i]], "nil dMod_[akSub_[i]] key: "..akSub_[i]) assert(dMod_[akSub_[i]][kCmd_], "mod '"..akSub_[i].."' has no kCmd_ key: "..kCmd_) dMod_[akSub_[i]][kCmd_](xArg_) end end
----------------------------------------------------------------------------------------------------
local mC_aFetch = {
	'invCore', 'invView',
	'_modEx',
}

local mC_aInit = {
	'invCore',
}

local mC_aLogic = {
}

local mC_aCleanup = {
	'invView',
}

----------------------------------------------------------------------------------------------------
local mPath = (...)
----------------------------------------------------------------------------------------------------
local M,m = {},{}
----------------------------------------------------------------------------------------------------
local mdMod
local mbStartup, mbInit
----------------------------------------------------------------------------------------------------
M.startup = function()
	assert(not mbStartup, "Inv already been started!")
	mbStartup = true
	mdMod = fetch_mods(mPath, mC_aFetch)
	sync_mods_exFn(mdMod, M)
	_G_INV = nil
end

M.init = function(t_) assert(mbStartup, "call startup() first!")
	batch_run(mdMod, 'mod_init', mC_aInit, t_)
	if mdMod.invCore and mdMod.invCore._get_instance and mdMod.invView then
		mdMod.invView.init(mdMod.invCore._get_instance())
	end
	mbInit = true
end

M.logic = function(fDt_)
	if not mbInit then return end
	batch_run(mdMod, 'mod_logic', mC_aLogic, fDt_)
end

M.cleanup = function()
	if not mbInit then return end
	mbInit = false
	batch_run(mdMod, 'mod_cleanup', mC_aCleanup)
end

----------------------------------------------------------------------------------------------------
return M
