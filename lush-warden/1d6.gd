extends Node
func _ready() -> void:
	roll_1d6()
func roll_1d6():
	print("Rolling 1d6...")
	var number = randi_range(1, 6)
	await get_tree().create_timer(1.5).timeout
	print(" ")
	print(" _____ ")
	print("|     |")
	print("|  ", number, "  |")
	print("|_____|")
	print(" ")
	print("You rolled a ", number, "!")
