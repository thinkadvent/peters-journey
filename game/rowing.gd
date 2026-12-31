extends RefCounted

const GOAL := 150.0
const LIMIT := 30.0
const MINT := Color("93f2d7")
const FOAM := Color("d9fff9a0")
var finished := false
var score := 0
var message := ""
var elapsed := 0.0
var meters := 0.0
var rival := 0.0
var speed := 0.0
var boost := 0.0
var energy := 0
var last_side := 0
var age := 0.0
var streak := 0
var longest := 0
var feedback := "任选一侧起桨"
var flash := 0.0

func key(k):
	if finished: return
	if k == KEY_SPACE:
		if energy == 5 and boost <= 0:
			energy = 0
			boost = 2.3
			feedback = "冲刺！继续划桨"
		else:
			feedback = "合拍五次蓄满力"
		flash = 0.7
		return
	var side := 0
	if k in [KEY_A, KEY_LEFT]: side = -1
	if k in [KEY_D, KEY_RIGHT]: side = 1
	if side == 0: return
	flash = 0.6
	if last_side == side:
		feedback = "换另一侧划桨"
		return
	if last_side != 0 and age < 0.24:
		feedback = "太快了，稍等"
		return
	var on_beat := last_side != 0 and age >= 0.32 and age <= 0.80001
	if on_beat:
		streak += 1
		longest = maxi(longest,streak)
		energy = mini(energy + 1, 5)
		feedback = "合拍 × %d" % streak
	else:
		streak = 0
		feedback = "起桨！" if last_side == 0 else ("再快一点" if age > 0.80001 else "稍慢一点")
	speed = minf(11.0, speed + (4.8 if on_beat else 2.5))
	last_side = side
	age = 0.0

func current() -> float:
	if meters >= 40 and meters < 75: return -1.7
	if meters >= 100 and meters < 130: return 1.5
	return 0.0

func tick(dt):
	if finished: return
	var remaining := minf(dt, LIMIT - elapsed)
	while remaining > 0 and not finished:
		var step := minf(remaining, 1.0 / 60.0)
		remaining -= step
		elapsed += step
		age += step
		if age > 0.80001: streak = 0
		flash = maxf(0, flash - step)
		var pace := maxf(0, speed + current() + (4.0 if boost > 0 else 0.0))
		meters = minf(GOAL, meters + step * pace)
		speed *= exp(-step)
		boost = maxf(0, boost - step)
		if elapsed > 2.0:
			rival = minf(GOAL, rival + step * (6.65 + 0.6 * sin(elapsed * 1.3)))
		if meters >= GOAL or elapsed >= LIMIT - 0.00001:
			finished = true
			score = int(meters) * 10
			if meters >= GOAL:
				score += roundi((LIMIT - elapsed) * 50)
				if rival < GOAL: score += 300
				message = ("领先抵达！" if rival < GOAL else "顺利抵达！") + " 用时 %.1f 秒" % elapsed
			else:
				message = "划了 %d 米，试试每半秒换一次桨" % int(meters)

func hull(g, scale_factor, color):
	var shape := PackedVector2Array()
	for v in [Vector2(-76,-16),Vector2(-57,-26),Vector2(-20,-30),Vector2(36,-27),
		Vector2(68,-18),Vector2(94,0),Vector2(68,18),Vector2(36,27),Vector2(-20,30),
		Vector2(-57,26),Vector2(-76,16)]:
		shape.append(v * scale_factor)
	g.draw_colored_polygon(shape, color)

func boat(g, pos, player, factor = 1.0):
	var cloth := Color("ffc858") if player else Color("f38563")
	var moving := speed if player else (6.6 if elapsed > 2.0 else 0.0)
	var pitch := last_side * 0.06 * exp(-age * 5) if player else 0.025 * sin(elapsed * 6)
	g.draw_set_transform(pos + Vector2(-6,7), pitch, Vector2.ONE * factor)
	hull(g,1.08,Color("082f467a"))
	g.draw_set_transform(pos, pitch, Vector2.ONE * factor)
	for s in [-1,1]:
		for j in 6:
			var t := fposmod(j / 6.0 + elapsed * 1.3,1.0)
			var p := Vector2(46 - 240 * t, s * (26 + 30 * t + 3 * sin(t * 15)))
			g.draw_line(p,p + Vector2(20, -4 * s),Color(0.86,1,0.95,(1-t)*moving*0.085),3,true)
	hull(g,1.04,Color("482c27"))
	hull(g,1.0,Color("f3bc71"))
	hull(g,0.91,Color("ac6436"))
	hull(g,0.84,Color("663623"))
	for j in 5:
		var w := 51.0 - absf(j-2) * 6
		g.draw_rect(Rect2(-w-5,-18 + j*7,w*2+12,6), Color("98532e"))
	for x in [-48,-13,32]:
		g.draw_rect(Rect2(x-1,-22,11,46), Color("5e3525"))
		g.draw_rect(Rect2(x,-22,8,43), Color("e9a560"))
		g.draw_line(Vector2(x,-21),Vector2(x,20),Color("ffda91"),2)
	for i in 3:
		g.draw_arc(Vector2(49,0),5+i*3,0,TAU,24,Color("efca8d"),2,true)
	g.draw_colored_polygon(PackedVector2Array([Vector2(61,-16),Vector2(91,0),Vector2(61,16),Vector2(69,0)]),cloth)
	for s in [-1,1]:
		var sweep := sin(elapsed * 6 + s * 1.57) * 28 if moving > 0 else 0.0
		if player:
			sweep = -sin(minf(age,0.5)*TAU) * 39 if s == last_side else 0.0
		var grip := Vector2(-16-sweep*0.2,s*10)
		var tip := Vector2(-16+sweep,s*83)
		var start := grip.lerp(tip,0.68)
		g.draw_line(grip,tip,Color("553525"),7,true)
		g.draw_line(grip,tip,Color("ffd68f"),4,true)
		g.draw_line(start,tip,Color("693e27"),13,true)
		g.draw_line(start,tip,cloth,9,true)
		if moving > 0 and absf(sweep) > 8:
			g.draw_arc(tip,13,0.6,5.7,18,FOAM,2,true)
		g.draw_line(Vector2(1,s*7),grip,Color("f2b67f"),7,true)
		g.draw_circle(grip,4,Color("ffcc99"))
	g.draw_circle(Vector2(1,1),15,Color("422b23"))
	g.draw_circle(Vector2(1,-1),14,cloth)
	g.draw_circle(Vector2(-4,-1),10,Color("462726"))
	g.draw_circle(Vector2(-7,-1),8,Color("653a28"))
	g.draw_line(Vector2(-3,-10),Vector2(-3,8),Color("fff2cd"),4,true)
	g.draw_set_transform(Vector2.ZERO)

