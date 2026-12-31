extends RefCounted

const Garments=preload("garments.gd")
const Witness=preload("witness.gd")
var discoveries=0
var pulling=false

func clue():
	if station!=39 or feedback!="" or pulling or cleared.size()==3: return 0
	if pos.distance_to(Vector2(521,340))<86: return 1
	if pos.distance_to(staging.net_position())<92: return 2
	return 0

func inspect_shore():
	var id=clue()
	if not id: return
	discoveries|=id
	feedback="火边回想   ·   约 18:18，21:9    那夜彼得在炭火旁取暖。如今岸边的炭火上已有鱼，旁边还有饼。"
	if id==2:
		feedback="网边回想   ·   路 5:6    第一次跟耶稣捕鱼时，网几乎裂开。这一网会怎样？"
		if cleared.size()>=2: feedback="网边回想   ·   路 5:6，约 21:11    那一次网几乎裂开。这一次，大鱼虽多，网却没有破。"
	if discoveries==3: feedback+="    两处回忆已集齐。"

var breakfast
func at_breakfast():
	return breakfast!=null and not breakfast.practice

var prologue=false
var note=[]
var noted=false
const Traces=preload("traces.gd")
var traces=0
var side=preload("detour.gd").new()
func window():
	return 0.42 if side.skill>=6 else 0.32
func exploring():
	return cleared.size()<3 or (station==1 and feedback=="" and not done)

func near_note():
	return not note.is_empty() and pos.distance_to(note[0])<(78 if side.skill>=3 else 53) and carrying<0 and exploring()

const STORY = preload("route.gd")
const TIPS = {
	"collect":"自由探索，收集三件线索",
	"order":"按数字顺序抵达三个地点",
	"stealth":"绕开红色巡逻圈，抵达三个地点",
	"timing":"靠近后，在白点进入绿色区域时按 E",
	"memory":"记住三处顺序，按住 H 再看一次",
	"rescue":"先靠近羊按 E，再带回耶稣身边"
}
const CYAN = Color("69fcec")
var zoom:=1.65
var aboard:=false
var body_scale:=1.0
var market
var opening
var staging
var camera:=Vector2.ZERO
var station:int
var q:Array
var mode:String
var points:Array[Vector2]=[]
const RUG=Rect2(358,228,540,214)
const SEATS=[Vector2(474,305),Vector2(632,290),Vector2(778,305)]
var home:=Vector2(640,502)
var pos:=home
var time:=0.0
var done:=false
var cleared: Array[int]=[]
var carrying:=-1
var feedback:=""
var notice:=""
var until:=0.0
var moving:=false
var washing=false
var dip=0.0

func wash(held,dt):
	if not washing: return
	if not held:
		washing=false
		dip=0
		warn("按住 E，等水波扩散开")
		return
	dip=minf(1.0,dip+dt*1.7)
	if dip>=1:
		washing=false
		cleared.append(1)
		notice=""
		feedback=q[4][1]
var face:=1
var safe_until:=0.0

func _init(number:int, data:Array):
	station=number
	if station in [39,41]: zoom=1.5
	if station==40: breakfast=preload("breakfast.gd").new()
	prologue=station in Witness.PROLOGUES
	note=Witness.NOTES.get(station,[])
	aboard=station in [11,37,38]
	if aboard:
		zoom=1.05
		body_scale=1.5
	q=data
	mode=q[1]
	for i in 3:
		var col=posmod(station+i*(1+station%2),3)
		var x=282+358*col+roundi(48*sin(station*2.4+i))
		var y=255+((station+col)%2)*166+roundi(26*cos(station+i))
		if col==1: y=259+station%4*22
		points.append(Vector2(x,y))
	if mode=="rescue": pos=Vector2(475,506)
	if station==5 and mode=="rescue":
		home=RUG.get_center()
		points.assign([Vector2(269,401),Vector2(997,372),Vector2(637,523)])

	if station==8:
		market=preload("market.gd").new()
		points.assign(market.STOPS)
		pos=Vector2(640,458)
	if station==6:
		points.assign([Vector2(311,267),Vector2(607,329),Vector2(942,333)])
		pos=Vector2(443,337)
	if q[0]=="lake":
		for j in 3:
			points[j].x=clampf(points[j].x*0.80,170,854)
	if station==7 or station>=9:
		staging=preload("staging.gd").new()
		staging.setup(self)
	if station<=2:
		opening=preload("opening.gd").new()
		if station==1:
			points.assign([Vector2(322,302),Vector2(786,460),Vector2(204,439)])
			pos=Vector2(495,362)
		else:
			points.clear()
			pos=Vector2(210,329)
	focus()

