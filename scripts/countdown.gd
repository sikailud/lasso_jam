extends TextureProgressBar

signal on_cycle_end

var current_time: float = 0.0
@export var spawn_interval: float = 100.0
var time_scale: float = 1.0

func _ready() -> void:
  time_scale = 1.0
  Global.countdown = self
  
func _process(delta: float) -> void:
  current_time += delta * time_scale
  value = current_time
  if current_time >= spawn_interval - spawn_interval / 7:
    Global.camera.shake(9.0, 0.1)
  if current_time >= spawn_interval:
    on_cycle_end.emit()
    current_time = 0.0
