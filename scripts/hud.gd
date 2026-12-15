extends CanvasLayer

var player: CharacterBody3D
var enemy: StaticBody3D
var hp_label: Label
var level_label: Label
var target_label: Label
var target_bar: ProgressBar
var help_label: Label

func _ready() -> void:
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    panel.custom_minimum_size = Vector2(250, 96)
    add_child(panel)

    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 5)
    panel.add_child(column)

    level_label = Label.new()
    level_label.text = "RĂZBOINIC  |  NIVEL 1"
    column.add_child(level_label)

    hp_label = Label.new()
    hp_label.text = "HP: 100 / 100"
    column.add_child(hp_label)

    var help_panel := PanelContainer.new()
    help_panel.position = Vector2(18, 630)
    help_panel.custom_minimum_size = Vector2(510, 58)
    add_child(help_panel)
    help_label = Label.new()
    help_label.text = "WASD: deplasare   SHIFT: alergare   SPACE: salt   CLICK STÂNGA: atac   ESC: cursor"
    help_panel.add_child(help_label)

    var target_panel := PanelContainer.new()
    target_panel.position = Vector2(490, 18)
    target_panel.custom_minimum_size = Vector2(300, 75)
    add_child(target_panel)
    var target_column := VBoxContainer.new()
    target_panel.add_child(target_column)
    target_label = Label.new()
    target_label.text = "GOLEM DE ANTRENAMENT"
    target_column.add_child(target_label)
    target_bar = ProgressBar.new()
    target_bar.min_value = 0
    target_bar.max_value = 100
    target_bar.value = 100
    target_bar.custom_minimum_size = Vector2(270, 18)
    target_column.add_child(target_bar)

func _process(_delta: float) -> void:
    if is_instance_valid(player):
        hp_label.text = "HP: %d / %d" % [player.hp, player.max_hp]
        level_label.text = "RĂZBOINIC  |  NIVEL %d" % player.player_level
    if is_instance_valid(enemy):
        target_bar.max_value = enemy.max_hp
        target_bar.value = enemy.hp
        if enemy.respawning:
            target_label.text = "GOLEM – SE REGENEREAZĂ"
        else:
            target_label.text = "GOLEM DE ANTRENAMENT  |  %d HP" % enemy.hp
