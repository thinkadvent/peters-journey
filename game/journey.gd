extends RefCounted
const Story = preload("route.gd")
const Witness=preload("witness.gd")
var save_path: String
var active := false
var cursor := 0
var found := {}
var target := -1
var hint := ""
var config := ConfigFile.new()

func _init(path := "user://journey.cfg"):
	save_path=path
	if config.load(save_path)==OK:
		for i in range(42):
			if config.get_value("stars",str(i),false): found[i]=true

func challenge():
	var pool := []
	for i in range(42):
		if not found.has(i): pool.append(i)
	if pool.is_empty():
		hint="全程 42 枚印记已集齐！"
		return
	target=pool.pick_random()
	cursor=target/6*6
	hint="在这段旅程中找出符合线索的一站"

func key(k):
	if k in [KEY_ESCAPE,KEY_M]:
		active=false
		return
	if k==KEY_Q:
		if target<0: challenge()
		else:
			target=-1
			hint=""
	elif k in [KEY_LEFT,KEY_RIGHT]:
		cursor=cursor/6*6+posmod(cursor%6+(1 if k==KEY_RIGHT else -1),6)
	elif target<0 and k in [KEY_DOWN,KEY_UP]:
		cursor=posmod(cursor+(6 if k==KEY_DOWN else -6),42)
	elif target>=0 and k in [KEY_ENTER,KEY_E,KEY_SPACE]:
		if cursor!=target:
			hint="再看一遍线索，试试另一个地点"
			return
		found[target]=true
		config.set_value("stars",str(target),true)
		var ok := config.save(save_path)==OK
		target=-1
		hint="获得旅程印记！按 Q 继续" if ok else "已找到，存档失败"
		if found.size()==42: hint="42 枚旅程印记已集齐！"

func render(g):
	var gold:Color=g.GOLD
	var base := cursor/6*6
	var entry=Story.EVENTS[target if target>=0 else cursor]
	g.draw_rect(Rect2(0,0,1280,720),Color("081f28d9"))
	g.card(45,40,1190,640)
	g.txt(86,105,"彼得之路    /    旅程图鉴",32,gold)
	var side=preload("detour.gd")
	var completed=0
	for i in 42:
		if g.progress.has("%02d"%(i+1)): completed+=1
	var bonus=side.count(g.progress)
	var pairs=preload("traces.gd").count(g.progress)
	g.txt(480,88,"旅程等级 %d    故事 %d/42     支线 %d/7     寻迹印记 %d/42"%[1+completed/6,completed,bonus,found.size()],21,gold)
	g.txt(480,125,"调查 %d/7    行动经验 %d    ·    "%[pairs,completed+bonus+pairs]+side.ability(completed+bonus+pairs),18,Color("9fead6"))
	if base==36 and target<0:
		var memories=int(g.progress.has("shore_memory_1"))+int(g.progress.has("shore_memory_2"))
		g.txt(86,563,"岸边回忆  %d/2"%memories,18,gold)
		g.txt(86,597,"H  专注已解锁" if memories==2 else "39 站靠近线索按 F",17,Color("9fead6"))
	for i in 7:
		var c:=gold if i==base/6 else Color("a6bcc0")
		g.txt(86,186+i*56,"%02d     %s"%[i+1,Story.REGIONS[i]],23,c)
	var prev:=Vector2.ZERO
	for j in 6:
		var n:=base+j
		var p:=Vector2(398+j*142,196+48*(j%2))
		if j>0: g.draw_line(prev,p,Color("76948b"),3,true)
		prev=p
		var col := gold if cursor==n else Color("b7d8d4")
		g.draw_circle(p,23,Color("26675f") if found.has(n) else Color("112631"))
		g.draw_circle(p,23,col,false,3,true)
		if cursor==n: g.draw_circle(p,29,gold,false,2,true)
		g.txt(p.x-12,p.y+7,"%02d"%(n+1),18,col)
		if g.progress.has("%02d"%(n+1)):
			g.draw_circle(p+Vector2(23,-21),11,Color("89edc4"))
			g.draw_polyline(PackedVector2Array([p+Vector2(17,-22),p+Vector2(22,-17),p+Vector2(29,-26)]),Color("123433"),3)
		var title=Story.EVENTS[n][0]
		g.txt(p.x-title.length()*9,p.y+56,title,18,col)
	g.txt(361,376,"寻迹挑战    /    这是哪一站？" if target>=0 else entry[0],27,gold)
	g.draw_multiline_string(g.font,Vector2(361,423),entry[2],HORIZONTAL_ALIGNMENT_LEFT,799,22)
	if target<0:
		g.txt(361,516,entry[1],18,Color("94d1c8"))
		g.txt(361,560,"已完成    E   重玩本站" if g.progress.has("%02d"%(cursor+1)) else "E   进入本站",19)
	var note_id=Witness.NOTES.keys()[base/6]
	if target<0 and g.progress.has("note_%02d"%note_id):
		var task=side.PATHS[note_id]
		g.txt(614,560,("已完成   "+task[2]) if g.progress.has("side_%02d"%note_id) else ("支线 %02d    "%note_id+task[1]+"，按 F"),18,gold)
		g.txt(361,601,"手记   "+Witness.NOTES[note_id][2],16,Color("9fead6"))
	elif target<0 and hint=="":
		g.txt(361,601,"本章手记    ·    第 %02d 站寻找金色星标，靠近按 F"%note_id,18,gold)
	else: g.txt(361,603,hint,19,gold)
	g.txt(85,650,"← →   选择地点      E   确认      Q   结束挑战      M   返回" if target>=0 else "↑ ↓   切换篇章      ← →   浏览事件      Q   额外寻迹      M   返回",20)
