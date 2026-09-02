if (GetLocale() ~= "frFR") then return end
local myName, me = ...
local L = me.L

L["ActionButtonUseKeyDown"] = "Use \n\n|cffFF3F40/console ActionButtonUseKeyDown 0|r\n\n in chat to make portable work."

L[myName] = "|cffd6266cPortable|cff808080: |r"

--Portal/Teleport Names
L["Stormwind"] = "Hurlevent"
L["Ironforge"] = "Forgefer"
L["Darnassus"] = "Darnassus"
L["Exodar"] = "Exodar"
L["Theramore"] = "Theramore"
L["Shattrath"] = "Shattrath"
L["Dalaran - Northrend"] = "Dalaran - Norfendre"
L["Tol Barad"] = "Tol Barad"
L["Vale of Eternal Blossoms"] = "Val de l’Éternel printemps"
L["Stormshield"] = "Bouclier-des-Tempêtes"
L["Hearthstone"] = "Pierre de foyer"
L["Dalaran - Broken Isles"] = "Dalaran - Les Îles Brisées"
L["Orgrimmar"] = "Orgrimmar"
L["Undercity"] = "Fossoyeuse"
L["Thunder Bluff"] = "Pitons-du-Tonnerre"
L["Silvermoon City"] = "Lune d'Argent"
L["Old Silvermoon City"] = "Old Silvermoon City"
L["Stonard"] = "Pierrêche"
L["Warspear"] = "Fer-de-Lance"
L["Hall of the Guardian"] = "Hall des Guardiens"
L["Boralus"] = "Boralus"
L["Dazaralor"] = "Dazaralor"
L["Oribos"] = "Oribos"
L["Valdrakken"] = "Valdrakken"
L["Dornogal"] = "Dornogal"
L["Old Dalaran"] = "Old Dalaran"
L["Broken Isles"] = "Les Îles Brisées"
L["Hall of Guardian"] = "Hall des Guardiens"

--Minimap Button
L["Left-Click to Toggle Main Frame.\nRight-Click for Options."] = "Clic gauche pour afficher la fenêtre principale.\nClic droit pour afficher les Options."
L["Show Minimap Icon (Mage only)"] = "Afficher l’icône sur la mini-carte (Mage uniquement)"
L["Shows the Portable minimap icon. Only visible for Mages."] = "Affiche l’icône Portable sur la mini-carte. Visible uniquement pour les mages."

LeftMouse = "Left-click to open |cff69CCF0Portable|r"
RightMouse = "Right click to move the |cff69CCF0Button|r"

--Commands
L["Version |cffffff00%s |cff00ff00Loaded|r.  Use |cffffff00%s|r to Toggle UI |cffa0a0a0(or use a Key Binding)|r, |cffffff00%s %s|r for Command List."] = "Version |cffffff00%s |cff00ff00Chargée|r.  Utilisez |cffffff00%s|r pour afficher l'IU |cffa0a0a0(ou utilisez une touche de racourci)|r, |cffffff00%s %s|r pour la liste des commandes."
L["/portable"] = "/portable"
L["help"] = "Aide"
L["Close Portable."] = "Fermer Portable"
L["Open Portable Configuration."] = "Ouvrir la configuration de Portable"
L["Manually Change the Spell Order for %s."] = "Changer manuellement l'ordre du sort pour %s."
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
L["Always Show"] = "Toujours afficher"

--B
L["Background Artwork of the Main Frame."] = "Texture d'arrière-plan de la fenêtre principale."
L["Background Color"] = "Couleur d'arrière-plan"
L["Background Artwork"] = "Texture d'arrière-plan"
L["Border Artwork"] = "Texture de la bordure"
L["Border Artwork of the Simple Frame Style.\\n|cffffff00Note, only for the Simple Frame style|r."] = "Texture de la bordure de la fenêtre de style simple.\\n|cffffff00Note, uniquement pour la fenêtre de style simple|r."
L["Border Inset"] = "Encart de la bordure"
L["Behaviour of the Button Name Text."] = "Comportement du texte de nom des boutons."
L["Border Size"] = "Taille de la bordure"
L["Button Icon Container Frame"] = "Fenêtre conteneur des icônes de boutons"
L["Button Text Behaviour"] = "Comportement du texte du bouton"

--C
L["Color to Tint the Background Artwork.\\n|cffffff00Note, most images require White and Full Alpha to be seen|r."] = "Couleur pour teinter la texture d'arrière-plan.\\n|cffffff00Note, la majorité des images nécessite du blanc et un Alpha élevé pour être discernées|r."
L["Color to Tint the Container Background.\\n|cffffff00Note, most images require White and Full Alpha to be seen|r."] = "Couleur pour teinter la texture de l'arrière-plan du conteneur.\\n|cffffff00Note, la majorité des images nécessite du blanc et un Alpha élevé pour être discernées|r."
L["Container Background Color"] = "Couleur d'arrière-plan du conteneur"
L["Container Padding"] = "Marge du conteneur"
L["Center of Attention"] = "Centre d'attention"
L["Color of the Name Text."] = "Couleur du texte du nom."
L["Color to Tint the Border Artwork.\\n|cffffff00Note, only for the Simple Frame style|r."] = "Couleur pour teinter la texture de la bordure.\\n|cffffff00Note, uniquement pour le style de fenêtre simple|r."

