extends RefCounted

# Blender exports nodes alphabetically. Match by name so a re-export cannot
# silently change which artwork belongs to each tarot card.
const MODELS := {
	23: &"PaperWhiskey", 24: &"Amaretto", 25: &"JagerFanta", 26: &"TokajiAszu",
	27: &"SpecialBora", 28: &"Malibu", 29: &"Sake", 30: &"AbsintulTemnitei"
}
static var meshes: Dictionary[int, Mesh] = {}
static var uncorked: Dictionary[int, Mesh] = {}

static func build(id: int, pouring := false) -> Mesh:
	if meshes.is_empty():
		# Load only on first use. Catalogue, table and counter share mesh resources.
		var collection: PackedScene = load("res://Recuzita/SticleMostenire.glb")
		var shelf := collection.instantiate()
		for drink in MODELS:
			var model := shelf.get_node(NodePath(MODELS[drink])) as MeshInstance3D
			meshes[drink] = model.mesh
			var opened := shelf.get_node(NodePath("Bar" + MODELS[drink])) as MeshInstance3D
			uncorked[drink] = opened.mesh
		shelf.free()
	return uncorked[id] if pouring else meshes[id]