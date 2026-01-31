extends Node2D

@onready var levels: Array[PackedScene] = [
  preload("res://levels/level_1.tscn"),
  preload("res://levels/level_2.tscn"),
  preload("res://levels/level_3.tscn"),
  preload("res://levels/level_4.tscn"),
  preload("res://levels/level_5.tscn")
]

var current_level: int = 0
@onready var level_count_label: Label = $CanvasLayer/Title/Label
@onready var level_change_sound: AudioStreamPlayer = $LevelChangeSound

func _ready() -> void:
  Global.countdown.on_cycle_end.connect(func() -> void:
    if current_level >= levels.size():
      return
    add_child(levels[current_level].instantiate())
    current_level += 1
    level_count_label.text = "- " + str(current_level)
    if !level_change_sound.playing:
      level_change_sound.play()
  )
  add_child(levels[current_level].instantiate())
  current_level += 1
