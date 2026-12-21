extends Node3D
var mats={}
var cube=BoxMesh.new()
var batches={}
var lamps=[]
var asphalt
func mat(c):
	if not mats.has(c):
		var m=StandardMaterial3D.new()
		m.albedo_color=Color(c.trim_prefix("+"))
		if c.begins_with("+"):
			m.emission_enabled=true
			m.emission=m.albedo_color
			m.emission_energy_multiplier=1.45
			lamps.append(m)
		mats[c]=m
	return mats[c]
func block(p,s,c,r=Vector3.ZERO):
	if not batches.has(c): batches[c]=[]
	batches[c].append(Transform3D(Basis.from_euler(r)*Basis.from_scale(s),p))
func flush():
	for c in batches:
		var a=batches[c]
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=cube
		mm.instance_count=a.size()
		for i in a.size(): mm.set_instance_transform(i,a[i])
		var n=MultiMeshInstance3D.new()
		n.multimesh=mm
		n.material_override=mat(c)
		add_child(n)
	batches.clear()
func solid(p,s,body=null):
	if body==null:
		body=StaticBody3D.new()
		add_child(body)
	var col=CollisionShape3D.new()
	var shape=BoxShape3D.new()
	shape.size=s
	col.shape=shape
	col.position=p
	body.add_child(col)
func wall(p,s,c):
	block(p,s,c)
	solid(p,s)
func sign3(p,txt,size,ang):
	var l=Label3D.new()
	l.text=txt
	l.font_size=80
	l.pixel_size=size/80.0
	l.outline_size=2
	l.modulate=Color("fff0b2")
	l.position=p
	l.rotation.y=ang
	add_child(l)
func palm(x,z):
	var h=randf_range(6,11)
	var p=Vector3(x,0,z)
	solid(p+Vector3.UP*2,Vector3(.38,4,.38))
	for i in 9:
		block(p+Vector3(.24*sin(i*.32),(i+.5)*h/9,0),Vector3(.34,h/9+.02,.34),["745347","92634b"][i%2])
	for i in 11:
		var a=i*2.4
		var d=Vector3(sin(a),0,cos(a))
		var rise=randf_range(-.35,1)
		for j in 4:
			var t=j+.5
			block(p+Vector3.UP*(h+rise*t-.20*t*t)+d*t,Vector3(.69-.11*j,.12,1.22),["18483e","28634a","417845"][i%3],Vector3(atan(.4*t-rise),a,0))
func tower(x,z):
	var h=[8,12,16,20,24,32,48].pick_random()
	var p=Vector3(x,0,z)
	var c=["b86b56","d1b39a","629799","8895aa","d6cabb","997f86"].pick_random()
	wall(p+Vector3.UP*h*.5,Vector3(30,h,30),c)
	block(p+Vector3.UP*(h+1),Vector3(11,2,13),"71697a")
	for side in [-1,1]:
		for f in range(2,h,4):
			for axis in 2:
				var b=Basis(Vector3.UP,axis*PI/2)
				var mid=p+b*Vector3(0,f,side*15.05)
				block(mid,b*Vector3(28,2.15,.16) if axis==0 else Vector3(.16,2.15,28),"234051")
				block(mid+Vector3.UP*1.36,Vector3(30,.24,1.3) if axis==0 else Vector3(1.3,.24,30),"eedac3")
				for j in range(-12,14,4):
					block(mid+b*Vector3(j,0,0),Vector3(.46,2.4,.46),c)
					if randf()<.19: block(mid+b*Vector3(j+1.9,0,.1*side),Vector3(3.28,1.94,.1) if axis==0 else Vector3(.1,1.94,3.28),"+f9ba72")
		block(p+Vector3(15.6*side,3,0),Vector3(3,.23,26),["db583a","228782","cf9236"].pick_random())
