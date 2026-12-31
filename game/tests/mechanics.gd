extends SceneTree
const Adventure=preload("res://adventure.gd")
func _initialize():
	for mode in Adventure.TIPS:
		var a=Adventure.new(5,["town",mode,"",["A","B","C"],["A","B","C"],""])
		a.key(KEY_E)
		assert(a.cleared.is_empty())
		if mode in ["memory","order"]:
			a.pos=a.points[2]
			a.key(KEY_E)
			assert(a.cleared.is_empty())
		if mode=="stealth":
			a.pos=a.patrol(0)
			a.tick(null,0)
			assert(a.pos==a.home)
		if mode=="timing":
			a.pos=a.points[0]
			a.time=0.55
			a.key(KEY_E)
			assert(a.cleared.is_empty())
		if mode=="rescue":
			a.pos=a.points[1]
			a.key(KEY_E)
			a.key(KEY_E)
			assert(a.carrying==1 and a.cleared.is_empty())
			a.pos=Vector2(640,502)
			a.key(KEY_E)
			assert(a.carrying==1)
			a.pos=Vector2(386,420)
			a.key(KEY_E)
			assert(a.carrying==-1 and a.cleared==[1])
	print("PASS mechanics")
	quit()
