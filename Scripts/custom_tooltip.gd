extends RichTextLabel

func _make_custom_tooltip(for_text: String) -> Control:
	var label := Label.new()
	label.text = for_text
	label.add_theme_font_override("font", preload("uid://cn1y3qxdsmgsp"))
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", Color.WHITE)
	return label
