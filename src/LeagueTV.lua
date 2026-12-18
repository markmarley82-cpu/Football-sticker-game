-- ChatGPT's league-table TV for the main world (art/football-town-tv-supporters).
-- The server builds the casing once; each player's own screen puts their division's
-- table on both faces (StickerBook, LeagueTVFace). Display -Z = Front, Display +Z = Back.
local LeagueTV={}
LeagueTV.PARTS={
	{"Weatherproof TV shell",{24.5,14.1,1.8},{0,10.6,0},{20,37,66}},
	{"Screen brow",{25.35,0.55,2.25},{0,17.85,0},{19,149,153}},
	{"Running light | top",{23.8,0.13,1.1},{0,18.15,0},{51,225,205},mat="Neon"},
	{"Undertray",{24.8,0.52,2.1},{0,3.5,0},{19,149,153}},
	{"Ballast foot",{3.55,0.48,3.75},{-8.45,0.24,0},{20,37,66}},
	{"Pylon",{1.72,3.92,1.88},{-8.45,1.98,0},{85,120,141}},
	{"Pylon trim",{1.79,0.55,1.94},{-8.45,2.68,0},{249,207,68}},
	{"Corner bumper",{0.65,14.78,2.02},{-12.33,10.7,0},{19,149,153}},
	{"Speaker block",{0.66,0.155,0.16},{-11.62,7,-0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{-11.62,7.46,-0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{-11.62,7.92,-0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{-11.62,8.38,-0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{-11.62,8.84,-0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{-11.62,9.3,-0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{-11.62,9.76,-0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{-11.62,10.22,-0.97},{85,120,141}},
	{"Gold end cap",{0.73,1.24,0.18},{-12.32,17.12,-1.06},{249,207,68}},
	{"Status LED",{0.23,0.23,0.1},{-11.58,4.08,-1.02},{51,225,205},mat="Neon"},
	{"Speaker block",{0.66,0.155,0.16},{-11.62,7,0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{-11.62,7.46,0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{-11.62,7.92,0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{-11.62,8.38,0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{-11.62,8.84,0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{-11.62,9.3,0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{-11.62,9.76,0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{-11.62,10.22,0.97},{85,120,141}},
	{"Gold end cap",{0.73,1.24,0.18},{-12.32,17.12,1.06},{249,207,68}},
	{"Status LED",{0.23,0.23,0.1},{-11.58,4.08,1.02},{51,225,205},mat="Neon"},
	{"Ballast foot",{3.55,0.48,3.75},{8.45,0.24,0},{20,37,66}},
	{"Pylon",{1.72,3.92,1.88},{8.45,1.98,0},{85,120,141}},
	{"Pylon trim",{1.79,0.55,1.94},{8.45,2.68,0},{249,207,68}},
	{"Corner bumper",{0.65,14.78,2.02},{12.33,10.7,0},{19,149,153}},
	{"Speaker block",{0.66,0.155,0.16},{11.62,7,-0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{11.62,7.46,-0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{11.62,7.92,-0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{11.62,8.38,-0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{11.62,8.84,-0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{11.62,9.3,-0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{11.62,9.76,-0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{11.62,10.22,-0.97},{85,120,141}},
	{"Gold end cap",{0.73,1.24,0.18},{12.32,17.12,-1.06},{249,207,68}},
	{"Status LED",{0.23,0.23,0.1},{11.58,4.08,-1.02},{51,225,205},mat="Neon"},
	{"Speaker block",{0.66,0.155,0.16},{11.62,7,0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{11.62,7.46,0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{11.62,7.92,0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{11.62,8.38,0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{11.62,8.84,0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{11.62,9.3,0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{11.62,9.76,0.97},{85,120,141}},
	{"Speaker block",{0.66,0.155,0.16},{11.62,10.22,0.97},{85,120,141}},
	{"Gold end cap",{0.73,1.24,0.18},{12.32,17.12,1.06},{249,207,68}},
	{"Status LED",{0.23,0.23,0.1},{11.58,4.08,1.02},{51,225,205},mat="Neon"},
	{"Violet side accent",{19.97,0.19,0.11},{0,4.13,-0.99},{120,76,213}},
	{"Display -Z",{21.6,12.06,0.13},{0,10.82,-0.975},{10,25,43}},
	{"Violet side accent",{19.97,0.19,0.11},{0,4.13,0.99},{120,76,213}},
	{"Display +Z",{21.6,12.06,0.13},{0,10.82,0.975},{10,25,43}},
}
-- Build the casing at a world spot (feet on the ground at `at`).
function LeagueTV.build(parent,at)
	local model=Instance.new("Model")
	model.Name="LeagueTableTV"
	for _,d in ipairs(LeagueTV.PARTS) do
		local p=Instance.new("Part")
		p.Name=d[1]
		p.Anchored=true
		p.CanCollide=d[1]=="Ballast foot" or d[1]=="Pylon"
		p.CanTouch=false
		p.CastShadow=not d[1]:find("Display")
		p.Size=Vector3.new(d[2][1],d[2][2],d[2][3])
		p.CFrame=CFrame.new(at+Vector3.new(d[3][1],d[3][2],d[3][3]))
		p.Color=Color3.fromRGB(d[4][1],d[4][2],d[4][3])
		p.Material=d.mat and Enum.Material[d.mat] or Enum.Material.SmoothPlastic
		p.Transparency=d.tr or 0
		p.TopSurface=Enum.SurfaceType.Smooth
		p.BottomSurface=Enum.SurfaceType.Smooth
		p.Parent=model
	end
	model.Parent=parent
	return model
end
return LeagueTV
