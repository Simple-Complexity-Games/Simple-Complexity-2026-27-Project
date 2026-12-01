extends Resource
class_name EnemyType2Resource

@export var Max_Health := 1
@export var Current_Health := 1
@export var Attack_Strength := 1

func _damage_taken(damage):
	
	Current_Health -= damage
	if Current_Health < 0:
		Current_Health = 0
