-- Studio Edit only. Compare imported geometry in anchor space with the original Blender kits.
local client=game.StarterPlayer.StarterPlayerScripts.DungeonClient:Clone()
local api=require(client.ArtLibrary)
local v=Vector3.new
local points={}
local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
local function decode(s,i)
	return (64*(alphabet:find(s:sub(i,i),1,true)-1)+alphabet:find(s:sub(i+1,i+1),1,true)-2049)/80
end
for _,src in {client.ForestArt.Source,client.RuinsArt.Source} do
	for name,coords in src:gmatch('{"(%w+)","%x+","([^"]+)"') do
		local list={}
		for i=1,#coords,6 do table.insert(list,v(decode(coords,i),decode(coords,i+2),decode(coords,i+4))) end
		points[name]=list
	end
end
points.Twistwood={}
for x,y,z in client.Twistwood.Source:match("points={(.-)}"):gmatch("(%-?%d+),(%-?%d+),(%-?%d+)") do
	table.insert(points.Twistwood,v(tonumber(x),tonumber(y),tonumber(z))/100)
end
local stage=Instance.new("Folder",game.ServerStorage)
local result={}
local function check(_,scope)
	for _,group in client.NativeArt:GetChildren() do
		for _,template in group:GetChildren() do
			local key=template.Name
			local part=scope:asset(group.Name,key,function() error("missing native mesh") end)
			scope:align(part,CFrame.identity)
			local mesh=game.AssetService:CreateEditableMeshAsync(part.MeshContent,{FixedSize=true})
			local vertices={}
			for _,id in mesh:GetVertices() do table.insert(vertices,part.CFrame*mesh:GetPosition(id)) end
			mesh:Destroy()
			local max=0
			assert(#points[key]>0)
			for _,p in points[key] do
				local d=math.huge
				for _,q in vertices do d=math.min(d,(p-q).Magnitude) if d<.001 then break end end
				max=math.max(max,d)
			end
			table.insert(result,{key,math.ceil(max*1000)/1000})
		end
	end
end
api.start(stage,check,function() end)
api.stop()
stage:Destroy()
client:Destroy()
local info=game.HttpService:JSONEncode(result)
assert(#result==17,info)
for _,item in result do assert(item[2]<.035,info) end
return info
