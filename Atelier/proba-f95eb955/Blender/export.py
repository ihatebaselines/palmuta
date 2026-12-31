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
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(root/'Blender'/'Hanul-Ancutei.blend'),compress=True)
print('Hanul',len(sc.objects),len(sc.collection.children),len(bpy.data.images),flush=True)
# Godot version. Keep ceramic cups as independent objects. Batch only in the export copy.
for m in bpy.data.materials:
    if m.node_tree:
        for node in m.node_tree.nodes:
            if node.type=='BSDF_PRINCIPLED':
                for key in ['Base Color','Normal']:
                    for lk in list(node.inputs[key].links):
                        if lk.from_node.type!='TEX_IMAGE':m.node_tree.links.remove(lk)
    if m.name in ['Brâu','Alamă','Poleială']:m.metallic=.4
def selected(objs):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:o.select_set(True)
    bpy.context.view_layer.objects.active=objs[0]
objs=[o for o in sc.objects if o.type in ['CURVE','MESH'] and o!=actor]
selected(objs)
bpy.ops.object.convert(target='MESH')
for c in list(cols.values()):
    if c.name[:2] in ['11','12']:continue
    group=[o for o in c.objects if o.type=='MESH']
    if not group:continue
    selected(group)
    if len(group)>1:bpy.ops.object.join()
    ob=bpy.context.view_layer.objects.active
    ob.name=c.name
    bpy.ops.object.transform_apply(location=False,rotation=True,scale=True)
    bpy.ops.object.origin_set(type='ORIGIN_GEOMETRY',center='BOUNDS')
selected([o for o in sc.objects if o.type=='MESH' and o!=actor])
bpy.ops.export_scene.gltf(filepath=str(root/'Decor'/'Hanul-Ancutei.glb'),export_format='GLB',use_selection=True,export_animations=False,export_materials='EXPORT',export_yup=True,export_apply=True,export_extras=False)
print('EXPORT OK',flush=True)
