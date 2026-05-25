extends Node3D

func _ready() -> void:
	print("IP — Império Patrimonial iniciado.")
	print("Data inicial: " + GameState.get_game_date_text())
	print("Caixa inicial do jogador: R$ %.2f" % GameState.player_cash)
