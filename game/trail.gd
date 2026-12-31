extends RefCounted

const Growth=preload("growth.gd")
const Places=preload("trail_story.gd").PLACES
const Stage=preload("trail_scene.gd")
const Book=preload("trail_book.gd")
const Mint=Color("98f1d9")
var scene=Stage.new()
var index=0
var pos=Vector2.ZERO
var npc=Vector2.ZERO
var panel=""
var mask=0
var time=0.0
var level=1
var step=0
var greeted=false
var following=false
var moving=false
var facing=1
var hint=""
var remaining=0.0
var wrong=false
var asked=false
var feet=[]
var earned=false
var grace=0.0
var unlocked=""
const CLUES=["想想湖上的兄弟怎样谋生。","安得烈提到的饼比鱼多。","彼得后来改变了主意。","回忆一下刚上岸时的炭火。"]
var voice=preload("speech.gd").new()

func enter(g,i):
	voice.clear()
	g.effects.stop()
	voice.enabled=g.speech.enabled
	index=posmod(i,Places.size())
	pos=Vector2(640,453)
	npc=Vector2(551,314)
	panel=""
	feet.clear()
	greeted=false
	asked=false
	moving=false
	following=false
	time=0.0
	remaining=0.0
	mask=Growth.found(g.progress,index)
	following=mask==3
	level=Growth.level(g.progress)
	g.sync_audio()

func notice(text,duration=2.3):
	hint=text
	remaining=duration

func say(g,text):
	voice.say_line(g,[Places[index].name,text])

func limit():
	return 1050 if index in [0,3] else 1200

func near_item():
	for i in 2:
		if pos.distance_to(Stage.POINTS[index][i])<=(140 if level>=3 else 100): return i
	return -1

