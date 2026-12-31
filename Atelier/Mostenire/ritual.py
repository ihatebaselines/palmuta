"""Run with Blender 5.2 --background --factory-startup --python ritual.py."""
import bpy
import math
from pathlib import Path
from mathutils import Vector

HERE = Path(__file__).resolve().parent
OUT = HERE.parents[1] / "Tarot" / "Evolutii"
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
sc.render.fps = 30
sc.frame_start, sc.frame_end = 1, 88
sc.render.resolution_x, sc.render.resolution_y = 1280, 720
sc.render.engine = 'CYCLES'
sc.cycles.samples = 12
sc.world = bpy.data.worlds.new("Seara")
sc.world.color = (.025, .014, .012)
art = bpy.data.images.load(str(OUT / 'pecete.png'))
art.pack()

def paper(name, left, burn=False):
    # Blender XY maps to X,-Z on the counter. UV0 stays fixed on the paper.
    nx, ny = 24, 40
    uv = [(i/nx, j/ny) for j in range(ny+1) for i in range(nx+1)]
    pts = [((u-.5)*.184, (v-.5)*.303, 0) for u, v in uv]
    quads = [(a,a+1,a+nx+2,a+nx+1) for j in range(ny) for i in range(nx) for a in [j*(nx+1)+i]]
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(pts, [], quads)
    layer = mesh.uv_layers.new(name="Tipar")
    for p in mesh.polygons:
        p.use_smooth = True
        for li in p.loop_indices:
            layer.data[li].uv = uv[mesh.loops[li].vertex_index]
    obj = bpy.data.objects.new(name, mesh)
    sc.collection.objects.link(obj)
    # Editable preview material. Godot replaces this with the localized artwork.
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    tree = mat.node_tree
    tree.nodes.clear()
    def node(t,x,y):
        item=tree.nodes.new('ShaderNode'+t)
        item.location=(x,y)
        return item
    link = tree.links.new
    coord=node('TexCoord', -1100, 0)
    coords=node('Mapping',-890,280)
    coords.inputs['Location'].default_value=((77 if left else 630)/art.size[0],1-940/art.size[1],0)
    coords.inputs['Scale'].default_value=(550/art.size[0],940/art.size[1],1)
    link(coord.outputs['UV'],coords.inputs['Vector'])
    ink=node('TexImage',-660,300)
    ink.image = art
    link(coords.outputs[0],ink.inputs[0])
    bs=node('BsdfDiffuse',-250,300)
    link(ink.outputs['Color'],bs.inputs['Color'])
    shader=bs.outputs[0]
    opacity=ink.outputs['Alpha']
    if burn:
        noise=node('TexNoise',-900,-150)
        noise.inputs['Scale'].default_value=7
        noise.inputs['Detail'].default_value=5
        link(coord.outputs['UV'],noise.inputs[0])
        incline=node('VectorMath',-890,-530)
        incline.operation='DOT_PRODUCT'
        incline.inputs[1].default_value=(.16,.84,0)
        link(coord.outputs['UV'],incline.inputs[0])
        value=node('Math',-595,-180)
        value.operation='MULTIPLY_ADD'
        link(noise.outputs[0],value.inputs[0])
        value.inputs[1].default_value=.31
        link(incline.outputs['Value'],value.inputs[2])
        threshold=node('Math',-410,-180)
        threshold.operation='SUBTRACT'
        link(value.outputs[0],threshold.inputs[0])
        for frame, x in [(13,1.35),(26,.87),(40,.49),(52,-.04)]:
            threshold.inputs[1].default_value=x
            threshold.inputs[1].keyframe_insert('default_value', frame=frame)
        heat=node('MapRange',-200,-150)
        heat.inputs[1].default_value=-.065
        heat.inputs[2].default_value=0
        link(threshold.outputs[0],heat.inputs[0])
        fire=node('Emission',0,40)
        fire.inputs[0].default_value=(1,.16,.008,1)
        fire.inputs[1].default_value=6
        mix=node('MixShader',210,245)
        link(heat.outputs[0],mix.inputs[0])
        link(shader,mix.inputs[1])
        link(fire.outputs[0],mix.inputs[2])
        shader=mix.outputs[0]
        mask=node('Math',0,-310)
        mask.operation='LESS_THAN'
        link(threshold.outputs[0],mask.inputs[0])
        mask.inputs[1].default_value=0
        cover=node('Math',230,-250)
        cover.operation='MULTIPLY'
        link(mask.outputs[0],cover.inputs[0])
        link(opacity,cover.inputs[1])
        opacity=cover.outputs[0]
    mix=node('MixShader',475,200)
    link(opacity,mix.inputs[0])
    link(node('BsdfTransparent',250,-30).outputs[0],mix.inputs[1])
    link(shader,mix.inputs[2])
    link(mix.outputs[0],node('OutputMaterial',680,200).inputs[0])
    mesh.materials.append(mat)
    if burn:
        obj.shape_key_add(name="Basis")
        for key,frames in [("Boltire",[(1,0),(11,.86),(20,.16),(31,.52),(45,0)]),
                           ("Rasucire",[(1,0),(13,0),(22,.37),(35,.8),(50,1)])]:
            morph = obj.shape_key_add(name=key)
            for i, (x,y,z) in enumerate(pts):
                u,v=uv[i]
                if key=="Boltire":
                    z=.012*(1-(2*u-1)**2)*math.sin(v*math.pi)+.007*(2*u-1)*v
                else:
                    # Roll the free edge along a circular arc with a diagonal crease.
                    length=max(0,y+.105+x*.24)
                    radius=.095+.021*math.sin(5.1*u)
                    y+=radius*math.sin(length/radius)-length
                    z=radius*(1-math.cos(length/radius))+.005*math.sin(18*u+7*v)*v
                morph.data[i].co=(x,y,z)
            for frame, val in frames:
                morph.value=val
                morph.keyframe_insert('value',frame=frame)
    return obj

