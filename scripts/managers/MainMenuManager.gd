extends Menu
class_name MainMenuManager

var overworld_manager: OverWorldManager

@onready var tab_container: TabContainer = $Control/TabContainer


func _ready() -> void:
	self.hide()
	visibility_changed.connect(toggled)
	overworld_manager = self.get_tree().current_scene
	
func toggled() -> void:
	if visible:
		Input.mouse_mode = Input.MOUSE_MODE_CONFINED
		focus_current_tab_content(tab_container)
		overworld_manager.current_menu = self
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		focus_current_tab_content(tab_container, true)
		overworld_manager.current_menu = null
		
		if QuestManager.active_quest.quest_progression == 3:
			QuestManager.update_quest()

func focus_current_tab_content(tab_container: TabContainer, released: bool = false) -> void:
	var current_tab: Control = tab_container.get_current_tab_control()
	if not current_tab:
		return
	
	for child in current_tab.find_children("*", "Control", true, false):
		if child.visible and child.focus_mode != Control.FOCUS_NONE:
			if released == false:
				child.grab_focus()
			else:
				child.release_focus()
			return

func _input(event: InputEvent) -> void:
	if overworld_manager.current_menu == self:
		var tab_count: int = tab_container.get_tab_count()
		if event.is_action_pressed("switch_view_left"):
			tab_container.current_tab = (tab_container.current_tab - 1) % tab_count
			focus_current_tab_content(tab_container)
		elif event.is_action_pressed("switch_view_right"):
			tab_container.current_tab = (tab_container.current_tab + 1) % tab_count
			focus_current_tab_content(tab_container)