var margin=Vector2.ZERO
func focus():
	if at_breakfast():
		zoom=maxf(1.44,1+margin.y/360.0)
		camera=Vector2(184+(zoom-1.44)*572,maxf(54,margin.y))
		return
	if prologue:
		camera=Vector2(416,margin.y if station==34 else 195)
		return
	if aboard:
		camera=Vector2(clampf(pos.x*zoom-640,0,1280*(zoom-1)),18)
		return
	if station==12: zoom=maxf(1.30,1+margin.y/360)
	var extent=Vector2(1280,720)*(zoom-1)
	var pad=margin.min(Vector2(120,220))
	camera=(pos*zoom-Vector2(640,550 if station==6 else 385)).clamp(pad,extent-pad)
	if staging: camera.y=clampf(pos.y*zoom-550,pad.y,extent.y-pad.y)
	if station in [15,18,19,20,21,23,25,35,39]: camera.y=clampf(pos.y*zoom-463,pad.y,extent.y-pad.y)
	if station==21: camera.y=clampf(pos.y*zoom-428,pad.y,extent.y-pad.y)
	if station==35 and staging.chamber: camera.y=clampf(pos.y*zoom-483,pad.y,extent.y-pad.y)
	if station==19:
		var framing=lerpf(548,412,smoothstep(448,530,pos.y))
		camera.y=clampf(pos.y*zoom-framing,pad.y,extent.y-pad.y)
	if station==25: camera.y=clampf(pos.y*zoom-548,pad.y,extent.y-pad.y)
	if station==24 and cleared.size()<3: camera.y=clampf(pos.y*zoom-548,pad.y,extent.y-pad.y)
	if station in [31,33]: camera.y=clampf(pos.y*zoom-558,pad.y,extent.y-pad.y)
	if station==35 and not staging.chamber: camera.y=pad.y
	if station==23: camera.y=clampf(maxf(68,pos.y*zoom-502),pad.y,extent.y-pad.y)
	if station==17: camera.y=clampf(pos.y*zoom-397,pad.y,extent.y-pad.y)
	if staging and station in staging.CONVERSATIONS: camera.y=clampf(pos.y*zoom-468,pad.y,extent.y-pad.y)
	if station==32: camera.y=clampf(pos.y*zoom-543,pad.y,extent.y-pad.y)
	if station==39: camera.y=clampf(pos.y*zoom-548,pad.y,extent.y-pad.y)
	if station in [39,40,41]:
		zoom=maxf(1.65 if station==40 else 1.5,1+margin.y/360.0)
		var top=margin.y
		var bottom=720*(zoom-1)-margin.y
		camera.x=clampf(pos.x*zoom-640,pad.x,1280*(zoom-1)-pad.x)
		camera.y=clampf(pos.y*zoom-548,top,maxf(top,bottom))
	if station==41: camera.x=clampf(pos.x*zoom-496,pad.x,1280*(zoom-1)-pad.x)
	if station in [26,27,28]: camera.y=clampf(pos.y*zoom-540,pad.y,extent.y-pad.y)
	if station in [7,16,42]:
		camera=Vector2(416,180+margin.y*0.4)
		if station==16 and not cleared.is_empty(): camera.x=clampf(pos.x*zoom-640,250,535)
	if station==12:
		camera.x=clampf(extent.x/2,pos.x*zoom-1090,pos.x*zoom-190)
		camera.x=clampf(camera.x,0,extent.x)
		camera.y=clampf(maxf(0,pos.y*zoom-555),pad.y,extent.y-pad.y)
	if market: camera.y=maxf(pad.y,pos.y*zoom-555)

func screen(p):
	if station in [7,16,42] or (station==23 and prologue):
		return Vector2(p.x*zoom-camera.x,318+(p.y-282)*1.31)
	return p*zoom-camera

func patrol(i:int)->Vector2:
	return Vector2(457+i*361,370+sin(time*1.25+i*PI)*117)

func warn(s:String):
	notice=s
	until=time+1.65

