class_name DG
extends Node

static func RawText(dialogue: String) -> void:
	var timeline: DialogicTimeline = DialogicTimeline.new()
	
	# 2. Split the multiline string by line breaks and assign it to the timeline
	timeline.events = dialogue.split("\n")

	# Register the runtime timeline so Dialogic can find it (needed for $TIMELINE.visited).
	# Hashing the text gives each distinct dialogue a stable id, so visit counts work per dialogue.
	timeline.set_identifier("raw_%d" % dialogue.hash())

	# 3. Start Dialogic using the generated resource instead of a file path
	Dialogic.start(timeline)
