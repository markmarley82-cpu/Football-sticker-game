-- Goal celebrations: GPT's 36 moves (assets/ui/goal-celebrations/manifest.json).
-- Each move has four key poses; angles in degrees (X, Y, Z) in CardPlayer's joint space:
-- root (pelvis), arms {left,right}, legs {left,right}, elbows and knees (bend), lift
-- (studs off the ground, a framing cue) and seconds (when that pose is reached).
-- image/locked are Roblox picture ids, filled in once the cards are uploaded (0 = none yet).
-- Looks only: a celebration never changes a match.
local C = {}
C.HEADER_IMAGE = 119489306979031
C.MOVES = {
	{key="knee-slide",name="KNEE SLIDE",image=80419382211481,poses={
		{root={12,0,0},arms={{-35,0,-20},{39,0,17}},legs={{-35,0,-2},{33,0,2}},elbows={-18,-18},knees={0,0},lift=0.1,t=0,name="Run in"},
		{root={-29,0,0},arms={{-90,0,-42},{-80,0,39}},legs={{81,0,-6},{76,0,6}},elbows={-18,-18},knees={52,54},lift=0.04,t=0.22,name="Drop"},
		{root={-28,0,0},arms={{15,0,-79},{15,0,79}},legs={{103,0,-7},{99,0,7}},elbows={-18,-18},knees={19,21},lift=0,t=0.47,name="Slide"},
		{root={-8,0,0},arms={{-18,0,-21},{-20,0,20}},legs={{-22,0,-8},{23,0,10}},elbows={-18,-18},knees={0,0},lift=0.02,t=0.86,name="Stand"}}},
	{key="backflip",name="BACKFLIP",image=82447963877078,poses={
		{root={20,0,0},arms={{42,0,-13},{42,0,13}},legs={{-35,0,-2},{-35,0,2}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Load"},
		{root={-42,0,0},arms={{-164,0,-17},{-160,0,17}},legs={{19,0,-2},{20,0,2}},elbows={-18,-18},knees={0,0},lift=0.72,t=0.24,name="Lift"},
		{root={-197,0,0},arms={{-72,0,-19},{-72,0,19}},legs={{-73,0,-6},{-69,0,6}},elbows={-18,-18},knees={53,55},lift=1.05,t=0.49,name="Inverted"},
		{root={-345,0,0},arms={{-61,0,-26},{-61,0,26}},legs={{-25,0,-4},{-29,0,4}},elbows={-18,-18},knees={0,0},lift=0.02,t=0.81,name="Land"}}},
	{key="aeroplane",name="AEROPLANE ARMS",image=72323171316623,poses={
		{root={9,0,0},arms={{-24,0,-22},{23,0,18}},legs={{-25,0,-3},{24,0,2}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Gather"},
		{root={19,0,0},arms={{0,0,-79},{0,0,79}},legs={{-42,0,-4},{47,0,7}},elbows={-18,-18},knees={0,0},lift=0.12,t=0.24,name="Spread"},
		{root={22,0,20},arms={{-5,0,-96},{3,0,87}},legs={{42,0,-5},{-47,0,7}},elbows={-18,-18},knees={0,0},lift=0.13,t=0.48,name="Bank"},
		{root={14,0,-12},arms={{1,0,-91},{0,0,91}},legs={{-28,0,-3},{34,0,3}},elbows={-18,-18},knees={0,0},lift=0.12,t=0.77,name="Glide"}}},
	{key="robot-dance",name="ROBOT DANCE",image=95447904638790,poses={
		{root={0,0,0},arms={{-10,0,-9},{-12,0,7}},legs={{0,0,-7},{1,0,8}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Square up"},
		{root={0,21,0},arms={{-90,0,-16},{0,0,72}},legs={{-11,0,-9},{2,0,3}},elbows={-18,-18},knees={0,0},lift=0,t=0.19,name="Lock left"},
		{root={0,-23,-8},arms={{0,0,-88},{-91,0,12}},legs={{9,0,-13},{-11,0,8}},elbows={-18,-18},knees={0,0},lift=0,t=0.38,name="Switch"},
		{root={6,0,0},arms={{-26,0,-22},{-26,0,21}},legs={{4,0,-7},{4,0,7}},elbows={-18,-18},knees={0,0},lift=0,t=0.71,name="Power down"}}},
	{key="belly-flop",name="BELLY FLOP",image=85394471282183,poses={
		{root={18,0,0},arms={{70,0,-19},{70,0,19}},legs={{-30,0,-4},{41,0,4}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Wind up"},
		{root={65,0,0},arms={{-145,0,-21},{-145,0,21}},legs={{23,0,-10},{31,0,10}},elbows={-18,-18},knees={0,0},lift=0.63,t=0.29,name="Dive"},
		{root={88,0,0},arms={{-157,0,-17},{-157,0,17}},legs={{5,0,-11},{12,0,13}},elbows={-18,-18},knees={0,0},lift=0.03,t=0.55,name="Flop"},
		{root={27,0,0},arms={{-79,0,-22},{-65,0,21}},legs={{-18,0,-8},{31,0,5}},elbows={-18,-18},knees={0,0},lift=0,t=0.86,name="Recover"}}},
	{key="cup-your-ear",name="CUP YOUR EAR",image=104934878999539,poses={
		{root={4,0,0},arms={{-18,0,-19},{-35,0,21}},legs={{-22,0,-3},{20,0,3}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Turn"},
		{root={-5,18,-5},arms={{-63,0,-19},{-12,0,23}},legs={{-8,0,-7},{12,0,9}},elbows={-75,-12},knees={0,0},lift=0,t=0.21,name="Raise"},
		{root={0,6,-9},arms={{-125,8,9},{-1,0,27}},legs={{0,0,-12},{4,0,7}},elbows={-39,-12},knees={0,0},lift=0,t=0.43,name="Listen"},
		{root={0,-12,-5},arms={{-65,0,-22},{-5,0,24}},legs={{-12,0,-7},{18,0,6}},elbows={-18,-18},knees={0,0},lift=0,t=0.89,name="Release"}}},
	{key="fist-pump",name="FIST PUMP",image=126203292189219,poses={
		{root={0,0,0},arms={{-28,0,-12},{8,0,13}},legs={{-13,0,-5},{17,0,6}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Plant"},
		{root={6,12,-14},arms={{-47,0,-18},{6,0,14}},legs={{0,0,0},{0,0,0}},elbows={-94,-28},knees={0,0},lift=0,t=0.2,name="Wind up"},
		{root={-9,-9,12},arms={{-157,0,-26},{19,0,25}},legs={{-25,0,-9},{22,0,8}},elbows={-15,-18},knees={0,0},lift=0.2,t=0.43,name="Punch up"},
		{root={0,0,0},arms={{-42,0,-14},{3,0,18}},legs={{0,0,0},{0,0,0}},elbows={-55,-15},knees={0,0},lift=0,t=0.77,name="Settle"}}},
	{key="take-a-bow",name="TAKE A BOW",image=135345192347907,poses={
		{root={0,0,0},arms={{-18,0,-20},{-23,0,23}},legs={{0,0,0},{0,0,0}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Face crowd"},
		{root={19,6,3},arms={{-62,20,-10},{13,0,7}},legs={{0,0,0},{0,0,0}},elbows={-53,-14},knees={0,0},lift=0,t=0.21,name="Fold in"},
		{root={51,3,0},arms={{-73,16,-14},{20,0,18}},legs={{0,0,-5},{0,0,5}},elbows={-50,-24},knees={0,0},lift=0,t=0.51,name="Bow"},
		{root={8,0,-2},arms={{-18,0,-33},{-15,0,29}},legs={{0,0,0},{0,0,0}},elbows={-18,-18},knees={0,0},lift=0,t=0.92,name="Rise"}}},
	{key="binoculars",name="BINOCULARS",image=124216406182365,poses={
		{root={0,14,0},arms={{-21,0,-23},{-25,0,22}},legs={{0,0,0},{0,0,0}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Look out"},
		{root={0,0,0},arms={{-58,0,-14},{-62,0,12}},legs={{0,0,0},{0,0,0}},elbows={-52,-51},knees={0,0},lift=0,t=0.22,name="Hands up"},
		{root={4,-6,0},arms={{-121,17,19},{-121,-17,-19}},legs={{0,0,-6},{0,0,7}},elbows={-45,-45},knees={0,0},lift=0,t=0.43,name="Spot the fans"},
		{root={1,3,6},arms={{-120,0,-30},{-21,0,22}},legs={{0,0,0},{0,0,0}},elbows={-20,-17},knees={0,0},lift=0,t=0.95,name="Wave out"}}},
	{key="shrug",name="THE SHRUG",image=102811378814090,poses={
		{root={0,0,0},arms={{-8,0,-12},{8,0,12}},legs={{0,0,0},{0,0,0}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Stand"},
		{root={0,0,0},arms={{-26,0,-46},{-27,0,44}},legs={{0,0,0},{0,0,0}},elbows={-55,-56},knees={0,0},lift=0,t=0.19,name="Elbows out"},
		{root={-5,-2,5},arms={{-25,0,-69},{-25,0,69}},legs={{0,0,-9},{0,0,9}},elbows={-63,-63},knees={0,0},lift=0,t=0.36,name="Who, me?"},
		{root={0,0,0},arms={{-10,0,-17},{-8,0,11}},legs={{0,0,0},{0,0,0}},elbows={-18,-18},knees={0,0},lift=0,t=0.81,name="Drop"}}},
	{key="dab",name="THE DAB",image=125090652943268,poses={
		{root={0,0,0},arms={{-19,0,-19},{17,0,15}},legs={{-17,0,-3},{19,0,7}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Step in"},
		{root={6,-14,-8},arms={{-43,0,-38},{-20,0,22}},legs={{0,0,0},{0,0,0}},elbows={-48,-22},knees={0,0},lift=0,t=0.19,name="Wind"},
		{root={15,-13,-15},arms={{-148,0,-45},{-76,25,1}},legs={{-10,0,-9},{23,0,11}},elbows={-14,-105},knees={0,0},lift=0,t=0.42,name="Dab"},
		{root={4,0,0},arms={{-32,0,-18},{-28,0,24}},legs={{0,0,0},{0,0,0}},elbows={-18,-18},knees={0,0},lift=0,t=0.79,name="Reset"}}},
	{key="star-jump",name="STAR JUMP",image=97854913218120,poses={
		{root={12,0,0},arms={{-23,0,-26},{-22,0,26}},legs={{-30,0,-5},{-27,0,5}},elbows={-18,-18},knees={36,37},lift=0,t=0,name="Load"},
		{root={0,0,0},arms={{-50,0,-58},{-52,0,57}},legs={{-9,0,-11},{-12,0,12}},elbows={-18,-18},knees={0,0},lift=0.42,t=0.23,name="Take off"},
		{root={2,0,-7},arms={{-10,0,-144},{-10,0,144}},legs={{5,0,-39},{5,0,39}},elbows={-4,-4},knees={0,0},lift=0.93,t=0.46,name="Star"},
		{root={13,0,0},arms={{-26,0,-38},{-22,0,38}},legs={{-31,0,-9},{-30,0,9}},elbows={-18,-18},knees={35,35},lift=0,t=0.84,name="Land"}}},
	{key="archer",name="THE ARCHER",image=73147104800435,poses={
		{root={0,15,0},arms={{-19,0,-14},{-18,0,17}},legs={{-11,0,-8},{14,0,8}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Set feet"},
		{root={0,36,0},arms={{-68,0,-43},{-56,10,23}},legs={{0,0,0},{0,0,0}},elbows={-14,-45},knees={0,0},lift=0,t=0.21,name="Raise bow"},
		{root={3,46,-5},arms={{-9,6,-95},{-84,25,28}},legs={{-3,0,-12},{1,0,10}},elbows={-8,-93},knees={0,0},lift=0,t=0.47,name="Draw"},
		{root={1,44,2},arms={{-69,2,-43},{-103,13,77}},legs={{0,0,0},{0,0,0}},elbows={-11,-28},knees={0,0},lift=0,t=0.84,name="Release"}}},
	{key="air-guitar",name="AIR GUITAR",image=78252105910120,poses={
		{root={0,0,0},arms={{-17,0,-17},{-14,0,14}},legs={{0,0,0},{0,0,0}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Find the beat"},
		{root={-4,-11,12},arms={{-32,-20,-20},{-53,11,53}},legs={{0,0,0},{0,0,0}},elbows={-49,-57},knees={0,0},lift=0,t=0.22,name="Grab the neck"},
		{root={-8,-17,20},arms={{-50,-28,-4},{-80,9,67}},legs={{-17,0,-8},{26,0,10}},elbows={-72,-45},knees={28,5},lift=0,t=0.43,name="Strum"},
		{root={-2,-8,5},arms={{-114,5,-25},{-60,3,49}},legs={{0,0,0},{0,0,0}},elbows={-12,-24},knees={0,0},lift=0,t=0.84,name="Finish"}}},
	{key="heart-hands",name="HEART HANDS",image=136304016287331,poses={
		{root={0,0,0},arms={{-20,0,-22},{-22,0,18}},legs={{0,0,0},{0,0,0}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Face stand"},
		{root={0,0,0},arms={{-69,3,10},{-71,-3,-12}},legs={{0,0,0},{0,0,0}},elbows={-52,-55},knees={0,0},lift=0,t=0.22,name="Raise both hands"},
		{root={0,0,0},arms={{-55,16,19},{-55,-16,-19}},legs={{-2,0,-5},{0,0,4}},elbows={-65,-65},knees={0,0},lift=0,t=0.48,name="Make heart"},
		{root={0,0,4},arms={{-42,0,-55},{-43,0,57}},legs={{0,0,0},{0,0,0}},elbows={-14,-13},knees={0,0},lift=0,t=0.96,name="Open arms"}}},
	{key="salute",name="THE SALUTE",image=103218264684373,poses={
		{root={0,0,0},arms={{-10,0,-12},{-14,0,13}},legs={{0,0,0},{0,0,0}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Attention"},
		{root={0,0,0},arms={{-63,7,-22},{-2,0,8}},legs={{0,0,0},{0,0,0}},elbows={-77,-8},knees={0,0},lift=0,t=0.2,name="Hand up"},
		{root={0,7,1},arms={{-104,17,-16},{-8,0,8}},legs={{0,0,0},{0,0,0}},elbows={-73,-7},knees={0,0},lift=0,t=0.41,name="Salute"},
		{root={0,0,0},arms={{-57,0,-18},{5,0,9}},legs={{0,0,0},{0,0,0}},elbows={-28,-8},knees={0,0},lift=0,t=0.83,name="Stand down"}}},
	{key="disco-point",name="DISCO POINT",image=75353397682845,poses={
		{root={0,0,0},arms={{-27,0,-20},{-20,0,24}},legs={{-10,0,-8},{10,0,5}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Start beat"},
		{root={14,7,9},arms={{-47,-20,-20},{-22,12,27}},legs={{-29,0,-10},{-21,0,10}},elbows={-70,-16},knees={39,28},lift=0,t=0.18,name="Dip"},
		{root={-2,10,-17},arms={{-127,0,-80},{11,6,34}},legs={{-13,0,-12},{21,0,14}},elbows={-3,-58},knees={0,0},lift=0,t=0.37,name="Diagonal point"},
		{root={1,-8,13},arms={{-18,0,-37},{-119,5,75}},legs={{19,0,-11},{-13,0,13}},elbows={-50,-3},knees={0,0},lift=0,t=0.68,name="Switch"}}},
	{key="muscle-flex",name="MUSCLE FLEX",image=105738122244102,poses={
		{root={0,0,0},arms={{-19,0,-19},{-18,0,16}},legs={{0,0,0},{0,0,0}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Square up"},
		{root={0,0,0},arms={{-26,0,-69},{-28,0,71}},legs={{0,0,0},{0,0,0}},elbows={-40,-42},knees={0,0},lift=0,t=0.22,name="Elbows wide"},
		{root={-6,0,0},arms={{-35,-14,-94},{-34,14,94}},legs={{0,0,-13},{0,0,13}},elbows={-115,-115},knees={0,0},lift=0,t=0.46,name="Double flex"},
		{root={0,0,0},arms={{-17,0,-26},{-21,0,26}},legs={{0,0,0},{0,0,0}},elbows={-17,-17},knees={0,0},lift=0,t=0.94,name="Drop"}}},
	{key="penguin-waddle",name="PENGUIN WADDLE",image=79008100150627,poses={
		{root={11,0,0},arms={{8,0,-29},{8,0,29}},legs={{-9,0,-8},{-8,0,9}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Flippers out"},
		{root={13,3,16},arms={{9,0,-36},{9,0,19}},legs={{-31,0,-18},{14,0,12}},elbows={-18,-18},knees={17,27},lift=0,t=0.2,name="Waddle left"},
		{root={14,-3,-18},arms={{9,0,-19},{9,0,36}},legs={{14,0,-12},{-32,0,18}},elbows={-18,-18},knees={27,17},lift=0,t=0.42,name="Waddle right"},
		{root={8,0,0},arms={{8,0,-27},{6,0,28}},legs={{-6,0,-10},{-6,0,10}},elbows={-18,-18},knees={0,0},lift=0,t=0.79,name="Settle"}}},
	{key="spin-and-point",name="SPIN & POINT",image=132608007343684,poses={
		{root={0,-30,-5},arms={{-25,0,-44},{-19,0,33}},legs={{-10,0,-7},{19,0,8}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Load turn"},
		{root={-3,151,4},arms={{-37,0,-14},{-37,0,17}},legs={{-11,0,-2},{23,0,2}},elbows={-71,-73},knees={0,0},lift=0,t=0.24,name="Half turn"},
		{root={0,350,2},arms={{-91,18,5},{-18,0,35}},legs={{-13,0,-7},{15,0,8}},elbows={-4,-61},knees={0,0},lift=0,t=0.57,name="Point to stand"},
		{root={0,360,0},arms={{-18,0,-22},{-23,0,18}},legs={{0,0,0},{0,0,0}},elbows={-18,-18},knees={0,0},lift=0,t=0.89,name="Return"}}},
	{key="air-drums",name="AIR DRUMS",image=93799259300964,poses={
		{root={0,0,0},arms={{-48,0,-22},{-48,0,24}},legs={{0,0,0},{0,0,0}},elbows={-62,-62},knees={0,0},lift=0,t=0,name="Ready"},
		{root={9,5,7},arms={{-78,-12,-16},{-59,10,20}},legs={{0,0,-6},{-6,0,8}},elbows={-22,-92},knees={0,0},lift=0,t=0.2,name="Left hit"},
		{root={10,-5,-8},arms={{-58,-8,-19},{-79,13,16}},legs={{-6,0,-8},{0,0,6}},elbows={-92,-20},knees={0,0},lift=0,t=0.43,name="Right hit"},
		{root={-5,0,0},arms={{-137,0,-49},{-133,0,49}},legs={{0,0,0},{0,0,0}},elbows={-12,-12},knees={0,0},lift=0,t=0.75,name="Cymbal"}}},
	{key="double-stomp",name="DOUBLE STOMP",image=85819642349639,poses={
		{root={12,0,-4},arms={{-24,0,-45},{-24,0,30}},legs={{-65,0,-11},{8,0,6}},elbows={-28,-26},knees={83,8},lift=0,t=0,name="Lift left"},
		{root={24,0,7},arms={{-39,0,-19},{-30,0,17}},legs={{-19,0,-6},{-11,0,11}},elbows={-18,-18},knees={23,16},lift=0,t=0.21,name="First stamp"},
		{root={12,0,7},arms={{-23,0,-23},{-22,0,41}},legs={{8,0,-6},{-65,0,13}},elbows={-31,-27},knees={8,83},lift=0,t=0.42,name="Lift right"},
		{root={24,0,-6},arms={{-46,0,-31},{-45,0,29}},legs={{-17,0,-9},{-22,0,8}},elbows={-18,-18},knees={15,23},lift=0,t=0.66,name="Second stamp"}}},
	{key="one-knee-point",name="ONE-KNEE POINT",image=127568581309175,poses={
		{root={10,5,0},arms={{-24,0,-18},{-19,0,23}},legs={{-26,0,-9},{31,0,6}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Plant forward"},
		{root={8,12,-6},arms={{-54,0,-33},{-45,0,29}},legs={{-56,0,-10},{38,0,8}},elbows={-31,-28},knees={69,51},lift=0,t=0.25,name="Lower"},
		{root={-8,8,2},arms={{-156,0,-27},{14,0,29}},legs={{-79,0,-8},{26,0,8}},elbows={-15,-40},knees={89,68},lift=0,t=0.52,name="Point up"},
		{root={13,2,0},arms={{-68,0,-24},{-38,0,22}},legs={{-49,0,-7},{24,0,10}},elbows={-26,-29},knees={53,34},lift=0,t=0.96,name="Rise"}}},
	{key="heel-click",name="HEEL CLICK",image=119316072832233,poses={
		{root={10,0,1},arms={{-35,0,-33},{-37,0,33}},legs={{-21,0,-9},{-22,0,9}},elbows={-18,-18},knees={32,33},lift=0,t=0,name="Dip"},
		{root={3,4,19},arms={{-69,0,-86},{-43,0,83}},legs={{-9,0,-13},{23,0,13}},elbows={-17,-16},knees={0,0},lift=0.55,t=0.25,name="Jump sideways"},
		{root={7,5,29},arms={{-63,0,-106},{-60,0,94}},legs={{-22,0,13},{-25,0,-14}},elbows={-13,-13},knees={15,19},lift=1,t=0.47,name="Click heels"},
		{root={13,0,4},arms={{-31,0,-38},{-25,0,33}},legs={{-22,0,-15},{-29,0,13}},elbows={-18,-18},knees={24,34},lift=0,t=0.82,name="Land"}}},
	{key="cartwheel",name="CARTWHEEL",image=91427629888306,poses={
		{root={0,0,17},arms={{-65,0,-62},{-41,0,53}},legs={{-14,0,-13},{20,0,9}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Step sideways"},
		{root={0,0,91},arms={{-142,0,-29},{-140,0,33}},legs={{-11,0,-17},{17,0,20}},elbows={-6,-7},knees={0,0},lift=0,t=0.22,name="Reach turf"},
		{root={0,0,150},arms={{-148,0,-52},{-164,0,11}},legs={{-17,0,-46},{15,0,48}},elbows={-3,-4},knees={0,0},lift=0.05,t=0.48,name="Scissor over"},
		{root={4,0,361},arms={{-64,0,-62},{-67,0,65}},legs={{-24,0,-11},{13,0,10}},elbows={-18,-18},knees={36,14},lift=0,t=0.82,name="Finish upright"}}},
	{key="rock-the-baby",name="ROCK THE BABY",image=111833186588152,poses={
		{root={0,0,0},arms={{-28,0,-14},{-29,0,14}},legs={{0,0,0},{0,0,0}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Set arms"},
		{root={8,8,0},arms={{-56,-17,14},{-50,16,-15}},legs={{0,0,0},{0,0,0}},elbows={-92,-82},knees={0,0},lift=0,t=0.22,name="Cradle"},
		{root={10,10,13},arms={{-58,-19,19},{-51,17,-18}},legs={{-6,0,-9},{3,0,8}},elbows={-93,-86},knees={0,0},lift=0,t=0.48,name="Rock"},
		{root={8,-10,-12},arms={{-55,-16,18},{-53,18,-19}},legs={{0,0,0},{0,0,0}},elbows={-85,-90},knees={0,0},lift=0,t=0.83,name="Rock back"}}},
	{key="moonwalk",name="MOONWALK",image=82064039731519,poses={
		{root={5,9,-5},arms={{-17,0,-25},{11,0,19}},legs={{-15,0,-5},{26,0,6}},elbows={-18,-18},knees={8,42},lift=0,t=0,name="Plant toe"},
		{root={-6,8,1},arms={{-31,0,-18},{10,0,14}},legs={{44,0,-7},{-16,0,7}},elbows={-18,-18},knees={3,25},lift=0,t=0.19,name="Slide back"},
		{root={-5,7,-7},arms={{12,0,-24},{-27,0,18}},legs={{-14,0,-8},{43,0,7}},elbows={-18,-18},knees={29,2},lift=0,t=0.42,name="Switch feet"},
		{root={0,6,0},arms={{-13,0,-16},{-19,0,17}},legs={{12,0,-7},{-17,0,7}},elbows={-18,-18},knees={9,9},lift=0,t=0.87,name="Stop"}}},
	{key="take-a-seat",name="TAKE A SEAT",image=77104628611582,poses={
		{root={0,0,0},arms={{-19,0,-14},{-18,0,14}},legs={{0,0,0},{0,0,0}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Prepare"},
		{root={17,0,0},arms={{-62,0,-27},{-63,0,24}},legs={{-43,0,-8},{-46,0,7}},elbows={-18,-18},knees={56,63},lift=0,t=0.23,name="Lower"},
		{root={-10,9,0},arms={{-38,11,-25},{-34,-9,27}},legs={{-92,0,-11},{-88,0,11}},elbows={-62,-60},knees={19,25},lift=0,t=0.51,name="Sit"},
		{root={28,1,7},arms={{-75,0,-29},{-81,0,32}},legs={{-61,0,-11},{-31,0,10}},elbows={-18,-18},knees={73,48},lift=0,t=1.05,name="Push up"}}},
	{key="shadowbox",name="SHADOWBOX",image=111268554748892,poses={
		{root={9,12,0},arms={{-68,-10,-20},{-67,9,19}},legs={{-13,0,-7},{16,0,7}},elbows={-76,-78},knees={0,0},lift=0,t=0,name="Gloves up"},
		{root={13,22,-5},arms={{-91,-12,-7},{-63,14,20}},legs={{-13,0,-8},{20,0,8}},elbows={-6,-80},knees={0,0},lift=0,t=0.16,name="Jab left"},
		{root={13,-14,6},arms={{-66,-12,-20},{-89,9,5}},legs={{-10,0,-9},{15,0,8}},elbows={-80,-6},knees={0,0},lift=0,t=0.33,name="Jab right"},
		{root={4,4,0},arms={{-48,0,-19},{-50,0,17}},legs={{0,0,0},{0,0,0}},elbows={-62,-63},knees={0,0},lift=0,t=0.74,name="Reset"}}},
	{key="raise-the-roof",name="RAISE THE ROOF",image=91219046402108,poses={
		{root={7,0,0},arms={{7,0,-38},{8,0,38}},legs={{-18,0,-10},{-18,0,10}},elbows={-94,-94},knees={30,30},lift=0,t=0,name="Load"},
		{root={-7,0,0},arms={{-151,0,-44},{-151,0,44}},legs={{1,0,-10},{1,0,10}},elbows={-15,-15},knees={0,0},lift=0,t=0.2,name="Press up"},
		{root={7,0,0},arms={{-61,0,-44},{-61,0,44}},legs={{-14,0,-10},{-14,0,10}},elbows={-86,-86},knees={26,26},lift=0,t=0.45,name="Bring back"},
		{root={-4,0,0},arms={{-158,0,-43},{-158,0,43}},legs={{2,0,-10},{2,0,10}},elbows={-14,-14},knees={0,0},lift=0,t=0.68,name="Press again"}}},
	{key="high-kick",name="HIGH KICK",image=110060110200515,poses={
		{root={0,0,0},arms={{-19,0,-21},{-17,0,22}},legs={{-12,0,-7},{11,0,7}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Ready"},
		{root={-9,11,0},arms={{-19,0,-41},{-20,0,44}},legs={{-74,0,-11},{11,0,9}},elbows={-18,-18},knees={87,9},lift=0,t=0.23,name="Lift knee"},
		{root={-12,12,0},arms={{-5,0,-66},{-41,0,46}},legs={{-113,0,-10},{9,0,9}},elbows={-9,-20},knees={5,8},lift=0,t=0.46,name="Kick up"},
		{root={7,0,0},arms={{-32,0,-36},{-31,0,32}},legs={{-34,0,-10},{-7,0,8}},elbows={-18,-18},knees={28,14},lift=0,t=0.81,name="Set boot"}}},
	{key="forward-roll",name="FORWARD ROLL",image=137388033893654,poses={
		{root={21,0,0},arms={{-66,0,-17},{-67,0,17}},legs={{-53,0,-8},{-53,0,8}},elbows={-18,-18},knees={66,68},lift=0,t=0,name="Squat"},
		{root={94,0,0},arms={{-108,0,-15},{-109,0,15}},legs={{-60,0,-10},{-57,0,10}},elbows={-18,-18},knees={91,89},lift=0,t=0.2,name="Tuck in"},
		{root={248,0,0},arms={{-57,0,-19},{-58,0,19}},legs={{-72,0,-12},{-72,0,12}},elbows={-65,-65},knees={89,89},lift=0,t=0.47,name="Roll through"},
		{root={372,0,0},arms={{-64,0,-29},{-65,0,29}},legs={{-53,0,-9},{-56,0,9}},elbows={-18,-18},knees={54,58},lift=0,t=0.86,name="Up again"}}},
	{key="hopscotch",name="HOPSCOTCH",image=126345415979896,poses={
		{root={5,0,8},arms={{-41,0,-51},{-27,0,49}},legs={{-49,0,-8},{3,0,12}},elbows={-18,-18},knees={73,9},lift=0,t=0,name="One foot"},
		{root={11,5,15},arms={{-54,0,-64},{-32,0,57}},legs={{-48,0,-18},{-18,0,13}},elbows={-18,-18},knees={60,18},lift=0.72,t=0.21,name="Hop"},
		{root={10,0,2},arms={{-43,0,-43},{-39,0,45}},legs={{-16,0,-36},{-14,0,34}},elbows={-18,-18},knees={35,32},lift=0,t=0.49,name="Feet apart"},
		{root={5,0,0},arms={{-16,0,-20},{-14,0,24}},legs={{-12,0,-7},{-8,0,8}},elbows={-18,-18},knees={13,9},lift=0,t=0.85,name="Feet together"}}},
	{key="freeze-frame",name="FREEZE FRAME",image=134834762431486,poses={
		{root={5,14,8},arms={{-33,0,-34},{-17,0,38}},legs={{-23,0,-11},{19,0,13}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Step across"},
		{root={4,19,17},arms={{-43,0,-61},{-62,0,36}},legs={{-56,0,-17},{4,0,13}},elbows={-18,-18},knees={67,12},lift=0,t=0.21,name="Find balance"},
		{root={4,22,17},arms={{-47,0,-86},{-109,1,21}},legs={{-68,0,-17},{3,0,13}},elbows={-13,-66},knees={72,9},lift=0,t=0.46,name="Freeze"},
		{root={2,6,1},arms={{-39,0,-32},{-36,0,25}},legs={{-19,0,-8},{10,0,8}},elbows={-18,-18},knees={28,12},lift=0,t=1.03,name="Unfreeze"}}},
	{key="badge-tap",name="BADGE TAP",image=119031046021890,poses={
		{root={0,5,3},arms={{-17,0,-22},{-14,0,19}},legs={{0,0,0},{0,0,0}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Face crowd"},
		{root={2,4,5},arms={{-60,24,22},{-14,0,29}},legs={{-6,0,-7},{5,0,10}},elbows={-65,-20},knees={0,0},lift=0,t=0.21,name="Reach across"},
		{root={-4,6,3},arms={{-67,36,31},{-14,0,22}},legs={{0,0,-8},{1,0,9}},elbows={-70,-20},knees={0,0},lift=0,t=0.42,name="Tap crest"},
		{root={-3,5,0},arms={{-35,0,-53},{-29,0,42}},legs={{0,0,0},{0,0,0}},elbows={-30,-20},knees={0,0},lift=0,t=0.81,name="Show badge"}}},
	{key="sprinkler",name="THE SPRINKLER",image=135704118799830,poses={
		{root={0,0,0},arms={{-18,0,-23},{-18,0,23}},legs={{0,0,0},{0,0,0}},elbows={-18,-18},knees={0,0},lift=0,t=0,name="Ready"},
		{root={0,-19,3},arms={{-56,-2,-61},{-94,1,19}},legs={{-6,0,-8},{8,0,8}},elbows={-11,-93},knees={0,0},lift=0,t=0.21,name="Set the pose"},
		{root={2,26,4},arms={{-79,5,-77},{-93,0,20}},legs={{-7,0,-8},{9,0,8}},elbows={-7,-94},knees={0,0},lift=0,t=0.49,name="Sweep"},
		{root={0,7,0},arms={{-40,0,-28},{-52,0,21}},legs={{0,0,0},{0,0,0}},elbows={-23,-37},knees={0,0},lift=0,t=0.87,name="Release"}}},
}
-- THE GRAND FINALE (GPT, assets/ui/goal-celebrations/grand-finale): the reward for owning all 36 moves.
-- NOT in MOVES on purpose: never sold, never the next unlock, never counted in "n / 36". The server says you
-- own it when every key in C.FINALE.needs is in your saved collection. Its poses' t are real seconds on one
-- 3.8 s clock (MatchDay plays them as they are, not x1.6). image/locked: uploaded 19 Dec 2026.
C.FINALE = {key="grand-finale",name="THE GRAND FINALE",image=119285695492314,locked=83891857511319,seconds=3.8,finale=true,
	needs={"knee-slide","backflip","aeroplane","robot-dance","belly-flop","cup-your-ear","fist-pump","take-a-bow","binoculars","shrug","dab","star-jump","archer","air-guitar","heart-hands","salute","disco-point","muscle-flex","penguin-waddle","spin-and-point","air-drums","double-stomp","one-knee-point","heel-click","cartwheel","rock-the-baby","moonwalk","take-a-seat","shadowbox","raise-the-roof","high-kick","forward-roll","hopscotch","freeze-frame","badge-tap","sprinkler"},
	poses={
		{root={9,-24,0},arms={{-36,0,-22},{18,0,22}},legs={{-28,0,-8},{23,0,7}},elbows={-38,-20},knees={18,27},lift=0,t=0,name="Take a step"},
		{root={17,-12,0},arms={{-61,0,-26},{-60,0,27}},legs={{-45,0,-10},{-43,0,10}},elbows={-46,-45},knees={57,54},lift=0,t=0.31,name="Load the jump"},
		{root={-9,17,13},arms={{-124,0,-66},{-123,0,65}},legs={{-19,0,-26},{-14,0,28}},elbows={-15,-15},knees={28,25},lift=0.9,t=0.6,name="Leave turf"},
		{root={-4,181,0},arms={{-151,0,-72},{-150,0,72}},legs={{-26,0,-30},{-23,0,32}},elbows={-13,-13},knees={31,26},lift=1.37,t=0.84,name="Spin in the air"},
		{root={-6,331,-11},arms={{-86,0,-91},{-80,0,92}},legs={{-18,0,-31},{-16,0,29}},elbows={-7,-8},knees={20,22},lift=0.95,t=1.08,name="Open out"},
		{root={19,354,0},arms={{-68,0,-38},{-68,0,39}},legs={{-35,0,-13},{-34,0,13}},elbows={-51,-51},knees={43,42},lift=0,t=1.34,name="Land in the sparks"},
		{root={-10,365,-6},arms={{-169,0,-28},{12,0,29}},legs={{-10,0,-9},{8,0,11}},elbows={-9,-36},knees={8,9},lift=0,t=1.62,name="Fist to the sky"},
		{root={-8,367,-8},arms={{-162,0,-29},{13,0,31}},legs={{-7,0,-10},{5,0,12}},elbows={-13,-35},knees={3,9},lift=0,t=2.36,name="Hold the finish"},
		{root={3,363,0},arms={{-25,0,-21},{-18,0,19}},legs={{-10,0,-8},{15,0,8}},elbows={-30,-18},knees={11,15},lift=0,t=3.19,name="Settle"},
		{root={1,360,0},arms={{-12,0,-13},{-10,0,11}},legs={{-3,0,-4},{2,0,5}},elbows={-17,-17},knees={4,5},lift=0,t=3.65,name="Return to play"},
	}}
C.BY_KEY = {}
for i, mv in ipairs(C.MOVES) do
	mv.index = i
	C.BY_KEY[mv.key] = mv
end
C.BY_KEY[C.FINALE.key] = C.FINALE
return C
