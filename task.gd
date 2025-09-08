extends Node

var taskName
var startDate =[0,0,0]
var endDate =[0,0,0]
var load
var details 
var frequency 
var category
var endYear
var period 
var saveStartDate
var saveEndDate
var loadUnit 
var hoursPerWeek

#var startDates = []
#var endDates = []

var startYearStartDates = []
var startYearEndDates = []
var middleYearStartDates = []
var middleYearEndDates = []
var endYearStartDates = []
var endYearEndDates = []

var hoursEachMonthStartYear = []
var hoursEachMonthMiddleYear = []
var hoursEachMonthEndYear = []


var startYear
var frequencyPeriod
var frequencyUnit
var taskDuration
var crossesYear = false


#_taskName, _hoursPerWeek, _startDate, _endDate, _frequencey, endYear, _category,  _details, vacation
func createTask(arguments):
	self.loadUnit = arguments[8]
	print("load unit")
	print(loadUnit)
	self.taskName = arguments[0]
	load = float(arguments[1])
	if loadUnit == "Hours/Day":
		hoursPerWeek = load*7
	elif loadUnit == "Hours/Week":
		hoursPerWeek = load
	elif loadUnit == "Vacation":
		hoursPerWeek = float(Global.settings[0])/(30.0/7.0)
	

	#makes start dates into integers and changes the month/day format to day/month
	saveStartDate  = arguments[2]
	for i in 3:
		startDate[i] = int(arguments[2].get_slice("/",i))
	var temp = startDate[1]
	startDate[1] = startDate[0]
	startDate[0] = temp
	
		
	saveEndDate = arguments[3]
	for i in 3:
		endDate[i] = int(arguments[3].get_slice("/",i))
	temp = endDate[1]
	endDate[1] = endDate[0]
	endDate[0] = temp
		
	self.frequency = arguments[4]
	self.endYear = arguments[5]
	self.category = arguments[6]
	self.details = arguments[7]
	
	
	frequencyPeriod = float(frequency.get_slice("/",0))
	frequencyUnit = frequency.get_slice("/",1)
	startYear = startDate[2]
	taskDuration =  DateManager.getAbsoluteDay(endDate) -DateManager.getAbsoluteDay(startDate) 
	
	#print("inital task duraction")
	#print(taskDuration)
	#print(startDate)
	#print(endDate)
	
	taskDuration+= 365*(endDate[2]-startDate[2])
	
	if frequencyUnit == "Singular":
		endYear = startYear
	
	elif str(endYear) == "":
		endYear = 99999999
	endYear = int(endYear)
	
	#create start dates 
	#"X per Year"
	#"X Per Month"
	#"X Per Week"
	#"Singular"
	
	if frequencyUnit == "Singular":
		
		
		addDatesToList(startDate,endDate,false)
		endYear = int(endDate[2])
		
	
	elif frequencyUnit == "X per Year" and floor(12/frequencyPeriod) == ceil(12/frequencyPeriod):
		
		var everyMonth = 12/frequencyPeriod
	
		for i in frequencyPeriod:
			var nextDate = startDate.duplicate()
			nextDate[1] += i*everyMonth 
			#nextDate[1] +=1
			if nextDate[1] >12:
				break
			nextDate[0] = min(startDate[0], DateManager.daysInMonth[nextDate[1]-1]) 
			
			var nextDateEnd = DateManager.getFutureDate(nextDate, taskDuration)
			nextDateEnd[2]+= nextDate[2]
			
			if nextDateEnd[2]== nextDate[2]:
				startYearStartDates.append(nextDate)
				startYearEndDates.append(nextDateEnd)
				middleYearStartDates.append(nextDate)
				middleYearEndDates.append(nextDateEnd)
			else:
				addDatesToList(nextDate,nextDateEnd,true)
		
			#always append to startyears unless it crosses over 
			#always append to middle years 
			#only append to end year if it crosses over 
			
			

			
	else:
		var endDay = 365 
		var unit 
		if frequencyUnit == "X per Year": 
			unit = 365
		elif frequencyUnit == "X Per Month": 
			unit = 30
		elif frequencyUnit == "X Per Week": 
			unit = 7
		elif frequencyUnit == "X per Period": 
			print("we are time per period")
			#unit equalts the span of the task 
			#DateManager.getAbsoluteDay(startDate)-DateManager.getAbsoluteDay(endDate) but hav eto adjust for yeAR
			unit =(  DateManager.getAbsoluteDay(endDate) -DateManager.getAbsoluteDay(startDate) ) +(365 * (endDate[2]-startDate[2]))
			endDay = taskDuration
			taskDuration =1 
			# unit is time period so eg 2 months or 60 days 
			#frequency would then be 8 times during those 60 days 
			#pass
			
			
		var daysBetwweenTask = unit/frequencyPeriod
		print("days beteween task")
		print(daysBetwweenTask)
		print(endDay)
		
	
		for i in floor(endDay/daysBetwweenTask):
			var nextDate = startDate 
			nextDate = DateManager.getFutureDate(nextDate, round(daysBetwweenTask*i))
			#stops from going into next year 
			if nextDate[2] >0:
				if not frequencyUnit == "X per Period":
					break
			
			var nextDateEnd = DateManager.getFutureDate(nextDate, taskDuration)
			nextDateEnd[2]+= nextDate[2]

			
			if (not frequencyUnit == "X per Period" and nextDateEnd[2]== nextDate[2]) or ( frequencyUnit == "X per Period" and  nextDateEnd[2] == 0):
				startYearStartDates.append(nextDate)
				startYearEndDates.append(nextDateEnd)
				middleYearStartDates.append(nextDate)
				middleYearEndDates.append(nextDateEnd)
			else:
				print("saving differenly than mnormal")
				print(nextDate)
				print(nextDateEnd)
				addDatesToList(nextDate,nextDateEnd,true)
		
	#create hours per month 
	#for m in DateManager.months.size():
	
	hoursEachMonthStartYear = getHoursEachMonth(startYearStartDates,startYearEndDates)
	hoursEachMonthMiddleYear = getHoursEachMonth(middleYearStartDates,middleYearEndDates)
	hoursEachMonthEndYear = getHoursEachMonth(endYearStartDates,endYearEndDates)
	
	
	print("this is task "+taskName)
	print("first year start and end dates")
	print(startYearStartDates)
	print(startYearEndDates)
	print("middle year start and end dates")
	print(middleYearStartDates)
	print(middleYearEndDates)
	print("end year start and end dates")
	print(endYearStartDates)
	print(endYearEndDates)
	
	print("middle year hours")
	print(hoursEachMonthStartYear)
	
	
	
	
	

	
	
