extends Node
var TaskScene = load("res://task.tscn")
var categories = []
var  categoryButton

# Called when the node enters the scene tree for the first time.
func _ready():
	#load data 
	FileManager.loadCategories()
	FileManager.loadSettings()
	categoryButton = $ScreenManager/EditTaskScreen/VBoxContainer2/TaskCategory/OptionButton
	
	#create task objects from saved data
	var tasks = FileManager.loadTasks()
	if tasks != null:
		for t in tasks:
			if t != "":
				var task = TaskScene.instantiate()
				task.createTask([t.get_slice(',',0),t.get_slice(',',1),t.get_slice(',',2),t.get_slice(',',3),t.get_slice(',',4),t.get_slice(',',5),t.get_slice(',',6),t.get_slice(',',7),t.get_slice(',',8)])
				$Tasks.add_child(task)
	
	#updateCategoires()
		
	#$ScreenManager/EditTaskScreen.connect("addingCategory",addCategory)
	$ScreenManager/EditTaskScreen.connect("creatingTask",createNewTask)
	$ScreenManager/EditTaskScreen.connect("deletingTask",deleteTask)
	
	$ScreenManager/SettingScreen.connect("categoryChagned",changeCategoryNames)
	$ScreenManager/SettingScreen.connect("loadChanged",updateVacationTasks)
	
	
	$ScreenManager/CircularCalendar.loadTasks(categories, $Tasks.get_children())
	
	$ScreenManager/SettingScreen.loadPage()
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

#func addCategory():
	#var categoryName = $ScreenManager/EditTaskScreen.categoryName
	#categories.append(categoryName)
	#categoryButton.add_item(categoryName)
	#categoryButton.select(categoryButton.get_item_count()-1)
	
func createNewTask():
	var task = TaskScene.instantiate()
	task.createTask($ScreenManager/EditTaskScreen.parameters)
	$Tasks.add_child(task)
	FileManager.saveTasks($Tasks.get_children())
	$ScreenManager.returnToHome(categories, $Tasks.get_children())
	#switchScreens

func deleteTask():
#	updateCategoires()
	FileManager.saveTasks($Tasks.get_children())
	$ScreenManager.returnToHome(categories, $Tasks.get_children())


#func updateCategoires():
#	for c in Global.categories:
#		categoryButton.add_item(c[0])
#	categoryButton.select(-1)
	
	
	
	
func changeCategoryNames(oldCategory, newCategory):
	for t in $Tasks.get_children():
		if t.category == oldCategory:
			if newCategory == null:
				t.name = "deletion"
				t.queue_free()
				print("deltingg")
			else:
				t.category = newCategory
	FileManager.saveTasks($Tasks.get_children())
	
	



func _on_home_pressed():
	FileManager.saveTasks($Tasks.get_children())
	$ScreenManager.returnToHome(FileManager.loadCategories(), $Tasks.get_children())

func updateVacationTasks():
	for t in $Tasks.get_children():
		if t.loadUnit == "Vacation":
			print("makingNewTask")
			print(Global.settings[0])
			var task = TaskScene.instantiate()
			task.createTask([t.taskName, t.load, t.saveStartDate, t.saveEndDate  , t.frequency , t.endYear, t.category,t.details,t.loadUnit])
			t.queue_free()
			$Tasks.add_child(task)
			
