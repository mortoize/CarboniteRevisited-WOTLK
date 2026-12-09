# Minimap-Buttons: Größe, Abstand und Layout

Linksklick: Karte. Rechtsklick: ElvUI-Einstellungen. Mittelklick: Guide. Die Minimap-Schaltfläche hat kein Kontextmenü. Die bisherigen Werkzeuge sind als Schaltflächen unter Werkzeuge und Schnellaktionen in den Addon-Einstellungen verfügbar.

BEWEGUNG UND POSITION
Unter /mcr buttons wählen Sie Move-Buttons. Ziehen Sie die Carbonite-Tasten im ElvUI-Move-Modus ankern und verwenden Sie dann die native Sperrtaste. Der C-Starter und das Tablett bewegen sich zusammen; die Position wird im ElvUI-Profil gespeichert. Reset-Tastenposition stellt nur die obere rechte Position wieder her; Reset-Tastenlayout stellt Größen/gaps/shape wieder her. Bewegung ist im Kampf behindert. Nahe dem linken und unteren Rand wächst die Schale zum Siebinneren hin an.

MINIMAP-BUTTONS-STELLEN
/mcr buttons öffnet direkt die Schaltflächen ElvUI Carbonite Revisited / Minimap. Sie können diese Seite auch unter /mcr auswählen. Icon-Größensteuerelemente gesammelte Tasten: 16–48 UI-Einheiten, Standard 28. Die Lücke zwischen den Icons ist der Abstand zwischen den Knopfkanten: 0–20, standardmäßig 0. Lücke unter Carbonite ist der Raum unter dem Hauptknopf: 0–32, Standard 0. Die Größe der Carbonite-Taste ist 28–64, standardmäßig 44. Es wird kein versteckter Containerrand hinzugefügt. Kompaktes Spaltenbeispiel: Icon Größe 28, beide Gap-Steuerelemente 0, Carbonite Tastengröße 44.

LAGE
Das Launcher-Layout ist standardmäßig vertikal (unten), gefolgt von der C-Taste nach unten. Horizontal (links) erstreckt sich nach links; Grid verwendet Launcher-Rasterspalten von 1 bis 6, standardmäßig 4. Der Spaltenselektor ist nur für Grid aktiv. Layouts wickeln sich in eine neue Spalte links oder eine neue Zeile unten an Bildschirmkanten ein. Sichtbare Tasten behalten ihre relative Reihenfolge bei; versteckte oder entfernte Einträge lassen keine leeren Slots. Map Pins, POIs, Nodes und Quest Marker sind keine Addon Launcher.

ANWENDUNG UND RESET
Änderungen erscheinen unmittelbar außerhalb des Kampfes ohne Nachladen. Während des Kampfes ändert sich nur der gespeicherte Profilwert; die Rahmengeometrie wird danach aktualisiert. Größen und Layout werden pro ElvUI Profil gespeichert. Reset-Tastenlayout stellt Größen, Lücken und vertikales Layout wieder her und behält gleichzeitig die Reihenfolge der Symbole, den erweiterten Zustand und die Sichtbarkeitseinstellungen bei. Legacy dockSide/column/spacing Daten werden beibehalten; die Steuerelemente auf dieser Seite regeln das neue Tray.

EXPAND UND VISIBILITÄT
Der +-Button wird erweitert und - kollabiert das Tablett. Shift-left-Klick auf Carbonite macht das gleiche. Das Tablett beginnt erweitert und erinnert sich an Ihre Wahl. Der Hauptknopf, der Umschalter und die Schalenbehälter haben keinen schwarzen Panel-Hintergrund. Verstecken Sie das Ablagefach und schalten Sie um; Die Minimap-Taste Carbonite anzeigen steuert den Hauptstarter separat. Durch das Deaktivieren des Managements werden ursprüngliche Eltern, Anker, Maßstab und Ebenen wiederhergestellt. /mcr status meldet auch konfigurierte Größen und Lücken.

AUTOMATISCHER LAUNCHERBESCHREIBUNG
Der große Carbonite-Knopf bleibt getrennt. Die Uhr bleibt unmittelbar darunter, mit normalem Profiltext und eigenen Abmessungen; sie befindet sich außerhalb des kleinen Icon-Trays und bleibt beim Einsturz sichtbar, wenn die native Uhr aktiviert ist. Tray-Bestellung ist Kalender, Karte, Mail-Indikator, Dungeon Finder-Indikator, eigene Mortoize-Addons, dann andere Launcher. Der versteckte Mail/Dungeon Finder oder andere Buttons verbrauchen keinen Speicherplatz und erhalten ihre Priorität wieder, wenn sie erneut angezeigt werden.

Eigene Addons werden durch tatsächliche Launcher/broker-Namen und die Mortoize-Familie identifiziert, nicht jedes ElvUI-Plugin. Beispiele sind GRM, GearLens, GuildDKP, Auktionen, Raid Cooldowns, Raid Fails und DeathRollMate, wenn ihre Träger sichtbar und sammelbar sind. Es wird kein zusätzliches Symbol für ein Addon ohne Launcher erstellt.

Bestehende gespeicherte Ordnung wird innerhalb jeder Gruppe beibehalten. Das späte Laden eigener Icons geht auch Dritt-Launchern voraus; Rescannen und Profiländerungen bleiben stabil. Prioritäten gelten in jedem Layout und Profil. Vertikal wächst nach unten, während Horizontal/Grid die gleiche logische Ordnung mit vorhandenen Bildschirm-Edge-Wrapping beibehalten. Größe, Lücken, Position und transparentes Host-Styling bleiben erhalten. Kampf verschiebt die Anordnung; ursprüngliche Klickaktionen und Indikatorzustände bleiben unverändert.
