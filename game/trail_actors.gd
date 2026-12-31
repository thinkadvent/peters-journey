extends RefCounted

const Frames = preload("actor_frames.gd")
const Friends = preload("friends.gd")
const HEIGHT = 104.0
const AQUA = Color("72ffed")

static func draw(g,a):
	for i in a.feet.size():
		var p = a.feet[i]
		var dir = a.feet[min(i+1,a.feet.size()-1)] - a.feet[max(0,i-1)]
		var shade = Color("ffe584")
		shade.a = 0.18 + 0.72*(i+1.0)/a.feet.size()
		g.draw_set_transform(p,dir.angle(),Vector2(1,0.65))
		g.draw_circle(Vector2(3,0),5,shade)
		g.draw_circle(Vector2(-5,0),3,shade)
	for foot in [a.npc,a.pos]:
		g.draw_set_transform(foot,0,Vector2(1,0.31))
		g.draw_circle(Vector2.ZERO,31,Color("39231865"))
	g.draw_circle(Vector2.ZERO,34,g.INK,false,12)
	g.draw_circle(Vector2.ZERO,34,AQUA,false,6)
	var front = a.pos.y >= a.npc.y
	for player in [not front,front]:
		if player:
			var stride = sin(a.time*14) if a.moving else 0.0
			g.draw_set_transform(a.pos,stride*0.025,Vector2(a.facing,1))
			# Centre the opaque sandals within the transparent hero sheet.
			g.draw_texture_rect(g.HERO,Rect2(-46,-HEIGHT-2*absf(stride),96,HEIGHT+2*absf(stride)),false)
		else:
			var frame = Friends.IDS.find("andrew" if a.index<2 else "john")
			g.draw_set_transform(a.npc,0,Vector2(-1 if a.pos.x>a.npc.x else 1,1))
			Frames.draw(g,Friends.SHEET,Frames.region(false,frame),Vector2.ZERO,HEIGHT)
	g.draw_set_transform(Vector2.ZERO)
	if a.panel!="": return
	var data = a.Places[a.index]
	var line = data.name
	if a.voice.remaining>0 and not a.voice.line.is_empty():
		line += "   "+a.voice.line[1]
	var close = a.pos.distance_to(a.npc)<=155
	var width = g.font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x + (58 if close else 26)
	var objects = []
	for p in a.Stage.POINTS[a.index]:
		objects.append(Rect2(p-Vector2(60,139),Vector2(120,142)))
	var bubble = _label(a.npc,a.pos,width,objects)
	_tag(g,bubble,a.npc,line,g.GOLD,close)
	objects.append(bubble.grow(4))
	var hero = _label(a.pos,a.npc,96,objects)
	_tag(g,hero,a.pos,"你 · 彼得",AQUA,false)

static func _clear(box,body,avoid):
	if box.intersects(body): return false
	for region in avoid:
		if box.intersects(region): return false
	return true

static func _label(foot,other,width,avoid):
	var body = Rect2(other-Vector2(30,112),Vector2(60,123))
	var box = Rect2(clampf(foot.x-width/2,12,1268-width),foot.y-144,width,30)
	if _clear(box,body,avoid):
		return box
	box.position.y = foot.y-96
	for side in [-1,1]:
		box.position.x = foot.x+34 if side==1 else foot.x-34-width
		if box.position.x>=12 and box.end.x<=1268 and _clear(box,body,avoid):
			return box
	box.position = Vector2(clampf(foot.x-width/2,12,1268-width),foot.y+8)
	return box

static func _tag(g,rect,foot,line,color,key):
	var center = rect.get_center()
	var tip = Vector2(clampf(foot.x,rect.position.x+10,rect.end.x-10),center.y)
	var axis = Vector2.LEFT if center.x>foot.x else Vector2.RIGHT
	if rect.has_point(Vector2(foot.x,center.y)):
		axis = Vector2.DOWN if center.y<foot.y else Vector2.UP
		tip.y += 14*axis.y
	else:
		tip.x += 10*axis.x
	var span = axis.orthogonal()*6
	g.draw_colored_polygon(PackedVector2Array([tip-span,tip+span,tip+axis*8]),color)
	g.card(rect.position.x,rect.position.y,rect.size.x,rect.size.y)
	g.txt(rect.position.x+13,center.y+6,line,18,color)
	if key:
		g.draw_circle(Vector2(rect.end.x-19,center.y),12,AQUA)
		g.txt(rect.end.x-24,center.y+6,"F",17,g.INK)