func tick(g,dt):
	voice.tick(g,dt)
	grace=maxf(0,grace-dt)
	if panel!="": return
	time+=dt
	remaining-=dt
	var dir=Vector2(int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	var speed=365 if level>=2 and Input.is_key_pressed(KEY_SHIFT) else 240
	var dest=pos+dir.normalized()*speed*dt
	if dest.x<80 or dest.x>limit():
		var right=dest.x>limit()
		enter(g,index+(1 if right else -1))
		pos=Vector2(141 if right else limit()-40,clampf(dest.y,235,555))
		notice("回望  ·  "+Places[index].title)
		return
	dest.y=clampf(dest.y,235,555)
	for point in Stage.POINTS[index]:
		var obstacle=Rect2(point-Vector2(47,29),Vector2(94,36))
		if obstacle.has_point(Vector2(dest.x,pos.y)): dest.x=pos.x
		if obstacle.has_point(dest): dest.y=pos.y
	moving=dest!=pos
	if dir.x: facing=signi(int(dir.x))
	pos=dest
	if level>=5 and moving and (feet.is_empty() or feet.back().distance_to(pos)>32):
		feet.append(pos)
		if feet.size()>8: feet.pop_front()
	var distance=npc.distance_to(pos)
	if distance<235 and not greeted:
		greeted=true
		var text=Places[index].greet if mask!=3 else ("彼得" if index>=2 else "西门")+"，来聊聊吧！"
		say(g,text)
	preload("trail_motion.gd").guide(self,dt)

func reward(g,first):
	earned=first
	grace=0.23 if first else 0.0
	var old=level
	level=Growth.level(g.progress)
	unlocked=Book.ABILITIES[level-2] if level>old else ""
	g.effects.cue(first)

func by_net():
	return (index==0 and near_item()==0) or (index==3 and near_item()==1)

func linked(g):
	return (Growth.found(g.progress,0)&1)!=0 and (Growth.found(g.progress,3)&2)!=0

func key(g,k):
	var data=Places[index]
	var confirm=k in [KEY_E,KEY_ENTER,KEY_SPACE]
	if panel=="quiz" and k in [KEY_1,KEY_2]:
		wrong=k-KEY_1!=data.correct
		if wrong:
			g.effects.cue(false)
			return false
		voice.clear()
		panel="secret"
		reward(g,Growth.solve(g.progress,index))
		return false
	if panel in ["","book"] and k>=KEY_1 and k<=KEY_4:
		enter(g,k-KEY_1)
		return false
	if panel=="secret" and k==KEY_TAB:
		g.effects.stop()
		panel="book"
		return false
	if panel!="":
		if confirm and grace>0: return false
		if k in [KEY_ESCAPE,KEY_TAB] or (confirm and panel!="quiz"):
			panel=""
			grace=0
			voice.clear()
			remaining=0
		return false
	if k in [KEY_G,KEY_M]:
		notice("Tab 看寻访册，Esc 退出后可用 G 地图、M 选关")
		return false
	if k==KEY_R and not (by_net() and linked(g)):
		notice("到两处湖岸看看渔网" if not linked(g) else "走近渔网再按 R")
		return false
	if k==KEY_R:
		enter(g,3-index)
		pos=Stage.POINTS[index][1 if index==3 else 0]+Vector2(0,65)
		notice("两张网   ·   "+("路 5  ·  网快裂了" if index==0 else "约 21  ·  网却没破")+"    R 返回",3.6)
		g.effects.cue(false)
		return false
	if k in [KEY_T,KEY_ESCAPE]:
		voice.clear()
		return true
	if k==KEY_TAB:
		voice.clear()
		g.effects.stop()
		panel="book"
	elif k==KEY_C and level>=4:
		following=not following
		notice("一起走吧！" if following else "我在这里等你。")
	elif k==KEY_F:
		if pos.distance_to(npc)>155:
			notice("走近"+data.name+"，再按 F")
		elif Growth.solved(g.progress,index):
			panel="secret"
			earned=false
			voice.clear()
		elif mask==3:
			panel="quiz"
			wrong=false
			say(g,data.question)
		else:
			asked=true
			panel="talk"
			say(g,data.hint)
	elif confirm:
		step=near_item()
		if step<0:
			notice(("F 重温故事，Tab 看成长册" if Growth.solved(g.progress,index) else "两件已找到，走近同伴按 F") if mask==3 else "靠近闪光处按 E，找同伴说话按 F")
		else:
			voice.clear()
			panel="note"
			reward(g,Growth.inspect_item(g.progress,index,step))
			mask=Growth.found(g.progress,index)
			if mask==3 and earned: following=true
	return false

func draw(g):
	var data=Places[index]
	scene.draw(g,index,time,mask)
	preload("trail_actors.gd").draw(g,self)
	g.card(22,18,1236,65)
	g.txt(46,61,"%d   %s"%[index+1,data.title],26,g.GOLD)
	g.txt(315,59,"四福音回望   ·   "+data.ref,19,Mint)
	g.txt(716,60,"Lv. %d   %d XP"%[level,Growth.xp(g.progress)],21)
	g.txt(905,59,"1–4  换场    Tab  成长册    Esc  返回",18,g.GOLD)
	if panel=="book":
		Book.draw(g,index)
		return
	if panel!="":
		dialog(g,data)
		return
	for side in [-1,1]:
		var base=Vector2(51 if side<0 else limit()+28,398)
		for j in 2:
			var arrow=base+Vector2(side*(j*12+4*sin(time*3)),0)
			var points=PackedVector2Array([arrow+Vector2(-side*10,-11),arrow,arrow+Vector2(-side*10,11)])
			g.draw_polyline(points,g.INK,8,true)
			g.draw_polyline(points,g.GOLD,4,true)
	var count=(mask&1)+(mask>>1)
	var target=near_item()
	var hint_text="向两侧自由探索，找找闪光的物件"
	if mask==3:
		hint_text="找"+data.name+"聊聊，解锁回望" if not Growth.solved(g.progress,index) else "回望已解锁，去另一个场景看看吧"
	if mask!=3 and (asked or mask!=0):
		hint_text="去找"+(data.items[1] if mask==1 else (data.items[0] if mask==2 else data.items[0]+"和"+data.items[1]))+"，靠近按 E"
	elif pos.distance_to(npc)<=155:
		hint_text="F   和"+data.name+"聊聊" if mask!=3 else ("F   重温隐藏回望    Tab 查看进度" if Growth.solved(g.progress,index) else "F   告诉"+data.name+"你的发现")
	if target>=0:
		hint_text="E   "+("再看" if mask&(1<<target) else "观察")+data.items[target]
		if mask==3 and not Growth.solved(g.progress,index): hint_text+="    F  找"+data.name+"答题"
	if by_net() and linked(g): hint_text+="    R   穿越两张网"
	if remaining>0: hint_text=hint
	g.card(24,598,1232,104)
	g.txt(49,641,"发现  %d / 2"%count,23,g.GOLD)
	g.txt(227,641,hint_text,23)
	g.txt(49,681,"方向键移动    E  观察    F  交谈    走到两侧换场"+("    Shift  奔跑" if level>=2 else "")+("    C  召唤" if level>=4 else ""),19,Mint)
	g.txt(882,643,"←  %s    %s  →"%[Places[posmod(index-1,4)].title,Places[(index+1)%4].title],18,g.GOLD)
	if index in [0,1] and Growth.solved(g.progress,index): g.txt(1000,681,"P  "+g.arcade.NAMES[0 if index==0 else 6],19,Mint)
	if g.progress.error_message!="": g.txt(820,681,g.progress.error_message,15,g.GOLD)

func dialog(g,data):
	g.card(92,463,1096,237)
	var title=data.name+"   /   对话演绎"
	var body=data.hint
	if panel=="quiz":
		title+="    ·    "+(CLUES[index] if wrong else "考考你")
		body=data.question
	elif panel=="note":
		title=data.items[step]+"    ·    "+data.ref+("    +1 XP" if earned else "    已发现")
		body=data.notes[step]
	elif panel=="secret":
		title="隐藏回望   /   "+data.ref+"   ·   "+data.extra+("    +2 XP" if earned else "    已解锁")
		body=data.secret
	g.txt(130,513,title,24,g.GOLD)
	if panel in ["quiz","talk"]:
		g.txt(830,513,"L 重听    "+voice.label(g),18,Mint)
	g.lines(130,556,body,991,22)
	if panel=="quiz":
		for i in 2:
			g.card(128+i*523,604,492,68)
			g.txt(154+i*523,648,str(i+1)+"    "+data.answers[i],23,Mint)
	else:
		var action="E   继续"
		if panel=="note" and mask==3: action+=("     ·     F 重温回望" if Growth.solved(g.progress,index) else "      ·      两条线索集齐，按 F 找同伴")
		if panel=="secret":
			action+="      ·      Tab 查看其他回望"
			if index in [0,1]: action+="     ·     P  "+g.arcade.NAMES[0 if index==0 else 6]
		if panel=="note" and by_net():
			action="E  继续    ·    "+("两张网已相连，在网边按 R 穿梭" if linked(g) else "另一处湖岸也有一张网，去看看有什么不同？")
		g.txt(130,652,action,21,Mint)
		var badge="寻访等级  "+str(level)
		if earned and unlocked!="": badge="Lv.%d  解锁  "%level+unlocked
		g.txt(856,652,badge,19,g.GOLD)
