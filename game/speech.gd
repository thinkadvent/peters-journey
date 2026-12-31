extends RefCounted

const ScriptLines=preload("dialogues.gd")
const LAKE=[
	["西门","忙了一整夜，网里一条鱼也没有。"],
	["耶稣","西门，能把船撑离岸边一点吗？"],
	["耶稣","把船划到深水处，再下网吧。"],
	["西门","网快裂开了！快来搭把手！"],
	["耶稣","别怕，往后你要得人了。"],
	["彼得","船靠岸了。我们跟着他走吧。"]]
const BREAKFAST=[
	["耶稣","约翰的儿子西门，你爱我比这些更深吗？"],["彼得","主啊，是的，你知道我爱你。"],
	["耶稣","西门，你爱我吗？"],["彼得","主啊，你知道我爱你。"],
	["耶稣","西门，你爱我吗？"],["彼得","主啊，你知道一切，也知道我爱你。"]]
const PROFILE={"耶稣":[0,0.86,0.91],"西门":[1,0.96,1.04],"彼得":[1,0.96,1.04],"彼得心声":[1,0.96,0.94],"安得烈":[2,1.06,1.08],"约翰":[3,1.12,1.04],"雅各":[4,0.91,1.02],"妇人":[5,1.07,0.96]}
var enabled=true
var line=[]
var remaining=0.0
var marker=""
var speaking=false
var available=false
var voice_wait=0.0
var checked=false
var toast=""
var toast_time=0.0

func stop():
	if speaking: DisplayServer.tts_stop()
	speaking=false

func clear():
	stop()
	line=[]
	marker=""
	remaining=0

func voices():
	var primary=[]
	var other=[]
	for voice in DisplayServer.tts_get_voices():
		var locale=String(voice.language).to_lower().replace("_","-")
		if not (locale.begins_with("zh") or locale.begins_with("cmn")): continue
		if "hk" in locale or "yue" in locale: continue
		var pool=primary if locale in ["zh-cn","zh-hans","zh-hans-cn","cmn-cn","cmn-hans-cn"] else other
		if not voice.id in pool: pool.append(voice.id)
	var ids=other if primary.is_empty() else primary
	ids.sort()
	available=not ids.is_empty()
	return ids

func replay(g):
	stop()
	if line.is_empty() or g.effects.muted or not enabled or "--script" in OS.get_cmdline_args(): return
	var ids=voices()
	if not available: return
	var name={"岸上的人":"耶稣","妇人心声":"妇人"}.get(line[0],line[0])
	var role=PROFILE.get(name,[abs(hash(name))%6,1.0,1.0])
	DisplayServer.tts_speak(line[1],ids[role[0]%ids.size()],88,role[1],role[2],0,true)
	if g.mode=="play" and g.activity.at_breakfast() and g.activity.breakfast.answered:
		var reply=ScriptLines.LINES[40][g.activity.breakfast.step][1]
		var teacher=PROFILE["耶稣"]
		DisplayServer.tts_speak(reply,ids[0],88,teacher[1],teacher[2],1,false)
	speaking=true

func say_line(g,pair):
	line=pair
	remaining=maxf(4.0,pair[1].length()*0.32+1)
	if g.mode=="play" and g.activity.at_breakfast() and g.activity.breakfast.answered: remaining+=3.5
	replay(g)

func blocked(g):
	return g.practice or g.pause or g.atlas.active or g.journey.active or g.reading or g.fish.active or (g.mode=="play" and g.activity.side.active)

func sync(g):
	if blocked(g) or g.mode not in ["play","lake"]:
		clear()
		return
	var key=""
	var pair=[]
	if g.mode=="lake":
		if g.friends.selected>=0:
			var id=g.friends.IDS[g.friends.selected]
			if g.progress.has("npc_"+id):
				key=id+str(g.stage)
				pair=["旁白",g.friends.DATA[id].lines[g.stage]]
		elif g.dialog:
			key="lake"+str(g.stage)
			pair=LAKE[g.stage]
	else:
		var a=g.activity
		var n=g.station
		if a.at_breakfast():
			var index=a.breakfast.step*2+int(a.breakfast.answered)
			key="breakfast"+str(index)
			pair=BREAKFAST[index]
		elif not a.prologue:
			var i=-1
			if n==2:
				if not a.cleared.is_empty(): i=2
				elif a.opening.delivered: i=1
				elif a.opening.talking: i=0
			elif not a.cleared.is_empty():
				var last=a.cleared.size()-1 if n==40 else a.cleared.back()
				if n==1 or a.feedback==a.q[4][last]: i=last
			if n==38 and i==2 and a.staging.leap<0.55: i=-1
			if n==32 and i==2 and a.staging.pause_beat>0: i=-1
			if i>=0:
				key="%d-%d"%[n,i]
				pair=ScriptLines.LINES[n][i]
	if key==marker: return
	clear()
	marker=key
	if not pair.is_empty(): say_line(g,pair)

func input(g,k):
	if k==KEY_Y:
		enabled=not enabled
		if enabled: voices()
		if enabled and not line.is_empty() and not blocked(g): say_line(g,line)
		else: stop()
		toast=label(g)
	elif k==KEY_L and not blocked(g) and not line.is_empty():
		say_line(g,line)
		toast="" if enabled and available and not g.effects.muted else label(g)
	else: return false
	toast_time=2
	return true

func label(g):
	if g.effects.muted: return "V 已静音"
	if not enabled: return "Y  仅字幕"
	if not available: return "Y  暂无中文语音" if checked else "语音加载中"
	return "Y  中文语音"

func tick(g,dt):
	if not available and voice_wait<6:
		var before=voice_wait
		voice_wait+=dt
		checked=voice_wait>=2
		if int(before*3)!=int(voice_wait*3):
			voices()
			if available and remaining>1 and not blocked(g): replay(g)
	if toast_time>0 and toast_time<=dt: g.queue_redraw()
	toast_time-=dt
	remaining-=dt
	if speaking and not DisplayServer.tts_is_speaking() and remaining<3.2: speaking=false
	var duck=8 if speaking and remaining>0 else 0
	g.effects.score.volume_db=move_toward(g.effects.score.volume_db,-14-duck,dt*42)
	g.effects.shore.volume_db=move_toward(g.effects.shore.volume_db,-16-duck,dt*42)

func draw(g):
	if g.mode!="home" and toast_time>0 and toast!="":
		g.card(960,92,290,48)
		g.txt(981,124,toast,19,g.GOLD)
	if line.is_empty() or remaining<=0 or blocked(g) or g.friends.selected>=0: return
	if g.mode=="play" and g.activity.at_breakfast(): return
	var y=99-g.position.y if g.mode=="play" else 391
	if g.mode=="play" and g.station in [37,38]: y=501+g.position.y
	if g.mode=="lake" and g.stage==3 and g.fish.caught==3: y=330
	var w=clampf(365+line[1].length()*22,622,1160)
	var x=(1280-w)/2
	g.card(x,y,w,78)
	g.txt(x+20,y+29,line[0]+"    ·    剧情演绎",18,g.GOLD)
	var replay_key="L 重听" if enabled and available and not g.effects.muted else "L 重看字幕"
	g.txt(x+w-293,y+29,replay_key+"    "+label(g),17,Color("a5e9dc"))
	g.txt(x+20,y+61,line[1],22)
