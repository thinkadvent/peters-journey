extends RefCounted

const POINTS = preload("trail_scene.gd").POINTS

static func guide(a, dt):
	var companion: bool = a.following
	var bounds := Rect2(98,235,a.limit()-116,320)
	var player: Vector2 = a.pos
	var here: Vector2 = a.npc
	var props = POINTS[a.index]
	# Approach once on arrival, then wait until called or both clues are read.
	var target := here
	if companion or a.time < 2.2 or not a.greeted or here.distance_to(player) < 83:
		var best := INF
		for i in 24:
			var offset := Vector2.from_angle(i*TAU/24)*113
			var spot := player+offset
			if not bounds.has_point(spot): continue
			var clearance := minf(spot.distance_to(props[0]),spot.distance_to(props[1]))
			if clearance < 76 or covers_prop(spot,props): continue
			# Prefer the same shoulder, slightly upstage and clear of item markers.
			var cost := here.distance_to(spot)+absf(offset.y+32)*0.85
			cost += maxf(0,77-absf(offset.x))*2+maxf(0,105-clearance)*2
			if cost < best:
				best = cost
				target = spot
	var speed := 205.0
	if companion or not a.greeted:
		speed = clampf(225+here.distance_to(target)*3,225,475)
	# Route around the nearest intervening footprint, including Peter's.
	var waypoint := target
	var closest := INF
	for center in [props[0],props[1],player]:
		var radius := 62.0 if center == player else 72.0
		var delta: Vector2 = here-center
		var distance := delta.length()
		if distance < radius:
			var away := delta.normalized() if distance > 0 else Vector2.UP
			here = center+away*radius
			continue
		if distance >= closest or here == target: continue
		var foot := Geometry2D.get_closest_point_to_segment(center,here,target)
		if foot.distance_to(center) >= radius-0.01: continue
		var side := delta.orthogonal().normalized()*48
		var left := (here+side).clamp(bounds.position,bounds.end)
		var right := (here-side).clamp(bounds.position,bounds.end)
		waypoint = left if left.distance_to(target)<right.distance_to(target) else right
		closest = distance
	a.npc = here.move_toward(waypoint,dt*speed).clamp(bounds.position,bounds.end)
	# The sprite and the completion mark extend above the object's footprint.
	for p in props:
		if covers_prop(a.npc,[p]):
			var sign_x=-1 if a.npc.x<p.x else 1
			var outside=p.x+sign_x*83
			if outside<bounds.position.x or outside>bounds.end.x:
				outside=p.x-sign_x*83
			a.npc.x=outside

static func covers_prop(foot: Vector2,props) -> bool:
	for p in props:
		if absf(foot.x-p.x)<82 and foot.y>p.y-140 and foot.y<p.y+88: return true
	return false
