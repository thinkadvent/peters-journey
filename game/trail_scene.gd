extends RefCounted

# Feet in the same 1280 x 720 coordinates as the explorer. Left bit first.
const POINTS = [
	[Vector2(300,358), Vector2(944,447)],
	[Vector2(298,436), Vector2(974,339)],
	[Vector2(310,362), Vector2(970,422)],
	[Vector2(302,437), Vector2(944,335)]
]
const VIEWS = [
	preload("art/lake.png"), preload("art/hill.png"),
	preload("art/supper.png"), preload("art/breakfast.png")
]
const FRAMING = [
	Rect2(-167,-136,1750,984), Rect2(-90,-50,1460,821),
	Rect2(-120,0,1520,780), Rect2(-172,-75,1760,990)
]
const GEAR = preload("art/gear.png")
const ITEMS = preload("art/objects.png")
const HEARTH = preload("art/furniture.png")
# Alpha-trimmed source frames and display widths. The hearth includes fish
# on the rack and bread on the front stone, separate from the landed catch.
const PROPS = [
	[[GEAR,Rect2(716,89,726,586),113], [GEAR,Rect2(36,10,680,704),97]],
	[[ITEMS,Rect2(14,21,281,275),94], [GEAR,Rect2(1507,11,612,696),87]],
	[[ITEMS,Rect2(12,352,287,243),90], [ITEMS,Rect2(330,366,279,215),103]],
	[[HEARTH,Rect2(835,465,397,342),119], [ITEMS,Rect2(952,322,293,288),103]]
]

func draw(g,index,t,found):
	g.draw_texture_rect(VIEWS[index],FRAMING[index],false)
	for i in 2:
		var p: Vector2 = POINTS[index][i]
		var prop = PROPS[index][i]
		var src: Rect2 = prop[1]
		var size = src.size * (float(prop[2]) / src.size.x)
		var seen = (found & (1 << i)) != 0
		var pulse = sin(t*2.7+i)
		if index == 3 and i == 0:
			for r in 5:
				g.draw_circle(p-Vector2(0,40),48+9*r+3*pulse,Color("ff961815"))
		# Ground shadows use world coordinates so the caller's camera stays intact.
		var base = p-Vector2(size.x*0.26 if index==0 and i==1 else 0.0,6)
		for j in 3:
			var vertices = PackedVector2Array()
			for k in 24:
				vertices.append(base+Vector2.from_angle(TAU*k/24)*Vector2(size.x*(0.48-j*0.06),13-j*3))
			g.draw_colored_polygon(vertices,Color("421c2140"))
		var origin = p-Vector2(size.x/2,size.y)
		g.draw_texture_rect_region(prop[0],Rect2(origin,size),src)
		if index == 1:
			_basket(g,i,origin,src,size.x/src.size.x)
		var mark = p-Vector2(0,size.y+17)
		if seen:
			g.draw_circle(mark,13,Color("ffe5a4"))
			g.draw_circle(mark,11,Color("146055"))
			g.draw_polyline(PackedVector2Array([mark+Vector2(-6,0),mark+Vector2(-2,4),mark+Vector2(6,-5)]),Color("fff5cc"),3,true)
		else:
			mark.y += 3*pulse
			g.draw_circle(mark,12,Color("55301188"))
			for axis in [Vector2.RIGHT,Vector2.DOWN]:
				g.draw_line(mark-axis*7,mark+axis*7,Color("ffda66"),3,true)
			g.draw_circle(mark,3,Color("fffbd0"))

# John 6:9. Keep the two outer fish visible under the lid and lay the fifth
# loaf on the front rim using the upper loaf from the same basket.
func _basket(g,i,origin,src,scale_factor):
	var vertices = PackedVector2Array()
	if i == 1:
		var shade = [Vector2(1704,239),Vector2(1740,186),Vector2(1895,215),
			Vector2(1872,265),Vector2(1834,287),Vector2(1805,334),
			Vector2(1789,332),Vector2(1754,289)]
		for v in shade:
			vertices.append(origin+(v-src.position)*scale_factor)
		g.draw_colored_polygon(vertices,Color("46200e"))
		return
	var coords = PackedVector2Array()
	for v in [Vector2(81,102),Vector2(90,74),Vector2(134,42),Vector2(186,32),
			Vector2(210,45),Vector2(216,70),Vector2(192,91),Vector2(143,111),Vector2(89,119)]:
		vertices.append(origin+(v+Vector2(28,97)-src.position)*scale_factor)
		coords.append(v/ITEMS.get_size())
	g.draw_polygon(vertices,PackedColorArray([Color.WHITE]),coords,ITEMS)
