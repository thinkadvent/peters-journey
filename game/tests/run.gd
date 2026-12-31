extends SceneTree
var g
func _initialize():
	call_deferred("check")
func snap(id):
	if DisplayServer.get_name()=="headless": return
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../design/"+id+".png"))
func go(p):
	for i in 450:
		if g.pos.distance_to(p)<2: return
		g.move_player(g.pos.direction_to(p)*minf(4,g.pos.distance_to(p)))
	assert(false,"blocked")
func check():
	for answer in [KEY_1,KEY_2]:
		g=load("res://lake.tscn").instantiate()
		var temporary="user://test-run-%d.cfg"%Time.get_ticks_usec()
		g.progress=preload("res://progress.gd").new(temporary)
		root.add_child(g)
		current_scene=g
		await process_frame
		assert(g.verses.size() in [0,11])
		if answer==KEY_1: await snap("intro")
		g.act(KEY_B)
		g.act(KEY_RIGHT)
		if answer==KEY_1 and g.verses.is_empty(): await snap("study")
		g.act(KEY_B)
		g.act(KEY_E)
		g.act(KEY_E)
		assert(g.stage==0)
		if answer==KEY_1: await snap("map")
		go(g.POINTS[0])
		g.act(KEY_E)
		g.act(KEY_E)
		go(Vector2(843,327))
		go(g.POINTS[1])
		g.move_player(Vector2(0,-90))
		assert(g.pos.y==303)
		g.act(KEY_E)
		g.act(answer)
		go(g.POINTS[2])
		g.act(KEY_E)
		g.act(KEY_E)
		assert(g.fish.caught==0)
		if answer==KEY_1: await snap("fishing")
		for i in 3:
			for tick in 300:
				g.fish.time+=0.02
				if abs(g.fish.fish_x()-g.fish.centers[i])<60: break
			g.act(KEY_E)
		assert(g.stage==3)
		g.act(KEY_M)
		for i in 7:
			if i==6: await snap("journey")
			g.act(KEY_DOWN)
		assert(g.journey.cursor==0)
		g.act(KEY_M)
		for j in [3,4]:
			g.act(KEY_E)
			if j==4: go(Vector2(850,327))
			go(g.POINTS[j])
			g.act(KEY_E)
		assert(g.stage==5 and g.dialog)
		g.act(KEY_2)
		assert(g.review==2)
		g.act(KEY_1)
		assert(g.review==1)
		assert(g.progress.has("03") and g.progress.has("04"))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
		g.act(KEY_R)
		await scene_changed
		assert(current_scene.stage==0)
		current_scene.free()
	print("PASS both routes")
	quit()
