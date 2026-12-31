# Release Version
set(VER_MAJOR 6)
set(VER_MINOR 12)
set(VER_RELEASE_IDX 2026)
set(VER_SUFFIX "SE")

string(STRIP "${VER_MAJOR}.${VER_MINOR} ${VER_SUFFIX}" PROJECT_VERSION_STRING)

set(VERSION_METADATA_TARGETS
    "CraftingMenu.as"
    "CraftingLists.as"
    "FavoritesMenu.as"
    "WidgetLoader.as"
    "BarterMenu.as"
    "BottomBar.as"
    "ContainerMenu.as"
    "GiftMenu.as"
    "InventoryLists.as"
    "InventoryMenu.as"
    "ItemCard.as"
    "MagicMenu.as"
    "Map/MapMenu.as"
    "ConfigPanel.as"
    "SkyUISplash.as"
    "Quest_Journal.as"
    "TweenMenu.as"
)