extends BoxContainer

var current_time := 0.0
@export var spawn_interval := 100.0
@onready var countdown = $Countdown

func _ready() -> void:
  countdown.max_value = spawn_interval
  countdown.value = 0
  
func _process(delta: float) -> void:
  current_time += delta
  countdown.value = current_time
  if current_time >= spawn_interval:
    current_time = 0.0
