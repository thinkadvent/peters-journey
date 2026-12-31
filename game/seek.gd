extends RefCounted

const HILL = preload("art/hill.png")
const Props = preload("props.gd")
const REACH = 86.0
const MINT = Color("84ffdb")
const INK = Color("15323b")
const RIBBONS = [Color("ee6548"), Color("30b7cc"), Color("ad7deb")]
# Alternate sides so that every new trail starts outside interaction range.
const BEDS = [
	[Vector2(222,258), Vector2(348,425), Vector2(258,570)],
	[Vector2(1050,214), Vector2(1134,390), Vector2(948,554)]
]
var props = Props.new()
var pos := Vector2(640,410)
var spots: Array[Vector2] = []
var flock: Array[Vector2] = []
var rescued: Array[int] = []
var bell := Vector2(640,206)
var has_bell := false
var found := 0
var face := 1.0
var moving := false
var clock := 0.0
var notice := 0.0
var missed := false
var finished := false
var score := 0
var message := ""

func _init():
	bell.x = [480,800].pick_random()
	var side := randi_range(0,1)
	var bed := randi_range(0,2)
	spots.append(BEDS[side][bed])
	spots.append(BEDS[1-side].pick_random())
	spots.append(BEDS[side][(bed+randi_range(1,2))%3])

func tick(dt):
	if finished: return
	var direction := Vector2(
		int(Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A)),
		int(Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W)))
	move_player(direction,dt)

func move_player(direction: Vector2, dt: float):
	if finished: return
	clock += dt
	notice = maxf(0.0,notice-dt)
	var previous := pos
	pos = (pos+direction.normalized()*dt*260).clamp(Vector2(120,198),Vector2(1190,604))
	moving = pos != previous
	if direction.x: face = signf(direction.x)
	var lead := pos
	for i in found:
		var gap := 82.0 if i==0 else 70.0
		# Let Peter pass a lamb on a turn instead of pushing it ahead of him.
		var advance := maxf(0.0,lead.distance_to(flock[i])-gap)
		flock[i] = flock[i].move_toward(lead,minf(advance,dt*320))
		lead = flock[i]

func nearest() -> int:
	# Tracks point to the closest missing lamb, but every route is valid.
	var choice := -1
	for i in spots.size():
		if i in rescued: continue
		if choice<0 or pos.distance_squared_to(spots[i]) < pos.distance_squared_to(spots[choice]):
			choice=i
	return choice

func key(k):
	if finished or k not in [KEY_E,KEY_SPACE,KEY_ENTER]: return
	if not has_bell and pos.distance_to(bell)<=60:
		has_bell=true
		missed=false
		notice=1.8
		score+=100
		return
	var choice := nearest()
	if notice>0.8 and not missed and pos.distance_to(spots[choice])>REACH: return
	notice = 1.2
	missed = pos.distance_to(spots[choice]) > REACH
	if missed: return
	rescued.append(choice)
	flock.append(spots[choice])
	found += 1
	score += 100
	if found == spots.size():
		finished = true
		score += maxi(0,300-roundi(clock*10))
		message = ("找回羊铃！额外 100 分" if has_bell else "三只小羊都归队了！")+"   %.1f 秒"%clock

func tracks(g,goal):
	var distance := pos.distance_to(goal)
	var heading := pos.direction_to(goal)
	var normal := heading.orthogonal()
	for i in 7:
		var stride := 64+i*44
		if stride > distance-40: break
		var point := pos + heading*stride + normal*(6 if i%2 else -6)
		var lit := int(clock*6)%7 == i
		g.draw_set_transform(point,heading.angle())
		for sign_y in [-1,1]:
			var toe := Vector2(0,sign_y*4)
			g.draw_line(toe-Vector2(6,0),toe+Vector2(6,-sign_y*2),INK,8,true)
			g.draw_line(toe-Vector2(5,0),toe+Vector2(5,-sign_y*2),MINT if lit else g.GOLD,4,true)
	g.draw_set_transform(Vector2.ZERO)

