extends Node2D

@export var segment_count: int = 21
@export var segment_spacing: int = 15
@export var move_speed: float = 180.0
@export var turn_speed: float = 3.2
@export var collision_radius: float = 10.0
@export var tail_detect_range: float = 50.0

@onready var head: CharacterBody2D = $Head
@onready var body: Line2D = $Body
@onready var mask_shader: ShaderMaterial = preload("res://shaders/mask_shader.tres")

enum State { SNAKE, LASSO }
var current_state: State = State.SNAKE
var position_history: Array[Vector2] = []
var velocity: Vector2 = Vector2.RIGHT
var segments: PackedVector2Array
var is_alive: bool = true
var is_invincible: bool = false
var invincible_time: float = 1.0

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
  body.width = collision_radius * 1.2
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
  if Input.get_last_mouse_velocity().length() > 0.1:
    var mouse_position: Vector2 = get_global_mouse_position()
    var to_mouse: Vector2 = (mouse_position - head.global_position).normalized()
    velocity = velocity.lerp(to_mouse, turn_speed * delta).normalized()
    head.rotation = velocity.angle()
  head.global_position += velocity * move_speed * delta
  update_position_history()
  
  var head_to_tail: Vector2 = segments[-1] - head.global_position
  if head_to_tail.length() <= tail_detect_range:
    current_state = State.LASSO

  if check_self_collision() && !is_invincible:
    on_death()
  
  queue_redraw()

func process_lasso(_delta: float) -> void:
  var area: Warea2D = Warea2D.new()

  area.body_entered.connect(
    func(b: Node2D) -> void:
      if b.is_in_group("player") && area.player_exited: 
        on_death()
      elif b.is_in_group("enemy"):
        b.queue_free()
        add_segment(5)
  )

  area.area_entered.connect(
    func(a: Area2D) -> void:
      if a.is_in_group("enemy"):
        a.queue_free()
        add_segment(5)
  )

  area.body_exited.connect(
    func(_b: Node2D) -> void:
      area.player_exited = true
  )
  
  var collision_polygon: CollisionPolygon2D = CollisionPolygon2D.new()
  collision_polygon.polygon.append(head.global_position)
  collision_polygon.polygon = body.points.duplicate() 
  area.add_child(collision_polygon)

  var visual: Polygon2D = Polygon2D.new()
  visual.polygon = collision_polygon.polygon
  visual.material = mask_shader

  area.add_child(visual)

  is_invincible = true
  var invicible_timer: SceneTreeTimer = get_tree().create_timer(invincible_time)
  invicible_timer.timeout.connect(func() -> void: is_invincible = false)
  
  add_child(area)
  current_state = State.SNAKE

func check_self_collision() -> bool:
  var skip_segments: int = 4
  var skip_segments_at_end: int = 5
  for i: int in range(skip_segments, segments.size() - skip_segments_at_end):
    var distance: float = head.global_position.distance_to(segments[i])
    if distance < collision_radius * 1.2:
      return true
  return false

func on_death() -> void:
  is_alive = false
  get_tree().reload_current_scene()

func add_segment(count: int) -> void:
  for i in range(count):
    # Calculate where the new segment should be based on the last segment's direction
    var new_position: Vector2
    if segments.size() >= 2:
      var direction: Vector2 = (segments[-1] - segments[-2]).normalized()
      new_position = segments[-1] + direction * segment_spacing
    else:
      # Fallback: extend backwards from head
      new_position = segments[-1] - velocity.normalized() * segment_spacing
    
    segments.push_back(new_position)
    segment_count += 1
  
  # Ensure position history is large enough for all segments
  _ensure_history_size()

func remove_segment(count: int) -> void:
  # Clamp count to avoid removing more segments than we have
  var segments_to_remove: int = mini(count, segment_count - 1)  # Keep at least 1 segment
  
  for i in range(segments_to_remove):
    segments.remove_at(segments.size() - 1)
    segment_count -= 1
  
  # Optionally trim position history to save memory
  _trim_history()

func _ensure_history_size() -> void:
  """Ensures position history is large enough to accommodate all segments"""
  var required_history: int = segment_count * segment_spacing + 10
  while position_history.size() < required_history:
    # Extend history by duplicating the last position
    position_history.push_back(position_history[-1] if position_history.size() > 0 else head.global_position)

func _trim_history() -> void:
  """Trims excess position history to save memory"""
  var max_history: int = segment_count * segment_spacing + 10
  if position_history.size() > max_history:
    position_history.resize(max_history)

func apply_cosmetics() -> void:
  body.clear_points() 
  body.add_point(body.to_local(head.global_position))
  for i: int in range(segments.size()):
    var history_index: int = (i + 1) * segment_spacing
    if history_index < position_history.size():
      segments[i] = position_history[history_index]
    body.add_point(body.to_local(segments[i]))
