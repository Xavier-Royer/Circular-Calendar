extends Node2D
var CategroyContainer = load("res://CircularCategoryContainer.tscn")
var TaskContainer = load("res://TaskContainer.tscn")
var categoryColors = []
#font link https://godotengine.org/asset-library/asset/316
# Called when the node enters the scene tree for the first time.
var year 
var month
var tasksEachMonth =[]
var yearCalendar = []
var currentTasks
var calendarCenter  = Vector2(420,350)
var innerRadius = 150
var outerRadius = 250
var outlineColor = Color.WHITE
var outlineWidth = 10 
var categories
var circular = true
@onready var cursiveFont = load("res://architect-s-daughter/ArchitectsDaughter.ttf") 

@onready var threshold = Global.settings[0]
@onready var pixelPerHour = (outerRadius-innerRadius)/threshold
var startYear
var offsetAngle = 15
var oldOffset = 15 


var updateDraw = true
var lineStartPosition = Vector2(calendarCenter.x -(2.4*innerRadius), calendarCenter.y + 60)
var lineEndPosition = Vector2(calendarCenter.x +(2.4*innerRadius), calendarCenter.y+60)

var gap = (lineEndPosition.x -lineStartPosition.x)/12
var startOffset = (lineStartPosition.x -454) +(gap/2)
var linearOffset = startOffset
var oldLinearOffset = startOffset

var customCalendarImages = []





func _ready():
	#artitectFont = DynamicFont.new()
	
	#load the outside images 
	for i in range(12):
		
		if false:#ResourceLoader.l("res://"+DateManager.months[i]+".dds") != null:
			print("loading file")
			customCalendarImages.append(load("res://"+DateManager.months[i]+".dds"))
		else:
			customCalendarImages.append(load("res://MonthImages//"+DateManager.months[i]+".png"))
	
	
	var date = Time.get_datetime_dict_from_system()
	year = int(date.get("year"))
	month = int(date.get("month"))
	startYear = floor(year/100) * 100
	for i in 100:
		$Titlte/YearNumber.add_item(str(2000+i))
		$Titlte/YearNumber.get_popup().max_size = Vector2(100,150)
	var index = year -2000
	$Titlte/YearNumber.select(index)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	#print(offsetAngle)
	
	if circular:
		$ColorRect.scale.y=.5
		if oldOffset != offsetAngle or updateDraw:
			if Global.settings[2] == true:
				
				$Sprite2D.texture  = customCalendarImages[int(((-1*offsetAngle)+15)/30) %12]
				#$Sprite2D.texture  = load("res://MonthImages//"+DateManager.months[int(((-1*offsetAngle)+15)/30) %12]+".png")
			queue_redraw()
		else:
			$Sprite2D.texture  = customCalendarImages[int(((-1*offsetAngle)+15)/30) %12]
			#$Sprite2D.texture  = load("res://MonthImages//"+DateManager.months[int(((-1*offsetAngle)+15)/30) %12]+".png")
		oldOffset = offsetAngle
		updateDraw =false
	else:
		if oldLinearOffset != linearOffset or updateDraw:
			$ColorRect.set_position(Vector2(linearOffset , lineStartPosition.y -496 + 90 ))
			$ColorRect.scale.y=.2
			queue_redraw()
			if Global.settings[2] == true:
				$Sprite2D.texture  = customCalendarImages[  (linearOffset-startOffset)/gap   ]
				#$Sprite2D.texture  = load("res://MonthImages//"+DateManager.months[  (linearOffset-startOffset)/gap   ]+".png")
		else:
			$Sprite2D.texture  = customCalendarImages[  (linearOffset-startOffset)/gap   ]
			#$Sprite2D.texture  = load("res://MonthImages//"+DateManager.months[  (linearOffset-startOffset)/gap   ]+".png")
		oldLinearOffset = linearOffset
		updateDraw =false
		
	pass
	#queue_redraw()
	#offsetAngle+= delta*100

func clearTasks():
	for c in $ScrollContainer/VBoxContainer.get_children():
		c.name = "deleted"
		$ScrollContainer/VBoxContainer.remove_child(c)
		c.queue_free()

func loadTasks(_categories, tasks):
	var settings = FileManager.loadSettings()
	threshold = settings[0]
	
	if settings[1] == false:
		$Sprite2D.hide()
	else:
		$Sprite2D.show()
	
	
	
	
	currentTasks = tasks
	#categories = _categories
	categories = []
	categoryColors = []
	for category in Global.categories:
		categories.append(category[0])
		categoryColors.append(Color(category[1],category[2],category[3],category[4]))
	
	
	
	clearTasks()
	loadYearCalendarData(year, tasks)
	loadSideBar(month)
	linearOffset = ((month-1) *gap) +startOffset
	offsetAngle  = 15 +(month-1)*-30
	loadCalendarDisplay()
	
	

