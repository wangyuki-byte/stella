local stella_areapicker = Class(function(self, inst)
	self.inst = inst
	self.radius = 4
	self.radius_multiplyer = 2
	self.radius_fn = nil

	self.picker = { "readyforharvest" }
	self.pick_after_fn = {}
	self.pick_before_fn = {}
	self.pick_while_fn = {}

	self.inst:AddTag("areapicker")
	if self.inst.components.finiteuses ~= nil and self.inst.components.finiteuses.consumption[ACTIONS.AREAPICK] == nil then
		self.inst.components.finiteuses:SetConsumption(ACTIONS.AREAPICK, 1)
	end
end)

function stella_areapicker:OnRemoveFromEntity()
	self.inst:RemoveTag("areapicker")
	if self.inst.components.finiteuses ~= nil then
		self.inst.components.finiteuses:SetConsumption(ACTIONS.AREAPICK)
	end
end

function stella_areapicker:GetDebugString()
	local picker = "Picker tag:\n"
	for k, v in pairs(self.picker) do
		picker = picker .. v .. "\n"
	end
	if self.pickerbyprefab ~= nil then
		picker = picker .. "By prefab:\n"
		for k, v in pairs(self.pickerbyprefab) do
			picker = picker .. k .. "\n"
		end
	end
	return "[SCYTHE] DEBUG STRING:\n" .. picker
end

function stella_areapicker:SetRadius(radius, seasoning_mult)
	self.radius = radius
	if seasoning_mult then
		self.radius_multiplyer = seasoning_mult
	end
end

function stella_areapicker:SetRadiusFn(fn)
	self.radius_fn = fn
end

function stella_areapicker:SetPicker(tags)
	self.picker = tags
end

function stella_areapicker:AddPicker(tags)
	if type(tags) == "table" then
		for i, v in ipairs(tags) do
			table.insert(self.picker, v)
		end
	elseif type(tags) == "string" then
		table.insert(self.picker, tags)
	end
end

function stella_areapicker:RemovePicker(tag)
	for i, v in ipairs(self.picker) do
		if v == tag then
			table.remove(self.picker, i)
		end
	end
end

function stella_areapicker:AddPickerByPrefab(prefab, picktest)
	if self.pickerbyprefab == nil then
		self.pickerbyprefab = {}
	end
	if type(prefab) == "table" then
		for i, v in ipairs(prefab) do
			self.pickerbyprefab[v] = picktest or true
		end
	elseif type(prefab) == "string" then
		self.pickerbyprefab[prefab] = picktest or true
	end
end

function stella_areapicker:RemovePickerByPrefab(prefab)
	self.pickerbyprefab[prefab] = nil
end

function stella_areapicker:SetFn(key, fn, fn_type)
	if string.find(fn_type, "a") or fn_type == 2 then
		self.pick_after_fn[key] = fn
	elseif string.find(fn_type, "b") or fn_type == 0 then
		self.pick_before_fn[key] = fn
	else
		self.pick_while_fn[key] = fn
	end
end

function stella_areapicker:RemoveFnByKey(key, fn_type)
	if key == nil or fn_type == nil then return end
	if string.find(fn_type, "a") or fn_type == 2 then
		self.pick_after_fn[key] = nil
	elseif string.find(fn_type, "b") or fn_type == 0 then
		self.pick_before_fn[key] = nil
	else
		self.pick_while_fn[key] = nil
	end
end

