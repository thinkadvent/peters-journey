extends RefCounted
const OBJECTS=preload("art/objects.png")
const Actors=preload("market.gd")
var cast=Actors.new()
var furniture
var procession
var guide=Vector2(646,358)
var guide_goal=guide
var chamber=false
var approach=0.0
var leap=0.0
var leaving=0.0
func teacher():
	return Vector2(643,292).lerp(Vector2(676,350),smoothstep(0,1,approach))
var companion=Vector2(455,326)
const TABLE_END=Vector2(756,317)
const TABLE_SIDE=Vector2(771,235)
var haul=0.0
var pause_beat=0.0
var bystanders=[Vector2(417,355),Vector2(417,258),Vector2(829,366)]
var discovered=false
const RETURNING=[Vector2(536,277),Vector2(612,285)]

func net_position():
	return Vector2(953,401).lerp(Vector2(802,414),smoothstep(0.0,1.0,haul))

func watch_person(a,i):
	if i==2: return preload("later.gd").prayer(a)
	return a.points[i]+Vector2(44 if i==1 else -44,-17)

# One world coordinate for the visible actor, their prompt and interaction.
func actor_feet(a,i):
	if a.station==31 and i==0: return preload("later.gd").guide(a)
	var at=a.points[i]
	match a.station:
		16,30: return at+Vector2(-45,-25)
		7:
			if i==2: return Vector2(868,377)
		23:
			if i==1: return watch_feet()[1]
		29: return watch_person(a,i)
		32: return bystanders[i]
		33: return Vector2(725,238)
		42:
			if i>=1: return teacher()
		11: return Vector2(1180,337) if a.cleared.size()<3 else a.pos+Vector2(68,-5)
	if a.station in CONVERSATIONS: return at+Vector2(49 if at.x>=580 else -49,-25)
	return at-Vector2(0,34)

# Resolve a speaker independently of the authored walk-up point.
func speaker(a,i):
	var n=a.station
	match n:
		9:
			if i==0: return Vector2(638,284)
		12:
			if i==0: return Vector2(360,333)
			if i==2: return Vector2(642,269)
		13,27,28:
			if i==1: return actor_feet(a,0)
		15:
			if i<2: return guide
		21:
			if i==0: return procession.rider
		26:
			if i<2: return companion
		41:
			if i!=1: return guide
		42:
			if i==2: return teacher()
	var id=LAYOUT[n][3*i]
	if id is String and id!="": return actor_feet(a,i)
	return null

func near_actor(a,i):
	var feet=speaker(a,i)
	return feet!=null and a.pos.distance_to(feet)<=66

func shepherd(a):
	return a.home+Vector2(52,-12)

func avoid_people(a,p):
	var people=[]
	match a.station:
		16:
			people=[actor_feet(a,0),actor_feet(a,1),actor_feet(a,2)]
			if a.cleared.size()==1: people.append_array([Vector2(393,325),Vector2(567,309)])
		25: people=[actor_feet(a,2)]
		13,14,20,27,28,30,32,36:
			for i in 3:
				var id=LAYOUT[a.station][i*3]
				if id is String and id!="": people.append(actor_feet(a,i))
		29:
			for i in 3: people.append(watch_person(a,i))
		33: people=[Vector2(725,238)]
		40: people=[shepherd(a)]
		42: people=[actor_feet(a,0),teacher()]
		26: people=[companion,Vector2(863,336)] if companion==TABLE_END or a.cleared.has(1) else [Vector2(863,336)]
	if a.station==36: people.append_array(RETURNING)
	if a.station==39: people.append_array(preload("breakfast.gd").GROUP)
	for at in people:
		var d=p-at
		if absf(d.x)<32 and absf(d.y)<59:
			var side=1 if a.pos.x>at.x else -1
			p.x=at.x+side*32
	return p

func watch_feet():
	var stand=furniture.items[0]
	return [Vector2(stand[1],stand[2]),Vector2(700,247)]

