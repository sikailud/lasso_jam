extends Area2D

func _ready() -> void:
  Global.enemies_left += 1
  body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
  if body.is_in_group("player"):
    body.remove_segment(4)

func kill() -> void:
  Global.enemies_left -= 1
  queue_free()
