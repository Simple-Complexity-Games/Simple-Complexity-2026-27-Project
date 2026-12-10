extends Resource
class_name PlayerCharacterResource

@export var Max_Health := 150
@export var Current_Health := 150
@export var Attack_Strength := 100

var Below_50 = false
var Below_25 = false
var Dead = false

signal Im_Dying
signal AAAAAAAAAAAAAAHHHH_IM_DYING_PLEASE_HELP_ME

func damage_taken(damage):
	
	print(self.name, " took ", damage, " damage!")
	var Health_Percentage = int(100 * (float(Current_Health) / float(Max_Health)))
	print(self.name, " has ", Health_Percentage, "% health remaining.")
	
	Current_Health -= damage
	if Current_Health < (Max_Health / 2) and Below_50 == false:
		Below_50 = true
		Im_Dying.emit()
	if Current_Health < (Max_Health / 4) and Below_25 == false:
		Below_25 = true
		AAAAAAAAAAAAAAHHHH_IM_DYING_PLEASE_HELP_ME.emit()
	if Current_Health < 0:
		Current_Health = 0
		has_died()
		
func has_died():
	Dead = true
