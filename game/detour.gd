extends RefCounted
# Optional play exercises. Anchors use the same world coordinates as the cast.
const SkillGames=preload("skill_games.gd")
const GAMES=SkillGames.TITLES
var game
const PATHS={
	1:[Vector2(996,320),"到右边木桥找安得烈","帮安得烈补网","左右交替穿线，从左边开始","兄弟俩合力补好了网。"],
	10:[Vector2(892,389),"去草坡右侧的篮子旁","清点剩下的零碎","约 6:13  收拾起来装满了几篮？","十二篮零碎都收好了。"],
	16:[Vector2(835,431),"去山右侧找约翰","一起下山","太 17:1  包括彼得，耶稣带了几位门徒上山？","彼得、雅各和约翰一同上了山。"],
	19:[Vector2(637,526),"去地毯南面的门口","守在门边","停下脚步，按住 F 安静等候","随时准备开门，原来这就是警醒。"],
	29:[Vector2(602,305),"去园子中间找雅各","陪伴守望","停下脚步，按住 F 守望片刻","想起耶稣提醒门徒要警醒祷告。"],
	33:[Vector2(356,345),"去左侧公鸡旁回想三次否认","回想彼得的三次否认","路 22:61  鸡叫以前，彼得几次否认主？","他想起主说过的话，出去痛哭。"],
	42:[Vector2(525,408),"到左边安得烈身旁","清点同行者","不算耶稣，算上彼得，山上有几位门徒？","十一位门徒一同来到加利利的山上。"]
}
const ANSWERS={10:12,16:3,33:3,42:11}
var solved=false
var active=false
var value=0
var held=0.0
var retry=false
var skill=0

static func count(p):
	var n=0
	for id in PATHS:
		if p.has("side_%02d"%id): n+=1
	return n

static func ability(n):
	if n>=6: return "轻跑、洞察、从容已掌握"
	if n>=3: return "洞察扩大手记范围，满 6 点放宽时机"
	if n>=1: return "按住 Shift 轻跑，满 3 点扩大手记范围"
	return "完成一站或一项支线，学会 Shift 轻跑"

func near(a):
	return not solved and at_anchor(a)

func can_play(a):
	return solved and a.station in GAMES and at_anchor(a)

func at_anchor(a):
	return a.noted and a.station in PATHS and a.exploring() and a.pos.distance_to(PATHS[a.station][0])<82

func finish(a):
	active=false
	solved=true
	a.feedback="支线完成   ·   "+PATHS[a.station][4]+"    行动经验 +1"

func input(a,k):
	if not active:
		if k!=KEY_F or a.feedback!="": return false
		if can_play(a):
			game=SkillGames.new(a.station)
		elif not near(a): return false
		active=true
		value=0
		held=0
		retry=false
		return true
	if k==KEY_ESCAPE:
		game=null
		active=false
		return true
	if game:
		game.key(k)
		return true
	var dir=int(k in [KEY_D,KEY_RIGHT])-int(k in [KEY_A,KEY_LEFT])
	if a.station==1 and dir:
		retry=dir!=(-1 if value%2==0 else 1)
		if not retry: value+=1
		if value==4: finish(a)
	elif a.station in ANSWERS:
		value=clampi(value+dir,0,15)
		if dir: retry=false
		if k in [KEY_E,KEY_ENTER,KEY_SPACE]:
			if value==ANSWERS[a.station]: finish(a)
			else: retry=true
	return true

func tick(a,dt):
	if game:
		game.tick(dt)
		return
	if a.station in [19,29]:
		held=move_toward(held,1.0 if Input.is_key_pressed(KEY_F) else 0.0,dt/1.6)
		if held>=1: finish(a)

func draw(g,a):
	if game:
		game.draw(g,a.margin)
		return
	var task=PATHS[a.station]
	g.card(26,568,1228,134)
	g.txt(55,610,"支线演绎   /   "+task[2]+"     ·     "+task[3],21,g.GOLD)
	g.txt(1090,610,"Esc  离开",18)
	if a.station==1:
		for i in 5:
			var p=Vector2(637+i*60,658)
			if i: g.draw_line(p-Vector2(60,0),p,Color("d89c59"),4)
			g.draw_circle(p,10,a.CYAN if i<=value else (g.GOLD if retry and i==value+1 and sin(a.time*9)>0 else Color("62767b")))
		g.txt(55,667,("这次没穿过，进度保留    " if retry else "")+("←   左穿" if value%2==0 else "→   右穿"),22)
	elif a.station in ANSWERS:
		g.txt(55,667,"←   减少      %02d      增加   →       E  确认"%value,22,a.CYAN)
		if retry: g.txt(620,667,"再想一想，可以继续调整数字。",20)
	else:
		g.txt(55,667,"按住 F    ·    松开可以重新开始",20)
		g.draw_rect(Rect2(528,651,560,10),Color("466571"))
		g.draw_rect(Rect2(528,651,560*held,10),a.CYAN)
