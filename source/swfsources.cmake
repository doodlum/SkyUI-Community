# Paths are relative to source/actionscript. Each target imports only its own classes.

set(menu_common
    Common/skyui/defines/Actor.as
    Common/skyui/defines/Armor.as
    Common/skyui/defines/Form.as
    Common/skyui/defines/Input.as
    Common/skyui/defines/Inventory.as
    Common/skyui/defines/Item.as
    Common/skyui/defines/Magic.as
    Common/skyui/defines/Material.as
    Common/skyui/defines/Weapon.as
    Common/skyui/util/Translator.as
    Common/skyui/filter/ItemTypeFilter.as
    Common/skyui/filter/NameFilter.as
    Common/skyui/filter/SortFilter.as
    Common/skyui/props/CompoundProperty.as
    Common/skyui/props/ItemFilter.as
    Common/skyui/props/PropertyDataExtender.as
    Common/skyui/props/PropertyLookup.as
)

set(item_menu
    ItemMenus/BottomBar.as
    ItemMenus/CategoryList.as
    ItemMenus/InventoryDataSetter.as
    ItemMenus/InventoryIconSetter.as
    ItemMenus/InventoryLists.as
    ItemMenus/ItemMenu.as
    ItemMenus/ItemcardDataExtender.as
)

set(list_components
    Common/skyui/components/list/BasicListEntry.as
    Common/skyui/components/list/TabularListEntry.as
    Common/skyui/components/list/ScrollingList.as
    Common/skyui/components/list/ListLayout.as
)

set(vanilla_buttons
    Vanilla/Components/CrossPlatformButtons.as
    Vanilla/Shared/ButtonChange.as
    Vanilla/Shared/GlobalFunc.as
    Vanilla/Shared/Proxy.as
)

add_swf(bartermenu
    ${menu_common}
    ItemMenus/BarterDataSetter.as
    ItemMenus/BarterMenu.as
    ${item_menu}
    Vanilla/Components/Meter.as
    Vanilla/Shared/GlobalFunc.as
)

add_swf(bookmenu
    ItemMenus/BottomBar.as
    Vanilla/BookBottomBar.as
    ${vanilla_buttons}
)

add_swf(console
    Vanilla/Console.as
    Vanilla/Shared/GlobalFunc.as
)

add_swf(containermenu
    ${menu_common}
    ${item_menu}
    ItemMenus/ContainerMenu.as
    Vanilla/Components/Meter.as
    Vanilla/Shared/GlobalFunc.as
)

add_swf(craftingmenu
    ${menu_common}
    ${list_components}
    CraftingMenu/CraftingDataSetter.as
    CraftingMenu/CraftingIconSetter.as
    CraftingMenu/CraftingListEntry.as
    CraftingMenu/CraftingLists.as
    CraftingMenu/CraftingMenu.as
    CraftingMenu/IconTabList.as
    CraftingMenu/IconTabListEntry.as
    Vanilla/Components/CrossPlatformButtons.as
    Vanilla/Shared/ButtonChange.as
    Vanilla/Shared/GlobalFunc.as
)

add_swf(creditsmenu
    ${vanilla_buttons}
    Vanilla/CreditsMenu.as
)

add_swf(dialoguemenu
    ${vanilla_buttons}
    Vanilla/DialogueCenteredList.as
    Vanilla/DialogueMenu.as
    Vanilla/Shared/BSScrollingList.as
    Vanilla/Shared/ButtonMapping.as
    Vanilla/Shared/CenteredScrollingList.as
    Vanilla/Shared/ListFilterer.as
)

add_swf(exported/skyui/widgetloader
    Common/skyui/defines/Input.as
    HUDWidgets/WidgetLoader.as
)

add_swf(exported/skyui/icons_effect_psychosteve NO_FPS_PATCH)

add_swf(exported/widgets/skyui/activeeffects
    Common/skyui/defines/Actor.as
    Common/skyui/defines/Magic.as
    HUDWidgets/skyui/widgets/WidgetBase.as
    HUDWidgets/skyui/widgets/activeeffects/ActiveEffect.as
    HUDWidgets/skyui/widgets/activeeffects/ActiveEffectsGroup.as
    HUDWidgets/skyui/widgets/activeeffects/ActiveEffectsWidget.as
    Vanilla/Shared/GlobalFunc.as
)

add_swf(fadermenu
    Vanilla/FaderMenu.as
    Vanilla/Shared/GlobalFunc.as
)

