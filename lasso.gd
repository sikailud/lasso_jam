extends Node2D

@export var segment_count: int = 42
@export var segment_spacing: int = 5
@export var move_speed: float = 200.0
@export var turn_speed: float = 5.0
@export var collision_radius: float = 10.0

@onready var head: Node2D = $Head
@onready var body: Line2D = $Body

enum State { SNAKE, LASSO }
var current_state: State = State.SNAKE
var position_history: Array[Vector2] = []
var velocity: Vector2 = Vector2.RIGHT
var is_alive: bool = true
var segments: PackedVector2Array

func _ready() -> void:
  generate_body()

func _process(delta: float) -> void:
  if Input.is_action_pressed("down"):
    current_state = State.LASSO
  else:
    current_state = State.SNAKE

  if !is_alive: return
  match current_state:
    State.SNAKE:
      process_snake(delta)
    State.LASSO:
      process_lasso(delta)
  apply_cosmetics()

func _input(event: InputEvent) -> void:
  if event is InputEventKey && event.is_released():
    get_tree().quit()

func generate_body() -> void:
  body.width = collision_radius
  body.joint_mode = Line2D.LINE_JOINT_ROUND
  body.begin_cap_mode = Line2D.LINE_CAP_ROUND
  body.end_cap_mode = Line2D.LINE_CAP_ROUND
  
  var spacing_distance: float = 2.0
  for i: int in range(segment_count * segment_spacing + 10):
    var trail_position: Vector2 = head.global_position - velocity.normalized() * spacing_distance * i
    position_history.append(trail_position) 
  
  for i: int in range(segment_count):
    segments.append(Vector2.ZERO)
    var history_index: int = (i + 1) * segment_spacing
    if history_index < position_history.size():
      segments[i] = position_history[history_index]
    else:
      segments[i] = Vector2.ZERO

func process_snake(delta: float) -> void:
  var mouse_position: Vector2 = get_global_mouse_position()
  var to_mouse: Vector2 = (mouse_position - head.global_position).normalized()
  velocity = velocity.lerp(to_mouse, turn_speed * delta).normalized()
  head.rotation = velocity.angle()
  head.global_position += velocity * move_speed * delta

  position_history.push_front(head.global_position)
  
  var max_history: int = segment_count * segment_spacing + 10
  if position_history.size() > max_history:
    position_history.resize(max_history)

  if check_self_collision():
    on_death()
  pass

func process_lasso(delta: float) -> void:
  process_snake(delta)
  # generate preview
  

func check_self_collision() -> bool:
  var skip_segments: int = 4
  for i: int in range(skip_segments, segments.size()):
    var distance: float = head.global_position.distance_to(segments[i])
    if distance < collision_radius * 1.2:
      return true
  return false

func on_death() -> void:
  is_alive = false
  modulate = Color.RED

func apply_cosmetics() -> void:
  body.clear_points() 
  body.add_point(body.to_local(head.global_position))
  for i: int in range(segments.size()):
    var history_index: int = (i + 1) * segment_spacing
    if history_index < position_history.size():
      segments[i] = position_history[history_index]
    body.add_point(body.to_local(segments[i]))
