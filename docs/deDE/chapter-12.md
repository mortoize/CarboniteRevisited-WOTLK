# Dalaran Test und Verifizierung von Warnhinweisen

1. Außenkampf und außerhalb Schlachtfelder/arenas, offene Punk-Erkennung. Aktivieren Sie Detection, Show Detection und die Sanctuary Option. Ohne letzteres ist eine leere Liste in Dalaran beabsichtigt.
2. Ziel oder Maus über einen sichtbaren Gegenspieler. Das Addon verwendet target/mouseover-Daten; Sie müssen nicht auf eine HUD-Zeile klicken, um Klasseninformationen zu erhalten. Erlauben Sie sich eine kurze Zeit für Ereignisse und Listenaktualisierungen.
3. Überprüfen Sie den Namen und die Klasse. Fehlende Klasse kann bedeuten, dass die GUID-Auflösung nicht bereit ist. Eine sinnvolle Range-Ordnung erfordert eine verfügbare Range-Bibliothek, um Daten für dieses Unit-Token zurückzugeben. Die alphabetische Anordnung von zwei Namen mit unbekanntem Bereich zeigt keine gebrochene Näherungssortierung.
4. Verändern Sie die Größe und verschieben Sie das Fenster außerhalb des Kampfes. Der erste Name sollte innerhalb des Rahmens unterhalb des Titels beginnen. Überprüfen Sie kurze und lange Namen, unterschiedliche Zeilenzahlen und Ihre UI-Skala. Wenn es sich unterscheidet, fügen Sie einen Screenshot, eine Version, Breite, Zeilenhöhe, Zeilenanzahl und -skala in Ihren Bericht ein.
5. Für den Ablauftest löschen Sie das Ziel und hören Sie auf, über dem Spieler zu schweben. Andere Beobachtungsquellen können den Datensatz noch aktualisieren. TTL wird nicht ab dem ersten Mal gemessen, als Sie den Namen gesehen haben.

WAS DIES NICHT PRÜFT
Ein friedliches Dalaran-Ziel wird nicht automatisch zu einem gespeicherten Angreifer. Die Geschichte erfordert ein qualifizierendes feindliches Spieler-Event, das sich gegen deinen Charakter in einem aktivierten Bereich richtet. NPC-Angriffe, Kämpfe anderer Leute und Schlachtfeldschäden sind ungeeignete Tests. Eine normale Erkennungs-Chatnachricht ist getrennt von der Raid-Warnung des gespeicherten Angreifers.

PRÜFUNG RW
Aktivieren Sie Raid Warning für gespeicherte Angreifer, wenn ein zuvor aufgezeichneter Angreifer erneut lokal beobachtet wird. Berücksichtigen Sie sowohl Cooldowns als auch die Soundeinstellungen des Kunden. Kein Befehl, einen geretteten Angreifer zu fabrizieren, wird versprochen. Stellen Sie anschließend die Sanktuariumserkennung auf Ihren bevorzugten Wert ein.