add_swf(favoritesmenu
    Common/skyui/defines/Actor.as
    Common/skyui/defines/Armor.as
    Common/skyui/defines/Form.as
    Common/skyui/defines/Input.as
    Common/skyui/defines/Item.as
    Common/skyui/defines/Weapon.as
    Common/skyui/filter/ItemTypeFilter.as
    Common/skyui/filter/SortFilter.as
    FavoritesMenu/FavoritesIconSetter.as
    FavoritesMenu/FavoritesListEntry.as
    FavoritesMenu/FavoritesMenu.as
    FavoritesMenu/FilterDataExtender.as
    FavoritesMenu/GroupButton.as
    FavoritesMenu/GroupDataExtender.as
    Vanilla/Shared/GlobalFunc.as
)

add_swf(giftmenu
    ${menu_common}
    ${item_menu}
    ItemMenus/GiftMenu.as
    Vanilla/Components/Meter.as
    Vanilla/Shared/GlobalFunc.as
)

add_swf(hudmenu
    Vanilla/AnimatedLetter.as
    Vanilla/Components/BlinkOnDemandMeter.as
    Vanilla/Components/BlinkOnDemandPenaltyMeter.as
    Vanilla/Components/BlinkOnEmptyMeter.as
    Vanilla/Components/BlinkOnEmptyPenaltyMeter.as
    ${vanilla_buttons}
    Vanilla/Components/Meter.as
    Vanilla/Components/UniformTimeMeter.as
    Vanilla/HUDMenu.as
    Vanilla/Messages.as
    Vanilla/ObjectiveText.as
    Vanilla/QuestNotification.as
    Vanilla/Shared/ButtonTextArtHolder.as
    Vanilla/Shared/PlatformChangeUser.as
    Vanilla/ShoutMeter.as
)

add_swf(inventorymenu
    ${menu_common}
    ${item_menu}
    ItemMenus/InventoryMenu.as
)

add_swf(levelupmenu
    Vanilla/LevelUpMenu.as
)

add_swf(loadingmenu
    Vanilla/Components/Meter.as
    Vanilla/LoadingMenu.as
    Vanilla/Shared/GlobalFunc.as
)

add_swf(loadwaitspinner
    Vanilla/LoadWaitSpinner.as
    Vanilla/Shared/GlobalFunc.as
)

add_swf(lockpickingmenu
    ${vanilla_buttons}
    Vanilla/Components/Meter.as
    Vanilla/LockpickingMenu.as
)

add_swf(magicmenu
    ${menu_common}
    ItemMenus/BottomBar.as
    ItemMenus/CategoryList.as
    ItemMenus/InventoryLists.as
    ItemMenus/ItemMenu.as
    ItemMenus/ItemcardDataExtender.as
    ItemMenus/MagicDataSetter.as
    ItemMenus/MagicIconSetter.as
    ItemMenus/MagicMenu.as
)

add_swf(map
    Common/skyui/defines/Input.as
    Common/skyui/filter/NameFilter.as
    Common/skyui/filter/SortFilter.as
    MapMenu/Map/LocalMap.as
    MapMenu/Map/LocationFinder.as
    MapMenu/Map/LocationListEntry.as
    MapMenu/Map/MapMarker.as
    MapMenu/Map/MapMenu.as
    MapMenu/Map/MarkerDescription.as
)

add_swf(messagebox
    Vanilla/MessageBox.as
    Vanilla/Shared/GlobalFunc.as
)

add_swf(quest_journal
    Common/skyui/defines/Input.as
    Common/skyui/util/Translator.as
    PauseMenu/InputMappingList.as
    PauseMenu/JournalBottomBar.as
    PauseMenu/JournalSaveLoadList.as
    PauseMenu/ObjectiveScrollingList.as
    PauseMenu/OptionsList.as
    PauseMenu/QuestCenteredList.as
    PauseMenu/Quest_Journal.as
    PauseMenu/QuestsPage.as
    PauseMenu/SettingsOptionItem.as
    PauseMenu/StatsList.as
    PauseMenu/StatsPage.as
    PauseMenu/SystemPage.as
    Vanilla/Components/Meter.as
    Vanilla/SaveLoadPanel.as
    Vanilla/Shared/BSScrollingList.as
    Vanilla/Shared/ButtonTextArtHolder.as
    Vanilla/Shared/CenteredScrollingList.as
    Vanilla/Shared/GlobalFunc.as
    Vanilla/Shared/ListFilterer.as
)

add_swf(racesex_menu
    ItemMenus/CategoryList.as
    ${vanilla_buttons}
    Vanilla/FilteredList.as
    Vanilla/RaceNarrowPanel.as
    Vanilla/RaceSexPanels.as
    Vanilla/RaceWidePanel.as
    Vanilla/Shared/CenteredList.as
    Vanilla/Shared/VerticalCenteredList.as
)

add_swf(sharedcomponents
    Vanilla/Components/CrossPlatformButtons.as
    Vanilla/Shared/ButtonChange.as
)

