extends SceneTree
func _initialize(): call_deferred("check")
func check():
	var g=load("res://Street.tscn").instantiate()
	root.add_child(g)
	for i in 5: await physics_frame
	g.set_physics_process(false)
	g.use_car()
	for i in 60: g.drive(1./60,1,0,false)
	var dry=g.speed
	g.speed=0
	g.wet=true
	for i in 60: g.drive(1./60,1,0,false)
	assert(g.speed<dry)
	print("60 ticks dry ",dry," wet ",g.speed)
	g.wet=false
	g.car.position=g.PICK
	g.speed=0
	for i in 300:
		g.drive(1./60,1,1,false)
		if abs(g.car.rotation.y)>2.94: break
	print("Turn ",g.car.rotation_degrees.y," at ",g.car.position)
	assert(abs(g.car.rotation.y)>2.94)
	for i in 90: g.drive(1./60,0,0,true)
	assert(g.speed==0)
	print("PASS U-turn and braking")
	quit()
