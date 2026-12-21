extends "res://models.gd"
const HOME=Vector3(5.3,.02,165)
const PICK=Vector3(6,.02,-150)
var hero=CharacterBody3D.new()
var car=CharacterBody3D.new()
var actor
var guest
var cam=Camera3D.new()
var sun=DirectionalLight3D.new()
var env=Environment.new()
var skyshader=ShaderMaterial.new()
var drops=CPUParticles3D.new()
var hud=preload("res://hud.gd").new()
var audio=preload("res://sound.gd").new()
var marker
var cars=[]
var peds=[]
var yaw=0.
var pitch=.19
var driving=false
var speed=0.
var steer=0.
var stage=0
var money=0
var hour=17.45
var wet=false
var timer=0.
var notice=""
var stats=false
var stopped=false
var clock=0.
var stride=0.
var savefile="user://solara1.json"
func _ready():
	build()
	add_child(hero)
	solid(Vector3(0,.91,0),Vector3(.56,1.82,.48),hero)
	hero.position=HOME+Vector3(-2,0,1.5)
	actor=human("c34f32")
	add_child(car)
	car.position=HOME
	solid(Vector3(0,.75,0),Vector3(1.98,1.48,4.54),car)
	sedan(car,"db4831")
	guest=human("ffbc31")
	guest.position=PICK+Vector3(3,0,0)
	marker=piece(self,PICK,Vector3(.34,.34,.34),"+ffbd32")
	marker.rotation.z=PI/4
	for i in 12:
		var bus=AnimatableBody3D.new()
		bus.sync_to_physics=false
		add_child(bus)
		solid(Vector3(0,.8,0),Vector3(2,1.5,4.6),bus)
		sedan(bus,["338b91","ded8c6","3e5778","bf7833"].pick_random())
		var lane=1 if i%2==0 else -1
		bus.position=Vector3([0,-100,100][i%3]+lane*1.88,.04,-210+i*39)
		bus.rotation.y=0 if lane==1 else PI
		cars.append(bus)
	for i in 32:
		var n=human(["64669e","3f8187","b13c45","ebce9d"].pick_random())
		n.position=Vector3((11.5+i%3)*(1 if i%2==0 else -1),.07,-192+i*12)
		peds.append(n)
	add_child(cam)
	cam.fov=64
	cam.far=650
	cam.near=.07
	cam.current=true
	add_child(sun)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=76
	sun.light_color=Color("ffd0a1")
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	skyshader.shader=preload("res://horizon.gdshader")
	env.sky.sky_material=skyshader
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("d7dcff")
	env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled=true
	env.fog_sky_affect=.06
	cam.environment=env
	add_child(drops)
	drops.amount=1450
	drops.lifetime=.78
	drops.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	drops.emission_box_extents=Vector3(11,1,11)
	drops.direction=Vector3(-.1,-1,0)
	drops.spread=3
	drops.initial_velocity_min=20
	drops.initial_velocity_max=22
	drops.mesh=BoxMesh.new()
	drops.mesh.size=Vector3(.012,.34,.012)
	drops.material_override=mat("b9cede")
	drops.emitting=false
	add_child(audio)
	hud.g=self
	add_child(hud)
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	light()
	view(1)
	if "--photo" in OS.get_cmdline_user_args():
		for j in 3:
			for k in 5: await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("user://shot%d.png"%j)
			use_car()
			if j==1:
				hour=21
				wet=true
				light()
		get_tree().quit()
func light():
	var a=sin((hour-6)*PI/12.)
	var bright=smoothstep(-.23,.15,a)
	skyshader.set_shader_parameter("altitude",a)
	skyshader.set_shader_parameter("daylight",bright)
	skyshader.set_shader_parameter("storm",float(wet))
	sun.rotation=Vector3(-max(.27,abs(a)*1.38),.23 if hour>12 else 3.37,0)
	sun.light_energy=(.14+bright*.71)*(.43 if wet else 1.)
	env.ambient_light_energy=.21+.39*bright
	env.fog_light_color=Color("1c2342").lerp(Color("acbace") if wet else Color("ffceb7"),bright)
	env.fog_density=.007 if wet else .0021
	asphalt.albedo_color=Color("1d2430") if wet else Color("393744")
	asphalt.roughness=.13 if wet else .88
	drops.emitting=wet
