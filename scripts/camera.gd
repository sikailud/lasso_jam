extends Camera2D

var shake_intencity: float = 0.0
var active_shake_time: float = 0.0

var shake_decay: float = 5.0
var shake_time: float = 0.0
var shake_time_speed: float = 20.0

var noise: FastNoiseLite = FastNoiseLite.new()
var original_offset: Vector2 = Vector2.ZERO
var shake_offset: Vector2 = Vector2.ZERO

func _ready() -> void:
  Global.camera = self
  original_offset = offset

func _physics_process(delta: float) -> void:
  if active_shake_time > 0:
    shake_time += delta * shake_time_speed
    active_shake_time -= delta
    
    shake_offset = Vector2(
      noise.get_noise_2d(shake_time, 0) * shake_intencity,
      noise.get_noise_2d(0, shake_time) * shake_intencity
    )
    
    shake_intencity = max(shake_intencity - shake_decay * delta, 0)
    offset = original_offset + shake_offset
  else:
    offset = lerp(offset, original_offset, 10 * delta)

func shake(intencity: int, time: float) -> void:
  randomize()
  noise.seed = randi()
  noise.frequency = 2.0
  shake_intencity = intencity
  active_shake_time = time
  shake_time = 0.0
