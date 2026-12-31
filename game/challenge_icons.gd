extends RefCounted

const Props = preload("props.gd")
const HILL = preload("art/hill.png")
const FOAM = Color("b2faea")
const GOLD = Color("ffce67")
const INK = Color("301f29")

static func draw(g,i,x,pulse):
	var origin := Vector2(x,233)
	g.draw_set_transform(origin)
	match i:
		3: race(g,origin,pulse)
		4: storm(g,origin,pulse)
		5: trail(g,origin,pulse)
		6: share(g,origin,pulse)
	g.draw_set_transform(Vector2.ZERO)

static func race(g,origin,t):
	for row in 16:
		g.draw_rect(Rect2(0,row*11,270,11),Color("195671").lerp(Color("38a89e"),row/16.0))
	for j in 36:
		var p := Vector2(5+fposmod(j*123-t*80,230),6+j*71%164)
		g.draw_line(p,p+Vector2(10+j%23,0),Color("bffffb55"),2)
	for j in 7:
		var p := Vector2(23+37*j,88)
		g.draw_circle(p,5,Color("134759"))
		g.draw_circle(p-Vector2(0,1),4,GOLD)
	for lane in 2:
		var pos := Vector2(112+44*lane+17*sin(t*2+lane*3),44+lane*88)
		var cloth := GOLD if lane else Color("f38162")
		g.draw_set_transform(origin+pos)
		for side in [-1,1]:
			g.draw_line(Vector2(-35,side*10),Vector2(-80,side*21),FOAM,2)
			g.draw_line(Vector2(-36,side*6),Vector2(-68,side*11),Color("ffffff88"),3)
		var art = Props.new()
		art.g = g
		art.shape([-54,-10,-32,-18,28,-18,63,0,28,18,-32,18,-54,10],Props.INK)
		art.shape([-51,-8,-32,-15,28,-15,57,0,28,15,-32,15,-51,8],Props.HONEY)
		art.shape([-47,-6,-28,-12,26,-12,48,0,26,12,-28,12,-47,6],Props.DARK)
		for dx in [-33,-6,21]: art.block(dx,-14,6,28,Props.GOLD)
		for side in [-1,1]:
			var tip := Vector2(-12+side*18*cos(t*6+lane),side*36)
			g.draw_line(Vector2.ZERO,tip,INK,5)
			g.draw_line(Vector2.ZERO,tip,GOLD,3)
			g.draw_line(tip*0.72,tip,cloth,7)
		g.draw_circle(Vector2.ZERO,11,cloth)
		g.draw_circle(Vector2(-3,0),8,INK)
		art.g = null

static func storm(g,origin,t):
	g.draw_rect(Rect2(0,0,270,176),Color("182e51"))
	g.draw_circle(Vector2(213,35),21,Color("e5efff"))
	g.draw_circle(Vector2(205,30),19,Color("182e51"))
	for j in 16:
		var p := Vector2(5+fposmod(j*74+t*100,225),12+j*31%85)
		g.draw_line(p,p+Vector2(32,-6),Color("bdebf977"),2)
	for layer in 3:
		if layer == 2:
			g.draw_set_transform(origin+Vector2(135,104+5*sin(3*t)),0.23*sin(t*2))
			var art = Props.new()
			art.g = g
			art.shape([-96,-21,-44,-7,42,-7,96,-27,68,26,-69,26],Props.INK)
			art.shape([-88,-16,-44,-3,42,-3,88,-21,65,21,-65,21],Props.WOOD)
			art.stroke([-88,-14,-44,-1,42,-1,88,-19],Props.GOLD,5)
			art.stroke([-76,2,-44,10,42,10,76,0],Props.HONEY,3)
			art.g = null
			g.draw_texture_rect(g.HERO,Rect2(-26-24*sin(t*2),-61,52,58),false)
			g.draw_set_transform(origin)
		for j in 54:
			var y := roundi(79+27*layer+10*sin(j*0.24-3*t+layer))
			g.draw_rect(Rect2(5*j,y,5,176-y),[Color("325577"),Color("248198"),Color("155675")][layer])
			g.draw_rect(Rect2(5*j,y,5,3),FOAM)

static func trail(g,origin,t):
	g.draw_texture_rect(HILL,Rect2(0,0,270,176),false)
	g.draw_rect(Rect2(0,0,270,176),Color("123e4199"))
	for j in 6:
		var p := Vector2(20+j*20,144-j*8+7*sin(j*1.4))
		for side in [-1,1]:
			var q := p+Vector2(side*2,side*4)
			g.draw_line(q,q+Vector2(9,-4),FOAM if int(t*5)%6==j else GOLD,5)
	var art = Props.new()
	art.g = g
	g.draw_set_transform(origin+Vector2(187,130),0,Vector2(1,0.22))
	art.orb(0,0,46,"31202177")
	g.draw_set_transform(origin+Vector2(187,84-8*absf(sin(t*3))),0,Vector2(-3,3))
	art.animals("lamb")
	art.block(5,4,7,2,Props.RED)
	art.orb(10,7,1.6,Props.GOLD)
	art.orb(6,-5,2.6,Props.DARK)
	art.orb(6,-5,1.4,"ffad91")
	art.g = null

static func share(g,origin,t):
	g.draw_rect(Rect2(0,0,270,176),Color("542f2b"))
	for j in 8:
		g.draw_rect(Rect2(0,j*22,270,20),Color("884832") if j%2 else Color("77422f"))
	g.draw_rect(Rect2(12,0,246,176),Color("16464c"))
	for x in [19,251]:
		g.draw_dashed_line(Vector2(x,3),Vector2(x,173),GOLD,3,6)
	for x in [65,135,205]:
		g.draw_circle(Vector2(x,118),33,INK)
		g.draw_circle(Vector2(x,115),32,Color("f7cc94"))
		g.draw_circle(Vector2(x,115),26,Color("9f5b3b"))
		g.draw_circle(Vector2(x,115),23,Color("ecd19e"))
	for j in 5:
		var p := Vector2(65+j*70,115) if j<3 else Vector2(101+(j-3)*68,42)
		p.y -= 7*maxf(0,sin(t*3-j))
		g.draw_set_transform(origin+p,-0.18)
		g.draw_circle(Vector2(0,2),23,INK)
		g.draw_circle(Vector2.ZERO,22,Color("bc5f29"))
		g.draw_circle(Vector2(-1,-3),20,Color("f4a343"))
		for x in [-10,0,10]:
			g.draw_line(Vector2(x-3,4),Vector2(x+3,-10),Color("fff1af"),4,true)
	var art = Props.new()
	art.g = g
	for side in [-1,1]:
		g.draw_set_transform(origin+Vector2(135+88*side,44+3*sin(t*3+side)),0,Vector2(-side*1.95,2.6))
		art.fish(0,0)
	art.g = null
