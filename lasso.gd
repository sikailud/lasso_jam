extends Node2D

@export var head_speed: float = 300.0
@export var segment_count: int = 80
@export var spacing: float = 20.0
@export var turn_speed: float = 2.5

@onready var body: Node2D = $Body
@onready var head: Node2D = $Head

var segments: Array[Node2D] = []
var movement_direction: Vector2 = Vector2.UP

func _ready() -> void:
  for i in range(segment_count):
    var segment: Node2D = Node2D.new()
    segment.position = Vector2(0, (i + 1) * spacing)
    segments.append(segment)
    body.add_child(segment)

func limit_angle_between(from: Vector2, to: Vector2, max_angle: float) -> Vector2:
  var angle = from.angle_to(to)
  angle = clamp(angle, -max_angle, max_angle)
  return from.rotated(angle).normalized()

func _process(delta: float) -> void:
  head.global_position += movement_direction.normalized() * head_speed * delta

  var input_direction: Vector2 = Vector2(
    Input.get_axis("left", "right"),
    Input.get_axis("up", "down"),
  )
  
  if input_direction.length() > 0: 
    movement_direction = movement_direction.move_toward(input_direction.normalized(), delta * turn_speed)

  var previous: Node2D = head
  for i in range(segment_count):
    var current: Node2D = segments[i]
    var previous_to_current: Vector2 = current.global_position - previous.global_position
    if previous_to_current.length() >= spacing:
      var target_direction: Vector2 = previous_to_current.normalized()
      if i < 0:
        var previous_direction = (previous.global_position - segments[i - 1].global_position).normalized()
        target_direction = limit_angle_between(previous_direction, target_direction, deg_to_rad(20.0))
      current.global_position = previous.global_position + previous_to_current.normalized() * spacing
    previous = current

  queue_redraw()

func _draw() -> void:
  draw_circle(head.position, 10.0, Color.AQUA)
  for segment in segments:
    draw_circle(segment.position, 10.0, Color.BLUE)
