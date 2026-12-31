extends RefCounted

const PERFECT := 29.0
const MINT := Color("8affdb")
var active := false
var time := 0.0
var caught := 0
var feedback := "等金色的鱼进网，网边亮起再收"
var centers := [440.0,790.0,475.0]
var combo := 0
var misses := 0
var missed_at := -10.0
var water_time := 0.0
var splash := Vector2.ZERO
var splash_age := 1.0

func tick(dt:float) -> void:
	if not active: return
	var right := Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)
	var left := Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
	centers[caught] = clampf(centers[caught] + (int(right)-int(left))*370*dt,365,915)
	time += dt
	water_time += dt
	splash_age += dt

# Each school turns at the same banks, so a stationary net always works.
func phase() -> float:
	match caught:
		0: return time*1.32
		1: return time*1.68 - 0.26*sin(time*4)
		_: return time*1.93 - 0.24*sin(time*5)

func fish_x() -> float:
	return 640 + (281 if caught==1 else -281)*sin(phase())

func radius() -> float:
	return 76.0 + mini(misses,2)*11.0

func pull() -> bool:
	if caught>=3: return true
	var distance := absf(fish_x()-centers[caught])
	if distance>=radius():
		missed_at = water_time
		misses += 1
		combo = 0
		feedback = "网口放宽了，等金色的鱼进网" if misses<=2 else "别急，金色的鱼还会游回来"
		return false
	splash = Vector2(fish_x(),333)
	splash_age = 0
	combo = combo+1 if distance<PERFECT else 0
	feedback = "收住了！" if not combo else "完美收网！"
	if combo>1: feedback += "  %d 连击"%combo
	caught += 1
	misses = 0
	time = 0
	active = caught<3
	return not active

func water(g):
	for i in 48:
		var c := Color("3fb6ad").lerp(Color("08344b"),sqrt(i/47.0))
		g.draw_rect(Rect2(248,218+i*5,784,5),c)
	for i in 9:
		var x := 346+i*78+12*sin(water_time*0.8+i)
		var w := 10+i*23%53
		g.draw_colored_polygon(PackedVector2Array([
			Vector2(x,218),Vector2(x+w,218),Vector2(x+w-48,458),Vector2(x-90,458)
		]),Color("d5ffdc10"))
	for i in 37:
		var p := Vector2(256+i*137%721,222+i*11%24+sin(water_time*2+i)*3)
		g.draw_line(p,p+Vector2(6+i*17%46,0),Color("cbffe56a"),2)
	for i in 42:
		var p := Vector2(261+i*79%751+6*sin(i+water_time),449-fmod(i*67+water_time*(9+i%13),221))
		g.draw_circle(p,1.3+i%4,Color("dfffff62"),false,1.0,true)
		g.draw_circle(p-Vector2.ONE*(i%4)*0.6,1,Color("e8ffff99"))
	for i in 40:
		var p := Vector2(264+i*117%750,458)
		var h := 14+i*31%58
		var sway := 8*sin(water_time+i)
		var leaf := PackedVector2Array([p,p+Vector2(-6,-h*0.42),p+Vector2(sway,-h),p+Vector2(3,-h*0.42)])
		g.draw_colored_polygon(leaf,Color("062d40ad") if i%2 else Color("15605c99"))

func net(g,x:float,tint:Color):
	var r := radius()
	var left := x-r
	var right := x+r
	g.draw_rect(Rect2(left,233,2*r,208),Color(tint,0.10))
	g.draw_rect(Rect2(x-PERFECT,233,2*PERFECT,208),Color("fff4b51c"))
	# Clip each diagonal of the knotted mesh at the four ropes.
	for i in range(-10,11):
		var start := i*22.0
		var y1 := maxf(-start,0)
		var y2 := minf(208,2*r-start)
		if y1>=y2: continue
		for side in [-1,1]:
			var a := Vector2(x+side*(start+y1-r),233+y1)
			var b := Vector2(x+side*(start+y2-r),233+y2)
			g.draw_line(a,b,Color(tint,0.34),1.4,true)
	var rim := PackedVector2Array([Vector2(left,233),Vector2(right,233),Vector2(right,441),Vector2(left,441),Vector2(left,233)])
	g.draw_polyline(rim,Color("493829"),7,true)
	g.draw_polyline(rim,tint,3,true)
	for side in [-1,1]:
		var edge:float = x+side*r
		for i in 19:
			var knot := Vector2(edge,239+i*11)
			g.draw_line(knot-Vector2(3,2),knot+Vector2(3,2),Color("835b38"),2,true)
		g.draw_line(Vector2(edge,233),Vector2(edge-side*10,218),tint,3,true)
		g.draw_circle(Vector2(edge,441),6,Color("80573a"))
		g.draw_circle(Vector2(edge,439),4,tint)
	for i in 7:
		var p := Vector2(left+r*i/3.0,233)
		g.draw_circle(p,7,Color("75472c"))
		g.draw_circle(p+Vector2.UP,5,tint)
		g.draw_circle(p-Vector2(1,3),2,Color.WHITE)
	for y in [239,435]:
		g.draw_line(Vector2(x-PERFECT,y),Vector2(x+PERFECT,y),Color("fffad5"),4)

