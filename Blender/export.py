sc.frame_set(1)
bpy.context.view_layer.update()
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        region=area.spaces.active.region_3d
        region.view_perspective='CAMERA';region.view_camera_zoom=8
        area.spaces.active.overlay.show_overlays=False
        area.spaces.active.shading.color_type='MATERIAL'
        area.spaces.active.shading.light='STUDIO'
        area.spaces.active.shading.show_cavity=True
        area.spaces.active.shading.cavity_type='BOTH'
        area.spaces.active.shading.type='MATERIAL'
        area.spaces.active.shading.use_scene_lights=True
        area.spaces.active.shading.use_scene_world=True
# Convert sign lettering to geometry for portability, keep editable source in generator.
bpy.ops.object.select_all(action='DESELECT')
for ob in list(sc.objects):
    if ob.type=='FONT':
        ob.select_set(True);bpy.context.view_layer.objects.active=ob
bpy.ops.object.convert(target='MESH')
bpy.ops.object.select_all(action='DESELECT')
bpy.data.fonts.remove(font,do_unlink=True)
if "Pendul" in cols:exec((root/"Blender"/"pendula.py").read_text(encoding="utf-8-sig"))
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(root/'Blender'/'Hanul-lui-Purcar.blend'),compress=True)
print('Hanul',len(sc.objects),len(sc.collection.children),len(bpy.data.images),flush=True)
if "Pendul" in cols:
    arm.animation_data_clear()
    for b in arm.pose.bones:b.rotation_euler=(0,0,0)
    bpy.context.view_layer.update()
# Godot version. Keep ceramic cups as independent objects. Batch only in the export copy.
for m in bpy.data.materials:
    if m.node_tree:
        for node in m.node_tree.nodes:
            if node.type=='BSDF_PRINCIPLED':
                for key in ['Base Color','Normal']:
                    for lk in list(node.inputs[key].links):
                        if lk.from_node.type not in ['TEX_IMAGE','NORMAL_MAP']:m.node_tree.links.remove(lk)
    if m.name in ['Brâu','Alamă','Poleială']:m.metallic=.4
# Build export-only objects. A single dependency graph evaluation preserves
# each bevel/solidify and avoids repeatedly updating 20k objects on join.
import bmesh
from array import array
dg=bpy.context.evaluated_depsgraph_get()
out=bpy.data.collections.new("Export")
result=[]
for c in cols.values():
    if c.name[:2] in ['11','12']:continue
    group=[o for o in c.objects if o.type in ('MESH','CURVE') and o!=actor]
    if not group:continue
    bm=bmesh.new()
    bm.loops.layers.uv.new("UVMap")
    palette=[]
    for o in group:
        ev=o.evaluated_get(dg)
        temp=ev.to_mesh()
        if not temp or not len(temp.polygons):
            ev.to_mesh_clear()
            continue
        temp.transform(o.matrix_world)
        if temp.uv_layers:temp.uv_layers.active.name='UVMap'
        material=temp.materials[0]
        if material not in palette:palette.append(material)
        slot=palette.index(material)
        if slot:
            temp.polygons.foreach_set('material_index',array('i',[slot])*len(temp.polygons))
            assert temp.polygons[0].material_index==slot
        bm.from_mesh(temp)
        ev.to_mesh_clear()
    data=bpy.data.meshes.new(c.name+" • export")
    for m in palette:data.materials.append(m)
    bm.to_mesh(data);bm.free()
    data.update()
    ob=bpy.data.objects.new(c.name+" • joint",data)
    out.objects.link(ob)
    result.append((ob,c.name))
sc.collection.children.link(out)
bpy.context.view_layer.update()
for ob,name in result:
    other=bpy.data.objects.get(name)
    if other:other.name=name+' • sursă'
    ob.name=name
    center=Vector(pivots.get(name,(Vector(ob.bound_box[0])+Vector(ob.bound_box[6]))*.5))
    ob.data.transform(Matrix.Translation(-center))
    ob.location=center
    ob.select_set(True)
bpy.context.view_layer.objects.active=result[0][0]
bpy.context.view_layer.update()
print('Mesh batches',len(result),flush=True)
bpy.ops.export_scene.gltf(filepath=str(root/'Decor'/'Hanul-lui-Purcar.glb'),export_format='GLB',use_selection=True,export_animations=False,export_materials='EXPORT',export_yup=True,export_apply=True,export_extras=False)
print('EXPORT OK',flush=True)
