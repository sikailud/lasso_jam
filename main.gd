extends Node2D

@export var count: int = 1000

func _ready() -> void:
  for i in range(count):
    var random_position: Vector2 = Vector2(
      randf() * 10000.0,
      randf() * 10000.0
    )
    var cr: ColorRect = ColorRect.new()
    cr.size = Vector2(10.0, 10.0)
    cr.global_position = random_position
    add_child(cr)
