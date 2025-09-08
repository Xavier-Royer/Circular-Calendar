extends Node2D
@onready var calendarScreen  = $CircularCalendar
@onready var currentScreen =  $CircularCalendar
# Called when the node enters the scene tree for the first time.
func _ready():
	$EditTaskScreen.reset()
	#nextScreen($EditTaskScreen)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
	
	
func returnToHome(categories, tasks):
	calendarScreen.loadTasks(categories, tasks)
	nextScreen(calendarScreen)

func editTask(task):
	$EditTaskScreen.loadTask(task)
	nextScreen($EditTaskScreen)

func nextScreen(newScreen):
	#here because deletion speed problems 
	if currentScreen == $CircularCalendar:
		currentScreen.clearTasks()
	
	var tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_EXPO)
	tween.tween_property(currentScreen,"position",Vector2(1155,0),.5)
	
	tween.tween_property(newScreen,"position",Vector2(0,0),.5)
	currentScreen = newScreen
		
	
	

	
	


func _on_add_task_pressed():
	$EditTaskScreen.reset()
	nextScreen($EditTaskScreen)


func _on_settings_pressed():
	$SettingScreen.loadPage()
	nextScreen($SettingScreen)
