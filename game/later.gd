extends RefCounted

const Garments=preload("garments.gd")

# Staging uses these same feet for the actor, prompt and proximity check.
static func prayer(a):
	var s=a.staging
	var step=a.cleared.size()
	var away=Vector2(729,208)
	var visits=[Vector2(421,305),Vector2(562,294),Vector2(823,378)]
	if step>=3: return visits[2]
	var start=away if step==0 else visits[step-1]
	var t=s.leaving
	if step==2 and a.pos.distance_to(a.points[2])<60: return visits[2]
	var foot=start.lerp(away,smoothstep(0.0,1.1,t))
	return foot.lerp(visits[step],smoothstep(1.5,2.9,t))

static func guide(a):
	var start=Vector2(293,329)
	if a.cleared.is_empty(): return start
	var t=1.0 if a.cleared.size()>1 else smoothstep(0.0,2.0,a.staging.leaving)
	return start.lerp(Vector2(602,205),t)-Vector2(0,sin(t*PI)*64)

static func scene(g,a):
	var s=a.staging
	var step=a.cleared.size()
	match a.station:
		25:
			if a.washing or step>=2:
				var p=a.screen(a.pos)+Vector2(18*a.face,-43)
				var origin=a.screen(Vector2(570,304))
				var f=smoothstep(0.0,1.0,a.dip) if a.washing else 1.0
				bowl(g,origin.lerp(p,f),true)
		26:
			var guest=Vector2(920,288)
			s.disciple(g,a,4,guest)
			var dish=a.screen(Vector2(863,336))+Vector2(-18,-47)
			bowl(g,dish,false)
			if step==3:
				var t=smoothstep(0.25,1.25,s.leaving)
				var bread=dish.lerp(a.screen(guest)+Vector2(-19,-45),t)-Vector2(0,8+sin(t*PI)*17)
				g.draw_circle(bread,11,Color("673111"))
				g.draw_circle(bread,9,Color("ffcf76"))
				for i in 3:
					g.draw_circle(bread+Vector2(-5+i*4,i%2*6-3),1.6,Color("ac5620"))
		27,28:
			var center=Vector2(624,279) if a.station==27 else Vector2(487,270)
			for i in 2:
				s.disciple(g,a,[0,6][i],center+Vector2(103+i*64,-28+i*11))
			if a.station==27:
				sieve(g,a.screen(center)+Vector2(0,-10),a.time if step==1 else 0.0)
			else:
				# Three lamps go dark together only after the prediction.
				for i in 3:
					var p=a.screen(center+Vector2(-26+i*26,-6))
					bowl(g,p,false)
					if step<3: flame(g,p-Vector2(0,8),a.time+i)
		29:
			if step<3:
				for i in 2:
					var p=a.screen(s.watch_person(a,i))
					for j in 2:
						var f=fposmod(a.time*0.6+j*0.5,1.0)
						g.draw_arc(p+Vector2(-29-f*11,-73-f*35),2+f*4,0,TAU,14,Color(0.76,0.9,1,1-f),1.7,true)
		30:
			for i in 2:
				var at=Vector2(290+i*180,250-i*32)
				s.disciple(g,a,1+i,at)
				var hand=a.screen(at)+Vector2(17,-45)
				var top=hand+Vector2(15,-60)
				g.draw_line(hand,top,Color("492115"),7)
				g.draw_line(hand,top,Color("bb7541"),3)
				flame(g,top,a.time+i)
			if step==1:
				var ear=a.screen(s.actor_feet(a,0))+Vector2(-14,-80)
				g.draw_arc(ear,12,-2.6,-0.8,12,Color("ffba84"),3,true)
		31:
			s.draw_at(g,a,"woman",Vector2(689,209))
			var fire=a.screen(Vector2(1000,345))
			for j in 6:
				var f=fposmod(a.time*0.55+j*0.17,1.0)
				g.draw_circle(fire+Vector2(sin(j+f*5)*14,-f*62),2,Color(1,0.7,0.3,1-f))
		34:
			s.draw_at(g,a,"woman",Vector2(737,239))
			Garments.ointment(g,a.screen(Vector2(737,239))+Vector2(-19,-39))
			if step>=2: messenger(g,a)
		35:
			if not s.chamber:
				var t=smoothstep(0.0,0.65,s.leaving)
				var runner=Vector2(784,332).lerp(Vector2(703,177),t)
				s.disciple(g,a,5,runner-Vector2(0,absf(sin(t*PI*4))*4))
			elif step>=2:
				s.disciple(g,a,5,Vector2(301,362))
		36:
			for i in 4:
				s.disciple(g,a,[0,1,3,6][i],Vector2([316,382,816,884][i],257+22*(i%2)))
		42:
			for j in 5:
				var x=fposmod(a.time*31+65*j,1490)-110
				var y=145+sin(a.time*0.6+j)*12+abs(j-2)*10
				var wing=sin(a.time*4+j)*4-2
				var p=Vector2(x,y)
				g.draw_polyline(PackedVector2Array([p+Vector2(-10,wing),p,p+Vector2(9,wing)]),Color("504560cf"),2,true)

