extends Sprite3D

func _ready():
	var shadow=MeshInstance3D.new()
	add_child(shadow)
	shadow.mesh=PlaneMesh.new()
	shadow.mesh.size=Vector2(1.13,.77)
	shadow.position=Vector3(-.06,-.875,-.12)
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type spatial;
render_mode unshaded,depth_draw_never;
void fragment(){ALBEDO=vec3(.002,.003,.012);ALPHA=.84*(1.-smoothstep(.105,.5,length(UV-.5)));}"""
	shadow.material_override=mat

func flicker(t):
	$Felinar.light_energy=.94+.09*sin(t*9.84)+.034*sin(t*17.)
