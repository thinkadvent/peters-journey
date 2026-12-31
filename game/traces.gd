extends RefCounted
# Each pair can be investigated in either order, independently of the main story.
const PAIRS={
	6:["城门与小径","可 1:35–38","城里的人都在寻找耶稣。","耶稣天未亮就去僻静处祷告。"],
	12:["人群与门徒","约 6:66–69","许多门徒离开了。","耶稣转向十二人。他会问他们什么？"],
	18:["账本与同伴","太 18:23–35","仆人欠主人一万他连得。","同伴欠仆人一百银币。"],
	20:["旧网与安得烈","可 1:16–18","彼得曾靠这片湖打鱼。","彼得与安得烈一同舍下渔网。"],
	25:["水盆与同伴","约 13:4–15","耶稣束上毛巾，把水倒在盆里。","他给门徒洗脚，教他们彼此服侍。"],
	32:["炭火与右边的人","路 22:54–60","彼得坐在众人中间烤火。","有人指出彼得也是加利利人。"],
	38:["同伴与船头","约 21:7–8","耶稣所爱的门徒先认出了主。","船离岸约有二百肘。彼得会等船靠岸吗？"]
}
static func count(p):
	var total=0
	for n in PAIRS:
		if p.has("trace_%02d_1"%n) and p.has("trace_%02d_2"%n): total+=1
	return total

static func nearby(a):
	if not a.station in PAIRS or a.cleared.size()>=3: return 0
	var fallback=0
	for bit in [1,2]:
		var index=0 if bit==1 else (1 if a.station in [6,12,20] else 2)
		var anchor=a.points[index]
		if a.station==32: anchor=Vector2(493,323) if bit==1 else a.staging.bystanders[2]
		if a.pos.distance_to(anchor)>81: continue
		if not (a.traces & bit): return bit
		fallback=bit
	return fallback

static func inspect(a):
	var pair=PAIRS[a.station]
	var bit=nearby(a)
	if bit==0:
		a.warn("寻迹   ·   "+pair[0]+"，靠近其中一处按 F")
		return
	var last=a.traces
	a.traces|=bit
	var reward="   ·   行动经验 +1" if a.traces==3 and last!=3 else ""
	a.feedback="寻迹   "+pair[1]+"    "+(pair[2]+pair[3] if a.traces==3 else pair[bit+1]+"    再找"+pair[0].split("与")[1 if bit==1 else 0]+"。")+reward
