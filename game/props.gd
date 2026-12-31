extends RefCounted

# Indexed by story station, then the three interactive objects in quests.gd.
const SET = [
	[],[],[],
	["rope","boat","net"], ["james","fishnet","boat"],
	["elder","woman","child"], ["gate","steps","tree"],
	["peter","andrew","man"], ["cloth","voice","woman"],
	["peter","james","john"], ["grass","tree","rock"],
	["boat","wave","jesus"], ["woman","friends","peter"],
	["heart","voice","hurt"], ["crowd","jesus","peter"],
	["rock","rocks","boulder"], ["star","cloud","path"],
	["hook","rope","coin"], ["bill","cancel","note"],
	["lamp","bread","gate"], ["net","friends","star"],
	["donkey","leaf","gate"], ["leaf","branch","root"],
	["sunset","moon","sun"], ["water","elder","house"],
	["towel","bowl","john"], ["peter","john","jesus"],
	["hurt","pray","friends"], ["path","heart","note"],
	["tree","wind","steps"], ["blade","stop","sheath"],
	["man","gate","fire"], ["fire","woman","voice"],
	["rooster","jesus","heart"], ["boulder","tomb","note"],
	["tomb","towel","cloth"], ["sun","peter","blank"],
	["night","boat","net"], ["jesus","cloth","wave"],
	["fire","fishnet","meal"], ["lamb","flock","sheep"],
	["path","john","jesus"], ["steps","book","friends"]
]
const FRIENDS=preload("art/friends.png")
const CROWD=preload("art/villagers.png")
const INK="3b2023"
const DARK="693438"
const WOOD="a4522c"
const HONEY="e7983e"
const GOLD="ffd260"
const PALE="fff4c6"
const RED="e44533"
const BLUE="226397"
const SKY="75dfea"
const MOSS="18634e"
const LEAF="68aa43"
var g

func block(x,y,w,h,c):
	g.draw_rect(Rect2(x,y,w,h),Color(c))

func orb(x,y,r,c):
	g.draw_circle(Vector2(x,y),r,Color(c))

func shape(points,c):
	var vertices=PackedVector2Array()
	for n in range(0,points.size(),2):
		vertices.append(Vector2(points[n],points[n+1]))
	g.draw_colored_polygon(vertices,Color(c))

func stroke(points,c,width=1):
	var vertices=PackedVector2Array()
	for n in range(0,points.size(),2):
		vertices.append(Vector2(points[n],points[n+1]))
	g.draw_polyline(vertices,Color(c),width,false)

func gem(x,y,r,c):
	shape([x,y-r,x+r,y,x,y+r,x-r,y],c)

func person(id,x=0,h=30):
	if id=="peter":
		g.draw_texture_rect(g.HERO,Rect2(x-h*0.45,15-h,h*0.90,h),false)
		return
	var index=["jesus","andrew","james","john","woman","elder","water","man","child"].find(id)
	if index<0: return
	var sheet=FRIENDS if index<4 else CROWD
	if id=="child":
		h=22
		index=7
	var w=sheet.get_width()/4.0
	g.draw_texture_rect_region(sheet,Rect2(x-h*0.29,16-h*1.1,h*0.58,h*1.18),Rect2(w*(index%4),0,w,sheet.get_height()))

func draw(canvas,station:int,i:int,p:Vector2):
	if station<3 or station>=SET.size(): return
	g=canvas
	var k=SET[station][i]
	g.draw_set_transform(p-Vector2(0,3),0,Vector2(1,0.26))
	orb(0,0,33,"5127284a")
	g.draw_set_transform(p-Vector2(0,40),0,Vector2(2.5,2.5))
	match k:
		"friends","crowd":
			person("andrew" if k=="friends" else "woman",-8,23)
			person("john" if k=="friends" else "elder",8,25)
			person("james" if k=="friends" else "man",0,28)
		"net","fishnet","boat","night","wave","rope","hook","coin","bowl","meal","bread":
			fishing(k)
		"branch","root","leaf","grass","tree","rock","rocks","boulder","tomb","steps","path","sun","sunset","moon","wind","cloud","star":
			nature(k)
		"lamp","fire","gate","house","heart","hurt","voice","cloth","towel","blade","stop","sheath","pray","blank","note","bill","cancel","book":
			objects(k)
		"sheep","lamb","flock","donkey","rooster":
			animals(k)
		_:
			person(k)
	g.draw_set_transform(Vector2.ZERO)
	g=null

