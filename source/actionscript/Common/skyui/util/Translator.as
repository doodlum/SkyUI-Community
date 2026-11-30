class skyui.util.Translator
{
  /* PRIVATE VARIABLES */

	private static var _translator: TextField;

	// "$KEY" -> translated text. Translating goes through a hidden TextField (assign text, read it back), which
	// is a text-layout round trip; item data setters call it several times per entry with a handful of distinct
	// keys, so with thousands of items it added up. Translations don't change while a menu is open.
	private static var _cache: Object;

	// Labels introduced after SkyUI 5.2. Keep these in sync with skyui_se_*.txt.
	private static var _fallbacks: Object = {
		english: {
			$Amber: "Amber",
			$AyleidCrystal: "Ayleid Crystal",
			$Backpack: "Back",
			$BearTrap: "Bear Trap",
			$BrokenWeapon: "Broken Weapon",
			$BugJar: "Bug Jar",
			$BuildingMaterial: "Building Material",
			$CampingSupplies: "Camping Supplies",
			$ClothingCloak: "Cloak",
			$Dragon: "Dragon",
			$DwarvenScrap: "Dwarven Scrap",
			$ElderScroll: "Elder Scroll",
			$FishingRod: "Fishing Rod",
			$HorseTack: "Horse Tack",
			$Instrument: "Instrument",
			$Madness: "Madness",
			$NetchLeather: "Netch Leather",
			$Ordinator: "Ordinator",
			$PetGear: "Pet Equipment",
			$SaveGameMissingCreationsCheck: "Missing Creation Check",
			$ScrollSpider: "Spider",
			$SoulTomato: "Soul Tomato",
			$d: "d",
			$h: "h",
			$m: "m",
			$s: "s"
		},
		chinese: {
			$Amber: "琥珀",
			$AyleidCrystal: "亞曆德水晶",
			$Backpack: "返回",
			$BearTrap: "捕熊夾",
			$BrokenWeapon: "破損武器",
			$BugJar: "蟲罐",
			$BuildingMaterial: "建材",
			$CampingSupplies: "宿營用品",
			$ClothingCloak: "鬥篷",
			$Dragon: "龍",
			$DwarvenScrap: "矮人碎片",
			$ElderScroll: "上古卷軸",
			$FishingRod: "釣魚竿",
			$HorseTack: "馬具",
			$Instrument: "樂器",
			$Madness: "瘋狂",
			$NetchLeather: "氣母皮",
			$Ordinator: "神殿守衛",
			$PetGear: "寵物裝備",
			$SaveGameMissingCreationsCheck: "檢查缺失的創作內容",
			$ScrollSpider: "蜘蛛",
			$SoulTomato: "靈魂柿"
		},
		czech: {
			$Amber: "Jantar",
			$AyleidCrystal: "Ayleidsky krystal",
			$Backpack: "Záda",
			$BearTrap: "Medvedi past",
			$BrokenWeapon: "Zlomena zbran",
			$BugJar: "Sklenice s hmyzem",
			$BuildingMaterial: "Stavebni material",
			$CampingSupplies: "Taborove vybaveni",
			$ClothingCloak: "Plast",
			$Dragon: "Drak",
			$DwarvenScrap: "Dvemersky srot",
			$ElderScroll: "Davny svitek",
			$FishingRod: "Rybářský prut",
			$HorseTack: "Konsky postroj",
			$Instrument: "Nastroj",
			$Madness: "Šílenství",
			$NetchLeather: "Netci kuze",
			$Ordinator: "Ordinátor",
			$PetGear: "Vybaveni pro zvire",
			$SaveGameMissingCreationsCheck: "Kontrola chybějících kreací",
			$ScrollSpider: "Pavouci svitek",
			$SoulTomato: "Duse-rajce"
		},
		french: {
			$Amber: "Ambre",
			$AyleidCrystal: "Cristal ayleid",
			$Backpack: "Dos",
			$BearTrap: "Piege a ours",
			$BrokenWeapon: "Arme brisee",
			$BugJar: "Bocal a insectes",
			$BuildingMaterial: "Materiaux de construction",
			$CampingSupplies: "Materiel de camping",
			$ClothingCloak: "Cape",
			$DwarvenScrap: "Ferraille dwemore",
			$ElderScroll: "Parchemin ancien",
			$FishingRod: "Canne à pêche",
			$HorseTack: "Harnachement",
			$Madness: "Folie",
			$NetchLeather: "Cuir de netch",
			$Ordinator: "Ordonnateur",
			$PetGear: "Equipement pour animaux",
			$SaveGameMissingCreationsCheck: "Vérification des créations manquantes",
			$ScrollSpider: "Parchemin araignee",
			$SoulTomato: "Tomate-ame",
			$d: "j"
		},
		german: {
			$Amber: "Bernstein",
			$AyleidCrystal: "Ayleiden-Kristall",
			$Backpack: "Rücken",
			$BearTrap: "Baerenfalle",
			$BrokenWeapon: "Zerbrochene Waffe",
			$BugJar: "Insektenglas",
			$BuildingMaterial: "Baumaterial",
			$CampingSupplies: "Campingbedarf",
			$ClothingCloak: "Umhang",
			$Dragon: "Drachen",
			$DwarvenScrap: "Dwemer-Schrott",
			$ElderScroll: "Alte Schriftrolle",
			$FishingRod: "Angelrute",
			$HorseTack: "Pferdegeschirr",
			$Madness: "Wahnsinnserz",
			$NetchLeather: "Netch-Leder",
			$PetGear: "Tierausruestung",
			$SaveGameMissingCreationsCheck: "Fehlende Kreationen überprüfen",
			$ScrollSpider: "Spinnenschriftrolle",
			$SoulTomato: "Seelentomate",
			$d: "T"
		},
		italian: {
			$Amber: "Ambra",
			$AyleidCrystal: "Cristallo ayleid",
			$Backpack: "Schiena",
			$BearTrap: "Trappola per orsi",
			$BrokenWeapon: "Arma rotta",
			$BugJar: "Barattolo di insetti",
			$BuildingMaterial: "Materiale da costruzione",
			$CampingSupplies: "Forniture da campeggio",
			$ClothingCloak: "Mantello",
			$Dragon: "Drago",
			$DwarvenScrap: "Rottami dvemer",
			$ElderScroll: "Pergamena antica",
			$FishingRod: "Canna da pesca",
			$HorseTack: "Finimenti per cavalli",
			$Instrument: "Strumento",
			$Madness: "Follia",
			$NetchLeather: "Cuoio di netch",
			$Ordinator: "Ordinatore",
			$PetGear: "Equipaggiamento per animali",
			$SaveGameMissingCreationsCheck: "Controllo creazioni mancanti",
			$ScrollSpider: "Pergamena del ragno",
			$SoulTomato: "Pomodoro dell'anima",
			$d: "g"
		},
		japanese: {
			$Amber: "琥珀",
			$AyleidCrystal: "エイリード水晶",
			$Backpack: "背中",
			$BearTrap: "熊の罩",
			$BrokenWeapon: "壊れた武器",
			$BugJar: "虫の瓶",
			$BuildingMaterial: "建材",
			$CampingSupplies: "キャンプ用品",
			$ClothingCloak: "クローク",
			$Dragon: "ドラゴン",
			$DwarvenScrap: "ドワーフのスクラップ",
			$ElderScroll: "エルダースクロール",
			$FishingRod: "釣り竿",
			$HorseTack: "馬具",
			$Instrument: "楽器",
			$Madness: "狂気の",
			$NetchLeather: "ネッチの皮",
			$Ordinator: "オーディネーター",
			$PetGear: "ペット用品",
			$SaveGameMissingCreationsCheck: "不足しているクリエーションの確認",
			$ScrollSpider: "スパイダーの巻物",
			$SoulTomato: "ソウルトマト",
			$d: "日",
			$h: "時",
			$m: "分",
			$s: "秒"
		},
		polish: {
			$Amber: "Bursztyn",
			$AyleidCrystal: "Krysztal ajleidow",
			$Backpack: "Plecy",
			$BearTrap: "Pulapka na niedzwiedzie",
			$BrokenWeapon: "Zlamana bron",
			$BugJar: "Sloik z robakiem",
			$BuildingMaterial: "Material budowlany",
			$CampingSupplies: "Sprzet biwakowy",
			$ClothingCloak: "Peleryna",
			$Dragon: "Smoczy",
			$DwarvenScrap: "Zlom dwemanski",
			$ElderScroll: "Starozytny zwoj",
			$FishingRod: "Wędka",
			$HorseTack: "Uprzaz konska",
			$Madness: "Szaleństwo",
			$NetchLeather: "Skora netcha",
			$Ordinator: "Strażnik",
			$PetGear: "Wyposazenie dla zwierzat",
			$SaveGameMissingCreationsCheck: "Sprawdzenie brakujących kreacji",
			$ScrollSpider: "Zwitek pajaka",
			$SoulTomato: "Pomidorowy klejnot"
		},
		russian: {
			$Amber: "Янтарь",
			$AyleidCrystal: "Айлейдский кристалл",
			$Backpack: "Спина",
			$BearTrap: "Медвежий капкан",
			$BrokenWeapon: "Сломанное оружие",
			$BugJar: "Банка с насекомым",
			$BuildingMaterial: "Строительный материал",
			$CampingSupplies: "Туристическое снаряжение",
			$ClothingCloak: "Плащ",
			$Dragon: "Дракон",
			$DwarvenScrap: "Двемерский лом",
			$ElderScroll: "Древний свиток",
			$FishingRod: "Удилище",
			$HorseTack: "Конская упряжь",
			$Instrument: "Инструмент",
			$Madness: "Безумие",
			$NetchLeather: "Кожа нетча",
			$Ordinator: "Ординатор",
			$PetGear: "Снаряжение питомца",
			$SaveGameMissingCreationsCheck: "Проверка отсутствующих Творений",
			$ScrollSpider: "Паучий свиток",
			$SoulTomato: "Помидор душ",
			$d: "д",
			$h: "ч",
			$m: "м",
			$s: "с"
		},
		spanish: {
			$Amber: "Ámbar",
			$AyleidCrystal: "Cristal ayleid",
			$Backpack: "Espalda",
			$BearTrap: "Trampa para osos",
			$BrokenWeapon: "Arma rota",
			$BugJar: "Tarro de insectos",
			$BuildingMaterial: "Material de construccion",
			$CampingSupplies: "Suministros de acampada",
			$ClothingCloak: "Capa",
			$Dragon: "Dragón",
			$DwarvenScrap: "Chatarra dwemer",
			$ElderScroll: "Pergamino antiguo",
			$FishingRod: "Caña de pescar",
			$HorseTack: "Arnes de caballo",
			$Instrument: "Instrumento",
			$Madness: "Locura",
			$NetchLeather: "Cuero de netch",
			$Ordinator: "Ordenado",
			$PetGear: "Equipo para mascotas",
			$SaveGameMissingCreationsCheck: "Verificación de creaciones faltantes",
			$ScrollSpider: "Pergamino de arana",
			$SoulTomato: "Tomate alma"
		}
	};
	private static var _fallbackLanguage: String;


  /* PUBLIC FUNCTIONS */

  	// Translate simple strings
	public static function translate(a_str: String)
	{
		if (a_str == "")
			return "";

		if (a_str.charAt(0) != "$")
			return a_str;

		if (skyui.util.Translator._cache == undefined)
			skyui.util.Translator._cache = {};

		var cached = skyui.util.Translator._cache[a_str];
		if (cached != undefined)
			return cached;

		if (skyui.util.Translator._translator == undefined) {
			skyui.util.Translator._translator = _root.createTextField("_translator", _root.getNextHighestDepth(), 0, 0, 1, 1);
			skyui.util.Translator._translator._visible = false;
		}

		skyui.util.Translator._translator.text = a_str;

		var result = skyui.util.Translator._translator.text;
		if (result == a_str)
			result = skyui.util.Translator.getFallback(a_str);
		skyui.util.Translator._cache[a_str] = result;
		return result;
	}

	public static function setFallbackLanguage(a_language: String)
	{
		var language = a_language.toLowerCase();
		if (skyui.util.Translator._fallbackLanguage != language) {
			skyui.util.Translator._fallbackLanguage = language;
			skyui.util.Translator._cache = {};
		}
	}

	// Use the game language when the installed translation did not resolve the key.
	public static function getFallback(a_key: String)
	{
		var tables = skyui.util.Translator._fallbacks;
		var localized = tables[skyui.util.Translator._fallbackLanguage];
		if (localized != undefined && localized[a_key] != undefined)
			return localized[a_key];

		var english = tables.english;
		return english != undefined && english[a_key] != undefined ? english[a_key] : a_key;
	}

	// Translate with support for substrings, i.e. "$My text, default value {$Default value}"
	public static function translateNested(a_str: String)
	{
		if (a_str == "")
			return "";

		// Quick test to decide if we can skip
		if (a_str.indexOf("{") == -1)
			return skyui.util.Translator.translate(a_str);

		// Collect substrings
		var subStrings: Array = [];
		var offset = 0;

		do {
			var startIndex = a_str.indexOf("{", offset);
			var endIndex = a_str.indexOf("}", offset);

			if (startIndex != -1 && endIndex != -1 && startIndex < endIndex) {
				var s = a_str.slice(startIndex + 1, endIndex);
				subStrings.push(skyui.util.Translator.translate(s));

				a_str = a_str.slice(0, startIndex + 1) + a_str.slice(endIndex);

				offset = startIndex + 2;
			} else {
				break;
			}

		} while (true);

		// Translate the base string
		a_str = skyui.util.Translator.translate(a_str);

		// Split at {} and interleave with the substrings
		var t = a_str.split("{}");
		var result = "";

		var i;
		for (i = 0; i < subStrings.length; i++)
			result += t[i] + subStrings[i];

		if (i < (t.length))
			result += t[i];

		return result;
	}
}
