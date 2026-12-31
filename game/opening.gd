extends RefCounted
const GEAR=preload("art/gear.png")
const BOAT=Vector2(1140,328)
const WALK=[Vector2(293,383),Vector2(487,259),Vector2(668,425),Vector2(914,310)]
var route_index=0
var leader=WALK[0]
var talking=false
var delivered=false
var clue=""
var pulse=0.0
var pieces=[]
func _init():
	var image=GEAR.get_image()
	var width=image.get_width()/3
	for i in 3:
		var r=image.get_region(Rect2i(i*width,0,width,image.get_height())).get_used_rect()
		r.position.x+=i*width
		pieces.append(Rect2(r))

func tick(a,dt):
	pulse+=dt
	if a.station!=2 or not talking: return
	if leader.distance_to(a.pos)<200 and route_index<3:
		leader=leader.move_toward(WALK[route_index+1],dt*113)
		if leader==WALK[route_index+1]: route_index+=1

func key(a,k):
	if a.station==2 and delivered:
		if k in [KEY_1,KEY_2]:
			if k==KEY_2:
				clue="他们是同一个人。再想想「矶法」译成了什么名字。"
			else:
				a.cleared.assign([0,1,2])
				a.feedback="矶法译出来就是彼得。西门、矶法、彼得都指向同一个人。"
				delivered=false
		return
	if k not in [KEY_E,KEY_SPACE,KEY_ENTER]: return
	if a.station==1:
		var i=a.closest()
		if i>=0:
			a.cleared.append(i)
			if a.cleared.size()==3: a.notice=""
			else: a.warn("已收好"+a.q[3][i]+"！"+a.q[4][i])
		elif a.pos.distance_to(BOAT)<90 and a.cleared.size()==3:
			a.feedback="船桨、渔网、鱼篓都上船了。和安得烈一起准备出海！"
		elif a.cleared.size()<3: a.warn("靠近岸边的渔具，再按 E 拾取。")
		else: a.warn("沿右边的木桥走到渔船旁。")
	elif not talking:
		if a.pos.distance_to(leader)<107: talking=true
		else: a.warn("先去找穿绿衣服的安得烈。")
	elif route_index==3 and a.pos.distance_to(WALK[3]+Vector2(100,0))<119:
		delivered=true
	elif route_index==3: a.warn("走近耶稣，按 E 听他说话。")
	else: a.warn("和安得烈一起走，他会停下来等你。")

func gear(g,i,at,h):
	var r=pieces[i]
	var scale=h/maxf(r.size.x,r.size.y)
	var size=r.size*scale
	g.draw_texture_rect_region(GEAR,Rect2(at-size/2,size),r)

func scene(g,a):
	var guide=a.screen(leader)
	var dock=a.screen(BOAT)
	if a.station==2:
		var walking=talking and route_index<3 and leader.distance_to(a.pos)<200
		var stride=absf(sin(pulse*12))*5 if walking else 0.0
		g.draw_set_transform(guide-Vector2(0,stride),0,Vector2(-1 if walking or route_index==3 else 1,1))
		g.friends.sprite(g,1,Vector2.ZERO,101)
		g.draw_set_transform(Vector2.ZERO)
		if route_index<3: g.bubbles.add(guide,101,"安得烈","E" if not talking and leader.distance_to(a.pos)<107 else "")
		if route_index>=2:
			g.friends.sprite(g,0,a.screen(WALK[3]+Vector2(100,0)),110)
			if route_index==3: g.bubbles.add(a.screen(WALK[3]+Vector2(100,0)),110,"耶稣","E" if a.pos.distance_to(WALK[3]+Vector2(100,0))<119 else "")
		if talking and route_index<3:
			var p=a.screen(WALK[route_index+1])
			for j in range(1,5):
				var v=guide.lerp(p,j/5.0)
				var radius=5+2*sin(pulse*6-j)
				g.draw_circle(v,radius,Color("764519"))
				g.draw_circle(v,radius-2,g.GOLD)
	else:
		var brother=a.screen(Vector2(1013,316))
		g.friends.sprite(g,1,brother,104+sin(pulse*2)*1.6)
		if a.feedback=="" and not a.cleared.is_empty():
			var pack=a.screen(a.pos)+Vector2(-a.face*39,-37+sin(pulse*4)*2)
			gear(g,a.cleared.back(),pack,48)
		if a.side.active or a.side.solved:
			gear(g,1,brother+Vector2(63,-16),82)
		if a.cleared.size()<3:
			if a.bounds().has_point(brother): g.bubbles.add(brother,104,"安得烈")
			return
		if a.feedback!="":
			for i in 3: gear(g,i,a.screen(Vector2(1080+i*42,409)),67)
		elif a.bounds().has_point(dock):
			g.bubbles.add(dock,6,"装船","E" if a.pos.distance_to(BOAT)<90 else "")

func hint(a):
	if a.station==1:
		if a.cleared.size()==3: return "沿木桥走到渔船旁，按 E 装船"
		return "方向键移动，按 E 拾取渔具，和弟弟安得烈出海"
	if not talking: return "走近安得烈，按 E 听他的消息"
	if route_index==3: return "走近耶稣，按 E 了解西门的新名字"
	if leader.distance_to(a.pos)>=200: return "安得烈正在等你，靠近他继续前进"
	return "安得烈找到了弥赛亚！跟着他的脚步走。"

func overlay(g,a):
	if a.station==1:
		for i in 3:
			var at=Vector2(990+i*82,651)
			g.draw_circle(at,35,g.INK)
			g.draw_circle(at,34,g.GOLD if i in a.cleared else Color("829598"),false,2)
			gear(g,i,at,52)
			if i not in a.cleared: g.draw_circle(at,32,Color("102b35bf"))
	elif delivered:
		g.draw_rect(Rect2(0,0,1280,720),Color("08263889"))
		g.card(209,218,862,281)
		g.txt(250,276,"约翰福音 1:42    /    新名字",22,g.GOLD)
		g.txt(250,335,"耶稣给西门取名「矶法」。这个名字译出来是……",26)
		g.txt(250,407,"1    彼得                    2    安得烈",26,g.GOLD)
		g.txt(250,460,clue,19)
