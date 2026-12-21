extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var g=load("res://Street.tscn").instantiate()
	root.add_child(g)
	g.savefile="user://test.data"
	for i in 10: await physics_frame
	assert(g.hero.is_on_floor())
	g.use_car()
	assert(g.driving)
	g.set_physics_process(false)
	for leg in 2:
		for i in 2000:
			var left=g.car.position.distance_to(g.target())
			g.drive(1./60,1,0,left<g.speed*g.speed/28+2)
			if left<5 and g.speed<.9: break
		print("Arrival ",g.car.position," speed ",g.speed)
		g.interact()
		assert(g.stage==leg+1)
		g.speed=0
		g.car.rotation.y=PI
	assert(g.money==350)
	g.money=0
	g.restore()
	assert(g.money==350)
	g.use_car()
	assert(not g.driving)
	g.wet=true
	g.light()
	assert(g.drops.emitting)
	print("PASS ground, driving, two objectives, reward, save/load, exit, rain")
	quit()
