# Map the actual metre scale before merging meshes for glTF. Texture groups
# use direct image nodes so the material survives a round trip through GLB.
from mathutils import Vector
bpy.context.view_layer.update()
for o in sc.objects:
    if o.type!='MESH' or not len(o.data.materials) or o.data.uv_layers:continue
    M=o.data.materials[0]
    if M not in finishes:continue
    key,period=finishes[M]
    uv=o.data.uv_layers.new(name='UVMap')
    offset=(r.random(),r.random()) if key in ['rough_wood','wood_table_worn','bark_brown_02'] else (0,0)
    for face in o.data.polygons:
        n=face.normal
        axis=max(range(3),key=lambda j:abs(n[j]))
        axes=[[1,2],[0,2],[0,1]][axis]
        if key in ['rough_wood','wood_table_worn'] and o.dimensions[axes[1]]>o.dimensions[axes[0]]:axes.reverse()
        for ii in face.loop_indices:
            p=o.data.vertices[o.data.loops[ii].vertex_index].co
            if key=='bark_brown_02':p=o.matrix_world@p
            uv.data[ii].uv=(offset[0]+p[axes[0]]/period,offset[1]+p[axes[1]]/period)
for m,(key,period) in finishes.items():
    nodes=m.node_tree.nodes
    link=m.node_tree.links.new
    pr=nodes.get('Principled BSDF')
    for ch in ['Diffuse','nor_gl']:
        im=bpy.data.images.load(str(root/'Blender'/'Lut'/(key+'_'+ch+'.jpg')),check_existing=True)
        im.name=key+'_'+ch
        t1=nodes.new('ShaderNodeTexImage'); t1.image=im
        t1.location=(-520,300 if ch=='Diffuse' else -70)
        if ch=='Diffuse':link(t1.outputs['Color'],pr.inputs['Base Color'])
        else:
            im.colorspace_settings.name='Non-Color'
            norm=nodes.new('ShaderNodeNormalMap');norm.location=(-230,-110)
            norm.inputs[0].default_value=.82
            link(t1.outputs[0],norm.inputs['Color']);link(norm.outputs[0],pr.inputs['Normal'])
