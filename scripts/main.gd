extends Node3D

var player: CharacterBody3D
var enemy: StaticBody3D

func _ready() -> void:
    _create_environment()
    _create_ground()
    _create_landmarks()
    _create_player()
    _create_enemy()
    _create_hud()

func _create_environment() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.55, 0.60, 0.68)
    env.ambient_light_energy = 0.7
    world_env.environment = env
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52.0, -28.0, 0.0)
    sun.light_energy = 1.15
    sun.shadow_enabled = true
    add_child(sun)

func _create_ground() -> void:
    var ground := StaticBody3D.new()
    ground.name = "Ground"

    var mesh_instance := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(100.0, 100.0)
    mesh_instance.mesh = plane
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.16, 0.24, 0.17)
    material.roughness = 1.0
    mesh_instance.material_override = material
    ground.add_child(mesh_instance)

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(100.0, 0.3, 100.0)
    collision.shape = shape
    collision.position.y = -0.15
    ground.add_child(collision)
    add_child(ground)

func _create_landmarks() -> void:
    for i in range(12):
        var stone := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = Vector3(1.0, 1.5 + float(i % 3) * 0.25, 1.0)
        stone.mesh = mesh
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.25, 0.27, 0.28)
        mat.roughness = 0.95
        stone.material_override = mat
        var angle := TAU * float(i) / 12.0
        stone.position = Vector3(cos(angle) * 15.0, mesh.size.y / 2.0, sin(angle) * 15.0)
        stone.rotation.y = angle
        add_child(stone)

func _create_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(load("res://scripts/player.gd"))
    player.position = Vector3(0.0, 0.0, 2.0)
    add_child(player)

func _create_enemy() -> void:
    enemy = StaticBody3D.new()
    enemy.name = "TrainingGolem"
    enemy.set_script(load("res://scripts/enemy.gd"))
    enemy.position = Vector3(0.0, 0.0, -5.0)
    add_child(enemy)

func _create_hud() -> void:
    var hud := CanvasLayer.new()
    hud.name = "HUD"
    hud.set_script(load("res://scripts/hud.gd"))
    hud.player = player
    hud.enemy = enemy
    add_child(hud)
