extends "res://tests/walkthrough.gd"

const Speech=preload("res://speech.gd")
const Lines=preload("res://dialogues.gd")
const Progress=preload("res://progress.gd")

func check_lines(rows,expected):
	assert(rows is Array and rows.size()==expected)
	for pair in rows:
		assert(pair is Array and pair.size()==2)
		for field in pair:
			assert(field is String and not field.strip_edges().is_empty())

func check_net(g,game):
	g.act(KEY_RIGHT)
	assert(game.score==10)
	g.act(KEY_Z)
	assert(game.path==[0] and game.score==0)
	var moves={"R":KEY_RIGHT,"L":KEY_LEFT,"U":KEY_UP,"D":KEY_DOWN}
	for route in ["RRRRDDLLLULDDRRRR","RRRRDDLLULLDDRRRR","RRRRDLLLLDDRRRURD"]:
		for step in route: g.act(moves[step])
		assert(game.finished and game.score==170 and game.path.back()==19)
		g.act(KEY_R)
		assert(not game.finished and game.path==[0] and game.score==0)

func check_basket(g,game):
	for frame in 1500:
		if game.finished: break
		if not game.drops.is_empty():
			var lane=int(game.drops[0].x)
			if lane!=game.basket: g.act(KEY_LEFT if lane<game.basket else KEY_RIGHT)
		g._physics_process(1.0/60)
	assert(game.finished and game.caught==16 and game.score==290)
	g.act(KEY_R)
	assert(not game.finished and game.caught==0 and game.score==0 and game.basket==2)
	for frame in 140: g._physics_process(1.0/60)
	assert(game.launched>0 and game.caught==0 and game.combo==0)

func test():
	assert(Lines.LINES.size()==40)
	for n in range(1,43):
		if n not in [3,4]: check_lines(Lines.LINES[n],3)
	check_lines(Speech.LAKE,6)
	check_lines(Speech.BREAKFAST,6)
	var path="user://voice-games-%d-%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
	var g=load("res://campaign.tscn").instantiate()
	g.progress=Progress.new(path)
	for n in [1,10]:
		g.progress.mark("note_%02d"%n)
		g.progress.mark("side_%02d"%n)
	var initial=g.progress._done.duplicate()
	root.add_child(g)
	g.set_process_unhandled_key_input(false)
	g.act(KEY_P)
	assert(g.practice)
	g.act(KEY_E)
	g.act(KEY_E)
	assert(g.arcade.playing.misses==1 and g.arcade.score==-10)
	press(KEY_D,true)
	g._physics_process(0.1)
	press(KEY_D,false)
	assert(g.arcade.playing.centers[0]>440)
	g.act(KEY_R)
	for i in 3:
		var fish=g.arcade.playing
		for frame in 360:
			g._physics_process(1.0/60)
			if absf(fish.centers[i]-fish.fish_x())<fish.PERFECT: break
		g.act(KEY_E)
	assert(g.arcade.finished and g.arcade.score==450 and g.arcade.playing.combo==3)
	initial["badge_fish"]=true
	assert(g.progress._done==initial and Progress.new(path)._done==initial)
	g.act(KEY_R)
	assert(g.arcade.best[0]==450 and g.arcade.playing.caught==0)
	g.act(KEY_ESCAPE)
	g.act(KEY_ESCAPE)
	assert(not g.practice and g.mode=="home" and g.progress._done==initial)
	g.begin(2)
	g.mode="recap"
	press(KEY_D,true)
	g._physics_process(2.0)
	press(KEY_D,false)
	assert(g.station==3 and g.mode=="lake" and g.speech.line==Speech.LAKE[0])
	g.act(KEY_L)
	assert(g.stage==0 and g.progress._done==initial)
	for n in [3,4]:
		g.begin(n)
		g.speech.sync(g)
		var stage=0 if n==3 else 3
		assert(g.speech.line==Speech.LAKE[stage])
		g.speech.tick(g,30.0)
		assert(g.speech.remaining<=0)
		g.act(KEY_L)
		g.act(KEY_L)
		assert(g.speech.remaining>0 and g.speech.line==Speech.LAKE[stage])
		assert(g.stage==stage and g.dialog and g.total==0 and g.progress._done==initial)
	g.act(KEY_Y)
	assert(not g.speech.enabled)
	g.act(KEY_Y)
	g.act(KEY_M)
	assert(g.speech.line.is_empty())
	g.act(KEY_M)
	assert(g.speech.line==Speech.LAKE[3])
	for n in [1,10]:
		g.begin(n)
		g.act(KEY_E)
		var a=g.activity
		g.act(KEY_F)
		assert(not a.side.active)
		if n==1:
			walk(a,KEY_RIGHT,71)
			walk(a,KEY_UP,12)
			walk(a,KEY_RIGHT,62)
		else: walk(a,KEY_RIGHT,72)
		assert(a.side.can_play(a))
		g.act(KEY_F)
		assert(a.side.active and a.side.game!=null)
		g.act(KEY_ESCAPE)
		assert(not a.side.active and a.side.game==null and not g.pause)
		g.act(KEY_F)
		var game=a.side.game
		g._physics_process(0.1)
		var elapsed=game.clock
		g.act(KEY_M)
		assert(g.journey.active)
		g._physics_process(1.0)
		assert(game.clock==elapsed)
		g.act(KEY_M)
		assert(not g.journey.active and a.side.game==game)
		if n==1: check_net(g,game)
		else: check_basket(g,game)
		g.act(KEY_ESCAPE)
		assert(not a.side.active and not g.pause and a.cleared.is_empty())
		assert(g.total==0 and g.progress._done==initial and Progress.new(path)._done==initial)
	# Release scene audio before Linux tears down its audio server.
	g.set_physics_process(false)
	g.effects.stop()
	g.effects.sync_scene(false,false,false,false)
	g.queue_free()
	await process_frame
	await create_timer(0.35).timeout
	assert(not is_instance_valid(g))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("PASS 42 stations, subtitle replay, net routes, basket combo, pause and retry")
	quit()
