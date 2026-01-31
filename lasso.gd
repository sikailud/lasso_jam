extends Node2D

@export var segment_count: int = 40
@export var segment_spacing: int = 5
@export var move_speed: float = 200.0
@export var turn_speed: float = 3.0
@export var collision_radius: float = 10.0
@export var snap_distance: float = 30.0

@onready var head: Node2D = $Head
@onready var body: Line2D = $Body

var position_history: Array[Vector2] = []
var velocity: Vector2 = Vector2.RIGHT
var is_alive: bool = true
var segments: PackedVector2Array

func _ready() -> void:
  body.width = collision_radius * 2
  body.joint_mode = Line2D.LINE_JOINT_ROUND
  body.begin_cap_mode = Line2D.LINE_CAP_ROUND
  body.end_cap_mode = Line2D.LINE_CAP_ROUND
  
  var spacing: float = segment_spacing * 1.5
  for i: int in range(segment_count * segment_spacing + 10):
    var trail_position: Vector2 = head.global_position - velocity * spacing * (i * 0.1)
    position_history.append(trail_position)

  for i: int in range(segment_count):
    segments.append(Vector2.ZERO)
    var history_index: int = (i + 1) * segment_spacing
    if history_index < position_history.size():
      segments[i] = position_history[history_index]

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

func _process(delta: float) -> void:
  if !is_alive:
    return

  var mouse_position: Vector2 = get_global_mouse_position()
  var to_mouse: Vector2 = (mouse_position - head.global_position).normalized()
  velocity = velocity.lerp(to_mouse, turn_speed * delta).normalized()
  head.rotation = velocity.angle()
  head.global_position += velocity * move_speed * delta
  
  position_history.push_front(head.global_position)
  
  var max_history: int = segment_count * segment_spacing + 10
  if position_history.size() > max_history:
    position_history.resize(max_history)

  body.clear_points() 
  body.add_point(body.to_local(head.global_position))
  for i: int in range(segments.size()):
    var history_index: int = (i + 1) * segment_spacing
    if history_index < position_history.size():
      segments[i] = position_history[history_index]
    body.add_point(body.to_local(segments[i]))

  if check_self_collision():
    on_death()
