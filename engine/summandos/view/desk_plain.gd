## The ground of the desk world, instead of the river and its banks: sheets of squared paper a drop below
## the ruler, big rubbers holding the ruler up, and what a school desk has lying about. The things repeat
## in tiles that follow the camera, each kind one MultiMesh, so it all costs a fixed handful of draw
## calls.
class_name SummandosDeskPlain
extends Node3D

const TILE := 48.0
const TILES := 4
## How far below the ruler's face the paper lies.
const DROP := 3.2
const LENGTH := SummandosScenery.LENGTH
## Each kind of thing: its size, how near and how far from the ruler's middle it may lie, and how many on
## each side of a tile.
const THINGS := {
	"rubber": [1.5, 10.0, 24.0, 1], "crayon": [1.9, 9.5, 27.0, 2], "pin": [1.7, 9.0, 20.0, 2], "clip": [1.7, 9.0, 18.0, 2],
	"paper": [2.3, 10.0, 30.0, 2], "notes": [2.0, 12.0, 28.0, 1],
}
## One rubber under the ruler every PROP metres.
const PROP := 24.0

var palette: Dictionary
var tiles := Node3D.new()


func _init(colours: Dictionary, meshes: Dictionary) -> void:
	palette = colours
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(500.0, LENGTH)
	ground.mesh = plane
	ground.position = Vector3(0, -DROP, LENGTH * 0.4)
	var paper := ShaderMaterial.new()
	paper.shader = preload("res://view/paper.gdshader")
	for part in ["paper", "line", "margin"]:
		paper.set_shader_parameter(part, palette["paper" if part == "paper" else "paper_" + part])
	paper.set_shader_parameter("desk", palette.desk_top)
	paper.set_shader_parameter("desk_dark", palette.desk_top_dark)
	paper.set_shader_parameter("grain", preload("res://assets/desk/grain.png"))
	ground.material_override = paper
	add_child(ground)
	# The ruler's thickness.
	var slab := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(SummandosWorld.TRACK_WIDTH + 0.12, 0.55, LENGTH)
	slab.mesh = box
	slab.position = Vector3(0, -0.29, LENGTH * 0.4)
	slab.material_override = LilloMaterials.flat(Color(palette.ruler_grain).darkened(0.3))
	add_child(slab)
	add_child(tiles)
	var random := RandomNumberGenerator.new()
	random.seed = 11
	var shadows: Array[Transform3D] = []
	for kind: String in THINGS:
		var rule: Array = THINGS[kind]
		var spots: Array[Transform3D] = []
		for side in [-1.0, 1.0]:
			for i in int(rule[3]):
				var size: float = rule[0] * random.randf_range(0.8, 1.25)
				# Nearer the ruler more often than far from it.
				var x: float = lerpf(rule[1], rule[2], pow(random.randf(), 1.4))
				var at := Vector3(side * x, -DROP, random.randf_range(0.0, TILE))
				spots.append(Transform3D(Basis(Vector3.UP, random.randf_range(0.0, TAU)).scaled(Vector3.ONE * size), at))
				shadows.append(Transform3D(Basis.from_scale(Vector3.ONE * size * 2.5), at + Vector3(-0.15, 0.03, 0)))
		tiles.add_child(_spread(meshes[kind], spots, paint(), random))
	var holders: Array[Transform3D] = []
	for i in int(TILE / PROP):
		holders.append(Transform3D(Basis.from_scale(Vector3(7.4, 4.6, 3.2)), Vector3(0.4, -DROP, 6.0 + i * PROP)))
	tiles.add_child(_spread(meshes.rubber, holders, paint(), random))
	var disc := PlaneMesh.new()
	disc.size = Vector2.ONE
	var soft := ShaderMaterial.new()
	soft.shader = SummandosSoldiers.SHADOW
	tiles.add_child(_spread(disc, shadows, soft, random))


func follow(z: float) -> void:
	tiles.position.z = floorf(z / TILE) * TILE - TILE * 0.5


## What every thing on the paper is painted with.
func paint() -> ShaderMaterial:
	var thing := ShaderMaterial.new()
	thing.shader = preload("res://view/desk_thing.gdshader")
	thing.set_shader_parameter("lit", palette.desk_light)
	thing.set_shader_parameter("shade", Color(palette.desk_light) * Color(0.66, 0.54, 0.7))
	return thing


func _spread(mesh: Mesh, spots: Array[Transform3D], paint: Material, random: RandomNumberGenerator) -> MultiMeshInstance3D:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = mesh
	many.instance_count = spots.size() * TILES
	var colours: Array = palette.confetti
	for t in TILES:
		for i in spots.size():
			var at := spots[i]
			at.origin.z += t * TILE
			many.set_instance_transform(t * spots.size() + i, at)
			many.set_instance_custom_data(t * spots.size() + i, colours[random.randi() % colours.size()])
	var node := MultiMeshInstance3D.new()
	node.multimesh = many
	node.material_override = paint
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node