var servant=Vector2(620,319)
const Upper=preload("upper_room.gd")
var upper

var retreat=0.0
var retreat_start=Vector2.ZERO
func update(a,dt):
	if a.station in [26,29,30,31,35]: leaving+=dt
	if a.station==32:
		for i in mini(3,a.cleared.size()+1):
			var target=a.points[i]+Vector2(49 if i==2 else -49,-25)
			bystanders[i]=bystanders[i].move_toward(target,dt*128)
	if a.station==30 and a.cleared.size()==3 and retreat<1:
		retreat=move_toward(retreat,1,dt*2.4)
		a.pos=retreat_start.lerp(Vector2(retreat_start.x,minf(540,retreat_start.y+56)),smoothstep(0,1,retreat))
		a.moving=retreat<1

	if procession: procession.tick(a,dt)
	if a.station==38 and a.cleared.size()==3: leap=move_toward(leap,1,dt*0.75)
	if a.station==12 and not a.cleared.is_empty(): leaving=move_toward(leaving,1,dt*0.6)
	if a.station==42 and a.cleared.has(0): approach=move_toward(approach,1,dt*1.1)
	pause_beat=maxf(0,pause_beat-dt)
	if a.station==26 and a.cleared.has(0):
		companion=companion.move_toward(TABLE_SIDE if a.cleared.has(1) else TABLE_END,dt*172)

	if a.station==18 and a.cleared.size()>=2:
		servant=servant.move_toward(Vector2(754,371),dt*112)
	if a.station==24 and not a.cleared.is_empty():
		upper.carrier=upper.carrier.move_toward(Vector2(590,348),dt*92)
	if a.station in [15,41]:
		if a.station==15 and a.cleared.size()>=2 and (a.pos.x<565 or a.cleared.size()==3): guide_goal=Vector2(760,320)
		if a.station==41 and a.cleared.size()>=2: guide_goal=Vector2(856,322)
		guide=guide.move_toward(guide_goal,dt*113)

func advance(a,i):
	if a.station in [26,29,30,31,35]: leaving=0.0
	if a.station==30 and i==2:
		retreat_start=a.pos
		pause_beat=0.43
	if a.station==32 and i==2: pause_beat=1.15
	if a.station==33 and i==1:
		a.face=1
		pause_beat=0.75
	if a.station==40: a.face=1
	if a.station==24 and i==2:
		a.pos=Vector2(580,368)
		a.focus()
	if a.station==35 and i==0:
		chamber=true
		a.pos=Vector2(640,389)
		a.focus()

# Coordinates are points of interaction in the painted world. Empty spots use existing scenery.
const LAYOUT={
7:["",480,365,"andrew",647,371,"man",822,408],
9:["",638,358,"james",486,330,"john",802,330],
10:[0,519,398,0,264,282,0,840,377],
11:["",831,339,"",973,340,"jesus",1120,340],
12:["",360,372,"",642,401,"",642,327],
13:["jesus",595,342,"",595,342,"andrew",830,365],
14:["john",461,366,"jesus",722,338,"",722,338],
15:["",588,382,"",588,382,"john",504,431],
16:["jesus",511,368,"james",677,388,"john",835,431],
17:[11,1001,322,"",1001,322,"",1001,322],
18:["",526,363,"elder",671,334,"man",829,399],
19:["",417,340,"",786,351,"",637,538],
20:["",368,373,"andrew",542,290,"jesus",758,361],
21:["",749,385,"",530,365,"",316,276],
22:["",452,432,"",564,347,"",719,354],
23:["",583,274,"elder",670,274,"",583,274],
24:["",534,411,"",703,374,"",640,232],
25:["",532,358,"",572,358,"john",679,366],
26:["",504,351,"",712,351,"jesus",814,361],
27:["jesus",550,342,"",550,342,"andrew",820,371],
28:["jesus",640,335,"",640,335,"",640,335],
29:["john",375,343,"james",602,274,"jesus",867,395],
30:["man",469,359,"jesus",645,333,"",779,401],
31:["man",293,363,"",650,198,6,1000,391],
32:["woman",466,380,"elder",583,305,"man",660,391],
33:["",560,370,"jesus",560,370,"",643,195],
34:["",505,198,"",656,200,"woman",831,311],
35:["",637,200,"",474,343,"",915,338],
36:["john",471,333,"andrew",704,342,"",704,342],
37:["",257,414,"",621,418,7,805,342],
38:["john",294,345,"",437,345,"",827,334],
39:["",519,379,7,875,409,"jesus",661,351],
40:[8,256,388,8,494,259,8,804,299],
41:["jesus",648,342,"john",418,370,"",810,351],
42:["andrew",525,408,"jesus",622,374,"",622,374]
}
const CONVERSATIONS=[13,14,26,27,28,32,36,42]
const ROLES={"jesus":0,"andrew":1,"james":2,"john":3,"woman":4,"elder":5,"jug":6,"child":7}
const SIZE=[75,110,53,85,67,85,105,105,98,162,67,65,286,278,93,84]

