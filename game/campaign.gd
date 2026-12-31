extends "res://lake.gd"

const Story = preload("route.gd")
const Quests = preload("quests.gd")
const Play = preload("adventure.gd")
const World = preload("landscape.gd")
var world = World.new()
var mode := "home"
var station := 1
var effects=preload("effects.gd").new()
var arcade=preload("arcade.gd").new()
const Trail=preload("trail.gd")
const Growth=preload("growth.gd")
var trail=null
var practice=false
var release_travel := false
var speech=preload("speech.gd").new()
var activity
var elapsed := 0.0
var travel:=0.0
var pause := false
var total := 0
var next_station := 1

func _ready():
	super._ready()
	get_viewport().size_changed.connect(center_game)
	center_game()
	add_child(effects)
	speech.voices()
	Growth.restore(progress,arcade)
	refresh()

func center_game():
	position=((get_viewport_rect().size-Vector2(1280,720))/2).round()
	queue_redraw()

func refresh():
	total=0
	next_station=43
	for n in range(1,43):
		if progress.has("%02d"%n): total+=1
		elif next_station==43: next_station=n

func update_skill():
	activity.side.solved=progress.has("side_%02d"%station)
	activity.side.skill=total+activity.side.count(progress)+Play.Traces.count(progress)

func reward_side():
	if activity.side.solved and not progress.has("side_%02d"%station):
		progress.mark("side_%02d"%station)
		update_skill()
		effects.cue(true)

func _exit_tree():
	if trail!=null: trail.voice.stop()
	speech.stop()

func begin(n:int):
	speech.clear()
	release_travel=false
	pause=false
	travel=0
	journey.active=false
	atlas.active=false
	friends.selected=-1
	reading=false
	fish=preload("fishing.gd").new()
	if n>42:
		refresh()
		mode="end" if total==42 else "home"
		return
	station=n
	elapsed=0
	mode="intro"
	if n in [3,4]:
		mode="lake"
		pos=Vector2(386,385) if n==3 else Vector2(1190,327)
		stage=0 if n==3 else 3
		dialog=true
		review=0
		walking=false
		choice=""
		face=1 if n==3 else -1
		friends=preload("friends.gd").new()
		friends.tick(self,5)
	else:
		activity=Play.new(station,Quests.LIST[station-1])
		activity.noted=progress.has("note_%02d"%station)
		for bit in [1,2]:
			if progress.has("trace_%02d_%d"%[station,bit]): activity.traces|=bit
		for bit in [1,2]:
			if progress.has("shore_memory_%d"%bit): activity.discoveries|=bit
		update_skill()

func _physics_process(dt):
	if trail!=null and not practice:
		trail.tick(self,dt)
		queue_redraw()
		return
	if not practice: speech.tick(self,dt)
	if practice:
		var old_finish=arcade.finished
		arcade.tick(dt,effects)
		if not old_finish and arcade.finished: Growth.award(progress,arcade)
		queue_redraw()
		return
	if pause or journey.active or atlas.active or friends.selected>=0 or reading: return
	elapsed+=dt
	if mode=="lake": super._physics_process(dt)
	elif mode=="play":
		activity.tick(self,dt)
		speech.sync(self)
		reward_side()
	elif mode=="recap" and station<42:
		var direction=int(Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A))
		if release_travel:
			release_travel=travel_held()
			direction=0
		travel=clampf(travel+direction*dt*0.57,0,1)
		if travel>=1:
			begin(station+1)
			speech.sync(self)
			sync_audio()
	queue_redraw()

func travel_held():
	return Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A)

func sync_audio():
	if trail!=null and not practice:
		effects.sync_scene(true,trail.index in [0,3],false,trail.panel=="book")
		return
	if practice:
		var id=arcade.selected if arcade.playing!=null else -1
		effects.sync_scene(id>=0,id in [0,3,4],id in [3,4],false)
		return
	effects.sync_scene(mode!="home",Quests.LIST[station-1][0]=="lake",station in [11,29,30,31,32,33,34,35],pause or journey.active or atlas.active or friends.selected>=0 or reading)

