extends "res://tests/walkthrough.gd"

const Progress=preload("res://progress.gd")
const Growth=preload("res://growth.gd")
const Scene=preload("res://trail_scene.gd")
const IDS=["01","10","25","39"]
const ANSWERS=[KEY_1,KEY_2,KEY_2,KEY_1]
const DT=1.0/60

func campaign(path):
	var g=load("res://campaign.tscn").instantiate()
	g.progress=Progress.new(path)
	root.add_child(g)
	g.set_process_unhandled_key_input(false)
	g.set_physics_process(false)
	return g

func snap(g,id):
	if DisplayServer.get_name()=="headless": return true
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	var dest=ProjectSettings.globalize_path("res://../design/trail-"+id+".png")
	return root.get_texture().get_image().save_png(dest)==OK

func approach(g,dest):
	var t=g.trail
	for axis in [1,0]:
		var code=[KEY_A,KEY_W][axis] if dest[axis]<t.pos[axis] else [KEY_D,KEY_S][axis]
		press(code,true)
		for frame in 320:
			if absf(dest[axis]-t.pos[axis])<=4: break
			g._physics_process(DT)
		press(code,false)
	return t.pos.distance_to(dest)<8

func approach_item(g,point):
	return approach(g,Vector2(point.x,549)) and approach(g,point+Vector2(0,54))

func cross(g,key):
	if not approach(g,Vector2(g.trail.pos.x,549)): return false
	var start=g.trail.index
	press(key,true)
	for frame in 400:
		g._physics_process(DT)
		if g.trail.index!=start: break
	press(key,false)
	return g.trail.index==posmod(start+(1 if key==KEY_D else -1),4)

func visit(g,i,path):
	var id=IDS[i]
	g.act(KEY_1+i)
	var t=g.trail
	assert(t.index==i and t.mask==0 and t.panel=="")
	g.act(KEY_E)
	assert(t.mask==0 and t.panel=="")
	var distance=t.npc.distance_to(t.pos)
	for frame in 90: g._physics_process(DT)
	assert(t.npc.distance_to(t.pos)<distance and t.npc.distance_to(t.pos)<=155)
	g.act(KEY_F)
	assert(t.panel=="talk")
	g.act(KEY_ESCAPE)
	assert(g.trail==t and t.panel=="")
	assert(await snap(g,id+"-start"))
	var expected=g.progress._done.duplicate()
	var mask=0
	for slot in ([0,1] if i%2==0 else [1,0]):
		var point=Scene.POINTS[i][slot]
		assert(approach_item(g,point))
		g.act(KEY_E)
		mask|=1<<slot
		expected["trail_%s_%d"%[id,slot]]=true
		assert(t.index==i and t.mask==mask and t.panel=="note" and t.earned)
		assert(g.progress._done==expected and Progress.new(path)._done==expected)
		g.act(KEY_E)
		assert(t.panel=="note")
		g._physics_process(0.3)
		assert(await snap(g,id+"-note%d"%slot))
		g.act(KEY_E)
		assert(t.panel=="")
		if mask!=3:
			g.act(KEY_E)
			assert(t.panel=="note" and not t.earned and t.mask==mask and g.progress._done==expected)
			g.act(KEY_ESCAPE)
			g.act(KEY_1+(i+1)%4)
			assert(g.trail.index==(i+1)%4 and g.trail.mask==(3 if i==3 else 0))
			g.act(KEY_1+i)
			t=g.trail
			assert(t.index==i and t.mask==mask)
			assert(approach_item(g,point))
	for frame in 240: g._physics_process(DT)
	assert(t.npc.distance_to(t.pos)<=155)
	g.act(KEY_F)
	assert(t.panel=="quiz")
	g.act(KEY_2 if ANSWERS[i]==KEY_1 else KEY_1)
	assert(t.panel=="quiz" and t.wrong and t.index==i and t.mask==3)
	assert(g.progress._done==expected and Progress.new(path)._done==expected)
	assert(await snap(g,id+"-wrong"))
	g.act(ANSWERS[i])
	expected["trail_%s_solved"%id]=true
	assert(t.panel=="secret" and t.earned and t.index==i)
	assert(g.progress._done==expected and Progress.new(path)._done==expected)
	assert(Growth.xp(g.progress)==4*(i+1))
	assert(await snap(g,id+"-secret"))
	g._physics_process(0.3)
	g.act(KEY_E)
	assert(t.panel=="")
	if i in [0,1]:
		var before=t.pos
		g.act(KEY_P)
		assert(g.practice and g.arcade.selected==(0 if i==0 else 6))
		g._physics_process(DT)
		g.act(KEY_ESCAPE)
		assert(not g.practice and g.trail==t and t.panel=="" and t.pos==before)
	assert(cross(g,KEY_D) and cross(g,KEY_A))
	assert(g.trail.index==i and g.trail.mask==3)
	assert(g.progress._done==expected)
	print("trail ",id," round trip, XP ",Growth.xp(g.progress))
	return true

func test():
	var path="user://trail-%d-%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
	var g=campaign(path)
	g.act(KEY_T)
	assert(g.trail!=null and g.trail.index==0)
	for i in 4:
		if await visit(g,i,path)!=true:
			quit(1)
			return
	g.act(KEY_ESCAPE)
	assert(g.trail==null and g.mode=="home")
	var saved=g.progress._done.duplicate()
	g.act(KEY_T)
	g.act(KEY_R)
	assert(g.trail.index==0)
	assert(approach(g,Scene.POINTS[0][0]+Vector2(0,54)))
	g.act(KEY_R)
	assert(g.trail.index==3 and g.trail.near_item()==1)
	g.act(KEY_R)
	assert(g.trail.index==0 and g.trail.near_item()==0)
	assert(saved==g.progress._done)
	g.act(KEY_ESCAPE)
	g.free()
	g=campaign(path)
	g.act(KEY_T)
	for i in 4:
		g.act(KEY_1+i)
		assert(g.trail.index==i and g.trail.mask==3 and g.trail.level==5)
		assert(Growth.solved(g.progress,i))
	g.act(KEY_TAB)
	assert(g.trail.panel=="book")
	var start=g.trail.pos
	press(KEY_A,true)
	g._physics_process(0.5)
	press(KEY_A,false)
	assert(g.trail.pos==start)
	assert(await snap(g,"book"))
	g.act(KEY_TAB)
	assert(g.trail.panel=="")
	for frame in 90: g._physics_process(DT)
	g.act(KEY_F)
	assert(g.trail.panel=="secret" and not g.trail.earned)
	g.act(KEY_ESCAPE)
	assert(g.trail.panel=="")
	g.act(KEY_ESCAPE)
	assert(g.trail==null and g.mode=="home")
	assert(g.progress._done==saved and Progress.new(path)._done==saved and Growth.xp(g.progress)==16)
	await release_campaign(g)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("PASS trail 01 10 25 39 keyboard walks, quiz, exits and reload")
	quit()
