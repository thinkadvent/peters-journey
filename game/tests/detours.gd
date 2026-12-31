extends "res://tests/walkthrough.gd"
const Side=preload("res://detour.gd")
func capture(name):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../design/"+name+".png"))

func test():
	var g=load("res://campaign.tscn").instantiate()
	var path="user://detour-%d.json"%Time.get_ticks_usec()
	g.progress=preload("res://progress.gd").new(path)
	root.add_child(g)
	g.set_process_unhandled_key_input(false)
	g.begin(1)
	g.act(KEY_E)
	var shore=g.activity
	for point in shore.points:
		shore.pos=point
		g.act(KEY_E)
	shore.pos=shore.note[0]
	g.act(KEY_F)
	g.act(KEY_E)
	assert(shore.noted and shore.cleared.size()==3 and not shore.done and g.total==0)
	g.begin(19)
	g.act(KEY_E)
	var room=g.activity
	assert(room.screen(Vector2(414,300)).y-150>85)
	await capture("lamp-before")
	walk(room,KEY_LEFT,15)
	walk(room,KEY_UP,30)
	confirm(room)
	await capture("lamp-lit")
	walk(room,KEY_RIGHT,105)
	confirm(room)
	walk(room,KEY_LEFT,43)
	walk(room,KEY_DOWN,55)
	assert(room.screen(Vector2(637,568)).y<590 and room.closest()==2)
	await capture("lamp-door")
	for n in Side.PATHS:
		g.begin(n)
		g.act(KEY_E)
		var a=g.activity
		if n==1:
			walk(a,KEY_RIGHT,71)
			walk(a,KEY_UP,40)
		else: a.pos=a.note[0]
		g.act(KEY_F)
		assert(a.noted)
		g.act(KEY_E)
		if n==1:
			walk(a,KEY_DOWN,27)
			walk(a,KEY_RIGHT,68)
		else: a.pos=Side.PATHS[n][0]
		g.act(KEY_F)
		assert(a.side.active)
		g.act(KEY_ESCAPE)
		assert(not a.side.active and not g.pause)
		g.act(KEY_F)
		g.act(KEY_M)
		assert(g.journey.active)
		g.act(KEY_M)
		assert(a.side.active)
		if n==42: await capture("hill-count")
		if n==1:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../design/mending.png"))
			for key in [KEY_RIGHT,KEY_LEFT,KEY_RIGHT,KEY_LEFT,KEY_RIGHT]: g.act(key)
		elif n in [19,29]:
			press(KEY_F,true)
			for i in 100: g._physics_process(1.0/60)
			press(KEY_F,false)
		else:
			g.act(KEY_E)
			assert(a.side.retry and not a.side.solved)
			for i in Side.ANSWERS[n]: g.act(KEY_RIGHT)
			g.act(KEY_E)
		assert(a.side.solved and not a.side.active and a.cleared.is_empty())
		assert(g.progress.has("side_%02d"%n))
		g.act(KEY_E)
		g.begin(n)
		assert(g.activity.side.solved and g.activity.noted)
	assert(Side.count(preload("res://progress.gd").new(path))==7 and g.total==0)
	g.act(KEY_G)
	g.act(KEY_E)
	assert(g.journey.active and g.journey.cursor==41)
	g.act(KEY_M)
	g.begin(11)
	assert(g.activity.window()>0.4)
	# Release scene audio before Linux tears down its audio server.
	g.set_physics_process(false)
	g.effects.stop()
	g.effects.sync_scene(false,false,false,false)
	g.queue_free()
	await process_frame
	await create_timer(0.35).timeout
	assert(not is_instance_valid(g))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("PASS seven detours, retries, keyboard pier, rewards, map return")
	quit()
