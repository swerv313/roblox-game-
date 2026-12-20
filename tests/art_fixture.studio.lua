local f=Instance.new("Folder",p.Tests30) f.Name=area
for _,a in folder:GetChildren() do
	if a:IsA("BasePart") and not a:IsA("MeshPart") then
		local b=a:Clone()
		b:ClearAllChildren()
		b.LocalTransparencyModifier=0
		b:SetAttribute("ArtPlaced",nil)
		b.Parent=f
	end
end
