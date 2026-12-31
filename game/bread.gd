extends RefCounted

# Optional exercise for station 10. Values belong only to the puzzle.
const ROWS = [
	[1,2,1,1,1,2,1],
	[1,1,1,2,1,1,2],
	[2,1,1,2,1,1,1],
]
const MINT = Color("92efcf")
const DIM = Color("517484")
var finished := false
var score := 0
var message := ""
var layout := 0
var cursor := 1
var cuts: Array[int] = []
var errors := 0
var clock := 0.0

func tick(dt):
	clock += dt

func total(start:int, end:int) -> int:
	var points := 0
	for i in range(start,end):
		points += ROWS[layout][i]
	return points

func key(k):
	if finished: return
	if k in [KEY_LEFT,KEY_A]:
		cursor = (cursor+4)%6+1
	elif k in [KEY_RIGHT,KEY_D]:
		cursor = cursor%6+1
	elif k == KEY_C:
		layout = (layout+1)%ROWS.size()
		cursor = 1
		cuts.clear()
		errors = 0
		message = ""
	elif k in [KEY_E,KEY_ENTER,KEY_SPACE]:
		if cursor in cuts:
			cuts.erase(cursor)
			message = "已取下分隔条，可以重新放置。"
		elif cuts.size() == 2:
			message = "两根都用上了。移到已有的分隔条，按 E 取下。"
		else:
			cuts.append(cursor)
			cuts.sort()
			if cuts.size() == 1:
				message = "还剩一根。看看哪组需要再分？"
			elif total(0,cuts[0]) == 3 and total(cuts[0],cuts[1]) == 3:
				finished = true
				score = maxi(10,100-10*errors)
				message = "谜题解开了！三组各得 3 点。"
			else:
				errors += 1
				message = "组内点数不等。把分隔条往点数多的一侧挪。"

func food(g,p:Vector2,fish:bool):
	g.draw_set_transform(p,0,Vector2(1,0.55))
	g.draw_circle(Vector2(0,10),47,Color("081e2a"))
	if fish:
		g.draw_colored_polygon(PackedVector2Array([Vector2(18,0),Vector2(49,-38),Vector2(49,38)]),Color("63b5bc"))
		g.draw_circle(Vector2(-9,0),38,Color("8ed3d3"))
		g.draw_arc(Vector2(-9,0),33,0.4,2.7,20,Color("d2f1dc"),7,true)
	else:
		g.draw_circle(Vector2.ZERO,46,Color("b96938"))
		g.draw_circle(Vector2(0,-6),43,Color("f2b359"))
	g.draw_set_transform(Vector2.ZERO)
	if fish:
		g.draw_circle(p+Vector2(-30,-4),4,Color("062532"))
		g.draw_arc(p+Vector2(-27,0),13,-1,1,12,Color("418798"),3,true)
	else:
		for dx in [-18,0,18]:
			g.draw_line(p+Vector2(dx-5,4),p+Vector2(dx+5,-12),Color("ffdf91"),6,true)

func draw(g):
	g.draw_set_transform(Vector2.ZERO)
	g.draw_rect(Rect2(0,0,1280,720),Color("092433"))
	g.card(58,48,1164,624)
	g.txt(102,114,"分饼解谜",34,g.GOLD)
	g.txt(280,112,"第 10 站   ·   玩法演绎",20,MINT)
	g.txt(956,112,"Esc  返回      R  重试",21,g.GOLD)
	g.txt(102,177,"放两根分隔条，把五饼二鱼分成三组，每组正好 3 点。",25)
	g.txt(1010,177,"第 %d / 3 题"%(layout+1),20,MINT)
	g.txt(102,223,"饼  1 点      鱼  2 点",21,g.GOLD)
	g.txt(699,223,"当前 %d 分   ·   分错扣 10 分   ·   最低 10 分"%maxi(10,100-errors*10),19)
	var start := 0
	for i in 7:
		if i+1 in cuts or i == 6:
			var points := total(start,i+1)
			var tint := MINT if points == 3 else Color("f4c392")
			var left := 119+150*start
			var width := 150*(i+1-start)-8
			g.draw_rect(Rect2(left,280,width,189),Color("1d464b") if points==3 else Color("133744"))
			g.draw_line(Vector2(left,472),Vector2(left+width,472),tint,3)
			g.txt(left+width*0.5-27,511,"%d 点"%points,22,tint)
			start = i+1
	for i in 7:
		var x := 190+i*150
		var fish:bool = ROWS[layout][i] == 2
		food(g,Vector2(x,352),fish)
		g.txt(x-21,428,"鱼 2" if fish else "饼 1",20,MINT if fish else g.GOLD)
		if i == 0: continue
		var gap := x-75
		var placed := i in cuts
		var tint:Color = g.GOLD if i == cursor else (MINT if placed else DIM)
		if placed:
			g.draw_rect(Rect2(gap-5,278,10,193),tint)
		else:
			g.draw_dashed_line(Vector2(gap,284),Vector2(gap,466),tint,3,8)
		if i == cursor:
			var h := 269+4*sin(clock*4)
			g.draw_colored_polygon(PackedVector2Array([Vector2(gap,h),Vector2(gap-12,h-15),Vector2(gap+12,h-15)]),tint)
	if finished: return
	g.txt(118,571,message if message != "" else "金色箭头指向当前间隙。先从左边数到 3 点。",22,MINT)
	g.txt(118,629,"← →  移动      E  放下或取回分隔条      C  换题重新计分",22,g.GOLD)
	g.txt(953,629,"已放   %d / 2 根"%cuts.size(),21)