func act(k):
	if trail!=null and not practice:
		if k==KEY_P and trail.panel in ["","secret"] and trail.index in [0,1] and Growth.solved(progress,trail.index):
			trail.voice.clear()
			trail.panel=""
			practice=true
			arcade.selected=0 if trail.index==0 else 6
			arcade.from_story=true
			arcade.start()
		elif k==KEY_V:
			effects.muted=not effects.muted
			effects.stop()
			trail.voice.stop()
		elif k==KEY_Y:
			speech.enabled=not speech.enabled
			trail.voice.enabled=speech.enabled
			if speech.enabled and not trail.voice.line.is_empty():
				trail.voice.say_line(self,trail.voice.line)
			else: trail.voice.stop()
			trail.notice(trail.voice.label(self))
		elif k==KEY_L and not trail.voice.line.is_empty():
			trail.voice.say_line(self,trail.voice.line)
		elif trail.key(self,k):
			trail=null
			release_travel=mode=="recap" and travel_held()
		sync_audio()
		queue_redraw()
		return
	if k==KEY_T and (mode=="home" or (mode=="recap" and travel==0)) and not (practice or pause or journey.active or atlas.active or reading or friends.selected>=0):
		speech.clear()
		trail=Trail.new()
		var area=0
		if mode=="recap":
			for i in Trail.Places.size():
				if Trail.Places[i].station<=station: area=i
		trail.enter(self,area)
		queue_redraw()
		return
	if not practice and speech.input(self,k):
		queue_redraw()
		return
	if k==KEY_V:
		effects.muted=not effects.muted
		speech.toast=""
		speech.toast_time=0
		speech.stop()
		effects.stop()
		sync_audio()
		queue_redraw()
		return
	if practice:
		var previous=arcade.playing
		var old_finish=arcade.finished
		if arcade.input(self,k):
			practice=false
			if trail!=null: trail.level=Growth.level(progress)
			release_travel=mode=="recap" and travel_held()
		if not old_finish and arcade.finished: Growth.award(progress,arcade)
		if not practice or previous!=arcade.playing:
			effects.stop()
			sync_audio()
		queue_redraw()
		return
	var bonus=(mode=="recap" and travel==0 and station in arcade.RECAP) or (mode=="lake" and stage==5)
	if k==KEY_P and (mode=="home" or bonus) and not (pause or reading or atlas.active or journey.active or friends.selected>=0):
		practice=true
		speech.stop()
		speech.toast_time=0
		arcade.open(station if bonus else 0)
		sync_audio()
		effects.cue(false)
		queue_redraw()
		return
	var before=mode
	var prior=stage
	var was_denial=station==32 and mode=="play" and activity.cleared.size()==2
	var haul=fish.caught
	handle(k)
	speech.sync(self)
	sync_audio()
	if fish.caught>haul and fish.active:
		effects.cue(true)
		return
	if was_denial and station==32 and activity.cleared.size()==3:
		effects.crow()
		return
	if station==32 and mode=="play" and activity.staging.pause_beat>0: return
	if mode!=before or stage!=prior or k in [KEY_E,KEY_ENTER,KEY_M,KEY_G,KEY_N,KEY_ESCAPE]:
		effects.cue(mode in ["recap","end"] or (stage==5 and prior!=stage))

func _input(e):
	if trail!=null: return
	if atlas.active:
		super._input(e)
		return
	if journey.active or pause or not (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT): return
	var p=to_local(get_global_mouse_position())
	if practice:
		var choice_id=arcade.hit_card(p)
		if choice_id>=0:
			arcade.selected=choice_id
			act(KEY_E)
			get_viewport().set_input_as_handled()
		return
	if mode=="home" and Rect2(421,552,280,70).has_point(p):
		act(KEY_T)
		get_viewport().set_input_as_handled()
		return
	if mode=="home" and Rect2(130,552,272,70).has_point(p):
		act(KEY_P)
		get_viewport().set_input_as_handled()
		return
	if mode=="home" and Rect2(1000,96,250,52).has_point(p):
		act(KEY_Y)
		get_viewport().set_input_as_handled()
		return
	if mode=="home" and Rect2(1026,30,200,53).has_point(p):
		act(KEY_V)
		get_viewport().set_input_as_handled()
		return
	if mode=="home" and Rect2(128,401,560,73).has_point(p) or mode=="intro" and Rect2(190,540,630,74).has_point(p):
		act(KEY_E)
		get_viewport().set_input_as_handled()

