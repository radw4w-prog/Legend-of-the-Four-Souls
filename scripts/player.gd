extends CharacterBody3D

@export var walk_speed: float = 5.5
@export var sprint_speed: float = 8.0
@export var jump_velocity: float = 4.8
@export var mouse_sensitivity: float = 0.0025
@export var attack_damage: int = 25
@export var attack_range: float = 3.2
@export var attack_cooldown: float = 0.65

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var camera_pivot: Node3D
var sword_pivot: Node3D
var pitch: float = -0.12
var attack_timer: float = 0.0
var hp: int = 100
var max_hp: int = 100
var player_level: int = 1
var experience: int = 0

func _ready() -> void:
    _build_character()
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _make_material(color: Color, metallic: float = 0.0, roughness: float = 0.65) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.metallic = metallic
    mat.roughness = roughness
    return mat

func _add_mesh(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material, node_name: String) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    instance.name = node_name
    instance.mesh = mesh
    instance.position = pos
    instance.material_override = mat
    parent.add_child(instance)
    return instance

func _build_character() -> void:
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.42
    capsule.height = 1.85
    collision.shape = capsule
    collision.position.y = 0.92
    add_child(collision)

    var armor := _make_material(Color(0.19, 0.24, 0.31), 0.72, 0.32)
    var steel := _make_material(Color(0.62, 0.68, 0.74), 0.85, 0.24)
    var leather := _make_material(Color(0.20, 0.075, 0.035), 0.05, 0.82)
    var gold := _make_material(Color(0.72, 0.48, 0.12), 0.75, 0.28)
    var skin := _make_material(Color(0.72, 0.48, 0.34), 0.0, 0.8)

    var torso := CapsuleMesh.new()
    torso.radius = 0.43
    torso.height = 1.05
    _add_mesh(self, torso, Vector3(0, 1.02, 0), armor, "ArmorTorso")

    var head := SphereMesh.new()
    head.radius = 0.23
    head.height = 0.46
    _add_mesh(self, head, Vector3(0, 1.78, 0), skin, "Head")

    var helmet := SphereMesh.new()
    helmet.radius = 0.27
    helmet.height = 0.34
    _add_mesh(self, helmet, Vector3(0, 1.94, 0), steel, "Helmet")

    var shoulder_mesh := SphereMesh.new()
    shoulder_mesh.radius = 0.29
    shoulder_mesh.height = 0.36
    _add_mesh(self, shoulder_mesh, Vector3(-0.48, 1.42, 0), steel, "LeftShoulder")
    _add_mesh(self, shoulder_mesh, Vector3(0.48, 1.42, 0), steel, "RightShoulder")

    var belt := BoxMesh.new()
    belt.size = Vector3(0.82, 0.16, 0.48)
    _add_mesh(self, belt, Vector3(0, 0.62, 0), gold, "Belt")

    var leg_mesh := CapsuleMesh.new()
    leg_mesh.radius = 0.16
    leg_mesh.height = 0.82
    _add_mesh(self, leg_mesh, Vector3(-0.22, 0.25, 0), leather, "LeftLeg")
    _add_mesh(self, leg_mesh, Vector3(0.22, 0.25, 0), leather, "RightLeg")

    sword_pivot = Node3D.new()
    sword_pivot.name = "SwordPivot"
    sword_pivot.position = Vector3(0.55, 1.05, -0.05)
    add_child(sword_pivot)

    var grip := CylinderMesh.new()
    grip.top_radius = 0.045
    grip.bottom_radius = 0.045
    grip.height = 0.38
    _add_mesh(sword_pivot, grip, Vector3(0, -0.02, 0), leather, "SwordGrip")

    var guard := BoxMesh.new()
    guard.size = Vector3(0.42, 0.08, 0.12)
    _add_mesh(sword_pivot, guard, Vector3(0, 0.19, 0), gold, "SwordGuard")

    var blade := BoxMesh.new()
    blade.size = Vector3(0.16, 1.05, 0.055)
    _add_mesh(sword_pivot, blade, Vector3(0, 0.73, 0), steel, "SwordBlade")

    camera_pivot = Node3D.new()
    camera_pivot.name = "CameraPivot"
    camera_pivot.position = Vector3(0, 1.45, 0)
    camera_pivot.rotation.x = pitch
    add_child(camera_pivot)

    var camera := Camera3D.new()
    camera.name = "ThirdPersonCamera"
    camera.position = Vector3(0, 1.25, 6.4)
    camera.fov = 70.0
    camera_pivot.add_child(camera)
    camera.look_at(global_position + Vector3(0, 1.2, 0))

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed:
        if event.button_index == MOUSE_BUTTON_LEFT:
            if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
                _attack()
            else:
                Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * mouse_sensitivity)
        pitch = clamp(pitch - event.relative.y * mouse_sensitivity, -0.65, 0.25)
        camera_pivot.rotation.x = pitch

func _attack() -> void:
    if attack_timer > 0.0:
        return
    attack_timer = attack_cooldown

    if sword_pivot:
        var tween := create_tween()
        sword_pivot.rotation.z = -0.9
        tween.tween_property(sword_pivot, "rotation:z", 0.65, 0.13)
        tween.tween_property(sword_pivot, "rotation:z", 0.0, 0.18)

    var best_target: Node = null
    var best_distance := attack_range + 0.01
    var forward := -global_transform.basis.z
    for target in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(target):
            continue
        var offset: Vector3 = target.global_position - global_position
        var distance := offset.length()
        if distance <= attack_range and distance < best_distance:
            var direction := offset.normalized()
            if forward.dot(direction) > 0.15:
                best_target = target
                best_distance = distance

    if best_target and best_target.has_method("take_damage"):
        best_target.take_damage(attack_damage)

func _physics_process(delta: float) -> void:
    attack_timer = maxf(0.0, attack_timer - delta)

    if not is_on_floor():
        velocity.y -= gravity * delta

    if Input.is_key_pressed(KEY_SPACE) and is_on_floor():
        velocity.y = jump_velocity

    var input_dir := Vector2.ZERO
    if Input.is_key_pressed(KEY_A):
        input_dir.x -= 1.0
    if Input.is_key_pressed(KEY_D):
        input_dir.x += 1.0
    if Input.is_key_pressed(KEY_W):
        input_dir.y += 1.0
    if Input.is_key_pressed(KEY_S):
        input_dir.y -= 1.0

    var direction := Vector3.ZERO
    if input_dir.length() > 0.0:
        input_dir = input_dir.normalized()
        direction = (global_transform.basis.x * input_dir.x + -global_transform.basis.z * input_dir.y).normalized()

    var current_speed := sprint_speed if Input.is_key_pressed(KEY_SHIFT) else walk_speed
    if direction != Vector3.ZERO:
        velocity.x = direction.x * current_speed
        velocity.z = direction.z * current_speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, walk_speed * 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, walk_speed * 5.0 * delta)

    move_and_slide()
