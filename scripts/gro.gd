extends Area2D

func _ready() -> void:
  area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
  if area.is_in_group("player"):
    area.remove_segment(4)
