extends "res://tests/walkthrough.gd"

const Progress = preload("res://progress.gd")
const STATIONS = [4,11,40,10]
const DT = 1.0/60

func snap(g,id):
	if DisplayServer.get_name()=="headless": return
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	var dest = ProjectSettings.globalize_path("res://../design/seven-"+id+".png")
	assert(root.get_texture().get_image().save_png(dest)==OK)

func row(g):
	g.act(KEY_SPACE)
	g.act(KEY_LEFT)
	g.act(KEY_LEFT)
	g.act(KEY_RIGHT)
	assert(g.arcade.playing.last_side==-1 and g.arcade.playing.boost==0)
	g._physics_process(31.0)
	assert(g.arcade.finished and g.arcade.playing.meters<150)
	g.act(KEY_R)
	var a=g.arcade.playing
	for i in 60:
		if a.finished: break
		g.act(KEY_LEFT if i%2==0 else KEY_RIGHT)
		if i%5==0 and i>0: g.act(KEY_SPACE)
		for frame in 30: g._physics_process(DT)
		if i==5:
			assert(a.boost>0)
			await snap(g,"rowing")
	assert(a.finished and a.meters>=150 and a.rival<150)

func balance(g):
	for i in 4: g.act(KEY_RIGHT)
	assert(g.arcade.playing.weight==2)
	g.act(KEY_LEFT)
	assert(g.arcade.playing.weight==1)
	g.act(KEY_R)
	g._physics_process(21.0)
	assert(g.arcade.finished and g.arcade.score==0)
	g.act(KEY_R)
	var a=g.arcade.playing
	for wind in a.WIND:
		var delta=-wind-a.weight
		for j in absi(delta): g.act(KEY_LEFT if delta<0 else KEY_RIGHT)
		assert(a.weight==-wind)
		g._physics_process(0.8)
		if a.wave==2: await snap(g,"balance")
		g._physics_process(2.2)
	assert(a.finished and a.score==700)

func seek(g):
	var a=g.arcade.playing
	g.act(KEY_E)
	assert(a.found==0 and a.missed)
	for i in range(-1,3):
		var dest=a.bell if i<0 else a.spots[2-i]
		for axis in [0,1]:
			var direction=signf(dest[axis]-a.pos[axis])
			var code=[KEY_LEFT,KEY_UP][axis] if direction<0 else [KEY_RIGHT,KEY_DOWN][axis]
			press(code,true)
			for frame in 300:
				if absf(dest[axis]-a.pos[axis])<4.5: break
				g._physics_process(DT)
			press(code,false)
		assert(a.pos.distance_to(dest)<8)
		if i==1: await snap(g,"seek")
		g.act(KEY_E)
		g.act(KEY_E)
		assert(a.has_bell and a.found==i+1 and a.flock.size()==i+1)
		if i>=0: assert(a.rescued[i]==2-i)
	assert(a.finished and a.score>=400)

func bread(g):
	for k in [KEY_E,KEY_RIGHT,KEY_E]: g.act(k)
	assert(not g.arcade.finished and g.arcade.playing.errors==1)
	g.act(KEY_E)
	assert(g.arcade.playing.cuts==[1])
	g.act(KEY_R)
	for k in [KEY_RIGHT,KEY_E,KEY_RIGHT,KEY_RIGHT,KEY_RIGHT]:
		g.act(k)
	assert(not g.arcade.finished)
	await snap(g,"bread")
	g.act(KEY_E)
	assert(g.arcade.finished)

func rescue():
	for t in [0.0,0.55]:
		var a=Play.new(11,Quests.LIST[10])
		for frames in [37,41]:
			walk(a,KEY_RIGHT,frames)
			a.time=0.0
			confirm(a)
		assert(a.cleared==[0,1] and a.sinking())
		a.time=t
		a.key(KEY_E)
		assert(a.cleared==[0,1,2] and a.feedback.contains("立刻"))
		a.key(KEY_E)
		assert(a.done)

