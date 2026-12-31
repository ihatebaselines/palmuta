# Rigid clockwork. One rotation per axle. Local Y of each bone points up.
keys=("Orar","Minutar","Secundar","Pendul")
rig=bpy.data.armatures.new("Ceasornic")
arm=bpy.data.objects.new("Mecanism",rig)
sc.collection.objects.link(arm)
bpy.context.view_layer.objects.active=arm
arm.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
for name in keys:
    bone=rig.edit_bones.new(name)
    bone.head=pivots[name]
    bone.tail=bone.head+Vector((0,0,.115 if name!="Pendul" else -.41))
    bone.align_roll(Vector((0,-1 if name!="Pendul" else 1,0)))
bpy.ops.object.mode_set(mode='OBJECT')
for name in keys:
    m=arm.pose.bones[name]
    m.rotation_mode='XYZ'
    for piece in cols[name].objects:
        world=piece.matrix_world.copy()
        piece.parent=arm
        piece.parent_type="BONE"
        piece.parent_bone=name
        piece.matrix_parent_inverse=(arm.matrix_world @ m.matrix @ Matrix.Translation((0,m.length,0))).inverted()
        piece.matrix_basis=world
    for frame in range(1,242,3):
        t=(frame-1)/24
        seconds=11*3600+10*60+t
        delta=.18*sin(t*pi) if name=="Pendul" else -2*pi*(seconds/{"Orar":43200,"Minutar":3600,"Secundar":60}[name])
        m.rotation_euler.x=delta
        m.keyframe_insert(data_path="rotation_euler",frame=frame)
sc.frame_end=241
sc.frame_set(1)
bpy.context.view_layer.update()
arm.select_set(False)
