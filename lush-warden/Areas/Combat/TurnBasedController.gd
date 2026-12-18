extends Node
class_name TurnBasedController

@onready var Attack_Menu = $"../CanvasLayer/AttackMenu"

var Possible_Characters: Array[TurnBasedAgent] = []
var Encounter_Size = 0
var Turn_Order: Array[TurnBasedAgent] = []
var Current_Character: TurnBasedAgent
var Fast_Attackers: Array[TurnBasedAgent] = []
var Medium_Attackers: Array[TurnBasedAgent] = []
var Slow_Attackers: Array[TurnBasedAgent] = []
var Attack_Order: Array[TurnBasedAgent] = []

@export var Fast_Attack_Resource: Resource
@export var Medium_Attack_Resource: Resource
@export var Slow_Attack_Resource: Resource

signal Check_Death

func _ready() -> void:
	
	Encounter_Size = randi_range(2, 4)
	
	add_to_group("TurnBasedController")
	
	_set_after_all_ready()
	
func _set_after_all_ready():
	
	await get_tree().create_timer(0.1).timeout
	
	_set_turn_order()
	_set_next_active_character()
	_set_later_signals()
	
	print("Encounter with ", (Encounter_Size - 1), " enemies has started")
	
func _set_later_signals():
	
	if not Current_Character.Selection_Finished.is_connected(_on_turn_done):
		Current_Character.Selection_Finished.connect(_on_turn_done)
		#print("connected to ", Current_Character.get_parent().name)
	
func _on_turn_done():
	
	#print("turn succesfully finished")
	
	_set_next_active_character()

func _set_turn_order():
	
	var Player = get_tree().get_nodes_in_group("Player")
	var Enemies = get_tree().get_nodes_in_group("Enemies")
	
	if Player.size() >= 1:
		for node in Player + Enemies:
			Possible_Characters.append(node)
	elif Player.size == 0:
		_player_loss()
	
	for node in Possible_Characters:
		if Turn_Order.size() < Encounter_Size:
			node.Spawned = true
			Turn_Order.append(node)

func _player_loss():
	pass

func _set_next_active_character():
	
	#print("setting next active character")
	if Current_Character:
		Current_Character.set_active(false)
		Turn_Order.pop_front()
	
	if Turn_Order.is_empty():
		Attack_Menu.hide()
		_set_turn_order()
		_set_attack_speed_groups()
		#_trigger_attacks()
		Check_Death.emit()
		await get_tree().create_timer(2).timeout
		Attack_Menu.show()
	
	Current_Character = Turn_Order[0]
	_set_later_signals()
	Current_Character.set_active(true)

func _set_attack_speed_groups():
	
	for node in Turn_Order:
		if node.Selected_Attack == Fast_Attack_Resource:
			Fast_Attackers.append(node)
		if node.Selected_Attack == Medium_Attack_Resource:
			Medium_Attackers.append(node)
		if node.Selected_Attack == Slow_Attack_Resource:
			Slow_Attackers.append(node)
	
	#print("Fast Attackers: ", Fast_Attackers)
	#print("Medium Attackers: ", Medium_Attackers)
	#print("Slow Attackers: ", Slow_Attackers)
	
	_set_attack_order()
	
	Fast_Attackers.clear()
	Medium_Attackers.clear()
	Slow_Attackers.clear()


func _set_attack_order():
	
	Fast_Attackers.sort_custom(sort_by_initiative)
	Medium_Attackers.sort_custom(sort_by_initiative)
	Slow_Attackers.sort_custom(sort_by_initiative)
	
	Attack_Order.clear()
	
	Attack_Order.append_array(Fast_Attackers)
	Attack_Order.append_array(Medium_Attackers)
	Attack_Order.append_array(Slow_Attackers)
	
	#for node in Attack_Order:
		#if node == Attack_Order[0]:
			#print("First Attacker: ", node.get_parent().name)
		#else:
			#print("Next Attacker: ", node.get_parent().name)
	
func sort_by_initiative(a, b):
	
	if a.get_parent().Base_Initiative >= b.get_parent().Base_Initiative:
		return true
	else:
		return false
