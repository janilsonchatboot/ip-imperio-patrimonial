## ToastLayer — Camada de Notificações Toast
##
## Gerencia notificações temporárias que aparecem no canto superior direito.
## Suporta tipos: info, success, warning, error.
## Máximo de 4 toasts simultâneos com pooling de nós.

extends CanvasLayer
class_name ToastLayer

# ═══════════════════════════════════════════
# Constants
# ═══════════════════════════════════════════

## Número máximo de toasts visíveis ao mesmo tempo.
const MAX_TOASTS: int = 4
## Tempo padrão de exibição em segundos.
const DEFAULT_DURATION: float = 3.0
const TOAST_WIDTH: float = 380.0
const TOAST_MIN_HEIGHT: float = 36.0
const TOAST_VERTICAL_PADDING: float = 16.0
const TOAST_LINE_HEIGHT: float = 18.0
const TOAST_CHARS_PER_LINE: int = 34

## Cena do toast.
const ToastScene: PackedScene = preload("res://scenes/ui/layout/toast.tscn")

## Cores por tipo de toast.
const TOAST_COLORS: Dictionary = {
	"info": Color(0.298, 0.478, 0.788),     # Blue #4C7AC9
	"success": Color(0.298, 0.659, 0.478),   # Green #4CA87A
	"warning": Color(0.788, 0.659, 0.298),   # Gold #C9A84C
	"error": Color(0.788, 0.298, 0.298),     # Red #C94C4C
}

# ═══════════════════════════════════════════
# @onready
# ═══════════════════════════════════════════

@onready var _container: VBoxContainer = $ToastContainer

# ═══════════════════════════════════════════
# Private
# ═══════════════════════════════════════════

## Pool de nós toast reaproveitáveis.
var _pool: Array[Control] = []
## Fila de toasts aguardando espaço.
var _queue: Array[Dictionary] = []

# ═══════════════════════════════════════════
# Public API
# ═══════════════════════════════════════════

## Exibe um toast.
## [param data] Dicionário com:
##   - message: String (obrigatório)
##   - type: String (info|success|warning|error, padrão "info")
##   - duration: float (segundos, padrão 3.0)
func push_toast(data: Dictionary) -> void:
	var message: String = str(data.get("message", ""))
	if message.is_empty():
		return
	
	var toast_type: String = str(data.get("type", "info"))
	var duration: float = float(data.get("duration", DEFAULT_DURATION))
	
	# Se atingiu o limite, enfileira
	if _container.get_child_count() >= MAX_TOASTS:
		_queue.append({
			"message": message,
			"type": toast_type,
			"duration": duration
		})
		return
	
	_show_toast(message, toast_type, duration)

## Remove todos os toasts visíveis.
func clear_all() -> void:
	for child: Node in _container.get_children():
		if is_instance_valid(child):
			child.queue_free()
	_pool.clear()
	_queue.clear()

# ═══════════════════════════════════════════
# Private
# ═══════════════════════════════════════════

## Cria ou reutiliza um nó toast e o exibe.
func _show_toast(message: String, toast_type: String, duration: float) -> void:
	var toast: Control = _get_toast_node()
	if toast == null:
		return
	
	# Configura aparência
	var bg_color: Color = TOAST_COLORS.get(toast_type, TOAST_COLORS["info"])
	
	var panel: Panel = toast.get_node("Panel") as Panel
	if panel != null:
		panel.add_theme_color_override("panel", bg_color)
	
	var label: Label = toast.get_node("Panel/Label") as Label
	if label != null:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.clip_text = false
		label.custom_minimum_size.x = TOAST_WIDTH - 20.0
		label.text = message
	
	# Tamanho automático
	var toast_height: float = _calculate_toast_height(message)
	toast.custom_minimum_size = Vector2(TOAST_WIDTH, toast_height)
	toast.size = Vector2(TOAST_WIDTH, toast_height)
	if panel != null:
		panel.custom_minimum_size = Vector2(TOAST_WIDTH, toast_height)
	if label != null:
		label.custom_minimum_size = Vector2(TOAST_WIDTH - 20.0, toast_height - TOAST_VERTICAL_PADDING)
	
	# Adiciona ao container
	_container.add_child(toast)
	toast.modulate = Color(1.0, 1.0, 1.0, 1.0)
	
	# Animação de entrada (fade in)
	_animate_fade(toast, 0.0, 1.0, 0.2)
	
	# Timer para remoção automática
	var timer: SceneTreeTimer = get_tree().create_timer(duration)
	timer.timeout.connect(_on_toast_timeout.bind(toast))

## Cria ou reutiliza um nó de toast.
func _get_toast_node() -> Control:
	if not _pool.is_empty():
		return _pool.pop_back()
	
	var instance: Node = ToastScene.instantiate()
	if instance == null or not instance is Control:
		return null
	return instance as Control

func _calculate_toast_height(message: String) -> float:
	var estimated_lines: int = 0
	for raw_line: String in message.split("\n"):
		estimated_lines += maxi(1, ceili(float(raw_line.length()) / float(TOAST_CHARS_PER_LINE)))
	var text_height: float = float(estimated_lines) * TOAST_LINE_HEIGHT
	return maxf(TOAST_MIN_HEIGHT, text_height + TOAST_VERTICAL_PADDING)

## Quando um toast expira, anima saída e recicla.
func _on_toast_timeout(toast: Control) -> void:
	if not is_instance_valid(toast):
		return
	
	# Anima saída
	_animate_fade(toast, 1.0, 0.0, 0.3)
	
	# Remove após animação
	var timer: SceneTreeTimer = get_tree().create_timer(0.3)
	timer.timeout.connect(_finish_remove_toast.bind(toast))

## Finaliza a remoção do toast e recicla o nó.
func _finish_remove_toast(toast: Control) -> void:
	if not is_instance_valid(toast):
		return
	
	if toast.get_parent() != null:
		toast.get_parent().remove_child(toast)
	
	# Recicla na pool
	if _pool.size() < MAX_TOASTS:
		_pool.append(toast)
	else:
		toast.queue_free()
	
	# Processa fila
	if not _queue.is_empty():
		var next: Dictionary = _queue.pop_front()
		_show_toast(str(next.get("message", "")), str(next.get("type", "info")), float(next.get("duration", DEFAULT_DURATION)))

## Anima o fade de opacidade de um nó.
func _animate_fade(target: Control, from: float, to: float, duration: float) -> void:
	if not is_instance_valid(target):
		return
	
	var tween: Tween = create_tween()
	tween.tween_method(_set_toast_alpha.bind(target), from, to, duration)

## Define a opacidade de um toast.
func _set_toast_alpha(alpha: float, toast: Control) -> void:
	if is_instance_valid(toast):
		toast.modulate = Color(1.0, 1.0, 1.0, alpha)