func subject():
	return car if driving else hero
func target():
	if not driving: return car.position
	return PICK if stage==0 else HOME
func task():
	return ["Pick up Nila","Return to Coast Garage","Complete  /  Free drive"][stage]
func hint():
	if not driving: return "Your car"
	return ["North promenade","Garage entrance","Coast Garage"][stage]
func prompt():
	if not driving: return "[ F ]    Enter the sedan" if hero.position.distance_to(car.position)<4.4 else ""
	if car.position.distance_to(target())<10 and stage<2:
		if abs(speed)>1.: return "Hold SPACE to stop"
		return "[ E ]    Pick up Nila" if stage==0 else "[ E ]    Finish rescue"
	return ""
func flash(s):
	timer=2.4
	notice=s
func interact():
	if not driving or abs(speed)>1 or car.position.distance_to(target())>=10: return
	if stage==0:
		stage=1
		guest.visible=false
		flash("Nila aboard   /   Turn around and drive south")
	elif stage==1:
		stage=2
		money+=350
		guest.position=Vector3(16,.13,165)
		guest.visible=true
		flash("Last Light complete    + $350")
		save_game(false)
func use_car():
	if driving:
		if abs(speed)>1: return flash("Stop first")
		for side in [-1,1]:
			var delta_pos=car.basis.x*side*2
			if car.test_move(car.transform,delta_pos): continue
			hero.position=car.position+delta_pos+Vector3.UP*.18
			hero.velocity=Vector3.ZERO
			hero.get_child(0).disabled=false
			driving=false
			speed=0
			break
		if driving: flash("Both doors blocked")
	elif hero.position.distance_to(car.position)<4.4:
		driving=true
		hero.get_child(0).disabled=true
		yaw=car.rotation.y
	actor.visible=not driving
func save_game(report=true):
	var data=[1,hero.position,car.position,car.rotation.y,driving,hour,wet,stage,money]
	var f=FileAccess.open(savefile+".tmp",FileAccess.WRITE)
	if not f: return flash("Save failed")
	f.store_string(var_to_str(data))
	f.close()
	if FileAccess.file_exists(savefile): DirAccess.copy_absolute(savefile,savefile+".bak")
	if DirAccess.rename_absolute(savefile+".tmp",savefile)!=OK: return flash("Save failed")
	if report: flash("Progress saved")
func restore():
	for path in [savefile,savefile+".bak"]:
		if not FileAccess.file_exists(path): continue
		var d=str_to_var(FileAccess.get_file_as_string(path))
		if not d is Array or d.size()!=9 or d[0]!=1: continue
		if not d[1] is Vector3 or not d[2] is Vector3 or not d[7] in [0,1,2]: continue
		hero.position=d[1]
		car.position=d[2]
		car.rotation.y=d[3]
		driving=d[4]
		hour=d[5]
		wet=d[6]
		stage=d[7]
		money=d[8]
		guest.visible=stage!=1
		guest.position=Vector3(16,.13,165) if stage==2 else PICK+Vector3(3,0,0)
		hero.get_child(0).disabled=driving
		actor.visible=not driving
		hero.velocity=Vector3.ZERO
		yaw=car.rotation.y
		speed=0
		light()
		return flash("Progress loaded")
	flash("No valid save yet")
