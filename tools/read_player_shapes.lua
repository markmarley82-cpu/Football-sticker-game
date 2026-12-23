-- Paste in Studio's command bar with the imported "player-shapes" model selected. Prints src/PlayerShapes.lua's lines with the ids
-- filled in, and says what is missing or the wrong size (every shape should be 1 x 1 x 1).
local Shapes=require(game.ReplicatedStorage.PlayerShapes:Clone()).PARTS
local got,names,lines={},{},{}
for _,top in ipairs(game.Selection:Get()) do
 local all=top:GetDescendants() table.insert(all,top)
 for _,p in ipairs(all) do
  if p:IsA("MeshPart") and Shapes[p.Name] then
   got[p.Name]=p.MeshId
   local m=p.MeshSize
   if math.max(math.abs(m.X-1),math.abs(m.Y-1),math.abs(m.Z-1))>.02 then warn("WRONG SIZE "..p.Name.." "..tostring(m)) end
  end
 end
end
for n in pairs(Shapes) do table.insert(names,n) end table.sort(names)
for _,n in ipairs(names) do
 local m=Shapes[n]
 if not got[n] or got[n]=="" then warn("MISSING "..n) end
 table.insert(lines,string.format(' %s={id="%s",s={%g,%g,%g},c={%g,%g,%g}},',n,got[n] or "",m.s[1],m.s[2],m.s[3],m.c[1],m.c[2],m.c[3]))
end
print("\n"..table.concat(lines,"\n"))
