extends Node2D
const MAP = preload("res://art/lake.png")
const HERO = preload("res://art/peter.png")
const INK = Color("102a34f5")
const GOLD = Color("ffda82")
const POINTS = [Vector2(770,540),Vector2(1110,327),Vector2(1200,327),Vector2(1040,327),Vector2(600,236)]
const TASKS = ["到南边的渔网旁洗网","沿木桥走向西门的船","到桥头，体验下网","向同伴招手求助","回到岸上，回应呼召"]
const NOTES = [
"弟弟安得烈带西门去见耶稣。耶稣给他取名矶法，意思就是彼得。\n现在，走进路加记载的湖边故事。彼得整夜捕鱼，却一无所获。",
"渔夫们正在洗网。岸上挤满了听道的人，耶稣上了西门的船，\n请他把船撑离岸边一点，好从船上教导众人。",
"讲完后，耶稣让西门到深水处下网。你已经忙了一夜，\n如果是你，最想先说什么？",
"西门说出整夜的辛劳，仍愿意照耶稣的话下网。\n鱼多得网几乎裂开！你能找到另一条船上的伙伴吗？",
"伙伴们来帮忙，鱼装满了两条船。彼得惊得俯伏在耶稣面前，\n承认自己是个罪人。耶稣安慰他，呼召他去得人。",
"他们把船靠了岸，撇下一切，跟从耶稣。\n想一想，彼得出发时想得到什么？最后他又留下了什么？"]
var bubbles=preload("prompt_bubbles.gd").new()
var pos := Vector2(386,385)
var stage := 0
var dialog := true
var reading := false
var page := 0
var verses := PackedStringArray()
var face := 1
var clock := 0.0
var walking := false
var font: Font = SystemFont.new()
var choice := ""
var atlas = preload("atlas/map.gd").new()
var journey = preload("journey.gd").new()
var fish = preload("fishing.gd").new()
var friends = preload("friends.gd").new()
var progress = preload("progress.gd").new()
var review := 0

func _ready():
	font.font_names = PackedStringArray(["PingFang SC","Heiti SC","Microsoft YaHei"])
	font.font_weight = 600
	if OS.has_feature("web"): font=preload("art/chinese.otf")
	else: font.fallbacks=[preload("art/chinese.otf")]
	var file := ProjectSettings.globalize_path("res://../library/luke5.txt.local")
	if FileAccess.file_exists(file):
		verses = FileAccess.get_file_as_string(file).split("\n",false)

func near() -> bool:
	return stage<5 and pos.distance_to(POINTS[stage])<68

func move_player(delta_pos:Vector2):
	var p := pos+delta_pos
	p.y = clampf(p.y,160,546)
	p.x = clampf(p.x,156,1238)
	if p.x>892 and (p.y<303 or p.y>346):
		if pos.x>892: p.y = clampf(p.y,303,346)
		else: p.x = 892
	pos = p

