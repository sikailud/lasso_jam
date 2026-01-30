extends Node2D

@export var segment_count: int = 28
@export var segment_spacing: int = 5
@export var move_speed: float = 200.0
@export var turn_speed: float = 3.0
@export var collision_radius: float = 10.0

@onready var head: Node2D = $Head
@onready var body: Node2D = $Body

var segments: Array[Node2D] = []
var position_history: Array[Vector2] = []
var velocity: Vector2 = Vector2.RIGHT
var is_alive: bool = true

func _ready() -> void:
  var spacing: float = 20.0
    
  for i: int in range(segment_count * segment_spacing + 10):
    var trail_position: Vector2 = head.global_position - velocity * spacing * (i * 0.1)
    position_history.append(trail_position)
  
  for i: int in range(segment_count):
    var segment: Node2D = Node2D.new()
    body.add_child(segment)
    
    var visual: ColorRect = ColorRect.new()
    visual.size = Vector2(16, 16)
    visual.position = Vector2(-8, -8)
    visual.color = Color.DARK_GREEN
    segment.add_child(visual)
    segments.append(segment)
    
    var history_index: int = (i + 1) * segment_spacing
    if history_index < position_history.size():
      segment.global_position = position_history[history_index]


func check_self_collision() -> bool:
  var skip_segments: int = 3
  for i: int in range(skip_segments, segments.size()):
    var distance: float = head.global_position.distance_to(segments[i].global_position)
    if distance < collision_radius:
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
  head.global_position += velocity * move_speed * delta
  
  position_history.push_front(head.global_position)
  
  var max_history: int = segment_count * segment_spacing + 10
  if position_history.size() > max_history:
    position_history.resize(max_history)
  
  for i: int in range(segments.size()):
    var history_index: int = (i + 1) * segment_spacing
    if history_index < position_history.size():
      segments[i].global_position = position_history[history_index]
  
  if check_self_collision():
    on_death()
  
  queue_redraw()

func _draw() -> void:
  if segments.size() > 0:
    var points: PackedVector2Array = PackedVector2Array()
    points.append(head.position)
    for segment: Node2D in segments:
      points.append(to_local(segment.global_position))
    draw_polyline(points, Color.GREEN, 3.0)
