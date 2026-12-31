extends RefCounted

const Fish = preload("fishing.gd")
const Skill = preload("skill_games.gd")
const Icons = preload("challenge_icons.gd")
const EXTRA = [preload("rowing.gd"), preload("balance.gd"), preload("seek.gd"), preload("bread.gd")]
const RECAP = {4:3, 11:4, 40:5, 10:6}
const NAMES = ["深水下网", "一线补网", "接住零碎", "划船竞速", "风浪平衡", "寻找迷羊", "分饼解谜"]
const HINTS = ["金色的鱼游到网心时收网", "绕过破洞，连起所有网结", "左右移篮，连续接住碎饼", "左右换桨，蓄力冲刺", "看准风向，稳住小船", "跟着蹄印，找回三只羊", "分成三组，每组点数相同"]
const LINKS = [
	"03  ·  路 5:1–5    耶稣请西门把船开到水深的地方。",
	"01  ·  太 4:18–22    彼得和安得烈在湖里撒网。",
	"10  ·  约 6:12–13    众人吃饱后，门徒收拾了十二篮零碎。",
	"04  ·  路 5:6–7    西门招呼同伴，另一条船来帮忙。",
	"11  ·  太 14:30–31    彼得在风中呼救，耶稣伸手拉住他。",
	"40  ·  约 21:15–17    湖边吃过早饭，耶稣托付彼得牧养群羊。",
	"10  ·  约 6:12–13    众人吃饱后，门徒收拾了十二篮零碎。"
]
const GOALS = ["三网完美","30 秒内补网","接住全部 16 块","连划 10 次合拍并到岸","七波全部达标","集齐羊群和失落的铃铛","不出错解题"]
const MINT = Color("92efcf")
var selected := 0
var best := []
var badges := {}
var from_story := false

var playing = null
var finished := false
var record := false
var score := 0
var pulse := 0.0
var sample_fish = Fish.new()
var sample_net = Skill.new(1)
var sample_basket = Skill.new(10)

func _init():
	best.resize(NAMES.size())
	best.fill(-1)

func open(story := 0):
	from_story = story in RECAP
	if from_story:
		selected = RECAP[story]
		start()

func card_index(column):
	return posmod(selected + column - 1,NAMES.size())

func card_rect(column):
	return Rect2(162+321*column,219,294,309)

func hit_card(point):
	if playing == null:
		for column in 3:
			if card_rect(column).has_point(point): return card_index(column)
	return -1

func start():
	finished = false
	score = 0
	if selected == 0:
		playing = Fish.new()
		playing.active = true
	elif selected >= 3:
		playing = EXTRA[selected-3].new()
	elif playing != null:
		playing.restart()
	else:
		playing = Skill.new(1 if selected == 1 else 10)

func mastered():
	match selected:
		0: return score==450
		1: return score<=3000
		2: return playing.caught==16
		3: return playing.longest>=10 and passed()
		4: return playing.clears==7
		5: return playing.has_bell
		6: return playing.errors==0
	return false

func finish():
	finished = true
	if selected == 1:
		score = roundi(playing.clock * 100)
	elif selected >= 2:
		score = playing.score
	if mastered(): badges[selected]=true
	record = best[selected] < 0 or (score < best[selected] if selected == 1 else score > best[selected])
	if record: best[selected] = score

func action_state():
	match selected:
		3: return [playing.last_side,playing.boost>0]
		4: return playing.weight
		5: return [playing.found,playing.has_bell]
		6: return playing.cuts.size()
	return null

func passed():
	match selected:
		3: return playing.meters>=playing.GOAL
		4: return playing.clears>=5
	return true

func tick(dt,effects=null):
	pulse += dt
	if playing == null or finished: return
	playing.tick(dt)
	if selected != 0 and playing.finished:
		finish()
		if selected>=3 and effects!=null: effects.cue(passed())

func input(_g,k) -> bool:
	var confirm = k in [KEY_E,KEY_SPACE,KEY_ENTER]
	if k == KEY_ESCAPE:
		if playing == null: return true
		playing = null
		finished = false
		return from_story
	elif playing == null:
		if k >= KEY_1 and k < KEY_1 + NAMES.size(): selected = k - KEY_1
		if k in [KEY_LEFT,KEY_A]: selected = card_index(0)
		if k in [KEY_RIGHT,KEY_D]: selected = card_index(2)
		if confirm: start()
	elif finished and selected==6 and k==KEY_C:
		var next_layout=(playing.layout+1)%playing.ROWS.size()
		start()
		playing.layout=next_layout
	elif k == KEY_R:
		var layout=playing.layout if selected==6 else 0
		start()
		if selected==6: playing.layout=layout
	elif not finished:
		if selected != 0:
			var before=action_state()
			playing.key(k)
			if playing.finished:
				finish()
				if selected>=3: _g.effects.cue(passed())
			elif k!=KEY_C and before!=action_state():
				_g.effects.cue(false)
		elif confirm:
			var before = playing.caught
			var done = playing.pull()
			if playing.caught > before:
				score += 100 + (50 if playing.combo else 0)
				_g.effects.cue(true)
			else:
				score -= 10
				_g.effects.cue(false)
			if done:
				score = maxi(score,0)
				finish()
	return false

