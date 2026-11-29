class InventoryIconSetter implements skyui.components.list.IListProcessor
{
  /* PRIVATE VARIABLES */

    // Lookup tables built once from skyui.defines (see buildTables).
    //
    // AS2 does not inline static constants: every `case skyui.defines.Armor.EQUIP_HEAD:` is resolved through
    // _global at runtime, and a switch evaluates its cases in order until one matches. processEntry used to
    // walk several such switches per entry, which dominated list rebuild time for large inventories (#207).
    // The tables give the same results with one or two property lookups per entry.
    private static var _tables: Object;

    private var _noIconColors: Boolean;


  /* INITIALIZATION */

    public function InventoryIconSetter(a_configAppearance: Object)
    {
        this._noIconColors = a_configAppearance.icons.item.noColor;

        if (InventoryIconSetter._tables == undefined)
            InventoryIconSetter._tables = InventoryIconSetter.buildTables();
    }


  /* PUBLIC FUNCTIONS */

    // @override IListProcessor
    public function processList(a_list: BasicList)
    {
        var entryList: Array = a_list.entryList;
        var tables: Object = InventoryIconSetter._tables;
        var noIconColors: Boolean = this._noIconColors;
        var len: Number = entryList.length;

        for (var i: Number = 0; i < len; i++) {
            var entryObject: Object = entryList[i];
            InventoryIconSetter.processEntryWith(tables, entryObject);

            if (noIconColors && entryObject.iconColor != undefined)
                delete(entryObject.iconColor);
        }
    }


  /* ICON FUNCTIONS FOR OTHER MODS */

    // One-argument icon functions, called on the icon setter by other mods (Inventory Interface Information Injector
    // calls these by name, one entry at a time). Each gives an entry SkyUI's icon and color for its form type, as the
    // same-named functions did before the lookup tables.

    public function processArmorIcon(a_entryObject: Object)
    {
        InventoryIconSetter.processEntryWith(InventoryIconSetter._tables, a_entryObject);
    }

    public function processBookIcon(a_entryObject: Object)
    {
        InventoryIconSetter.processEntryWith(InventoryIconSetter._tables, a_entryObject);
    }

    public function processScrollIcon(a_entryObject: Object)
    {
        InventoryIconSetter.processEntryWith(InventoryIconSetter._tables, a_entryObject);
    }

    public function processWeaponIcon(a_entryObject: Object)
    {
        InventoryIconSetter.processEntryWith(InventoryIconSetter._tables, a_entryObject);
    }

    public function processAmmoIcon(a_entryObject: Object)
    {
        InventoryIconSetter.processEntryWith(InventoryIconSetter._tables, a_entryObject);
    }

    public function processPotionIcon(a_entryObject: Object)
    {
        InventoryIconSetter.processEntryWith(InventoryIconSetter._tables, a_entryObject);
    }

    public function processMiscIcon(a_entryObject: Object)
    {
        InventoryIconSetter.processEntryWith(InventoryIconSetter._tables, a_entryObject);
    }

    public function processSoulGemIcon(a_entryObject: Object)
    {
        InventoryIconSetter.soulGemIcon(a_entryObject);
    }

    // Color only (a scroll's resistance), keeping the entry's icon: I4 sets its own icon first.
    public function processResist(a_entryObject: Object)
    {
        var t: Object = InventoryIconSetter._tables;
        if (a_entryObject.resistance == undefined || a_entryObject.resistance == t.avNone)
            return;
        var resistColor = t.resistColor[a_entryObject.resistance];
        if (resistColor != undefined)
            a_entryObject.iconColor = resistColor;
    }


  /* PRIVATE FUNCTIONS */

    private function processEntry(a_entryObject: Object)
    {
        InventoryIconSetter.processEntryWith(InventoryIconSetter._tables, a_entryObject);

        if (this._noIconColors && a_entryObject.iconColor != undefined)
            delete(a_entryObject.iconColor);
    }

    private static function processEntryWith(t: Object, e: Object)
    {
        switch (t.formKind[e.formType]) {
            case 1: // scroll
                e.iconLabel = "default_scroll";
                if (e.subType == t.scrollSpider)
                    e.iconLabel = "scroll_spider";

                if (e.resistance != undefined && e.resistance != t.avNone) {
                    var resistColor = t.resistColor[e.resistance];
                    if (resistColor != undefined)
                        e.iconColor = resistColor;
                }
                break;

            case 2: // armor
                InventoryIconSetter.armorIcon(t, e);
                break;

            case 3: // book
                e.iconLabel = "default_book";
                var bookLabel: String = t.book[e.subType];
                if (bookLabel != undefined) {
                    e.iconLabel = bookLabel;
                    if (e.subType == t.bookElderScroll)
                        e.iconColor = 0x75664D;
                }
                break;

            case 4: // ingredient
                e.iconLabel = "default_ingredient";
                break;

            case 5: // light
                e.iconLabel = "misc_torch";
                break;

            case 6: // misc
                if (e.iconLabel == undefined) {
                    e.iconLabel = "default_misc";
                    var misc: Object = t.misc[e.subType];
                    if (misc != undefined) {
                        e.iconLabel = misc.l;
                        if (misc.c != undefined)
                            e.iconColor = misc.c;
                    }
                }

                if (e.formId >>> 24 == 0xFE && e.eslId == t.eslPetAmulet)
                    e.iconLabel = "armor_amulet";
                break;

            case 7: // weapon
                e.iconLabel = "default_weapon";
                e.iconColor = 0xA4A5BF;
                var weaponLabel: String = t.weapon[e.subType];
                if (weaponLabel != undefined)
                    e.iconLabel = weaponLabel;
                break;

            case 8: // ammo
                e.iconLabel = "weapon_arrow";
                e.iconColor = 0xA89E8C;
                if (e.subType == t.ammoBolt)
                    e.iconLabel = "weapon_bolt";
                break;

            case 9: // key
                e.iconLabel = "default_key";
                break;

            case 10: // potion
                e.iconLabel = "default_potion";
                var potion: Object = t.potion[e.subType];
                if (potion != undefined) {
                    e.iconLabel = potion.l;
                    if (potion.c != undefined)
                        e.iconColor = potion.c;
                }
                break;

            case 11: // soul gem
                InventoryIconSetter.soulGemIcon(e);
                break;
        }
    }

    private static function armorIcon(t: Object, e: Object)
    {
        e.iconLabel = "default_armor";
        e.iconColor = 0xEDDA87;

        var subType = e.subType;
        if (subType == t.equipCloak) {
            e.iconLabel = "clothing_cloak";
            return;
        }
        if (subType == t.equipBackpack) {
            e.iconLabel = "clothing_backpack";
            return;
        }

        var label: String;
        switch (t.weightKind[e.weightClass]) {
            case 1: // light
                e.iconColor = 0x6B4D16;
                label = t.lightArmor[subType];
                if (label == undefined)
                    label = t.jewelry[subType];
                break;

            case 2: // heavy
                e.iconColor = 0x6B7585;
                label = t.heavyArmor[subType];
                if (label == undefined)
                    label = t.jewelry[subType];
                break;

            case 3: // jewelry
                label = t.jewelry[subType];
                break;

            default: // clothing
                label = t.clothing[subType];
                break;
        }

        if (label != undefined)
            e.iconLabel = label;
    }

    // Soul gems are rare in a list; kept as switches.
    private static function soulGemIcon(a_entryObject: Object)
    {
        a_entryObject.iconLabel = "misc_soulgem";
        a_entryObject.iconColor = 0xE3E0FF;

        switch (a_entryObject.subType) {
            case skyui.defines.Item.SOULGEM_PETTY:
                a_entryObject.iconColor = 0xD7D4FF;
                InventoryIconSetter.processSoulGemStatusIcon(a_entryObject);
                break;

            case skyui.defines.Item.SOULGEM_LESSER:
                a_entryObject.iconColor = 0xC0BAFF;
                InventoryIconSetter.processSoulGemStatusIcon(a_entryObject);
                break;

            case skyui.defines.Item.SOULGEM_COMMON:
                a_entryObject.iconColor = 0xABA3FF;
                InventoryIconSetter.processSoulGemStatusIcon(a_entryObject);
                break;

            case skyui.defines.Item.SOULGEM_GREATER:
                a_entryObject.iconColor = 0x948BFC;
                InventoryIconSetter.processGrandSoulGemIcon(a_entryObject);
                break;

            case skyui.defines.Item.SOULGEM_GRAND:
                a_entryObject.iconColor = 0x7569FF;
                InventoryIconSetter.processGrandSoulGemIcon(a_entryObject);
                break;

            case skyui.defines.Item.SOULGEM_SOULTOMATO:
                a_entryObject.iconColor = 0xD14A38;
                InventoryIconSetter.processSoulTomatoIcon(a_entryObject);
                break;

            case skyui.defines.Item.SOULGEM_AZURA:
                a_entryObject.iconColor = 0x7569FF;
                a_entryObject.iconLabel = "soulgem_azura";
                break;
        }
    }

    private static function processSoulTomatoIcon(a_entryObject: Object)
    {
        switch (a_entryObject.status) {
            case skyui.defines.Item.SOULGEMSTATUS_EMPTY:
                a_entryObject.iconLabel = "soulgem_tomatoempty";
                break;

            case skyui.defines.Item.SOULGEMSTATUS_PARTIAL:
                a_entryObject.iconLabel = "soulgem_tomatopartial";
                break;

            case skyui.defines.Item.SOULGEMSTATUS_FULL:
                a_entryObject.iconLabel = "soulgem_tomatofull";
                break;
        }
    }

    private static function processGrandSoulGemIcon(a_entryObject: Object)
    {
        switch (a_entryObject.status) {
            case skyui.defines.Item.SOULGEMSTATUS_EMPTY:
                a_entryObject.iconLabel = "soulgem_grandempty";
                break;

            case skyui.defines.Item.SOULGEMSTATUS_FULL:
                a_entryObject.iconLabel = "soulgem_grandfull";
                break;

            case skyui.defines.Item.SOULGEMSTATUS_PARTIAL:
                a_entryObject.iconLabel = "soulgem_grandpartial";
                break;
        }
    }

    private static function processSoulGemStatusIcon(a_entryObject: Object)
    {
        switch (a_entryObject.status) {
            case skyui.defines.Item.SOULGEMSTATUS_EMPTY:
                a_entryObject.iconLabel = "soulgem_empty";
                break;

            case skyui.defines.Item.SOULGEMSTATUS_FULL:
                a_entryObject.iconLabel = "soulgem_full";
                break;

            case skyui.defines.Item.SOULGEMSTATUS_PARTIAL:
                a_entryObject.iconLabel = "soulgem_partial";
                break;
        }
    }

    // First assignment wins, matching switch semantics if two defines ever share a value.
    private static function put(a_map: Object, a_key, a_value)
    {
        if (a_key != undefined && a_map[a_key] == undefined)
            a_map[a_key] = a_value;
    }

    private static function buildTables()
    {
        var Form = skyui.defines.Form;
        var Armor = skyui.defines.Armor;
        var Weapon = skyui.defines.Weapon;
        var Item = skyui.defines.Item;
        var Actor = skyui.defines.Actor;
        var put: Function = InventoryIconSetter.put;
        var t: Object = {};

        t.formKind = {};
        put(t.formKind, Form.TYPE_SCROLLITEM, 1);
        put(t.formKind, Form.TYPE_ARMOR, 2);
        put(t.formKind, Form.TYPE_BOOK, 3);
        put(t.formKind, Form.TYPE_INGREDIENT, 4);
        put(t.formKind, Form.TYPE_LIGHT, 5);
        put(t.formKind, Form.TYPE_MISC, 6);
        put(t.formKind, Form.TYPE_WEAPON, 7);
        put(t.formKind, Form.TYPE_AMMO, 8);
        put(t.formKind, Form.TYPE_KEY, 9);
        put(t.formKind, Form.TYPE_POTION, 10);
        put(t.formKind, Form.TYPE_SOULGEM, 11);

        t.avNone = Actor.AV_NONE;
        t.resistColor = {};
        put(t.resistColor, Actor.AV_FIRERESIST, 0xC73636);
        put(t.resistColor, Actor.AV_ELECTRICRESIST, 0xFFFF00);
        put(t.resistColor, Actor.AV_FROSTRESIST, 0x1FFBFF);

        t.scrollSpider = Item.SCROLL_SPIDER;
        t.eslPetAmulet = Form.ESLID_CCVSV002PETAMULET;
        t.ammoBolt = Weapon.AMMO_BOLT;
        t.bookElderScroll = Item.BOOK_ELDERSCROLL;
        t.equipCloak = Armor.EQUIP_CLOAK;
        t.equipBackpack = Armor.EQUIP_BACKPACK;

        t.weightKind = {};
        put(t.weightKind, Armor.WEIGHT_LIGHT, 1);
        put(t.weightKind, Armor.WEIGHT_HEAVY, 2);
        put(t.weightKind, Armor.WEIGHT_JEWELRY, 3);

        t.lightArmor = InventoryIconSetter.armorTable("lightarmor_");
        t.heavyArmor = InventoryIconSetter.armorTable("armor_");
        t.clothing = InventoryIconSetter.armorTable("clothing_");
        t.jewelry = {};
        put(t.jewelry, Armor.EQUIP_AMULET, "armor_amulet");
        put(t.jewelry, Armor.EQUIP_RING, "armor_ring");
        put(t.jewelry, Armor.EQUIP_CIRCLET, "armor_circlet");

        t.book = {};
        put(t.book, Item.BOOK_RECIPE, "book_note");
        put(t.book, Item.BOOK_NOTE, "book_note");
        put(t.book, Item.BOOK_SPELLTOME, "book_tome");
        put(t.book, Item.BOOK_MAP, "book_map");
        put(t.book, Item.BOOK_ELDERSCROLL, "misc_elderscroll");

        t.weapon = {};
        put(t.weapon, Weapon.TYPE_SWORD, "weapon_sword");
        put(t.weapon, Weapon.TYPE_DAGGER, "weapon_dagger");
        put(t.weapon, Weapon.TYPE_WARAXE, "weapon_waraxe");
        put(t.weapon, Weapon.TYPE_MACE, "weapon_mace");
        put(t.weapon, Weapon.TYPE_GREATSWORD, "weapon_greatsword");
        put(t.weapon, Weapon.TYPE_BATTLEAXE, "weapon_battleaxe");
        put(t.weapon, Weapon.TYPE_WARHAMMER, "weapon_hammer");
        put(t.weapon, Weapon.TYPE_BOW, "weapon_bow");
        put(t.weapon, Weapon.TYPE_STAFF, "weapon_staff");
        put(t.weapon, Weapon.TYPE_CROSSBOW, "weapon_crossbow");
        put(t.weapon, Weapon.TYPE_PICKAXE, "weapon_pickaxe");
        put(t.weapon, Weapon.TYPE_FISHINGROD, "weapon_fishingrod");
        put(t.weapon, Weapon.TYPE_WOODAXE, "weapon_woodaxe");

        t.potion = {};
        put(t.potion, Item.POTION_DRINK, {l: "food_wine"});
        put(t.potion, Item.POTION_FOOD, {l: "default_food"});
        put(t.potion, Item.POTION_POISON, {l: "potion_poison", c: 0xAD00B3});
        put(t.potion, Item.POTION_HEALTH, {l: "potion_health", c: 0xDB2E73});
        put(t.potion, Item.POTION_HEALRATE, {l: "potion_health", c: 0xDB2E73});
        put(t.potion, Item.POTION_HEALRATEMULT, {l: "potion_health", c: 0xDB2E73});
        put(t.potion, Item.POTION_MAGICKA, {l: "potion_magic", c: 0x2E9FDB});
        put(t.potion, Item.POTION_MAGICKARATE, {l: "potion_magic", c: 0x2E9FDB});
        put(t.potion, Item.POTION_MAGICKARATEMULT, {l: "potion_magic", c: 0x2E9FDB});
        put(t.potion, Item.POTION_STAMINA, {l: "potion_stam", c: 0x51DB2E});
        put(t.potion, Item.POTION_STAMINARATE, {l: "potion_stam", c: 0x51DB2E});
        put(t.potion, Item.POTION_STAMINARATEMULT, {l: "potion_stam", c: 0x51DB2E});
        put(t.potion, Item.POTION_FIRERESIST, {l: "potion_fire", c: 0xC73636});
        put(t.potion, Item.POTION_ELECTRICRESIST, {l: "potion_shock", c: 0xEAAB00});
        put(t.potion, Item.POTION_AYLEIDCRYSTAL, {l: "soulgem_ayleidcrystalfull", c: 0x5BC4C9});
        put(t.potion, Item.POTION_FROSTRESIST, {l: "potion_frost", c: 0x1FFBFF});

        t.misc = {};
        put(t.misc, Item.MISC_ARTIFACT, {l: "misc_artifact"});
        put(t.misc, Item.MISC_GEM, {l: "misc_gem", c: 0xFFB0D1});
        put(t.misc, Item.MISC_HIDE, {l: "misc_hide", c: 0xDBB36E});
        put(t.misc, Item.MISC_REMAINS, {l: "misc_remains"});
        put(t.misc, Item.MISC_INGOT, {l: "misc_ingot", c: 0x828282});
        put(t.misc, Item.MISC_CLUTTER, {l: "misc_clutter"});
        put(t.misc, Item.MISC_FIREWOOD, {l: "misc_wood", c: 0xBF8E60});
        put(t.misc, Item.MISC_DRAGONCLAW, {l: "misc_dragonclaw"});
        put(t.misc, Item.MISC_LOCKPICK, {l: "misc_lockpick"});
        put(t.misc, Item.MISC_GOLD, {l: "misc_gold", c: 0xCCCC33});
        put(t.misc, Item.MISC_LEATHER, {l: "misc_leather", c: 0xBA8D23});
        put(t.misc, Item.MISC_NETCHLEATHER, {l: "misc_strips", c: 0x78558E});
        put(t.misc, Item.MISC_LEATHERSTRIPS, {l: "misc_strips", c: 0xBA8D23});
        put(t.misc, Item.MISC_TROLLSKULL, {l: "misc_trollskull"});
        put(t.misc, Item.MISC_CHILDRENSCLOTHES, {l: "clothing_body", c: 0xEDDA87});
        put(t.misc, Item.MISC_ORE, {l: "misc_ore", c: 0x828282});
        put(t.misc, Item.MISC_HOUSEPART, {l: "misc_housepart", c: 0xFFFFFF});
        put(t.misc, Item.MISC_BROKENWEAPON, {l: "default_weapon", c: 0xFFFFFF});
        put(t.misc, Item.MISC_AYLEIDCRYSTAL, {l: "soulgem_ayleidcrystalfull", c: 0x5BC4C9});
        put(t.misc, Item.MISC_HORSETACK, {l: "misc_horsetack"});
        put(t.misc, Item.MISC_DWARVENSCRAP, {l: "misc_dwarvenscrap", c: 0x705F32});
        put(t.misc, Item.MISC_SCROLLSPIDER, {l: "scroll_spider"});
        put(t.misc, Item.MISC_INSTRUMENT, {l: "misc_instrument", c: 0xFFFFFF});
        put(t.misc, Item.MISC_BUGJAR, {l: "misc_jar", c: 0xFFFFFF});
        put(t.misc, Item.MISC_MAP, {l: "book_map"});
        put(t.misc, Item.MISC_POTION, {l: "default_potion"});
        put(t.misc, Item.MISC_POISON, {l: "potion_poison"});
        put(t.misc, Item.MISC_SCROLL, {l: "default_scroll"});
        put(t.misc, Item.MISC_BOOK, {l: "default_book"});
        put(t.misc, Item.MISC_RING, {l: "armor_ring"});
        put(t.misc, Item.MISC_INGREDIENT, {l: "default_ingredient"});
        put(t.misc, Item.MISC_PETGEAR, {l: "clothing_backpack"});

        return t;
    }

    // Slot -> icon suffix shared by the light armor, heavy armor and clothing icon sets.
    private static function armorTable(a_prefix: String)
    {
        var Armor = skyui.defines.Armor;
        var put: Function = InventoryIconSetter.put;
        var m: Object = {};

        put(m, Armor.EQUIP_HEAD, a_prefix + "head");
        put(m, Armor.EQUIP_HAIR, a_prefix + "head");
        put(m, Armor.EQUIP_LONGHAIR, a_prefix + "head");
        put(m, Armor.EQUIP_BODY, a_prefix + "body");
        put(m, Armor.EQUIP_TAIL, a_prefix + "body");
        put(m, Armor.EQUIP_HANDS, a_prefix + "hands");
        put(m, Armor.EQUIP_FOREARMS, a_prefix + "forearms");
        put(m, Armor.EQUIP_FEET, a_prefix + "feet");
        put(m, Armor.EQUIP_CALVES, a_prefix + "calves");
        put(m, Armor.EQUIP_SHIELD, a_prefix + "shield");

        return m;
    }
}