func getHoursEachMonth(startDates,endDates):
	var hoursEachMonth =[0,0,0,0,0,0,0,0,0,0,0,0]
	for i in startDates.size():
		var startMonth = startDates[i][1]
		if startMonth != endDates[i][1]:
			var days = 1+ DateManager.daysInMonth[startMonth-1] - startDates[i][0]
			
			var weeks = days/7.0
			
			if not frequencyUnit == "X per Period": 
				hoursEachMonth[startMonth-1] += weeks*hoursPerWeek
			else:
				hoursEachMonth[startMonth-1] += load
			
			
			var month = (startMonth+1)
			while month!= endDates[i][1]:
				if not frequencyUnit == "X per Period": 
					hoursEachMonth[month-1] += weeks*hoursPerWeek
				else:
					hoursEachMonth[month-1] += load
				month +=1 
			days = endDates[i][0]
			weeks = days/7.0
			if not frequencyUnit == "X per Period": 
				hoursEachMonth[month-1] += weeks*hoursPerWeek
			else:
				hoursEachMonth[month-1] += load
			#hoursEachMonth[month-1] += weeks*hoursPerWeek
		else:
			var days = 1 + endDates[i][0]-startDates[i][0]
			var weeks = days/7.0
			if not frequencyUnit == "X per Period": 
				print("weeks: "+str(weeks))
				print("hoursperweek: "+str(hoursPerWeek))
				hoursEachMonth[startMonth-1] += weeks*hoursPerWeek
			else:
				hoursEachMonth[startMonth-1] += load
			#hoursEachMonth[startMonth-1] += weeks*hoursPerWeek
	return(hoursEachMonth)
	
	
func addDatesToList(_startDate,_endDate,repeating):
		
		if not (frequencyUnit == "X per Period"):
			startYearStartDates.append(_startDate)
		#if it crosses yeaers than make the startyear only go to dec 31st of that year 
		if _endDate[2] > _startDate[2]:
			startYearEndDates.append([31,12,_startDate[2]]) 
			if _endDate[2] > _startDate[2]+1:
				#add the middle year dates in 
				middleYearStartDates.append([1,1,_startDate[2]+1])
				middleYearEndDates.append([31,12,_startDate[2]+1])
			elif repeating:
				middleYearStartDates.append([1,1,_endDate[2]])
				middleYearStartDates.append(_startDate)
				middleYearEndDates.append(_endDate)
				middleYearEndDates.append([31,12,_startDate[2]]) 
				
			endYearStartDates.append([1,1,_endDate[2]])
			endYearEndDates.append(_endDate)
		
		else:
			if not (frequencyUnit == "X per Period"):
				startYearEndDates.append(_endDate)
			else:
				middleYearStartDates.append(_startDate)
				middleYearEndDates.append(_endDate)
				endYearStartDates.append(_startDate)
				endYearEndDates.append(_endDate)
		#startDates.append(startDate)
		#endDates.append(endDate)
		
		
