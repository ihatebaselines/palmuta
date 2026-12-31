import bpy
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
sc=bpy.context.scene
assert len([i for i in bpy.data.images if i.packed_file])==9
assert len([k for k in sc.objects if k.name.startswith('Băutură')])==3
actor=sc.objects['Purcar v2']
for fr in (1,61,121):
    sc.frame_set(fr);dg=bpy.context.evaluated_depsgraph_get()
    cam=sc.camera
    look=cam.location-actor.location
    look.z=0;look.normalize()
    normal=(actor.matrix_world.to_3x3()@Vector((0,-1,0))).normalized()
    print('SHOT',fr,cam.name,normal.dot(look))
    assert normal.dot(look)>.999
    for name in ['Băutură','01-chelnerul','cupa-A','Purcar v2']:
        o=sc.objects[name]
        pt=o.matrix_world.translation.copy()
        p=world_to_camera_view(sc,cam,pt)
        orig=cam.location
        hit,pos,n,i,ob,mat=sc.ray_cast(dg,orig,(pt-orig).normalized())
        print(name,round(p.x,2),round(p.y,2),ob.name if ob else None)
        if fr==1:assert 0<p.x<1 and 0<p.y<1
        if fr==61 and name!='Purcar v2':assert 0<p.x<1 and 0<p.y<1
    if fr==61:
        for unit in sc.objects:
            if unit.name in ['04-carafa','02-cioburi-cu-noroc','01-chelnerul','cupa-A','pica-7','caro-7','00-verso','verso']:
                for v in unit.data.vertices:
                    pp=world_to_camera_view(sc,cam,unit.matrix_world@v.co)
                    assert 0<pp.x<1 and 0<pp.y<1,(unit.name,pp)
print('CONTROL OK')