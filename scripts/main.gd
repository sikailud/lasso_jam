extends Node2D

const FILE_BEGIN = "res://levels/level_"
const MAX_SCENE = 6

func is_finished() -> bool:
  return Global.enemies_left <= 0

func _ready() -> void:
  Global.countdown.on_cycle_end.connect(func() -> void: 
    if is_finished():
      go_to_next_level()
    else:
      if !$LevelChangeSound.playing: $LevelChangeSound.play()
      Global.player.on_death()
      get_tree().reload_current_scene()
  )

func _process(delta: float) -> void:
  print(Global.enemies_left)
  if is_finished():
    go_to_next_level()

  if Input.is_action_just_pressed("ui_left"):
    go_to_previous_level()
  if Input.is_action_just_pressed("ui_right"):
    go_to_next_level()

func go_to_next_level():
  var current_scene_file = get_tree().current_scene.scene_file_path
  var next_level_number = current_scene_file.to_int() + 1
  if next_level_number > 6:
    return
  if !$LevelChangeSound.playing: $LevelChangeSound.play()
  var next_level_path = FILE_BEGIN + str(next_level_number) + ".tscn"
  get_tree().change_scene_to_file(next_level_path)

func go_to_previous_level():
  var current_scene_file = get_tree().current_scene.scene_file_path
  var next_level_number = current_scene_file.to_int() - 1
  if next_level_number < 1:
    return
  if !$LevelChangeSound.playing: $LevelChangeSound.play()
  var next_level_path = FILE_BEGIN + str(next_level_number) + ".tscn"
  get_tree().change_scene_to_file(next_level_path)
