extends RefCounted

# 第 11 站的课外练习。正风使船头下沉，负重心压向船尾。
const BOAT = preload("art/boat.png")
const PETER = preload("art/peter.png")
const WIND = [1, -1, 2, -2, -1, 2, -2]
const PERIOD = 3.0
const WARNING = 1.25
const MINT = Color("92efcf")
const CORAL = Color("ff9b7f")
const PIVOT = Vector2(632, 449)
# In source pixels, follow the gunwale, posts and wake. Water moves separately.
const EDGE = [
	Vector2(44,370),Vector2(59,273),Vector2(88,269),Vector2(96,289),
	Vector2(186,253),Vector2(293,225),Vector2(398,218),Vector2(400,207),
	Vector2(420,207),Vector2(421,216),Vector2(647,212),Vector2(793,219),
	Vector2(793,209),Vector2(815,209),Vector2(815,220),Vector2(950,241),
	Vector2(1057,283),Vector2(1176,369),Vector2(1198,343),Vector2(1231,346),
	Vector2(1211,397),Vector2(1182,446),Vector2(1143,524),Vector2(1082,596),
	Vector2(1019,629),Vector2(902,687),Vector2(785,708),Vector2(565,718),
	Vector2(310,704),Vector2(180,681),Vector2(91,645),Vector2(50,563)
]

var finished := false
var score := 0
var message := ""
var weight := 0
var wave := 0
var phase := 0.0
var steady := 0.0
var clears := 0
var results := []
var roll := 0.0
var velocity := 0.0
var stance := 0.0
var last_points := 0
var hull := PackedVector2Array()
var uv := PackedVector2Array()

func _init():
	for point in EDGE:
		hull.append((point - PIVOT) * 0.69)
		uv.append(point / BOAT.get_size())

func key(k):
	if finished: return
	if k in [KEY_LEFT, KEY_A]: weight = maxi(-2, weight - 1)
	if k in [KEY_RIGHT, KEY_D]: weight = mini(2, weight + 1)

func tick(dt):
	# Integrate near the warning and scoring boundaries even on a slow frame.
	while dt > 0.000001 and not finished:
		var step := minf(dt, minf(1.0 / 60.0, PERIOD - phase))
		dt -= step
		phase += step
		stance = move_toward(stance, weight, step * 6.0)
		var force := smoothstep(0.20, WARNING, phase)
		var target := clampf(WIND[wave] * force + stance, -2.0, 2.0)
		velocity += (40.0 * (target - roll) - 9.0 * velocity) * step
		roll += velocity * step
		if phase > WARNING and absf(roll) <= 0.55:
			steady += minf(step, phase - WARNING)
		if phase >= PERIOD - 0.000001:
			last_points = roundi(100.0 * steady / (PERIOD - WARNING))
			results.append(last_points)
			score += last_points
			if last_points >= 60: clears += 1
			wave += 1
			phase = 0.0
			steady = 0.0
			if wave == WIND.size():
				finished = true
				message = ("过关！" if clears >= 5 else "再试一次！") + "稳住了 %d / 7 波浪" % clears

func lake(g, t):
	# Reflect the open water strip at its seams. The horizon stays level.
	for side in [-1, 1]:
		g.draw_set_transform(Vector2(640 + 28*sin(t), -30 + 12*sin(t*2)), 0, Vector2(side,1))
		g.draw_texture_rect_region(BOAT, Rect2(0,0,710,798), Rect2(1242,0,428,939), Color("6185b8"))
	g.draw_set_transform(Vector2.ZERO)
	for i in 34:
		var x := fposmod(i*301 + 142*t, 1430) - 100
		var y := 92.0 + i*141%473 + 7*sin(t*3+i)
		g.draw_line(Vector2(x,y), Vector2(x+22+i%5*13,y-5), Color("bdebf944"), 2, true)