func fish(x,y):
	shape([x-11,y-4,x-5,y-2,x,y-5,x+6,y-4,x+10,y,x+6,y+4,x,y+4,x-5,y+2,x-11,y+4],INK)
	shape([x-10,y-2,x-5,y,x,y-4,x+5,y-3,x+8,y,x+5,y+3,x,y+3,x-5,y+1,x-10,y+2],BLUE)
	shape([x-5,y+1,x,y-2,x+6,y-1,x+7,y+1,x,y+3],SKY)
	block(x,y+1,5,1,PALE)
	orb(x+5,y-1,1,INK)

func fishing(k):
	match k:
		"boat","night":
			if k=="night": nature("moon")
			stroke([-15,12,-9,11,-2,13,10,11,15,12],BLUE,3)
			block(-3,-14,2,22,INK)
			shape([-2,-14,12,1,10,3,-2,3],INK)
			shape([0,-10,10,1,0,2],HONEY if k=="night" else PALE)
			shape([-16,2,-4,5,9,4,16,0,12,9,7,12,-10,12],INK)
			shape([-13,5,-5,7,10,6,13,4,10,9,-9,10],WOOD)
			stroke([-13,5,-4,7,9,6,13,4],GOLD,1.4)
		"net","fishnet":
			shape([-14,11,-6,-9,4,-10,14,9,10,13,-10,14],INK)
			shape([-12,10,-5,-8,3,-9,12,9,9,11,-9,12],WOOD)
			for n in 5:
				stroke([-5+n*2,-8,10-n*5,11],GOLD)
				stroke([3-n*2,-8,-10+n*5,11],PALE)
			for n in 5:
				orb(-12+n*6,11-abs(n-2),2,INK)
				orb(-12+n*6,10-abs(n-2),1.4,HONEY)
			stroke([-7,-8,-3,-14,2,-14,5,-8,-7,-8],INK,3)
			stroke([-7,-8,-3,-14,2,-14,5,-8,-7,-8],GOLD,1)
			if k=="fishnet": fish(0,3)
		"hook":
			orb(3,-10,5,INK)
			orb(3,-10,3,GOLD)
			orb(3,-10,1,INK)
			for w in [6,3]:
				stroke([3,-7,6,6,3,11,-3,12,-9,7,-8,0],INK if w==6 else SKY,w)
			shape([-11,1,-7,-5,-3,3],INK)
			gem(-7,0,2,PALE)
		"rope","coin":
			for n in range(13,2,-3):
				orb(0,1,n,INK)
				orb(0,0,n-1,HONEY)
				g.draw_arc(Vector2.ZERO,n-2,3.14,5.4,16,PALE,1.25)
			if k=="coin":
				orb(0,0,10,"74859d")
				orb(0,-1,8,"c4d1d7")
				gem(0,0,6,"697782")
				gem(1,-1,4,PALE)
			else:
				stroke([0,0,2,12,13,13,14,9],INK,4)
				stroke([0,0,2,12,13,13,14,9],GOLD,2)
		"wave","bowl":
			if k=="wave":
				shape([-15,11,-9,3,-7,-6,-1,-12,8,-11,13,-4,6,-6,2,1,7,7,15,8,13,13],BLUE)
				shape([-11,8,-5,-6,1,-11,8,-10,11,-6,5,-8,-1,-3,-2,4],SKY)
				stroke([-9,3,-5,-7,1,-11,8,-10,11,-6],PALE,2)
				orb(9,1,2,SKY)
			else:
				shape([-16,-3,16,-3,12,9,6,13,-7,13,-13,8],INK)
				shape([-14,-2,14,-2,10,8,5,11,-6,11,-11,7],WOOD)
				block(-13,0,26,3,GOLD)
			stroke([-13,3 if k=="bowl" else 12,-4,4 if k=="bowl" else 10,6,4 if k=="bowl" else 11,13,3 if k=="bowl" else 9],PALE,1)
			if k=="bowl":
				shape([-15,-3,-9,-7,9,-7,15,-3,10,0,-10,0],GOLD)
				shape([-12,-3,-7,-6,7,-6,12,-3,7,-1,-8,-1],SKY)
		"meal","bread":
			for p in [Vector2(4,0),Vector2(-5,4)]:
				orb(p.x,p.y,10,INK)
				orb(p.x,p.y,9,WOOD)
				orb(p.x-1,p.y-2,7,HONEY)
				for j in 3:
					stroke([p.x-6+j*4,p.y,p.x-4+j*4,p.y-5],PALE,1.5)
			if k=="meal": fish(4,8)

