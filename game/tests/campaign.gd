extends SceneTree
var g
var path="user://campaign-%d.json"%Time.get_ticks_usec()
func _initialize():
	call_deferred("test")
func snap(id):
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	if id!="":
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../design/"+id+".png"))
func test():
	g=load("res://campaign.tscn").instantiate()
	g.progress=preload("res://progress.gd").new(path)
	root.add_child(g)
	g.set_process_unhandled_key_input(false) # Script drives actions directly, ignore external key presses.
	assert(g.mode=="home" and g.next_station==1)
	await snap("title")
	g.act(KEY_E)
	assert(g.station==1 and g.mode=="intro")
	g.act(KEY_E)
	g.act(KEY_ESCAPE)
	assert(g.pause)
	assert(g.effects.score.stream_paused and g.effects.shore.stream_paused)
	g.act(KEY_ESCAPE)
	assert(g.effects.score.playing and g.effects.shore.playing)
	g.act(KEY_V)
	assert(not g.effects.score.playing and not g.effects.shore.playing)
	g.act(KEY_V)
	g.act(KEY_ESCAPE)
	g.act(KEY_H)
	assert(not g.effects.score.playing and not g.effects.shore.playing)
	assert(g.mode=="home")
	g.act(KEY_G)
	assert(g.atlas.step[0]=="bethsaida")
	g.act(KEY_RIGHT)
	g.act(KEY_E)
	g.act(KEY_E)
	assert(g.mode=="lake" and g.stage==0)
	g.verses.clear()
	g.act(KEY_B)
	await snap("")
	g.act(KEY_B)
	assert(not g.reading)
	g.begin(4)
	g.act(KEY_E)
	g.pos=g.POINTS[3]
	g.act(KEY_E)
	g.act(KEY_E)
	g.pos=g.POINTS[4]
	g.act(KEY_E)
	g.act(KEY_E)
	assert(g.mode=="intro" and g.station==5)
	var scenes={}
	for n in range(1,43):
		print("Checking ",n)
		var q=g.Quests.LIST[n-1]
		assert(q.size()==6 and q[3].size()==3 and q[4].size()==3)
		g.begin(n)
		if n in [3,4]: continue
		g.act(KEY_E)
		assert(g.mode=="play")
		g.act(KEY_M)
		assert(g.journey.active)
		g.act(KEY_M)
		assert(not g.journey.active)
		await snap("" if scenes.has(q[0]) else "scene-"+q[0])
		scenes[q[0]]=true
		var a=g.activity
		if n==40:
			await snap("breakfast")
			for j in 5: g.act(KEY_E)
			assert(a.breakfast.step==2 and a.breakfast.answered and not a.done)
			g.act(KEY_1)
			assert(a.breakfast.practice)
		if n in [5,23,25,34]:
			assert(a.prologue)
			await snap("story-%02d"%n)
			g.act(KEY_E)
			assert(not a.prologue)
		if n in a.Witness.NOTES:
			var original=a.pos
			a.pos=a.note[0]
			g.act(KEY_F)
			assert(a.noted and a.cleared.is_empty() and g.progress.has("note_%02d"%n))
			g.act(KEY_E)
			a.pos=original
			a.focus()
		g.act(KEY_G)
		assert(g.atlas.active and (g.atlas.related or int(g.atlas.step[4])==n))
		if n==24: assert(g.atlas.step[0]=="jerusalem" and int(g.atlas.step[4])==24)
		g.act(KEY_G)
		assert(not g.atlas.active and a==g.activity)
		if n>=9 or n==7:
			assert(a.staging!=null)
			for target in a.points:
				assert(target.y>=195 and target.y<=540)
				if q[0]=="lake" and n!=11 and target.x>899: assert(target.y>=300 and target.y<=345)
			for block in a.staging.furniture.blocks:
				assert(not block.has_point(a.pos))
				for point in a.points: assert(not block.has_point(point))
				var edge=Vector2(block.get_center().x,block.end.y+1)
				assert(a.staging.furniture.constrain(edge,edge-Vector2(0,4))==edge)
			if n==24:
				assert(a.staging.upper.constrain(a.points[2],1,a.pos).y>=344)
				assert(a.staging.upper.constrain(a.points[2],2,a.pos)==a.points[2])
				assert(a.staging.upper.constrain(Vector2(675,245),2,Vector2(672,245))==Vector2(672,245))
				assert(a.staging.upper.HOST.distance_to(a.points[1])<45)
			if n==25:
				assert(not a.wearing_towel())
				assert(a.staging.furniture.items[0][3]*a.zoom<140)
				assert(a.closest()==-1)
			if n==36:
				a.pos=Vector2(171,205)
				g.act(KEY_E)
				assert(a.staging.discovered and a.cleared.is_empty())
				g.act(KEY_E)
				a.pos=Vector2(596,419)
			if n==12:
				assert(a.staging.COMPANIONS.size()+1==12)
				for spot in a.staging.COMPANIONS:
					assert(a.bounds().has_point(a.screen(spot)))
			if n in [11,37,38]:
				var ratio=900*a.zoom/(105*a.body_scale)
				assert(ratio>5 and ratio<7)
			if n==11:
				a.pos=Vector2(957,336)
				a.tick(g,0)
				assert(a.pos.x<=852)
				a.pos=Vector2(703,345)
			await snap("station-%02d"%n)
		if n==8:
			await snap("market")
			a.pos=a.points[1]
			g.act(KEY_E)
			assert(a.cleared.is_empty())
		if n==6:
			await snap("dawn-gate")
			a.pos=a.points[2]
			a.tick(g,0)
			assert(a.closest()==2)
			g.act(KEY_E)
			assert(a.cleared.is_empty())
		if n==2:
			a.pos=a.opening.leader
			g.act(KEY_E)
			for i in 3:
				a.pos=a.opening.leader
				a.tick(g,4.0)
			assert(a.opening.route_index==3)
			a.pos=a.opening.leader+Vector2(80,0)
			g.act(KEY_E)
			g.act(KEY_2)
			assert(not a.done)
			g.act(KEY_1)
			g.act(KEY_E)
		for i in a.points.size():
			if n==32: a.tick(g,2.0)
			a.pos=a.points[i]
			a.time=0.0
			if n==23 and i<2:
				a.pos+=Vector2(3,2)
				a.focus()
				await snap("watch-%d"%i)
				assert(g.bubbles.placed.size()==1)
				assert(g.bubbles.queue[0][2]=="E")
				var box=g.bubbles.queue[0][0]
				assert(absf(box.end.y-a.screen(a.staging.watch_feet()[i]).y)<1)
				assert(g.bubbles.placed[0].grow(15).intersects(box))
				a.time=0.0
			if n==6 and i==2:
				a.pos+=Vector2(-74,38)
				a.focus()
				await snap("dawn-tree")
				a.pos=a.points[i]
			g.act(KEY_E)
			if n==16 and i==0: await snap("cloud")
			if n==22 and i==1: await snap("fig-day")
			if n==7 and i==2: await snap("called")
			if n==42 and i==0:
				a.tick(g,1.2)
				assert(a.staging.approach==1)
			if n==25:
				assert(a.wearing_towel())
				if i==1:
					assert(a.washing)
					a.wash(false,0.1)
					assert(a.cleared.size()==1)
					g.act(KEY_E)
					a.wash(true,0.7)
					assert(a.cleared.size()==2)
			if n==26 and i==0:
				assert(a.closest()==-1)
				a.tick(g,2)
				assert(a.staging.companion==a.staging.TABLE_END)
				await snap("table-walk")
			if n==27 and i==1:
				assert(a.answering())
				g.act(KEY_1)
				assert(a.asked and not a.answering())
			if n in [30,32] and i==2 or n==33 and i==1:
				assert(a.staging.pause_beat>0)
				a.tick(g,1.25)
			if n==38 and i==2:
				a.tick(g,1.4)
				assert(a.staging.leap==1)
				await snap("swim")
			if n==41 and i==1: a.tick(g,2.5)
			if n==39 and i==1:
				assert(a.staging.net_position().x>900)
				assert(a.pulling and a.cleared.size()==1)
				var event=InputEventKey.new()
				event.keycode=KEY_E
				event.pressed=true
				Input.parse_input_event(event)
				Input.flush_buffered_events()
				a.tick(g,1.3)
				event.pressed=false
				Input.parse_input_event(event)
				Input.flush_buffered_events()
				assert(not a.pulling and a.cleared.size()==2)
				assert(a.staging.net_position().x<840)
				a.focus()
				await snap("net-land")
			if n in [24,25,38]:
				assert(a.cleared.size()==i+1)
				a.focus()
				await snap("action-%02d-%d"%[n,i])
			if n==21 and i==1:
				a.tick(g,0.61)
				a.focus()
				assert(a.staging.procession.rider.x<800 and a.staging.procession.laid[0]>0)
				await snap("branches")
			if n==21 and i==2:
				g.act(KEY_E)
				assert(not a.done)
				for frame in 180: a.tick(g,1.0/60)
				a.focus()
				assert(a.staging.procession.laid==[1.0,1.0])
				assert(a.staging.procession.rider.x<350 and a.staging.procession.through==1.0)
				await snap("arrival")
			if n==21 and i==0:
				g.act(KEY_ESCAPE)
				var before=a.staging.procession.rider
				g._physics_process(0.4)
				assert(g.pause and before==a.staging.procession.rider)
				g.act(KEY_ESCAPE)
			if n==23:
				a.focus()
				if i==0:
					assert(a.staging.watch_feet()[0].distance_to(a.points[0])<45)
					assert(a.staging.watch_feet()[1].distance_to(a.points[1])<45)
					assert(a.points[0].distance_to(a.points[1])<160)
			if n==35 and i==0:
				assert(a.staging.chamber and a.pos.y>380 and a.screen(a.pos).y<550)
				await snap("chamber")
			if n==15 and i==2:
				a.tick(g,1.3)
				assert(a.staging.guide.x>700)
			if n==18 and i==1:
				a.tick(g,1.5)
				assert(a.staging.servant.x>740)
			if n==18 and i==0:
				a.focus()
				await snap("ledger")
			if n in [14,28,36] and i==1:
				assert(a.answering())
				g.act(KEY_E)
				g.act(KEY_1 if n in [14,28] else KEY_2)
				assert(a.answering() and a.notice!="" and not a.done)
				g.act(KEY_ESCAPE)
				assert(g.pause)
				g.act(KEY_ESCAPE)
				assert(not g.pause and a.answering())
				a.focus()
				await snap("question-%02d"%n)
				g.act(KEY_2 if n in [14,28] else KEY_1)
				assert(a.cleared.size()==3 and not a.answering())
				g.act(KEY_E)
				break
			if n==12 and i==1:
				a.focus()
				await snap("twelve")
			if n==11 and i==1:
				a.focus()
				await snap("boat-water")
			if n==8:
				a.tick(g,1.0)
				assert(a.cleared.size()==i+1)
				if i==1:
					assert(a.market.woman.x<a.market.JESUS.x)
					a.pos=a.points[2]
					a.tick(g,1.0)
					assert(a.market.woman.x>a.market.JESUS.x)
					a.focus()
					await snap("market-response")
			if n==1: continue
			if q[1]=="rescue":
				a.pos=a.home+Vector2(0,64) if n==5 else a.home
				a.focus()
				g.act(KEY_E)
				if n==5 and i==2: await snap("visitors")
			g.act(KEY_E)
		if n==1:
			assert(not a.done)
			a.pos=a.opening.BOAT
			a.focus()
			assert(a.camera.x>700)
			g.act(KEY_E)
			g.act(KEY_E)
		if not a.done: print("unfinished ",n," ",a.cleared," ",a.notice)
		assert(a.done)
		assert(g.mode=="recap" and g.progress.has("%02d"%n))
		if n==25:
			assert(not preload("res://adventure.gd").new(25,q).wearing_towel())
		if n==1:
			var ev=InputEventKey.new()
			ev.keycode=KEY_RIGHT
			ev.pressed=true
			Input.parse_input_event(ev)
			Input.flush_buffered_events()
			g._physics_process(0.8)
			assert(g.travel>0 and g.mode=="recap")
			await snap("road")
			g._physics_process(1.1)
			ev.pressed=false
			Input.parse_input_event(ev)
			Input.flush_buffered_events()
			assert(g.station==2 and g.mode=="intro")
		else: g.act(KEY_E)
	assert(g.mode=="home" and g.next_station==3)
	g.progress.mark("03")
	g.begin(43)
	assert(g.mode=="end" and g.total==42)
	assert(g.Play.Witness.count(preload("res://progress.gd").new(path))==7)
	g.act(KEY_M)
	await snap("notes")
	g.act(KEY_M)
	await snap("finale")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("PASS campaign navigation, checkpoints and rendering")
	quit()