--F
L["Frame Style"] = "Style de la fenêtre"
L["Font Flags"] = "Marqueurs de la police de caractères"
L["Font Outline Options."] = "Options de contour de la police de caractères."
L["Font Size"] = "Taille de la police de caractère"
L["Font type for the Button Text."] = "Type de police de caractère pour le texte du bouton."

--I
L["Icon Artwork"] = "Texture d'icône"
L["Icon Artwork Style"] = "Style de texture d'icône"
L["Icon Layout"] = "Disposition des icônes"
L["Icon Padding"] = "Remplissage d'icône"
L["Icon Size"] = "Taille d'icône"
L["Icon Spacing"] = "Espace des icônes"
L["Icon Style"] = "Style d'icône"
L["Icons per Row"] = "Icônes par rangée"
L["Inset of the Border Artwork and Background Artwork.\\n|cffffff00Note, only for the Simple Frame style|r."] = "Encart de la texture de la bordure et de la texture d'arrière-plan.\\n|cffffff00Note, uniquement pour le style de la fenêtre simple|r."

--L
L["Look at Me! (Left)"] = "Regardez-moi! (Gauche)"
L["Look at Me! (Right)"] = "Regardez-moi! (Droite)"
L["Layout of Button Icons."] = "Dispositions des icônes de boutons."

--M
L["Main Frame Style"] = "Style de la fenêtre principale"
L["MONOCHROME"] = "Monochrome"

--N
L["Never Show"] = "Ne jamais afficher"
L["NONE"] = "Aucun"
L["Number of Icon Buttons per Row.\\n|cffffff00Note, only for Simple Rows icon layout|r."] = "Nombre d'icônes de boutons par rangée.\\n|cffffff00Note, uniquement pour le style de la fenêtre simple|r."

--O
L["On Mouse Over"] = "Au survol de la souris"
L["OUTLINE"] = "Contour simple"

--P
L["Priority (Left)"] = "Priorité (Gauche)"
L["Priority (Right)"] = "Priorité (Droite)"
L["Padding Space around the Button Icon Container Frame."] = "Remplissage de l'espace autour de la fenêtre conteneur des icônes de boutons."
L["Padding Space Around the Button Icons."] = "Remplissage autour des icônes de boutons."

--Select
L["Select the Main Frame Style."] = "Sélectionner le style de la fenêtre principale."
L["Simple Frame Style Only"] = "Style de la fenêtre simple uniquement"
L["Simple Rows"] = "Rangées simples"
L["Simple Rows Icon Layout Only"] = "Disposition des rangées d'icônes simples uniquement"
L["Size of the Button Icons.\\n|cffffff00Note, this setting will change when manually resizing the main frame|r."] = "Taille des icônes de boutons.|cffffff00Note, ce réglage changera si vous changez manuellement la taille de la fenêtre principale|r."
L["Size of the Font on the Button Icons.\\n|cffffff00Note, this setting will change when manually resizing the main frame|r."] = "Taille de la police d'écriture des icônes de boutons.|cffffff00Note, ce réglage changera si vous changez manuellement la taille de la fenêtre principale|r."
L["Space between each Button Icon."] = "Espace entre les icônes de boutons."
L["Style of the Button Icon Artwork."] = "Style de la texture des icônes de bouton"


--T
L["Thickness of the Border Artwork.\\n|cffffff00Note, only for the Simple Frame style|r."] = "Épaisseur de la texture de la bordure.|cffffff00Note, uniquement pour le style de fenêtre simple|r."
L["THICKOUTLINE"] = "Contour épais"
L["Text Behaviour"] = "Comportement du texte"
L["Text Color"] = "Couleur du texte"
L["Text Style"] = "Style du texte"

L["PortablePins"] = "|cffd6266cPortails de carte|r"
L["Mage Portals"] = "Portails de mage"
L["Map Pin Size"] = "Taille des marqueurs"
L["Left-Click: %s"] = "Clic gauche : %s"
L["Right-Click: %s"] = "Clic droit : %s"
L["Adjust the size of the portal icons on the World Map."] = "Ajuste la taille des icônes de portails sur la carte du monde."
L["Show Map Pins"] = "Afficher les marqueurs sur la carte"

L["Window width"] = "Largeur de la fenêtre"
L["Set the preferred width of the Portable window. You can also drag the resize grip in the bottom-right corner."] = "Définit la largeur préférée de la fenêtre Portable. Vous pouvez aussi faire glisser la poignée de redimensionnement dans le coin inférieur droit."
L["Drag to resize Portable"] = "Faites glisser pour redimensionner Portable"