func handle(k):
	queue_redraw()
	var confirm=k in [KEY_E,KEY_ENTER,KEY_SPACE]
	if atlas.active:
		atlas.key(k,self)
		return
	if journey.active and journey.target<0 and confirm:
		begin(journey.cursor+1)
		return
	if journey.active or k in [KEY_G,KEY_M]:
		if k==KEY_G:
			var story=journey.cursor+1 if journey.active else station
			if mode=="home" and not journey.active: story=mini(next_station,42)
			atlas.focus_story(story)
		if k==KEY_M and not journey.active and journey.target<0:
			journey.cursor=station-1
			journey.hint=""
		super.act(k)
		return
	if friends.selected>=0 or reading or fish.active:
		super.act(k)
		if mode=="lake" and stage==3: station=4
		return
	if pause:
		if k==KEY_H:
			refresh()
			mode="home"
			pause=false
		elif k==KEY_R: begin(station)
		elif k==KEY_ESCAPE or confirm: pause=false
		return
	if mode=="play" and (activity.side.active or activity.pulling) and k==KEY_ESCAPE:
		activity.key(k)
		return
	if k==KEY_ESCAPE and mode not in ["home","end"]:
		pause=true
		return
	match mode:
		"home":
			if confirm: begin(next_station)
			elif k==KEY_1: begin(1)
		"intro":
			if confirm: mode="play"
		"lake":
			if stage==5 and confirm: begin(5)
			elif stage==5 and k==KEY_R: begin(3)
			else: super.act(k)
		"play":
			var recorded=activity.noted
			var old_memory=activity.discoveries
			var previous=activity.traces
			activity.key(k)
			if previous!=activity.traces:
				progress.mark("trace_%02d_%d"%[station,previous^activity.traces])
				update_skill()
				if activity.traces==3: effects.cue(true)
			var change=old_memory^activity.discoveries
			if change: progress.mark("shore_memory_%d"%change)
			reward_side()
			if not recorded and activity.noted: progress.mark("note_%02d"%station)
			if activity.done:
				progress.mark("%02d"%station)
				refresh()
				mode="recap"
		"recap":
			if confirm: begin(station+1)
			elif k==KEY_R: begin(station)
		"end":
			if confirm or k==KEY_ESCAPE: mode="home"

func lines(x,y,t,width,size):
	draw_multiline_string(font,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,width,size)

func cover():
	draw_texture_rect(MAP,Rect2(0,0,1280,720),false)
	draw_rect(Rect2(0,0,1280,720),Color("08293846"))
	card(80,65,680,590)
	txt(130,131,"四福音旅程    /    七章 · 四十二站",23,GOLD)
	txt(125,235,"彼得之路" if mode=="home" else "湖岸再出发",76)
	draw_texture_rect(HERO,Rect2(725,151+4*sin(elapsed*2),395,432),false)
	if mode=="home":
		card(1000,96,250,52)
		txt(1022,131,speech.label(self),19,GOLD)
		card(1026,30,200,53)
		txt(1050,65,"V   声音 "+("关闭" if effects.muted else "开启"),20,GOLD)
		txt(130,303,"从伯赛大的渔船，到复活后的湖边早餐。",25)
		txt(130,350,"已完成  %02d / 42      ·      旅途手记  %d / 7"%[total,Play.Witness.count(progress)],21,GOLD)
		txt(130,385,"旅程等级 %d     ·     金星旁按 F 开启支线，M 查看成长"%mini(8,1+total/6),18)
		var action="回顾旅程" if next_station>42 else "第 %02d 站    %s"%[next_station,Story.EVENTS[next_station-1][0]]
		draw_rect(Rect2(128,401,560,73),Color("ffda82"))
		txt(153,447,"点击或按 E    "+action,23,INK)
		txt(130,530,"1   从头体验       M   选关       G   足迹地图",21)
		card(130,552,272,70)
		txt(150,595,"P   七项挑战  %d / 7"%arcade.badges.size(),21,GOLD)
		draw_rect(Rect2(421,552,280,70),Color("92efcf"))
		txt(446,595,"T   自由寻访    Lv. %d"%Growth.level(progress),22,INK)
	else:
		txt(130,308,"42 / 42    ·    七章全部完成",27,GOLD)
		lines(130,380,"彼得曾经离开渔网，也曾在院子里否认耶稣。回到湖岸，他又听见跟从的呼召。这一路，哪一刻最像你？",532,25)
		txt(130,547,"约翰福音 21:15–22   ·   马太福音 28:16–20",19,GOLD)
		txt(130,603,"E   回首页        M   重温故事",22)

func chapter_count():
	var count=0
	for i in 6:
		if progress.has("%02d"%((station-1)/6*6+i+1)): count+=1
	return count

