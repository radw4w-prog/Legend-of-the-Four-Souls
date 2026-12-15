extends StaticBody3D

@export var max_hp: int = 100
var hp: int = 100
var respawning: bool = false

func _ready() -> void:
    hp = max_hp
    add_to_group("enemies")
    _build_golem()

func _material(color: Color, metallic: float = 0.0) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.metallic = metallic
    mat.roughness = 0.82
    return mat

func _build_golem() -> void:
    var stone := _material(Color(0.31, 0.34, 0.36), 0.15)
    var glowing := _material(Color(0.1, 0.75, 0.95), 0.35)
    glowing.emission_enabled = true
    glowing.emission = Color(0.05, 0.45, 0.8)
    glowing.emission_energy_multiplier = 1.4

    var body_shape := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.75
    capsule.height = 2.5
    body_shape.shape = capsule
    body_shape.position.y = 1.25
    add_child(body_shape)

    var body_mesh := MeshInstance3D.new()
    var body := CapsuleMesh.new()
    body.radius = 0.75
    body.height = 2.5
    body_mesh.mesh = body
    body_mesh.position.y = 1.25
    body_mesh.material_override = stone
    add_child(body_mesh)

    var head_mesh := MeshInstance3D.new()
    var head := SphereMesh.new()
    head.radius = 0.48
    head.height = 0.8
    head_mesh.mesh = head
    head_mesh.position = Vector3(0, 2.65, 0)
    head_mesh.material_override = stone
    add_child(head_mesh)

    for x in [-0.19, 0.19]:
        var eye := MeshInstance3D.new()
        var eye_mesh := SphereMesh.new()
        eye_mesh.radius = 0.09
        eye_mesh.height = 0.16
        eye.mesh = eye_mesh
        eye.position = Vector3(x, 2.68, -0.39)
        eye.material_override = glowing
        add_child(eye)

func take_damage(amount: int) -> void:
    if respawning:
        return
    hp = maxi(0, hp - amount)
    if hp <= 0:
        _defeat()

func _defeat() -> void:
    respawning = true
    visible = false
    for child in get_children():
        if child is CollisionShape3D:
            child.set_deferred("disabled", true)
    await get_tree().create_timer(4.0).timeout
    hp = max_hp
    visible = true
    for child in get_children():
        if child is CollisionShape3D:
            child.set_deferred("disabled", false)
    respawning = false
