extends Node

var _listeners := {}
var _event_history: Array[Dictionary] = []
var max_history_entries: int = 200

func subscribe(event_name: String, listener: Callable) -> void:
	if not _listeners.has(event_name):
		_listeners[event_name] = []
	if not _listeners[event_name].has(listener):
		_listeners[event_name].append(listener)

func unsubscribe(event_name: String, listener: Callable) -> void:
	if _listeners.has(event_name):
		_listeners[event_name].erase(listener)

func emit(event_name: String, data = null) -> void:
	_record_event(event_name, data)
	if _listeners.has(event_name):
		for listener in _listeners[event_name]:
			if typeof(listener) == TYPE_CALLABLE or listener is Callable:
				listener.call(data)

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
