## What surrounds Summandos' track: the bridge it becomes (deck, rails, pillars), the river under
## it, grassy banks on both sides with trees, rocks, flags and tents, and hills on the horizon.
## The props (assets/props/props.glb, KayKit, CC0) repeat in tiles that follow the camera, each
## kind drawn as one MultiMesh, so the whole scenery costs a fixed handful of draw calls.
class_name SummandosScenery
extends Node3D

const PROPS := "res://assets/props/props.glb"
## Length of one tile of props along the track, and how many tiles are kept around the camera.
const TILE := 48.0
const TILES := 5
## Where the banks start, either side of the track's centre, and how low the water lies.
const BANK_X := 15.0
const WATER_Y := -1.8
const LENGTH := 2400.0
## Each prop kind: how big it is drawn, where it stands ("bank", "edge" of the bank, "water",
## "far" bank) and how many stand on each side of a tile.
const KINDS := {
	"tree_single_A": [3.2, "bank", 3], "tree_single_B": [3.0, "bank", 2], "trees_A_medium": [3.0, "far", 2],
	"trees_B_small": [3.0, "far", 2], "rock_single_A": [2.2, "edge", 1], "rock_single_C": [2.0, "edge", 1],
	"rock_single_E": [2.4, "bank", 1], "flag_red": [2.6, "edge", 1], "flag_yellow": [2.6, "edge", 1],
	"tent": [3.0, "far", 0.5], "barrel": [2.2, "edge", 0.5], "waterlily_A": [2.5, "water", 2],
	"waterplant_B": [2.5, "water", 1],
}
const HILLS := {"hills_A_trees": 15.0}

var palette: Dictionary
var tiles: Node3D
var horizon: Node3D
var water_material: ShaderMaterial
var flow := 0.0


func _init(colours: Dictionary) -> void:
	palette = colours


func _ready() -> void:
	_build_water()
	_build_bridge()
	var props: PackedScene = load(PROPS) if ResourceLoader.exists(PROPS) else null
	if props == null:
		return
	var meshes := {}
	var root := props.instantiate()
	for part: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		meshes[String(part.name)] = part.mesh
	root.free()
	var tint := _prop_material(meshes)
	tiles = Node3D.new()
	add_child(tiles)
	var random := RandomNumberGenerator.new()
	random.seed = 7
	for kind in KINDS:
		if meshes.has(kind):
			tiles.add_child(_scatter(meshes[kind], tint, KINDS[kind], random))
	horizon = Node3D.new()
	add_child(horizon)
	var i := 0
	for x in [-1.0, 1.0]:
		for j in 3:
			var hill: String = HILLS.keys()[(i + j) % HILLS.size()]
			if not meshes.has(hill):
				continue
			var piece := MeshInstance3D.new()
			piece.mesh = meshes[hill]
			piece.material_override = tint
			piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			piece.scale = Vector3.ONE * HILLS[hill] * (1.0 + 0.2 * j)
			piece.position = Vector3(x * (42.0 + 30.0 * j), WATER_Y, 165.0 + 20.0 * j)
			piece.rotation.y = 0.9 * (i + j)
			horizon.add_child(piece)
		i += 1


func _process(delta: float) -> void:
	flow += delta
	water_material.set_shader_parameter("flow", flow)


## Keeps the props and the horizon around the camera at `z`.
func follow(z: float) -> void:
	if tiles:
		tiles.position.z = floorf(z / TILE) * TILE - TILE
	if horizon:
		horizon.position.z = z


func _build_water() -> void:
	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(BANK_X * 2.0 + 6.0, LENGTH)
	water.mesh = plane
	water.position = Vector3(0, WATER_Y, LENGTH * 0.4)
	var material := ShaderMaterial.new()
	water_material = material
	material.shader = preload("res://view/water.gdshader")
	material.set_shader_parameter("shallow", palette.water)
	material.set_shader_parameter("deep", palette.water_deep)
	material.set_shader_parameter("shine", palette.water_shine)
	material.set_shader_parameter("glow", palette.water_glow)
	material.set_shader_parameter("bank", BANK_X)
	water.material_override = material
	add_child(water)
	for side in [-1.0, 1.0]:
		var bank := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(300.0, 1.2, LENGTH)
		bank.mesh = box
		bank.position = Vector3(side * (BANK_X + 150.0), WATER_Y + 0.6, LENGTH * 0.4)
		var grass := StandardMaterial3D.new()
		grass.albedo_color = palette.bank
		grass.roughness = 0.9
		bank.material_override = grass
		add_child(bank)
		var lip := MeshInstance3D.new()
		var edge := BoxMesh.new()
		edge.size = Vector3(1.2, 1.0, LENGTH)
		lip.mesh = edge
		lip.position = Vector3(side * (BANK_X + 0.4), WATER_Y + 0.35, LENGTH * 0.4)
		lip.material_override = LilloMaterials.flat(palette.bank_dark)
		add_child(lip)


