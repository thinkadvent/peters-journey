extends RefCounted
const P={"n":"593822","t":"976035","s":"c6864c","l":"f5b961","w":"ffedb0","f":"fff8d2","d":"284a38","g":"46753e","v":"72a546","y":"c2d05e","r":"bb4932","b":"395d81","a":"83d8ca"}
const ART={
"tree":[
"....d....",
"...dyd...",
"..dyyvd..",
"...yvg...",
"..dyvvd..",
".dyvvvgd.",
"..dvgdg..",
".dyvvgdd.",
"dyvvvgggd",
".gvgdgdd.",
"...ntn...",
"...ntn..."],
"mountain":[
".......n........",
"......nwn.......",
".....nwwsn......",
"....nwllstn.....",
"...nwllsnttn....",
"..nwlllssttn....",
"..wllslsntttn...",
".nwlslsststtn...",
"nwllslsssttttn..",
".sslnssnttttttn.",
"...lsstt...tt..."],
"house":[
"......nnnnn.....",
".....nwwwwwn....",
"....nwffwsssn...",
"....nwwwwsssn...",
"....nwwnwsssn...",
".nnnnlllwssnnnn.",
"nwwwwwwwnnwwwwn.",
"nwffffwntnwwssn.",
"nwbnwwwnsnwnssn.",
"nwwwnnwnsnwwssn.",
"nwwwntwnsnwwssn.",
"nnnnnnnnnnnnnnn."],
"boat":[
"..........rrr...",
"........nnrr....",
".......nwn......",
"......nfwnw.....",
".....nffwnww....",
"....nffwwnlw....",
"...nffwwlnlww...",
"..nffwwwlnllww..",
".nffffffwnwwwwn.",
"........nn......",
"nnnnnnnnnnnnnnnn",
".nlttlllltttttn.",
"..nttttttttttn..",
"...nnnnnnnnnn...",
".aaaaa..aaaaaa.."]}
static func stamp(g,k,x,y,s):
	var rows=ART[k]
	g.draw_set_transform(Vector2(x,y),0,Vector2(s,s))
	for j in rows.size():
		for i in rows[j].length():
			var ch=rows[j][i]
			if ch!=".": g.draw_rect(Rect2(i,j,1,1),Color(P[ch]))
	g.draw_set_transform(Vector2.ZERO)
static func draw(g):
	for p in [[639,54,4],[698,35,5],[731,65,4],[412,301,3],[382,312,3],[363,335,2],[650,362,3],[690,364,4],[735,392,2],[628,519,3],[661,506,4],[708,536,2]]:
		stamp(g,"mountain",p[0],p[1],p[2])
	for p in [[409,143],[385,149],[402,161],[349,228],[359,216],[596,136],[614,150],[636,138],[615,125],[580,327],[598,337],[619,322],[688,302],[714,308],[455,350],[432,353],[454,361],[315,430],[342,427],[332,448],[572,467],[590,466],[760,570],[746,582],[325,657],[341,665],[270,534],[260,552]]:
		stamp(g,"tree",p[0],p[1],2)
	stamp(g,"boat",119,220,4)
	stamp(g,"boat",205,80,2)
	stamp(g,"boat",74,445,3)
	stamp(g,"house",475,164,2)
	stamp(g,"house",570,190,2)
	stamp(g,"house",416,566,3)
	stamp(g,"house",395,574,2)
	stamp(g,"house",457,576,2)
	stamp(g,"house",564,54,2)
	stamp(g,"house",601,528,2)
