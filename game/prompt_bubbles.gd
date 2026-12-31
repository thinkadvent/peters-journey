extends RefCounted

const INK=Color("14352f")
const MINT=Color("9af18e")
const PAPER=Color("fff8e6")
var queue=[]
var avoid=[]
var placed=[]
var safe:Rect2

func begin(margin=Vector2.ZERO):
	queue.clear()
	avoid.clear()
	placed.clear()
	safe=Rect2(Vector2(15,96)-margin,Vector2(1250,500)+margin*2)

func body(foot,height,width=52.0):
	avoid.append(Rect2(foot-Vector2(width/2,height),Vector2(width,height)))

func add(foot,height,label,key="",width=50.0):
	var box=Rect2(foot-Vector2(width/2,height),Vector2(width,height))
	if not safe.intersects(box.grow(5)): return
	queue.append([box,label,key])
	avoid.append(box)

func location(box,size):
	var center=box.get_center()
	var tip_x=clampf(center.x,safe.position.x+16,safe.end.x-16)
	var x=clampf(tip_x-size.x/2,safe.position.x,safe.end.x-size.x)
	var y=clampf(center.y-size.y/2,safe.position.y,safe.end.y-size.y)
	var options=[
		[Vector2(x,box.position.y-size.y-14),Vector2(tip_x,box.position.y-4),Vector2.DOWN],
		[Vector2(box.end.x+14,y),Vector2(box.end.x+4,y+size.y/2),Vector2.LEFT],
		[Vector2(box.position.x-size.x-14,y),Vector2(box.position.x-4,y+size.y/2),Vector2.RIGHT],
		[Vector2(x,box.end.y+14),Vector2(tip_x,box.end.y+4),Vector2.UP]]
	# Slide the card along the edge while keeping the tail on its actor.
	# In a group the centered card can cover a second face or the player tag.
	for side in [-1,1]:
		var shifted=clampf(x+side*(size.x/2-21),safe.position.x,safe.end.x-size.x)
		if absf(shifted-x)>1 and tip_x>=shifted+16 and tip_x<=shifted+size.x-16:
			for slot in [0,3]:
				options.append([Vector2(shifted,options[slot][0].y),options[slot][1],options[slot][2]])
		var dy=side*maxf(0,box.size.y/2-10)
		if absf(dy)>1:
			for slot in [1,2]:
				var new_y=clampf(center.y+dy-size.y/2,safe.position.y,safe.end.y-size.y)
				var tip=Vector2(options[slot][1].x,new_y+size.y/2)
				if tip.y>=box.position.y and tip.y<=box.end.y:
					options.append([Vector2(options[slot][0].x,new_y),tip,options[slot][2]])
	var best=[]
	var cost=INF
	for option in options:
		var r=Rect2(option[0],size)
		if not safe.encloses(r): continue
		var overlap=0.0
		for blocker in avoid: overlap+=r.grow(4).intersection(blocker).get_area()
		for other in placed: overlap+=r.grow(10).intersection(other).get_area()*10
		if overlap<cost:
			best=option
			cost=overlap
		if cost==0: break
	return best

func paint(g):
	# Reserve space for an actionable key before placing distant labels.
	var ordered=[]
	for item in queue:
		if item[2]!="": ordered.append(item)
	for item in queue:
		if item[2]=="": ordered.append(item)
	for item in ordered:
		var label=item[1]
		var hot=item[2]!=""
		var width=ceilf(g.font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x)+32+(36 if hot else 0)
		var size=Vector2(width,43)
		var spec=location(item[0],size)
		if spec.is_empty(): continue
		var box=Rect2(spec[0],size)
		placed.append(box)
		var tip=spec[1]
		var d=spec[2]
		var normal=d.orthogonal()*9
		var style=StyleBoxFlat.new()
		style.bg_color=MINT if hot else PAPER
		style.set_corner_radius_all(11)
		style.shadow_color=Color("29150450")
		style.shadow_size=4
		style.shadow_offset=Vector2(0,3)
		g.draw_style_box(style,box)
		g.draw_colored_polygon(PackedVector2Array([tip,tip-d*12+normal,tip-d*12-normal]),style.bg_color)
		var start=box.position
		if hot:
			var keycap=StyleBoxFlat.new()
			keycap.bg_color=INK
			keycap.set_corner_radius_all(6)
			g.draw_style_box(keycap,Rect2(start+Vector2(9,7),Vector2(29,29)))
			g.txt(start.x+18,start.y+28,item[2],18,MINT)
		g.txt(start.x+(50 if hot else 16),start.y+29,label,20,INK)