func vessel(g, t):
	var center := Vector2(640 + sin(t*2)*10, 332 + sin(t*4)*9)
	var angle := 0.13 * roll + 0.018 * sin(t*5)
	g.draw_set_transform(center+Vector2(0,12), angle)
	g.draw_colored_polygon(hull, Color("041d36aa"))
	g.draw_set_transform(center, angle)
	g.draw_polygon(hull, PackedColorArray([Color("e6d6cf")]), uv, BOAT)
	# Five footholds stay clear of the stored net, jar and oars.
	for i in range(-2,3):
		var mark := Vector2(i*113, 23)
		g.draw_circle(mark, 13, Color("143444aa"))
		g.draw_circle(mark, 11, MINT if i == weight else Color("ffe0a990"), false, 3)
	var feet := center + Vector2(stance*113,23).rotated(angle)
	g.draw_set_transform(feet, angle, Vector2(1,0.30))
	g.draw_circle(Vector2.ZERO, 43, Color("1c152899"))
	g.draw_set_transform(feet, angle*0.5, Vector2(-1 if stance < 0 else 1,1))
	g.draw_texture_rect(PETER,Rect2(-68,-148,136,150),false)
	g.draw_set_transform(Vector2.ZERO)
	# Surface spray touches the lower rail, never the deck.
	for i in 40:
		var u := (i+0.5)/40.0
		var local := Vector2(642*u-346, 183-235*pow(u-0.42,2))
		var spray := 0.5 + 0.5*sin(i*3.6+t*8)
		var tip := center + local.rotated(angle) + Vector2(0,14*spray)
		g.draw_line(tip, tip+Vector2(5+16*spray,-4).rotated(angle), Color("dffbff99"), 3, true)

func draw(g):
	var t := wave*PERIOD + phase
	lake(g, t)
	vessel(g, t)
	g.card(32,20,1216,74)
	g.txt(61,68,"稳船练习",30,g.GOLD)
	g.txt(220,66,"第 %d / 7 波" % mini(wave+1,7),22)
	g.txt(424,66,("稳住 %d 波  ·  已过关" if clears >= 5 else "稳住 %d 波  ·  5 波过关") % clears,22,MINT)
	g.txt(735,66,"%d 分" % score,23,g.GOLD)
	g.txt(1010,66,"Esc 返回    R 重试",21)
	if finished:
		g.card(395,545,490,110)
		g.txt(450,612,message,29,g.GOLD)
		return
	var offset := -int(WIND[wave]) - weight
	var hint := "守住这格"
	if offset != 0:
		hint = ("← 左移 " if offset < 0 else "→ 右移 ") + "%d 格" % absi(offset)
	var warning := phase < WARNING
	var label := "浪将至" if warning else ("请换位" if offset!=0 else ("船已稳" if absf(roll)<=0.55 else "回稳中"))
	g.card(156,110,244,68)
	g.txt(181,153,("风向  →" if WIND[wave]>0 else "风向  ←")+"  × %d"%absi(WIND[wave]),23)
	g.card(446,110,388,68)
	g.txt(477,153,label,24,g.GOLD if warning else (MINT if absf(roll)<=0.55 else CORAL))
	g.txt(634,153,hint,27,MINT if offset == 0 else g.GOLD)
	if wave > 0 and warning:
		g.card(873,110,220,68)
		g.txt(898,152,"上一波  +%d 分"%last_points,21,MINT if last_points>=60 else CORAL)
	g.card(184,563,912,135)
	g.txt(213,610,"左倾",20)
	g.txt(1020,610,"右倾",20)
	g.draw_rect(Rect2(292,592,696,17),CORAL)
	g.draw_rect(Rect2(552,592,176,17),MINT)
	g.draw_circle(Vector2(640+160*clampf(roll,-2.1,2.1),600),15,Color("102a34"))
	g.draw_circle(Vector2(640+160*clampf(roll,-2.1,2.1),600),10,g.GOLD)
	g.txt(215,655,"← →  每按一次移一格，金点留在绿区得分",21)
	g.txt(757,655,"本波 %d 分  ·  60 分达标" % roundi(100*steady/(PERIOD-WARNING)),21,MINT)
	g.draw_rect(Rect2(214,672,852,5),Color("476275"))
	g.draw_rect(Rect2(214,672,852*phase/PERIOD,5),g.GOLD if warning else MINT)
