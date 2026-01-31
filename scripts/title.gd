extends Control

func _ready() -> void:
  Global.title = self

func start_blinking():
  var tween = create_tween()
  tween.set_loops(3)  # Number of blinks
  tween.tween_property(self, "modulate", Color(0.2, 0.2, 0.2, 1.0), 0.1)
  tween.tween_property(self, "modulate", Color.WHITE, 0.1)