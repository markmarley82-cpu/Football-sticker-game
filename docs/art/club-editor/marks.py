from pathlib import Path
from PIL import Image,ImageDraw,ImageFont,ImageChops
import subprocess,io,json
D={}
L=('ink','main','accent','highlight')
C={'ink':'#12172d','main':'#ef9343','accent':'#fbce51','highlight':'#fff1d9'}
def p(d,f='main',s=None,w=4):
 return (f,s,d,w)
def O(d,f='main',w=5):return p(d,f,'ink',w)
def P(d,f):return p(d,f,None,0)
def el(x,y,a,b,f,s=None,w=4):
 return p(f'M{x-a} {y}a{a} {b} 0 1 0 {2*a} 0a{a} {b} 0 1 0 -{2*a} 0Z',f,s,w)
def line(d,c='ink',w=4):return p(d,None,c,w)
def set(i,name,*E):D[i]=(name,E)
# Bold silhouettes and two-step facets; the emblem ink is independent of its editable colours.
set(1,'Fox',O('M13 53 16 16 43 31 63 26 85 31 112 16 116 53 103 81 77 108H52L24 81Z'),
 P('M17 51 38 36 29 60 51 65 64 92 76 65 99 61 91 36 111 50 101 79 76 105H53L26 79Z','accent'),
 P('M27 70 55 71 64 89 73 71 101 70 77 105H51Z','highlight'),
 P('M33 52 53 59 49 66 38 64Z M95 52 75 59 79 66 90 64Z M54 86 74 86 64 96Z','ink'),
 P('M18 21 37 35 23 46Z M109 21 91 35 105 46Z','ink'))
set(2,'Owl',O('M22 25 37 31Q64 19 91 31L107 23 104 48Q112 59 106 83L94 106H33L21 83Q16 62 24 48Z'),
 P('M21 58Q38 34 63 48Q91 34 108 58L101 83 91 100H37L26 85Z','accent'),
 el(44,66,17,17,'highlight','ink',4),el(84,66,17,17,'highlight','ink',4),el(46,66,6,8,'ink'),el(82,66,6,8,'ink'),O('M55 78H74L64 94Z'),
 line('M41 93l6 8 5-6m24 0 5 6 6-8','ink',3))
set(3,'Bee',O('M51 59Q20 21 9 49Q-1 74 40 78L78 78Q124 74 118 47Q108 22 77 56Z','highlight'),
 O('M39 58Q48 38 64 39Q83 39 92 59L92 80Q86 99 66 110Q42 102 37 82Z','accent'),
 P('M38 65Q62 76 92 64V75Q63 86 37 77Z M41 88Q62 98 87 86L80 96Q64 104 46 96Z','ink'),
 line('M53 47 46 31m29 16 7-16','ink',5),el(45,29,6,6,'main','ink',3),el(83,29,6,6,'main','ink',3))
set(4,'Ram',O('M39 59Q9 66 12 33Q14 8 38 21Q48 26 47 36L80 36Q84 12 103 19Q126 21 116 47Q110 66 91 59L87 92 64 107 41 94Z','accent'),
 O('M38 57Q55 40 65 42Q78 43 91 57L85 87Q80 101 64 109Q48 101 43 87Z'),
 P('M48 84Q64 74 80 84L74 101 64 106 54 101Z','highlight'),line('M20 36q2-13 13-7t2 18m73-11q-2-13-13-7t-2 18','ink',4),
 P('M47 65l12 4-4 6-7-2ZM80 65l-12 4 4 6 7-2ZM57 87h14l-7 8Z','ink'))
set(5,'Cat',O('M14 65 18 19 46 35 64 31 82 35 110 19 114 65Q111 96 64 109Q17 96 14 65Z'),
 P('M20 24 40 40 23 47Z M109 24 88 40 105 47Z M22 69 43 58 52 67 40 80Z M106 69 85 58 76 67 88 80Z','accent'),
 P('M40 83Q52 72 64 80Q76 72 88 83Q84 98 64 105Q44 98 40 83Z','highlight'),
 el(45,64,5,8,'ink'),el(83,64,5,8,'ink'),P('M55 80H73L64 88Z','ink'),line('M64 87q-7 10-15 4m15-4q7 10 15 4M23 79l16 3m-13 8 14-2m65-9-16 3m13 8-14-2'))
