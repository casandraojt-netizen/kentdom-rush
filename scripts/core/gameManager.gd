extends Node

# Signal for UI updates
signal stats_changed

var gold: int = 250:
	set(val):
		gold = val
		stats_changed.emit()

var lives: int = 20:
	set(val):
		lives = val
		stats_changed.emit()

var wave_active: bool = false
var current_wave: int = 0

func _ready():
	# Global access point
	process_mode = Node.PROCESS_MODE_ALWAYS

func add_gold(amount: int):
	gold += amount

func take_damage(amount: int):
	lives -= amount
	if lives <= 0:
		print("Game Over!")