func loadYearCalendarData(year,  tasks):
	
	yearCalendar = []
	for m in DateManager.months:
		var month =[]
		for c in categories:
			month.append(0)
		yearCalendar.append(month)
	
	tasksEachMonth =[]
	for m in DateManager.months.size():
		tasksEachMonth.append([])
	#repeat for everydate in everytask and add them to the month if the date is relevant 
	for t in tasks:
		if year == t.startYear:
			for i in t.startYearStartDates.size():
				tasksEachMonth[t.startYearStartDates[i][1]-1].append([t,t.startYearStartDates[i]])
				for j in t.startYearEndDates[i][1]- t.startYearStartDates[i][1] :
					tasksEachMonth[t.startYearStartDates[i][1]+j].append([t,t.startYearStartDates[i]])
			for m in t.hoursEachMonthStartYear.size():
				yearCalendar[m][categories.find(t.category)] += t.hoursEachMonthStartYear[m]
		
		elif year == t.endYear: 
			for i in t.endYearStartDates.size():
				tasksEachMonth[t.endYearStartDates[i][1]-1].append([t,t.endYearStartDates[i]])
				for j in t.endYearEndDates[i][1]- t.endYearStartDates[i][1] :
					tasksEachMonth[t.endYearStartDates[i][1]+j].append([t,t.endYearStartDates[i]])
			for m in t.hoursEachMonthEndYear.size():
				yearCalendar[m][categories.find(t.category)] += t.hoursEachMonthEndYear[m]
		
		elif (year > t.startYear) and (year < t.endYear):
			for i in t.middleYearStartDates.size():
				tasksEachMonth[t.middleYearStartDates[i][1]-1].append([t,t.middleYearStartDates[i]])
				for j in t.middleYearEndDates[i][1] - t.middleYearStartDates[i][1] :
					tasksEachMonth[t.middleYearStartDates[i][1]+j].append([t,t.middleYearStartDates[i]])
			for m in t.hoursEachMonthMiddleYear.size():  
				yearCalendar[m][categories.find(t.category)] += t.hoursEachMonthMiddleYear[m]
		
	
	
	
		

func loadSideBar(month):
	$ScrollBackGround/Month.set_text(DateManager.months[month-1])
	
	#for old code, non rotating
	#$ColorRect.rotation_degrees = 375 - (month*30)
	
	$ColorRect.rotation_degrees = 0
	
	
	
	
	#only gets relevant categoires for sidepanel for the month
	var categoriesInMonth =[] 
	for date in tasksEachMonth[month-1]:
		if categoriesInMonth.find(date[0].category) == -1:
			categoriesInMonth.append(date[0].category)
	
	print("categoires in month:")
	print(categoriesInMonth)
	#ensures the colors are right
	for c in categories.size():
		#would get rid of unneeded categories for the month
		if categoriesInMonth.find(categories[c])!=-1:
			var category = CategroyContainer.instantiate()
			category.get_child(0).get_child(0).set_modulate( categoryColors[c] )
			category.get_child(0).get_child(1).text = categories[c]
			
			#category.get_child(0).get_child(1).add_theme_font_size_override("font_size" , 14)
			category.get_child(0).get_child(1).add_theme_font_override("font",cursiveFont)
			
			
			
			category.name = categories[c]
			print("adding category:")
			print(categories[c])
			print(category)
			$ScrollContainer/VBoxContainer.add_child(category)
		
		
	#for every date in task that are in the month add to side bar
	#print(tasksEachMonth[1])
	
	#print("tasks this month: ")
	#print(tasksEachMonth[month-1])
	for task in tasksEachMonth[month-1]:
		var t = task[0]
		var taskDate = task[1]
		
		var category = null
		for c in $ScrollContainer/VBoxContainer.get_children():
			if c.name == t.category:
				category = c
		
		#var category = $ScrollContainer/VBoxContainer.get_child(categories.find(t.category))
		#print(t.category)
		#print(category)
		#print(category)
		var taskNode = TaskContainer.instantiate()
		
		taskNode.get_child(0).add_theme_font_override("font",cursiveFont)  
		taskNode.get_child(0).add_theme_font_size_override("font_size",12) 
		
		#$Titlte/Year
		taskNode.get_child(1).add_theme_font_override("font",cursiveFont)  
		taskNode.get_child(1).add_theme_font_size_override("font_size",12) 
		
		
		
		taskNode.get_child(0).text = "   - " + t.taskName + " " + str(taskDate[1]) + "/"+ str(taskDate[0]) + "/"+ str(year)
		taskNode.get_child(1).connect("pressed",self.get_parent().editTask.bind(t))
		category.add_child(taskNode)
		category.move_child(taskNode,category.get_child_count()-2)
		
		var font_size = 11
		print("SIZEEEEEEEEEEEEE" +str(taskNode.size.x))
		while ( (taskNode.get_child(0).size.x+taskNode.get_child(1).size.x) > 280):
			print("making smaller")
			#print(taskNode.size.x)
			print(taskNode.get_child(0).size.x+taskNode.get_child(1).size.x)
			taskNode.get_child(1).add_theme_font_size_override("font_size",font_size)
			taskNode.get_child(0).add_theme_font_size_override("font_size",font_size) 
			font_size -=1
			if (font_size< 8):
				var test = "test"
				taskNode.get_child(0).text = "   - " + t.taskName.left(30) + "..." + " " + str(taskDate[1]) + "/"+ str(taskDate[0]) + "/"+ str(year)
				break
		print(font_size)