add_swf(skyui/bottombar
    Common/skyui/defines/Input.as
    Common/skyui/defines/Inventory.as
    ItemMenus/BottomBar.as
    Vanilla/Components/Meter.as
    Vanilla/Shared/GlobalFunc.as
)

add_swf(skyui/buttonart NO_FPS_PATCH)

add_swf(skyui/configpanel
    Common/skyui/util/Translator.as
    Common/skyui/defines/Input.as
    ModConfigPanel/ColorDialog.as
    ModConfigPanel/ConfigPanel.as
    ModConfigPanel/MenuDialog.as
    ModConfigPanel/MessageDialog.as
    ModConfigPanel/ModListPanel.as
    ModConfigPanel/MultiColumnScrollBar.as
    ModConfigPanel/MultiColumnScrollingList.as
    ModConfigPanel/OptionDialog.as
    ModConfigPanel/OptionsListEntry.as
    ModConfigPanel/SliderDialog.as
    ModConfigPanel/TextInputDialog.as
    Vanilla/Components/CrossPlatformButtons.as
    Vanilla/ModListEntry.as
    Vanilla/Shared/ButtonChange.as
    Vanilla/Shared/GlobalFunc.as
)

add_swf(skyui/icons_category_celtic NO_FPS_PATCH)

add_swf(skyui/icons_category_curved NO_FPS_PATCH)

add_swf(skyui/icons_category_psychosteve NO_FPS_PATCH)

add_swf(skyui/icons_category_straight NO_FPS_PATCH)

add_swf(skyui/icons_item_psychosteve NO_FPS_PATCH)

add_swf(skyui/inventorylists
    Common/skyui/defines/Input.as
    Common/skyui/filter/ItemTypeFilter.as
    Common/skyui/filter/NameFilter.as
    Common/skyui/filter/SortFilter.as
    ${list_components}
    ItemMenus/CategoryList.as
    ItemMenus/CategoryListEntry.as
    ItemMenus/InventoryListEntry.as
    ItemMenus/InventoryLists.as
    Vanilla/Components/CrossPlatformButtons.as
    Vanilla/Shared/ButtonChange.as
    Vanilla/Shared/GlobalFunc.as
)

add_swf(skyui/itemcard
    Common/skyui/defines/Input.as
    Common/skyui/defines/Inventory.as
    ItemMenus/ItemCard.as
    Vanilla/Components/CrossPlatformButtons.as
    Vanilla/Components/Meter.as
    Vanilla/Shared/BSScrollingList.as
    Vanilla/Shared/ButtonChange.as
    Vanilla/Shared/CenteredScrollingList.as
    Vanilla/Shared/GlobalFunc.as
    Vanilla/Shared/ListFilterer.as
)

add_swf(skyui/mapmarkerart NO_FPS_PATCH)

add_swf(skyui/mcm_splash)

add_swf(skyui/skyui_splash
    ModConfigPanel/ParticleEmitter.as
    ModConfigPanel/SkyUISplash.as
    ModConfigPanel/SnowEffect.as
)

add_swf(sleepwaitmenu
    ${vanilla_buttons}
    Vanilla/SleepWaitMenu.as
)

add_swf(startmenu
    Vanilla/BethesdaNetLogin.as
    Vanilla/BottomButtons.as
    Vanilla/CharacterSelectHintButtons.as
    Vanilla/MainSaveLoadList.as
    Vanilla/SaveLoadPanel.as
    Vanilla/StartMenu.as
    Vanilla/Shared/BSScrollingList.as
    Vanilla/Shared/ButtonChange.as
    Vanilla/Shared/CenteredScrollingList.as
    Vanilla/Shared/GlobalFunc.as
    Vanilla/Shared/ListFilterer.as
    Vanilla/Shared/Proxy.as
)

add_swf(statsmenu
    Vanilla/AnimatedSkillText.as
    ${vanilla_buttons}
    Vanilla/Components/Meter.as
    Vanilla/StatsMenu.as
)

add_swf(textentry
    Vanilla/Components/CrossPlatformButtons.as
    Vanilla/Shared/ButtonChange.as
    Vanilla/Shared/Proxy.as
    Vanilla/TextEntryField.as
)

add_swf(titles)

add_swf(trainingmenu
    ${vanilla_buttons}
    Vanilla/Components/Meter.as
    Vanilla/TrainingMenu.as
)

add_swf(tutorialmenu
    ${vanilla_buttons}
    Vanilla/Shared/ButtonMapping.as
    Vanilla/Shared/ButtonTextArtHolder.as
    Vanilla/TutorialMenu.as
)

add_swf(tweenmenu
    TweenMenu/TweenMenu.as
    ${vanilla_buttons}
    Vanilla/Components/Meter.as
)

add_swf(gfxfontlib DEBUG_ONLY)
