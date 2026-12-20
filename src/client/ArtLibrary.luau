-- One owner per local run. Templates are immutable and cloned per streamed anchor.
local service=game:GetService("AssetService")
local studio=game:GetService("RunService"):IsStudio()
local api={}
local generation=0
local busy=false
local current
local counters={created=0,live=0,peak=0,baked=0,native=0,failed=0,retained=0}
-- Keep a bounded working set of immutable content for rapid retries.
-- No Instance, connection or EditableObject may be held by this cache.
local cache={}
local count=0
local serial=0
local function report()
	if studio then
		for k,v in counters do script:SetAttribute(k,v) end
		script:SetAttribute("cached",count)
		script:SetAttribute("active",current~=nil)
		script:SetAttribute("connections",if current then #current.connections else 0)
	end
end
local function cachePut(key,content)
	if not current or not content or content.SourceType~=Enum.ContentSourceType.Opaque then return end
	if count>=24 then table.clear(cache) count=0 end
	if not cache[key] then count+=1 end
	cache[key]=content
end
local function release(edit)
	if edit then edit:Destroy() counters.live-=1 end
end
local function track(edit)
	assert(edit,"editable allocation unavailable")
	counters.created+=1
	counters.live+=1
	counters.peak=math.max(counters.peak,counters.live)
	return edit
end
local function bake(edit)
	local ok,status,content=pcall(service.CreateDataModelContentAsync,service,Content.fromObject(edit))
	if ok and status==Enum.CreateContentResult.Success and content and content.SourceType==Enum.ContentSourceType.Opaque then
		counters.baked+=1
		return content
	end
end
local function native(group,key)
	local templates=script.Parent:FindFirstChild("NativeArt")
	local kit=templates and templates:FindFirstChild(group)
	local m=kit and kit:FindFirstChild(key)
	if m and m:IsA("MeshPart") and m.MeshContent.SourceType==Enum.ContentSourceType.Uri and m.MeshId~="" then
		counters.native+=1
		return m:Clone()
	end
end
local function close(s)
	if not s or s.closed then return end
	s.closed=true
	for _,c in s.connections do c:Disconnect() end
	for _,a in s.objects do a:Destroy() end
	for _,e in s.retained do release(e) counters.retained-=1 end
	if s.restoreSky then s.restoreSky() end
	table.clear(s.retained)
	table.clear(s.objects)
	table.clear(s.connections)
	if current==s then
		current=nil
		serial+=1
		local ticket=serial
		task.delay(15,function()
			if ticket==serial and not current then table.clear(cache) count=0 report() end
		end)
	end
	report()
end
function api.stop()
	generation+=1
	close(current)
end
function api.inspect()
	if studio then
		local c=table.clone(counters)
		c.active=current~=nil
		c.connections=if current then #current.connections else 0
		return c
	end
end
local methods={}
function methods:alive()
	return not self.closed and self.folder.Parent~=nil
end
function methods:connect(signal,fn)
	if self:alive() then
		local c=signal:Connect(fn)
		table.insert(self.connections,c)
		return c
	end
end
function methods:own(obj)
	if not self:alive() then obj:Destroy() error("run ended") end
	table.insert(self.objects,obj)
	return obj
end
function methods:asset(group,key,build,options)
	-- Serialize creation. A rejected item cannot suppress later assets.
	local edit,part
	local ok,err=pcall(function()
		part=native(group,key)
		if not part then
			local token=group.."/"..key
			local data=cache[token]
			if not data then
				edit=track(service:CreateEditableMesh())
				build(edit)
				data=bake(edit)
				cachePut(token,data)
			end
			if data then
				part=service:CreateMeshPartAsync(data,options or {CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Automatic})
			else
				-- Compatibility path for unavailable or exhausted opaque storage.
				local success,fixed=pcall(function()
					return service:CreateEditableMeshAsync(Content.fromObject(edit),{FixedSize=true})
				end)
				if success and fixed then track(fixed) release(edit) edit=fixed end
				part=service:CreateMeshPartAsync(Content.fromObject(edit))
				if self:alive() then
					table.insert(self.retained,edit)
					counters.retained+=1
					edit=nil
				end
			end
		end
		part.Name=key
		part.CanTouch,part.CanCollide,part.CanQuery,part.Anchored=false,false,false,true
		pcall(function() part.DoubleSided=true end)
		self:own(part)
	end)
	release(edit)
	if ok then return part end
	if part then part:Destroy() end
	if self:alive() then counters.failed+=1 warn("Art unavailable",key,err) end
end
function methods:image(name,size,paint)
	local key="image/"..name
	if cache[key] then return cache[key] end
	local edit,content
	local ok,err=pcall(function()
		edit=track(service:CreateEditableImage({Size=size}))
		paint(edit)
		content=bake(edit)
		cachePut(key,content)
		if not content and self:alive() then
			content=Content.fromObject(edit)
			table.insert(self.retained,edit)
			counters.retained+=1
			edit=nil
		end
	end)
	release(edit)
	if not ok and self:alive() then counters.failed+=1 warn("Art texture unavailable",err) end
	return content
end
function api.start(folder,renderer,wood)
	api.stop()
	local id=generation
	while busy and id==generation do task.wait() end
	if id~=generation or not folder.Parent then return end
	local s=setmetatable({folder=folder,connections={},objects={},retained={}},{__index=methods})
	current=s
	s:connect(folder.AncestryChanged,function() if not folder.Parent then close(s) end end)
	busy=true
	for _,render in {renderer,wood} do
		if not s:alive() then break end
		local ok,err=pcall(render,folder,s)
		if not ok and s:alive() then warn("Arena presentation",err) counters.failed+=1 end
	end
	busy=false
	report()
	if studio and s:alive() then folder:SetAttribute("KitReady",true) end
end
return api