func loadCalendarDisplay():
	$ColorRect.set_position(Vector2(calendarCenter.x -454 , calendarCenter.y-9 -496 ))
	updateDraw = true
	#self.queue_redraw()
	

		
	
	
func buttonPressed(_month):
	
	#new code
	var tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_SINE)
	
	var rotateDegrees = 0 
	rotateDegrees = ((_month+1)-month) 
	

	if rotateDegrees> 6:
		rotateDegrees -=12 
	if rotateDegrees< -6:
		rotateDegrees +=12 
	
	rotateDegrees*=-30
	
	var newOffset = ((_month) *gap) +startOffset
	
	if circular:
		linearOffset = newOffset
		tween.tween_property(self,"offsetAngle",offsetAngle + rotateDegrees,.75)
	else:
		offsetAngle+=rotateDegrees
		tween.tween_property(self,"linearOffset",newOffset,.75)

	#month = _month + 1
	print("current month:")
	print(month)
	print("new month")
	print(_month)
	month= _month +1
	clearTasks()
	#updateImage(_month+1)
	loadSideBar(_month+1)



func _on_year_number_item_selected(index):
	year = index + startYear
	loadTasks(categories,currentTasks)
	print("the year is now: ")
	print(year)

func _draw():
#drawing outline of calendar 
	for c in $MonthButtons.get_children():
		c.name = "deleted"
		c.queue_free()
	
	if circular:
		pixelPerHour = (outerRadius-innerRadius)/threshold
		$ColorRect.set_position(Vector2(calendarCenter.x -454 , calendarCenter.y-9 -496 ))
		draw_arc(calendarCenter,innerRadius,0,10,360,outlineColor, outlineWidth)
	
		#drawing crssoing lines
		var angle = 360/12 
		for i in 180/angle:
			var startAngle  = angle*i
			startAngle += offsetAngle
			var xoffset = cos(deg_to_rad(startAngle)) * innerRadius
			var yoffset = sin(deg_to_rad(startAngle)) * innerRadius
			draw_line(Vector2(calendarCenter.x + xoffset, calendarCenter.y + yoffset), Vector2(calendarCenter.x -xoffset, calendarCenter.y - yoffset),outlineColor,outlineWidth/2)
	
		#creat buttons
	
		#old offset for counterclokwise setup angle = -90 -15 +offsetAngle
		angle = -90 +offsetAngle -15
		var x = 0 
		for i in DateManager.months:
			var button = Button.new()
			
			button.add_theme_font_size_override("font_size" , 14)
			button.add_theme_font_override("font",cursiveFont)  #($Titlte/Year.get_theme_font("font")))
			
			
			button.text = i.left(3)
			var xoffset = cos(deg_to_rad(angle)) * innerRadius*.75
			var yoffset = sin(deg_to_rad(angle)) * innerRadius*.75
			$MonthButtons.add_child(button)
			
			
			button.position = Vector2(calendarCenter.x + xoffset  - button.size.x/2, calendarCenter.y + yoffset  -button.size.y/2)
			button.connect("pressed",buttonPressed.bind(x))
			#draw_circle(Vector2(calendarCenter.x + xoffset , calendarCenter.y + yoffset  ), 5, Color.WHITE)
			x +=1
			angle += 30
			#was a -= for clockwise
		#draw dashed border
		var dashLength = 3 #in degrees 
		var dashAmount = 180/dashLength
		for i in dashAmount:
			draw_arc(calendarCenter,outerRadius,deg_to_rad(i*2*dashLength),deg_to_rad(i*2*dashLength + dashLength),6,outlineColor,outlineWidth/2)
		
		#print("printing year calendar")
		angle = -120 +offsetAngle
		for m in yearCalendar:
			var radius = 10
			var i = 0 
			for c in m:
				#print(c*pixelPerHour)
				draw_arc(calendarCenter,innerRadius + radius +c*pixelPerHour/2 ,deg_to_rad(angle+2),deg_to_rad(angle + 30 -2 ),6,categoryColors[i],c*pixelPerHour)
				i +=1 
				radius += c*pixelPerHour
				radius +=3
			angle += 30 
			#was a -= for counterclockwise
	else:
		
		print("DRAWING LINEAR")
		
		
		
		
		var thresholdY = lineStartPosition.y - (1.2*innerRadius)
		pixelPerHour = (lineStartPosition.y-thresholdY)/threshold
		
		draw_line(lineStartPosition, lineEndPosition,outlineColor,outlineWidth/2)
		
		
		
		
		
		var xoffset = 7
		var yoffset = 30
		#setup buttons
		var x = 0 
		for i in DateManager.months:
			var button = Button.new()
			button.text = i.left(3)
			button.add_theme_font_size_override("font_size" , 14)
			button.add_theme_font_override("font",cursiveFont)
			$MonthButtons.add_child(button)
			var buttonOffset = (((lineStartPosition.x + (gap*(x+1)) - (lineStartPosition.x + (gap*(0+x))))- button.size.x)/2)
			button.position = Vector2(lineStartPosition.x + (gap*x) + buttonOffset, lineStartPosition.y  -button.size.y/2 +yoffset)
			button.connect("pressed",buttonPressed.bind(x))
		
			x +=1
			draw_line(Vector2(lineStartPosition.x + (gap*x) , lineStartPosition.y+20 ),Vector2(lineStartPosition.x + (gap*x), thresholdY+50 ),outlineColor,outlineWidth/2)
			draw_line(Vector2(lineStartPosition.x + (gap*(x-1)) , lineStartPosition.y+20 ),Vector2(lineStartPosition.x + (gap*(x-1)), thresholdY +50),outlineColor,outlineWidth/2)
		
		#setup threshold line
		var dashLength = 10 # in pixels
		var dashAmount = (lineEndPosition.x -lineStartPosition.x)/dashLength/2
		for i in dashAmount:
			draw_line( Vector2(lineStartPosition.x + (dashLength*2*i),thresholdY ), Vector2(dashLength+ lineStartPosition.x + (dashLength*2*i),thresholdY ),outlineColor,outlineWidth/2)
			#draw_arc(calendarCenter,outerRadius,deg_to_rad(i*2*dashLength),deg_to_rad(i*2*dashLength + dashLength),6,outlineColor,outlineWidth/2)
		
		x = lineStartPosition.x
		for m in yearCalendar:
			var ycomponent = -10
			var i = 0 
			for c in m:
				#print(c*pixelPerHour)
				
				draw_rect(Rect2(Vector2(x+outlineWidth,ycomponent+lineStartPosition.y - (c*pixelPerHour)), Vector2(gap-(2*outlineWidth),c*pixelPerHour)),categoryColors[i])
				
				#draw_rect(Rect2(Vector2(x,ycomponent+lineStartPosition.y), Vector2(x+gap,c*pixelPerHour)),categoryColors[i])
				#draw_line(Vector2(x,ycomponent+lineStartPosition.y),Vector2(x+gap,ycomponent+lineStartPosition.y ),categoryColors[i],c*pixelPerHour)
				#draw_arc(calendarCenter,innerRadius + radius +c*pixelPerHour/2 ,deg_to_rad(angle+2),deg_to_rad(angle + 30 -2 ),6,categoryColors[i],c*pixelPerHour)
				i +=1 
				ycomponent -= c*pixelPerHour
				ycomponent -=1
			x += gap

#func updateImage(month): 
	#$Sprite2D.texture  = load("res://MonthImages//"+DateManager.months[month-1]+".png")
	#if month == 6:
#		$Sprite2D.texture  = load("res://June (1).png")
	#elif month  ==1:
	#	$Sprite2D.texture  = load("res://JANUARY BACKGROUND.png")


func _on_linear_view_pressed():
	if circular:
		circular = false
		updateDraw = true
		$HBoxContainer/LinearView.text = "CircularView"
	else:
		circular = true
		updateDraw = true
		$HBoxContainer/LinearView.text = "LinearView"


