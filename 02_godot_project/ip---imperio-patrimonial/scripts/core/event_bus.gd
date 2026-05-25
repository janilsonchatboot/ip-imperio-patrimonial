extends Node

var _listeners := {}

func subscribe(event_name: String, listener: Callable) -> void:
    if not _listeners.has(event_name):
        _listeners[event_name] = []
    _listeners[event_name].append(listener)

func unsubscribe(event_name: String, listener: Callable) -> void:
    if _listeners.has(event_name):
        _listeners[event_name].erase(listener)

func emit(event_name: String, data = null) -> void:
    if _listeners.has(event_name):
        for l in _listeners[event_name]:
            if typeof(l) == TYPE_CALLABLE or l is Callable:
                l.call(data)
