if (GetLocale() ~= "deDE") then return end
local myName, me = ...
local L = me.L


L[myName] = "|cffd6266cPortable|cff808080: |r"

L["Portable"] = "Portable"
L["ActionButtonUseKeyDown"] = "Benutze \n\n|cffFF3F40/console ActionButtonUseKeyDown 0|r\n\nim chat damit Portable funktioniert."
L["|cff00ff00Left-Click|r to Toggle Main Frame.\n|cff00ff00Right-Click|r for Options.\n\nUse \n\n|cffFF3F40/console ActionButtonUseKeyDown 1|r\n\n in chat to make portable work."] = "|cff00ff00Links Klick|r zum Öffnen des Frames.\n|cff00ff00Rechts Klick|r für Optionen.\n\nBenutze \n\n|cffFF3F40/console ActionButtonUseKeyDown 1|r\n\nim chat damit Portable funktioniert."

--Portal/Teleport Names
L["Boralus"] = "Boralus"
L["Dalaran - Broken Isles"] = "Dalaran - Verheerte Inseln"
L["Dalaran - Northrend"] = "Dalaran - Nordend"
L["Darnassus"] = "Darnassus"
L["Dazaralor"] = "Dazaralor"
L["Exodar"] = "Exodar"
L["Hall of the Guardian"] = "Halle des Wächters"
L["Hearthstone"] = "Ruhestein"
L["Ironforge"] = "Eisenschmiede"
L["Orgrimmar"] = "Orgrimmar"
L["Oribos"] = "Oribos"
L["Shattrath"] = "Shattrath"
L["Silvermoon City"] = "Silbermond"
L["Old Silvermoon City"] = "Altes Silbermond"
L["Theramore"] = "Theramore"
L["Stonard"] = "Steinard"
L["Stormshield"] = "Sturmschild"
L["Stormwind"] = "Sturmwind"
L["Thunder Bluff"] = "Donnerfels"
L["Tol Barad"] = "Tol Barad"
L["Undercity"] = "Unterstadt"
L["Vale of Eternal Blossoms"] = "Tal der Ewigen Blüten"
L["Warspear"] = "Kriegsspeer"
L["Valdrakken"] = "Valdrakken"
L["Dornogal"] = "Dornogal"
L["Old Dalaran"] = "Alt Dalaran"
L["Broken Isles"] = "Verheerte Inseln"
L["Hall of Guardian"] = "Halle des Wächters"

--Minimap Button
L["Left-Click to Toggle Main Frame.\nRight-Click for Options.\n"] = "|cff00ff00Links Klick|r zum Öffnen des Frames.\n|cff00ff00Rechts Klick|r für Optionen"
L["Show Minimap Icon (Mage only)"] = "Zeige Minimap-Symbol (nur Magier)"
L["Shows the Portable minimap icon. Only visible for Mages."] = "Zeigt das Portable-Minimap-Symbol an. Nur für Magier sichtbar."

LeftMouse = "Linksklick um |cff69CCF0Portable|r zu öffnen"
RightMouse = "Rechtsklick um den |cff69CCF0Button|r zu verschieben"

--Commands
L["Version |cffffff00%s |cff00ff00Loaded|r.  Use |cffffff00%s|r to Toggle UI |cffa0a0a0(or use a Key Binding)|r, |cffffff00%s %s|r for Command List."] = "Version |cffffff00%s |cff00ff00Geladen|r.  Nutze |cffffff00%s|r um die Benutzeroberfläche umzuschalten |cffa0a0a0(oder verwenden eine Macro)|r, |cffffff00%s %s|r für Befehlsliste."
L["/portable"] = "/portable"
L["help"] = "hilfe"
L["Close Portable."] = "Schließe Portable"
L["Open Portable Configuration."] = "Öffne Portable Einstellungen"
L["Manually Change the Spell Order for %s."] = "Manuelles ändern der Zauberreihenfolge für %s."
L["/use "] = "/use "
L["About"] = "Über"

L["Frame Style  |c00000000Portable"] = "Frame Style"
L["Button Icons  |c00000000Portable"] = "Button Icons"
L["Text Font  |c00000000Portable"] = "Text Font"
L["Spell Order  |c00000000Portable"] = "Spell Order"
L["Hearthstone  |c00000000Portable"] = "Hearthstone"
L["Extra Stuff  |c00000000Portable"] = "Extra Stuff"
L["Profiles  |c00000000Portable"] = "Profiles"

--A
L["Always Show"] = "Immer zeigen"
L["Apply"] = "Übernehmen"

