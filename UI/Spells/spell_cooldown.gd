extends Control

@export var timer: Timer
@onready var progress_bar: ProgressBar = $ProgressBar
var time_until_del: float = 0.5
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	progress_bar.max_value = timer.wait_time
	progress_bar.value = timer.wait_time

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	progress_bar.value = timer.wait_time - timer.time_left
	if timer.time_left == 0:
		queue_free()
	pass