func swimmer(g,p:Vector2,facing:float,s:float,lead:bool,beat:float):
	var tail := 5*sin(beat)
	var back := Color("d78432") if lead else Color("419eaa")
	var flank := Color("ffcc62") if lead else Color("a0dad3")
	var fin := Color("e89439") if lead else Color("73c6c3")
	g.draw_set_transform(p,0.05*sin(beat),Vector2(s*facing,s))
	g.draw_colored_polygon(PackedVector2Array([
		Vector2(-18,-7),Vector2(-16,-21),Vector2(6,-13),Vector2(11,-7)
	]),fin)
	g.draw_colored_polygon(PackedVector2Array([
		Vector2(-24,-3),Vector2(-48,-15+tail),Vector2(-42,tail),Vector2(-48,15+tail),Vector2(-24,3)
	]),fin)
	var body := PackedVector2Array([
		Vector2(-31,-3),Vector2(-12,-13),Vector2(3,-15),Vector2(18,-12),
		Vector2(31,-3),Vector2(32,2),Vector2(17,12),Vector2(0,14),Vector2(-13,11),Vector2(-31,3)
	])
	g.draw_colored_polygon(body,flank)
	g.draw_colored_polygon(PackedVector2Array([body[0],body[1],body[2],body[3],body[4],Vector2(2,-6)]),back)
	g.draw_colored_polygon(PackedVector2Array([body[5],body[6],body[7],body[8],Vector2(-22,6),Vector2(4,8)]),Color("fff8ce"))
	g.draw_polyline(body,Color("153c45"),1.6,true)
	g.draw_arc(Vector2(20,0),11,2.3,3.98,9,back,2,true)
	g.draw_colored_polygon(PackedVector2Array([Vector2(4,1),Vector2(-10,2),Vector2(-15,12)]),fin)
	g.draw_circle(Vector2(21,-3),4.5,Color("fff9d8"))
	g.draw_circle(Vector2(22,-3),3,Color("102b36"))
	for i in 4:
		g.draw_line(Vector2(-17+i*6,0),Vector2(-15+i*6,-3),Color("fff8c993"),2,true)
	g.draw_set_transform(Vector2.ZERO)

func render(g,practice=false):
	g.draw_rect(Rect2(0,0,1280,720),Color("04212f77"))
	g.card(214,142,852,438)
	g.txt(248,194,"深水下网",28,g.GOLD)
	g.txt(418,192,["缓游","转向","急流"][caught],21,Color("aedbd6"))
	g.txt(903,193,"收网  %d / 3"%caught,23,g.GOLD)
	water(g)
	var x:float = centers[caught]
	var distance := absf(fish_x()-x)
	var ready := distance<radius()
	var tint:Color = MINT if ready else g.GOLD
	net(g,x,tint)
	var facing := 1.0 if (cos(phase())>0)==(caught==1) else -1.0
	var p := Vector2(fish_x(),337+5*sin(water_time*4))
	for i in 4:
		var offset := Vector2((-40 if i<2 else 19)*facing,(-1 if i%2 else 1)*(39 if i<2 else 61))
		offset.y += sin(water_time*5+i)*6
		swimmer(g,p+offset,facing,0.78 if i<2 else 0.59,false,water_time*10+i)
	swimmer(g,p,facing,1.18,true,water_time*9)
	if splash_age<0.65:
		for i in 16:
			var d := Vector2.RIGHT.rotated(i*TAU/16)
			var point := splash+d*(12+splash_age*92)
			g.draw_circle(point,4-splash_age*5,Color("fff6c7"))
	var prompt := "金色的鱼进网了，按 E 收网！" if ready else "等金色的鱼进网，网边亮起再收"
	if distance<PERFECT: prompt = "正中网心，按 E 完美收网！"
	if not ready and ((misses and water_time-missed_at<1.5) or (not misses and caught and time<1.4)): prompt = feedback
	g.txt(248,501,prompt,24,tint)
	if combo: g.txt(801,500,"完美收网  %d 连击"%combo,22,g.GOLD)
	g.txt(248,548,"A / D  或左右键移网",20)
	g.txt(559,548,"E  收网",21,g.GOLD)
	g.txt(855,548,"Esc  退出本局" if practice else "Esc  暂离",20)