func lake(g):
	for i in 60:
		var tint := Color("18546c").lerp(Color("3aa498"),0.5+0.5*sin(i*0.073+0.5))
		g.draw_rect(Rect2(0,i*12,1280,12),tint)
	for i in 235:
		var x := fposmod(i*317.5 - meters*16 + 8*sin(elapsed+i),1380)-80
		var y := 80.0 + i*173%500 + 4*cos(elapsed*1.5+i)
		var light := Color("e0ffef52") if i%4 == 0 else Color("15586945")
		g.draw_line(Vector2(x,y),Vector2(x+12+i%49,y),light,1+i%3,true)
		if i%5 == 0:
			g.draw_line(Vector2(x+17,y+6),Vector2(x+39,y+6),light,2,true)
	for i in 16:
		var x := 414.0 + (10*i-meters)*16
		if x < -40 or x > 1320: continue
		if i == 15 or i == 0:
			g.draw_dashed_line(Vector2(x,110),Vector2(x,560),Color("fff4baab"),5,12)
		for y in [350]:
			var p := Vector2(x,y+2*sin(elapsed*3+i))
			g.draw_arc(p,15,0,TAU,20,FOAM,1,true)
			g.draw_circle(p+Vector2(0,3),10,Color("11495a"))
			g.draw_circle(p,9,Color("b17641") if i%5 else g.GOLD)
			g.draw_circle(p-Vector2(2,3),4,Color("fff3cc"))
		if i == 15 and x <= 1256: g.txt(x-22,162,"终点",20,g.GOLD)

func draw(g):
	g.draw_set_transform(Vector2.ZERO)
	lake(g)
	var other := clampf(320+(rival-meters)*16,160,1080)
	boat(g,Vector2(other,241),false)
	boat(g,Vector2(320,454),true)
	g.card(other+100,219,95,42)
	g.txt(other+114,248,"对手船",21)
	g.card(420,432,95,42)
	g.txt(435,461,"你的船",21,g.GOLD)
	if last_side!=0:
		var ready := age>=0.32 and age<=0.80001
		g.card(420,479,168,46)
		g.txt(439,510,("← " if last_side>0 else "→ ")+("换桨！" if ready else ("再起桨" if age>0.8 else "稍等")),22,MINT if ready else g.GOLD)
	g.card(20,14,1240,82)
	g.txt(46,66,"划船竞速",30,g.GOLD)
	g.txt(205,64,"湖上练习",19,MINT)
	g.txt(334,64,"%d / 150 米" % int(meters),24)
	g.txt(523,64,"剩 %.1f 秒" % (LIMIT-elapsed),24,g.GOLD)
	var gap := meters-rival
	g.txt(708,64,("领先" if gap >= 0 else "落后")+" %.1f 米" % absf(gap),22)
	g.txt(989,63,"Esc  返回      R  重试",21,MINT)
	g.card(20,580,1240,123)
	var prompt := "← 左桨" if last_side > 0 else "→ 右桨"
	if last_side == 0: prompt = "← 或 →"
	g.txt(46,632,prompt,30,g.GOLD)
	g.txt(46,675,"左右交替划",20)
	var off_beat := age > 0.80001 or last_side == 0
	g.txt(232,623,("按左侧提示重新起桨" if last_side!=0 else "先按任意一侧起桨") if off_beat else "白点进入绿区时换桨",20)
	g.draw_rect(Rect2(232,651,300,12),Color("456375"))
	g.draw_rect(Rect2(328,651,144,12),MINT)
	if not off_beat: g.draw_circle(Vector2(232+300*age,657),9,Color.WHITE)
	var flow := "逆流" if current() < 0 else ("顺流" if current() > 0 else "静水")
	g.txt(589,625,flow+"  ·  %.1f 米/秒" % maxf(0,speed+current()+(4 if boost>0 else 0)),21,MINT)
	g.txt(589,674,feedback if flash > 0 or last_side == 0 else "约每半秒划一次",22,g.GOLD)
	for i in 5:
		g.draw_rect(Rect2(912+i*59,611,51,15),g.GOLD if i<energy else Color("456375"))
	var action := "合拍五次，按空格冲刺"
	if boost>0: action = "冲刺中   %.1f 秒" % boost
	elif energy==5: action = "已蓄满！按空格冲刺"
	g.txt(912,674,action,22,g.GOLD if energy==5 or boost>0 else Color.WHITE)