func setup(a):
	furniture=preload("furnishings.gd").new(a.station)
	if a.station==21: procession=preload("procession.gd").new()
	var row=LAYOUT[a.station]
	for i in 3: a.points[i]=Vector2(row[3*i+1],row[3*i+2])
	a.pos=Vector2(596,419)
	if a.station in [7,9,25,28]: a.pos=Vector2(550,446)
	if a.station in [26,32,41]: a.pos=Vector2(696,434)
	if a.station==33: a.pos=Vector2(560,370)
	if a.station in [34,35]: a.pos=Vector2(643,336)
	if a.station==22: a.pos=Vector2(564,438)
	if a.station==42: a.pos=Vector2(630,451)
	if a.station==12: a.pos=Vector2(642,460)
	if a.station==7: a.pos=Vector2(486,412)
	if a.station==7: a.points[0]=a.pos
	if a.station==15: a.pos=Vector2(753,337)
	if a.station==18: a.pos=Vector2(630,451)
	if a.station==21: a.pos=Vector2(664,455)
	if a.station==23: a.pos=Vector2(626,342)
	if a.station==24:
		upper=Upper.new()
		a.pos=Vector2(604,426)
	if a.station==25: a.pos=Vector2(608,422)
	if a.station==41: a.pos=Vector2(523,460)
	if a.station==17: a.pos=Vector2(793,325)
	if a.station==11: a.pos=Vector2(703,345)
	if a.station in [37,38]: a.pos=Vector2(439,381)
	if a.station==19: a.pos=Vector2(472,448)
	if a.station==40:
		a.home=Vector2(617,424)
		a.pos=Vector2(471,463)
	if a.station==31:
		a.pos=Vector2(205,399)
		a.home=a.pos

func draw_at(g,a,id,at,scale=1.0):
	if id is String and id=="man":
		disciple(g,a,3 if a.station==31 else 7,at)
		return
	if id is String:
		if id=="": return
		var idx=ROLES[id]
		cast.actor(g,a,Actors.FRIENDS if idx<4 else Actors.PEOPLE,idx%4,at,(184 if a.aboard else (112 if idx==0 else 105)),at.x<625)
		return
	var p=a.screen(at)
	var size=SIZE[id]*scale
	g.bubbles.body(p,size*0.9,size*0.84)
	var cell=OBJECTS.get_size()/4
	var src=Rect2(Vector2(id%4,floori(id/4.0))*cell,cell)
	g.draw_set_transform(p,0,Vector2(1,0.24))
	g.draw_circle(Vector2.ZERO,size*0.39,Color("5c301d44"))
	g.draw_set_transform(Vector2.ZERO)
	g.draw_texture_rect_region(OBJECTS,Rect2(p.x-size/2,p.y-size*0.94,size,size),src)