func test():
	rescue()
	var path="user://seven-%d-%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
	var g=load("res://campaign.tscn").instantiate()
	g.progress=Progress.new(path)
	g.progress.mark("note_10")
	var before=g.progress._done.duplicate()
	root.add_child(g)
	g.set_process_unhandled_key_input(false)
	g.set_physics_process(false)
	g.act(KEY_P)
	await snap(g,"menu")
	assert(g.arcade.hit_card(Vector2(470,350))==-1)
	assert(g.arcade.hit_card(Vector2(790,350))==-1)
	for column in 3:
		assert(g.arcade.hit_card(Vector2(300+321*column,350))==[6,0,1][column])
	g.act(KEY_LEFT)
	assert(g.arcade.selected==6)
	g.act(KEY_RIGHT)
	assert(g.arcade.selected==0)
	for i in 4:
		g.act(KEY_4+i)
		assert(g.practice and g.arcade.selected==3+i)
		g.act(KEY_E)
		match i:
			0: await row(g)
			1: await balance(g)
			2: await seek(g)
			3: await bread(g)
		await snap(g,"end%d"%i)
		assert(i+3 in g.arcade.badges)
		before["badge_"+["rowing","balance","seek","bread"][i]]=true
		assert(g.progress._done==before and Progress.new(path)._done==before)
		var points=g.arcade.score
		for confirm_key in [KEY_E,KEY_SPACE,KEY_ENTER]:
			g.act(confirm_key)
			assert(g.arcade.finished and g.arcade.score==points)
		assert(g.arcade.finished and points>0 and g.arcade.best[i+3]==points)
		g.act(KEY_LEFT)
		g._physics_process(1.0)
		assert(g.arcade.score==points)
		if i==3:
			g.act(KEY_C)
			assert(not g.arcade.finished and g.arcade.playing.layout==1)
		g.act(KEY_R)
		assert(not g.arcade.finished and g.arcade.score==0 and g.arcade.best[i+3]==points)
		if i==3: assert(g.arcade.playing.layout==1)
		g.act(KEY_ESCAPE)
		assert(g.practice and g.arcade.playing==null)
		assert(g.progress._done==before)
	g.act(KEY_ESCAPE)
	assert(not g.practice and g.mode=="home")
	for i in 4:
		var n=STATIONS[i]
		g.begin(n)
		if n==4: g.stage=5
		else: g.mode="recap"
		var prior=[g.station,g.mode,g.stage,g.travel]
		for attempt in 2:
			g.act(KEY_P)
			assert(g.practice and g.arcade.selected==i+3 and g.arcade.playing!=null)
			var voice_enabled=g.speech.enabled
			g.act(KEY_Y)
			g.act(KEY_L)
			assert(g.speech.enabled==voice_enabled and g.speech.toast_time==0)
			g.act(KEY_RIGHT)
			g._physics_process(DT)
			g.act(KEY_R)
			press(KEY_D,true)
			g.act(KEY_ESCAPE)
			if n!=4:
				g._physics_process(2.0)
				assert(g.station==n and g.travel==0)
			press(KEY_D,false)
			if n!=4: g._physics_process(DT)
			assert(not g.practice and not g.pause)
			assert([g.station,g.mode,g.stage,g.travel]==prior)
			assert(g.progress._done==before and Progress.new(path)._done==before)
	g.act(KEY_M)
	g.journey.target=38
	g.journey.cursor=36
	g.act(KEY_M)
	g.act(KEY_P)
	g.act(KEY_ESCAPE)
	g.act(KEY_M)
	assert(g.journey.active and g.journey.cursor==36)
	g.act(KEY_P)
	assert(not g.practice)
	g.act(KEY_M)
	press(KEY_D,true)
	g._physics_process(0.3)
	press(KEY_D,false)
	assert(g.travel>0 and g.station==10)
	await release_campaign(g)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("PASS seven menu, rowing, balance, seek, bread, recall and isolated progress")
	quit()
