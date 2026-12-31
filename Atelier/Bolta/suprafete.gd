extends SceneTree
# Bake the current Blender export into shared native resources. Bind by the
# authored name exactly once. No material indices survive in the saved scenes.
const OUT="res://Decor/Geometrie/"
const SPECIAL={
	"Furtună":preload("res://Decor/Interior.tres"),
	"Fereastră":preload("res://Decor/Exterior.tres"),
	"Stergar":preload("res://Decor/Stergar.tres")
}
var errors=0
var count={}
var palette={}
func assign(src):
	var key=src.resource_name
	if key in SPECIAL:
		count[key]=count.get(key,0)+1
		return SPECIAL[key]
	if src not in palette:
		var mat=src.duplicate()
		mat.resource_name=key
		var path=OUT+"M_"+key.validate_filename()+".res"
		for file in DirAccess.get_files_at(OUT):
			if file.begins_with("M_") and file.substr(6)==key.validate_filename()+".res":
				path=OUT+file
				break
		if ResourceSaver.save(mat,path,ResourceSaver.FLAG_COMPRESS)!=OK:errors+=1
		palette[src]=load(path)
	return palette[src]

func bake(x,key):
	var data=x.mesh.duplicate()
	data.resource_name=key
	for i in data.get_surface_count():
		var base=data.surface_get_material(i)
		if base:data.surface_set_material(i,assign(base))
	var path=OUT+key+".res"
	if ResourceSaver.save(data,path,ResourceSaver.FLAG_COMPRESS)!=OK:errors+=1
	x.mesh=load(path)
	if not x.mesh:errors+=1

func _init():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var room=preload("res://Decor/Hanul-lui-Purcar.glb").instantiate()
	var native=Node3D.new()
	native.name="Hanul"
	for x in room.get_children():
		if not x is MeshInstance3D:continue
		var instance=MeshInstance3D.new()
		instance.name=x.name
		instance.transform=x.transform
		instance.mesh=x.mesh
		if x.name in ["Bolta","Bai","GunoiNicu","Fierarie","Orar","Minutar","Secundar","Pendul","Dop","RoataZavor"] or not FileAccess.file_exists(OUT+str(x.name)+".res"):
			bake(instance,x.name)
		else:
			instance.mesh=load(OUT+str(x.name)+".res")
			for i in instance.mesh.get_surface_count():
				var mat=instance.mesh.surface_get_material(i)
				for k in SPECIAL:
					if mat==SPECIAL[k]:count[k]=count.get(k,0)+1
		if x.name=="GunoiNicu":
			instance.position=Vector3(-14.566,-3.198,-.58)
			instance.hide()
		native.add_child(instance)
		instance.owner=native
	for k in SPECIAL:
		if not count.has(k):errors+=1
	var output=PackedScene.new()
	if output.pack(native)!=OK or ResourceSaver.save(output,"res://Decor/Hanul.tscn")!=OK:errors+=1
	var item=preload("res://Recuzita/Somes.glb").instantiate()
	bake(item.find_children("*","MeshInstance3D",true,false)[0],"SomesVotka")
	print("MESHES ",native.get_child_count()," MATERIALS ",palette.size()," BY NAME ",count," ERRORS ",errors)
	item.free()
	room.free()
	native.free()
	quit(errors)
