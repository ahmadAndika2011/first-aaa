extends Node3D

@export var tree_scene: PackedScene
@export var tree_count: int = 60
@export var random_seed: int = 42
@export var minimum_distance: float = 7.0
@export var ground_y: float = 0.0

var positions: Array[Vector3] = []


func _ready() -> void:
	if tree_scene == null:
		push_error("Isi Tree Scene dengan tree.tscn terlebih dahulu.")
		return

	var rng := RandomNumberGenerator.new()
	rng.seed = random_seed

	var attempts := 0
	var max_attempts := tree_count * 50

	while positions.size() < tree_count and attempts < max_attempts:
		attempts += 1

		# Area hutan di satu sisi map.
		var spawn_position := Vector3(
			rng.randf_range(-300.0, 300.0),
			ground_y,
			rng.randf_range(-300.0, 300.0)
		)

		# Sisakan area kosong di sekitar titik spawn player.
		if Vector2(spawn_position.x, spawn_position.z).length() < 15.0:
			continue

		if not has_enough_space(spawn_position):
			continue

		var tree := tree_scene.instantiate() as Node3D
		add_child(tree)

		tree.position = spawn_position
		tree.rotation.y = rng.randf_range(0.0, TAU)

		positions.append(spawn_position)

	print("Pohon berhasil dibuat: ", positions.size())


func has_enough_space(candidate: Vector3) -> bool:
	for existing_position in positions:
		if candidate.distance_to(existing_position) < minimum_distance:
			return false

	return true
