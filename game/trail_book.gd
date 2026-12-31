extends RefCounted

const Growth = preload("growth.gd")
const Story = preload("trail_story.gd")
const Scene = preload("trail_scene.gd")
const Arcade = preload("arcade.gd")
const GOLD = Color("ffda82")
const MINT = Color("92efcf")
const LIGHT = Color("c4d7db")
const INK = Color("102a34")
const ABILITIES = ["按住 Shift 奔跑", "远距调查", "按 C 召唤同伴", "金色足迹"]
const THRESHOLDS = [2, 6, 12, 16]

static func draw(g, index: int):
	var xp := Growth.xp(g.progress)
	var level := Growth.level(g.progress)
	g.draw_rect(Rect2(0,0,1280,720),Color("061d27ec"))
	g.txt(58,78,"寻访成长册",42,GOLD)
	g.txt(308,74,"四福音回望   /   按数字键 1–4 直达",23)
	g.txt(1010,74,"Tab  或  Esc  返回",23,GOLD)
	for i in Growth.STATIONS.size():
		_place(g,i,index == i)
	g.card(722,114,496,476)
	g.txt(752,163,"寻访等级  %d" % level,29,GOLD)
	g.txt(1056,163,"%d  XP" % xp,28)
	g.draw_rect(Rect2(752,185,432,8),Color("46636c"))
	g.draw_rect(Rect2(752,185,432*minf(1.0,xp/16.0),8),MINT)
	for i in ABILITIES.size():
		var y := 238+i*43
		var active := level >= i+2
		_check(g,765,y-8,active)
		g.txt(790,y,"%d 级    %s" % [i+2,ABILITIES[i]],22,MINT if active else LIGHT)
		g.txt(1096,y,"已开启" if active else "%d XP" % THRESHOLDS[i],21,MINT if active else LIGHT)
	g.draw_line(Vector2(752,391),Vector2(1184,391),Color("46636c"),2)
	var badges := 0
	for i in Growth.BADGES.size():
		var earned: bool = g.progress.has("badge_"+Growth.BADGES[i])
		badges += int(earned)
		var x := 765 + i%3*150
		var y := 475 + floori(i/3.0)*41
		_check(g,x,y-8,earned)
		g.txt(x+20,y,Arcade.NAMES[i],21,GOLD if earned else LIGHT)
	g.txt(752,432,"挑战徽章    %d / %d" % [badges,Growth.BADGES.size()],25,GOLD)
	g.txt(60,638,"靠近物件按 E 调查，找到两件后按 F 与同伴交谈，答对问题开启回望。",23)
	g.txt(60,679,"首次调查 +1 XP      开启回望 +2 XP      每枚挑战徽章 +1 XP",21,GOLD)

static func _place(g,i: int,current: bool):
	var y := 114+i*122
	var place = Story.PLACES[i]
	var mask := Growth.found(g.progress,i)
	var solved := Growth.solved(g.progress,i)
	g.card(58,y,636,110)
	if current:
		g.draw_rect(Rect2(58,y+14,5,82),GOLD)
	g.draw_texture_rect(Scene.VIEWS[i],Rect2(76,y+14,146,82),false)
	g.draw_rect(Rect2(76,y+14,36,35),GOLD if current else INK)
	g.txt(87,y+40,str(i+1),22,INK if current else Color.WHITE)
	g.txt(241,y+43,Growth.STATIONS[i]+"   "+place.title,25,GOLD if current else Color.WHITE)
	g.txt(462,y+43,place.name,21,LIGHT)
	if current:
		g.txt(581,y+43,"在这里",21,GOLD)
	for j in 2:
		var x := 254+j*139
		var found := (mask & (1 << j)) != 0
		_check(g,x,y+73,found)
		g.txt(x+21,y+81,place.items[j],21,MINT if found else LIGHT)
	var status := "回望已开启" if solved else ("找同伴答题" if mask == 3 else "等待调查")
	g.txt(544,y+81,status,21,MINT if solved else GOLD if mask == 3 else LIGHT)

static func _check(g,x,y,done):
	var p := Vector2(x,y)
	g.draw_circle(p,11,MINT if done else LIGHT,done,-1 if done else 2,true)
	if done:
		g.draw_polyline(PackedVector2Array([p+Vector2(-6,0),p+Vector2(-2,4),p+Vector2(6,-5)]),INK,3,true)
