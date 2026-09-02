if (GetLocale() ~= "ruRU") then return end
local myName, me = ...
local L = me.L

L["ActionButtonUseKeyDown"] = "Use \n\n|cffFF3F40/console ActionButtonUseKeyDown 0|r\n\n in chat to make portable work."

L[myName] = "|cffd6266cPortable|cff808080: |r"

--Portal/Teleport Names
L["Dalaran - Broken Isles"] = "Даларан - Расколотые острова"
L["Dalaran - Northrend"] = "Даларан - Нордскол"
L["Darnassus"] = "Дарнас"
L["Dazaralor"] = "Дазар`алор"
L["Exodar"] = "Экзодар"
L["Boralus"] = "Боралус"
L["Hall of the Guardian"] = "Оплот Хранителя"
L["Hearthstone"] = "Камень возвращения"
L["Ironforge"] = "Стальгорн"
L["Orgrimmar"] = "Оргриммар"
L["Oribos"] = "Орибос"
L["Shattrath"] = "Шаттрат"
L["Silvermoon City"] = "Луносвет"
L["Old Silvermoon City"] = "Old Silvermoon City"
L["Stonard"] = "Каменор"
L["Stormshield"] = "Преграда Ветров"
L["Stormwind"] = "Штормград"
L["Theramore"] = "Терамор"
L["Thunder Bluff"] = "Громовой Утес"
L["Tol Barad"] = "Тол Барад"
L["Undercity"] = "Подгород"
L["Vale of Eternal Blossoms"] = "Вечноцветущий дол"
L["Warspear"] = "Копье войны"
L["Valdrakken"] = "Valdrakken"
L["Dornogal"] = "Dornogal"
L["Old Dalaran"] = "Old Dalaran"
L["Broken Isles"] = "Расколотые острова"
L["Hall of Guardian"] = "Оплот Хранителя"

--Minimap Button
L["Left-Click to Toggle Main Frame.\nRight-Click for Options."] = "Left-Click to Toggle Main Frame.\nRight-Click for Options."
L["Show Minimap Icon (Mage only)"] = "Показать значок на мини-карте (только для магов)"
L["Shows the Portable minimap icon. Only visible for Mages."] = "Показывает значок Portable на мини-карте. Видно только магам."

LeftMouse = "Left-click to open |cff69CCF0Portable|r"
RightMouse = "Right click to move the |cff69CCF0Button|r"

--Commands
L["Version |cffffff00%s |cff00ff00Loaded|r.  Use |cffffff00%s|r to Toggle UI |cffa0a0a0(or use a Key Binding)|r, |cffffff00%s %s|r for Command List."] = "Version |cffffff00%s |cff00ff00Geladen|r.  Nutze |cffffff00%s|r um die Benutzeroberfläche umzuschalten |cffa0a0a0(oder verwenden eine Macro)|r, |cffffff00%s %s|r für Befehlsliste."
L["/portable"] = "/portable"
L["help"] = "hilfe"
L["Close Portable."] = "Schließe Portable"
L["Open Portable Configuration."] = "Öffne Portable Einstellungen"
L["Manually Change the Spell Order for %s."] = "Manuelles ändern der Zauberreihenfolge für %s."
L["/use "] = "/use "
L["About"] = "Über"

--Settings Menue
L["Frame Style  |c00000000Portable"] = "Frame Style"
L["Button Icons  |c00000000Portable"] = "Button Icons"
L["Text Font  |c00000000Portable"] = "Text Font"
L["Spell Order  |c00000000Portable"] = "Spell Order"
L["Hearthstone  |c00000000Portable"] = "Hearthstone"
L["Extra Stuff  |c00000000Portable"] = "Extra Stuff"
L["Profiles  |c00000000Portable"] = "Profiles"

--A
L["Always Show"] = "Показывать всегда"

--B
L["Background Artwork"] = "Текстура фона"
L["Background Artwork of the Main Frame."] = "Текстура фона основного окна"
L["Background Color"] = "Цвет фона"
L["Behaviour of the Button Name Text."] = "Тип отображения текста на иконках"
L["Border Artwork"] = "Текстура границы"
L["Border Artwork of the Simple Frame Style.\\n|cffffff00Note, only for the Simple Frame style|r."] = "Текстура границы для обычного стиля окна.\\n|cffffff00Внимание, только для обычного стиля окна|r. "
L["Border Size"] = "Ширина границы"
L["Button Icon Container Frame"] = "Окно с иконками порталов"
L["Button Text Behaviour"] = "Отображение текста"

