from pathlib import Path
import xml.etree.ElementTree as E
r=E.Element('roblox',version='4')
for t in ['null','nil']:E.SubElement(r,'External').text=t
def item(parent,kind,name=None):
 obj=E.SubElement(parent,'Item',{'class':kind,'referent':'RBX'+str(len(list(r.iter('Item'))))})
 pr=E.SubElement(obj,'Properties')
 E.SubElement(pr,'string',name='Name').text=name or kind
 return obj
w=item(r,'Workspace')
floor=item(w,'Part','Ground').find('Properties')
E.SubElement(floor,'bool',name='Anchored').text='true'
E.SubElement(floor,'Color3uint8',name='Color3uint8').text=str(0xff578645)
for kind,n,values in [('Vector3','size',dict(X=680,Y=1,Z=450)),('CoordinateFrame','CFrame',dict(X=0,Y=-.5,Z=0,R00=1,R01=0,R02=0,R10=0,R11=1,R12=0,R20=0,R21=0,R22=1))]:
 el=E.SubElement(floor,kind,name=n)
 for k,v in values.items():E.SubElement(el,k).text=str(v)
item(r,'Lighting')
def add(parent,name,kind='ModuleScript'):
 E.SubElement(item(parent,kind,name).find('Properties'),'ProtectedString',name='Source').text=Path('src/'+name+'.lua').read_text()
rs=item(r,'ReplicatedStorage')
for n in ['FootballData','MatchDay','ClubCrests','CardPlayer','BadgeDesigner']:add(rs,n)
ss=item(r,'ServerScriptService')
for n in ['MatchEngine','Season','StadiumBuilder']:add(ss,n)
add(ss,'StickerServer','Script')
add(item(item(r,'StarterPlayer'),'StarterPlayerScripts'),'StickerBook','LocalScript')
f='FCG-League.rbxlx'
E.ElementTree(r).write(f,encoding='utf-8')
scripts={j.find('Properties/string').text:j.find('Properties/ProtectedString').text for j in E.parse(f).iter('Item') if j.find('Properties/ProtectedString') is not None}
assert scripts=={p.stem:p.read_text() for p in Path('src').glob('*.lua')}
print('Verified:',list(scripts))
