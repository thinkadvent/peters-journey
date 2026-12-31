extends RefCounted
# John 21:2, 9–17. Peter and six companions. Layout and gestures are illustrative.
const GROUP=[Vector2(324,317),Vector2(391,256),Vector2(456,215),Vector2(590,206),Vector2(729,243),Vector2(795,307)]
var step=0
var answered=false
var practice=false

func key(a,k):
	if k==KEY_1 and step==2 and answered:
		practice=true
		a.zoom=1.65
		a.staging.furniture=preload("furnishings.gd").new(0)
		a.focus()
		return
	if k not in [KEY_E,KEY_ENTER,KEY_SPACE]: return
	if not answered: answered=true
	elif step<2:
		step+=1
		answered=false
	else: a.done=true

static func group(g,a):
	for i in GROUP.size():
		if i==2: a.staging.draw_at(g,a,"james",GROUP[i])
		elif i==3: a.staging.draw_at(g,a,"john",GROUP[i])
		else: a.staging.disciple(g,a,i,GROUP[i])

func draw(g,a):
	group(g,a)
	a.staging.furniture.draw(g,a)
	var peter=a.screen(Vector2(584,385))
	var jesus=a.screen(Vector2(661,342))
	a.staging.draw_at(g,a,"jesus",Vector2(661,342))
	g.draw_texture_rect(g.HERO,Rect2(peter-Vector2(49,106),Vector2(98,108)),false)
	var speaker=peter if answered else jesus
	g.bubbles.body(peter,106,54)
	g.bubbles.safe.end.y=534+a.margin.y
	g.bubbles.add(speaker,108,"彼得" if answered else "耶稣")
	g.bubbles.paint(g)
	g.draw_set_transform(Vector2(0,-a.margin.y))
	g.card(25,18,788,65)
	g.txt(48,60,"40    三次托付     /     提比哩亚海边    ·    约 21:15–17",22,g.GOLD)
	g.draw_set_transform(Vector2(0,a.margin.y))
	g.card(26,548,1228,154)
	g.txt(54,586,"第 %d 次    ·    "%(step+1)+("彼得的回应与主的托付" if answered else "耶稣的提问")+"    /    经文意译",19,g.GOLD)
	var line=preload("speech.gd").BREAKFAST[step*2+int(answered)]
	var text=line[0]+"   "+line[1]
	if answered: text+="    ·    耶稣   "+preload("dialogues.gd").LINES[40][step][1]
	elif step==2: text+="    ·    听见第三次发问，彼得忧愁起来。"
	g.txt(54,634,text,22)
	g.txt(968,586,"L 重听或重看    Y 语音",17,a.CYAN)
	var action="E   听彼得回应" if not answered else "E   继续听"
	if answered and step==2: action="E   回顾本站             1   进入可选的牧羊练习（游戏演绎）"
	g.txt(54,678,action,19,a.CYAN)
	g.draw_set_transform(Vector2.ZERO)
