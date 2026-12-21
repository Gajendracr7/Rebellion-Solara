extends "res://district.gd"
func piece(n,p,s,c,mesh=null):
	var o=MeshInstance3D.new()
	o.position=p
	o.scale=s
	o.mesh=cube if mesh==null else mesh
	o.material_override=mat(c)
	n.add_child(o)
	return o
func human(c):
	var n=Node3D.new()
	add_child(n)
	for i in 4:
		var joint=Node3D.new()
		n.add_child(joint)
		var leg=i<2
		joint.position=Vector3((1 if i%2 else -1)*(.113 if leg else .278),.89 if leg else 1.43,0)
		if leg:
			piece(joint,Vector3(0,-.4,0),Vector3(.178,.8,.21),"222635")
			piece(joint,Vector3(0,-.80,-.04),Vector3(.2,.15,.32),"191920")
			piece(joint,Vector3(0,-.86,-.04),Vector3(.203,.05,.33),"e7d8c3")
		else:
			piece(joint,Vector3(0,-.25,0),Vector3(.15,.57,.23),c)
			piece(joint,Vector3(0,-.61,0),Vector3(.125,.18,.18),"a96746")
	piece(n,Vector3(0,1.18,0),Vector3(.46,.66,.305),c)
	piece(n,Vector3(0,1.48,0),Vector3(.43,.135,.35),"20212d")
	piece(n,Vector3(0,1.66,0),Vector3(.288,.34,.275),"ad7150")
	piece(n,Vector3(0,1.79,.012),Vector3(.31,.135,.3),"241f28")
	piece(n,Vector3(0,1.72,.126),Vector3(.31,.19,.07),"241f28")
	piece(n,Vector3(0,1.29,.159),Vector3(.46,.077,.022),"ffe2aa")
	return n
func gait(n,phase,strength):
	for i in 4:
		n.get_child(i).rotation.x=sin(phase)*strength*([1,-1,-1,1][i])
func sedan(n,c):
	var dark="181926"
	var glass="264053"
	piece(n,Vector3(0,.48,0),Vector3(1.91,.43,4.48),c)
	piece(n,Vector3(0,.78,0),Vector3(1.89,.23,4.39),c)
	piece(n,Vector3(0,.28,0),Vector3(1.9,.12,4.52),dark)
	piece(n,Vector3(0,1.084,.18),Vector3(1.68,.52,1.92),glass)
	piece(n,Vector3(0,1.116,-.916),Vector3(1.67,.09,.905),glass).rotation.x=-.67
	piece(n,Vector3(0,1.117,1.29),Vector3(1.67,.09,.932),glass).rotation.x=.66
	piece(n,Vector3(0,1.407,.18),Vector3(1.72,.105,1.76),c)
	piece(n,Vector3(0,.72,2.24),Vector3(1.82,.199,.06),dark)
	piece(n,Vector3(0,.72,2.28),Vector3(1.72,.038,.03),"+ff1620")
	piece(n,Vector3(0,.51,2.25),Vector3(.47,.16,.035),"ffd28b")
	piece(n,Vector3(0,.55,-2.25),Vector3(1.2,.36,.05),dark)
	for d in [-1,1]:
		piece(n,Vector3(d*.67,.73,2.29),Vector3(.43,.102,.026),"+ff251b")
		piece(n,Vector3(d*.68,.78,-2.234),Vector3(.44,.14,.08),"+fff7db")
		piece(n,Vector3(d*.849,1.17,.23),Vector3(.06,.5,.103),dark)
		piece(n,Vector3(d*.872,1.16,1.24),Vector3(.08,.099,.73),c).rotation.x=.68
		piece(n,Vector3(d*.95,1.04,-.72),Vector3(.29,.135,.19),c)
		piece(n,Vector3(d*.66,.24,2.248),Vector3(.24,.09,.11),"929198")
		for z in [-1.46,1.43]:
			for j in 3:
				var size=[.701,.48,.26][j]
				piece(n,Vector3(d*(.89+j*.099),.356,z),Vector3(size,.24 if j==0 else .074,size),[dark,"a8a7aa","323644"][j],CylinderMesh.new()).rotation.z=PI/2