--B
L["Background Artwork"] = "Hintergrundgrafik"
L["Background Artwork of the Main Frame."] = "Hintergrundgrafik des Hauptrahmens."
L["Background Color"] = "Hintergrundfarbe"
L["Behaviour of the Button Name Text."] = "Verhalten des Tasten namen textes."
L["Border Artwork"] = "Grenzgrafik"
L["Border Artwork of the Simple Frame Style.\\n|cffffff00Note, only for the Simple Frame style|r."] = "Rahmengrafik des einfachen Rahmenstils.\\n|cffffff00Beachte, nur für den Simple Frame-Stil|r."
L["Border Size"] = "Randgröße"
L["Button Icon Container Frame"] = "Schaltflächensymbol Containerrahmen"
L["Button Text Behaviour"] = "Tastentextverhalten"

--C
L["Color of the Name Text."] = "Farbe des Namenstextes."
L["Color to Tint the Background Artwork.\\n|cffffff00Note, most images require White and Full Alpha to be seen|r."] = "Farbe, um die Hintergrundgrafik zu färben.\\n|cffffff00Beachte, dass für die meisten Bilder Weiß und Voll Alpha zu sehen sind|r."
L["Color to Tint the Border Artwork.\\n|cffffff00Note, only for the Simple Frame style|r."] = "Farbe, um die Rahmengrafik einzufärben. \\n|cffffff00Note, nur für den einfachen Rahmenstil|r."
L["Color to Tint the Container Background.\\n|cffffff00Note, most images require White and Full Alpha to be seen|r."] = "Farbe, um den Behälterhintergrund zu tönen.\\n|cffffff00Beachte, dass für die meisten Bilder Weiß und Voll Alpha zu sehen sind|r."
L["Container Background Color"] = "Hintergrundfarbe des Containers"
L["Container Padding"] = "Containerauflage"
L["Cancel"] = "Abbrechen"

--F
L["Font Face"] = "Schriftart"
L["Font Flags"] = "Schriftarten"
L["Font Outline Options."] = "Schriftart Umrissoptionen."
L["Font Size"] = "Schriftgröße"
L["Font type for the Button Text."] = "Schriftart für den Button Text."
L["Frame Style"] = "Rahmenart"

--I
L["Icon Artwork"] = "Icon Grafik"
L["Icon Artwork Style"] = "Symbol Grafikstil"
L["Icon Layout"] = "Icon Layout"
L["Icon Padding"] = "Icon Padding"
L["Icon Size"] = "Icon Größe"
L["Icon Spacing"] = "Symbolabstand"
L["Icon Style"] = "Icon Style"
L["Icons per Row"] = "Icons pro Zeile"
L["Inset of the Border Artwork and Background Artwork.\\n|cffffff00Note, only for the Simple Frame style|r."] = "Inset of the Border Artwork and Background Artwork.\\n|cffffff00Note, only for the Simple Frame style|r."

--L
L["Layout of Button Icons."] = "Layout der Button Icons."

--M
L["Main Frame Style"] = "Hauptrahmen"
L["MONOCHROME"] = "MONOCHROME"

--N
L["Never Show"] = "Never Show"
L["NONE"] = "NONE"
L["Number of Icon Buttons per Row.\\n|cffffff00Note, only for Simple Rows icon layout|r."] = "Number of Icon Buttons per Row.\\n|cffffff00Note, only for Simple Rows icon layout|r."

--O
L["On Mouse Over"] = "On Mouse Over"
L["OUTLINE"] = "OUTLINE"
L["Okay"] = "Ok"

--P
L["Padding Space around the Button Icon Container Frame."] = "Padding Space um den Button Icon Container Frame."
L["Padding Space Around the Button Icons."] = "Padding Space Around the Button Icons."

--S
L["Select the Main Frame Style."] = "Wähle den Hauptrahmenstil aus."
L["Simple Frame Style Only"] = "Einfacher Rahmenstil"
L["Simple Rows Icon Layout Only"] = "Nur einfaches Zeilen-Icon-Layout"
L["Size of the Button Icons.\\n|cffffff00Note, this setting will change when manually resizing the main frame|r."] = "Größe der Schaltflächensymbole. \\n|cffffff00Note, diese Einstellung ändert sich, wenn die Größe des Hauptrahmens|r. manuell geändert wird."
L["Size of the Font on the Button Icons.\\n|cffffff00Note, this setting will change when manually resizing the main frame|r."] = "Größe der Schriftart auf den Button Icons. \\n|cffffff00Note, Diese Einstellung ändert sich, wenn die Größe des Hauptrahmens|r manuell geändert wird."
L["Space between each Button Icon."] = "Abstand zwischen den Schaltflächensymbolen"
L["Style of the Button Icon Artwork."] = "Stil der Schaltflächensymbolgrafik"

