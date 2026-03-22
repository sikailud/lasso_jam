extends TextureProgressBar

signal on_cycle_end

var current_time: float = 0.0

func _ready() -> void:
	Global.countdown = self

func _process(delta: float) -> void:
	current_time += delta
	if current_time >= 87:
		Global.camera.shake(9.0, 0.1)
	if current_time >= 100:
		on_cycle_end.emit()
	value = current_time
