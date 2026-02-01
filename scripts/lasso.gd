extends Node2D

@export var segment_count: int = 21
@export var segment_spacing: int = 15
@export var move_speed: float = 180.0
@export var turn_speed: float = 4.5
@export var collision_radius: float = 12.0
@export var tail_detect_range: float = 64.0
@export var addduoshao: int = 5

@onready var head: CharacterBody2D = $Head
@onready var body: Line2D = $Body
@onready var mask_shader: ShaderMaterial = preload("res://shaders/mask_shader.tres")
@onready var vanish_particle: PackedScene = preload("res://scenes/vanish_Particle.tscn")
@onready var connect_sound: AudioStreamPlayer2D = $Head/ConnectSound
@onready var death_sound: AudioStreamPlayer2D = $Head/DeathSound
@onready var ye_sound: AudioStreamPlayer2D = $Head/YeSound
@onready var mouse_hint: AnimatedSprite2D = $MouseHint

var tail_sprite: Sprite2D

enum State { SNAKE, LASSO }
var current_state: State = State.SNAKE
var position_history: Array[Vector2] = []
var velocity: Vector2 = Vector2.RIGHT
var segments: PackedVector2Array
var is_alive: bool = true
var is_invincible: bool = false
var invincible_time: float = 1.0
var body_collider: Area2D

func _ready() -> void:
  tail_sprite = Sprite2D.new()
  tail_sprite.texture = load("res://textures/lasso_tail.png")
  add_child(tail_sprite)
  Global.player = self
  body_collider = Area2D.new()
  generate_body()
  mouse_hint.hide()

func _process(delta: float) -> void:
  if segments.size() <= 3:
    on_death()

  if !is_alive:
    return
  
  match current_state:
    State.SNAKE:
      process_snake(delta)
    State.LASSO:
      process_lasso(delta)
  apply_cosmetics()

func generate_body() -> void:
  body.width = collision_radius * 1.2
  body.joint_mode = Line2D.LINE_JOINT_SHARP

   #body_collider = Area2D.new()
   #body_collider.add_to_group("player")
   #body_collider.collision_layer = 2
   #body_collider.collision_mask = 0
   #body_collider.area_entered.connect(func (a: Area2D) -> void:
     #if a.is_in_group("enemy"):
       #remove_segment(4)
   #)
#
   #add_child(body_collider)
  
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
    var collision_shape := CollisionShape2D.new()
    var circle := CircleShape2D.new()
    circle.radius = collision_radius
    collision_shape.shape = circle
    body_collider.add_child(collision_shape)

func update_position_history() -> void:
  position_history.push_front(head.global_position)
  var max_history: int = segment_count * segment_spacing + 10
  if position_history.size() > max_history:
    position_history.resize(max_history)

func start_blinking():
  var tween = create_tween()
  tween.set_loops(3)  # Number of blinks
  tween.tween_property(self, "modulate", Color(0.2, 0.2, 0.2, 1.0), 0.1)
  tween.tween_property(self, "modulate", Color.WHITE, 0.1)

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
    Global.title.start_blinking() 
    start_blinking()
    if Global.hintleduoshaoci < 3:
      mouse_hint.show()
    if Input.is_action_just_pressed("down"):
      Global.hintleduoshaoci += 1
      current_state = State.LASSO
      play_connect_sound()
      Global.camera.shake(5, 0.2)
  else:
    mouse_hint.hide()
    # get_tree().create_timer(1).timeout.connect(func() -> void: mouse_hint.hide())
  
  if check_self_collision() && !is_invincible:
    on_death()

func process_lasso(_delta: float) -> void:
  var area: Warea2D = Warea2D.new()

  area.body_entered.connect(
    func(b: Node2D) -> void:
      if b.is_in_group("player") && area.player_exited: 
        on_death()
      elif b.is_in_group("enemy"):
        b.kill()
        add_segment(addduoshao)
  )

  area.area_entered.connect(
    func(a: Area2D) -> void:
      if a.is_in_group("enemy"):
        a.kill()
        add_segment(addduoshao)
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

  invi(invincible_time)
  
  add_child(area)
  current_state = State.SNAKE

func invi(time: float) -> void:
  is_invincible = true
  var invicible_timer: SceneTreeTimer = get_tree().create_timer(time)
  invicible_timer.timeout.connect(func() -> void: is_invincible = false)

func check_self_collision() -> bool:
  var skip_segments: int = 4
  var skip_segments_at_end: int = 2
  for i: int in range(skip_segments, segments.size() - skip_segments_at_end):
    var distance: float = head.global_position.distance_to(segments[i])
    if distance < collision_radius * 1.2:
      return true
  return false

func on_death() -> void:
  var particle: GPUParticles2D
  if is_alive:
    particle = vanish_particle.instantiate()
    add_child(particle)
    particle.global_position = head.global_position
    particle.emitting = true
    head.hide()
    body.hide()
    particle.show()
    play_death_sound()
  is_alive = false
  get_tree().create_timer(2).timeout.connect(get_tree().reload_current_scene)

func play_death_sound() -> void:
  Global.camera.shake(20, 0.35)
  if !death_sound.playing:
    death_sound.play()

func play_connect_sound() -> void:
  if !connect_sound.playing:
    connect_sound.play()

func play_ye_sound() -> void:
  if !ye_sound.playing:
    ye_sound.play()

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
 
    # Add new collision shape for this segment
    var collision_shape = CollisionShape2D.new()
    var circle = CircleShape2D.new()
    circle.radius = collision_radius
    collision_shape.shape = circle
    collision_shape.global_position = new_position
    body_collider.add_child(collision_shape)
  
  # Ensure position history is large enough for all segments
  _ensure_history_size()
  play_ye_sound()

func remove_segment(count: int) -> void:
  # Clamp count to avoid removing more segments than we have
  var segments_to_remove: int = mini(count, segment_count - 1)  # Keep at least 1 segment
  
  for i in range(segments_to_remove):
    # Remove the last segment
    segments.remove_at(segments.size() - 1)
    segment_count -= 1
    
    # Remove the corresponding collision shape
    var collision_shapes = body_collider.get_children()
    if collision_shapes.size() > 0:
      var last_collision = collision_shapes[collision_shapes.size() - 1]
      body_collider.remove_child(last_collision)
      last_collision.queue_free()

  # Show particle effect at the new tail position
  if segments.size() > 0:
    var particle: GPUParticles2D = vanish_particle.instantiate()
    add_child(particle)
    particle.global_position = segments[-1]
    particle.emitting = true
    particle.show()

  # Optionally trim position history to save memory
  _trim_history()
  play_death_sound()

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

  var collision_shapes = body_collider.get_children()

  for i: int in range(segments.size()):
    var history_index: int = (i + 1) * segment_spacing
    if history_index < position_history.size():
      segments[i] = position_history[history_index]
    body.add_point(body.to_local(segments[i]))

    if i < collision_shapes.size():
      collision_shapes[i].global_position = segments[i]

  var tail_position: Vector2 = segments[-1]
  var tail_direction: Vector2 = (segments[-1] - segments[-2]).normalized()
  var tail_rotation: float = tail_direction.rotated(-PI / 2).angle()
  tail_sprite.scale = Vector2(0.28, 0.28)
  tail_sprite.rotation = tail_rotation
  tail_sprite.global_position = tail_position + tail_direction * 9

  mouse_hint.global_position = head.global_position + Vector2.DOWN * 80
  if !mouse_hint.is_playing():
    mouse_hint.play()
