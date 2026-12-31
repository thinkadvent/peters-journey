extends RefCounted
# These short tableaux separate narrated events from the activity that follows.
const PROLOGUES={
	5:["house","迦百农 · 西门家里","耶稣拉着西门岳母的手扶她起来。热退了，她就服侍他们。","到了傍晚，来访者聚在门前。现在去接待他们。"],
	23:["olives","橄榄山 · 遥望圣殿","彼得、雅各、约翰和安得烈私下询问耶稣，所说的事何时发生。","耶稣提醒他们警醒。接下来，走进他讲的守门比喻。"],
	25:["house","晚餐时 · 耶稣为门徒洗脚","耶稣束巾、倒水，为门徒洗脚。彼得先推辞，听完耶稣的话，又想连手和头都洗。","练习 · 现在换你照着耶稣的榜样，取巾、舀水，预备服侍同伴。"],
	34:["tomb","受难之后 · 可 15:24、37、42–47 至 16:1–7","耶稣被钉在十字架上，死后被安葬。安息日过后，三位妇女清早带着香膏来到墓地。","这一次，你将跟随妇女的脚步。彼得当时不在墓前。"]
}
const NOTES={
	1:[Vector2(744,220),"岸边的网","太 4:18   彼得和安得烈是兄弟。留意他们原来靠什么生活。"],
	10:[Vector2(363,447),"数一数篮子","约 6:12–13   收起的零碎装满十二个篮子。想想为什么要收拾剩下的饼。"],
	16:[Vector2(370,399),"远望群山","太 17:1   记载只说一座高山，没有给出山名。山景是美术想象。"],
	19:[Vector2(331,377),"留意灯火","路 12:35–40   灯还亮着，仆人随时准备给主人开门。"],
	29:[Vector2(297,384),"树下守望","可 14:37–38   耶稣回到门徒身边，提醒他们警醒祷告。留心他怎样称呼彼得。"],
	33:[Vector2(882,374),"回想晚餐","路 22:31–34   彼得曾说愿意同去下监。那一晚，耶稣也说已为他祈求。"],
	42:[Vector2(901,420),"回望湖岸","太 28:16   十一人来到加利利。数一数同行者，记得也算上彼得。"]
}
static func count(progress):
	var n=0
	for id in NOTES:
		if progress.has("note_%02d"%id): n+=1
	return n

static func draw(g,a):
	var n=a.station
	var scene=PROLOGUES[n]
	g.card(28,21,880,63)
	g.txt(52,62,scene[1],25,g.GOLD)
	var cast=preload("market.gd").new()
	if n==34:
		cast.actor(g,a,cast.PEOPLE,0,Vector2(478,275),104,true)
		cast.actor(g,a,cast.PEOPLE,0,Vector2(754,270),104)
		preload("garments.gd").ointment(g,a.screen(Vector2(754,270))+Vector2(-19,-39))
		cast.actor(g,a,cast.PEOPLE,0,Vector2(566,302),104)
	else:
		var anchor=Vector2(615,335) if n==25 else Vector2(712,343)
		cast.actor(g,a,cast.FRIENDS,0,anchor,108)
		if n==23:
			for i in 3: cast.actor(g,a,cast.FRIENDS,i+1,Vector2(432+i*88,389+sin(i*2)*28),103,true)
		elif n==5:
			cast.actor(g,a,cast.PEOPLE,0,Vector2(636,354),103,true)
		else:
			g.draw_set_transform(a.screen(anchor))
			preload("garments.gd").towel(g,0)
			g.draw_set_transform(Vector2.ZERO)
			cast.actor(g,a,cast.FRIENDS,3,Vector2(788,394),103)
			a.staging.furniture.draw(g,a)
		var hero=a.screen(Vector2(650,422) if n==23 else (Vector2(553,397) if n==25 else Vector2(604,410)))
		g.draw_texture_rect(g.HERO,Rect2(hero-Vector2(49,106),Vector2(98,108)),false)
	g.card(30,544,1220,156)
	g.txt(55,591,scene[2],21)
	g.txt(55,633,scene[3],20,g.GOLD)
	g.txt(55,676,"E    继续",18,a.CYAN)