func build():
	seed(3512)
	asphalt=mat("393744")
	block(Vector3(-65,-.53,0),Vector3(370,1,500),"393744")
	solid(Vector3(0,-.5,0),Vector3(500,1,500))
	for k in [-1,1]:
		solid(Vector3(-65,3,k*250),Vector3(370,8,1))
		solid(Vector3(-65+185*k,3,0),Vector3(1,8,500))
		block(Vector3(-65,0,k*249),Vector3(370,2,1),"bda996")
		block(Vector3(-65+184*k,0,0),Vector3(1,2,500),"bda996")
	for i in range(-2,3):
		for j in range(-250,250,5):
			if abs(j-round(j/100.0)*100)<9: continue
			for a in 2:
				if (a==0 and i==2) or (a==1 and j>115): continue
				var b=Basis(Vector3.UP,a*PI/2)
				var p=Vector3(i*100,0,j) if a==0 else Vector3(j,0,-i*100)
				for side in [-1,1]:
					block(p+b*Vector3(.15*side,.008,0),Vector3(.09,.012,5) if a==0 else Vector3(5,.012,.09),"eeb558")
					block(p+b*Vector3(side*7,.01,0),Vector3(.14,.01,5) if a==0 else Vector3(5,.01,.14),"dad1be")
					block(p+b*Vector3(side*3.5,.01,0),Vector3(.13,.01,2) if a==0 else Vector3(2,.01,.13),"dad1be")
					if abs(j)%100==10:
						for m in 7:
							block(p+b*Vector3(side*(m+.5),.023,0),Vector3(.56,.015,2) if a==0 else Vector3(2,.015,.56),"ddd2c3")
	for i in range(-2,2):
		for j in range(-3,3):
			var x=i*100
			var z=j*100
			var park=i==0 and j in [-2,1]
			block(Vector3(x+50,.01,z+50),Vector3(84,.07,84),"b3a7a0")
			if park: block(Vector3(x+50,.043,z+50),Vector3(74,.04,74),"598353")
			for dx in [32,68]:
				for dz in [32,68]:
					if x+dx>118: continue
					if park:
						if j==1 and dx==32 and dz==68: continue
						for u in 7:
							palm(x+dx+randi_range(-13,13),z+dz+randi_range(-13,13))
					else: tower(x+dx,z+dz)
			for side in [-1,1]:
				for dz in [16,37,61,83]:
					palm(x+10*side,z+dz)
				for dz in [25,75]:
					var p=Vector3(x+8.4*side,0,z+dz)
					block(p+Vector3.UP*3,Vector3(.14,6,.14),"263145")
					block(p+Vector3(-side,6,0),Vector3(2.2,.14,.14),"263145")
					block(p+Vector3(-2*side,5.9,0),Vector3(1,.12,.44),"+ffdd96")
	for z in range(-190,200,100):
		sign3(Vector3(-16.28,4.8,z+22),["M O T E L","S O L A R A","D I N E R","R I V I E R A"][(z+190)/100],1.1,PI/2)
	for z in range(114,190,10):
		block(Vector3(12,.072,z),Vector3(7,.03,.13),"ece2c6")
	wall(Vector3(27,3,165),Vector3(.5,6,18),"37425a")
	for z in [156,174]: wall(Vector3(21,3,z),Vector3(12,6,.5),"2e6770")
	wall(Vector3(21,6,165),Vector3(13,.5,19),"213045")
	block(Vector3(21,.084,165),Vector3(13,.05,18),"77727a")
	block(Vector3(14.45,5,165),Vector3(.28,1.7,19),"bf4730")
	sign3(Vector3(14.27,5,165),"0 7    /    C O A S T   G A R A G E",.88,-PI/2)
	for z in [159,165,171]:
		block(Vector3(21,5.7,z),Vector3(9,.1,.25),"+fff5d8")
		wall(Vector3(26,1,z),Vector3(1.4,2,3),"a93b33")
	for i in 140:
		block(Vector3(randf_range(125,380),-.5,randf_range(-255,255)),Vector3(randf_range(2,19),.1,.38),"70b3bd")
	block(Vector3(340,-1.1,0),Vector3(442,1,1500),"267786")
	for i in 70:
		var p=Vector3(randf_range(-355,116),0,[-1,1].pick_random()*randf_range(295,390))
		var h=randf_range(30,134)
		block(p+Vector3.UP*h*.5,Vector3(26,h,25),"575372")
		block(p+Vector3.UP*h,Vector3(16,6,15),"494b65")
		block(p+Vector3.UP*(h+6),Vector3(.45,12,.45),"343954")
	flush()
