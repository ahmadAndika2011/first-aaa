extends CharacterBody3D

@export var walk_speed: float = 3.0
@export var sprint_speed: float = 7.0
@export var turn_speed: float = 10.0
@export var mouse_sensitivity: float = 0.003

@export var jump_velocity: float = 7.0
enum JumpState {
	GROUNDED,
	START,
	AIR,
	LAND
}
var jump_state: JumpState = JumpState.GROUNDED

@onready var visual: Node3D = $Visual
@onready var camera_pivot: Node3D = $CameraPivot
@onready var animation_player: AnimationPlayer = (
	$Visual.find_child("AnimationPlayer", true, false) as AnimationPlayer
)

func _ready():
	if animation_player == null:
		push_error("AnimationPlayer tidak ditemukan di dalam Visual.")
		set_physics_process(false)
		return
	
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	visual.rotation.y = PI
	animation_player.animation_finished.connect(_on_animation_finished)
	play_animation("Idle")

func play_animation(animation_name: String) -> void:
	if animation_player.assigned_animation != animation_name:
		animation_player.play(animation_name, 0.05)

func _on_animation_finished(animation_name: StringName                          ) -> void:
	if animation_name == &"Jump_Start":
		if jump_state == JumpState.START:
			if not is_on_floor():
				jump_state = JumpState.AIR
				play_animation("Jump")
			else:
				jump_state = JumpState.GROUNDED
	elif animation_name == &"Jump_Land":
		if jump_state == JumpState.LAND:
			jump_state = JumpState.GROUNDED
		
		

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
		
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			camera_pivot.rotation.y -= (
				event.screen_relative.x * mouse_sensitivity
			)
			camera_pivot.rotation.x -= (
				event.screen_relative.y * mouse_sensitivity
			)
			
			camera_pivot.rotation.x = clampf(
				camera_pivot.rotation.x,
				deg_to_rad(-60.0),
				deg_to_rad(30.0)
			)

func _physics_process(delta):
	var was_on_floor := is_on_floor()

	if not was_on_floor:
		velocity.y -= 9.8 * delta
	
	if Input.is_action_just_pressed("jump") and is_on_floor() and jump_state == JumpState.GROUNDED:
		velocity.y = jump_velocity
		jump_state = JumpState.START
		play_animation("Jump_Start")
	
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	
	var camera_right := camera_pivot.global_transform.basis.x
	var camera_back := camera_pivot.global_transform.basis.z
	camera_right.y = 0.0
	camera_back.y = 0.0
	camera_right = camera_right.normalized()
	camera_back = camera_back.normalized()
	
	var direction := (camera_right * input_dir.x
		+ camera_back * input_dir.y
	).normalized()
	#direction.y = 0.0
	#direction = direction.normalized()
	
	var sprinting := (
		Input.is_action_pressed("forward-sprint")
		and input_dir.y < 0.0
	)
	var speed := sprint_speed if sprinting else walk_speed
	if jump_state == JumpState.LAND:
		direction = Vector3.ZERO
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	
	if direction.length_squared() > 0.0:
		var local_direction := global_transform.basis.inverse() * direction
		var target_angle := atan2(local_direction.x, local_direction.z)
		visual.rotation.y = lerp_angle(
			visual.rotation.y,
			target_angle,
			1.0 - exp(-turn_speed * delta)
		)
	
	move_and_slide()
		
	if is_on_floor():
		if not was_on_floor:
			jump_state = JumpState.LAND
			play_animation("Jump_Land")
		elif jump_state == JumpState.GROUNDED:
			var moving := Vector2(velocity.x, velocity.z).length() > 0.1
			if not moving:
				play_animation("Idle")
			elif sprinting:
				play_animation("Sprint")
			else:
				play_animation("Walk")
	else:
		if jump_state == JumpState.GROUNDED or jump_state == JumpState.LAND:
			jump_state = JumpState.AIR
			play_animation("Jump")
		
		
		
		
