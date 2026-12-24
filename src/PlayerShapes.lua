-- ModuleScript in ReplicatedStorage. THE ROUNDED PLAYER (Mark, 23 Dec: the players must match the promo). Made by tools/sculpt_players.py;
-- the shapes are in assets/player-shapes. id = the uploaded mesh ("rbxassetid://..."), s = its size in studs, c = where its middle sits
-- from its joint. Until EVERY id is filled in, CardPlayer draws the block players, so a half-finished import never shows.
local Shapes={}
Shapes.PARTS={
 arm={id="rbxassetid://85774630012948",s={0.67,1.2992,0.8022},c={0.0001,-0.0004,0.061}},
 band={id="rbxassetid://137554053197817",s={0.7264,0.1646,0.7253},c={0.0001,0.0004,-0.001}},
 beard={id="rbxassetid://132806302950688",s={1.7001,0.935,0.7908},c={0.0044,-0.3675,0.3755}},
 boot={id="rbxassetid://140331670177432",s={0.7742,0.6001,1.2763},c={-0.0007,0.1101,0.0486}},
 brow_cross={id="rbxassetid://76093685696613",s={1.1437,0.2187,0.1114},c={0.0025,0.2759,0.6695}},
 brow_up={id="rbxassetid://72670162840526",s={1.1544,0.2593,0.1732},c={0.015,0.3657,0.6384}},
 collar={id="rbxassetid://119511715313779",s={0.9099,0.4436,0.3229},c={0.0191,0.5896,0.3385}},
 cuff={id="rbxassetid://120664855092905",s={0.7214,0.15,0.8141},c={0.0004,0,0.0002}},
 eyes={id="rbxassetid://111218541857923",s={0.8106,0.3614,0.072},c={-0,0.0812,0.656}},
 glints={id="rbxassetid://74517249606002",s={0.6596,0.1128,0.0834},c={0.0354,0.1549,0.6623}},
 glove={id="rbxassetid://106334884710545",s={0.7398,0.62,0.9177},c={0.0001,0,0.0488}},
 hair_afro={id="rbxassetid://89057909012285",s={2.4186,1.9971,2.267},c={0.0029,0.2368,-0.0418}},
 hair_bun={id="rbxassetid://90030379586994",s={1.8123,1.77,1.7201},c={0.0002,0.4642,-0.1002}},
 hair_buzz={id="rbxassetid://104633244716924",s={1.5722,1.1999,1.4336},c={0.0003,0.1834,0.0019}},
 hair_curly={id="rbxassetid://131792568523506",s={1.9863,1.6033,1.8419},c={0.0086,0.2172,-0.0205}},
 hair_long={id="rbxassetid://101923669419281",s={2.1898,2.1868,1.9512},c={0.0031,-0.1,-0.0991}},
 hair_short={id="rbxassetid://139478215325170",s={1.9589,1.5651,1.8723},c={0.0033,0.3602,-0.053}},
 hair_slick={id="rbxassetid://92036747077137",s={1.818,1.4213,1.7091},c={0.0031,0.291,-0.1057}},
 hair_swept={id="rbxassetid://107825719973359",s={2.0213,1.5857,1.9042},c={0.0281,0.3722,-0.0378}},
 hair_twists={id="rbxassetid://84308280230032",s={2.5622,1.9545,2.2994},c={-0.0242,0.0727,-0.0474}},
 head={id="rbxassetid://139839556419180",s={1.5096,1.4788,1.3998},c={-0.0009,0.0003,0.0305}},
 knee={id="rbxassetid://109804625298908",s={0.644,0.9934,0.6364},c={0.0013,0.0796,0.0061}},
 mouth={id="rbxassetid://105611545854117",s={0.7441,0.3844,0.0926},c={0.0269,-0.3755,0.642}},
 neck={id="rbxassetid://75024069173640",s={0.8913,1.0767,0.8783},c={-0.0001,0.7862,0.0367}},
 shorts={id="rbxassetid://92216304397975",s={0.8475,0.8396,0.8996},c={-0,-0.0002,-0.0002}},
 sleeve={id="rbxassetid://120907224181519",s={0.686,0.9191,0.761},c={-0.0007,-0.0002,-0.0001}},
 smirk={id="rbxassetid://121913134997065",s={0.5383,0.1446,0.0705},c={0.0309,-0.3029,0.6546}},
 sock={id="rbxassetid://71787265980724",s={0.6788,1.1337,0.5667},c={-0.0131,0.0168,-0.0098}},
 sole={id="rbxassetid://104205894702041",s={0.75,0.2286,1.2487},c={0,-0.2593,0.0203}},
 stubble={id="rbxassetid://78648112638355",s={1.5418,0.7583,0.712},c={-0.0009,-0.3765,0.3344}},
 teeth={id="rbxassetid://115746204780919",s={0.6892,0.1718,0.0845},c={0.0321,-0.2942,0.6619}},
 tongue={id="rbxassetid://138115613414540",s={0.3462,0.1037,0.0914},c={0.0266,-0.4805,0.6533}},
 torso={id="rbxassetid://90654149353829",s={1.6915,1.6393,0.9191},c={-0.0003,0,-0.0003}},
}
function Shapes.ready()
 for _,m in pairs(Shapes.PARTS) do if m.id=="" then return false end end
 return true
end
return Shapes
