extends RefCounted

const Shapes=preload("garments.gd")

# Background actors have no action of their own. The speaker, collision and
# prompt stay together in Staging. All decoration uses the same world camera.
static func scene(g,a):
	var step=a.cleared.size()
	var stage=a.staging
	match a.station:
		13:
			# The disciples are indoors after the public teaching (Mark 7:17).
			stage.draw_at(g,a,5,Vector2(381,316))
			stage.draw_at(g,a,0,Vector2(445,321),0.92)
			stage.disciple(g,a,4,Vector2(524,284))
			stage.disciple(g,a,0,Vector2(747,279))
			if step==2:
				g.bubbles.add(a.screen(stage.speaker(a,0)),108,"说出口的，来自心里。")
		14:
			stage.disciple(g,a,5,Vector2(518,273))
			stage.disciple(g,a,6,Vector2(620,255))
			stage.disciple(g,a,3,Vector2(853,272))
			if step==0:
				g.bubbles.add(a.screen(stage.speaker(a,1)),108,"大家说人子是谁？")
		15:
			var stride=stage.guide.x-646
			for i in 3:
				var at=[Vector2(453,331),Vector2(546,296),Vector2(357,373)][i]
				stage.disciple(g,a,[2,4,6][i],at+Vector2(stride*0.45,0))
		16:
			if step==1 or (step==2 and a.feedback!=""):
				var face=a.screen(stage.speaker(a,0))-Vector2(0,86)
				for i in 14:
					var ray=Vector2.RIGHT.rotated(TAU*i/14+a.time*0.09)
					var edge=ray.orthogonal()*4
					g.draw_colored_polygon(PackedVector2Array([face+ray*29,face+ray*105-edge,face+ray*105+edge]),Color("fffbc22a"))
				glow(g,face,76,Color("fffbd419"))
				glow(g,face+Vector2(0,49),44,Color("fffff51b"))
		17: fish(g,a,step)
		18:
			# Countless coins on the first account, a single little pile on the second.
			var desk=a.screen(Vector2(526,322))
			if step<2:
				for i in 4: coins(g,desk+Vector2(-46+i*11,-69+(i%2)*4),3+i)
			else:
				g.draw_line(desk+Vector2(-35,-63),desk+Vector2(28,-75),Color("a13421"),4,true)
				coins(g,desk+Vector2(43,-72),2)
			stage.disciple(g,a,6,Vector2(904,296))
			stage.disciple(g,a,4,Vector2(960,340))
		19:
			stage.disciple(g,a,5,Vector2(695,273))
			if step>=2:
				var bread=a.screen(Vector2(695,273))-Vector2(15,54)
				g.draw_texture_rect_region(stage.furniture.ART,Rect2(bread,Vector2(32,15)),Rect2(550,215,96,39))
				glow(g,a.screen(Vector2(638,560)),108,Color("ffc46f0b"))
		20:
			stage.draw_at(g,a,11,Vector2(444,342))
			stage.draw_at(g,a,7,Vector2(307,387),0.86)
			stage.disciple(g,a,2,Vector2(681,276))
			stage.disciple(g,a,4,Vector2(852,385))
		22:
			var dry=step==3 or (step==2 and a.feedback=="")
			stage.disciple(g,a,6,Vector2(374,304))
			stage.disciple(g,a,2,Vector2(825,315))
			if dry:
				for i in 14:
					var p=a.screen(Vector2(634+cos(i*2.4)*(48+i*5),301+sin(i*2.4)*18))
					g.draw_set_transform(p,i*1.8)
					Shapes.cloth(g,[-9,0,-1,-4,8,0,1,4],"985423")
					g.draw_line(Vector2(-8,0),Vector2(4,0),Color("e7ad54"),1.5)
				g.draw_set_transform(Vector2.ZERO)
		23:
			var flame=a.screen(stage.watch_feet()[0])-Vector2(0,115)
			glow(g,flame,134+sin(a.time*6)*5,Color("ffb4380e"))
			for i in 8:
				var t=fposmod(a.time*0.37+i*0.13,1.0)
				g.draw_circle(flame+Vector2(sin(i*84+t*4)*17,-t*67),2*(1-t),Color("ffe387"))
			if step>=2:
				g.draw_colored_polygon(PackedVector2Array([a.screen(Vector2(620,142)),a.screen(Vector2(665,142)),a.screen(Vector2(875,433)),a.screen(Vector2(748,433))]),Color("ffda8020"))

static func glow(g,p,r,color):
	for i in range(10,0,-1): g.draw_circle(p,r*i/10.0,color)

static func coins(g,p,count):
	g.draw_set_transform(p,0,Vector2(1,0.52))
	for i in count:
		var at=Vector2(0,-i*7)
		g.draw_circle(at,8,Color("534133"))
		g.draw_circle(at,6,Color("d0dce5"))
		g.draw_arc(at,5,PI,TAU,9,Color.WHITE,1.8)
	g.draw_set_transform(Vector2.ZERO)

# The first fish moves toward the existing float in sync with the timing bar.
static func fish(g,a,step):
	var hook=a.screen(Vector2(1024,369+sin(a.time*6)*3+12*int(step==2)))
	var distance=absf(sin(a.time*2.6))
	var mouth=hook+Vector2(7+distance*42,6+distance*10)
	if step==0: mouth+=Vector2(-52,32)
	if step==3: mouth=hook+Vector2(7,0)
	g.draw_set_transform(mouth,0.68 if step==3 else 0.15*sin(a.time*5))
	Shapes.cloth(g,[0,0,6,-10,19,-16,29,-23,47,-16,60,-5,84,-16,79,0,84,16,59,6,35,17,14,14],"163f4c")
	Shapes.cloth(g,[55,0,79,-11,74,0,79,11],"d88441")
	Shapes.cloth(g,[2,0,13,-10,29,-14,46,-9,63,0,43,11,26,14,10,9],"519cab")
	Shapes.cloth(g,[4,1,18,-4,39,-2,58,2,33,12,19,11],"f8edd4")
	Shapes.cloth(g,[22,1,37,3,41,11,29,8],"dc8745")
	g.draw_circle(Vector2(13,-4),4,Color("fff3c5"))
	g.draw_circle(Vector2(12,-4),2.7,Color("253043"))
	g.draw_arc(Vector2(12,-2),10,-0.73,0.92,9,Color("2e6074"),2)
	g.draw_set_transform(Vector2.ZERO)
	if step<3:
		g.draw_circle(mouth+Vector2(40,0),45,Color("006b814e"))
	else:
		g.draw_circle(hook,15,Color("3e4b5d"))
		g.draw_circle(hook,13,Color("e2eff7"))
		g.draw_circle(hook,9,Color("7d92a6"),false,2)
		g.draw_arc(hook,11,PI,PI*1.56,10,Color.WHITE,3)
