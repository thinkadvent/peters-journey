extends RefCounted
const Art=preload("motifs.gd")
const TERRAIN=preload("storyland.png")
var game_ref:WeakRef
var buttons={}
const Catalog = preload("catalog.gd")
const CENTER = Vector2(412,360)
const LEVELS = [0.81,2.6,8.0,55.0]
const LAND = Color("14323a")
const SEA = Color("c1eef0")
const LABELS = {"banias":Vector2(-110,0),"bethsaida":Vector2(82,-32),"lake":Vector2(89,36),"capernaum":Vector2(-78,-12),"jerusalem":Vector2(-97,19),"olives":Vector2(0,-86),"garden":Vector2(-113,-41),"bethany":Vector2(98,32),"jericho":Vector2(84,-27)}
var active := false
var route
var places = Catalog.PLACES.data
var region
var pins := {}
var index := 1
var zoom := 0
var pan := Vector2.ZERO
var dragging := false
var show_path := true
var step:
	get: return route.stops[index]

func _init(id="peter"):
	var info=Catalog.ROUTES[id]
	region=Catalog.REGIONS[info[0]]
	route=info[1].data

func project(lon,lat):
	var tiles=pow(2,region[1])
	return 256*Vector2((lon+180)/360.0*tiles-region[2],(1-asinh(tan(deg_to_rad(lat)))/PI)*tiles/2-region[3])

func anchor(id):
	var place=places[id]
	return project(place[1],place[2])

func origin():
	var focus=project(35.15625,32.48) if zoom==0 else anchor(step[0])
	return CENTER-focus*LEVELS[zoom]+pan

func locate(id):
	return origin()+anchor(id)*LEVELS[zoom]

var related=false
var source_story=0

func focus_story(number):
	# Other chapters share a related story, never infer a precise location.
	var link={2:1,4:3,6:5,7:5,8:5,9:5,10:11,13:12,15:14,16:14,18:17,19:17,20:21,
		25:24,26:24,27:24,28:24,30:29,31:32,33:32,34:35,36:35,37:40,38:40,39:40,41:40,42:40}
	var story=link.get(number,number)
	for i in route.stops.size():
		if int(route.stops[i][4])==story:
			select(i)
			related=story!=number
			source_story=number
			dragging=false
			zoom=0
			return

func select(i):
	related=false
	index=posmod(i,route.stops.size())
	pan=Vector2.ZERO

func scale_view(amount):
	zoom=clampi(zoom+amount,0,LEVELS.size()-1)
	pan=Vector2.ZERO

func key(k,g):
	match k:
		KEY_ESCAPE,KEY_G:
			active=false
			dragging=false
		KEY_RIGHT,KEY_D: select(index+1)
		KEY_LEFT,KEY_A: select(index-1)
		KEY_UP,KEY_EQUAL,KEY_PLUS: scale_view(1)
		KEY_DOWN,KEY_MINUS: scale_view(-1)
		KEY_HOME,KEY_0:
			zoom=0
			pan=Vector2.ZERO
		KEY_T: show_path=not show_path
		KEY_E,KEY_ENTER:
			if step[4]>0:
				g.journey.cursor=(source_story if related else int(step[4]))-1
				g.journey.target=-1
				g.journey.hint="按 G 回到地理地图"
				g.journey.active=true
				active=false

func mouse(e):
	if e is InputEventMouseMotion and dragging:
		pan+=e.relative
		var o=origin()
		var size=region[0].get_size()*LEVELS[zoom]
		pan+=o.clamp(Vector2(824,720)-size,Vector2.ZERO)-o
	if not e is InputEventMouseButton: return
	if not e.pressed:
		dragging=false
		return
	if e.button_index==MOUSE_BUTTON_LEFT:
		for k in buttons:
			if buttons[k].has_point(e.position):
				key(k,game_ref.get_ref())
				return
	if e.position.x>=824: return
	if e.button_index==MOUSE_BUTTON_WHEEL_UP: scale_view(1)
	if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: scale_view(-1)
	if e.button_index==MOUSE_BUTTON_LEFT:
		for id in pins:
			if pins[id].has_point(e.position):
				for n in range(1,route.stops.size()+1):
					var j=(index+n)%route.stops.size()
					if route.stops[j][0]==id:
						select(j)
						return
		dragging=true

func button(g,k,rect,title,lit=false):
	buttons[k]=rect
	g.draw_rect(Rect2(rect.position+Vector2(0,3),rect.size),Color("643a26"))
	g.draw_rect(rect,Color("11685f") if lit else Color("85412b"))
	g.draw_rect(rect.grow(-3),Color("efbe76"),false,1)
	g.draw_string(g.font,rect.position+Vector2(0,rect.size.y/2+7),title,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,19,Color("fff0c4"))

# Use explicit rows so the Web font fallback cannot clip the last clause.
func paragraph(g,at,content,width,size,ink):
	var row=""
	for ch in content:
		var candidate=row+ch
		if g.font.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:
			g.txt(at.x,at.y,row,size,ink)
			at.y+=size+6
			row=""
		row+=ch
	g.txt(at.x,at.y,row,size,ink)

