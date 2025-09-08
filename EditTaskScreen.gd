extends Node2D
var categoryName
var isEditing = false
#
var parameters = ["null","null","null","null","null","null","null","null","null"]
signal addingCategory 
signal creatingTask
signal deletingTask 

@onready var focusNodes = [$VBoxContainer/TaskName/TextEdit,
	$VBoxContainer/Load/TextEdit,
	$VBoxContainer/TaskStart/TextEdit,
	$VBoxContainer/TaskEnd/TextEdit,
	$VBoxContainer/Frequency/TextEdit,
	$VBoxContainer/Frequency/OptionButton,
	$VBoxContainer2/TaskEndYear/TextEdit,
	
	$VBoxContainer2/TaskCategory/OptionButton,
	$VBoxContainer2/TaskDetials]

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_button_pressed():
	$Popup.show()
	$Popup/HBoxContainer/TextEdit.text = ""


func _on_back_pressed():
	$ErrrorBackDrop.hide()
	$Popup.hide()


func _on_add_category_pressed():
	$ErrrorBackDrop.hide()
	var new = true
	#if $VBoxContainer2/TaskCategory/OptionButton.get_item_count > 0:
	for i in $VBoxContainer2/TaskCategory/OptionButton.get_item_count(): 
		var item = $VBoxContainer2/TaskCategory/OptionButton.get_item_text(i)
		if $Popup/HBoxContainer/TextEdit.text != item:
			pass
		else:
			new = false
			break
	if new and $Popup/HBoxContainer/TextEdit.text != "":
		$Popup.hide()
		categoryName =$Popup/HBoxContainer/TextEdit.text
		var categoryColor = $Popup/HBoxContainer3/ColorPickerButton.color
		Global.categories.append([categoryName,categoryColor.r, categoryColor.g,categoryColor.b,categoryColor.a] )
		FileManager.saveCategories(Global.categories)
		$VBoxContainer2/TaskCategory/OptionButton.add_item(categoryName)
		$VBoxContainer2/TaskCategory/OptionButton.select($VBoxContainer2/TaskCategory/OptionButton.get_item_count()-1)
		#emit_signal("addingCategory")
	else:
		$ErrrorBackDrop.show()
		$ErrrorBackDrop/ErrorMessage.text = "sorry that category already exists"
		#print error message


func _on_add_task_pressed():
	var startDate =[]
	var endDate = []
	var errorMessage = ""
	for j in $VBoxContainer.get_child_count():
		var c = $VBoxContainer.get_child(j)
		if c.get_child(1).text == "":
			errorMessage += "please enter a " + c.name + "\n"
		else:
			parameters[j] = c.get_child(1).text
			if c.name =="Frequency":
				if not ($VBoxContainer/Frequency/TextEdit.text.is_valid_float()):
					errorMessage += "sorry please type only a number for the frequency \n"
			elif c.name == "Load":
				if not ($VBoxContainer/Load/TextEdit.text.is_valid_float()) and ($VBoxContainer/Load/OptionButton.text != "Vacation") :
					errorMessage += "sorry please type only a number for the load \n"
				#else:
					#turns it into hours per week if its just in hours
					#if c.get_child(2).get_item_text(c.get_child(2).get_selected_id()) == "Total Hours":
						#parameters[j] = 7*float(parameters[j])
			elif c.name == "TaskStart" or  c.name == "TaskEnd":
				var date = []
				var text = c.get_child(1).text
				for i in 3:
					if (text.get_slice("/",i).is_valid_int() and text.get_slice("/",i) != null):
						date.append(int(text.get_slice("/",i)))
					else: 
						date=null
						break
				
				if date!= null and date.size() == 3:
					var month=date[0]
					date[0] = date[1]
					date[1] = month
					
					
					if DateManager.isValidDate(date):
						if c.name =="TaskStart":
							startDate = date
						else:
							endDate = date
					else:
						errorMessage +="your " +c.name + " date is invalid"
				else:
					errorMessage +="your " +c.name + " date is invalid"
			
	if (not ($VBoxContainer2/TaskEndYear/TextEdit.text.is_valid_int())) and not ($VBoxContainer2/TaskEndYear/TextEdit.text == ""):
		errorMessage += "invalid end year \n"
	if $VBoxContainer2/TaskCategory/OptionButton.get_selected_id() == -1:
		errorMessage += "please select a category"
	if startDate  != [] and endDate != []:
		if not  DateManager.isDateBefore(startDate,endDate):
			errorMessage += "end date is before start date"
	
	
	if errorMessage != "":
		var firstThreeLines = ""
		for i in range(min(errorMessage.get_slice_count("\n"),3)):
			if i < 3:
				firstThreeLines+= errorMessage.get_slice("\n",i)
				firstThreeLines+="\n"
			#else:
			#	break
		$ErrrorBackDrop/ErrorMessage.text= firstThreeLines
		#$ErrrorBackDrop/ErrorMessage.get_line_count()
		$ErrrorBackDrop.show()
	else:
		$ErrrorBackDrop/ErrorMessage.text = ""
		$ErrrorBackDrop.hide()

		parameters[4] += "/" + $VBoxContainer/Frequency/OptionButton.get_item_text($VBoxContainer/Frequency/OptionButton.get_selected_id())
		parameters[5] =  $VBoxContainer2/TaskEndYear/TextEdit.text
		parameters[6] = $VBoxContainer2/TaskCategory/OptionButton.get_item_text($VBoxContainer2/TaskCategory/OptionButton.get_selected_id())
		parameters[7] = $VBoxContainer2/TaskDetials.text
		parameters[8] =  ($VBoxContainer/Load/OptionButton.get_item_text($VBoxContainer/Load/OptionButton.get_selected_id()))
	
		
		emit_signal("creatingTask")
		
		#_taskName, _hoursPerWeek, _startDate, _endDate, _frequencey, endYear, _category,  _details