func _physics_process(dt):
	if atlas.active or journey.active or reading or friends.selected>=0: return
	if fish.active:
		fish.tick(dt)
		queue_redraw()
		return
	clock += dt
	var dir := Vector2(
		int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	walking = not dialog and not reading and dir != Vector2.ZERO
	if walking:
		if dir.x: face = signi(int(dir.x))
		move_player(dir.normalized()*dt*240)
	friends.tick(self,dt)
	queue_redraw()

func _input(e):
	if atlas.active and e is InputEventMouse:
		atlas.mouse(e.xformed_by(get_global_transform_with_canvas().affine_inverse()))
		queue_redraw()

func _unhandled_key_input(e):
	if e.pressed and not e.echo: act(e.keycode)

func act(k):
	queue_redraw()
	if atlas.active:
		atlas.key(k,self)
		return
	if k==KEY_G:
		journey.active=false
		atlas.active=true
		return
	if journey.active:
		journey.key(k)
		return
	if k==KEY_M:
		journey.active=true
		return
	if fish.active:
		if k==KEY_ESCAPE: fish.active=false
		if k in [KEY_E,KEY_SPACE,KEY_ENTER] and fish.pull():
			progress.mark("03")
			stage=3
			dialog=true
		return
	if not reading and friends.key(self,k): return
	if k==KEY_B or (reading and k==KEY_ESCAPE):
		reading = not reading
		return
	if reading:
		if k in [KEY_LEFT,KEY_RIGHT]: page = 1-page
		return
	if stage==5 and k==KEY_R:
		get_tree().reload_current_scene()
		return
	if stage==5 and k in [KEY_1,KEY_2]:
		review = 1 if k==KEY_1 else 2
		return
	if dialog and stage==2:
		if k in [KEY_1,KEY_2]:
			choice = "我已经很累了" if k==KEY_1 else "我愿意再试一次"
			dialog = false
		return
	if k not in [KEY_E,KEY_ENTER,KEY_SPACE]: return
	if dialog:
		if stage<5: dialog = false
	elif near():
		if stage==2:
			fish.active=true
			return
		stage += 1
		if stage==5: progress.mark("04")
		dialog = true

func card(x,y,w,h):
	var style := StyleBoxFlat.new()
	style.bg_color = INK
	style.set_corner_radius_all(16)
	style.border_color = Color("ebcc8644")
	style.set_border_width_all(1)
	draw_style_box(style,Rect2(x,y,w,h))

func txt(x,y,s,size=21,c=Color.WHITE):
	draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func _draw():
	draw_texture_rect(MAP,Rect2(0,0,1280,720),false)
	bubbles.begin(Vector2(0,-26))
	second_boat()
	friends.world(self)
	if stage<5 and not dialog and not fish.active:
		var a:Vector2 = POINTS[stage]
		bubbles.add(a,8,["洗网","登船","下网","招手","回应呼召"][stage],"E" if near() else "")
	draw_set_transform(pos,0,Vector2(1,0.32))
	draw_circle(Vector2.ZERO,39,INK,false,16)
	draw_circle(Vector2.ZERO,39,Color("59ffef"),false,9)
	draw_set_transform(pos,0,Vector2(face,1))
	draw_texture_rect(HERO,Rect2(-51,-111-(abs(sin(clock*12))*5 if walking else 0),102,112),false)
	draw_set_transform(Vector2.ZERO)
	var tag=pos+Vector2(0,-144)
	if pos.y<285: tag=pos+Vector2(0,40)
	var aqua=Color("62ffed")
	card(tag.x-54,tag.y-17,108,34)
	txt(tag.x-40,tag.y+6,"你 · 彼得",19,aqua)
	var side=1 if tag.y<pos.y else -1
	draw_colored_polygon(PackedVector2Array([tag+Vector2(-8,16*side),tag+Vector2(8,16*side),tag+Vector2(0,25*side)]),aqua)
	bubbles.body(pos,110)
	bubbles.avoid.append(Rect2(tag-Vector2(54,17),Vector2(108,34)))
	bubbles.paint(self)
	card(26,24,352,92)
	txt(49,60,"彼得之路    /    03   清晨的空网" if stage<3 else "彼得之路    /    04   快裂开的网",22,GOLD)
	txt(49,94,"加利利  ·  革尼撒勒湖畔",19)
	card(946,24,308,92)
	txt(970,61,"西门彼得    Lv. %d"%[2 if stage==5 else 1],21)
	txt(1140,61,"%d XP"%(20*stage),20,GOLD)
	for i in 5: draw_rect(Rect2(970+i*53,82,47,8),GOLD if stage>i else Color("46616a"))
	card(403,24,517,52)
	txt(431,58,"M   旅程图鉴       G   冒险地图       N   人物册",21,GOLD)
	if dialog:
		if stage==3 and fish.caught==3:
			card(418,416,444,52)
			txt(452,451,fish.feedback,22,GOLD)
		card(122,481,1036,216)
		txt(154,522,["序章   /   新名字     约 1:40–42  ·  剧情转述","湖边   /   路 5:1–3  ·  剧情转述","换作是你   /   路 5:4–5  ·  自由选择","满网的鱼   /   路 5:5–7  ·  剧情转述","不要怕   /   路 5:7–10  ·  剧情转述","第一章完成   /   路 5:11  ·  升至 Lv. 2"][stage],21,GOLD)
		draw_multiline_string(font,Vector2(154,568),NOTES[stage],HORIZONTAL_ALIGNMENT_LEFT,970,24)
		txt(154,664,"1   我已经很累了         2   我愿意再试一次" if stage==2 else ("R   重新体验" if stage==5 else "E   继续"),20,GOLD)
		txt(938,664,"B   查阅路加福音",19)
	elif not fish.active:
		card(26,602,1228,94)
		txt(52,640,"0%d    %s"%[stage+1,TASKS[stage]],23,GOLD)
		txt(52,675,"WASD / 方向键   移动       E   互动       F   交谈       B   经文",18)
		if stage==2: txt(684,655,"你的回应：%s    E 下网"%choice,20,GOLD)
		else: txt(989,657,"按 E 互动" if near() else "走近气泡提示处",21,GOLD)
	if stage==5:
		card(203,154,874,164)
		txt(235,196,"旅程回顾    /    鱼网快裂开时，西门他们怎么做？",23,GOLD)
		txt(235,243,"1    招呼另一条船上的同伴                 2    自己把网拉上岸",21)
		txt(235,287,["按 1 或 2 选择，按 B 可查阅第 7 节。","答对了！两条船上的人一起分享了这次收获。","再读第 7 节，找找另一条船上的人做了什么。"][review],20,GOLD)
	if reading:
		draw_rect(Rect2(0,0,1280,720),Color("00151c99"))
		card(90,48,1100,624)
		txt(140,106,"《圣经新译本》    路加福音 5:1–11     /     %d · 2"%(page+1),25,GOLD)
		var lines := verses.slice(0,6) if page==0 else verses.slice(6)
		var body := "\n".join(lines) if verses.size()==11 else "本地选段未载入，请查阅路加福音第五章。"
		draw_multiline_string(font,Vector2(140,165),body,HORIZONTAL_ALIGNMENT_LEFT,996,22)
		txt(140,626,"环球圣经公会  © 2002    ·    本地研读",18,GOLD)
		txt(829,626,"←  →   翻页       B   返回",19)

	if friends.selected>=0: friends.panel(self)
	if progress.error_message!="":
		card(130,122,1020,48)
		txt(150,154,progress.error_message,17,GOLD)
	if fish.active: fish.render(self)
	if journey.active: journey.render(self)

	if atlas.active: atlas.render(self)

# Reuse the painted hull on the second boat, keeping the pier clear.
func second_boat():
	var hull=PackedVector2Array([Vector2(1065,407),Vector2(1079,411),Vector2(1101,422),Vector2(1148,419),Vector2(1155,365),Vector2(1163,365),Vector2(1167,414),Vector2(1256,420),Vector2(1246,443),Vector2(1226,462),Vector2(1178,470),Vector2(1108,462),Vector2(1084,444)])
	var uv=PackedVector2Array()
	for v in hull: uv.append(v/Vector2(1280,720))
	var shift=Vector2(-108+friends.approach*85,-193+sin(clock*2)*2)
	draw_set_transform(shift)
	draw_polygon(hull,PackedColorArray([Color.WHITE]),uv,MAP)
	draw_set_transform(Vector2.ZERO)
	if stage==3:
		for j in 9:
			var x=1070+j*19
			var tip=Vector2(x,443+sin(j*0.39)*43+sin(clock*6+j)*3)
			draw_line(Vector2(1120+j*9,430),tip,Color("ffdf9b"),1.5)
			if j<8:
				draw_line(tip,Vector2(1129+j*9,430),Color("ffdf9b"),1.5)
			draw_circle(tip,3,Color("ffc76c"))
	if stage in [3,4,5]:
		for boat in (1 if stage==3 else 2):
			for i in 14:
				var p=Vector2(1125+i%7*15,427+(i/7)*7+sin(clock*4+i)*2)
				if stage==3: p+=Vector2(-30,17+(i%4)*6)
				if boat==1: p+=shift
				draw_set_transform(p,0.25*sin(i),Vector2(1,0.5))
				draw_circle(Vector2.ZERO,8,Color("437586"))
				draw_circle(Vector2(0,-2),6,Color("bcf6ed"))
				draw_circle(Vector2(3,-3),1.7,INK)
				draw_colored_polygon(PackedVector2Array([Vector2(-5,0),Vector2(-12,-7),Vector2(-12,7)]),Color("6fb3bf"))
		draw_set_transform(Vector2.ZERO)
