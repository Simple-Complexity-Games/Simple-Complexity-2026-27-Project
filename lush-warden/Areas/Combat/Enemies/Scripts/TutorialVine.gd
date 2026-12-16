extends Resource
class_name TutorialVineResource

var Dead = false

@export var Max_Health := 40
@export var Current_Health := 40
@export var Attack_Strength := 0.5

#Sets number of hits and avoidance method. 1 = block, 2 = strafe, 3 = backstep
var Fast_Pattern = [1]
var Medium_Pattern = [2]
var Slow_Pattern = [3]

func _damage_taken(damage):
	
	print(self.name, " took ", damage, " damage!")
	var Health_Percentage = int(100 * (float(Current_Health) / float(Max_Health)))
	print(self.name, " has ", Health_Percentage, "% health remaining.")
	
	Current_Health -= damage
	if Current_Health < 0:
		Current_Health = 0
		has_died()
		
func has_died():
	Dead = true
