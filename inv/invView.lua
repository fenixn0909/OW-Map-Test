-- invView <Inventory View>
-- Horizontal scroller bar at screen bottom with tap-to-use / passive item slots.

local M,m = {},{}
local mm = {}

local mC_BAR_H = 164
local mC_SLOT_S = 116
local mC_PAD = 12
local mC_SCREEN_W = display.contentWidth
local mC_SCREEN_H = display.contentHeight

local mdGroup, mdScrollContent, mdBg
local mnScrollX = 0
local mbVisible = false

----------------------------------------------------------------------------------------------------
local rebuild_slots = function()
	if not mdScrollContent then return end
	for i = mdScrollContent.numChildren, 1, -1 do
		mdScrollContent[i]:removeSelf()
	end

	local _core = mdScrollContent._core
	if not _core then return end

	for i, slot in ipairs(_core.aSlots) do
		local _sg = display.newGroup()

		local _bg = display.newRoundedRect(0, 0, mC_SLOT_S, mC_SLOT_S, 10)
		_bg:setFillColor(0.15, 0.15, 0.25, 0.85)
		if slot.def.type == "active" then
			_bg:setStrokeColor(0.3, 0.7, 1)
		else
			_bg:setStrokeColor(0.4, 0.4, 0.5)
		end
		_bg.strokeWidth = 3
		_sg:insert(_bg)

		if slot.def.icon then
			local _icon = display.newImageRect(slot.def.icon, mC_SLOT_S - 14, mC_SLOT_S - 14)
			_sg:insert(_icon)
		else
			local _label = display.newText(slot.def.name or "?", 0, 0, native.systemFont, 22)
			_label:setFillColor(0.8, 0.8, 0.9)
			_sg:insert(_label)
		end

		if slot.count > 1 then
			local _badgeBg = display.newRoundedRect(mC_SLOT_S/2 - 4, -mC_SLOT_S/2 + 4, 40, 32, 8)
			_badgeBg:setFillColor(0.8, 0.1, 0.1)
			_sg:insert(_badgeBg)
			local _badge = display.newText(tostring(slot.count), mC_SLOT_S/2 - 4, -mC_SLOT_S/2 + 4, native.systemFont, 22)
			_badge:setFillColor(1, 1, 1)
			_sg:insert(_badge)
		end

		_sg.x = mC_PAD + (i - 1) * (mC_SLOT_S + mC_PAD) + mC_SLOT_S/2
		_sg.y = 0
		_sg._slotIdx = i
		mdScrollContent:insert(_sg)
	end

	local _totalW = #_core.aSlots * (mC_SLOT_S + mC_PAD) + mC_PAD
	local _maxScroll = math.max(0, _totalW - mC_SCREEN_W + mC_PAD)
	if mnScrollX > mC_PAD then mnScrollX = mC_PAD end
	if mnScrollX < -_maxScroll then mnScrollX = -_maxScroll end
	mdScrollContent.x = mnScrollX
end

----------------------------------------------------------------------------------------------------
local on_touch = function(event)
	local _core = mdScrollContent and mdScrollContent._core
	if not _core then return false end

	if event.phase == "began" then
		mm.touchStartX = event.x
		mm.touchStartScrollX = mnScrollX
		mm.wasDrag = false
		return true

	elseif event.phase == "moved" then
		if math.abs(event.x - mm.touchStartX) > 8 then
			mm.wasDrag = true
		end
		if mm.wasDrag then
			local _dx = event.x - mm.touchStartX
			mnScrollX = mm.touchStartScrollX + _dx
			local _totalW = #_core.aSlots * (mC_SLOT_S + mC_PAD) + mC_PAD
			local _maxScroll = math.max(0, _totalW - mC_SCREEN_W + mC_PAD)
			if mnScrollX > mC_PAD then mnScrollX = mC_PAD end
			if mnScrollX < -_maxScroll then mnScrollX = -_maxScroll end
			mdScrollContent.x = mnScrollX
		end
		return true

	elseif event.phase == "ended" or event.phase == "cancelled" then
		if not mm.wasDrag then
			for _, child in ipairs(mdScrollContent) do
				if child._slotIdx then
					local _px, _py = child:contentToLocal(event.x, event.y)
					if _px >= -mC_SLOT_S/2 and _px <= mC_SLOT_S/2
					and _py >= -mC_SLOT_S/2 and _py <= mC_SLOT_S/2 then
						local _slot = _core.aSlots[child._slotIdx]
						if _slot and _slot.def.type == "active" and _core.fnUse then
							_core.fnUse(_slot.def.id)
						end
						break
					end
				end
			end
		end
		return true
	end
	return false
end

----------------------------------------------------------------------------------------------------
M.init = function(dCore_)
	if mdGroup then mdGroup:removeSelf() end

	mdGroup = display.newGroup()

	mdBg = display.newRoundedRect(mC_SCREEN_W/2, mC_SCREEN_H - mC_BAR_H/2, mC_SCREEN_W, mC_BAR_H, 0)
	mdBg:setFillColor(0, 0, 0, 0.65)
	mdGroup:insert(mdBg)

	mdScrollContent = display.newGroup()
	mdScrollContent._core = dCore_
	mdScrollContent.y = mC_SCREEN_H - mC_BAR_H/2
	mdGroup:insert(mdScrollContent)

	mdGroup:addEventListener("touch", on_touch)
	mdGroup.isVisible = false

	dCore_.fnRefresh = rebuild_slots
	dCore_.fnShow = function() mdGroup.isVisible = true; rebuild_slots() end
	dCore_.fnHide = function() mdGroup.isVisible = false end
	dCore_.fnCleanup = function()
		if mdGroup then mdGroup:removeSelf(); mdGroup = nil end
		mdScrollContent = nil
		mdBg = nil
	end
end

----------------------------------------------------------------------------------------------------
M.show = function()
	if mdGroup then
		mdGroup.isVisible = true
		mbVisible = true
		rebuild_slots()
	end
end

M.hide = function()
	if mdGroup then
		mdGroup.isVisible = false
		mbVisible = false
	end
end

M.toggle = function()
	if mdGroup and mdGroup.isVisible then M.hide() else M.show() end
end

----------------------------------------------------------------------------------------------------
M.mod_init = function()
end

M.mod_cleanup = function()
	if mdGroup then mdGroup:removeSelf(); mdGroup = nil end
	mdScrollContent = nil
	mdBg = nil
	mbVisible = false
end

----------------------------------------------------------------------------------------------------
return M