## The deck's thickness, a rail on posts along each side and pillars standing in the river.
func _build_bridge() -> void:
	var half := SummandosWorld.TRACK_WIDTH * 0.5
	var deck := MeshInstance3D.new()
	var slab := BoxMesh.new()
	slab.size = Vector3(SummandosWorld.TRACK_WIDTH + 0.8, 0.6, LENGTH)
	deck.mesh = slab
	deck.position = Vector3(0, -0.32, LENGTH * 0.4)
	deck.material_override = LilloMaterials.flat(palette.pillar)
	add_child(deck)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = palette.rail
	wood.roughness = 0.6
	if palette.rail.get_luminance() > 0.5:
		wood.emission_enabled = true
		wood.emission = palette.rail
		wood.emission_energy_multiplier = 0.6
	for side in [-1.0, 1.0]:
		var rail := MeshInstance3D.new()
		var bar := BoxMesh.new()
		bar.size = Vector3(0.22, 0.2, LENGTH)
		rail.mesh = bar
		rail.position = Vector3(side * (half + 0.2), 0.75, LENGTH * 0.4)
		rail.material_override = wood
		add_child(rail)
	var post := BoxMesh.new()
	post.size = Vector3(0.26, 0.85, 0.26)
	var posts := _row(post, wood, 3.0, [Vector3(half + 0.2, 0.42, 0), Vector3(-half - 0.2, 0.42, 0)])
	add_child(posts)
	var pillar := CylinderMesh.new()
	pillar.top_radius = 0.7
	pillar.bottom_radius = 0.9
	pillar.height = -WATER_Y + 0.4
	pillar.radial_segments = 8
	var stone := StandardMaterial3D.new()
	stone.albedo_color = palette.pillar
	add_child(_row(pillar, stone, 16.0, [Vector3(half - 1.2, WATER_Y * 0.5 - 0.3, 0), Vector3(-half + 1.2, WATER_Y * 0.5 - 0.3, 0)]))


## `mesh` repeated every `step` metres along the whole track at each of `spots`, as one MultiMesh.
func _row(mesh: Mesh, material: Material, step: float, spots: Array) -> MultiMeshInstance3D:
	var count := int(LENGTH / step)
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = mesh
	many.instance_count = count * spots.size()
	for i in count:
		for s in spots.size():
			var spot: Vector3 = spots[s]
			many.set_instance_transform(i * spots.size() + s,
				Transform3D(Basis.IDENTITY, spot + Vector3(0, 0, -LENGTH * 0.1 + i * step)))
	var node := MultiMeshInstance3D.new()
	node.multimesh = many
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


## One prop kind spread over TILES tiles, the same pattern in every tile: `rule` is [scale, place,
## per side per tile].
func _scatter(mesh: Mesh, material: Material, rule: Array, random: RandomNumberGenerator) -> MultiMeshInstance3D:
	var size: float = rule[0]
	var place: String = rule[1]
	var spots: Array[Transform3D] = []
	for side in [-1.0, 1.0]:
		var count: int = floori(rule[2]) + (1 if random.randf() < fmod(rule[2], 1.0) else 0)
		for i in count:
			var x := 0.0
			var y := WATER_Y + 1.2
			match place:
				"edge":
					x = BANK_X + random.randf_range(1.2, 3.0)
				"bank":
					x = BANK_X + random.randf_range(3.0, 11.0)
				"far":
					x = BANK_X + random.randf_range(10.0, 24.0)
				"water":
					x = random.randf_range(SummandosWorld.TRACK_WIDTH * 0.5 + 1.5, BANK_X - 1.5)
					y = WATER_Y + 0.02
			var scale := size * random.randf_range(0.8, 1.2)
			var basis := Basis(Vector3.UP, random.randf_range(0.0, TAU)).scaled(Vector3.ONE * scale)
			spots.append(Transform3D(basis, Vector3(side * x, y, random.randf_range(0.0, TILE))))
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = mesh
	many.instance_count = spots.size() * TILES
	for t in TILES:
		for i in spots.size():
			var at := spots[i]
			at.origin.z += t * TILE
			many.set_instance_transform(t * spots.size() + i, at)
	var node := MultiMeshInstance3D.new()
	node.multimesh = many
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


## The props' own material (one colour atlas for all), tinted by the palette (darker at night).
func _prop_material(meshes: Dictionary) -> Material:
	for mesh: Mesh in meshes.values():
		var own := mesh.surface_get_material(0) as StandardMaterial3D
		if own:
			var tinted: StandardMaterial3D = own.duplicate()
			tinted.albedo_color = palette.prop_tint
			tinted.roughness = 0.8
			tinted.rim_enabled = true
			tinted.rim = 0.3
			return tinted
	return LilloMaterials.flat(palette.bank)
