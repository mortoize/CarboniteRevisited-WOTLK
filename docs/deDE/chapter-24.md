# Favoriten: persönliche Orte und Routen

BESTIMMUNGEN: PERSÖNLICHE PLÄNE UND ROUTEN
Öffnen Sie /mcr favourites, /mcr favorites oder /mcr fav, Zeigen Sie Favoriten im Carbonite-Rechtsklickmenü oder ElvUI -> Carbonite Revisited -> Favourites -> Open. Orte, Routen und Kommentare speichern. Ordner organisieren Sammlungen und Unterordner; Sammlungen enthalten Einträge. Favoriten haben eine unabhängige EN/HU-Schnittstellenoption; ändernde Hilfesprache ändert sich immer noch nur Hilfe.

Rettet einen Platz
Wählen oder erstellen Sie eine Sammlung und klicken Sie auf Hinzufügen. Wählen Sie Typ: Ort. Aktivieren Sie den Speichern in Sammlungsauswahl, benennen Sie den Eintrag und wählen Sie Meine Position, Aktuelles Ziel, Karte auswählen oder Ausgewählter Ort. Sie können auch einen Zonennamen oder Carbonite-Karten-ID, Boden und X/Y Prozentsätze eingeben. Die durchsuchte Karte und die physische Spielerposition sind getrennt: Meine Position verwendet ein neues verifiziertes Sample. Unbekannte Ziele oder nicht übereinstimmende Stockwerke zeigen einen Grund, anstatt Koordinaten zu erfinden.

Nachdem Sie auf der Karte ausgewählt haben, klicken Sie mit der rechten Maustaste auf die Karte und wählen Sie Speichern zu Favoriten. Der Editor erhält diesen Standort; nur Save verpflichtet ihn. Das Schließen des Fensters oder Abbrechen beendet die Kartenauswahl. Wählen Sie im Leitfaden ein bestimmtes Ziel aus und klicken Sie auf Auf Favoriten speichern für einen vorab ausgefüllten Editor. Eine aggregierte Gather-Zone ist kein bestimmter Punkt. Mit dem Speichern wird die Navigation nicht gestartet.

BAU EINER ROUTE
Fügen Sie -> Route hinzu, nennen Sie sie dann und fügen Sie optional einen Kommentar hinzu. Benennen Sie einen Stop, wählen Sie dessen Quelle oder Koordinaten aus und klicken Sie auf Stopp hinzufügen. Um einen gespeicherten Ort wiederzuverwenden, wählen Sie ihn in der Hauptliste aus und klicken Sie auf Ausgewählte Stelle im Routeneditor; die Auswahl hält den Entwurf offen. Wählen Sie einen Stopp aus, um den Stop Up, Down, Remove oder Update zu verwenden. Save verpflichtet die gesamte Route; leere Routen können nicht gespeichert werden.

Es gibt keinen globalen Record-Modus, der stillschweigend Guide-, Quest- oder andere Ziele erfasst. Ein geerbtes Target 1st und die folgenden Target-Einträge erscheinen zusammen als Route, ohne alte Daten zu löschen.

AUSWAHL, KARTE UND NAVIGATION
Die Auswahl eines Eintrags öffnet Details und ändert die Navigation nicht. Show on map konzentriert seinen standort. Navigieren oder Starten der Route startet explizit das Tracking. Das Hauptfenster zeigt die aktive Route, aktuelle Haltestelle und i/n. Vorherige und Nächste Vorfahrt manuell; automatische Ankunftserkennung wird nicht versprochen. Stop entfernt nur das Favoriten-eigene Ziel und behält nicht verwandte Wegpunkte. Aktive Routen verwenden einen Snapshot: Das Bearbeiten einer gespeicherten Route ändert nicht stillschweigend eine bereits laufende Route. Starten Sie explizit neu, um die bearbeitete Version zu verwenden.

FORSCHUNG, FILTER UND SORT
Die Suche umfasst jede Seite, Namen, Beschreibungen, Zonen und Routenstopps. Name, Typ und Ort Header Zyklus aufsteigend, absteigend und ursprüngliche Reihenfolge. Filter öffnet den freigegebenen angehängten Spalteneditor. Die gemeinsame Seitengröße ist 10/25/50/100; lange Seiten auch scrollen. Jede Route bleibt ein Eintrag mit allen seinen Haltestellen zusammen. Die Sortierung der Ansicht ändert niemals die gespeicherte Stop-Order.

ORGANISATION, DRAFTS UNDO
Organize bietet einen neuen Ordner, Umbenennung, Kopieren, Verschieben und Sammeln/folder Löschen. Der Zielordner ist explizit; ein Ordner kann sich nicht in sich selbst oder einen Nachfahren bewegen. Das Löschen einer Sammlung/folder benötigt eine Bestätigung. Undo stellt die letzte Datenänderung wieder her, einschließlich eines gelöschten Eintrags. Das Schließen eines Sidekicks behält seinen gepinnten Entwurf bei; Cancel verwirft ihn explizit. Sortieren, Filtern und Seitenänderungen zielen eine Bearbeitung niemals auf einen anderen Eintrag oder eine andere Sammlung zurück. Nicht erkannte vererbte Einträge bleiben sichtbar und werden nie automatisch gelöscht.

Gespeicherte Daten und Validierung
NXFav-Ordner, N/T/t/comment-Datensätze und codierte Stockwerke bleiben erhalten. Neue Beschreibungen und Routennamen verwenden MCRFavorites-Metadaten der additiven Sammlung, während das ursprüngliche Array-Format intakt bleibt. Bestehende Notizen-Zonenmarker behalten geerbte Kartenzeichnung. Dies stellt kein Warehouse oder ausgediente Info Window HUDs wieder her. Das Öffnen kann sich im Kampf verschieben; das Schließen von Warteschlangen wird nie wieder geöffnet. Offline Lua/widget-Checks sind kein WoW-Rendering oder Live-FPS-Proof.
