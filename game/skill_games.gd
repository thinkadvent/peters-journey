extends RefCounted
# Short, optional exercises. A round never writes to campaign progress.
const TITLES={1:"一线补网",10:"接住零碎"}
const HOLES=[[7,8],[8,11],[11,12]]
const MINT=Color("92efcf")
const DIM=Color("426778")
const WATER=Color("103644")
const LANES=[0,2,4,1,3,2,0,3,1,4,2,1,0,2,4,3]
var station:int
var round_id=0
var finished=false
var score=0
var clock=0.0
var message=""
var path=[0]
var basket=2
var drops=[]
var launched=0
var next_drop=0.6
var combo=0
var caught=0

func _init(id:int):
	station=id

func restart():
	round_id+=1
	finished=false
	score=0
	clock=0.0
	message=""
	path=[0]
	basket=2
	drops.clear()
	launched=0
	next_drop=0.6
	combo=0
	caught=0

func key(k):
	if k==KEY_R:
		restart()
		return
	if finished: return
	var dx=int(k in [KEY_D,KEY_RIGHT])-int(k in [KEY_A,KEY_LEFT])
	if station==10:
		basket=clampi(basket+dx,0,4)
		return
	var dy=int(k in [KEY_S,KEY_DOWN])-int(k in [KEY_W,KEY_UP])
	if k in [KEY_BACKSPACE,KEY_Z]:
		if path.size()>1: path.pop_back()
		message=""
	elif dx or dy:
		var head:int=path.back()
		var target=head+dx+5*dy
		if target<0 or target>=20 or abs(target%5-head%5)>1: return
		if target in HOLES[round_id%3]:
			message="绕过破洞"
		elif path.size()>1 and target==path[-2]:
			path.pop_back()
			message=""
		elif target in path:
			message="这里已经穿过了"
		elif target==19 and path.size()!=17:
			message="先连好余下的网结"
		else:
			path.append(target)
			message=""
			finished=target==19
	score=(path.size()-1)*10

func tick(dt):
	if finished: return
	clock+=dt
	if station!=10: return
	if launched<LANES.size() and clock>=next_drop:
		var lane=(LANES[launched]+round_id)%5
		drops.append(Vector2(lane,218))
		launched+=1
		next_drop+=1.05-0.025*launched
	for i in range(drops.size()-1,-1,-1):
		drops[i].y+=dt*(165+clock*7)
		if drops[i].y<478: continue
		if int(drops[i].x)==basket:
			combo+=1
			caught+=1
			var points=10+mini(combo-1,5)*2
			score+=points
			message="+%d   连收 %d 块"%[points,combo]
		else:
			combo=0
			message="漏了一块，继续！"
		drops.remove_at(i)
	finished=launched==LANES.size() and drops.is_empty()

func draw(g,margin,timed=false):
	g.draw_set_transform(Vector2.ZERO)
	g.draw_rect(Rect2(-margin,Vector2(1280,720)+margin*2),Color("071c2880"))
	g.card(148,102,984,526)
	g.txt(192,157,TITLES[station],32,g.GOLD)
	g.txt(385,154,"可选练习  ·  玩法演绎",18)
	g.txt(844,156,("用时    %.2f 秒"%clock) if timed else ("得分    %03d"%score),24,MINT)
	g.draw_rect(Rect2(190,190,530,360),WATER)
	if station==1:
		draw_net(g)
		g.txt(765,241,"网结    %02d / 18"%path.size(),25,g.GOLD)
		g.txt(765,306,"方向键穿线，每个结只过一次。",20)
		g.txt(765,346,"绕开破洞，最后连到金色圆环。",20)
		g.txt(765,386,"按 Z 或原路返回，撤回一步。",20)
	else:
		draw_basket(g)
		g.txt(765,241,"接住    %02d / %d"%[caught,LANES.size()],25,g.GOLD)
		g.txt(765,306,"按 ← → 或 A D 移动篮子。",20)
		g.txt(765,346,"每按一次移动一格。",20)
		g.txt(765,386,"连续接住碎饼，分数会更高。",20)
	if finished:
		var result="整张网都连好了！" if station==1 else ("全接住了！" if caught==LANES.size() else "本轮结束")
		g.txt(765,479,result,25,MINT)
	else:
		g.txt(765,479,message,22,MINT)
	g.txt(193,595,"R   再来一局      ·      Esc   回到旅程",20,g.GOLD)
	g.txt(764,595,"练习得分不影响故事进度",18)

func knot(i:int):
	return Vector2(247+104*(i%5),238+88*floori(i/5.0))

func draw_net(g):
	var holes=HOLES[round_id%3]
	for i in 20:
		if i in holes: continue
		for j in [i+1,i+5]:
			if j<20 and j not in holes and abs(j%5-i%5)<=1:
				g.draw_line(knot(i),knot(j),DIM,2,true)
	for i in range(1,path.size()):
		g.draw_line(knot(path[i-1]),knot(path[i]),MINT,6,true)
	for i in 20:
		var p=knot(i)
		if i in holes:
			for d in [-1,1]:
				g.draw_line(p-Vector2(8,8*d),p+Vector2(8,8*d),DIM,4,true)
			continue
		g.draw_circle(p,11,MINT if i in path else Color("90acb4"))
		g.draw_circle(p,5,WATER)
		if i==19: g.draw_arc(p,20,0,TAU,40,g.GOLD,4,true)
	g.draw_arc(knot(path.back()),24+2*sin(clock*6),0,TAU,40,MINT,3,true)

func draw_basket(g):
	for i in 5:
		var x=247+i*104
		if i==basket: g.draw_rect(Rect2(x-48,197,96,346),Color("92efcf17"))
		g.draw_line(Vector2(x,211),Vector2(x,526),DIM,1)
	for drop in drops:
		var p=Vector2(247+104*drop.x,drop.y)
		g.draw_circle(p,17,Color("ab5e30"))
		g.draw_circle(p-Vector2(0,3),15,g.GOLD)
		for j in [-1,0,1]:
			var center=p+Vector2(7*j,-3)
			g.draw_line(center-Vector2(2,5),center+Vector2(2,5),Color("c3803a"),3,true)
	var b=Vector2(247+104*basket,478)
	g.draw_colored_polygon(PackedVector2Array([b+Vector2(-44,0),b+Vector2(44,0),b+Vector2(30,44),b+Vector2(-30,44)]),Color("ba713c"))
	for i in 4:
		var rim=Vector2(45-i*5,0)
		var row=b+Vector2(0,i*12)
		g.draw_line(row-rim,row+rim,g.GOLD,6 if i==0 else 3,true)
