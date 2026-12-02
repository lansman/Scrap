--[[
Copyright 2008-2026 João Cardoso
All Rights Reserved
--]]

if Bagnon or Bagnonium then return end
local Spotlight = Scrap:NewModule('Spotlight')
local C = LibStub('C_Everywhere')
local R,G,B = C.Item.GetItemQualityColor(0)


--[[ Display ]]--

function Spotlight:OnLoad()
	self.Glows, self.Icons, self.SaleMarks = {}, {}, {}
	self:RegisterSignal('LIST_CHANGED', 'UpdateAll')
	self:RegisterEvent('BAG_UPDATE_DELAYED', 'UpdateAll')
	self:RegisterEvent('PLAYER_EQUIPMENT_CHANGED', function()
		if Scrap.sets.markWhiteGear then self:UpdateAll() end
	end)
	self:RegisterEvent('GET_ITEM_INFO_RECEIVED', function(_, itemID, success)
		if Scrap.whiteGearPending and Scrap.whiteGearPending[itemID] then
			Scrap.whiteGearPending[itemID] = nil
			if success and Scrap.sets.markWhiteGear then self:UpdateAll() end
		end
	end)

	local update = GenerateClosure(self.UpdateContainer, self)
	if ContainerFrame_Update then
		hooksecurefunc('ContainerFrame_Update', update)
	end
	local function HookContainer(frame)
		if frame and frame.UpdateItems then
			-- UpdateItems can finish painting after the outer Update hook.
			hooksecurefunc(frame, 'UpdateItems', update)
		elseif frame and not ContainerFrame_Update and frame.Update then
			hooksecurefunc(frame, 'Update', update)
		end
	end
	HookContainer(ContainerFrameCombinedBags)
	self:IterateFrames('ContainerFrame', HookContainer)
end

function Spotlight:UpdateAll()
	self:UpdateContainer(ContainerFrameCombinedBags)
	self:IterateFrames('ContainerFrame', GenerateClosure(self.UpdateContainer, self))
end

function Spotlight:UpdateContainer(frame)
	if frame then
		local update = GenerateClosure(self.UpdateButton, self, frame)
		if frame.EnumerateValidItems then
			for _, button in frame:EnumerateValidItems() do update(button) end
		elseif frame.Items then
			TableUtil.Execute(frame.Items, update)
		else
			self:IterateFrames(frame:GetName() .. 'Item', update)
		end
	end
end

function Spotlight:UpdateButton(frame, button)
	if button and button:IsShown() then
		local bag = button.GetBagID and button:GetBagID() or button.bagID or frame:GetID()
		local slot = button:GetID()
		local id = C.Container.GetContainerItemID(bag, slot)
		local isJunk, recommended
		if id then
			isJunk, recommended = Scrap:IsJunk(id, bag, slot, Scrap.sets.markWhiteGear)
			-- A manual list entry remains visible even when the merchant filters it out.
			if isJunk and Scrap.junk[id] ~= true and C.Container.GetContainerItemInfo then
				local item = C.Container.GetContainerItemInfo(bag, slot)
				if item and (not issecrettable or not issecrettable(item)) then
					local quality = item.quality
					if (not issecretvalue or not issecretvalue(quality)) and quality == 1 then
						isJunk = Scrap:CanSellWhiteGear(id, bag, slot)
					end
				end
			end
		end

		local icon = (button.JunkIcon or self.Icons[button] or self:NewIcon(button))
		local glow = (self.Glows[button] or self:NewGlow(button))
		local mark = self.SaleMarks[button]
		if recommended and not mark then mark = self:NewSaleMark(button) end

		icon:SetShown(isJunk and Scrap.sets.icons)
		glow:SetShown(isJunk and Scrap.sets.glow)
		if mark then mark:SetShown(recommended) end

		if button.IconBorder then
			button.IconBorder:SetAlpha(glow:IsShown() and 0 or 1)
		end
		return icon:IsShown()
	end
end

function Spotlight:IterateFrames(namePrefix, call)
	local i = 1
	local frame = _G[namePrefix .. i]
	while frame do
		call(frame)

		i = i + 1
		frame = _G[namePrefix .. i]
	end
end


--[[ Construct ]]--

function Spotlight:NewGlow(button)
	local glow = button:CreateTexture(nil, 'OVERLAY')
	glow:SetTexture('Interface/Buttons/UI-ActionButton-Border')
	glow:SetVertexColor(R,G,B, .7)
	glow:SetBlendMode('ADD')
	glow:SetPoint('CENTER')
	glow:SetSize(67, 67)

	self.Glows[button] = glow
	return glow
end

function Spotlight:NewSaleMark(button)
	local icon = button:CreateTexture(nil, 'OVERLAY')
	icon:SetTexture('Interface/MoneyFrame/UI-SilverIcon')
	icon:SetPoint('TOPLEFT', 2, -2)
	icon:SetSize(13, 13)

	self.SaleMarks[button] = icon
	return icon
end

function Spotlight:NewIcon(button)
	local icon = button:CreateTexture(nil, 'OVERLAY')
	icon:SetTexture('Interface/Buttons/UI-GroupLoot-Coin-Up')
	icon:SetPoint('TOPLEFT', 2, -2)
	icon:SetSize(15, 15)

	self.Icons[button] = icon
	return icon
end
