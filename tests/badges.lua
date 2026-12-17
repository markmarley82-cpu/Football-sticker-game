local D=dofile("FootballData.lua")
local B=dofile("BadgeDesigner.lua")
local old=D.style({home=2,trim=5,badge=6,shape=3})
assert(old.field==0xf03738 and old.rim==0xf0f5fa and old.badge==6 and old.shape==3)
local invalid=D.style({shape=13,edge=-1,plate=1.5,field=0/0,motif=0x1000000,detail="no",badge=math.huge})
assert(B.key(invalid)==B.key(D.style()))
assert(D.style({field=0}).field==0)
assert(#B.shapes==D.options.shape and #B.fields==D.options.backdrop and #B.edges==D.options.edge and #B.plates==D.options.plate)
local function check(t,n)
 assert(B.key(t)==B.key(D.style(B.decode(B.key(t)))))
 local rects=B.rects(t,n)
 assert(#rects>3)
 local seen={}
 for _,r in ipairs(rects) do
  assert(r[1]>=0 and r[3]<=n and r[1]<r[3] and r[2]>=0 and r[4]<=n and r[2]<r[4])
  assert(r[5]>=0 and r[5]<=0xFFFFFF)
  for y=r[2],r[4]-1 do for x=r[1],r[3]-1 do
   assert(not seen[y*n+x])
   seen[y*n+x]=r[5]
  end end
 end
 assert(seen[n*n/2+n/2])
end
for i=1,16 do
 local t=B.preset(D.style(),i)
 assert(t.home==1 and t.away==5 and t.badge==i)
 for _,n in ipairs({28,48,56}) do check(t,n) end
end
for shape=1,12 do for logo=1,17 do
 check(D.style({shape=shape,badge=logo,backdrop=1+(logo-1)%16,plate=1+(logo-1)%6,edge=1+(shape-1)%6}),56)
end end
print('PASS 204 shape/logo pairs, 16 presets at three resolutions, old and invalid profiles')
