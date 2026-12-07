# Karte, Minimap und bewegliche Fenster

Der integrierte Modus verwendet die vorhandene native Minimap in Carbonite, wobei der alte ElvUI-Halter versteckt und das Button-Dock von Carbonite aktiviert ist. Das Scannen der Taste kann einige Sekunden nach dem Anmelden dauern. Ändern native Minimap oder Button Besitz kann immer noch ein Neuladen erfordern; Diese Einstellungen sind getrennt von Punk-Fenster Reihe und Größenregler.

Nachdem die ersten gültigen Spielerkoordinaten eingetroffen sind, zoomt die Karte auf die aktuelle Zone, zentriert sich auf Ihren Charakter und ermöglicht es dem Spieler zu folgen. Eine Open-World-Karte verzögert diese erste Aktion. Der folgende Spieler steuert das Kartenzentrum; die automatische Skalierung kontrolliert, wie viel Fläche sichtbar ist. Wenn die Karte den falschen Bereich anzeigt, überprüfen Sie den Folgemodus, die ausgewählte Zone und das manuelle Schwenken.

Die angedockte Minimap hat eine Größenbegrenzung. Die native Überlagerung, die über der Weltkarte platziert wird, behält ihre Weltkoordinatenskala bei, so dass Gelände und Markierungen ausgerichtet bleiben.

Um das Punkfenster zu bewegen, öffnen Sie /mcr -> Punkerkennung, schalten Sie das Fenster außerhalb des Kampfes aus, ziehen Sie den Titel oder einen freien Randbereich mit der linken Maustaste und sperren Sie es erneut. Spielerreihen sind Targeting-Buttons. Das Fenstermenü bietet Skalierung. Sichtbare Reihen, Fensterbreite und Zeilenhöhe stehen direkt unter Punkerkennung zur Verfügung und erfordern kein Nachladen. Geschützte Tasten-Geometrie und Targeting-Updates warten, bis der Kampf endet.


VERBESSERTE SOZIAL: EIN BEWEGLICHER STANDALON-WINDOW
/mcr social öffnet direkt erweiterte soziale. Aktivieren Sie das erweiterte Social-Fenster Verwenden unter Social und Teilen zuerst; Ändern dieses Initialisierungsschalters erfordert immer noch ein Neuladen. Die Gruppe "Soziales Fenster" bietet auch eine Open- und eine bestätigte Reset-Fensterlayout-Aktion.

Ziehen Sie die Titelleiste, um sich zu bewegen; Verwenden Sie den unteren rechten Griff oder eine edge/corner, um die Größe zu ändern. Der normale Standard ist 740 mal 580 UI-Einheiten, mit einem Minimum von 560 mal 520 auf normalen Bildschirmen; Grenzen passen sich an kleinere UI-Canvases an. Die Bildschirmklemmung hilft, das Fenster erreichbar zu halten. Entsperren Sie das native Fenstermenü, wenn das Ziehen deaktiviert ist. Moving/resizing wird im Kampf blockiert und das angeforderte Öffnen/reparenting wird verschoben, bis der Kampf endet.

Pals/Punks Spalten folgen der Fensterbreite. Friends/Who/Guild/Chat/Raid ändert die Größe, um den verfügbaren Speicherplatz zu füllen, indem Spalten, Bildlaufansichten und sichtbare Zeilenanzahl angepasst werden, während die Schriftgröße beibehalten wird. Das doppelte innere X ist verborgen; das äußere X und Escape schließen das eigenständige Fenster. Durch das Freigeben des nativen Friends-Rahmens werden die ursprüngliche Skala, Anker und der Schließknopf wiederhergestellt.

Benutzerdefinierte Größe und Platzierung bleiben erhalten. Nur der erkennbare Legacy-Halbbildstandard erhält eine einmalige kompakte Größe und behält seinen Standort bei. Reset zentriert und setzt nur dieses Fenster explizit zurück; andere Karten und persönliche Quest/attacker history bleiben erhalten. Das RUIS Carbonite Positionsmodul kann weiterhin NxSocial-Geometrie übertragen; wenn eine Followergröße immer wieder zurückgeht, passen Sie sie an und erfassen Sie sie auf der konfigurierten Quelle.

SOZIALER INHALT: VERWENDUNG DES VERFÜGBAREN RAUMS
Friends, Who, Guild, Chat und Raid-Inhalte folgen der äußeren Fenstergröße. Dies ändert die Größe der eigentlichen Panels, Spalten, Scroll Viewports und Steueranker; es vergrößert nicht die Schriftarten oder skaliert die gesamte Blizzard-Benutzeroberfläche.

Gilde und wer mehr Reihen zeigt, wenn der vertikale Raum es zulässt, mit einer Kappe von 50, mit nativem Scrollen. Gildenspieler/status-Ansichten behalten separate Reiheneltern und -pools. Friends verwendet den Dynamic-List-Mechanismus des Clients mit höchstens 64 wiederverwendbaren Zeilensteckplätzen. Ignorieren und Kanallayouts passen sich ebenfalls an. Bestehende Button-Aktionen und Berechtigungen bleiben erhalten.

Raid ordnet alle acht Gruppen in einem zwei- oder vierspaltigen Raster nach dem verfügbaren Seitenverhältnis an. Die ursprünglichen 40 Member-Buttons folgen ihren nativen Slots; Drag/drop und Raid-Aktionen bleiben erhalten. Geschützte Geometrie wird während des Kampfes verschoben. Load-on-demand Blizzard_RaidUI erhält Layout Hooks, wenn verfügbar.

Durch das Freigeben des nativen Fensters werden die ursprünglichen Abmessungen, Anker, Zeilenlimits und der Status des dynamischen Scrolls wiederhergestellt; zusätzliche Zeilen bleiben zur Wiederverwendung verborgen. Die NxSocial-Größe/position des Zeichens bleibt erhalten und der vorhandene RUIS Carbonite Positionsadapter bleibt verwendbar. Öffnen Sie /mcr social und ändern Sie die Größe des äußeren Randes, um die inneren Seiten zu reflowen.

SOZIALE KOPFER UND RESSIGKEIT
Friends/Ignore/Pending Registerkarten besetzen ihre eigene obere Reihe, mit Statuskontrollen und Listeninhalt unten. Gilden-Offline-Steuerelemente sitzen auf der linken Seite; Der Pfeil und das Etikett des Ansichtsschalters haben einen separaten rechten Bereich. Spaltenkopftext und Datentext teilen sich ihre linken Ränder. Inherited ButtonText und innere Registerkartenanker werden zusammen mit ihren äußeren Rahmen neu positioniert.

Ziehen Sie den sichtbaren unteren rechten Griff mit der linken Maustaste, um die Größe zu ändern. Freigeben von Dimensionen im nativen NxSocial-Layout; border/title-bar Interaktionen bleiben verfügbar. Ein verschlossenes Fenster kann mit dem Griff nicht verkleinert werden. Geschützte Größenänderung kann nicht im Kampf beginnen; das Beenden eines vorhandenen Drags kann verschoben werden, bis der Kampf endet. Ein einziger Griff wird über Öffnungen wiederverwendet.

Vorhandene Position und benutzerdefinierte Abmessungen bleiben erhalten. Durch das Freigeben des nativen sozialen Fensters werden die ursprünglichen inneren Anker und die Textausrichtung wiederhergestellt. Bewahren Sie persönliche gespeicherte Einstellungen beim Aktualisieren auf. /mcr social öffnet das Fenster.
