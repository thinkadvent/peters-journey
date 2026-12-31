extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var g=load("res://lake.tscn").instantiate()
	root.add_child(g)
	g.act(KEY_E)
	var f=g.friends
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../design/village.png"))
	for stage in 6:
		g.stage=stage
		g.dialog=stage==5
		f.tick(g,5)
		assert(f.CAST[stage].size()<=2)
		for i in 4:
			g.pos=f.spots[i]
			f.tick(g,0)
			assert((f.nearest==i)==(i in f.CAST[stage]))
	print("PASS shore")
	quit()
