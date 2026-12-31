extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var g=load("res://lake.tscn").instantiate()
	root.add_child(g)
	g.act(KEY_G)
	var a=g.atlas
	for i in 16:
		assert(a.active and a.places.has(a.step[0]))
		await RenderingServer.frame_post_draw
		if i==0: root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../design/atlas.png"))
		g.act(KEY_RIGHT)
	g.act(KEY_UP)
	g.act(KEY_UP)
	g.act(KEY_UP)
	await RenderingServer.frame_post_draw
	g.act(KEY_E)
	assert(g.journey.active and g.journey.cursor==2)
	g.act(KEY_M)
	g.act(KEY_B)
	g.act(KEY_G)
	g.act(KEY_ESCAPE)
	assert(g.reading and g.dialog)
	g.act(KEY_B)
	g.dialog=false
	g.stage=2
	g.fish.active=true
	g.act(KEY_G)
	var start=g.fish.time
	await physics_frame
	await physics_frame
	assert(g.fish.time==start)
	g.act(KEY_ESCAPE)
	assert(g.fish.active and g.stage==2)
	print("PASS atlas")
	quit()