# Sample leaf clusters from the same canopy over the two fruit positions.
func leaves(g,a):
	var size=SIZE[12]*1.2
	var origin=a.screen(Vector2(634,304))-Vector2(size/2,size*0.94)
	var uv=PackedVector2Array([Vector2(27,1013),Vector2(42,998),Vector2(70,1001),Vector2(84,1020),Vector2(72,1041),Vector2(54,1056),Vector2(28,1044)])
	for center in [Vector2(134,1044),Vector2(239,1060)]:
		var vertices=PackedVector2Array()
		for v in uv: vertices.append(origin+(center+v-Vector2(55,1026)-Vector2(0,940.5))*size/313.5)
		var coords=PackedVector2Array()
		for v in uv: coords.append(v/1254.0)
		g.draw_polygon(vertices,PackedColorArray([Color.WHITE]),coords,OBJECTS)

func scene(g,a):
	var n=a.station
	match n:
		7:
			draw_at(g,a,"jesus",Vector2(550,318))
			draw_at(g,a,"john",Vector2(393,352))
			draw_at(g,a,"james",Vector2(755,313))
			if a.cleared.size()==3:
				var crowd=[Vector2(331,408),Vector2(403,452),Vector2(476,367),Vector2(546,448),Vector2(635,466),Vector2(727,431),Vector2(940,304)]
				for j in 7: disciple(g,a,j,crowd[j])
		9:
			draw_at(g,a,"jesus",speaker(a,0))
			draw_at(g,a,"elder",Vector2(508,229))
			draw_at(g,a,"woman",Vector2(762,227))
			if a.cleared.size()==3: draw_at(g,a,"child",Vector2(696,303))
		10:
			draw_at(g,a,12,Vector2(205,272))
			draw_at(g,a,1,Vector2(892,370))
		12: gathering(g,a)
		14:
			draw_at(g,a,"andrew",Vector2(347,307))
			draw_at(g,a,"james",Vector2(892,364))
		15:
			draw_at(g,a,"jesus",guide)
			draw_at(g,a,"james",Vector2(404,451))
		16:
			if a.cleared.size()==1:
				var p=a.screen(a.points[0])-Vector2(0,110)
				for j in 9: g.draw_circle(p,104-j*9,Color(1,0.94,0.68,0.07))
				draw_at(g,a,"elder",Vector2(393,325))
				disciple(g,a,3,Vector2(567,309))
				for j in 13:
					g.draw_circle(p+Vector2(j*38-228,47+sin(a.time*2+j)*22),62,Color(1,1,1,0.13))
		17:
			if a.cleared.size()>0:
				var p=a.screen(Vector2(999,346))
				var v=a.screen(Vector2(1024,369+sin(a.time*6)*3+12*int(a.cleared.size()==2)))
				g.draw_line(p,v,Color("fff2cc"),1.6)
				g.draw_circle(v,5,Color("fa7243"))
				g.draw_arc(v,17+4*sin(a.time*5),0,TAU,32,Color("affbef"),2)
		18:
			disciple(g,a,3,servant)
		21:
			procession.render(g,a)
			return
		19:
			draw_at(g,a,"woman",Vector2(891,314))
			if a.cleared.size()>=2:
				g.draw_texture_rect_region(furniture.ART,Rect2(a.screen(Vector2(890,314))-Vector2(17,52),Vector2(34,15)),Rect2(550,215,96,39))
		22:
			var morning=a.cleared.size()==3 or (a.cleared.size()==2 and a.feedback=="")
			draw_at(g,a,13 if morning else 12,Vector2(634,304),1.2)
			if not morning: leaves(g,a)
			draw_at(g,a,"jesus",Vector2(481 if morning else 533,291))
		30: disciple(g,a,5,Vector2(366,289))
		31:
			draw_at(g,a,"elder",Vector2(928,366))
			draw_at(g,a,"woman",Vector2(1071,362))
		24: upper.draw(g,a,self)
		29: draw_at(g,a,12,Vector2(288,310))
		28: draw_at(g,a,"john",Vector2(447,367))
		36:
			for i in 2: disciple(g,a,4+i,RETURNING[i])
			var door=a.screen(Vector2(163,194))
			if a.feedback=="" and a.cleared.size()<2:
				g.bubbles.add(door,26,"可选 · 门边线索" if not discovered else "已观察","E" if a.at_door() else "")
		39:
			preload("breakfast.gd").group(g,a)
			var net=net_position()
			var end=a.screen(net)
			var start=a.screen(Vector2(863,384)) if not a.pulling else a.screen(a.pos-Vector2(0,43))
			if haul<1: g.draw_line(start,end-Vector2(0,65),Color("a8773e"),4,true)
			draw_at(g,a,7,net,1.34)
			if haul<1:
				for j in 5:
					var wave=end+Vector2(-36+j*16,sin(a.time*5+j)*5-6)
					g.draw_line(wave,wave+Vector2(14,-2),Color("bcf7ec"),2,true)
		32,33:
			var fire=a.screen(Vector2(493,323))
			for j in range(12,0,-1):
				g.draw_circle(fire-Vector2(0,31),j*10+sin(a.time*6)*3,Color("ff8c2409"))
			draw_at(g,a,6,Vector2(493,323))
			if n==33:
				draw_at(g,a,"woman",Vector2(417,355))
				draw_at(g,a,"elder",Vector2(534,280))
				draw_at(g,a,"man",Vector2(709,366))
				cast.actor(g,a,Actors.FRIENDS,0,Vector2(725,238),108,a.cleared.size()<2 or pause_beat>0.43)
				draw_at(g,a,10,Vector2(356,321))
		37,38:
			if n==38 or not a.cleared.is_empty():
				var frames=preload("actor_frames.gd")
				frames.draw(g,Actors.FRIENDS,frames.region(false,0),a.screen(Vector2(1164,305)),102)
			disciple(g,a,2,Vector2(485,269))
			if n==37 and a.cleared.size()>=2:
				g.draw_line(a.screen(Vector2(612,460)),a.screen(Vector2(785,354)),Color("cc945a"),4,true)
			draw_at(g,a,"james",Vector2(694,302))
			if n==37: draw_at(g,a,"john",Vector2(354,286))
			for j in 3:
				disciple(g,a,[1,3,6][j],[Vector2(172,382),Vector2(585,325),Vector2(775,361)][j])
		41: draw_at(g,a,"jesus",guide)

		42:
			for i in 7: disciple(g,a,i,HILL_GROUP[i])
			draw_at(g,a,"john",Vector2(797,424))
			draw_at(g,a,"james",Vector2(866,366))
		40:
			draw_at(g,a,"jesus",shepherd(a))
			for i in a.cleared: draw_at(g,a,8,a.home+Vector2((i-1)*61,29),0.78)
			if a.carrying>=0: draw_at(g,a,8,a.pos-Vector2(a.face*50,0),0.8)
	furniture.draw(g,a)
	if n==26: draw_at(g,a,"john",companion)
	for i in 3:
		if (n==41 and i==0) or (n==39 and i==1): continue
		if n==17 and a.cleared.size()>0: continue
		if i==a.carrying or (i in a.cleared and n in [10,40]): continue
		var id=LAYOUT[n][3*i]
		var at=actor_feet(a,i) if id is String else a.points[i]-Vector2(0,10)
		if n==33 or (n==9 and i==0): continue
		if n==37 and i==2 and a.cleared.size()<2: continue
		if n==40 and i==1: draw_at(g,a,8,at+Vector2(46,-20),0.8)
		draw_at(g,a,id,at,0.7 if n==40 and i==0 else 1.0)

