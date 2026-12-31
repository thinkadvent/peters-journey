extends RefCounted
# Opaque silhouette bounds in the original sheets, excluding transparent margins.
const FRIENDS=[Rect2(58,88,313,731),Rect2(42,90,339,731),Rect2(30,78,363,743),Rect2(80,84,301,737)]
const VILLAGERS=[Rect2(60,120,331,661),Rect2(58,112,323,669),Rect2(54,116,319,665),Rect2(16,104,363,677)]

static func region(villager,index):
	var rect=(VILLAGERS if villager else FRIENDS)[index]
	rect.position.x+=index*443
	return rect

static func draw(g,sheet,src,foot,height,tint=Color.WHITE):
	var width=height*src.size.x/src.size.y
	g.draw_texture_rect_region(sheet,Rect2(foot.x-width/2,foot.y-height,width,height),src,tint)
