extends RefCounted
# Local sprite units, facing right. Draw the mantle behind the arms and the linen over the belt.
static func cloth(g,coords,color):
	var path=PackedVector2Array()
	for i in range(0,coords.size(),2): path.append(Vector2(coords[i],coords[i+1]))
	g.draw_colored_polygon(path,Color(color))

static func towel(g,sway):
	cloth(g,[-15,-54,10,-54,13,-49,10,-46,9+sway,-22,-7+sway,-24,-5,-45,-15,-46],"472b26")
	cloth(g,[-4,-49,9,-48,7+sway,-24,-5+sway,-25],"e3c8aa")
	cloth(g,[-1,-48,8,-48,6+sway,-25,1+sway,-26],"fff6dc")
	for y in [-31,-28]:
		g.draw_line(Vector2(-4+sway,y),Vector2(7+sway,y+1),Color("506887"),1.5)
	cloth(g,[-14,-53,9,-53,11,-49,-4,-47,-14,-47],"ffefcf")
	g.draw_line(Vector2(-13,-48),Vector2(5,-50),Color("b99879"),1.4)
	cloth(g,[-6,-54,-2,-55,1,-51,-2,-46,-7,-48],"ceb095")
	cloth(g,[-6,-53,-3,-54,-1,-51,-5,-49],"fff9e8")

static func cloak(g,sway):
	cloth(g,[-9,-78,-22,-73,-26,-52,-32+sway,-23,-11,-18,3,-28,3,-65],"442626")
	cloth(g,[-10,-77,-21,-72,-24,-51,-30+sway,-25,-12,-20,-3,-34],"a94729")
	cloth(g,[-17,-70,-21,-46,-27+sway,-27,-22+sway,-27],"ed914d")
	g.draw_line(Vector2(-29+sway,-28),Vector2(-13,-23),Color("ffbd64"),2)

static func mantle(g):
	cloth(g,[-11,-77,-20,-70,-14,-61,-2,-56,11,-55,13,-62,2,-64],"672e21")
	cloth(g,[-11,-76,-18,-70,-13,-62,3,-58,10,-58,11,-61,0,-65],"b74b27")
	g.draw_polyline(PackedVector2Array([Vector2(-16,-69),Vector2(-8,-63),Vector2(10,-59)]),Color("ffbd64"),2)

static func sword(g,retreat):
	var hand=Vector2(17,-43)
	var axis=Vector2(1,0).rotated(0.66+retreat*1.41)
	var tip=hand+axis*(37-32*retreat)
	var cross=axis.orthogonal()*6
	g.draw_line(hand,tip,Color("382334"),6)
	g.draw_line(hand,tip,Color("d3e5f2"),3)
	g.draw_line(hand-cross,hand+cross,Color("d99437"),3)
	g.draw_line(hand-axis*7,hand,Color("804321"),4)

static func ointment(g,p):
	g.draw_set_transform(p)
	cloth(g,[-5,-13,5,-13,5,-6,10,-1,8,10,-8,10,-10,-1,-5,-6],"663621")
	cloth(g,[-3,-10,3,-10,3,-4,8,0,6,8,-6,8,-8,0,-3,-4],"e5ab61")
	g.draw_line(Vector2(-6,-12),Vector2(6,-12),Color("ffeeaf"),3)
	g.draw_line(Vector2(-4,-1),Vector2(-4,5),Color("fff1cb"),3)
	g.draw_set_transform(Vector2.ZERO)