# Peter is the playable twelfth member. Jesus stands apart at the head of the group.
const HILL_GROUP=[Vector2(395,306),Vector2(488,282),Vector2(338,373),Vector2(409,433),
	Vector2(780,280),Vector2(858,304),Vector2(742,368)]
const DISCIPLES=preload("art/disciples.png")
const COMPANIONS=[
	Vector2(490,282),Vector2(543,304),Vector2(457,350),Vector2(505,381),
	Vector2(741,305),Vector2(793,280),Vector2(840,328),Vector2(796,360),
	Vector2(728,409),Vector2(566,416),Vector2(854,403)]
func gathering(g,a):
	if leaving<1:
		var drift=sin(a.time*1.6)*8
		for i in 3:
			cast.actor(g,a,Actors.PEOPLE,i,Vector2(360-38*i+drift-leaving*(300+35*i),333-30*i),98)
	draw_at(g,a,"jesus",speaker(a,2))
	for i in COMPANIONS.size():
		var at=COMPANIONS[i]
		if i>=8:
			draw_at(g,a,["andrew","john","james"][i-8],at)
			continue
		disciple(g,a,i,at)

func disciple(g,a,i,at):
	var cell=DISCIPLES.get_size()/Vector2(4,2)
	var pos=a.screen(at)
	g.draw_set_transform(pos,0,Vector2(1,0.28))
	g.draw_circle(Vector2.ZERO,24,Color("62341866"))
	g.draw_set_transform(pos,0,Vector2(-1 if at.x<640 else 1,1))
	var h=(172 if a.aboard else 114)+sin(a.time*2+i)
	g.bubbles.body(pos,h*0.94,h*0.48)
	g.draw_texture_rect_region(DISCIPLES,Rect2(-h/2,-h*0.947,h,h),Rect2(Vector2(i%4,i/4)*cell,cell))
	g.draw_set_transform(Vector2.ZERO)

