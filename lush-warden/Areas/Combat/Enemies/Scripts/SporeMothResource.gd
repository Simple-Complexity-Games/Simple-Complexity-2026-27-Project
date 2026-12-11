extends Resource
class_name SporeMothResource

var Dead = false

#Base stats, as listed in the main planning doc
@export var Max_Health := 100
@export var Current_Health := 100
@export var Attack_Strength := 0.8

#Sets number of hits and avoidance method. 1 = block, 2 = strafe, 3 = backstep
var Fast_Pattern = [3]
var Medium_Pattern = [1]
var Slow_Pattern = [2, 2, 3]

#Defines any special effects that attacks have
var Slow_Ability = "SporeCloud"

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
