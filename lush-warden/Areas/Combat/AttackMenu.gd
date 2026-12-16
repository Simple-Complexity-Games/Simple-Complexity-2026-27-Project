extends Control

@onready var Fast_Attack_Button = %FastAttackButton
@onready var Medium_Attack_Button = %MediumAttackButton
@onready var Slow_Attack_Button = %SlowAttackButton

@onready var Main_Commands: VBoxContainer = %MainCommands

signal Attack_Selected(command: Resource)

const Command_Button = preload("res://Areas/Combat/CommandButton.tscn")

const Fast_Attack = preload("res://Areas/Combat/FastAttack.tres")
const Medium_Attack = preload("res://Areas/Combat/MediumAttack.tres")
const Slow_Attack = preload("res://Areas/Combat/SlowAttack.tres")

func _ready() -> void:
	
	add_to_group("AttackMenu")
	
	_set_latest_signals()
	
	Fast_Attack_Button.pressed.connect(_on_attack_pressed.bind(Fast_Attack))
	Medium_Attack_Button.pressed.connect(_on_attack_pressed.bind(Medium_Attack))
	Slow_Attack_Button.pressed.connect(_on_attack_pressed.bind(Slow_Attack))
	
	Main_Commands.grab_focus()
	
func _set_latest_signals():
	
	await get_tree().current_scene.ready
	
	for Character: TurnBasedAgent in get_tree().get_nodes_in_group("TargetNodes"):
		Character.Turn_Started.connect(_on_player_turn.bind(Character))
		Character.Attack_Cancelled.connect(_on_player_turn.bind(null))
		Character.Selection_Finished.connect(_player_turn_over.bind(Character))
	
func _on_player_turn(character: TurnBasedAgent) -> void:
	
	print("menu understands that player's turn has started")
	
	if character in get_tree().get_nodes_in_group("Player"):
		_set_attack_options(character)
		show()

func _player_turn_over(character: TurnBasedAgent):
	
	print("hidden")
	
	if character in get_tree().get_nodes_in_group("Player"):
		hide()

func _on_attack_pressed(command: Resource):
	
	Attack_Selected.emit(command)
	print(command.name)
	
func _set_attack_options(character: TurnBasedAgent):
	
	print("setting attack options")
	
	if character.FastAttack:
		Fast_Attack_Button.pressed.connect(_on_attack_pressed.bind(character.FastAttack))
	elif character.MediumAttack:
		Medium_Attack_Button.pressed.connect(_on_attack_pressed.bind(character.MediumAttack))
	elif character.SlowAttack:
		Slow_Attack_Button.pressed.connect(_on_attack_pressed.bind(character.SlowAttack))
	else:
		hide()
	