set(6,'Bat',O('M64 88Q42 103 24 97Q32 84 19 77L7 68 11 40Q27 54 45 53L51 32 64 44 77 32 83 53Q101 54 117 40L121 68 109 77Q96 84 104 97Q86 103 64 88Z'),
 P('M15 48Q28 62 50 56L48 69 31 72 14 63Z M113 48Q100 62 78 56L80 69 97 72 114 63Z','accent'),
 P('M51 56 61 61 54 66Z M77 56 67 61 74 66Z','highlight'),line('M57 75q7 6 14 0'))
set(7,'Football',el(64,64,48,48,'highlight','ink',6),O('M65 40 83 52 77 74H52L45 52Z'),
 P('M32 30l14 1-1 20-19 10-9-7 7-17Z M96 30l-14 1 1 20 19 10 9-7-7-17Z M61 77l-13 13 7 21 17 1 8-21-12-14Z','ink'),
 line('M27 62l9 19 14 8m51-27-9 19-12 10m-35-59 20-7 17 6','ink',4),
 P('M27 73Q33 91 49 98L46 104Q30 98 23 84Z','accent'))
set(8,'Rocket',O('M33 80 13 93 17 66 38 55 52 36Q72 17 109 16Q108 55 90 73L71 88 62 108 36 113 46 94Z','highlight'),
 O('M15 111 17 92 35 83 46 96 37 113Z','accent'),P('M32 111 42 94 30 97Z','highlight'),
 P('M74 28 109 16 101 52 89 46Z','main'),O('M23 71 40 61 49 70 36 88 16 94Z','accent'),
 el(75,52,12,12,'accent','ink',5),el(73,49,4,4,'highlight'),
 O('M53 83 65 76 76 85 63 108 39 112Z','main'))
set(9,'Star',O('M64 12 79 43 115 47 90 73 96 109 64 93 32 109 38 73 13 47 49 43Z','accent'),
 P('M64 22 64 66 51 46Z M106 51 64 66 85 75Z M64 88 64 66 37 101Z','highlight'),
 P('M64 66 108 51 84 75 89 101 64 88Z','main'))
set(10,'Cup',O('M22 22H106V44Q105 65 84 74L73 85V99H94V110H34V99H55V85L44 75Q23 66 22 46Z','accent'),
 O('M22 29H10V48Q13 65 33 68L29 53Q17 51 17 38H25ZM106 29H118V48Q115 65 95 68L99 53Q111 51 111 38H103Z'),
 P('M34 31H44V51Q46 60 54 64L51 71Q34 64 34 47Z','highlight'),
 P('M84 33H99V47Q99 67 76 77V101H65V79Q82 68 84 52Z','main'),
 line('M36 101H90','ink',3))
set(11,'Anchor',el(64,25,13,13,'highlight','ink',5),el(64,25,5,5,'ink'),
 O('M54 39H74V49H91V60H74V94Q87 91 96 75L112 66 113 91 102 88Q88 108 64 116Q40 108 26 88L15 91 16 66 33 75Q41 91 54 94V60H37V49H54Z'),
 P('M62 44H70V99Q81 99 99 82L92 100 64 111 39 99 31 84Q44 96 62 100Z','accent'))
set(12,'Paw',O('M32 89Q35 74 48 65Q64 53 80 65Q94 75 97 90Q97 108 78 105L64 100 51 105Q32 109 32 89Z'),
 el(25,48,11,15,'accent','ink',5),el(49,34,11,17,'main','ink',5),el(79,34,11,17,'main','ink',5),el(103,48,11,15,'accent','ink',5),
 P('M48 84Q63 72 78 83Q72 81 60 91Q53 96 47 91Z','highlight'))
set(13,'Bolt',O('M68 12H103L81 50H108L34 116 46 72H20Z','accent'),
 P('M72 19H91L65 61H87L46 100 59 66H31Z','highlight'),
 P('M47 107 99 55H81L61 75Z','main'))
