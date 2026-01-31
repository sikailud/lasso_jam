extends Node2D

@export var segment_count: int = 89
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
var invincible_time: float = 3.0

func _ready() -> void:
  generate_body()

func _process(delta: float) -> void:
  if !is_alive: return
  match current_state:
    State.SNAKE:
      process_snake(delta)
    State.LASSO:
      process_lasso(delta)
  apply_cosmetics()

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

func update_position_history() -> void:
  position_history.push_front(head.global_position)
  var max_history: int = segment_count * segment_spacing + 10
  if position_history.size() > max_history:
    position_history.resize(max_history)

func process_snake(delta: float) -> void:
  var mouse_position: Vector2 = get_global_mouse_position()
  var to_mouse: Vector2 = (mouse_position - head.global_position).normalized()
  velocity = velocity.lerp(to_mouse, turn_speed * delta).normalized()
  head.rotation = velocity.angle()
  head.global_position += velocity * move_speed * delta
  update_position_history()
  
  var head_to_tail: Vector2 = segments[-1] - head.global_position
  if head_to_tail.length() <= 40.0:
    body.default_color = Color.RED
    if Input.is_action_just_pressed("down"):
      current_state = State.LASSO
  else:
    body.default_color = Color.BLUE

  # if check_self_collision():
  #   on_death()
  
  queue_redraw()

func process_lasso(delta: float) -> void:
  var target_position: Vector2 = segments[-1]
  head.global_position = target_position
  update_position_history()
  var area: Area2D = Area2D.new()
  add_child(area)
  var collision_polygon: CollisionPolygon2D = CollisionPolygon2D.new()
  collision_polygon.polygon = body.points.duplicate() 
  area.add_child(collision_polygon)
  current_state = State.SNAKE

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
