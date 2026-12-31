extends Node3D
# Frosted spirits bottle, intact red paper seal all the way over the cap.
func section(y1,y2,r1,r2,c):
	var b=MeshInstance3D.new()
	add_child(b)
	b.position.y=(y2+y1)*.5
	var m=CylinderMesh.new()
	m.height=y2-y1
	m.bottom_radius=r1
	m.top_radius=r2
	b.mesh=m
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(c)
	mat.roughness=.21
	mat.metallic=.16
	mat.clearcoat_enabled=true
	mat.clearcoat=.81
	b.material_override=mat

func build():
	section(.0,.014,.038,.044,"6d9199")
	section(.014,.179,.044,.044,"a4b9b3")
	section(.179,.209,.044,.018,"8faeac")
	section(.209,.291,.018,.014,"abc8bc")
	section(.043,.158,.0448,.0448,"eee1c4")
	for y in [.049,.149]:section(y,y+.004,.045,.045,"971725")
	section(.266,.304,.016,.016,"a01d1e")
	section(.3,.306,.0166,.0166,"eacc86")
	section(.251,.268,.0167,.0167,"d2b178")
	for s in [1,-1]:
		for i in 3:
			var txt=Label3D.new()
			add_child(txt)
			txt.text=["★","STALINSKA","V O D K A"][i]
			txt.font_size=40
			txt.pixel_size=[.00073,.000359,.00025][i]
			txt.position=Vector3(0,[.125,.096,.073][i],s*.0457)
			txt.rotation.y=PI if s==-1 else 0.
			txt.outline_size=0
			txt.modulate=Color("a72126") if i!=1 else Color("1b2435")
