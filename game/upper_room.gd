extends RefCounted
const HOUSE=preload("art/upper.png")
const STAIRS=Vector2(640,232)
const HOST=Vector2(729,345)
const START=Vector2(510,384)
var carrier=START

func constrain(p,step,old):
	# Leave a corridor between the stone rails once the host has shown the way.
	p.x=clampf(p.x,355,917)
	if old.y<344 and p.y<344: p.x=clampf(p.x,608,672)
	var stairs=absf(p.x-640)<=32 and step>=2
	p.y=maxf(p.y,223 if stairs else 344)
	return p

func draw(g,a,stage):
	if a.cleared.size()==3:
		stage.draw_at(g,a,"john",Vector2(723,345))
		return
	var rect=Rect2(a.screen(Vector2(473,112)),Vector2(334,230)*a.zoom)
	g.draw_texture_rect(HOUSE,rect,false)
	# Luke 22:10. John comes with Peter, never the teacher.
	var john=Vector2(699,455).lerp(Vector2(554,417),clampf((carrier.x-510)/80.0,0,1))
	if a.cleared.size()==2:
		john=Vector2(554,417).lerp(Vector2(638,349),clampf((350-a.pos.y)/118,0,1))
	stage.draw_at(g,a,"john",john)
	stage.disciple(g,a,3,carrier)
	var foot=a.screen(carrier)
	g.bubbles.body(foot,146)
	g.draw_set_transform(foot-Vector2(0,105+sin(a.time*2+3)))
	water_jar(g)
	g.draw_set_transform(Vector2.ZERO)
	stage.draw_at(g,a,"elder",HOST)

const Shapes=preload("garments.gd")

func water_jar(g):
	Shapes.cloth(g,[-9,0,-16,-14,-15,-24,-8,-29,-10,-36,9,-36,8,-29,16,-24,17,-15,10,0],"512516")
	Shapes.cloth(g,[-8,-2,-14,-15,-13,-22,-6,-28,-7,-34,7,-34,6,-28,14,-23,15,-16,8,-2],"b15221")
	Shapes.cloth(g,[-8,-3,-13,-15,-12,-22,-6,-27,2,-28,7,-20,5,-12,-1,-5],"e99043")
	g.draw_line(Vector2(-10,-35),Vector2(10,-35),Color("60311f"),6)
	g.draw_line(Vector2(-9,-35),Vector2(9,-35),Color("ffc36c"),2)
	g.draw_line(Vector2(-12,-13),Vector2(13,-13),Color("883818"),4)
	g.draw_line(Vector2(-12,-14),Vector2(13,-14),Color("ffd071"),1.5)
	g.draw_line(Vector2(-10,-19),Vector2(-7,-24),Color("ffe1a1"),3)