func _input(e):
	if e is InputEventMouseMotion and not stopped:
		yaw-=e.relative.x*.003
		pitch=clamp(pitch+e.relative.y*.002,-.05,1.)
	if not e is InputEventKey or not e.pressed or e.echo: return
	match e.keycode:
		KEY_ESCAPE:
			stopped=not stopped
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if stopped else Input.MOUSE_MODE_CAPTURED
		KEY_Q:
			if stopped: get_tree().quit()
		KEY_F11: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
		KEY_F3: stats=not stats
		KEY_M: AudioServer.set_bus_mute(0,not AudioServer.is_bus_mute(0))
		KEY_F5: save_game()
		KEY_F9: restore()
		KEY_C:
			car.position=HOME
			car.rotation.y=0
			hero.position=HOME+Vector3(-2,0,1.5)
			speed=0
			yaw=0
		KEY_N:
			if stage==2:
				stage=0
				guest.position=PICK+Vector3(3,0,0)
	if not stopped:
		match e.keycode:
			KEY_F: use_car()
			KEY_E: interact()
			KEY_R:
				wet=not wet
				light()
			KEY_T:
				hour=fmod(hour+4,24)
				light()
			KEY_SPACE:
				if not driving and hero.is_on_floor(): hero.velocity.y=5.2
	hud.queue_redraw()
func key(k): return float(Input.is_key_pressed(k))
func drive(dt,gas,turn,brake):
	var grip=.64 if wet else 1.
	if brake: speed=move_toward(speed,0,14*grip*dt)
	elif gas==0: speed=move_toward(speed,0,(1.65+.004*speed*speed)*dt)
	else: speed=clamp(speed+gas*dt*(11 if gas*speed<0 else 6.7)*grip,-10,33)
	steer=move_toward(steer,turn,dt*4.3)
	var old=car.rotation.y
	car.rotation.y+=steer*clamp(speed*.219,-2.04,2.04)*grip*dt
	if car.test_move(car.transform,Vector3.ZERO): car.rotation.y=old
	var hit=car.move_and_collide(-car.basis.z*speed*dt)
	if hit: speed=0
	if abs(speed)>1: yaw=lerp_angle(yaw,car.rotation.y,min(1.,dt*4.5))
func view(dt):
	var p=subject().position+Vector3.UP*(1.58 if driving else 1.42)
	var v=Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))
	var end=p+v*(7.45 if driving else 4.1)+Vector3.UP*(.72 if driving else .16)
	var q=PhysicsRayQueryParameters3D.create(p,end,1,[subject().get_rid()])
	var hit=get_world_3d().direct_space_state.intersect_ray(q)
	if hit: end=hit.position+hit.normal*.18
	cam.position=end
	cam.look_at(p-v*1.5)
	drops.position=p+Vector3.UP*12
	marker.position=target()+Vector3.UP*(2.55+sin(clock*3)*.16)
	marker.rotation=Vector3(0,clock*1.7,PI/4)
	marker.visible=not driving or stage<2
func _physics_process(dt):
	if stopped: return
	clock+=dt
	timer-=dt
	hour=fmod(hour+dt*.007,24)
	if Engine.get_physics_frames()%15==0: light()
	var gas=key(KEY_W)-key(KEY_S)
	var turn=key(KEY_A)-key(KEY_D)
	var walk=0.
	if driving: drive(dt,gas,turn,key(KEY_SPACE)>0)
	else:
		var aim=Vector3(-turn,0,-gas).normalized().rotated(Vector3.UP,yaw)*(7 if key(KEY_SHIFT) else 3.8)
		var h=Vector3(hero.velocity.x,0,hero.velocity.z).move_toward(aim,dt*20)
		hero.velocity=h+Vector3.UP*(hero.velocity.y-13*dt)
		hero.move_and_slide()
		actor.position=hero.position
		walk=h.length()
		stride+=dt*walk*2.65
		if walk>.05: actor.rotation.y=lerp_angle(actor.rotation.y,atan2(-h.x,-h.z),dt*12)
		gait(actor,stride,min(.84,walk*.14))
	for n in cars:
		if not n.test_move(n.transform,-n.basis.z*5):
			n.position-=n.basis.z*dt*8.
			if abs(n.position.z)>238: n.position.z*=-.99
	for i in peds.size():
		var n=peds[i]
		n.position.z=-200+i*12+sin(clock*.07+i)*21
		n.rotation.y=PI if cos(clock*.07+i)>0 else 0.
		gait(n,clock*6+i,.35)
	audio.mix_audio(driving,abs(speed),wet,walk)
	view(dt)
	hud.queue_redraw()
