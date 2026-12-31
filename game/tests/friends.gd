extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var game=load("res://lake.tscn").instantiate()
	var path="user://test-friends-%d.cfg"%Time.get_ticks_usec()
	game.progress=preload("res://progress.gd").new(path)
	root.add_child(game)
	game.act(KEY_E)
	var f=game.friends
	for i in 4:
		game.stage=[1,0,3,3][i]
		f.tick(game,4)
		game.pos=f.spots[i]+Vector2(68 if i==2 else -75,0)
		f.tick(game,0)
		game.act(KEY_F)
		assert(f.selected==i and game.progress.has("npc_"+f.IDS[i]))
		assert(f.DATA[f.IDS[i]].lines.size()==6)
		if i==0 and DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../design/friends.png"))
		game.act(KEY_G)
		game.act(KEY_G)
		assert(f.selected==i and not game.atlas.active)
		game.act(KEY_E)
		assert(f.selected==-1 and game.stage==[1,0,3,3][i])
	game.act(KEY_N)
	game.act(KEY_LEFT)
	assert(f.selected==3)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../design/people.png"))
	game.act(KEY_ESCAPE)
	assert(preload("res://progress.gd").new(path).has("npc_john"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("PASS friends")
	quit()
