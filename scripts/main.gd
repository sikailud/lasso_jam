extends Node2D

@onready var cir_scene: PackedScene = preload("res://scenes/cir.tscn")

func _ready() -> void:
  for i: int in range(10):
    var p: Vector2 = Vector2(
      randf() * 1000.0,
      randf() * 1000.0
    )
    var c := cir_scene.instantiate()
    c.global_position = p
    
    add_child(c)
