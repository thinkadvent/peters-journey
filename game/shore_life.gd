extends RefCounted
const SHEET=preload("art/villagers.png")
# Dialogue is ambient fiction. No invented lines for Jesus.
const PATHS=[
	[Vector2(185,245),Vector2(359,236),Vector2(690,288),Vector2(359,236)],
	[Vector2(677,306),Vector2(691,308),Vector2(646,339),Vector2(676,305)],
	[Vector2(220,514),Vector2(335,488),Vector2(339,299),Vector2(211,485)],
	[Vector2(620,501),Vector2(664,511),Vector2(844,450),Vector2(620,501)]
]
const TALK=[
	["这边的网结松了。","我来搭把手！"],
	["听，湖边有人讲道。","咱们过去听听。"],
	["绳子还够长吗？","够了，慢慢放。"],
	["快来帮忙！","这就来！"],
	["满满两船鱼！","咱们去岸边看看。"],
	["船靠岸了。","他们出发了。"]
]
const CHAT=[
	["刚烤好的饼，要尝尝吗？","给我留一块吧！"],
	["今天湖上风大吗？","早上倒是很静。"],
	["那边围了好多人。","给后面的人让点路。"],
	["今天的鱼真多！","篮子都快装满了。"]
]
var frames=[]
var spots=[]
var face=[-1,1,-1,1]
var walking=[false,false,false,false]
var elapsed=0.0
var previous=-1
var pair=[2,3]
var nearby=-1
var greeting=0.0
var speaker=-1
var message=""
func _init():
	var img=SHEET.get_image()
	var w=img.get_width()/4
	for i in 4:
		var r=img.get_region(Rect2i(w*i,0,w,img.get_height())).get_used_rect()
		r.position.x+=i*w
		frames.append(Rect2(r))
		spots.append(PATHS[i][0])

func tick(g,f,dt):
	if previous!=g.stage:
		previous=g.stage
		elapsed=0
		greeting=0
	elapsed+=dt
	greeting=maxf(0,greeting-dt)
	nearby=-1
	var distance=85.0
	for i in 4:
		var t=elapsed+i*0.46
		var next=PATHS[i][int(t/7)%4]
		if i==3 and g.stage!=3 and fmod(elapsed,30)<7: next=PATHS[3][0]
		if i==1: next=Vector2(683,304) if g.stage==0 else Vector2(811,405)
		if i==3 and g.stage==3: next=Vector2(687,472)
		var old=spots[i]
		if old.distance_to(g.pos)>69 or greeting<=0:
			spots[i]=old.move_toward(next,dt*(56+5*i))
		walking[i]=old!=spots[i]
		if abs(next.x-old.x)>1: face[i]=sign(next.x-old.x)
		var d=spots[i].distance_to(g.pos)
		if d<distance:
			distance=d
			nearby=i
	if greeting>0: return
	speaker=-1
	var phase=fmod(elapsed,15)
	if phase>=8 and phase<=12.9 and abs(phase-10.4)>0.15 and spots[0].distance_to(spots[2])<162:
		var n=0 if phase<10.4 else 1
		speaker=[4,6][n]
		message=CHAT[int(elapsed/15)%4][n]
		face[0]=1 if spots[0].x>spots[2].x else -1
		face[2]=-face[0]
		return
	if phase<1 or phase>6: return
	var who=0 if phase<3.4 else 1
	if abs(phase-3.4)<0.15: return
	if g.stage==3:
		if f.spots[2].distance_to(f.spots[3])<158:
			speaker=pair[who]
			message=TALK[3][who]
	elif f.spots[2].distance_to(f.spots[3])<158:
		speaker=pair[who]
		message=[["你看见那两只船了吗？","看见了，就在岸边。"],["网补好了吗？","再打一个结就好。"]][int(elapsed/30)%2][who]
	elif int(elapsed/15)%2==0:
		speaker=[2,7][who]
		message=TALK[g.stage][who]
		face[3]=1
	elif spots[0].distance_to(spots[2])<162:
		speaker=[4,6][who]
		message=CHAT[int(elapsed/30)%4][who]
		face[0]=1 if spots[0].x>spots[2].x else -1
		face[2]=-face[0]
	else:
		speaker=5
		message=["听，湖边有人讲道。","从木桥过去吧。","看那边的渔船！","快来帮忙！","他们靠岸了！","天色真好。"][g.stage]

func greet():
	speaker=nearby+4
	greeting=3
	message=["带块饼，路上吃吧。","听，水声都轻了。","要喝口水吗？","渔网就在南边。"][nearby]

func draw_people(g):
	for i in 4:
		var p=spots[i]
		var frame=frames[i]
		var h=87.0+abs(sin(g.clock*9))*4 if walking[i] else 87.0
		var w=h*frame.size.x/frame.size.y
		g.draw_set_transform(p,0,Vector2(1,0.3))
		g.draw_circle(Vector2.ZERO,25,Color("452b174f"))
		g.draw_set_transform(p,0,Vector2(face[i],1))
		g.draw_texture_rect_region(SHEET,Rect2(-w/2,-h,w,h),frame)
		g.draw_set_transform(Vector2.ZERO)
		if i==nearby and g.friends.nearest<0 and not g.dialog:
			g.card(p.x-41,p.y+2,82,27)
			g.txt(p.x-32,p.y+21,"F  问好",16,g.GOLD)

func bubble(g,f):
	if speaker<0 or g.dialog or f.selected>=0 or g.fish.active: return
	var p=f.spots[speaker] if speaker<4 else spots[speaker-4]
	var y=maxf(127,p.y-(163 if speaker<4 else 141))
	var w=g.font.get_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+32
	var x=clampf(p.x-w/2,12,1268-w)
	if greeting<=0 and Rect2(x,y,w,44).has_point(g.pos-Vector2(0,72)): return
	var style=StyleBoxFlat.new()
	style.bg_color=Color("fff3cd")
	style.set_corner_radius_all(13)
	style.shadow_size=4
	style.shadow_color=Color("38221968")
	g.draw_style_box(style,Rect2(x,y,w,39))
	g.draw_colored_polygon(PackedVector2Array([Vector2(p.x-9,y+37),Vector2(p.x+8,y+37),Vector2(p.x,y+47)]),style.bg_color)
	g.txt(x+16,y+26,message,19,Color("432b23"))