func nature(k):
	match k:
		"steps":
			for i in 3:
				var x=3 if i%2 else -5
				var y=11-i*10
				orb(x,y,3,DARK)
				orb(x,y-5,4,INK)
				orb(x,y-5,3,WOOD)
				for j in 3: orb(x-3+j*3,y-9,1,INK)
		"tree","grass","leaf","branch","root":
			if k=="tree":
				block(-4,-2,8,16,INK)
				block(-2,0,4,13,WOOD)
				for x in [-7,7,0]:
					var y=-7 if x==0 else -1
					orb(x,y,9,INK)
					orb(x,y,8,MOSS)
					orb(x-1,y-2,6,LEAF)
					block(x-4,y-5,5,2,"bbde57")
			elif k=="grass":
				for x in [-11,1,9]:
					shape([x,13,x-7,-3,x,-1,x+2,-10,x+5,-3,x+9,-8,x+5,12],MOSS)
					shape([x+1,11,x+2,-7,x+4,4,x+7,-3,x+4,10],LEAF)
					orb(x,-7,3,PALE)
					orb(x,-7,1,HONEY)
			else:
				for w in [4,2]:
					var c=INK if w==4 else WOOD
					if k=="root":
						stroke([-2,-9,-3,4,-13,11,-16,10],c,w)
						stroke([1,-10,2,6,11,6,15,12],c,w)
						stroke([0,0,-1,14],c,w)
					else:
						stroke([-11,13,1,0,9,-13],c,w)
						stroke([-4,6,-7,-5,-12,-9],c,w)
						stroke([2,-1,11,-2,14,-7],c,w)
				if k=="leaf":
					for v in [Vector2(-8,-7),Vector2(5,-8),Vector2(10,1),Vector2(-4,6)]:
						orb(v.x,v.y,5,MOSS)
						orb(v.x-1,v.y-2,4,LEAF)
						block(v.x-3,v.y-4,4,2,"cbea77")
		"rock","rocks","boulder","tomb":
			shape([-16,10,-13,-3,-5,-10,7,-11,14,-4,16,9,6,13,-10,12],INK)
			shape([-14,8,-11,-3,-5,-9,6,-10,12,-3,14,8,6,11,-10,10],"80675c")
			shape([-14,8,-11,-3,-5,-9,6,-10,2,2,-8,7],"be9978")
			shape([-11,-3,-5,-9,6,-10,9,-5,-5,-3],"ffe2aa")
			if k=="rocks":
				orb(9,8,6,DARK)
				orb(9,6,5,"cda37c")
			elif k=="boulder":
				orb(0,0,14,INK)
				orb(0,0,13,"936653")
				orb(-2,-2,11,"c89e78")
				g.draw_arc(Vector2(-2,-2),10,3,5,16,PALE,2)
			elif k=="tomb":
				orb(-2,3,7,INK)
				block(-9,3,14,9,INK)
				orb(10,7,7,DARK)
				orb(10,6,6,"e4ba8c")
				block(-12,12,17,2,PALE)
		"path":
			shape([-17,13,-7,-6,1,4,8,-12,17,13],MOSS)
			shape([-15,11,-7,-4,-1,8,8,-10,16,11],LEAF)
			shape([-8,14,1,7,-3,3,5,0,1,4,6,7,3,14],PALE)
		"sun","sunset","star":
			for n in 8:
				var offset=Vector2.RIGHT.rotated(n*PI/4)*13
				gem(offset.x,offset.y,2,GOLD)
			if k=="star":
				shape([0,-15,4,-4,12,0,4,4,0,15,-4,4,-12,0,-4,-4],HONEY)
				gem(0,0,8,PALE)
			else:
				orb(0,0,10,RED if k=="sunset" else WOOD)
				orb(0,0,9,HONEY if k=="sunset" else GOLD)
				orb(-2,-3,5,GOLD if k=="sunset" else PALE)
				block(-14,6 if k=="sunset" else 11,28,3,MOSS)
		"moon":
			orb(0,-1,13,"182b52")
			orb(-2,-1,10,PALE)
			orb(2,-4,9,"182b52")
			gem(6,-3,3,GOLD)
		"wind":
			for i in 3:
				var y=-7+i*7
				stroke([-14+i*2,y,8-i*2,y,12-i*2,y-3,9-i*2,y-5],BLUE,4)
				stroke([-14+i*2,y,8-i*2,y,12-i*2,y-3,9-i*2,y-5],PALE,2)
		"cloud":
			for x in [-8,8,0]:
				var y=-3 if x==0 else 2
				orb(x,y,8,BLUE)
				orb(x,y-1,7,SKY)
				orb(x,y-2,6,PALE)
			block(-9,1,18,6,PALE)