def pose(obj, frames):
    for frame,x,y,z,rx,ry,rz in frames:
        obj.location = (x, y, z)
        obj.rotation_euler = (rx, ry, rz)
        obj.keyframe_insert('location',frame=frame)
        obj.keyframe_insert('rotation_euler',frame=frame)

winner=paper("Aleasa",True)
loser=paper("Cenusa",False,True)
pose(winner,[(1,-.206,.026,.030,.105,.058,.075),(5,-.206,.026,.019,.08,.04,.075),
             (17,-.174,.012,.077,.196,-.057,.114),(31,-.158,.006,.071,.18,-.086,.066),
             (46,-.063,.004,.094,.28,-.132,-.051),(57,.003,.008,.069,.17,.025,.008),
             (61,0,.011,.049,.119,0,0),(65,0,.01,.057,.14,0,0),(88,0,.01,.054,.15,0,0)])
pose(loser,[(1,.206,.026,.006,0,0,-.075),(4,.206,.026,.009,0,0,-.07),
            (15,.177,.019,.066,.165,.081,-.15),(25,.165,.006,.067,.197,.09,-.16),
            (39,.143,.003,.077,.14,-.095,-.213),(54,.13,.001,.083,.05,-.27,-.30)])
bpy.ops.mesh.primitive_cylinder_add(vertices=48,radius=.018,depth=.004)
seal=bpy.context.object
seal.name="Pecete"
seal.parent=winner
wax=bpy.data.materials.new("Ceara")
wax.diffuse_color=(.66,.018,.006,1)
seal.data.materials.append(wax)
pose(seal,[(1,.067,.108,.20,0,0,.45),(51,.067,.108,.20,0,0,.45),(56,.067,.108,.128,.22,.13,.24),
           (61,.067,.108,.003,0,0,-.105),(63,.067,.108,.01,0,0,-.123),(66,.067,.108,.003,0,0,-.12)])
for frame,v in [(1,.001),(50,.001),(55,1.07),(60,1),(61,1.13),(65,1)]:
    seal.scale=(v,v,v)
    seal.keyframe_insert('scale',frame=frame)
for frame,name in [(1,'Ridicare'),(13,'Aprindere'),(52,'Scrum'),(61,'Sigiliu'),(88,'Final')]:
    sc.timeline_markers.new(name,frame=frame)
bpy.ops.object.camera_add(location=(0,-.3,.615))
sc.camera=bpy.context.object
sc.camera.rotation_euler=(Vector((0,.01,0))-sc.camera.location).to_track_quat('-Z','Y').to_euler()
sc.camera.data.lens=30
sc.camera.data.clip_start=.01
bpy.ops.object.light_add(type='AREA',location=(-.18,-.1,.55))
bpy.context.object.data.energy=8
bpy.context.object.data.size=.45
bpy.ops.object.select_all(action='DESELECT')
for ob in [winner, loser, seal]:
    ob.select_set(True)
bpy.context.view_layer.objects.active=loser
sc.frame_set(28)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(HERE/'Ritual.blend'))
sc.frame_set(1)
bpy.ops.export_scene.gltf(filepath=str(OUT/'ritual.glb'), use_selection=True,
    export_materials='NONE',export_animations=True, export_morph=True, export_morph_animation=True,
    export_animation_mode="SCENE", export_force_sampling=True, export_frame_range=True)
