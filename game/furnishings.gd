extends RefCounted
const ART=preload("art/furniture.png")
# Sprite, foot position, width in world units. Desks have a shallow footprint.
const SETS={
	18:[[0,526,322,91]],
	19:[[3,414,300,47],[4,788,306,90]],
	20:[[7,368,328,123]],
	23:[[3,553,247,43]],
	25:[[2,552,334,80]],
	26:[[1,641,279,146]],
	27:[[1,624,279,146]],
	28:[[1,487,270,138]],
	39:[[5,521,340,87]],
	40:[[5,521,340,87]]
}
const FRAMES=[Rect2(8,18,396,366),Rect2(416,58,402,316),Rect2(830,74,412,306),Rect2(91,412,210,405),Rect2(403,424,411,369),Rect2(835,465,397,342),Rect2(8,894,399,324),Rect2(404,838,405,375)]
var blocks:Array[Rect2]=[]
var items:Array
func _init(station):
	items=SETS.get(station,[])
	if station==24:
		items=[[1,640,285,146]]
		return
	for row in items:
		var w=row[3]*(0.4 if row[0]==3 else 0.94)
		blocks.append(Rect2(row[1]-w/2,row[2]-39,w,45))

func constrain(old,dest):
	for rect in blocks:
		if rect.has_point(Vector2(dest.x,old.y)): dest.x=old.x
		if rect.has_point(dest): dest.y=old.y
	return dest

func draw(g,a):
	if a.station==24 and a.cleared.size()<3: return
	for row in items:
		var src=FRAMES[row[0]]
		var foot=a.screen(Vector2(row[1],row[2]))
		var w=row[3]*a.zoom
		var size=Vector2(w,w*src.size.y/src.size.x)
		# Keep nearby dialogue off the furniture even when it isn't the target.
		g.bubbles.body(foot,size.y*0.96,w)
		if row[0]==3:
			var flame=foot-Vector2(0,size.y*0.84)
			var fueled=a.station==19 and a.cleared.has(0)
			var radius=w*(1.75 if fueled else 0.64)+sin(a.time*5)*1.7
			if fueled:
				for j in range(12,0,-1):
					g.draw_circle(a.screen(Vector2(788,286)),j*15,Color("ffbe5707"))
			for ring in range(5,0,-1):
				g.draw_circle(flame,radius*ring/5.0,Color("ffb6370d"))
		g.draw_set_transform(foot,0,Vector2(1,0.14))
		g.draw_circle(Vector2.ZERO,w*0.45,Color("4d231b60"))
		g.draw_set_transform(Vector2.ZERO)
		var area=Rect2(foot-Vector2(w/2,size.y*0.96),size)
		if row[0]==2 and (a.prologue or a.wearing_towel()):
			draw_bare_bench(g,area,src)
		else:
			g.draw_texture_rect_region(ART,area,src)

# Work in atlas coordinates. Keep the basin fixed, mirror the unobstructed
# right leg and reuse the exposed front plank for the empty half of the seat.
func draw_bare_bench(g,area,src):
	var scale=area.size/src.size
	g.draw_set_transform(area.position-src.position*scale,0,scale)
	var wood=Rect2(1037,230,166,10)
	for i in 5:
		var x=869-i*5
		var y=138+i*20
		g.draw_texture_rect_region(ART,Rect2(x,y,1042-x,20),wood)
		g.draw_line(Vector2(x,y),Vector2(1042,y),Color("713611"),3)
	g.draw_polyline(PackedVector2Array([Vector2(845,239),Vector2(868,138),Vector2(1042,138)]),Color("52280f"),5)
	g.draw_set_transform(area.position+Vector2(2072-src.position.x,-src.position.y)*scale,0,Vector2(-scale.x,scale.y))
	var leg=Rect2(1036,238,206,142)
	g.draw_texture_rect_region(ART,leg,leg)
	g.draw_set_transform(area.position-src.position*scale,0,scale)
	for part in [Rect2(1022,74,220,88),Rect2(1032,162,210,218)]:
		g.draw_texture_rect_region(ART,part,part)
	g.draw_set_transform(Vector2.ZERO)