func render(g):
	game_ref=weakref(g)
	buttons.clear()
	var scale=LEVELS[zoom]
	var gold:Color=g.GOLD
	g.draw_rect(Rect2(0,0,1280,720),LAND)
	g.draw_texture_rect(TERRAIN if region[0]==Catalog.REGIONS.levant[0] else region[0],Rect2(origin(),region[0].get_size()*scale),false)
	if zoom==0 and pan==Vector2.ZERO:
		Art.draw(g)
		g.txt(88,324,"地  中  海",25,SEA)
		g.txt(383,273,"加 利 利",21,LAND)
		g.txt(359,416,"撒 马 利 亚",20,LAND)
		g.txt(351,485,"犹 太",23,LAND)
		g.txt(489,697,"死海",15,SEA)
		var river=PackedVector2Array()
		for p in [[35.57,32.71],[35.56,32.62],[35.57,32.51],[35.56,32.39],[35.56,32.27],[35.53,32.17],[35.55,32.06],[35.54,31.94],[35.54,31.84],[35.55,31.76]]:
			river.append(origin()+project(p[0],p[1])*scale)
		g.draw_polyline(river,Color("287688"),2,true)
		g.txt(560,419,"约旦河",17,LAND)
	if show_path:
		for i in range(1,route.stops.size()):
			var a=locate(route.stops[i-1][0])
			var b=locate(route.stops[i][0])
			if a==b: continue
			g.draw_dashed_line(a,b,Color("633528aa"),3,9)
		if index>0:
			var a=locate(route.stops[index-1][0])
			var b=locate(step[0])
			if a!=b: g.draw_dashed_line(a,b,Color("bd4325"),5,10)
	pins.clear()
	var done := []
	for s in route.stops:
		if not done.has(s[0]): done.append(s[0])
	done.erase(step[0])
	done.append(step[0])
	for id in done:
		var p=locate(id)
		if not Rect2(0,0,824,720).has_point(p): continue
		var sel=id==step[0]
		var c=gold if sel else Color("fff4d5")
		var title=places[id][0]
		var offset=LABELS.get(id,Vector2(0,-42))
		var w=title.length()*18+22
		var center=(p+offset).clamp(Vector2(w/2+6,25),Vector2(817-w/2,685))
		var rect=Rect2(center-Vector2(w/2,17),Vector2(w,34))
		pins[id]=rect
		g.draw_line(p,center,LAND,2,true)
		g.draw_circle(p,10 if sel else 6,LAND)
		g.draw_circle(p,7 if sel else 4,Color("fa6136") if sel else c)
		if sel: g.draw_circle(p,15,gold,false,3,true)
		g.draw_rect(rect.grow(3),Color("592d19"))
		g.draw_rect(rect.grow(1),Color("ffda82"))
		g.draw_rect(rect,Color("ffb348") if sel else LAND)
		g.txt(rect.position.x+11,center.y+6,title,18,LAND if sel else c)
	g.card(22,20,218,53)
	g.txt(40,54,"北 ↑   点地名看故事",20,gold)
	var km= [50,10,5,0.5][zoom]
	var width=km*256*pow(2,region[1])*scale/(40075*cos(deg_to_rad(32.5)))
	g.card(22,647,224,54)
	g.draw_line(Vector2(38,675),Vector2(38+width,675),gold,3)
	g.txt(43+width,681,str(km)+" km",15)
	button(g,KEY_UP,Rect2(660,650,42,45),"+")
	button(g,KEY_DOWN,Rect2(708,650,42,45),"−")
	button(g,KEY_0,Rect2(756,650,60,45),"全图")
	g.draw_rect(Rect2(824,0,456,720),Color("673c27"))
	g.draw_rect(Rect2(831,0,449,720),Color("efd19c"))
	g.draw_rect(Rect2(839,7,434,705),Color("ffe8b7"))
	g.draw_rect(Rect2(843,11,426,697),Color("ad7038"),false,2)
	var ink:=Color("47291e")
	var red:=Color("963627")
	g.txt(865,58,route.name+"的足迹",31,ink)
	button(g,KEY_G,Rect2(1140,24,112,43),"G  返回")
	g.txt(866,94,route.period+"    /    地理足迹  %02d / %02d"%[index+1,route.stops.size()],17,ink)
	for i in route.stops.size():
		g.draw_circle(Vector2(872+i*24,117),6 if i==index else 3,red if i<=index else Color("c5915b"))
	var place=places[step[0]]
	g.txt(866,166,place[0],29,Color("115b56"))
	g.txt(866,199,place[3]+"    ·    "+step[2],17,ink)
	g.txt(866,242,step[1],23,red)
	paragraph(g,Vector2(866,277),step[3],378,21,ink)
	g.draw_rect(Rect2(861,351,391,100),Color("f6d496"))
	paragraph(g,Vector2(874,380),place[4],365,18,ink)
	if step[4]: button(g,KEY_E,Rect2(862,464,388,49),("E    查看原故事  %02d / 42"%source_story if related else "E    打开故事  %02d / 42"%int(step[4])),true)
	else: g.txt(870,499,"门徒同行  ·  补充地点",19,ink)
	button(g,KEY_LEFT,Rect2(862,524,188,46),"←   上一站")
	button(g,KEY_RIGHT,Rect2(1062,524,188,46),"下一站   →")
	g.txt(866,607,"滚轮缩放  ·  拖动地图  ·  T 切换路线",18,ink)
	g.txt(866,641,("第 42 站在加利利山上，具体山名未记载。" if source_story==42 else "相关故事参考，本站地点未单独标出。") if related else "虚线表示故事顺序，非实际道路。",16,red)
	g.txt(866,666,"古地名与水系示意，插画仅作装饰。",15,ink)
	g.txt(866,689,"OpenBible.info  ·  Mapzen  /  USGS",14,ink)