func tick(_g,dt):
	if prologue or at_breakfast(): return
	if side.active:
		side.tick(self,dt)
		return
	if staging: staging.update(self,dt)
	if market: market.update(cleared.size(),pos,dt)
	if done or feedback!="": return
	time+=dt*0.48 if discoveries==3 and mode=="timing" and Input.is_key_pressed(KEY_H) else dt
	if pulling:
		if Input.is_key_pressed(KEY_E) or Input.is_key_pressed(KEY_ENTER) or Input.is_key_pressed(KEY_SPACE):
			staging.haul=move_toward(staging.haul,1,dt*0.85)
			if staging.haul>=1:
				pulling=false
				cleared.append(1)
				feedback=q[4][1]
		return
	if washing:
		wash(Input.is_key_pressed(KEY_E) or Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_ENTER),dt)
		return
	if opening:
		opening.tick(self,dt)
		if opening.delivered: return
	var dir:=Vector2(
		int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	moving=dir!=Vector2.ZERO
	if dir.x: face=signi(int(dir.x))
	var dest=(pos+dir.normalized()*dt*(154 if carrying>=0 else (283 if side.skill>0 and Input.is_key_pressed(KEY_SHIFT) else 209))).clamp(Vector2(145,195),Vector2(1160,540))
	if aboard:
		var on_water=station==11 and cleared.size()>0
		dest.x=minf(dest.x,1155 if on_water else 852)
		var inset=clampf((dest.x-695)*0.45,0,67)
		dest.y=clampf(dest.y,244+inset,433-inset)
	elif station in [39,40,41]: dest.x=minf(dest.x,896)
	elif q[0]=="lake" and dest.x>899 and (dest.y<300 or dest.y>345):
		if pos.x>899: dest.y=clampf(dest.y,300,345)
		else: dest.x=899
	if station==24: dest=staging.upper.constrain(dest,cleared.size(),pos)
	if station==23:
		dest.y=maxf(195,dest.y)
		for feet in staging.watch_feet():
			if dest.distance_to(feet)<34:
				dest=feet+feet.direction_to(pos)*34
	if station in [7,16,42]: dest=dest.clamp(Vector2(305,332),Vector2(945,453))
	if station==12: dest.y=clampf(dest.y,318,478)
	if market: dest.y=maxf(dest.y,380)
	# Keep feet on the path below the masonry and olive roots.
	if station in [6,21]:
		var floor_y=260 if dest.x<658 else 331
		if dest.x<250: floor_y=327
		elif dest.x<365: floor_y=220
		elif dest.x<488: floor_y=287
		elif dest.x>965: floor_y=382
		dest.y=maxf(dest.y,floor_y)
	if station==21: dest.x=clampf(dest.x,278,840)
	if station==35 and staging.chamber: dest=dest.clamp(Vector2(159,315),Vector2(1056,510))
	if staging:
		dest=staging.avoid_people(self,dest)
		dest=staging.furniture.constrain(pos,dest)
	pos=dest
	if mode=="stealth" and time>=safe_until:
		for i in 2:
			if patrol(i).distance_to(pos)<77:
				pos=home
				safe_until=time+1.2
				warn("被发现了！已回到起点，保留已找到的线索。")

	focus()

func at_door():
	return station==36 and cleared.size()<2 and pos.distance_to(Vector2(163,194))<70

func at_shepherd():
	return station==40 and (pos.distance_to(staging.shepherd(self))<=76 or pos.distance_to(home)<=76)

func sinking():
	return station==11 and cleared.size()==2

func closest()->int:
	if sinking(): return 2
	if station==12 and cleared.size()==1 and Rect2(537,310,222,140).has_point(pos): return 1
	if station==32 and cleared.size()<3: return cleared.size() if staging.near_actor(self,cleared.size()) else -1
	if station==26 and cleared.size()==1 and staging.companion!=staging.TABLE_END: return -1
	if station==33 and cleared.size()<2: return cleared.size()
	if station==33 and cleared.size()==2: return 2 if pos.distance_to(points[2])<40 else -1
	if station==7 and cleared.is_empty(): return 0
	if station==42 and cleared.size()==1 and staging.approach<1: return -1
	if station==41 and cleared.size()==2:
		return 2 if pos.distance_to(staging.guide)<74 and staging.guide.x>780 else -1
	if station==23 and cleared.size()<3:
		var step=cleared.size()
		return step if pos.distance_to(staging.watch_feet()[step%2])<=60 else -1
	if station in [24,25] and cleared.size()<3:
		var step=cleared.size()
		var target=points[step]
		if station==24:
			target=[staging.upper.carrier,staging.upper.HOST,staging.upper.STAIRS][step]
		elif step<2: target.y=334
		else: target.y-=34
		return step if pos.distance_to(target)<(40 if station==25 and step<2 else 51) else -1
	if station==30 and cleared.size()==2: return 2
	if station==6 and cleared.size()==2 and pos.distance_to(Vector2(1000,339))<=66: return 2
	if station==18 and cleared.size()==2 and pos.distance_to(staging.servant)<=66: return 2
	if staging and mode=="collect":
		for j in points.size():
			if not cleared.has(j) and staging.near_actor(self,j): return j
	elif staging and cleared.size()<3 and staging.near_actor(self,cleared.size()):
		return cleared.size()
	if station in [15,18,21,35] and cleared.size()<3:
		var i=cleared.size()
		return i if pos.distance_to(points[i])<60 else -1
	if market:
		var step=cleared.size()
		if step>=3: return -1
		if step<2 and pos.distance_to(market.woman if step==0 else market.JESUS)<66: return step
		return step if pos.distance_to(points[step])<=57 else -1
	for i in points.size():
		if not cleared.has(i) and pos.distance_to(points[i])<=59: return i
	return -1

const QUESTIONS={
	27:["听完提醒，你想先问哪件事？","他为谁祈求？","我该帮助谁？",0,""],
	28:["彼得相信自己能跟到底，耶稣却预告了什么？","他会独自离城","他会三次否认耶稣",2,"留意耶稣说的鸡叫以前。"],
	14:["彼得怎样回答耶稣？","你是先知中的一位","你是基督，是永生神的儿子",2,"这是众人中的一种猜测。彼得怎样称呼耶稣？"],
	36:["路加在这里记下了什么？","主向西门显现","两人交谈的原话",1,"这里记录的是众人的转述。再想想，哪些细节没有写下来？"]
}

var asked=false
func answering():
	return not asked and QUESTIONS.has(station) and cleared.size()==2 and feedback!=""

func key(k):
	if at_breakfast():
		breakfast.key(self,k)
		return
	if prologue:
		if k in [KEY_E,KEY_ENTER,KEY_SPACE]:
			prologue=false
			focus()
		return
	if pulling:
		if k==KEY_ESCAPE:
			pulling=false
			staging.haul=0
		return
	if station==39 and k==KEY_F:
		inspect_shore()
		return
	if side.input(self,k): return
	if k==KEY_F and feedback=="" and exploring():
		if station in Traces.PAIRS:
			Traces.inspect(self)
			return
		if noted and not side.solved and station in side.PATHS and not near_note():
			warn(side.PATHS[station][1]+"，靠近按 F")
			return
	if k==KEY_F and feedback=="" and near_note():
		noted=true
		feedback="旅途手记   ·   "+note[2]
		return
	if answering():
		if k not in [KEY_1,KEY_2]: return
		var question=QUESTIONS[station]
		if station==27:
			feedback=("耶稣为彼得祈求，愿他的信心不至失落。" if k==KEY_1 else "耶稣盼望彼得回转后坚固弟兄。")
			asked=true
			return
		if question[3]!=(1 if k==KEY_1 else 2):
			notice=question[4]
			return
		notice=""
		cleared.append(2)
		feedback=q[4][2]
		return
	if opening and feedback=="":
		opening.key(self,k)
		return
	if done or k not in [KEY_E,KEY_SPACE,KEY_ENTER]: return
	if feedback!="":
		if staging and staging.pause_beat>0: return
		if station==38 and cleared.size()==3 and staging.leap<1: return
		if station==39 and cleared.size()==2 and staging.haul<1: return
		if station==21 and cleared.size()==3 and staging.procession.through<1: return
		var optional=feedback.begins_with("旅途手记") or feedback.begins_with("支线完成")
		feedback=""
		done=cleared.size()==3 and not optional
		return
	var i:=closest()
	if carrying>=0:
		if station==5 and not RUG.has_point(pos):
			warn("带来访者走到红色地毯上。")
			return
		if station!=5 and not at_shepherd():
			warn("带羊回到耶稣身边，再按 E。")
			return
		i=carrying
		carrying=-1
	elif at_door():
		staging.discovered=true
		feedback="路 24:33–35   众人提到主向西门显现，归来的两人则讲述在路上和擘饼时的经历。"
		return
	elif i<0:
		if station==42 and cleared.size()==1 and staging.approach<1:
			warn("耶稣正走上前来")
			return
		if station==40:
			var nearest=-1
			for j in 3:
				if not cleared.has(j) and (nearest<0 or pos.distance_to(points[j])<pos.distance_to(points[nearest])): nearest=j
			if nearest>=0: warn(("往左" if pos.x>points[nearest].x else "往右")+"走近"+q[3][nearest]+"，按 E 带它同行")
			return
		if station==24 and cleared.size()<2:
			warn("先找楼梯左边拿水罐的人" if cleared.is_empty() else "先问楼梯右边的屋主")
			return
		if station==21 and cleared.size()<2:
			warn("回到右边，和驴驹同行" if cleared.is_empty() else "走到人群旁看看树枝")
			return
		if station==25 and cleared.size()==1:
			warn("往右挪到水盆前" if pos.x<552 else "走到凳子右侧的水盆前")
			return
		if station==26 and cleared.size()==1:
			warn("跟着同伴走到餐桌右侧，听他发问")
			return
		warn(market.WALK[cleared.size()] if market else "再走近一点，靠近提示的位置。")
		return
	elif station==39 and i==1 and cleared.size()==1:
		pulling=true
		moving=false
		return
	elif station==25 and i==1:
		washing=true
		notice=""
		moving=false
		return
	elif mode=="rescue":
		carrying=i
		notice=""
		return
	elif mode in ["order","memory","timing","stealth"] and i!=cleared.size():
		warn("顺序不对，按住 H 查看提示。" if mode=="memory" else "先去看看   /   "+q[3][cleared.size()])
		return
	elif mode=="timing" and not sinking() and absf(sin(time*2.6))>window():
		warn("再试一次，等白点移到中间。")
		return
	cleared.append(i)
	if staging: staging.advance(self,i)
	feedback=q[4][cleared.size()-1 if station==40 else i]
	notice=""

const VISITORS=preload("art/villagers.png")
func visitor(g,i,p):
	var src=preload("actor_frames.gd").region(true,[1,0,3][i])
	preload("actor_frames.gd").draw(g,VISITORS,src,p,74 if i==2 else 103)

func bounds():
	var pad=margin.min(Vector2(120,220))
	return Rect2(Vector2(50,145)-pad,Vector2(1180,430)+pad*2)

func arrow(g,p,color):
	if side.active: return
	var v=screen(p)
	if bounds().has_point(v): return
	var c=v.clamp(bounds().position,bounds().end)
	var d=(v-c).normalized()
	if d==Vector2.ZERO: return
	var n=d.orthogonal()*8
	g.draw_circle(c,19,g.INK)
	g.draw_colored_polygon(PackedVector2Array([c+d*12,c-d*7+n,c-d*7-n]),color)

func wearing_towel():
	return station==25 and cleared.has(0)

func render(g):
	g.bubbles.begin(margin)
	if at_breakfast():
		breakfast.draw(g,self)
		return
	if prologue:
		Witness.draw(g,self)
		return
	if not note.is_empty() and feedback=="" and exploring() and (not noted or near_note()):
		var mark=screen(note[0])
		if bounds().has_point(mark):
			var gold=CYAN if noted else g.GOLD
			g.draw_circle(mark,16,g.INK)
			g.draw_circle(mark,15,gold,false,2,true)
			var star=PackedVector2Array()
			for point in 10:
				star.append(mark+Vector2.UP.rotated(point*PI/5)*(12 if point%2==0 else 5.5))
			g.draw_colored_polygon(star,gold)
			if near_note(): g.bubbles.add(mark,19,note[1],"F")
	if station==16 and side.near(self): g.bubbles.add(screen(points[2]),112,"约翰","F")
	var player=screen(pos)
	var swim=station==38 and cleared.size()==3
	var sink=station==11 and cleared.size()==2
	if swim:
		player=player.lerp(screen(Vector2(1150,362)),staging.leap)
		player.y-=sin(minf(staging.leap*1.6,1)*PI)*83
	if mode=="stealth":
		for j in 2:
			var center=screen(patrol(j))
			g.draw_circle(center,77*zoom,Color("da352a64"))
			g.draw_circle(center,77*zoom,Color("ff573b"),false,4)
			staging.draw_at(g,self,"elder" if j==0 else "james",patrol(j))
	if station==22 and (cleared.size()==3 or cleared.size()==2 and feedback==""):
		g.draw_rect(Rect2(-margin,Vector2(1280,720)+margin*2),Color("97c8ff33"))
	if station==23:
		var shade=[Color("48294228"),Color("0b123961"),Color("f3b86630")][mini(2,cleared.size())]
		g.draw_rect(Rect2(-margin,Vector2(1280,720)+margin*2),shade)
	if station==6 and cleared.size()>=2:
		var cast=preload("market.gd").new()
		cast.actor(g,self,cast.FRIENDS,0,Vector2(1000,339),106)
	if station==5:
		for i in cleared:
			var seat=screen(SEATS[i])
			g.draw_set_transform(seat,0,Vector2(1,0.29))
			g.draw_circle(Vector2.ZERO,24,Color("46240e55"))
			g.draw_set_transform(Vector2.ZERO)
			visitor(g,i,seat)
		if carrying>=0 and not RUG.has_point(pos): arrow(g,home,g.GOLD)
	elif station==40 and carrying>=0:
		var feet=staging.shepherd(self)
		arrow(g,feet,g.GOLD)
		if bounds().has_point(screen(feet)):
			g.bubbles.add(screen(feet),108,"耶稣","E" if at_shepherd() else "")
	var near=closest()
	if opening:
		opening.scene(g,self)
		if station==1 and cleared.size()==3 and feedback=="": arrow(g,opening.BOAT,g.GOLD)
		if station==2: arrow(g,opening.leader,g.GOLD)
	if staging: staging.scene(g,self)
	if station<=12: preload("early.gd").scene(g,self)
	elif station<=24: preload("middle.gd").scene(g,self)
	elif station in [25,26,27,28,29,30,31,34,35,36,37,38,42]: preload("later.gd").scene(g,self)
	if washing:
		var center=screen(Vector2(570,304))
		g.draw_set_transform(center,0,Vector2(1,0.48))
		g.draw_arc(Vector2.ZERO,5+dip*22,0,TAU,36,Color("d5ffff"),3,true)
		g.draw_set_transform(Vector2.ZERO)
	if station==5:
		for j in 3:
			if not cleared.has(j) and j!=carrying: visitor(g,j,screen(points[j]))
	if market: market.scene(g,self)
	for i in points.size():
		if market or feedback!="": break
		if station==7 and i==0: continue
		if cleared.has(i) or carrying==i: continue
		if mode in ["order","timing","stealth"] and i!=cleared.size(): continue
		if carrying>=0: continue
		if station==33 and i<2:
			g.bubbles.add(player,106,q[3][i],"E")
			continue
		if station==30 and i==2:
			g.bubbles.add(player,106,"收刀退开","E")
			continue
		var goal=points[i]
		if staging:
			var feet=staging.speaker(self,i)
			if feet!=null: goal=feet
			if station==24: goal=[staging.upper.carrier,staging.upper.HOST,staging.upper.STAIRS][i]
		var p=screen(goal)
		var glow=near==i and carrying<0
		var color:Color=CYAN if glow else g.GOLD
		if mode!="memory" or i==cleared.size(): arrow(g,goal,color)
		if not bounds().has_point(p): continue
		if station==1:
			g.draw_set_transform(p,0,Vector2(1,0.36))
			g.draw_circle(Vector2.ZERO,40,Color("42230b69"))
			g.draw_circle(Vector2.ZERO,42+sin(time*3+i)*2,color,false,4,true)
			g.draw_set_transform(Vector2.ZERO)
			opening.gear(g,i,p-Vector2(0,35),94)
		var numbered=(mode=="memory" and (time<6 or Input.is_key_pressed(KEY_H)))
		var title:String=(str(i+1)+"  " if numbered else "")+q[3][i]
		var keycap="E" if glow and (mode not in ["memory","order","timing"] or i==cleared.size()) else ""
		if staging: staging.prompt(g,self,i,title,keycap)
		else: g.bubbles.add(p,94 if station==1 else (103 if station==5 and i!=2 else (74 if station==5 else 5)),title,keycap)
	if station==5 and carrying>=0: visitor(g,carrying,player+Vector2(-57*face,0))
	g.draw_set_transform(player,0,Vector2(1,0.32))
	g.draw_circle(Vector2.ZERO,36,g.INK,false,15)
	g.draw_circle(Vector2.ZERO,36,CYAN,false,8)
	var bounce=absf(sin(time*14))*5 if moving else 0.0
	g.draw_set_transform(player-Vector2(0,bounce*body_scale),0,Vector2(face,1)*body_scale)
	var sway=sin(time*14)*2 if moving else 0.0
	if station==38 and cleared.size()>=2 and not (swim and staging.leap>0.55): Garments.cloak(g,sway)
	if station==34:
		var frames=preload("actor_frames.gd")
		frames.draw(g,VISITORS,frames.region(true,0),Vector2.ZERO,104)
	elif sink or (swim and staging.leap>0.55):
		var cut=0.64 if sink else 0.44
		g.draw_texture_rect_region(g.HERO,Rect2(-49,-108*cut,98,108*cut),Rect2(Vector2.ZERO,g.HERO.get_size()*Vector2(1,cut)))
		g.draw_set_transform(player,0,Vector2(1,0.26))
		for j in 3: g.draw_arc(Vector2.ZERO,32+j*12+sin(staging.leap*23)*6,0,TAU,36,Color("94e9fc"),5,true)
	else: g.draw_texture_rect(g.HERO,Rect2(-49,-106,98,108),false)
	if station==30 and not cleared.is_empty(): Garments.sword(g,staging.retreat)
	if wearing_towel(): Garments.towel(g,sway)
	if station==38 and cleared.size()>=2 and not (swim and staging.leap>0.55): Garments.mantle(g)
	g.draw_set_transform(Vector2.ZERO)
	var tag=player-Vector2(0,108*body_scale+23)
	if station in [7,9,12,15,16,18,30,19,20,21,23,24,25,26,27,28,29,33,34,35,40,37,38,39] or (staging and station in staging.CONVERSATIONS) or (aboard and tag.y<106): tag=player+Vector2(0,33)
	elif market or staging:
		for point in points:
			var delta=screen(point)-tag
			if absf(delta.x)<115 and absf(delta.y)<98:
				tag=player+Vector2(0,32)
				break
	var hud_top=568 if side.active else (562 if answering() else (590 if feedback!="" else 610))
	if tag.y+18>hud_top+margin.y: tag=player-Vector2(0,108*body_scale+23)
	if station!=24 or feedback=="":
		g.card(tag.x-54,tag.y-16,108,32)
		g.txt(tag.x-39,tag.y+7,"你 · 妇人" if station==34 else ("你 · 西门" if station==1 or (station==2 and cleared.is_empty()) else "你 · 彼得"),18,CYAN)
	g.bubbles.body(player,106*body_scale,52*body_scale)
	g.bubbles.avoid.append(Rect2(tag-Vector2(54,16),Vector2(108,32)))
	if feedback=="" and not side.active and not pulling: g.bubbles.paint(g)
	g.draw_set_transform(Vector2(0,-margin.y),0,Vector2.ONE)
	g.card(24,18,790,66)
	g.txt(46,60,"%02d    %s    /    %s"%[station,STORY.EVENTS[station-1][0],q[2]],22,g.GOLD)
	g.draw_set_transform(Vector2(0,margin.y),0,Vector2.ONE)
	var hint=opening.hint(self) if opening else TIPS[mode]
	if station==5:
		if carrying>=0:
			hint=("E   请%s在地毯上歇脚" if RUG.has_point(pos) else "带%s走到屋内的红色地毯上")%q[3][carrying]
		elif near>=0: hint="E   为%s引路"%q[3][near]
		else: hint="靠近来访者按 E，带他们到红色地毯上歇脚"
	elif market and cleared.size()<3:
		hint="E   "+market.ACTION[near] if near>=0 else market.WALK[cleared.size()]

	elif station==6 and cleared.size()<3:
		var target=q[3][cleared.size()]
		hint=("E   互动    /    " if near==cleared.size() else "沿足迹寻找    /    ")+target
	elif carrying>=0: hint=("E   交接「%s」" if at_shepherd() else "带「%s」回到耶稣身边")%q[3][carrying]
	elif mode=="stealth" and cleared.size()<3:
		hint=("E   " if near==cleared.size() else "绕开红色巡逻圈，寻找") + q[3][cleared.size()]
	elif station==24 and cleared.size()<3:
		hint="E   "+q[3][near] if near>=0 else ["跟上拿水罐的人","向楼梯右侧的屋主询问","沿石阶走到楼上门口"][cleared.size()]
	elif station==23 and cleared.size()<3:
		hint="白点进入绿色区域时按 E" if near==cleared.size() else ["走到门旁的油灯前","走近守门人","回到灯架旁"][cleared.size()]
	elif sinking(): hint="E   立刻向耶稣呼救"
	elif mode=="timing" and near!=cleared.size() and cleared.size()<3: hint="下一步   /   "+q[3][cleared.size()]
	elif near>=0 and mode=="timing": hint=q[3][near]+"   ·   白点进入绿色区域时按 E"
	elif near>=0 and mode=="order" and near!=cleared.size(): hint="先去看看   /   "+q[3][cleared.size()]
	elif mode=="order" and staging and near<0 and cleared.size()<3: hint="下一步   /   "+q[3][cleared.size()]
	elif near>=0: hint="E   "+("拾取" if station==1 else "互动")+"    /    "+q[3][near]
	if station==18 and feedback!="":
		var page=cleared.size()
		g.card(42,113,395,134)
		g.txt(65,151,"账本   ·   两笔债",22,g.GOLD)
		g.txt(65,190,"仆人欠主人      "+("已免除" if page>1 else "无力偿还"),20,CYAN)
		g.txt(65,222,"同伴欠仆人      "+("被催讨" if page==3 else "一小笔"),20)
	if station==32: hint=("E   " if near==cleared.size() else "走近   /   ")+q[3][mini(2,cleared.size())]
	if station==33: hint=["E   静听院中的声音","E   回想主的目光","走到北面的院门，按 E 离开"][mini(2,cleared.size())]
	if station==7 and cleared.is_empty(): hint="E   "+q[3][0]
	if station in [15,18,21,25,35,39] and near==cleared.size() and near>=0: hint="E   "+q[3][near]
	if station==25 and cleared.size()==1 and near<0: hint="往右挪到水盆前" if pos.x<552 else "走到凳子右侧的水盆前"
	if station==26 and cleared.size()==1 and near<0: hint="跟着同伴走到餐桌右侧，听他发问"
	if at_door(): hint="E   观察门边的线索    ·    可选"
	if station==42 and cleared.size()==1 and staging.approach<1: hint="耶稣正走上前来"
	if station==14:
		hint=("E   " if near==cleared.size() else "")+("听左边的门徒交谈" if cleared.is_empty() else "听耶稣向门徒发问")
	if station==12 and near==cleared.size() and near>=0:
		hint="E   "+["看看谁离开了","听耶稣向十二人发问","以彼得的身份回答"][near]
	if time<until and notice!="" and not (carrying>=0 and at_shepherd()) and not (market and near>=0) and not (station==5 and carrying>=0 and RUG.has_point(pos)): hint=notice
	if station==22 and cleared.size()==2 and feedback=="": hint="次日清晨    ·    绕到树右侧察看树根"
	if station==25 and cleared.size()==1 and near==1 and feedback=="":
		hint="按住 E 舀水，等水波扩散开"
		g.draw_rect(Rect2(732,645,400,12),Color("486a71"))
		g.draw_rect(Rect2(732,645,400*dip,12),CYAN)
	if station==40: hint="牧羊练习   ·   "+hint
	if station==39 and cleared.size()==1 and near==1: hint="按住 E 把网拉上岸"
	if station==39 and near!=cleared.size(): hint="下一步   /   "+q[3][mini(2,cleared.size())]
	if station==19 and cleared.size()==2: hint="走到地毯南面的门口，按 E 守门"
	var nearby_trace=Traces.nearby(self)
	if nearby_trace and feedback=="" and traces!=3:
		hint+="    ·    已调查" if traces & nearby_trace else "    ·    F 调查"
	if near_note(): hint="F   "+note[1]+"    ·    可选手记"
	if pulling:
		g.card(26,610,1228,89)
		g.txt(53,661,"按住 E 拉网    ·    松开歇息    ·    Esc 放手",21,g.GOLD)
		g.draw_rect(Rect2(581,648,600,14),Color("466571"))
		g.draw_rect(Rect2(581,648,600*staging.haul,14),CYAN)
		g.draw_set_transform(Vector2.ZERO)
		return
	if side.active:
		side.draw(g,self)
		g.draw_set_transform(Vector2.ZERO)
		return
	if side.near(self): hint="F   "+side.PATHS[station][2]+"    ·    可选支线"
	elif not noted and station in side.GAMES and pos.distance_to(side.PATHS[station][0])<82: hint="先找金星读手记，再回来挑战小游戏"
	elif side.can_play(self): hint="F   "+side.GAMES[station]+"    ·    可选小游戏"
	if answering():
		var qn=QUESTIONS[station]
		g.card(26,562,1228,140)
		g.txt(52,598,feedback,21)
		g.txt(52,638,notice if notice!="" else qn[0],21,g.GOLD)
		g.txt(52,678,"1   "+qn[1],21,CYAN)
		g.txt(560,678,"2   "+qn[2],21,CYAN)
	elif feedback!="":
		g.card(26,590,1228,112)
		g.draw_multiline_string(g.font,Vector2(53,628),feedback,HORIZONTAL_ALIGNMENT_LEFT,1140,20)
		if station==39 and feedback.contains("回想   ·"):
			g.txt(54,681,"E  继续    ·    "+("已学会专注，时机挑战中按住 H 放慢节奏" if discoveries==3 else "另一处回忆在"+("岸边的渔网旁" if discoveries==1 else "炭火旁")),18,g.GOLD)
		elif feedback.begins_with("旅途手记") and not side.solved:
			g.txt(54,681,"E  继续    ·    可选支线    "+side.PATHS[station][1]+"，按 F",18,g.GOLD)
		elif feedback.begins_with("支线完成"):
			g.txt(54,681,"E  继续    ·    "+side.ability(side.skill)+("    ·    原地再按 F 玩"+side.GAMES[station] if station in side.GAMES else ""),18,g.GOLD)
		elif staging and staging.pause_beat>0:
			g.txt(54,681,{30:"收刀退开……",32:"远处传来鸡鸣……",33:"主转身看着彼得……"}[station],18,g.GOLD)
		elif swim and staging.leap<1:
			g.txt(54,681,"向岸边游去……",18,g.GOLD)
		elif station==39 and cleared.size()==2 and staging.haul<1:
			g.txt(54,681,"正在收网……",18,g.GOLD)
		elif station==21 and cleared.size()==3 and staging.procession.through<1:
			g.txt(54,681,"队伍正在进城…",18,g.GOLD)
		else:
			g.txt(54,681,"E   回顾本段" if cleared.size()==3 else "E   继续",18,g.GOLD)
	else:
		g.card(26,610,850 if station==1 else 1228,89)
		g.txt(53,648,hint,22,g.GOLD)
		var controls="方向键移动    ·    E 互动    ·    "+("跟随安得烈" if station==2 else "进度   %d / 3"%cleared.size())
		if station==39:
			if clue(): controls+="     F  回想"+("炭火" if clue()==1 else "渔网")
			controls+="     岸边回忆  %d/2"%(int(bool(discoveries&1))+int(bool(discoveries&2)))
		elif mode=="timing" and not sinking() and discoveries==3: controls+="     按住 H 专注，放慢节奏"
		if noted and not side.solved: controls+="      F 支线  "+side.PATHS[station][1]
		elif not note.is_empty() and not noted: controls+="      金星旁按 F 读手记"
		elif station in Traces.PAIRS:
			controls+="    F 寻迹  "+Traces.PAIRS[station][0]+("  2/2" if traces==3 else ("  0/2" if traces==0 else "  1/2"))
		elif side.solved and station in side.GAMES: controls+="    F "+side.GAMES[station]+"  "+side.PATHS[station][1]
		elif side.skill>0: controls+="      Shift 轻跑"
		g.txt(53,680,controls,17)
		if opening:
			if station==2: g.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
			opening.overlay(g,self)
		if mode=="timing" and not sinking() and near==cleared.size():
			g.draw_rect(Rect2(726,644,420,15),Color("456471"))
			g.draw_rect(Rect2(936-210*window(),644,420*window(),15),Color("2cd38d"))
			g.draw_circle(Vector2(936+210*sin(time*2.6),651),11,Color.WHITE)

	g.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
