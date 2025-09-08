extends Node



func saveTasks( tasks):

	var file = FileAccess.open("res://tasks.txt",FileAccess.WRITE)
	
	for t in tasks:
		if t.name != "deletion":
			var data = [t.taskName, t.load, t.saveStartDate, t.saveEndDate  , t.frequency , t.endYear, t.category,t.details,t.loadUnit]
			print(data)
			file.store_csv_line(data)
	file.close()
	

func loadTasks():
	var file = FileAccess.open("res://tasks.txt",FileAccess.READ)
	var tasks = []
	if file == null:
		return tasks
	while not file.eof_reached():
		tasks.append(file.get_line())
	file.close()
	return tasks

func saveCategories(categories):
	var file = FileAccess.open("res://categories.txt",FileAccess.WRITE)
	for category in categories:
		file.store_csv_line(category)
	file.close()

func loadCategories(): 
	var file = FileAccess.open("res://categories.txt",FileAccess.READ)
	var categories = []
	if file != null:
		while not file.eof_reached():
			var data = Array(file.get_line().split(","))
			if data.size() > 3:
				for i in range(4):
					data[i+1] = float(data[i+1])
				#data[1] = float(data[1])
				categories.append(data)
		file.close()
	Global.categories = categories
	return categories

func saveSettings(settings):
	#print("SAVING SETTINGS")
	var file = FileAccess.open("res://settings.txt",FileAccess.WRITE)
	file.store_csv_line(settings)
	file.close()

func loadSettings():
	var file = FileAccess.open("res://settings.txt",FileAccess.READ)
	var settings = []
	if file == null:
		saveSettings([50,true,true])
		return [50.0,true,true]
	else:
		settings = Array(file.get_line().split(","))
		if (settings.size() < 2):
			saveSettings([50,true,true])
			file.close()
			return [50.0,true,true]
		settings[0] = float(settings[0])
		settings[1] = (settings[1]) =="true"
		settings[2] = (settings[2]) == "true"
	file.close()
	Global.settings = settings
	return settings
	
