--!nonstrict
-- Fixed-size spawn slots, one bounded update pass for the open test courtyard.
local create=require(script.Parent.EncounterModels)
local EnemyService={}
local function horizontal(v) return Vector3.new(v.X,0,v.Z) end
function EnemyService.new(config,fx,stats,guid,clear)
	local folder=Instance.new("Folder")
	folder.Name="CourtyardEncounters"
	folder.Parent=workspace
	local slots={}
	local function spawn(slot,parent)
		local spec=slot.spec
		local model,display,pose=create(parent or folder,spec,slot.home)
		slot.pose=pose
		slot.pos,slot.model,slot.display=slot.home,model,display
		slot.dead,slot.hp,slot.credit,slot.id=false,spec.health,{},guid()
		slot.state,slot.untilTime,slot.target="Idle",0,nil
		slot.look=Vector3.zAxis
		model:PivotTo(CFrame.lookAt(slot.home,slot.home+slot.look))
		display(slot.hp,slot.state)
		model:SetAttribute("State",slot.state)
	end
	local role=script.Parent:FindFirstChild("BuildRole")
	for _,v in (if role and role.Value=="Forest" then {} else config.spawns) do
		local spec=config.enemies[v[1]]
		local height=if spec.kind=="slime" then 1.55 elseif spec.kind=="dummy" and v[2]==19 then 3.2 else 2.9
		local slot={spec=spec,home=Vector3.new(v[2],height,v[3])}
		spawn(slot)
		table.insert(slots,slot)
	end
	local function step(e,targets,now,dt,privateFX)
		local fx=privateFX or fx
		local spec=e.spec
		if e.dead then
			if now>=e.untilTime then spawn(e) end
			return
		end
		if spec.kind=="dummy" then
			if now>=e.untilTime and e.hp<spec.health then
				e.hp=spec.health
				e.display(e.hp,"Idle")
			end
			return
		end
		local previous=e.state
		local target=targets[e.target]
		local function valid(t)
			return t and t.hum.Health>0 and horizontal(t.pos).Magnitude>config.sanctuary
				and (t.pos-e.home).Magnitude<=spec.leash and math.abs(t.pos.Y-e.pos.Y)<config.maxHeight
				and clear(e.pos,t.pos,t.character,e.model)
		end
		if not valid(target) then
			if e.target then e.state="Return" end
			e.target,target=nil,nil
		end
		if e.state=="Idle" then
			local best=spec.detect
			for player,t in targets do
				local dist=(t.pos-e.pos).Magnitude
				if dist<best and valid(t) then
					e.target,target,best=player,t,dist
				end
			end
			-- Idle models already have their spawn pose and label.
			if not target then return end
			e.state="Pursue"
		end
		if e.state=="Return" then
			local delta=e.home-e.pos
			if delta.Magnitude<0.35 then
				e.cycle,e.echo,e.zones=nil,nil,nil
				e.hp,e.credit,e.state,e.pos=spec.health,{},"Idle",e.home
			else
				e.look=delta.Unit
				e.pos+=e.look*math.min(delta.Magnitude,spec.speed*1.5*dt)
			end
		elseif target then
			local delta=horizontal(target.pos-e.pos)
			local dist=(target.pos-e.pos).Magnitude
			if delta.Magnitude>0.01 then e.look=delta.Unit end
			if e.state=="Pursue" then
				local boss=spec.kind=="sentinel"
				local pulse=boss and (e.cycle or 0)%2==0 and dist<spec.reach
				local angry=boss and e.hp<=spec.health*spec.enrage
				local range=if boss and not pulse then spec.castRange else spec.reach
				if dist<=range-0.4 then
					local duration=spec.windup*(if angry then spec.haste else 1)
					e.duration=duration
					e.state,e.untilTime="Windup",now+duration
					e.cycle=(e.cycle or 0)+1
					e.zones=nil
					e.echo=angry and not pulse
					if spec.radius then
						local radius=if pulse then spec.reach else spec.radius
						local center=if pulse then e.pos else target.pos
						e.zones={center}
						if angry and not pulse then
							local across=Vector3.new(-e.look.Z,0,e.look.X)*spec.flank
							table.insert(e.zones,center+across)
							table.insert(e.zones,center-across)
						end
						e.radius=radius
						for _,pos in e.zones do fx:FireAllClients("Warn",pos,radius,duration) end
					else
						fx:FireAllClients("Warn",e.pos,spec.reach,duration)
					end
				else
					e.pos+=e.look*math.min(delta.Magnitude,spec.speed*dt)
				end
			elseif e.state=="Windup" and now>=e.untilTime then
				local landed=dist<=spec.reach
				if e.zones then
					landed=false
					for _,pos in e.zones do
						if horizontal(target.pos-pos).Magnitude<=e.radius then landed=true break end
					end
				end
				if landed and not target.character:FindFirstChildOfClass("ForceField") then
					local amount=stats.damage(spec.damage,1,target.defence,0,1)
					target.hum:TakeDamage(amount)
					fx:FireAllClients("Hit",target.pos,amount,false,"Incoming")
				end
				if e.echo then
					-- Lock a fresh location once. The second strike has its own warning.
					e.echo=false
					e.zones={target.pos}
					e.radius=spec.radius
					e.duration=spec.followWindup
					e.untilTime=now+spec.followWindup
					fx:FireAllClients("Warn",target.pos,e.radius,spec.followWindup)
				else
					local enraged=spec.kind=="sentinel" and e.hp<=spec.health*spec.enrage
					e.duration=spec.recover*(if enraged then spec.restScale else 1)
					e.state,e.untilTime="Recover",now+e.duration
				end
			elseif e.state=="Recover" and now>=e.untilTime then
				e.state="Pursue"
			end
		end
		local bob=if e.state=="Pursue" then math.abs(math.sin(now*6))*0.42 else 0
		local pos=e.pos+Vector3.yAxis*bob
		e.model:PivotTo(CFrame.lookAt(pos,pos+e.look))
		if e.pose then
			local progress=math.clamp(1-(e.untilTime-now)/(e.duration or 1),0,1)
			e.pose(e.state,progress,now)
		end
		if previous~=e.state then
			e.display(e.hp,e.state)
			e.model:SetAttribute("State",e.state)
		end
	end
	return {spawn=function(folder,spec,pos,group)
		local slot={home=pos,spec=spec,group=group}
		spawn(slot,folder)
		return slot
	end,stepOne=step,slots=slots,folder=folder,step=function(targets,now,dt)
		for _,slot in slots do step(slot,targets,now,dt) end
	end}
end
return EnemyService