func story_card():
	var event=Story.EVENTS[station-1]
	var q=Quests.LIST[station-1]
	var intro=mode=="intro"
	draw_rect(Rect2(-position,get_viewport_rect().size),Color("0b243467"))
	card(152,86,976,548)
	txt(205,154,"第 %d 章    %s      /      第 %02d 站"%[(station-1)/6+1,Story.REGIONS[(station-1)/6],station],22,GOLD)
	txt(202,224,event[0],43)
	txt(205,268,event[1],19,Color("a7ded1"))
	lines(205,328,event[2],855,24)
	txt(205,432,"本次行动  ·  游戏演绎" if intro else "想一想   ·   已完成 %d / 42"%total,20,GOLD)
	lines(205,479,q[2] if intro else q[5],856,23)
	if intro and station in [1,10]:
		txt(205,525,"金星旁按 F 读手记，完成支线后原地按 F 玩「"+preload("detour.gd").GAMES[station]+"」",19,Color("9fead6"))
	elif intro and station in Play.Witness.NOTES:
		txt(205,525,"自由探索    ·    寻找金星，靠近按 F 解开本章支线",19,Color("9fead6"))
	if not intro:
		txt(205,525,"旅程等级 %d    ·    本章完成 %d / 6    ·    %s"%[mini(8,1+total/6),chapter_count(),preload("detour.gd").ability(total+preload("detour.gd").count(progress)+Play.Traces.count(progress))],19,Color("9fead6"))
	txt(205,584,"点击或按 E 出发      方向键移动，靠近后按 E" if intro else ("按住 → 走向下一站    E 快速前往    R 重玩" if station<42 else "E   完成旅程"),22,GOLD)
	if not intro: txt(861,155,"T   自由寻访",21,Color("92efcf"))
	if not intro and station in arcade.RECAP:
		txt(794,584,"P  加练  ·  "+arcade.NAMES[arcade.RECAP[station]],20,Color("9fead6"))
	else:
		txt(846,584,"M 选关    G 地图",19)

func road():
	var x=travel*1280
	var next=Quests.LIST[station][0]
	world.render(self,next,station+1,elapsed,Vector2(x-1280,0))
	draw_rect(Rect2(0,0,1280,720),Color("0e243c44"))
	for i in 7:
		draw_rect(Rect2(0,405+i*10,1280,10),Color("d8a768") if i in [0,6] else Color("eac389"))
	for i in 16:
		var a=Vector2(fposmod(i*83-x,1280),425+i%3*11)
		draw_line(a,a+Vector2(18,0),Color("99652a66"),3)
	draw_texture_rect(HERO,Rect2(343+travel*480,332-abs(sin(travel*38))*7,98,108),false)
	card(275,53,730,79)
	txt(306,104,"下一站    /    "+Story.EVENTS[station][0]+"      ·      旅程过渡",25,GOLD)
	card(395,570,490,68)
	txt(432,613,"按住 → 前进      ← 回顾      E 跳过",22)

func _draw():
	if position.length()>1:
		draw_rect(Rect2(-position,get_viewport_rect().size),Color("102832"))
		draw_rect(Rect2(-position,get_viewport_rect().size),Color("06243296"))
		draw_rect(Rect2(-2,-2,1284,724),GOLD,false,3)
	if trail!=null:
		trail.draw(self)
		if practice: arcade.draw(self)
		return
	if mode in ["home","end"]: cover()
	elif mode=="lake":
		super._draw()
		if stage==5 and not (atlas.active or journey.active or reading or friends.selected>=0):
			txt(405,664,"E   前往迦百农         P   加练划船竞速",20,GOLD)
	else:
		if mode=="play":
			activity.margin=position
			activity.focus()
			var backdrop="house" if station==24 and activity.cleared.size()==3 else Quests.LIST[station-1][0]
			if activity.prologue: backdrop=activity.Witness.PROLOGUES[station][0]
			world.render(self,backdrop,station,elapsed,activity.camera,activity.zoom,station==35 and activity.staging.chamber)
			activity.render(self)
			card(938,18-position.y,322,56)
			txt(956,54-position.y,"G 地图   M 选关   Esc 退出" if activity.side.active else "G 地图    M 选关    Esc 暂停",19,GOLD)
		else:
			world.render(self,Quests.LIST[station-1][0],station,elapsed,Vector2(travel*1280,0))
			if travel>0: road()
			else: story_card()
	if practice: arcade.draw(self)
	speech.draw(self)
	if pause:
		draw_rect(Rect2(-position,get_viewport_rect().size),Color("072233aa"))
		card(282,248,716,224)
		txt(330,325,"旅程暂停    /    第 %02d 站"%station,29,GOLD)
		txt(785,325,"V  声音 "+("关闭" if effects.muted else "开启"),20,GOLD)
		txt(330,363,"Y   切换角色语音      继续后按 L 重听台词",18)
		txt(330,405,"E  继续      R  重玩本站      H  首页      M  选关",22)
	if mode!="lake" or pause:
		if journey.active: journey.render(self)
		if atlas.active: atlas.render(self)
	if progress.error_message!="": txt(125,705,progress.error_message,18,GOLD)
