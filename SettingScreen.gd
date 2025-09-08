extends Node2D

var CategroyContainer = load("res://CircularCategoryContainer.tscn")
var categoryEditing = null
signal categoryChagned
signal loadChanged
@onready var cursiveFont = load("res://architect-s-daughter/ArchitectsDaughter.ttf") 
var settings =[50,true,true] #load, boolean1, boolean2

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_button_pressed():
	$Popup/Invalid.hide()
	$Popup/HBoxContainer/TextEdit.text = ""
	$Popup/HBoxContainer3/ColorPickerButton.color = Color(1,1,1)
	$Popup/Editing.hide()
	$Popup/Adding.show()
	$Popup.show()



func _on_back_pressed():
	$Popup.hide()


func _on_add_category_pressed():
	if categoryExists($Popup/HBoxContainer/TextEdit.text) or $Popup/HBoxContainer/TextEdit.text == "" :
		$Popup/Invalid.show()
		
	else:
		createCategory($Popup/HBoxContainer/TextEdit.text,$Popup/HBoxContainer3/ColorPickerButton.color )
		$Popup.hide()
		updateCategories()
		#for i in category.get_child(0).get_children():
			#i.size = Vector2(3,3)

func editCategory(categoryName, categoryColor, category):
	$Popup/Invalid.hide()
	$Popup.show()
	$Popup/Editing.show()
	$Popup/Adding.hide()
	$Popup/HBoxContainer/TextEdit.text = categoryName
	$Popup/HBoxContainer3/ColorPickerButton.color = categoryColor
	categoryEditing= category
	


func _on_delete_pressed():

	
	$Popup.hide()
	emit_signal("categoryChagned",categoryEditing.name, null)
	categoryEditing.name  = "deletion"
	categoryEditing.queue_free()
	updateCategories()
	
	#events that were in taht category will break
	

func _on_save_pressed():
	
	if (categoryExists($Popup/HBoxContainer/TextEdit.text) and $Popup/HBoxContainer/TextEdit.text != categoryEditing.name) or ($Popup/HBoxContainer/TextEdit.text =="") :
		#popup erorr display
		print(categoryEditing.name)
		$Popup/Invalid.show()
	
	else:
		if $Popup/HBoxContainer/TextEdit.text != categoryEditing.name:
			emit_signal("categoryChagned",categoryEditing.name, $Popup/HBoxContainer/TextEdit.text)
		categoryEditing.name = $Popup/HBoxContainer/TextEdit.text
		categoryEditing.get_child(0).get_child(0).modulate = $Popup/HBoxContainer3/ColorPickerButton.color
		categoryEditing.get_child(0).get_child(1).text = $Popup/HBoxContainer/TextEdit.text
		$Popup.hide()
		updateCategories()

func updateCategories():
	var categories = []
	var firstpass =true
	for child in $ScrollContainer/VBoxContainer.get_children():
		if firstpass: 
			firstpass = false
		elif child.name != "deletion":
			var color = child.get_child(0).get_child(0).modulate
			var category = [child.name, color.r,color.g,color.b,color.a]
			categories.append(category)
	Global.categories = categories 
	FileManager.saveCategories(Global.categories)

func loadPage():
	$Popup.hide()
	var firstpass =true
	for child in $ScrollContainer/VBoxContainer.get_children():
		if firstpass: 
			firstpass = false
		else:
			child.name = "delteted"
			child.queue_free()
	
	
	for category in FileManager.loadCategories():
		var color =  Color(category[1],category[2],category[3],category[4])
		createCategory(category[0],color)
		
	settings = FileManager.loadSettings()
	$InvalidLoad.hide()
	$VBoxContainer/Load/TextEdit.text = str(settings[0])
	$VBoxContainer/BackgroundIamges2/BackgroundIamges.button_pressed = settings[1]
	$VBoxContainer/FlikcerImages/FlickerIamges.button_pressed = settings[2]

func createCategory(cat_name, cat_color):
	var category = CategroyContainer.instantiate()
	
	#button.add_theme_font_size_override("font_size" , 14)
	category.get_child(0).get_child(1).add_theme_font_override("font",cursiveFont)
	
	category.get_child(0).get_child(0).set_modulate(cat_color)
	category.get_child(0).get_child(1).text = cat_name
	category.name = cat_name
	category.get_child(1).queue_free()
	var editButton = Button.new()
	editButton.text = "edit"
	category.get_child(0).add_child(editButton)
	
	
	
	category.get_child(0).add_theme_constant_override("separation",5)
	editButton.add_theme_font_override("font",cursiveFont)
	editButton.connect("pressed",editCategory.bind(category.name, category.get_child(0).get_child(0).get_modulate(),category))
	$ScrollContainer/VBoxContainer.add_child(category)

	if (category.size.x >280):
		category.get_child(0).get_child(1).text =cat_name.left(14)+ "..."

func categoryExists(categoryName):
	for c in Global.categories:
		if c[0] == categoryName:
			return(true)
	return(false)




func _on_text_edit_text_changed():
	var loadText = $VBoxContainer/Load/TextEdit.text
	if (loadText.is_valid_float()):
		settings[0] = float(loadText)
		FileManager.saveSettings(settings)
		$InvalidLoad.hide()
		$HBoxContainer/Home.disabled =false
		emit_signal("loadChanged")
	else:
		$InvalidLoad.show()
		$HBoxContainer/Home.disabled =true

	

func _on_background_iamges_pressed():
	print("settings first toogle " +str( $VBoxContainer/BackgroundIamges2/BackgroundIamges.button_pressed))
	settings[1] = $VBoxContainer/BackgroundIamges2/BackgroundIamges.button_pressed
	FileManager.saveSettings(settings)


func _on_flicker_iamges_pressed():
	settings[2] =$VBoxContainer/FlikcerImages/FlickerIamges.button_pressed
	FileManager.saveSettings(settings)