--T
L["Text Behaviour"] = "Text Verhalten"
L["Text Color"] = "Text Farbe"
L["Text Style"] = "Text Style"
L["THICKOUTLINE"] = "THICKOUTLINE"


L["Drag and Drop a List Item to Reorder the Spells."] = "Ziehe ein Teleport per Drag-and-Drop hoch und runter, um die Zauber neu anzuordnen."

--MapPins
L["PortablePins"] = "|cffd6266cPortablePins|r"
L["Mage Portals"] = "Magier Portale"
L["Map Pin Size"] = "Map-Pin Größe"
L["Left-Click: %s"] = "Links-Klick: %s"
L["Right-Click: %s"] = "Rechts-Klick: %s"
L["Adjust the size of the portal icons on the World Map."] = "Passt die Größe der Portal-Symbole auf der Weltkarte an."
L["Show Map Pins"] = "Karten-Pins anzeigen"

-- Modern UI (22.0)
L["Mage Travel Network"] = "Magier-Reisenetzwerk"
L["SETTINGS"] = "OPTIONEN"
L["SORT"] = "SORTIEREN"
L["READY"] = "BEREIT"
L["LOCKED"] = "GESPERRT"
L["L • Teleport   R • Portal"] = "L • Teleport   R • Portal"
L["L • Portal   R • Teleport"] = "L • Portal   R • Teleport"
L["L/R • Hearthstone"] = "L/R • Ruhestein"
L["Solo mode: Left-click Teleport • Right-click Portal"] = "Solo: Linksklick Teleport • Rechtsklick Portal"
L["Group mode: Left-click Portal • Right-click Teleport"] = "Gruppe: Linksklick Portal • Rechtsklick Teleport"
L["Left/Right Click: Hearthstone"] = "Links-/Rechtsklick: Ruhestein"
L["Hearthstone not found in your bags."] = "Ruhestein wurde nicht in deinen Taschen gefunden."
L["Unknown spell"] = "Unbekannter Zauber"
L["Appearance"] = "Darstellung"
L["Modern Interface"] = "Modernes Interface"
L["UI Scale"] = "UI-Skalierung"
L["Changes the size of the Portable window."] = "Ändert die Größe des Portable-Fensters."
L["Cards per row"] = "Kacheln pro Zeile"
L["Changes how many destinations are displayed in each row."] = "Legt fest, wie viele Ziele pro Zeile angezeigt werden."
L["Show click hints"] = "Klick-Hinweise anzeigen"
L["Shows the left/right mouse action at the bottom of each destination card."] = "Zeigt unten auf jeder Zielkachel die Aktion für linke und rechte Maustaste an."
L["Destination Order"] = "Reihenfolge der Ziele"
L["Open Spell Order"] = "Reihenfolge öffnen"
L["Drag and drop destinations to change their order."] = "Ziehe Ziele per Drag-and-drop, um ihre Reihenfolge zu ändern."
L["Learn frequently used order"] = "Häufig genutzte Ziele lernen"
L["Automatically moves frequently used destinations toward the front."] = "Verschiebt häufig verwendete Ziele automatisch weiter nach vorne."
L["Reset order"] = "Reihenfolge zurücksetzen"
L["General"] = "Allgemein"
L["Close with Escape"] = "Mit Escape schließen"
L["Allows the Portable window to be closed with the Escape key."] = "Erlaubt das Schließen des Portable-Fensters mit der Escape-Taste."
L["Spell and item icons are loaded automatically from the WoW client. No destination artwork has to be maintained manually."] = "Zauber- und Item-Symbole werden automatisch aus dem WoW-Client geladen. Zielgrafiken müssen nicht mehr manuell gepflegt werden."
L["Profiles"] = "Profile"
L["Left-Click to Toggle Main Frame."] = "Linksklick: Portable öffnen/schließen."
L["Right-Click for Options."] = "Rechtsklick: Optionen öffnen."

L["Window width"] = "Fensterbreite"
L["Set the preferred width of the Portable window. You can also drag the resize grip in the bottom-right corner."] = "Legt die bevorzugte Breite des Portable-Fensters fest. Du kannst außerdem den Größen-Griff unten rechts ziehen."
L["Drag to resize Portable"] = "Ziehen, um Portable in der Breite zu ändern"
