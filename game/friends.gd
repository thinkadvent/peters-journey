extends RefCounted
const DATA = preload("companions.gd").PEOPLE
const SHEET = preload("art/friends.png")
const IDS = ["jesus","andrew","james","john"]
const HOME = [Vector2(799,300),Vector2(231,350),Vector2(490,505),Vector2(554,248)]
const CAST = [[1],[0],[0],[2,3],[0],[]]
var selected := -1
var journal := false
var nearest := -1
var frames := []
var spots := HOME.duplicate()
var approach:=0.0

func _init():
	for i in 4: frames.append(preload("actor_frames.gd").region(false,i))

func tick(g,dt):
	nearest=-1
	approach=move_toward(approach,1.0 if g.stage>=4 else 0.0,dt*1.5)
	var best=116.0
	for i in CAST[g.stage]:
		var goal=HOME[i]
		if i==0 and g.stage in [1,2,3]: goal=Vector2(1100,421)
		if i==0 and g.stage>=4: goal=Vector2(678,245)
		if i==2 and g.stage==3: goal=Vector2(1090,230)
		if i==3 and g.stage==3: goal=Vector2(1011,231)
		if g.stage==4 and spots[i].y>346:
			spots[i]=Vector2(1080,327)
		spots[i]=goal if g.stage in [1,3] else spots[i].move_toward(goal,dt*171)
		var d=g.pos.distance_to(spots[i])
		if d<best:
			best=d
			nearest=i


func key(g,k):
	if selected>=0:
		if k in [KEY_ESCAPE,KEY_F,KEY_N,KEY_E,KEY_ENTER,KEY_SPACE]: selected=-1
		elif journal and k in [KEY_RIGHT,KEY_LEFT]: selected=posmod(selected+(1 if k==KEY_RIGHT else -1),4)
		return true
	if k==KEY_N:
		selected=0
		journal=true
		return true
	if not g.dialog and nearest in CAST[g.stage] and (k==KEY_F or (k==KEY_E and not g.near())):
		selected=nearest
		journal=false
		g.progress.mark("npc_"+IDS[selected])
		return true
	return false

func sprite(g,i,p,h):
	var f=frames[i]
	var w=h*f.size.x/f.size.y
	g.draw_texture_rect_region(SHEET,Rect2(p.x-w/2,p.y-h,w,h),f)

func world(g):
	if g.stage<=2:
		var frames=preload("actor_frames.gd")
		var people=preload("art/villagers.png")
		for j in 8:
			var at=Vector2(634+(j%4)*65-(j/4)*30,249+(j/4)*127+sin(j*4)*19)
			var height=(71 if j%4==3 else 95)+sin(g.clock*2+j)
			g.bubbles.body(at,height)
			g.draw_set_transform(at,0,Vector2(1,0.29))
			g.draw_circle(Vector2.ZERO,20,Color("542f1a50"))
			g.draw_set_transform(at,0,Vector2(-1,1))
			frames.draw(g,people,frames.region(true,j%4),Vector2.ZERO,height)
		g.draw_set_transform(Vector2.ZERO)
		if g.stage==0: sprite(g,0,Vector2(900,297),108)
	if g.stage==4:
		sprite(g,2,Vector2(1090+85*approach,230),103)
		sprite(g,3,Vector2(1011+85*approach,231),101)
	# Jesus remains aboard while James and John are the two available helpers.
	if g.stage==3:
		var aboard=Vector2(1138,412)
		sprite(g,0,aboard,105)
		g.bubbles.body(aboard,105)
	for i in CAST[g.stage]:
		var p=spots[i]
		var near=i==nearest and not g.dialog
		g.draw_set_transform(p,0,Vector2(1,0.31))
		g.draw_circle(Vector2.ZERO,33,Color("482e1359"))
		if near: g.draw_circle(Vector2.ZERO,39,g.GOLD,false,5)
		g.draw_set_transform(Vector2.ZERO)
		var direction=-1 if i in [1,2] and g.stage!=3 else 1
		if spots[2].distance_to(spots[3])<158 and i in [2,3]:
			direction=1 if i==2 else -1
		g.draw_set_transform(p,0,Vector2(direction,1))
		sprite(g,i,Vector2.ZERO,107+sin(g.clock*2+i)*1.4)
		g.draw_set_transform(Vector2.ZERO)
		var name=DATA[IDS[i]].name
		g.bubbles.body(p,108)
		if near and not g.near(): g.bubbles.add(p,108,name,"F")
		else:
			var w=name.length()*17+22
			g.card(p.x-w/2,p.y+3,w,28)
			g.txt(p.x-w/2+10,p.y+23,name,16,Color.WHITE)

func panel(g):
	var person=DATA[IDS[selected]]
	var met=g.progress.has("npc_"+IDS[selected])
	g.draw_rect(Rect2(0,0,1280,720),Color("08182280"))
	if journal:
		g.card(119,86,1042,264)
		var count=0
		for i in 4:
			var known=g.progress.has("npc_"+IDS[i])
			if known: count+=1
			var x=267+i*247
			if selected==i:
				g.draw_rect(Rect2(x-108,149,216,184),Color("ffc76322"))
				g.draw_rect(Rect2(x-108,149,216,184),g.GOLD,false,2)
			sprite(g,i,Vector2(x,286),125)
			g.txt(x-77,317,DATA[IDS[i]].name+("  ·  已相遇" if known else "  ·  待相遇"),18,g.GOLD if known else Color.WHITE)
		g.txt(154,129,"湖岸人物册     /     已相遇  %d  /  4"%count,23,g.GOLD)
		g.txt(820,129,"靠近人物按 F 认识他们",18)
	g.card(119,360,1042,320)
	sprite(g,selected,Vector2(242,632),226)
	g.txt(359,415,person.name+"    /    "+person.ref,24,g.GOLD)
	g.txt(360,459,person.bio,19)
	g.txt(360,500,"剧情转述   ·   湖岸场景演绎" if met else "在湖岸找到我，靠近后按 F 交流",17,Color("9edfd8"))
	if met:
		g.draw_multiline_string(g.font,Vector2(360,542),person.lines[g.stage],HORIZONTAL_ALIGNMENT_LEFT,762,22)
	g.txt(360,637,("← →   翻页    %d / 4      "%(selected+1) if journal else "")+"E   返回湖岸",19,g.GOLD)
