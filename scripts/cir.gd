extends Area2D

var direction: Vector2 = Vector2.ZERO
var should_change: bool = false
@export var speed: float = 30.0

var budong: PackedScene = preload("res://scenes/cir_budong.tscn")

func _ready() -> void:
  Global.enemies_left += 1
  body_entered.connect(_on_body_entered)
  direction = get_new_direction()
  get_tree().create_timer(randf() * 5.0).timeout.connect(func () -> void:
    direction = get_new_direction()
    should_change = true
  )

func kill() -> void:
  Global.enemies_left -= 1
  queue_free()

func _on_body_entered(body: Node2D) -> void:
  if body.is_in_group("player"):
    body.remove_segment(4)
    var bd: Area2D = budong.instantiate()
    bd.global_position = global_position
    get_parent().add_child(bd)
    queue_free()

func get_new_direction() -> Vector2:
  randomize()
  return Vector2(
    (randf() - 0.5) * 2,
    (randf() - 0.5) * 2
  ).normalized()

func _process(delta: float) -> void:
  if should_change:
    should_change = false
    get_tree().create_timer(randf() * 5.0).timeout.connect(func () -> void:
      direction = get_new_direction()
      should_change = true
    )
  global_position += direction * speed * delta 
