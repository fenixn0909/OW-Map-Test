-- invCore <Inventory Core>
-- Item data model: definitions, slots, add/remove/use/trigger.
-- Singleton instance created via mod_init; no public M.new exported.

local M,m = {},{}
local mm = {}

local mdInst

----------------------------------------------------------------------------------------------------
mm.new_instance = function()
	return {
		aSlots = {},       -- {def, count}[]
		dDefs = {},        -- id -> def
		dTriggerMap = {},  -- event -> {id, ...}
	}
end

----------------------------------------------------------------------------------------------------
-- dDef: { id, name, icon, type="active"|"passive", description, events[], on_use(), on_trigger() }
M.define = function(dDef_)
	assert(dDef_.id and dDef_.type, "inv:define needs id + type")
	assert(not mdInst.dDefs[dDef_.id], "inv: duplicate item id: " .. dDef_.id)
	dDef_.stackable = (dDef_.stackable ~= false)
	mdInst.dDefs[dDef_.id] = dDef_
	if dDef_.type == "passive" then
		for _, sEv in ipairs(dDef_.events or {}) do
			mdInst.dTriggerMap[sEv] = mdInst.dTriggerMap[sEv] or {}
			table.insert(mdInst.dTriggerMap[sEv], dDef_.id)
		end
	end
	if mdInst.fnRefresh then mdInst.fnRefresh() end
end

----------------------------------------------------------------------------------------------------
M.add = function(sId_, nCount_)
	assert(mdInst.dDefs[sId_], "inv: unknown item: " .. sId_)
	nCount_ = nCount_ or 1
	for _, slot in ipairs(mdInst.aSlots) do
		if slot.def.id == sId_ then
			slot.count = slot.count + nCount_
			if mdInst.fnRefresh then mdInst.fnRefresh() end
			return true
		end
	end
	table.insert(mdInst.aSlots, { def = mdInst.dDefs[sId_], count = nCount_ })
	if mdInst.fnRefresh then mdInst.fnRefresh() end
	return true
end

----------------------------------------------------------------------------------------------------
M.remove = function(sId_, nCount_)
	nCount_ = nCount_ or 1
	for i, slot in ipairs(mdInst.aSlots) do
		if slot.def.id == sId_ then
			slot.count = slot.count - nCount_
			if slot.count <= 0 then
				table.remove(mdInst.aSlots, i)
			end
			if mdInst.fnRefresh then mdInst.fnRefresh() end
			return true
		end
	end
	return false
end

----------------------------------------------------------------------------------------------------
M.has = function(sId_)
	for _, slot in ipairs(mdInst.aSlots) do
		if slot.def.id == sId_ then return slot.count end
	end
	return 0
end

M.count = M.has

----------------------------------------------------------------------------------------------------
M.use = function(sId_)
	local _slot
	for _, s in ipairs(mdInst.aSlots) do
		if s.def.id == sId_ then _slot = s; break end
	end
	if not _slot then return false end
	if _slot.def.type ~= "active" then return false end
	if _slot.def.on_use then
		local _ok = _slot.def.on_use(_slot)
		if _ok ~= false then
			M.remove(sId_, 1)
		end
		return true
	end
	return false
end

----------------------------------------------------------------------------------------------------
M.trigger = function(sEvent_, xCtx_)
	local _aIds = mdInst.dTriggerMap[sEvent_]
	if not _aIds then return end
	for _, sId in ipairs(_aIds) do
		local _def = mdInst.dDefs[sId]
		if _def and M.has(sId) > 0 and _def.on_trigger then
			_def.on_trigger(xCtx_)
		end
	end
end

----------------------------------------------------------------------------------------------------
M.mod_init = function()
	mdInst = mm.new_instance()
	mdInst.fnUse = M.use
	mdInst.fnRemove = M.remove
end

M._get_instance = function() return mdInst end

M.mod_cleanup = function()
	if mdInst and mdInst.fnCleanup then mdInst.fnCleanup() end
	mdInst = nil
end

----------------------------------------------------------------------------------------------------
return M