set(14,'Skull',O('M17 59Q17 21 64 17Q111 21 111 59Q108 80 91 86L88 108H40L37 86Q20 80 17 59Z','main'), P('M31 46Q37 29 54 26L50 33Q39 36 34 48Z','highlight'),
 P('M22 61Q28 72 42 74L48 96H82L88 75Q97 73 107 61Q103 82 89 84L85 105H43L39 84Q25 82 22 61Z','accent'),
 O('M30 52Q36 42 49 48L56 61 44 72 32 65Z','ink'),O('M98 52Q92 42 79 48L72 61 84 72 96 65Z','ink'),
 P('M64 65 56 80H72Z','ink'),line('M52 91v15m12-15v15m12-15v15','ink',4))
set(15,'Flame',O('M63 11Q89 32 86 58Q97 50 100 42Q122 73 97 101Q83 115 64 114Q29 109 21 84Q12 59 37 34Q38 53 47 60Q47 33 63 11Z'),
 P('M67 31Q81 51 75 67Q90 60 95 58Q105 76 90 97Q81 108 65 108Q40 104 34 87Q29 74 41 65Q45 80 55 80Q49 54 67 31Z','accent'),
 P('M66 67Q79 84 71 92Q81 86 84 86Q86 104 66 107Q51 104 50 91Q57 94 61 91Z','highlight'))
set(16,'Duck',O('M12 62Q27 59 39 72L47 67Q44 52 51 38Q60 19 80 21Q100 23 104 45L118 50 116 62 94 68Q87 84 95 88Q79 110 46 110Q18 110 12 83Z','accent'),
 O('M92 46 117 47 123 56 116 66 92 64Z','main'),el(82,43,5,6,'ink'),el(83,41,2,2,'highlight'),
 P('M30 81Q48 69 77 79Q71 98 45 101Q31 96 30 81Z','main'),P('M56 40q6-13 20-13-4 3-5 11Z','highlight'))
set(17,'None')
set(18,'Ship',O('M12 83H116L100 106H30Z'),
 O('M61 18H91L81 31H61Z','accent'),line('M61 17V84','ink',5),
 O('M56 31 24 73H56Z','highlight'),O('M67 37Q90 44 103 75H67Z','accent'),
 P('M22 89H109L103 97H25Z','accent'),line('M17 113q8-7 16 0t16 0 16 0 16 0 16 0 16 0','ink',4))
set(19,'Castle',O('M15 33H25V43H35V33H45V64H52V19H60V29H68V19H78V64H85V33H95V43H104V33H114V108H15Z','accent'),
 P('M21 59H44V99H21Z M86 58H110V101H86Z','main'),
 O('M49 105V87Q64 67 79 87V105Z','ink'),P('M27 73H33V84H27Z M95 73H101V84H95Z M61 41H67V54H61Z','ink'),
 line('M20 65H43m45 0h21M21 92h21m46 0h19M54 65h20'))
set(20,'Hammers',O('M30 17 62 37 54 54 45 50 103 105 92 117 34 59 22 65 11 55Z','accent'),
 O('M98 17 66 37 74 54 83 50 25 105 36 117 94 59 106 65 117 55Z'),
 P('M31 24 52 37 47 43 25 32Z M98 24 77 37 83 43 105 32Z','highlight'),
 P('M39 92 72 59 79 65 46 98Z','accent'))
set(21,'Wings',O('M62 64Q46 47 20 37L7 24Q9 56 33 72L18 72Q34 93 56 96Z','accent'),
 O('M66 64Q82 47 108 37L121 24Q119 56 95 72L110 72Q94 93 72 96Z','accent'),
 line('M19 44Q48 58 58 75M109 44Q80 58 70 75'),el(64,75,25,25,'highlight','ink',5),
 O('M64 58 79 69 73 85H55L49 69Z'),line('M64 54v6m23 18-11-4m-24 1-11 4m14 18 4-13m10 0 5 13','ink',3))
