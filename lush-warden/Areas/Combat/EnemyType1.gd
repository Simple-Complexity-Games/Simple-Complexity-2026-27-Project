extends Resource
class_name EnemyType1Resource

@export var Max_Health := 80
@export var Current_Health := 80
@export var Attack_Strength := 1.0

func _damage_taken(damage):
	
	Current_Health -= damage
	if Current_Health < 0:
		Current_Health = 0
