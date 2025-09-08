extends Node
var daysInMonth = [31,28,31,30,31,30,31,31,30,31,30,31]
var months = ["January","February","March","April","May","June","July","August","September","October","November","December"]

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass



func isDateBefore(startDate, endDate):
	for i in 3:
		if startDate[2-i] > endDate[2-i]:
			return false
		elif startDate[2-i] < endDate[2-i]:
			return true
	return true
	

func isValidDate(date):
	if date[1] > 0 and date[1] <13:
		if date[0] > 0 and date[0] < (daysInMonth[date[1]-1]+1):
			return true
	return false
	
func getAbsoluteDay(date):
	var days = 0 
	for m in date[1]-1:
		days += daysInMonth[m]
	days += date[0]
	return days 
	
func getFutureDate(startDate, daysAdded):
	var absoluteDay = getAbsoluteDay(startDate)
	
	absoluteDay += daysAdded
	print("absoulte day")
	print(absoluteDay)
	return(GetFormattedDate(absoluteDay))

func GetFormattedDate(absoluteDay):
	var month = 1
	
	var year = floor(absoluteDay/365)
	absoluteDay =  int(absoluteDay)%365
	
	for m in months.size(): 
		absoluteDay -= daysInMonth[m]
		if absoluteDay > 0: 
			month +=1 
		else:
			absoluteDay += daysInMonth[m]		
	return([absoluteDay,month,year])
