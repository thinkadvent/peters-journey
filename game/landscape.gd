extends RefCounted
const CHAMBER=preload("art/chamber.png")
const BOAT=preload("art/boat.png")
const DAWN=preload("art/dawn.png")
const MAPS={
	"galilee":preload("art/galilee.png"),"summit":preload("art/summit.png"),"olives":preload("art/olives.png"),
	"lake":preload("art/lake.png"),"town":preload("art/town.png"),
	"garden":preload("art/garden.png"),"house":preload("art/house.png"),
	"court":preload("art/court.png"),"desert":preload("art/desert.png"),
	"tomb":preload("art/tomb.png"),"hill":preload("art/hill.png")
}
func render(g,id,station,t,offset=Vector2.ZERO,scale=1.0,inside=false):
	var tint=Color.WHITE
	if station in [11,29,30,31,32,33,37]: tint=Color("9ba6d0")
	elif station==6: tint=Color("7586bd")
	elif station==19: tint=Color("817999")
	elif station==41: tint=Color("fff3de")
	elif station in [25,26,27,28]: tint=Color("ba9a90")
	elif station in [23,34,35,38]: tint=Color("ffe0c2")
	var bg=DAWN if station in [6,21] else MAPS[id]
	if station==11: bg=BOAT
	if station in [37,38]: bg=preload("art/return.png")
	if station==12: bg=preload("art/assembly.png")
	if station in [25,26,27,28] or (station==24 and id=="house"): bg=preload("art/supper.png")
	if station in [39,40,41]: bg=preload("art/breakfast.png")
	if id in ["galilee","summit","olives"] and scale>1:
		# Keep the horizon below the HUD even in a tall browser.
		var pad=(g.get_viewport_rect().size.y-720)*0.5
		g.draw_texture_rect(bg,Rect2(-offset.x,-pad,1280*scale,810+pad*2),false)
		return
	if inside:
		bg=CHAMBER
		tint=Color.WHITE
	if scale==1.0 and offset==Vector2.ZERO and g.get_viewport_rect().size!=Vector2(1280,720):
		var size=g.get_viewport_rect().size
		var factor=maxf(size.x/1280,size.y/720)
		var extent=Vector2(1280,720)*factor
		g.draw_texture_rect(bg,Rect2(Vector2(640,360)-extent*0.5,extent),false,tint)
		return
	# Extend only the open water at the top and bottom on taller displays.
	if station in [11,37,38] and scale>1:
		var edge=Vector2(1280,720)*scale
		var extra=(g.get_viewport_rect().size-Vector2(1280,720))*0.5
		for side in [-1,1]:
			var border=-offset.y if side<0 else edge.y-offset.y
			var gap=extra.y+border if side<0 else extra.y+720-border
			if gap<=0: continue
			var h=minf(gap,136*scale)
			var src_y=0.0 if side<0 else 720-h/scale
			var src=Rect2(0,src_y,1280,h/scale)
			src.position*=bg.get_size()/Vector2(1280,720)
			src.size*=bg.get_size()/Vector2(1280,720)
			g.draw_set_transform(Vector2(-offset.x,border),0,Vector2(1,-gap/h))
			g.draw_texture_rect_region(bg,Rect2(0,0 if side<0 else -h,edge.x,h),src,tint)
			g.draw_set_transform(Vector2.ZERO)
	g.draw_texture_rect(bg,Rect2(-offset,Vector2(1280,720)*scale),false,tint)
	if id=="lake" and station not in [11,37,38,39,40,41]:
		for i in 21:
			var wave=Vector2(979+i*43%290+sin(t+i)*8,130+i*67%430)
			if wave.y>255 and wave.y<480: continue
			var a=wave*scale-offset
			g.draw_line(a,a+Vector2(10,0),Color(1,1,0.84,0.27+0.26*sin(i+t*2)),2)
	if id=="garden":
		for i in 20:
			var a=Vector2(170+i*239%940,150+i*37%389+sin(t+i)*12)*scale-offset
			g.draw_circle(a,2,Color(1,1,0.45,0.55+0.43*sin(t+i)))
