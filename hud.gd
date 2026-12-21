extends Control
var g
const ink=Color("0c1424eb")
const gold=Color("ffcc64")
const mint=Color("57f1d1")
const white=Color("faf7ef")
func label(x,y,s,size=16,c=white):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)
func panel(x,y,w,h,col=ink):
	draw_rect(Rect2(x,y,w,h),col)
func flat(v):
	return Vector2(v.x,v.z)
func _draw():
	var pos=g.subject().position
	var to=g.target()-pos
	var dir=flat(to).rotated(g.yaw)
	var angle=Vector2.UP.angle_to(dir)
	panel(32,30,350,93)
	panel(32,30,4,93,gold)
	label(54,55,"SOLARA   /   01      •      LAST LIGHT",14,gold)
	label(54,85,g.task(),20)
	label(54,109,("%d m   /   " % to.length())+g.hint(),14,mint)
	panel(975,30,273,44)
	label(994,58,"%02d:%02d    %s     $ %04d"%[int(g.hour),int(g.hour*60)%60,"RAIN" if g.wet else "CLEAR",g.money],17)
	var center=Vector2(118,586)
	draw_circle(center,85,ink)
	for i in range(-2,3):
		for j in 2:
			var dist=(100*i-(pos.x if j==0 else pos.z))*.86
			if abs(dist)>80: continue
			var u=Vector2.RIGHT.rotated(g.yaw+j*PI/2)
			var a=u.orthogonal()*sqrt(6400-dist*dist)
			draw_line(center+u*dist-a,center+u*dist+a,Color("556073"),10,true)
	draw_arc(center,84,0,TAU,90,white,1.6,true)
	draw_circle(center+dir.limit_length(85)*.86,6,gold)
	draw_colored_polygon(PackedVector2Array([center+Vector2(0,-11),center+Vector2(8,8),center+Vector2(0,5),center+Vector2(-8,8)]),mint)
	label(51,697,"MARINA   /   07",15)
	if to.length()>5:
		var pt=Vector2(640,97)
		draw_circle(pt,21,ink)
		var tri=PackedVector2Array()
		for p in [Vector2(0,-13),Vector2(-9,8),Vector2(0,4),Vector2(9,8)]: tri.append(pt+p.rotated(angle))
		draw_colored_polygon(tri,gold)
	var msg=g.notice if g.timer>0 else g.prompt()
	if msg!="":
		var w=ThemeDB.fallback_font.get_string_size(msg,0,-1,19).x+48
		panel(640-w/2,550,w,45)
		label(664-w/2,579,msg,19,gold)
	panel(242,649,795,43)
	label(260,676,"WASD  Move     Shift  Run     Space  Jump / Brake     F  Car     E  Help     T  Time     R  Rain     Esc  Menu",15)
	if g.driving:
		panel(1070,601,178,91)
		label(1085,656,"%03d"%abs(g.speed*3.6),45)
		label(1180,654,"KM/H",15,gold)
		label(1088,679,"REVERSE" if g.speed<0 else "D  /  AUTO",13,mint)
	if g.stats:
		panel(32,142,270,85)
		label(45,165,"%d FPS   %.1f ms   %d calls"%[Engine.get_frames_per_second(),1000./max(1,Engine.get_frames_per_second()),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
		label(45,190,"%d triangles   •   %d peds"%[Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),g.peds.size()])
		label(45,215,"%d cars   •   %d MB static"%[g.cars.size()+1,Performance.get_monitor(Performance.MEMORY_STATIC)/1048576])
	if g.stopped:
		panel(0,0,1280,720,Color("070f1bbf"))
		panel(398,162,484,393)
		panel(398,162,484,5,gold)
		label(438,235,"REBELLION",46)
		label(440,270,"SOLARA COAST    /    ALPHA  0.1",17,gold)
		for i in 6:
			label(440,321+36*i,["ESC     Resume","F5        Save       /       F9    Load","C          Reset car and player","F3        Performance       /       F11    Fullscreen","M         Mute       /       N    Replay after finish","Q          Quit"][i],17)