set(22,'Oak',O('M42 109 49 81Q35 91 25 80Q9 72 18 55Q8 42 24 32Q24 18 42 21Q49 10 64 13Q80 10 89 22Q107 20 108 34Q122 42 111 55Q121 69 104 80Q92 90 79 81L84 109Z'),
 P('M36 30Q48 19 64 22Q61 31 45 38Q35 44 27 54Q21 40 36 30Z','highlight'),
 O('M46 110 53 86 38 70 43 62 58 75 60 44H68L72 75 89 63 94 71 76 86 82 110Z','accent'))
set(23,'Bridge',O('M12 46 31 36 47 40 63 31 84 39 100 36 116 46V92H103V74Q88 57 75 74V92H53V74Q38 57 25 74V92H12Z'),
 P('M18 49 33 41 47 46 64 37 83 45 99 41 110 49V55H18Z','highlight'),line('M14 59H114 M39 42v14m25-18v16m29-11v12','ink',4),
 line('M16 100q8-7 16 0t16 0 16 0 16 0 16 0 16 0M16 112q8-7 16 0t16 0 16 0 16 0 16 0 16 0','accent',5))
set(24,'Peaks',O('M9 101 39 52 49 63 73 20 119 101Z'),
 O('M49 63 73 20 102 68 83 58 74 70 62 54Z','highlight'),
 P('M17 98 37 65 47 75 41 87 49 99Z M69 98 82 74 106 98Z','accent'),
 el(34,33,12,12,'accent','ink',4))
set(25,'Rose',O('M64 19Q79 9 87 27Q111 26 106 49Q126 65 107 80Q109 103 86 101Q72 119 59 104Q37 114 29 93Q9 92 16 71Q3 52 24 43Q25 23 47 29Q52 18 64 19Z'),
 O('M64 37Q79 28 86 46Q102 51 94 67Q96 84 78 88Q65 99 53 88Q36 89 32 72Q23 58 44 48Q50 35 64 37Z','accent'),
 O('M64 51 78 61 74 76H56L50 61Z','main'),el(64,65,5,5,'highlight'),
 P('M29 42 44 34 51 44 39 52Z M88 38l10 10-10 6-8-7Z M83 94l-13 9-8-9 8-6Z','highlight'))
set(26,'Lion',O('M64 12 77 21 98 18 100 32 115 39 108 50 119 66 108 75 111 92 96 95 87 111 70 108 64 118 52 108 35 111 27 96 13 92 18 76 8 66 20 51 13 39 29 33 31 17 50 21Z','accent'),
 O('M35 52Q31 37 45 35L55 42H76L85 35Q98 37 93 54L92 83Q85 99 64 105Q43 99 36 83Z'),
 P('M39 76Q50 69 64 77Q78 69 89 76Q84 92 64 99Q44 92 39 76Z','highlight'),
 P('M42 57l14 5-4 7-9-2ZM86 57l-14 5 4 7 9-2ZM55 78h18l-9 9Z','ink'),line('M64 86q-4 8-12 5m12-5q4 8 12 5','ink',3))
set(27,'Shark',O('M12 83Q31 64 48 53Q48 32 70 17L73 44Q100 40 118 54Q123 62 113 71L93 93Q70 111 47 91L31 92 17 106Z'),
 P('M33 78Q58 64 76 66Q103 69 116 58L113 69 92 90Q73 106 51 92Z','highlight'),
 P('M43 58 56 46 65 30 64 51 79 49 73 59Z','accent'),
 P('M99 58l12-2-6 7h-7Z','ink'),line('M97 75 Q83 91 67 83M77 60 73 67m-4-8-4 7','ink',4),
 P('M81 82l2 6 6-10Z M74 84l-2 4-4-6Z','ink'))
set(28,'Bull',O('M36 31Q14 34 12 12Q4 41 28 56L17 61 31 74 41 69 43 94Q64 116 85 94L87 69 97 74 111 61 100 56Q124 41 116 12Q114 34 92 31Q65 19 36 31Z'),
 P('M15 24Q19 38 37 39L30 50Q16 42 15 24Z M113 24Q109 38 91 39L98 50Q112 42 113 24Z','highlight'),
 O('M46 79Q65 69 83 79L86 94Q64 111 43 94Z','accent'),
 P('M36 54l23 10-7 5-10-5ZM92 54 69 64l7 5 10-5Z','ink'),el(56,86,4,4,'ink'),el(72,86,4,4,'ink'))
