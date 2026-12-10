extends Resource
class_name RottingFrogResource

var Dead = false

#Base stats, as listed in the main planning doc
@export var Max_Health := 50
@export var Current_Health := 50
@export var Attack_Strength := 0.5

#Sets number of hits and avoidance method. 1 = block, 2 = strafe, 3 = backstep
@export var Fast_Pattern = [3]
@export var Medium_Pattern = [1, 2]
@export var Slow_Pattern = [1]

#Defines any special effects that attacks have
@export var Fast_Ability = "2TurnPoison"
@export var Slow_Ability = "5TurnPoison"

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
