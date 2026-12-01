local eventHandlers = {}
local currentID
local function noOp() end
local function texture()
	local out = {SetTexture = noOp, SetPoint = noOp, SetSize = noOp, SetVertexColor = noOp, SetBlendMode = noOp}
	function out:SetShown(shown) self.shown = shown and true or false end
	function out:IsShown() return self.shown end
	return out
end
local button = {bagID = 0, JunkIcon = texture(), CreateTexture = texture}
function button:GetBagID() return 3 end
function button:GetID() return 2 end
function button:IsShown() return true end
ContainerFrameCombinedBags = {
	GetID = function() return 0 end,
	EnumerateValidItems = function() return ipairs({button}) end,
	UpdateItems = function() button.JunkIcon:SetShown(false) end,
}
local module = {RegisterSignal = noOp}
function module:RegisterEvent(event, callback) eventHandlers[event] = callback end
Scrap = {
	sets = {icons = true, glow = false},
	NewModule = function() return module end,
	IsJunk = function(_, id) return id == 4361 end,
}
LibStub = function()
	return {
		Item = {GetItemQualityColor = function() return 1, 1, 1 end},
		Container = {GetContainerItemID = function(bag, slot) if bag == 3 and slot == 2 then return currentID end end}
	}
end
GenerateClosure = function(fn, owner, first)
	if first then return function(...) return fn(owner, first, ...) end end
	return function(...) return fn(owner, ...) end
end
hooksecurefunc = function(object, method, callback)
	local original = object[method]
	object[method] = function(self, ...) original(self, ...); callback(self, ...) end
end

dofile((arg[1] or '.') .. '/addons/main/spotlight.lua')
module:OnLoad()
assert(eventHandlers.BAG_UPDATE_DELAYED == 'UpdateAll', 'refresh when a white item arrives in the bags')
currentID = 4361
module[eventHandlers.BAG_UPDATE_DELAYED](module)
assert(button.JunkIcon:IsShown(), 'an existing manual mark is visible in the actual combined-bag slot')
ContainerFrameCombinedBags:UpdateItems()
assert(button.JunkIcon:IsShown(), 'the final native paint does not erase the mark')
assert(module:UpdateButton(ContainerFrameCombinedBags, button), 'the renderer tells integrations that an actual icon is showing')
currentID = nil
module[eventHandlers.BAG_UPDATE_DELAYED](module)
assert(not button.JunkIcon:IsShown(), 'a reused or emptied slot clears its mark')
print('PASS combined-bag Scrap marks for item arrival, native painting and slot reuse')