func loadTask(task):
	isEditing = true 
	$VBoxContainer/TaskName/TextEdit.text = task.taskName
	$VBoxContainer/Load/TextEdit.text = str(task.load)
	$VBoxContainer/TaskStart/TextEdit.text = task.saveStartDate
	$VBoxContainer/TaskEnd/TextEdit.text = task.saveEndDate
	$VBoxContainer2/TaskEndYear/TextEdit.text = str(task.endYear)
	$VBoxContainer2/TaskDetials.text = task.details
	
	var categoryOptionButton = $VBoxContainer2/TaskCategory/OptionButton
	for i in range(categoryOptionButton.item_count):
		categoryOptionButton.remove_item(0)
	var categories = FileManager.loadCategories()
	for c in categories:
		categoryOptionButton.add_item(c[0])
	categoryOptionButton.select(-1)
	
	for i in $VBoxContainer2/TaskCategory/OptionButton.item_count:
		if $VBoxContainer2/TaskCategory/OptionButton.get_item_text(i) == task.category:
			$VBoxContainer2/TaskCategory/OptionButton.select(i)
			
	for i in $VBoxContainer/Frequency/OptionButton.item_count:
		if $VBoxContainer/Frequency/OptionButton.get_item_text(i) == task.frequency.get_slice("/",1):
			$VBoxContainer/Frequency/OptionButton.select(i)
	$VBoxContainer/Frequency/TextEdit.text = task.frequency.get_slice("/",0)
	
	for i in $VBoxContainer/Load/OptionButton.item_count:
		if $VBoxContainer/Load/OptionButton.get_item_text(i) == task.loadUnit:
			$VBoxContainer/Load/OptionButton.select(i)
	
	$HBoxContainer/AddTask.text = "Save Task"
	task.queue_free()
	task.name = "deleted"
	
	
	
	
	
	
func reset():
	$ErrrorBackDrop.hide()
	$VBoxContainer/TaskName/TextEdit.text = ""
	$VBoxContainer/Load/TextEdit.text =""
	$VBoxContainer/TaskStart/TextEdit.text = ""
	$VBoxContainer/TaskEnd/TextEdit.text = ""
	$VBoxContainer/Frequency/OptionButton.select(0)
	$VBoxContainer/Load/OptionButton.select(0)
	$VBoxContainer2/TaskEndYear/TextEdit.text = ""
	if $VBoxContainer2/TaskCategory/OptionButton.get_item_count() > 0:
		$VBoxContainer2/TaskCategory/OptionButton.select(0)
	$VBoxContainer2/TaskDetials.text  = ""
	
	var categoryOptionButton = $VBoxContainer2/TaskCategory/OptionButton
	for i in range(categoryOptionButton.item_count):
		categoryOptionButton.remove_item(0)
	var categories = FileManager.loadCategories()
	for c in categories:
		categoryOptionButton.add_item(c[0])
	categoryOptionButton.select(-1)

func _on_delete_task_pressed():
	emit_signal("deletingTask")
	#savetasks 
	#switch screens 
	
func _input(event):
	if Input.is_key_pressed(KEY_TAB):
		get_viewport().set_input_as_handled()
		for n in focusNodes:
			if n.has_focus():
				if focusNodes.find(n)+1 != focusNodes.size():
					focusNodes[focusNodes.find(n)+1].grab_focus()
				break





func _on_load_unit_option_button_item_selected(index):
	if($VBoxContainer/Load/OptionButton.get_item_text(index)) == "Vacation":
		$VBoxContainer/Load/TextEdit.set_text("N/A")



func _on_option_frequency_unit_button_item_selected(index):
	if($VBoxContainer/Frequency/OptionButton.get_item_text(index)) == "Singular":
		$VBoxContainer/Frequency/TextEdit.set_text("1")
	elif($VBoxContainer/Frequency/OptionButton.get_item_text(index)) == "X per Period":
		$VBoxContainer/Load/OptionButton.select(1)




func _on_text_edit_focus_exited_start_date():
	var text = $VBoxContainer/TaskStart/TextEdit.text
	if (text.get_slice_count("/") ==2):
		var date = Time.get_datetime_dict_from_system()
		var year = int(date.get("year"))
		$VBoxContainer/TaskStart/TextEdit.text = text  + "/"+ str(year)
	


func _on_text_edit_focus_exited_date_end():
	var startMonth = 12
	var startDay = 31
	var startDateText = $VBoxContainer/TaskStart/TextEdit.text
	for i in 2:
		if (startDateText.get_slice("/",i).is_valid_int() and startDateText.get_slice("/",i) != null):
			if i == 0:
				startMonth = (int(startDateText.get_slice("/",i)))
			else:
				startDay = (int(startDateText.get_slice("/",i)))
	var addone = 0 

	var endMonth = 12
	var endDay = 31
	var text = $VBoxContainer/TaskEnd/TextEdit.text
	for i in 2:
		if (text.get_slice("/",i).is_valid_int() and text.get_slice("/",i) != null):
			if i == 0:
				endMonth = (int(text.get_slice("/",i)))
			else:
				endDay = (int(text.get_slice("/",i)))
	
	if (startMonth > endMonth):
		addone =1 
	elif (startMonth == endMonth and startDay >endDay):
		addone =1
	
	if (text.get_slice_count("/") ==2):
		var date = Time.get_datetime_dict_from_system()
		var year = int(date.get("year"))
		$VBoxContainer/TaskEnd/TextEdit.text = text  + "/"+ str(year+addone)