--C
L["Color of the Name Text."] = "Цвет текста иконок"
L["Color to Tint the Background Artwork.\\n|cffffff00Note, most images require White and Full Alpha to be seen|r."] = "Цвет для заливки текстуры фона.\\n|cffffff00Внимание, для отображения большинства текстур необходимо выставить непрозрачный белый цвет|r."
L["Color to Tint the Border Artwork.\\n|cffffff00Note, only for the Simple Frame style|r."] = "Цвет для заливки текстуры границы.\\n|cffffff00Внимание, только для обычного стиля окна|r."
L["Color to Tint the Container Background.\\n|cffffff00Note, most images require White and Full Alpha to be seen|r."] = "Цвет для заливки фона окна с иконками.\\n|cffffff00Внимание, для отображения большинства текстур необходимо выставить непрозрачный белый цвет|r."
L["Container Background Color"] = "Цвета фона окна с иконками"
L["Container Padding"] = "Внешний отступ окна с иконками"

--F
L["Font Face"] = "Шрифт"
L["Font Flags"] = "Обводка текста"
L["Font Outline Options."] = "Настройка обводки текста"
L["Font Size"] = "Размер шрифта"
L["Font type for the Button Text."] = "Тип шрифта для текста кнопки"
L["Frame Style"] = "Стиль окна"

--I
L["Icon Artwork"] = "Форма иконки порталов"
L["Icon Artwork Style"] = "Тип формы иконки порталов"
L["Icon Layout"] = "Расположение иконок"
L["Icon Padding"] = "Внешний отступ иконок"
L["Icon Size"] = "Размер иконки"
L["Icon Spacing"] = "Внутренний отступ иконок"
L["Icon Style"] = "Стиль иконки"
L["Icons per Row"] = "Иконок в ряду"
L["Inset of the Border Artwork and Background Artwork.\\n|cffffff00Note, only for the Simple Frame style|r."] = "Масштаб текстур границы и фона.\\n|cffffff00Внимание, только для обычного стиля окна|r."

--L
L["Layout of Button Icons."] = "Расположение иконок порталов"

--M
L["Main Frame Style"] = "Стиль основного окна"
L["MONOCHROME"] = "МОНОХРОМ"

--N
L["Never Show"] = "Не показывать"
L["NONE"] = "ни один"
L["Number of Icon Buttons per Row.\\n|cffffff00Note, only for Simple Rows icon layout|r."] = "Количество иконок порталов в ряду.\\n|cffffff00Внимание, только для Обычного расположения иконок в ряду|r."

--O
L["On Mouse Over"] = "При наведении курсора"
L["OUTLINE"] = "Контур"

--P
L["Padding Space around the Button Icon Container Frame."] = "Внешний отступ для окна с иконками порталов."
L["Padding Space Around the Button Icons."] = "Внешний отступ для иконок порталов."

--S
L["Select the Main Frame Style."] = "Выбрать стиль основного окна"
L["Simple Frame Style Only"] = "Только для обычного стиля окна"
L["Simple Rows Icon Layout Only"] = "Только для Обычного режима расположения иконок"
L["Size of the Button Icons.\\n|cffffff00Note, this setting will change when manually resizing the main frame|r."] = "Размер иконок порталов.\\n|cffffff00Внимание, эта настройка будет изменяться при изменении размеров основного окна вручную|r."
L["Size of the Font on the Button Icons.\\n|cffffff00Note, this setting will change when manually resizing the main frame|r."] = "Размер шрифта иконок порталов.\\n|cffffff00Внимание, эта настройка будет изменяться при изменении размеров основного окна вручную|r."
L["Space between each Button Icon."] = "Расстояние между каждой иконкой"
L["Style of the Button Icon Artwork."] = "Стиль формы иконки порталов"

--T
L["Text Behaviour"] = "Отображение текста"
L["Text Color"] = "Цвет текста"
L["Text Style"] = "Стиль текста"
L["THICKOUTLINE"] = "Тонкий контур"

L["PortablePins"] = "|cffd6266cПорталы на карте|r"
L["Mage Portals"] = "Порталы мага"
L["Map Pin Size"] = "Размер значков на карте"
L["Left-Click: %s"] = "ЛКМ: %s"
L["Right-Click: %s"] = "ПКМ: %s"
L["Adjust the size of the portal icons on the World Map."] = "Изменяет размер значков порталов на карте мира."
L["Show Map Pins"] = "Показывать значки на карте"

L["Window width"] = "Ширина окна"
L["Set the preferred width of the Portable window. You can also drag the resize grip in the bottom-right corner."] = "Задаёт предпочтительную ширину окна Portable. Также можно перетащить маркер изменения размера в правом нижнем углу."
L["Drag to resize Portable"] = "Перетащите, чтобы изменить ширину Portable"
