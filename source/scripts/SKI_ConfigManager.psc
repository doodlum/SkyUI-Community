scriptname SKI_ConfigManager extends SKI_QuestBase hidden

; CONSTANTS ---------------------------------------------------------------------------------------

string property		JOURNAL_MENU	= "Journal Menu" autoReadonly
string property		MENU_ROOT		= "_root.ConfigPanelFader.configPanel" autoReadonly


; PRIVATE VARIABLES -------------------------------------------------------------------------------

; -- Version 1 --

; Keep the 6.11 array type and size so the registry survives a downgrade and MCM Helper can read it.
SKI_ConfigBase[]	_modConfigs
string[]			_modNames
int					_curConfigID	= 0
int					_configCount	= 0

SKI_ConfigBase		_activeConfig

; -- Version 2 --

; keep those for now
bool				_lockInit		= false
bool				_locked			= false

; -- Version 4 --

bool				_cleanupFlag	= false
int					_addCounter		= 0
int					_updateCounter	= 0

; Held while a registration changes the list. Many menus register at the same moment (each one as it starts); they
; take turns instead of being turned away (the BUSY state turned away every concurrent call, so with hundreds of menus
; most of them waited for the next SKICP_configManagerReady, round after round).
bool				_listLock		= false


; INITIALIZATION ----------------------------------------------------------------------------------

event OnInit()
	_modNames	= new string[128]
	_modConfigs	= new SKI_ConfigBase[128]

	OnGameReload()
endEvent

; @implements SKI_QuestBase
event OnGameReload()
	GoToState("")
	_listLock = false

	; Beta 1 saved a Form[] that the VM cannot load into the original typed array. Rebuild once on those saves.
	bool rebuildRegistry = !_modConfigs || !_modNames || _modNames.length != 128
	if (rebuildRegistry)
		_modNames = new string[128]
		_modConfigs = new SKI_ConfigBase[128]
		_curConfigID = 0
		_configCount = 0
	endIf

	RegisterForModEvent("SKICP_modSelected", "OnModSelect")
	RegisterForModEvent("SKICP_pageSelected", "OnPageSelect")
	RegisterForModEvent("SKICP_optionHighlighted", "OnOptionHighlight")
	RegisterForModEvent("SKICP_optionSelected", "OnOptionSelect")
	RegisterForModEvent("SKICP_optionDefaulted", "OnOptionDefault")
	RegisterForModEvent("SKICP_keymapChanged", "OnKeymapChange")
	RegisterForModEvent("SKICP_sliderSelected", "OnSliderSelect")
	RegisterForModEvent("SKICP_sliderAccepted", "OnSliderAccept")
	RegisterForModEvent("SKICP_menuSelected", "OnMenuSelect")
	RegisterForModEvent("SKICP_menuAccepted", "OnMenuAccept")
	RegisterForModEvent("SKICP_colorSelected", "OnColorSelect")
	RegisterForModEvent("SKICP_colorAccepted", "OnColorAccept")
	RegisterForModEvent("SKICP_inputSelected", "OnInputSelect")
	RegisterForModEvent("SKICP_inputAccepted", "OnInputAccept")
	RegisterForModEvent("SKICP_dialogCanceled", "OnDialogCancel")

	RegisterForMenu(JOURNAL_MENU)

	; no longer used but better safe than sorry
	_lockInit = true

	_cleanupFlag = true

	CleanUp()
	if (rebuildRegistry)
		SendModEvent("SKICP_configManagerReset")
	endIf
	SendModEvent("SKICP_configManagerReady")

	_updateCounter = 0
	RegisterForSingleUpdate(5)
endEvent


; EVENTS ------------------------------------------------------------------------------------------

event OnUpdate()

	if (_cleanupFlag)
		CleanUp()
	endIf

	if (_addCounter > 0)
		Debug.Notification("MCM: Registered " + _addCounter + " new menu(s).")
		_addCounter = 0
	endIf

	SendModEvent("SKICP_configManagerReady")

	; Menus register straight away when they can (see SKI_ConfigBase); this announcement catches the rest.
	if (_updateCounter < 6)
		_updateCounter += 1
		RegisterForSingleUpdate(5)
	else
		RegisterForSingleUpdate(30)
	endIf
