extends Resource
class_name AttackResource

@export var name: String
@export var Target_Type = Targetables
@export var Damage_Mulitplier: int

enum Targetables {Enemy, Player} 