# Hints point at the rendered prop or speaker, independently of the walkable approach.
func prompt(g,a,i,label,key):
	var n=a.station
	var anchor=a.points[i]
	var id=LAYOUT[n][3*i]
	var height=5.0
	var width=36.0
	var slot=-1
	match n:
		18,20,39:
			if i==0: slot=0
		19:
			if i<2: slot=i
		23:
			if i!=1: slot=0
		25:
			if i<2: slot=0
	if slot>=0:
		var row=furniture.items[slot]
		var src=furniture.FRAMES[row[0]]
		width=row[3]*a.zoom
		anchor=Vector2(row[1],row[2])
		height=width*src.size.y/src.size.x*0.94
		if n==25:
			anchor.x=a.points[i].x
			width*=0.45
	elif speaker(a,i)!=null:
		anchor=speaker(a,i)
		height=106*a.body_scale
		width=52*a.body_scale
	elif id is int and not (n==17 and i>0):
		anchor.y-=10
		height=SIZE[id]*0.91
		if n==40 and i==0: height*=0.7
		width=height
	if n==18 and i==2: label="听两位仆人说话"
	if n==21 and i==0:
		height=156
		width=130
	if n==24 and i==0:
		anchor=upper.carrier
		height=146
	if n==23: anchor=watch_feet()[i%2]
	if n==26 and i==1 and companion!=TABLE_END: label="跟上同伴"
	if n==39 and i==1:
		anchor=net_position()
		height*=1.34
		width*=1.34
	if n==24 and i==1:
		anchor=Upper.HOST
		height=103
	if n==24 and i==2: anchor=Upper.STAIRS
	if n==31 and i==1 or n==33 and i==2: anchor=Vector2(643,138)
	if n==19 and i==2: anchor=Vector2(637,568)
	if n==37 and i==0: anchor=Vector2(245,434)
	if n==35 and i>0: anchor.y=259
	if n==22:
		anchor=Vector2(634,304)
		height=275 if i!=2 else 12
		width=128
	g.bubbles.add(a.screen(anchor),height,label,key,width)
