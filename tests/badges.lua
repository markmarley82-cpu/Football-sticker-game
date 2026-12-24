local D=dofile("FootballData.lua")
local B=dofile("BadgeDesigner.lua")
local old=D.style({home=2,trim=5,badge=6,shape=3})
assert(old.field==0xf03738 and old.rim==0xf0f5fa and old.badge==6 and old.shape==3)
local invalid=D.style({shape=17,edge=-1,plate=1.5,field=0/0,motif=0x1000000,detail="no",badge=math.huge})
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
for shape=1,16 do for logo=1,25 do
 check(D.style({shape=shape,badge=logo,backdrop=1+(logo-1)%16,plate=1+(logo-1)%6,edge=1+(shape-1)%6}),56)
end end
print('PASS 400 shape/logo pairs, 16 presets at three resolutions, old and invalid profiles')
local legacy=B.decode("4,1,2,1,1,12345,345,42,255,2")
assert(D.style(legacy).field==12345 and D.style(legacy).shape==4)
assert(D.style({year=1849,word=13,suffixId=9,lettering=5}).year==1892)
assert(#B.clubs==D.options.word and #B.suffixes==D.options.suffixId)
for i=1,#B.classics do
 local t=B.classic(D.style(),i)
 assert(t.home==1 and t.away==5)
 for _,size in ipairs({44,48,132,224}) do check(t,size) end
end
print("PASS 12 classic designs at four sizes and previous sign format")

-- your own words and the logos from 33 up (24 Dec)
assert(#D.mascots==D.options.badge)
for i=33,#D.mascots do assert(B.marks[i],"mark "..i) for _,n in ipairs({6,12,24,56}) do B.rects(D.style({badge=i,shape=1+i%16}),n) end check(D.style({badge=i,shape=1+i%16}),56) end
assert(D.badgeWords("  The  Lads ")=="The Lads" and not D.badgeWords("a|b") and not D.badgeWords(("x"):rep(17)) and not D.badgeWords("") and not D.badgeWords(5))
local own=D.style({badge=33,badgeText="Spartan Boys FC",shape=3})
assert(own.badgeText=="Spartan Boys FC" and B.decode(B.key(own)).badgeText=="Spartan Boys FC" and B.key(D.style(B.decode(B.key(own))))==B.key(own))
assert(B.initials(own)=="SBF" and B.initials(D.style({badgeText="Wolf"}))=="WOLF")
print("PASS own words and "..(#D.mascots-32).." more logos")
