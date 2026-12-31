extends SceneTree
var h
var errors=0
func _init():
	OS.set_environment("PALMUTA_TEST","1")
	call_deferred("go")
func walk(x,z,level=999.):
	var c=h.player
	for j in 590:
		var step=Vector3(x-c.position.x,0,z-c.position.z)
		if step.length()<.012:
			if level!=999. and abs(c.position.y-level)>.041:
				printerr("LEVEL ",c.position," ",level)
				return false
			return true
		var b=c.move_and_collide(step.limit_length(.048))
		var y=h.at(c.position.x,c.position.z)
		if abs(y-c.position.y)>.081:
			printerr("JUMP ",c.position," ->",y)
			return false
		c.position.y=y
		if b:
			var shape=h.get_node("Obstacole").get_child(b.get_collider_shape_index())
			printerr("HIT ",c.position," going to ",x," ",z," collider ",shape.position," ",shape.shape.size)
			return false
	return false
func check(v,n):
	if not v:
		errors+=1
		printerr("FAIL ",n)
	else:print("OK ",n)
func look(k):
	h.walk_camera()
	h.cam.look_at(h.TARGETS[k][0])
	h.focus_world()
	if h.target!=k:printerr("prompt ",k," got ",h.target," at ",h.player.position)
	return h.target==k
func spawn(x,y,z):
	h.travel_to(Vector3(x,y,z),0,0)
func go():
	h=load("res://main.tscn").instantiate()
	root.add_child(h)
	await physics_frame
	h.start(false)
	h.finish_intro()
	h.set_physics_process(false)
	h.data.keys=["Martor","Avariție"]
	for k in ["Dop","Arhiva","Zavor","UsaDoi","Intrare","Baie"]:h.door(k,true,true)
	for j in 8:
		h.door("UsaDoi" if j==1 else "Usa"+str(j+1),true,true)
		h.door("Dus"+str(j+1),true,true)
	await physics_frame
	await physics_frame
	check(walk(0,5.91,0) and walk(5.526,5.91,0) and look("Funie") and walk(7.46,5.91) and walk(0,5.91) and walk(0,7) and look("Poarta") and walk(0,2.4),"stable courtyard")
	for k in [-1,1]:
		spawn(0,0,2.994)
		if k<0:
			check(walk(-1.591,2.88) and walk(-1.624,1.485) and walk(-1.686,-.87) and walk(-4.326,-.946) and walk(-6.134,-.498) and walk(-6.06,1.204) and walk(-7.851,1.231),"west access via hearth")
		else:check(walk(.86,1.53) and look("Sah") and walk(2.79,1.53) and walk(3.88,2.931) and walk(7.85,2.931),"east access via chess")
		check(walk(k*7.85,-6.2,3.6) and walk(0,-6.26,3.6) and walk(k*7.85,-6.2) and walk(k*7.85,1.14 if k<0 else 1.4,0),"stairs "+str(k))
	for k in 8:
		var x=-10.5+3*k
		spawn(0,3.6,-6.23)
		var shift=-1 if k%2==0 else 1
		var path=x+shift*.407
		check(walk(x,-6.22) and walk(x,-8.769) and walk(path,-9.244) and walk(path,-12.068,3.6),"room "+str(k+1))
		check(look("Tablou"+str(k+1)),"painting "+str(k+1))
		if k in [1,2,7]:check(look({1:"Punga",2:"Potir",7:"Inel"}[k]),"relic "+str(k+1))
		check(walk(path,-12.879) and walk(x-.729,-12.889) and walk(x-.729,-14.424) and walk(x,-14.545) and walk(x,-16.313),"ensuite "+str(k+1))
		check(look("Salt"+str(k+1)),"bath window "+str(k+1))
		if k==0:check(walk(x,-19.7,3.6) and look("Carte") and walk(x,-16.1,3.6),"register")
		check(walk(x,-14.545) and walk(x-.729,-14.424) and walk(x-.729,-12.889) and walk(path,-12.879) and walk(path,-9.244) and walk(x,-8.769) and walk(x,-6.21,3.6),"return "+str(k+1))
	spawn(-10.805,3.6,-6.201)
	check(walk(-10.99,-.831) and walk(-12.98,-.831,3.6) and walk(-10.971,-.85) and walk(-10.969,-6.1),"prison")
	spawn(0,0,2.491)
	check(walk(-2.51,2.46) and walk(-10.92,2.46,-3.2),"down")
	check(walk(-13,2.46) and look("Lavoar") and walk(-13,.287) and walk(-13,2.46) and walk(-10.94,2.46),"bath in+out")
	check(walk(-10.94,10.31) and walk(-10.94,14.88) and look("Taraf") and walk(-7,15.57) and walk(-7,19.86) and look("Aur") and walk(-7,15.4),"cellar and secret")
	spawn(-11.,-3.2,14.91)
	check(walk(-14.18,15.803) and look("Rezerva") and walk(-10.943,15.031) and walk(-10.917,2.48) and walk(-3.002,2.43,0),"reserve and return")
	spawn(0,0,1.882)
	check(look("Purcar") and walk(1.331,1.09) and look("Vasile") and walk(1.298,-.971) and look("Ancuta") and walk(1.751,-1.248) and walk(2.77,-1.34) and look("Lada"),"game rob i bar coffer")
	spawn(4.32,0,-.726)
	check(look("Bora"),"Bora")
	spawn(-1.423,0,.817)
	check(look("Ion") and walk(-1.437,-.88) and walk(-2.836,-.79) and look("Cișmea"),"west and tap")
	for k in range(1,9):
		h.data.vow=k
		h.back_in_room()
		h.focus_world()
		check(h.target=="Salt"+str(k) and not h.doors[h.room_id(k)],"retry "+str(k)+" got "+h.target)
		h.data.vow=0
		h.data.bronze=true
		var id=h.room_id(k)
		spawn(-10.5+(k-1)*3.,3.6,-9.6)
		check(look(id),"closed door from inside "+str(k))
		h.visit(id)
		h.select(1)
		h.select(0)
		await create_timer(.48).timeout
		check(h.data.vow==k and not h.data.bronze and not h.doors[id],"pledge closed "+str(k))
	print("FAILURES ",errors)
	h.queue_free()
	await create_timer(.2).timeout
	quit(errors)