static func bowl(g,p,water):
	g.draw_set_transform(p)
	Garments.cloth(g,[-17,-5,17,-5,10,7,-9,7],"582d21")
	Garments.cloth(g,[-14,-4,14,-4,8,5,-8,5],"cb7642")
	g.draw_set_transform(p-Vector2(0,5),0,Vector2(1,0.33))
	g.draw_circle(Vector2.ZERO,16,Color("ffd58d"))
	g.draw_circle(Vector2.ZERO,12,Color("72d5f2") if water else Color("854124"))
	g.draw_set_transform(Vector2.ZERO)

static func flame(g,p,t):
	for j in range(5,0,-1):
		g.draw_circle(p-Vector2(0,13),j*11+sin(t*6)*3,Color("ffb8400e"))
	g.draw_set_transform(p)
	var tip=sin(t*7)*4
	Garments.cloth(g,[-7,-5,-5,-18,tip,-30,8,-10,4,0,-3,0],"ff882a")
	Garments.cloth(g,[-3,-1,0,-16,5,-5,2,-1],"fff8ac")
	g.draw_set_transform(Vector2.ZERO)

static func sieve(g,p,t):
	g.draw_set_transform(p+Vector2(sin(t*8)*7,0),0,Vector2(1,0.45))
	g.draw_circle(Vector2.ZERO,32,Color("542e22"))
	g.draw_circle(Vector2.ZERO,28,Color("aa683b"))
	for j in 16:
		var grain=Vector2(7+j%5*4,0).rotated(j*2.4)
		g.draw_line(grain,grain+Vector2(3,3),Color("ffdc85"),3,true)
	g.draw_circle(Vector2.ZERO,28,Color("f1b860"),false,3,true)
	g.draw_set_transform(Vector2.ZERO)

static func messenger(g,a):
	# A seated figure inside the doorway, on the right-hand stone ledge.
	var p=a.screen(Vector2(666,121))
	var sheet=a.staging.DISCIPLES
	var cell=sheet.get_size()/Vector2(4,2)
	g.draw_set_transform(p)
	Garments.cloth(g,[-9,-55,10,-53,16,-24,3,-20,0,-3,-25,-5,-21,-32,-12,-34],"beb5ab")
	Garments.cloth(g,[-8,-53,8,-51,11,-28,0,-26,-5,-7,-22,-8,-18,-30,-10,-32],"fffbef")
	g.draw_line(Vector2(1,-46),Vector2(-10,-25),Color("ddd7c8"),3)
	g.draw_texture_rect_region(sheet,Rect2(-39,-81,78,31),Rect2(cell*Vector2(2,0),cell*Vector2(1,31.0/78)))
	g.draw_set_transform(Vector2.ZERO)
