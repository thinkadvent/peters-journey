extends SceneTree
# Move from the actual spawn with key events. Never assign the player's position.
const Play=preload("res://adventure.gd")
const Quests=preload("res://quests.gd")

func release_campaign(g):
	# The audio server may still own the last cue when the scene is freed.
	g.set_physics_process(false)
	g.effects.stop()
	g.effects.sync_scene(false,false,false,false)
	g.queue_free()
	await process_frame
	await create_timer(0.4).timeout
	assert(not is_instance_valid(g))

func press(code,down):
	var event=InputEventKey.new()
	event.keycode=code
	event.pressed=down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func walk(a,code,frames):
	press(code,true)
	for i in frames: a.tick(null,1.0/60)
	press(code,false)
	a.tick(null,0)

func confirm(a):
	a.key(KEY_E)
	assert(a.feedback!="","Missing feedback at %d, %s"%[a.station,a.pos])
	a.key(KEY_E)

func _initialize():
	call_deferred("test")

func test():
	var mountain=Play.new(16,Quests.LIST[15])
	walk(mountain,KEY_LEFT,30)
	walk(mountain,KEY_UP,27)
	assert(mountain.closest()==0)
	assert(mountain.pos.distance_to(Vector2(466,343))>=32)
	confirm(mountain)
	assert(mountain.cleared==[0])

	var stairs=Play.new(24,Quests.LIST[23])
	walk(stairs,KEY_UP,40)
	stairs.key(KEY_E)
	assert(stairs.cleared.is_empty() and stairs.pos.y>=344)
	walk(stairs,KEY_LEFT,25)
	walk(stairs,KEY_DOWN,12)
	confirm(stairs)
	walk(stairs,KEY_RIGHT,57)
	walk(stairs,KEY_UP,14)
	confirm(stairs)
	walk(stairs,KEY_LEFT,22)
	walk(stairs,KEY_UP,36)
	confirm(stairs)
	assert(stairs.done)

	var basin=Play.new(25,Quests.LIST[24])
	assert(basin.prologue and not basin.wearing_towel())
	basin.key(KEY_E)
	walk(basin,KEY_LEFT,22)
	walk(basin,KEY_UP,19)
	confirm(basin)
	assert(basin.wearing_towel() and basin.closest()==-1)
	walk(basin,KEY_RIGHT,12)
	basin.key(KEY_E)
	basin.tick(null,0.1)
	assert(not basin.washing and basin.cleared==[0])
	basin.key(KEY_E)
	walk(basin,KEY_E,42)
	assert(basin.cleared==[0,1])
	basin.key(KEY_E)
	walk(basin,KEY_RIGHT,31)
	assert(absf(basin.pos.x-basin.staging.actor_feet(basin,2).x)>=32)
	confirm(basin)
	assert(basin.done)

	for side in ["left","right","above","below"]:
		if not garden_route(side):
			quit(1)
			return

	var sheep=Play.new(40,Quests.LIST[39])
	for i in 5: sheep.key(KEY_E)
	sheep.key(KEY_1)
	assert(sheep.breakfast.practice)
	walk(sheep,KEY_UP,47)
	walk(sheep,KEY_RIGHT,96)
	sheep.key(KEY_E)
	assert(sheep.carrying==2)
	walk(sheep,KEY_LEFT,74)
	walk(sheep,KEY_DOWN,49)
	sheep.key(KEY_E)
	assert(sheep.cleared==[2] and sheep.feedback==sheep.q[4][0])
	print("PASS keyboard walks 16 24 25 30 40")
	quit()

func garden_route(side):
	var a=Play.new(30,Quests.LIST[29])
	a.key(KEY_E)
	assert(a.cleared.is_empty() and a.feedback=="")
	walk(a,KEY_LEFT,38)
	walk(a,KEY_UP,21)
	confirm(a)
	assert(a.cleared==[0])
	a.key(KEY_E)
	assert(a.cleared==[0] and a.feedback=="")
	match side:
		"left":
			walk(a,KEY_RIGHT,40)
			walk(a,KEY_UP,17)
			assert(a.pos.distance_to(a.points[1])>59)
		"right":
			walk(a,KEY_DOWN,12)
			walk(a,KEY_RIGHT,53)
			walk(a,KEY_UP,23)
		"above":
			walk(a,KEY_UP,28)
			walk(a,KEY_RIGHT,39)
		"below":
			walk(a,KEY_DOWN,7)
			walk(a,KEY_RIGHT,39)
	var offset=a.pos-a.staging.actor_feet(a,1)
	var direction={"left":Vector2.LEFT,"right":Vector2.RIGHT,"above":Vector2.UP,"below":Vector2.DOWN}
	assert(offset.normalized().dot(direction[side])>0.8 and a.closest()==1,side)
	confirm(a)
	assert(a.cleared==[0,1] and a.closest()==2)
	var before=a.pos
	a.key(KEY_E)
	a.key(KEY_E)
	assert(not a.done and a.cleared==[0,1,2])
	a.tick(null,0.5)
	assert(a.pos.y>before.y and a.staging.retreat==1)
	a.key(KEY_E)
	assert(a.done)
	print("30 ",side," ",offset," 0 -> 1 -> 2 -> 3 -> exit")
	return true