func objects(k):
	match k:
		"gate","house":
			block(-13,-9,26,23,INK)
			block(-11,-8,22,20,"d68b55")
			for i in 4:
				block(-11,-8+i*5,22,1,PALE)
			block(-15,-13,30,6,INK)
			block(-14,-12,28,3,GOLD)
			orb(0,3,7,INK)
			block(-7,3,14,11,INK)
			if k=="house":
				block(-6,3,12,9,WOOD)
				orb(3,7,1,GOLD)
				block(-9,-8,5,5,DARK)
				block(4,-8,5,5,DARK)
		"fire","lamp":
			stroke([-11,7,12,13],INK,5)
			stroke([-12,13,11,7],INK,5)
			stroke([-11,7,12,13],WOOD,3)
			stroke([-12,13,11,7],HONEY,3)
			shape([-7,8,-11,1,-8,-8,-5,-3,1,-15,5,-4,9,-9,11,2,7,8],RED)
			shape([-6,7,-7,-2,-3,2,0,-9,4,2,6,-2,6,6],GOLD)
			gem(0,4,4,PALE)
			if k=="lamp":
				shape([-16,0,12,0,8,12,-6,12],INK)
				shape([-13,1,10,1,6,10,-5,10],HONEY)
				block(-8,2,16,2,PALE)
		"heart","hurt":
			for n in [-6,6]:
				orb(n,-4,9,INK)
				orb(n,-4,7,RED)
				block(n-4,-9,5,2,"ffae79")
			shape([-14,0,0,15,14,0],INK)
			shape([-12,-1,0,12,12,-1],RED)
			if k=="hurt": stroke([0,-10,-3,-3,2,0,-2,7],INK,3)
		"voice":
			block(-15,-11,30,21,INK)
			block(-13,-9,26,17,PALE)
			shape([-9,7,-9,15,1,7],INK)
			for i in 5:
				var h=[2,5,7,3,1][i]
				block(-9+i*4,-h,2,2*h,BLUE)
		"cloth","towel":
			var c=PALE if k=="towel" else SKY
			shape([-13,-7,6,-12,13,-7,15,9,-6,14,-14,10],INK)
			shape([-11,-6,5,-10,11,-6,13,7,-6,12,-12,9],c)
			stroke([-11,-6,-4,-2,11,-6],BLUE,1.5)
			stroke([-11,6,-5,9,12,4],WOOD,2)
			stroke([-4,-2,-5,11],BLUE,1.5)
		"blade","sheath":
			stroke([-11,12,11,-12],INK,8)
			stroke([-11,12,11,-12],SKY if k=="blade" else WOOD,5)
			stroke([-5,4,11,-13],PALE if k=="blade" else HONEY,1.5)
			stroke([-12,0,0,12],INK,5)
			stroke([-12,0,0,12],GOLD,3)
			orb(-11,12,3,HONEY)
		"stop","pray":
			if k=="stop": orb(0,0,15,RED)
			for j in 2:
				var x=-5+j*10
				block(x-4,-10,9,23,INK)
				block(x-3,-9,7,19,"f6b268")
				block(x-4,7,9,6,BLUE)
				block(x-2,-12,4,7,PALE)
			if k=="pray": gem(0,-11,4,GOLD)
		_:
			block(-11,-12,22,25,INK)
			block(-9,-11,18,22,PALE)
			for y in [-13,10]:
				block(-14,y,28,5,DARK)
				block(-13,y,25,3,HONEY)
				block(-12,y,23,1,GOLD)
			if k!="blank":
				for n in (2 if k=="note" else 4):
					block(-6,-6+n*4,12-n%2*4,2,WOOD)
			if k=="cancel":
				stroke([-8,2,-2,7,13,-9],MOSS,4)
			if k=="book": block(3,-12,4,15,RED)

func animals(k):
	if k=="rooster":
		shape([0,7,-13,1,-16,-10,-6,-6,5,2],MOSS)
		block(-3,6,3,9,WOOD)
		block(5,6,3,9,WOOD)
		orb(0,1,10,INK)
		orb(0,1,9,HONEY)
		orb(7,-6,6,PALE)
		orb(8,-7,1.4,INK)
		orb(6,-12,3,RED)
		orb(10,-11,2,RED)
		shape([12,-7,17,-4,12,-3],HONEY)
		orb(-3,1,6,WOOD)
		return
	if k=="flock":
		for x in [-8,7]:
			orb(x,-6,8,INK)
			orb(x,-6,7,PALE)
			orb(x+3,-7,4,DARK)
			orb(x+4,-8,1,PALE)
	for x in [-8,5]:
		block(x,5,3,10,INK)
	for x in [-7,-1,5]:
		orb(x,1,8,INK)
		orb(x,1,7,"a78a75" if k=="donkey" else PALE)
	if k=="donkey":
		stroke([6,-6,1,-14],DARK,4)
		stroke([9,-6,12,-14],DARK,4)
		block(-9,-6,12,8,RED)
		block(-9,0,12,2,GOLD)
	var y=-5 if k=="donkey" else 0
	orb(9,y,7,INK)
	orb(9,y,6,"876253")
	orb(11,y-1,1.4,PALE)
	orb(13,y+4,3,"d9b795")