func lamb(g,foot,index,lead,following):
	var bounce := absf(sin(clock*11+index))*5 if following and moving else 0.0
	var facing := -1 if lead.x < foot.x else 1
	g.draw_set_transform(foot,0,Vector2(1,0.26))
	g.draw_circle(Vector2.ZERO,30,Color("48251c64"))
	g.draw_set_transform(foot-Vector2(0,30+bounce),0,Vector2(2*facing,2))
	props.g = g
	props.animals("lamb")
	props.block(5,4,7,2,RIBBONS[index])
	props.orb(10,7,1.6,Props.GOLD)
	props.orb(6,-5,2.6,Props.DARK)
	props.orb(6,-5,1.4,"ffad91")
	props.orb(9,2,1.2,"ffad91")
	props.orb(11,-1,0.7,Props.INK)
	props.g = null
	g.draw_set_transform(Vector2.ZERO)

func draw(g):
	g.draw_texture_rect(HILL,Rect2(0,0,1280,720),false)
	var hint := "任选一只，靠近按 E 让它跟上"
	var choice := nearest()
	var goal := pos if finished else spots[choice]
	var distance := pos.distance_to(goal)
	if not finished: tracks(g,goal)
	if not has_bell:
		# Glint on the high path. There is no required detour.
		var shine := 4.0+2.0*sin(clock*5)
		g.draw_circle(bell,14,Color("fff7994a"))
		g.draw_line(bell-Vector2(0,shine*2),bell+Vector2(0,shine*2),Color.WHITE,3)
		g.draw_line(bell-Vector2(shine,0),bell+Vector2(shine,0),Color.WHITE,3)
		if pos.distance_to(bell)<154:
			g.draw_circle(bell,10,INK)
			g.draw_circle(bell,8,g.GOLD)
			g.draw_line(bell-Vector2(5,0),bell+Vector2(5,0),INK,3)
			if pos.distance_to(bell)<=60: hint="发现羊铃！按 E 拾起"
	for i in spots.size():
		if i not in rescued and pos.distance_to(spots[i])<=262:
			var foot := spots[i]
			if absf(foot.x-pos.x)<48 and absf(foot.y-pos.y)<60:
				foot.x=pos.x+(-54 if foot.x<640 else 54)
			lamb(g,foot,i,pos,false)
	for i in range(found-1,-1,-1):
		lamb(g,flock[i],rescued[i],pos if i==0 else flock[i-1],true)
	g.draw_set_transform(pos,0,Vector2(1,0.32))
	g.draw_circle(Vector2.ZERO,36,INK,false,12)
	g.draw_circle(Vector2.ZERO,36,MINT,false,6)
	var bounce := absf(sin(clock*14))*5 if moving else 0.0
	g.draw_set_transform(pos-Vector2(0,bounce),0,Vector2(face,1))
	g.draw_texture_rect(g.HERO,Rect2(-49,-106,98,108),false)
	g.draw_set_transform(Vector2.ZERO)
	if not finished and distance <= 262:
		var near := distance <= REACH
		var tag := goal-Vector2(0,82+3*sin(clock*5))
		if absf(goal.x-pos.x)<94 and tag.y>pos.y-128 and tag.y<pos.y+28:
			tag.x = clampf(tag.x+(108 if goal.x>=pos.x else -108),60,1220)
		g.card(tag.x-51,tag.y-20,102,40)
		g.txt(tag.x-34,tag.y+7,"E  找回" if near else "咩～",20,MINT if near else g.GOLD)
		if near: hint = "就在这里！按 E 让小羊跟上"
	if notice > 0 and distance > REACH and (has_bell or pos.distance_to(bell)>60):
		hint = "还太远，跟着蹄印再走近一点" if missed else "小羊跟上了！去找下一串蹄印"
	if has_bell and notice>1.2: hint="捡到了羊铃！额外 100 分"
	g.card(28,20,1224,66)
	g.txt(54,63,"寻找迷羊",28,g.GOLD)
	g.txt(205,61,"草坡练习 · 游戏演绎",19,MINT)
	g.txt(528,62,"已找回   %d / 3"%found,23)
	g.txt(776,62,"%.1f 秒"%clock,22,g.GOLD)
	g.txt(1002,61,"Esc  返回      R  重试",20)
	g.card(156,636,968,62)
	g.txt(190,676,"方向键 / WASD  移动",21,MINT)
	g.txt(473,676,message if finished else hint,22)
	g.txt(894,676,"羊铃  +100" if has_bell else "30 秒内有加分",20,g.GOLD)
