extends Node
class_name TurnBasedAgent

@export var Character_Resource: Resource
@export var Possible_Enemy_Types: Array[Resource]
@export var Target_Character_Type: Character_Type
@export var Target_Icon_Offset: Vector2 = Vector2(0, -250)

@onready var Target_Icon: TextureRect = %TargetIcon
@onready var Attack_Resource = preload("res://Areas/Combat/AttackResource.gd")
@onready var TurnBasedControllerNode = $"../../TurnBasedController"
@onready var Spawned = false
@onready var Attack_Type
@onready var Combat_Class
@onready var Progress_Percentage = get_parent().get_parent().Progress_Percentage
@onready var Base_Initiative = get_parent().Base_Initiative

@export var FastAttack: Resource
@export var MediumAttack: Resource
@export var SlowAttack: Resource

@export var Is_Active = false

var Selected_Attack: Resource
var Target: TurnBasedAgent

enum Character_Type {Enemy, Player}

signal Target_Confirmed(target: TurnBasedAgent, command: Resource)
signal Attack_Cancelled
signal Selection_Finished
signal Turn_Started

func get_global_position():
	
	return get_parent().global_position

func _selection_finished():
	
	#print(get_parent().name, "'s turn has been finished")
	
	Selection_Finished.emit()

func _ready() -> void:
	
	_set_target_icon()
	_set_late_signals()
	_set_group()
	_determine_character_type()

func _determine_character_type():
	
	_set_possible_enemy_types()
	
	if is_in_group("Player"):
		Character_Resource = PlayerCharacterResource
	elif is_in_group("Enemies"):
		Character_Resource = Possible_Enemy_Types.pick_random()
	
	_announce_name()

func _announce_name():
	
	if Character_Resource == PlayerCharacterResource:
		Combat_Class = "Player Character"
	if Character_Resource == MossyDeerResource:
		Combat_Class = "Mossy Deer"
	if Character_Resource == LargeToadResource:
		Combat_Class = "Large Toad"
	if Character_Resource == RottingFrogResource:
		Combat_Class = "Rotting Dart Frog"
	if Character_Resource == VineBirdResource:
		Combat_Class = "Vine-Wrapped Woodpecker"
	if Character_Resource == MossyElkResource:
		Combat_Class = "Mossy Elk"
	if Character_Resource == MushroomToadResource:
		Combat_Class = "Mushroom Toad"
	if Character_Resource == SporeMothResource:
		Combat_Class = "Spore Moth"

func _set_possible_enemy_types():
	pass
	
	Possible_Enemy_Types = [TutorialVineResource]
	
	if Progress_Percentage >= 20:
		Possible_Enemy_Types.erase(TutorialVineResource)
		Possible_Enemy_Types.append(MossyDeerResource)
	if Progress_Percentage >= 30:
		Possible_Enemy_Types.append(LargeToadResource)
	if Progress_Percentage >= 40:
		Possible_Enemy_Types.append(RottingFrogResource)
		Possible_Enemy_Types.append(VineBirdResource)
	if Progress_Percentage >= 50:
		Possible_Enemy_Types.append(MossyElkResource)
	if Progress_Percentage >= 60:
		Possible_Enemy_Types.erase(MossyDeerResource)
		Possible_Enemy_Types.append(SporeMothResource)
	if Progress_Percentage >= 70:
		Possible_Enemy_Types.erase(LargeToadResource)
		Possible_Enemy_Types.append(MushroomToadResource)

func _input(event: InputEvent) -> void:
	
	if not Target: 
		return
	
	var All_Enemies = get_tree().get_nodes_in_group("Enemies")
	var All_Spawned_Enemies: Array[TurnBasedAgent]
	for node in All_Enemies:
		if node.Spawned == true:
			All_Spawned_Enemies.append(node)
	
	if Target in All_Spawned_Enemies:
		_select_between_targets(event, All_Spawned_Enemies)
		
	if event.is_action_pressed("Interact") and Target.Spawned == true and get_tree().get_first_node_in_group("Player").Is_Active == true:
		_confirm_target()
	if event.is_action_pressed("Return"):
		_cancel_targeting()