endEvent

event OnMenuOpen(string a_menuName)
	UI.InvokeString(a_menuName, "_global.skyui.util.Translator.setFallbackLanguage", Utility.GetINIString("sLanguage:General"))
	GotoState("BUSY")
	_activeConfig = none
	UI.InvokeStringA(JOURNAL_MENU, MENU_ROOT + ".setModNames", _modNames);
endEvent

event OnMenuClose(string a_menuName)
	GotoState("")
	if (_activeConfig)
		_activeConfig.CloseConfig()
	endIf

	_activeConfig = none
endEvent

event OnModSelect(string a_eventName, string a_strArg, float a_numArg, Form a_sender)
	int configIndex = a_numArg as int
	if (configIndex > -1)

		; We can clean the buffers of the previous menu now
		if (_activeConfig)
			_activeConfig.CloseConfig()
		endIf

		_activeConfig = _modConfigs[configIndex]
		if (_activeConfig)
			_activeConfig.OpenConfig()
		endIf
	endIf
	UI.InvokeBool(JOURNAL_MENU, MENU_ROOT + ".unlock", true)
endEvent

event OnPageSelect(string a_eventName, string a_strArg, float a_numArg, Form a_sender)
	string page = a_strArg
	int index = a_numArg as int
	_activeConfig.SetPage(page, index)
	UI.InvokeBool(JOURNAL_MENU, MENU_ROOT + ".unlock", true)
endEvent

event OnOptionHighlight(string a_eventName, string a_strArg, float a_numArg, Form a_sender)
	int optionIndex = a_numArg as int
	_activeConfig.HighlightOption(optionIndex)
endEvent

event OnOptionSelect(string a_eventName, string a_strArg, float a_numArg, Form a_sender)
	int optionIndex = a_numArg as int
	_activeConfig.SelectOption(optionIndex)
	UI.InvokeBool(JOURNAL_MENU, MENU_ROOT + ".unlock", true)
endEvent

event OnOptionDefault(string a_eventName, string a_strArg, float a_numArg, Form a_sender)
	int optionIndex = a_numArg as int
	_activeConfig.ResetOption(optionIndex)
	UI.InvokeBool(JOURNAL_MENU, MENU_ROOT + ".unlock", true)
endEvent

event OnKeymapChange(string a_eventName, string a_strArg, float a_numArg, Form a_sender)
	int optionIndex = a_numArg as int
	int keyCode = UI.GetInt(JOURNAL_MENU, MENU_ROOT + ".selectedKeyCode")

	; First test vanilla controls
	string conflictControl = Input.GetMappedControl(keyCode)
	string conflictName = ""

	; Then test mod controls
	int i = 0
	while (conflictControl == "" && i < _modConfigs.length)
		SKI_ConfigBase config = _modConfigs[i]
		if (config != none)
			conflictControl = config.GetCustomControl(keyCode)
			if (conflictControl != "")
				conflictName = _modNames[i]
			endIf
		endIf

		i += 1
	endWhile

	_activeConfig.RemapKey(optionIndex, keyCode, conflictControl, conflictName)
	UI.InvokeBool(JOURNAL_MENU, MENU_ROOT + ".unlock", true)
endEvent

event OnSliderSelect(string a_eventName, string a_strArg, float a_numArg, Form a_sender)
	int optionIndex = a_numArg as int
	_activeConfig.RequestSliderDialogData(optionIndex)
endEvent

event OnSliderAccept(string a_eventName, string a_strArg, float a_numArg, Form a_sender)
	float value = a_numArg
	_activeConfig.SetSliderValue(value)
	UI.InvokeBool(JOURNAL_MENU, MENU_ROOT + ".unlock", true)
endEvent

event OnMenuSelect(string a_eventName, string a_strArg, float a_numArg, Form a_sender)
	int optionIndex = a_numArg as int
	_activeConfig.RequestMenuDialogData(optionIndex)
endEvent

event OnMenuAccept(string a_eventName, string a_strArg, float a_numArg, Form a_sender)
	int value = a_numArg as int
	_activeConfig.SetMenuIndex(value)
	UI.InvokeBool(JOURNAL_MENU, MENU_ROOT + ".unlock", true)
