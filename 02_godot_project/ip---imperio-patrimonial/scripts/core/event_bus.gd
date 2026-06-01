## EventBus — Barramento de Eventos do IP
##
## Sistema central de comunicação entre módulos.
## Usa EventCatalog como fonte única de nomes de eventos.
##
## Dependências:
##   EventCatalog (static) — validação de eventos conhecidos

extends Node

const EventCatalog := preload("res://scripts/core/event_catalog.gd")

var _listeners := {}
var _event_history: Array[Dictionary] = []
var max_history_entries: int = 200

func subscribe(event_name: String, listener: Callable) -> void:
	EventCatalog.validate(event_name)
	if not _listeners.has(event_name):
		_listeners[event_name] = []
	if not _listeners[event_name].has(listener):
		_listeners[event_name].append(listener)

func unsubscribe(event_name: String, listener: Callable) -> void:
	if _listeners.has(event_name):
		_listeners[event_name].erase(listener)

func emit(event_name: String, data = null) -> void:
	EventCatalog.validate(event_name)
	_record_event(event_name, data)
	if _listeners.has(event_name):
		var valid_listeners: Array[Callable] = []
		for listener in _listeners[event_name]:
			var listener_callable: Callable = listener as Callable
			if listener_callable == null:
				continue
			var obj: Object = listener_callable.get_object()
			if obj == null or not is_instance_valid(obj):
				continue
			listener_callable.call(data)
			valid_listeners.append(listener_callable)
		_listeners[event_name] = valid_listeners

func get_event_history() -> Array[Dictionary]:
	return _event_history.duplicate(true)

func clear_event_history() -> void:
	_event_history = []

func _record_event(event_name: String, data) -> void:
	_event_history.append({
		"name": event_name,
		"data": data,
		"sequence": _event_history.size() + 1
	})
	while _event_history.size() > max_history_entries:
		_event_history.pop_front()
