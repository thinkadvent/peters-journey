extends RefCounted

const Cast=preload("market.gd")
const Frames=preload("actor_frames.gd")
const Furniture=preload("furnishings.gd")

# Background figures have no new interaction targets.
static func figure(g,a,sheet,index,at,h,right=false):
	var p=a.screen(at)
	g.bubbles.body(p,h,h*0.48)
	g.draw_set_transform(p,0,Vector2(1,0.26))
	g.draw_circle(Vector2.ZERO,h*0.24,Color("4e2e2066"))
	g.draw_set_transform(p,0,Vector2(-1 if right else 1,1))
	Frames.draw(g,sheet,Frames.region(sheet==Cast.PEOPLE,index),Vector2.ZERO,h+sin(a.time*2+at.x))
	g.draw_set_transform(Vector2.ZERO)

static func scene(g,a):
	var step=a.cleared.size()
	match a.station:
		5:
			# Sundown, after the healing. Keep the rug free for the guests.
			g.draw_rect(Rect2(-a.margin,Vector2(1280,720)+2*a.margin),Color("8a413428"))
			figure(g,a,Cast.FRIENDS,0,Vector2(552,366),106,true)
			figure(g,a,Cast.PEOPLE,0,Vector2(704+15*sin(a.time*0.85),364),97)
			var lamp=a.screen(Vector2(395,375))
			for i in 5:
				g.draw_circle(lamp-Vector2(0,58),18+i*12+sin(a.time*7)*2,Color("ffe09c18"))
			g.draw_texture_rect_region(Furniture.ART,Rect2(lamp-Vector2(19,73),Vector2(38,73)),Furniture.FRAMES[3])
		6:
			var x=clampf(a.pos.x-112,244,807)
			for i in 2:
				var foot=Vector2(x-i*55,clampf(a.pos.y+26+i*14,304,387))
				if foot.distance_to(a.pos)>46:
					figure(g,a,Cast.PEOPLE,i+1,foot,92+int(a.moving)*absf(sin(a.time*12+i))*4,true)
		7:
			if step==0: speech(g,a.screen(Vector2(550,318)),a.time)
		9: bedside(g,a,step)
		10: hillside(g,a,step)
		11: waves(g,a,step)
		12:
			if step==2: speech(g,a.screen(Vector2(642,269)),a.time)
			if step==1 and a.feedback=="":
				for i in 6:
					var foot=a.screen(Vector2(602+i*8,419-i*9+(i%2)*9))
					g.draw_set_transform(foot,0.45,Vector2(0.54,1))
					g.draw_circle(Vector2.ZERO,8,Color("804523bb"))
					g.draw_circle(Vector2(0,11),4,Color("804523bb"))
				g.draw_set_transform(Vector2.ZERO)
			if step==1 and a.staging.leaving<1:
				for i in 8:
					var p=a.screen(Vector2(361-i*22,339+(i%2)*6))
					g.draw_set_transform(p,0,Vector2(1,0.4))
					g.draw_circle(Vector2.ZERO,6,Color(0.38,0.19,0.09,0.45*(1-a.staging.leaving)))
				g.draw_set_transform(Vector2.ZERO)

static func speech(g,p,t):
	for i in 3:
		var angle=-0.43+i*0.43
		var v=Vector2.RIGHT.rotated(angle)
		var start=p+Vector2(27,-82)+v*6
		var end=start+v*(10+3*sin(t*5))
		g.draw_line(start,end,Color("864323"),6,true)
		g.draw_line(start,end,g.GOLD,3,true)

static func bedside(g,a,step):
	# A woven sleeping mat stays beside the child once she gets up.
	var p=a.screen(Vector2(691,273))
	g.draw_set_transform(p,0.09)
	g.draw_rect(Rect2(-50,-15,100,40),Color("753b23"))
	g.draw_rect(Rect2(-48,-13,96,35),Color("d29654"))
	for i in 22:
		g.draw_line(Vector2(-44+i*4,-11),Vector2(-44+i*4,20),Color("ffe0a572"),2)
	for x in [-42,38]: g.draw_rect(Rect2(x,-13,5,35),Color("97392e"))
	g.draw_rect(Rect2(-37,-12,23,27),Color("ffedc6"))
	if step<3:
		g.draw_set_transform(p+Vector2(36,6),-PI/2+0.09)
		Frames.draw(g,Cast.PEOPLE,Frames.region(true,3),Vector2.ZERO,72)
		g.draw_set_transform(p,0.09)
		g.draw_rect(Rect2(-10,-13,45,33),Color("438084"))
		g.draw_rect(Rect2(-9,-13,5,33),Color("ffdf99"))
	g.draw_set_transform(Vector2.ZERO)
	if step==3:
		g.draw_texture_rect_region(Furniture.ART,Rect2(p+Vector2(57,24),Vector2(42,18)),Rect2(550,215,96,39))

static func hillside(g,a,step):
	figure(g,a,Cast.FRIENDS,0,Vector2(619,298),110)
	figure(g,a,Cast.FRIENDS,1,Vector2(549,300),101,true)
	figure(g,a,Cast.PEOPLE,3,Vector2(500,309),69,true)
	for i in 2:
		for j in 4:
			var at=Vector2(345+i*425+j*36,271+28*(j%2))
			figure(g,a,Cast.PEOPLE,j,at,58 if j==3 else 79,i==0)
	for i in 2:
		figure(g,a,Cast.FRIENDS,2+i,Vector2(422+i*303,363),95,i==0)
	# Each collection area represents several disciples' work.
	for i in range(step*4):
		var at=Vector2(495+(i%6)*43,334+floori(i/6.0)*29)
		a.staging.draw_at(g,a,0,at,0.72)

static func waves(g,a,step):
	for i in 4:
		a.staging.disciple(g,a,i,Vector2(200+i*108,281+(i%2)*90))
	for i in 17:
		var x=945+fposmod(i*71-a.time*(67 if step==2 else 39),355)
		var p=a.screen(Vector2(x,144+i*93%423+sin(a.time*3+i)*4))
		g.draw_set_transform(p,-0.13,Vector2(1,0.31))
		g.draw_arc(Vector2.ZERO,22+i%4*6,0.35,2.76,18,Color("baf4ff96"),4,true)
	g.draw_set_transform(Vector2.ZERO)
	var feet=a.screen(a.staging.actor_feet(a,2))
	g.draw_set_transform(feet,0,Vector2(1,0.26))
	for i in 2:
		var t=fmod(a.time+i*0.5,1.0)
		g.draw_arc(Vector2.ZERO,25+t*42,0,TAU,40,Color(0.78,0.98,1,1-t),4,true)
	g.draw_set_transform(Vector2.ZERO)