func value(i,n):
	if n < 0: return "待挑战"
	return "%.2f 秒"%(n/100.0) if i == 1 else "%d 分"%n

func preview(g,i,x):
	g.draw_rect(Rect2(x,233,270,176),Color("103644"))
	if i >= 3:
		Icons.draw(g,i,x,pulse)
	elif i == 0:
		for j in 12:
			var p = Vector2(x+20+j*47%208,246+j*13)
			g.draw_line(p,p+Vector2(16+6*sin(pulse+j),0),Color("327079"),2)
		sample_fish.swimmer(g,Vector2(x+90,363),1,0.83,false,pulse*6)
		sample_fish.swimmer(g,Vector2(x+151+14*sin(pulse),304),1,1.7,true,pulse*7)
	else:
		g.draw_set_transform(Vector2(x-82,145),0,Vector2.ONE*0.48)
		if i == 1:
			sample_net.path = [0,5,10,15,16,17,12,13,18]
			sample_net.clock = pulse
			sample_net.draw_net(g)
		else:
			sample_basket.drops = [Vector2(1,294),Vector2(3,244),Vector2(2,395+36*sin(pulse*2))]
			sample_basket.draw_basket(g)
		g.draw_set_transform(Vector2.ZERO)

func draw(g):
	g.draw_set_transform(Vector2.ZERO)
	g.draw_rect(Rect2(-g.position,Vector2(1280,720)+g.position*2),Color("061e2bc9"))
	if playing == null:
		g.card(128,90,1024,540)
		g.txt(174,157,"快捷挑战",36,g.GOLD)
		g.txt(870,153,"已获徽章   %d / 7"%badges.size(),20,MINT)
		g.txt(174,197,"游戏演绎   ·   "+LINKS[selected],18,MINT)
		g.txt(870,197,"徽章保留，最佳限本次",17)
		for j in NAMES.size():
			var active = j == selected
			g.draw_circle(Vector2(470+j*56,146),18 if active else 15,g.GOLD if active else Color("305660"))
			g.txt(465+j*56,153,str(j+1),18,Color("15323b") if active else Color.WHITE)
		for column in 3:
			var i = card_index(column)
			var x = 174+column*321
			var tint = g.GOLD if i == selected else Color("5a8589")
			g.draw_rect(card_rect(column),Color("204c53") if i == selected else Color("102e3b"))
			g.draw_rect(card_rect(column),tint,false,3 if i == selected else 1)
			preview(g,i,x)
			g.txt(x+6,453,str(i+1)+"    "+NAMES[i],27,g.GOLD if i == selected else Color.WHITE)
			g.txt(x+6,499,"最佳   "+value(i,best[i]),20,MINT)
			if i in badges:
				g.draw_circle(Vector2(x+235,491),17,g.GOLD)
				g.txt(x+225,498,"星",19,Color("123440"))
		g.txt(170,588,"← →  选择      1–7  直达      E  开始      Esc  首页",21,g.GOLD)
		g.txt(792,588,HINTS[selected],21)
	elif finished:
		if selected==6:
			playing.draw(g)
			g.card(72,532,1136,139)
			g.txt(107,576,"解题成功   %d 分"%score,24,g.GOLD)
			g.txt(372,576,LINKS[6],21,MINT)
			g.txt(107,633,"R  再来一局     C  下一题     Esc  "+("返回剧情" if from_story else "返回选择"),21)
			g.txt(770,633,"获得徽章  ·  无失误" if mastered() else "徽章目标  ·  不出错解题",20,g.GOLD)
			return
		g.card(278,127,724,466)
		g.txt(334,196,NAMES[selected]+"   ·   本轮结束",30,g.GOLD)
		g.txt(334,242,LINKS[selected],19,MINT)
		g.txt(390,328,value(selected,score),38,MINT)
		var highlight=record and (selected<3 or passed()) and score>0
		g.txt(658,325,"刷新最佳！" if highlight else "最佳   "+value(selected,best[selected]),23,g.GOLD)
		var detail = "三次收网完成，正中网心每次多得 50 分"
		if selected == 1: detail = "18 个网结全部连好！用时越短越好"
		if selected == 2: detail = "接住了 %d / 16 块碎饼"%playing.caught
		if selected >= 3: detail = playing.message
		if selected==3: detail+="     最高连击 %d"%playing.longest
		g.txt(334,393,detail,21)
		if selected==4:
			for i in playing.results.size():
				g.txt(338+i*88,433,"%d波 %d"%[i+1,playing.results[i]],17,MINT if playing.results[i]>=60 else Color("ffa487"))
		g.txt(334,481,("赢得徽章   ·   " if mastered() else "徽章目标   ·   ")+GOALS[selected],21,g.GOLD)
		g.txt(334,548,"R  再来一局        Esc  "+("返回剧情" if from_story else "返回选择"),22,g.GOLD)
	elif selected == 0:
		playing.render(g,true)
		g.card(214,590,852,60)
		g.txt(252,630,"得分  %d     每网 100 分，完美加 50 分，落空扣 10 分       R  重试"%score,20,MINT)
	elif selected >= 3:
		playing.draw(g)
	else:
		playing.draw(g,g.position,selected==1)
		g.draw_rect(Rect2(180,563,548,44),Color("102e3b"))
		g.txt(193,595,"R   再来一局      ·      Esc   返回选择",20,g.GOLD)