func _confirm_target():
	
	Target_Confirmed.emit(Target, Selected_Attack)
	print(get_parent().name, " makes a ", Selected_Attack.name, " aimed at ", Target.get_parent().name)
	_deselect_all_targets()
	set_active(false)
	Target = null
	
	_selection_finished()

func _check_death():
	
	if Character_Resource.Dead == true:
		Spawned = false

func set_active(boolean: bool) -> void:
	
	Is_Active = boolean
	
	if Is_Active == true:
		#print(get_parent().name, " is active.")
		
		if is_in_group("Enemies"):
			_start_enemy_turn()
		elif is_in_group("Player"):
			Turn_Started.emit()

func _start_enemy_turn():
	
	if is_in_group("Enemies"):
		Target = get_tree().get_first_node_in_group("Player")
		
	_enemy_attack_selection()

func _cancel_targeting():
	
	Target = null
	_deselect_all_targets()
	Attack_Cancelled.emit()

func _enemy_attack_selection():
	
	Attack_Type = randi_range(1, 3)
	
	if Attack_Type == 1:
		Selected_Attack = FastAttack
	if Attack_Type == 2:
		Selected_Attack = MediumAttack
	if Attack_Type == 3:
		Selected_Attack = SlowAttack
	
	Target_Confirmed.emit(Target, Selected_Attack)
	
	print(Combat_Class, " (", get_parent().name, ") is targeting ", Target.get_parent().name, " with a ", Selected_Attack.name, ".")
	
	_selection_finished()

func _select_between_targets(event: InputEvent, targets: Array):
	
	var Current_Target_Index = targets.find(Target, 0)
	
	var Select_Left = event.is_action_pressed("Left")
	var Select_Right = event.is_action_pressed("Right")
	
	if not (Select_Left or Select_Right):
		return
	
	if Select_Left:
		Current_Target_Index += 1
		if Current_Target_Index > targets.size() - 1:
			Current_Target_Index = 0
	if Select_Right:
		Current_Target_Index -= 1
		if Current_Target_Index < 0:
			Current_Target_Index = targets.size() - 1
	
	_deselect_all_targets()
	Target = targets[Current_Target_Index]
	Target.set_target()
	
	#print("Now targetting: ", Target.Combat_Class, " (", Target.get_parent().name, ")")

func _deselect_all_targets():
	
	var All_Targets = get_tree().get_nodes_in_group("Enemies") + get_tree().get_nodes_in_group("Player")
	
	for target in All_Targets:
		target.Target_Icon.hide()

func _set_group():
	
	add_to_group("TurnBasedAgents")
	
	if Target_Character_Type == Character_Type.Player:
		add_to_group("Player")
	elif Target_Character_Type == Character_Type.Enemy:
		add_to_group("Enemies")

func _set_target_icon():
	
	Target_Icon.hide()
	Target_Icon.global_position = get_parent().global_position - (Target_Icon.get_global_rect().size / 2) - Target_Icon_Offset
	Target_Icon.modulate = Color(1, 0, 0)

func _set_late_signals():
	
	await get_tree().current_scene.ready
	
	var Attack_Menu = get_tree().get_first_node_in_group("AttackMenu")
	Attack_Menu.Attack_Selected.connect(_on_attack_pressed)
	TurnBasedControllerNode.Check_Death.connect(_check_death)

func _on_attack_pressed(command: Resource) -> void:
	
	if not Is_Active:
		return
		
	Selected_Attack = command
	
	if is_in_group("Player"):
		Target = get_tree().get_first_node_in_group("Enemies")
	
		
	Target.set_target()

func set_target():
	
	Target_Icon.show()