endEvent

event OnColorSelect(string a_eventName, string a_strArg, float a_numArg, Form a_sender)
	int optionIndex = a_numArg as int
	_activeConfig.RequestColorDialogData(optionIndex)
endEvent

event OnColorAccept(string a_eventName, string a_strArg, float a_numArg, Form a_sender)
	int color = a_numArg as int
	_activeConfig.SetColorValue(color)
	UI.InvokeBool(JOURNAL_MENU, MENU_ROOT + ".unlock", true)
endEvent

event OnInputSelect(string a_eventName, string a_strArg, float a_numArg, Form a_sender)
	int optionIndex = a_numArg as int
	_activeConfig.RequestInputDialogData(optionIndex)
endEvent

event OnInputAccept(string a_eventName, string a_strArg, float a_numArg, Form a_sender)
	_activeConfig.SetInputText(a_strArg)
	UI.InvokeBool(JOURNAL_MENU, MENU_ROOT + ".unlock", true)
endEvent

event OnDialogCancel(string a_eventName, string a_strArg, float a_numArg, Form a_sender)
	UI.InvokeBool(JOURNAL_MENU, MENU_ROOT + ".unlock", true)
endEvent


; FUNCTIONS ---------------------------------------------------------------------------------------

int function GetVersion()
	return 4
endFunction

; @interface
int function RegisterMod(SKI_ConfigBase a_menu, string a_modName)
	; Not initialised yet (a menu can register from its own OnInit before this quest's OnInit on a new game): try again
	; on the next SKICP_configManagerReady.
	if (!_modConfigs)
		return -2
	endIf

	LockList()
	;Log("Registering config menu: " + a_menu + "(" + a_modName + ")")

	; Already registered? Use the VM's array search to avoid a Papyrus loop for each menu.
	int configID = _modConfigs.Find(a_menu)
	if (configID == -1)
		if (_configCount < _modConfigs.length)
			; New registration
			configID = NextID()
			if (configID != -1)
				_modConfigs[configID] = a_menu
				_modNames[configID] = a_modName
				_configCount += 1
				; Track mods added in the current cycle so we don't have to display one message per mod
				_addCounter += 1
			endIf
		endIf
	endIf

	_listLock = false
	return configID
endFunction

; Waits for another registration to finish changing the list.
function LockList()
	while (_listLock)
		Utility.WaitMenuMode(0.01)
	endWhile
	_listLock = true
endFunction

; @interface
int function UnregisterMod(SKI_ConfigBase a_menu)
	if (!_modConfigs)
		return -2
	endIf

	LockList()
	;Log("Unregistering config menu: " + a_menu)

	int i = _modConfigs.Find(a_menu)
	if (i != -1)
		_modConfigs[i] = none
		_modNames[i] = ""
		_configCount -= 1
	endIf

	_listLock = false
	return i
endFunction

; @interface
function ForceReset()
	Log("Forcing config manager reset...")
	SendModEvent("SKICP_configManagerReset")

	GotoState("BUSY")

	_modNames	= new string[128]
	_modConfigs	= new SKI_ConfigBase[128]

	_curConfigID = 0
	_configCount = 0

	GotoState("")

	SendModEvent("SKICP_configManagerReady")
endFunction

function CleanUp()
	GotoState("BUSY")

	_cleanupFlag = false

	_configCount = 0
	int i = 0
	while (i < _modConfigs.length)
		if (_modConfigs[i] == none || _modConfigs[i].GetFormID() == 0)
			_modConfigs[i] = none
			_modNames[i] = ""
		else
			_configCount += 1
		endIf

		i += 1
	endWhile

	GotoState("")
endFunction

; First free slot (native search).
int function NextID()
	_curConfigID = _modConfigs.Find(none)
	return _curConfigID
endFunction

function Log(string a_msg)
	Debug.Trace(self + ": " + a_msg)
endFunction


; STATES ---------------------------------------------------------------------------------------

state BUSY
	int function RegisterMod(SKI_ConfigBase a_menu, string a_modName)
		return -2
	endFunction

	int function UnregisterMod(SKI_ConfigBase a_menu)
		return -2
	endFunction

	function ForceReset()
	endFunction

	function CleanUp()
	endFunction
endState
