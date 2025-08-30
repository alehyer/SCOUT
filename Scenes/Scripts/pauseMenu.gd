extends Control

var tween: Tween

func _on_resume_pressed() -> void:
    tween = create_tween()
    tween.tween_property(self, "modulate:a", 0, 0.1)
    await tween.finished
    visible = false
    get_tree().paused = false

func _on_quit_pressed() -> void:
    pass # Replace with function body.