local PICK_MUST_TAG = { "plant", "pickable" }
local PICK_MUSTNOT_TAG = { "notreadyforharvest", "stump", "withered", "barren", "FX", "NOCLICK", "DECOR", "INLIMBO" }
function stella_areapicker:Pick(doer, target, sameprefab)
	local x, y, z = doer.Transform:GetWorldPosition()

	local base_radius = self.radius *
	(doer.components.debuffable:HasDebuff("buff_workeffectiveness") and self.radius_multiplyer or 1)
	local radius, ignore_buff = self.radius_fn ~= nil and self.radius_fn(base_radius, doer, target, self.inst) or
	base_radius
	if ignore_buff then
		radius = base_radius
	elseif doer.components.workmultiplier ~= nil then
		radius = radius * doer.components.workmultiplier:GetMultiplier(ACTIONS.AREAPICK)
	end

	local ents
	if self.radius == 0 then
		ents = { target }
	else
		ents = TheSim:FindEntities(x, y, z, radius, PICK_MUST_TAG, PICK_MUSTNOT_TAG)
		if self.picker ~= nil and #self.picker ~= 0 then
			local crop = TheSim:FindEntities(x, y, z, radius, nil, PICK_MUSTNOT_TAG, self.picker)
			for i, v in ipairs(crop) do
				if v:HasTag("pickable")
					or v:HasTag("takeshelfitem")
					or v:HasTag("readyforharvest")
					or v:HasTag("harvestable")
					or v:HasTag("dried")
					or (v:HasTag("HACK_workable") and v:HasTag("plant")) then
					table.insert(ents, v)
				end
			end
		end

		if self.pickerbyprefab ~= nil and next(self.pickerbyprefab) ~= nil then
			local extra_targ = TheSim:FindEntities(x, y, z, radius, nil, PICK_MUSTNOT_TAG)
			for i, v in ipairs(extra_targ) do
				local picktest = self.pickerbyprefab[v.prefab]
				if picktest ~= nil and (type(picktest) ~= "function" or picktest(v)) then
					table.insert(ents, v)
				end
			end
		end
	end

	local collected = 0
	local finiteuses = self.inst.components.finiteuses
	local uses = finiteuses ~= nil and (finiteuses:GetUses() / finiteuses.consumption[ACTIONS.AREAPICK]) or 255
	for i, ent in ipairs(ents) do
		if collected >= uses then break end
		if not sameprefab or ent.prefab == target.prefab then
			for k, fn in pairs(self.pick_before_fn) do
				fn(doer, ent, self.inst)
			end

			local success = false
			local harvest = ent.components.crop
				or ent.components.dryer
				or ent.components.harvestable
			if ent.components.pickable ~= nil then
				success = ent.components.pickable:Pick(doer)
			elseif harvest ~= nil then
				success = harvest:Harvest(doer)
			elseif ent.components.shelf ~= nil then
				success = ent.components.shelf:TakeItem(doer)
			elseif ent.components.hackable ~= nil then
				local hackable = ent.components.hackable
				local hacksleft = hackable.hacksleft
				hackable:Hack(doer, hacksleft)
				collected = collected + 1
				if finiteuses ~= nil then
					local uses = (hacksleft - hackable.hacksleft) * finiteuses.consumption[ACTIONS.AREAPICK] * 2
					if doer.components.efficientuser ~= nil then
						uses = uses * (doer.components.efficientuser:GetMultiplier(ACTIONS.AREAPICK) or 1)
					end
					finiteuses:Use(uses)
				end
			else
				for id, fn in pairs(self.pick_while_fn) do
					if ent.components[id] ~= nil then
						success = fn(doer, ent, self.inst)
						break
					end
				end
			end

			for k, fn in pairs(self.pick_after_fn) do
				fn(doer, ent, self.inst, success)
			end

			if success then
				collected = collected + 1
			end
		end
	end

	if collected >= 1 then
		if finiteuses ~= nil then
			local uses = (collected - 1) * finiteuses.consumption[ACTIONS.AREAPICK] *
			TUNING.SCYTHE.AREA_CONSUMPTION_MULT                                                                  --
			if doer.components.efficientuser ~= nil then
				uses = uses * (doer.components.efficientuser:GetMultiplier(ACTIONS.AREAPICK) or 1)
			end
			uses = math.ceil(uses - math.random())
			finiteuses:Use(uses)
		end

		if doer.components.mightiness ~= nil then
			local m_delta = TUNING.SCYTHE.MIGHTINESS_DELTA * math.ceil(collected / TUNING.SCYTHE.MIGHTINESS_DELTA_STEP)
			doer.components.mightiness:DoDelta(m_delta)
		end

		self.inst:PushEvent("onareapickfinished", { doer = doer, collected = collected })

		doer.Physics:ClearCollidesWith(COLLISION.SMALLOBSTACLES)
		doer:DoTaskInTime(3, function(doer)
			doer.Physics:CollidesWith(COLLISION.SMALLOBSTACLES)
		end)

		return true
	end

	return false
end

return stella_areapicker
