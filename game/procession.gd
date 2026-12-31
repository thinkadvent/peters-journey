extends RefCounted

const SHEET=preload("art/procession.png")
const PATH=[Vector2(835,376),Vector2(660,340),Vector2(493,334),Vector2(307,257)]
const HANDS=[Vector2(570,350),Vector2(418,320)]
var rider:Vector2=PATH[0]
var walking=false
var through=0.0
var stride=0.0
var laid=[0.0,0.0]


func tick(a,dt):
	var step=a.cleared.size()
	if step==0: return
	# Travel along the road, keeping a gap behind Peter. Stop if he turns back.
	var end_x=307.0 if step==3 else maxf(387,a.pos.x+92)
	var x=move_toward(rider.x,minf(rider.x,end_x),dt*178)
	walking=x<rider.x
	if walking: stride+=dt
	for i in 3:
		if x>=PATH[i+1].x:
			rider=PATH[i].lerp(PATH[i+1],inverse_lerp(PATH[i].x,PATH[i+1].x,x))
			break
	if step==3 and rider.x<=308:
		through=minf(1,through+dt*1.5)
		rider=PATH[3].lerp(Vector2(292,203),through)
	for i in 2:
		if a.pos.x<HANDS[i].x+195 or laid[i]>0 or step>=2:
			laid[i]=minf(1,laid[i]+dt*0.9)

func sprite(g,p,src,h,flip=false):
	var w=h*src.size.x/src.size.y
	g.draw_set_transform(p,0,Vector2(-1 if flip else 1,1))
	g.draw_texture_rect_region(SHEET,Rect2(-w/2,-h,w,h),src)
	g.draw_set_transform(Vector2.ZERO)

const Shapes=preload("garments.gd")

# Mantles unroll on the road before the rider reaches them (Mark 11:8).
func mantle(g,spot,angle,t,cloth,trim):
	if t<=0: return
	g.draw_set_transform(spot,angle,Vector2(smoothstep(0,1,t),0.62))
	Shapes.cloth(g,[-54,-23,-34,-26,-30,-44,-4,-47,5,-32,50,-36,56,27,16,26,-6,39,-38,33,-42,18,-54,20],"723f2c")
	Shapes.cloth(g,[-51,-21,-31,-23,-28,-40,-6,-43,4,-29,47,-33,52,24,14,23,-7,35,-34,30,-39,14,-50,16],cloth)
	Shapes.cloth(g,[-32,-22,-15,-20,7,-29,-8,-14,-6,31,-15,32,-20,-13],"39263d52")
	for x in [34,41]:
		g.draw_line(Vector2(x,-31),Vector2(x+5,23),Color(trim),3)
	g.draw_line(Vector2(-49,-18),Vector2(-19,-15),Color(trim),2)
	g.draw_set_transform(Vector2.ZERO)

func render(g,a):
	mantle(g,a.screen(Vector2(710,351)),0.21,1,"ad4840","ffbf68")
	mantle(g,a.screen(Vector2(618,337)),0.06,laid[0],"35688a","ffdc88")
	mantle(g,a.screen(Vector2(465,320)),0.35,laid[1],"93434b","ffd986")
	a.staging.disciple(g,a,4,Vector2(741,443))
	a.staging.disciple(g,a,6,Vector2(529,260))
	a.staging.disciple(g,a,2,Vector2(362,385))
	a.staging.disciple(g,a,0,Vector2(837,465))
	for i in 2:
		var t=laid[i]
		var spot=a.screen(HANDS[i])
		var side=1 if i==0 else -1
		var edge=spot+Vector2(35*side,94 if i==0 else -60)
		var foot=edge.lerp(spot+Vector2(36*side,0),smoothstep(0,0.32,t)-smoothstep(0.73,1,t))
		if t<0.35:
			sprite(g,foot,Rect2(57,534,340,452),108,i==1)
		elif t<0.55:
			sprite(g,foot-Vector2(13*side,0),Rect2(501,583,430,392),94,i==1)
		elif t<0.72:
			sprite(g,foot-Vector2(24*side,0),Rect2(985,621,470,369),86,i==1)
		else:
			for j in 3:
				sprite(g,spot+Vector2(-j*40,j*9-10),Rect2(990,901,285,87),26,(i+j)%2==1)
			a.staging.disciple(g,a,[7,3][i],(foot+a.camera)/a.zoom)
	a.staging.draw_at(g,a,"elder",Vector2(684,263))
	a.staging.draw_at(g,a,"woman",Vector2(479,423))
	if through>=1: return
	var at=a.screen(rider)
	g.draw_set_transform(at,0,Vector2(1,0.22))
	g.draw_circle(Vector2.ZERO,57,Color("4b281657"))
	g.draw_set_transform(Vector2.ZERO)
	var frame=[0,1,0,2][int(stride*8)%4] if walking else 0
	var src=[Rect2(85,18,374,466),Rect2(552,18,390,466),Rect2(1046,18,398,466)][frame]
	sprite(g,at,src,165-through*65)
