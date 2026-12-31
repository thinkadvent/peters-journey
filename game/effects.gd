extends AudioStreamPlayer

var tap:AudioStreamWAV
var complete:AudioStreamWAV
var muted=false
func _ready():
	add_loop(score,preload("res://audio/shore.ogg"),-14)
	add_loop(shore,preload("res://audio/water.ogg"),-16)
	tap=make(false)
	complete=make(true)
	volume_db=-12
func make(reward:bool):
	var wav=AudioStreamWAV.new()
	wav.mix_rate=22050
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	var data=PackedByteArray()
	var size=11025 if reward else 1654
	data.resize(size*2)
	for i in size:
		var t=float(i)/wav.mix_rate
		var attack=minf(1,t*500)
		var signal_value=sin(TAU*(240-850*t)*t)*exp(-70*t)
		if reward:
			signal_value=(sin(TAU*803*t)+0.35*sin(TAU*1749*t))*0.65*exp(-10*t)
		data.encode_s16(i*2,int(30000*attack*signal_value))
	wav.data=data
	return wav
func cue(reward:bool):
	if muted: return
	stream=complete if reward else tap
	play()

# A short, non-musical rooster call for the courtyard scene.
func crow():
	if muted: return
	var wav=AudioStreamWAV.new()
	wav.mix_rate=22050
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	var data=PackedByteArray()
	data.resize(22050*2)
	var phase=0.0
	for i in 22050:
		var t=i/22050.0
		var f=420+170*sin(t*3.5)+16*sin(t*63)
		phase+=TAU*f/22050
		var env=minf(1,t*40)*(1-t*t)
		if t<0.39: env*=absf(sin(24*t))
		var voice=sin(phase)+0.63*sin(phase*2)+0.33*sin(phase*3+sin(phase*0.43))
		data.encode_s16(i*2,int(12000*voice*env))
	wav.data=data
	stream=wav
	play()

# One persistent pair of loops, started only after the player's first action.
var score=AudioStreamPlayer.new()
var shore=AudioStreamPlayer.new()
func add_loop(player,source,level):
	player.stream=source
	player.stream.loop=true
	player.volume_db=level
	add_child(player)

func sync_scene(active:bool,by_water:bool,quiet:bool,blocked:bool):
	if muted or not active:
		score.stop()
		shore.stop()
		return
	for player in [score,shore]:
		var wanted=by_water if player==shore else not quiet
		if not wanted:
			player.stop()
		elif blocked:
			player.stream_paused=true
		else:
			player.stream_paused=false
			if not player.playing: player.play()
