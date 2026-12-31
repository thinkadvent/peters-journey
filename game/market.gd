extends RefCounted

const Frames=preload("actor_frames.gd")
const PEOPLE=preload("art/villagers.png")
const FRIENDS=preload("art/friends.png")
const JESUS=Vector2(640,315)
const WOMAN=Vector2(535,345)
const STOPS=[Vector2(526,396),Vector2(652,390),Vector2(782,392)]
const WALK=["走近左边蓝头巾的妇人","走到耶稣身旁，听他发问","往右退开一步，给妇人让路"]
const ACTION=["留意妇人的举动","听耶稣发问","停下听妇人说话"]
var woman:=WOMAN
var space:=0.0

func update(step,pos,dt):
	var goal=WOMAN
	if step>=1: goal=Vector2(609,333)
	if step>=3 or (step==2 and (pos.x>=723 or woman.x>620)): goal=Vector2(696,335)
	woman=woman.move_toward(goal,dt*126)
	space=move_toward(space,1.0 if step>=2 else 0.0,dt*1.8)

func actor(g,a,sheet,index,at,_h,right=false):
	var p=a.screen(at)
	var src=Frames.region(sheet==PEOPLE,index)
	var height=(74 if sheet==PEOPLE and index==3 else (108 if sheet==FRIENDS and index==0 else 103))*a.body_scale
	g.bubbles.body(p,height)
	g.draw_set_transform(p,0,Vector2(1,0.29))
	g.draw_circle(Vector2.ZERO,height*0.23,Color("46240e59"))
	g.draw_set_transform(p,0,Vector2(-1 if right else 1,1))
	Frames.draw(g,sheet,src,Vector2.ZERO,height+sin(a.time*2+at.x)*1.3,Color("ffd19c") if a.station==34 else Color.WHITE)
	g.draw_set_transform(Vector2.ZERO)

func scene(g,a):
	var step=a.cleared.size()
	actor(g,a,FRIENDS,1,Vector2(566,271),108,true)
	actor(g,a,PEOPLE,2,Vector2(739+space*18,269),104)
	actor(g,a,PEOPLE,1,Vector2(489-space*26,307),108,true)
	actor(g,a,PEOPLE,3,Vector2(798+space*39,331),84)
	actor(g,a,FRIENDS,0,JESUS,118,step<1 or step>=2)
	actor(g,a,PEOPLE,0,woman,111,woman.x<JESUS.x)
	if step==1 and woman.x>=600:
		var hem=a.screen(JESUS)+Vector2(-18,-10)
		for i in 3:
			var ray=Vector2.DOWN.rotated((i-1)*0.85)
			g.draw_line(hem+ray*6,hem+ray*(13+3*sin(space+a.time*5)),g.GOLD,3,true)
	if step>=3:
		g.draw_set_transform(a.screen(woman),0,Vector2(1,0.27))
		g.draw_arc(Vector2.ZERO,30,0,TAU,36,g.GOLD,4,true)
		g.draw_set_transform(Vector2.ZERO)
	actor(g,a,FRIENDS,3,Vector2(434-space*16,383),108,true)
	if step>=3 or a.feedback!="": return
	var target=[woman,JESUS,a.points[2]][step]
	var p=a.screen(target)
	if not a.bounds().has_point(p):
		a.arrow(g,target,g.GOLD)
		return
	g.bubbles.add(p,105 if step!=2 else 4,a.q[3][step],"E" if a.closest()==step else "")