set(29,'Wolf',O('M23 15 48 32 68 29 85 35 107 18 113 53 104 79Q88 96 64 114 37 93 23 79L15 52Z'),
 P('M23 23 40 43 28 48Z M103 27 87 45 104 51Z','accent'),
 P('M19 57 40 68 56 63 64 83 74 64 89 72 110 61 99 79 64 108 30 82Z','highlight'),
 P('M32 56 51 64 44 70 35 65Z M96 56 77 64 84 70 93 65Z M54 83H74L64 95Z','ink'),
 line('M64 95l-8 5m8-5 8 5','ink',3))
set(30,'Crown',O('M22 92 12 34 39 52 64 17 89 52 116 34 106 92Z','accent'),
 P('M25 89 20 47 39 60 64 29 65 89Z','highlight'),
 P('M66 89V31L89 60 108 46 102 89Z','main'),
 O('M22 91H106V107H22Z','accent'),O('M64 66 73 76 64 86 55 76Z','main',3),
 el(12,34,7,7,'accent','ink',4),el(64,18,8,8,'accent','ink',4),el(116,34,7,7,'accent','ink',4))
set(31,'Shield Ball',O('M17 69 54 31H74L111 69 98 104H30Z'),
 P('M27 74 64 101 102 74 92 98H36Z','accent'),
 el(64,63,35,35,'highlight','ink',5),O('M64 47 79 57 74 75H54L49 57Z'),
 P('M39 38l12 4-2 15-16 1 1-11Z M89 38l-12 4 2 15 16 1-1-11Z M57 89h14l-7-13Z','ink'))
set(32,'Magpie',O('M10 102 39 67 43 62Q42 43 55 30Q75 13 96 33L119 40 108 52 95 54Q89 77 65 85L46 88 33 107Z','main'),
 P('M62 35Q76 24 93 34L87 54Q80 66 60 64L48 57 53 44Z','highlight'),
 O('M92 34 119 40 111 52 92 51Z','accent',4),el(85,41,5,5,'ink'),
 P('M30 87 64 58 78 65Q62 84 46 86L31 101 16 102Z','accent'),line('M32 90 58 75','ink',3))

assert sorted(D)==list(range(1,33))
def atom(z,ch=None):
 f,s,d,w=z
 fill='none' if f is None else C[f] if ch is None else ('#ffffff' if f==ch else '#000000')
 st='none' if s is None else C[s] if ch is None else ('#ffffff' if s==ch else '#000000')
 return f'<path d="{d}" fill="{fill}" stroke="{st}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'
def svg(w,h,content):
 return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{content}</svg>'
o=Path('out');o.mkdir(exist_ok=True)
# One SVG per colour plane pair. Paint is white, alpha is the shape. UVs are integer.
for file,plane in [('emblems-a',('ink','main')),('emblems-b',('accent','highlight'))]:
 s=[]
 for j,c in enumerate(plane):
  for i,(name,parts) in D.items():
   n=j*32+i-1;x=n%8*128;y=n//8*128
   s.append(f'<g id="{c}-{i}" transform="translate({x+5} {y+5}) scale(.921875)">'+''.join(atom(z,c) for z in parts)+'</g>')
 f=o/(file+'.svg');f.write_text(svg(1024,1024,''.join(s)))
 subprocess.run(['inkscape',str(f),'--export-type=png','--export-filename='+str(o/(file+'.png'))],check=True,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
 g=Image.open(o/(file+'.png')).convert('RGBA');assert g.size==(1024,1024)
 a=Image.new('RGBA',g.size,(255,255,255,255)); a.putalpha(ImageChops.multiply(g.getchannel('R'),g.getchannel('A')))
 for z in range(64):
  x,y=z%8*128,z//8*128;tile=a.crop((x,y,x+128,y+128));bb=tile.getchannel('A').getbbox()
  if z%32==16:assert bb is None
  if bb:assert min(bb[:2])>=3 and max(bb[2:])<=125,(file,z,bb)
 a.save(o/(file+'.png'),optimize=True)
(o/'emblem-map.json').write_text(json.dumps({i:n for i,(n,_) in D.items()},indent=2)+'\n')
