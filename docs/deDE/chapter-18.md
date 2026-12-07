# Texteingaben: Focus Border und Caret

AKTIVE TEXTINPUFTEN
Ein bearbeitbares Feld mit dem tatsächlichen Zeiger- oder Tastaturfokus hat einen persistenten Mortoize-Blau (76b8e7) Rahmen. WoW stellt die native blinkende Insertion Caret zur Verfügung; wo die Client-API sie unterstützt, beträgt das angeforderte Intervall 0,5 Sekunden. Hover allein aktiviert keinen Editor. Nur das Feld mit echtem Fokus wird hervorgehoben. Wiederholtes Layout/style-Updates starten das Caret-Timing nicht neu.

COVERAGE Shared Handling umfasst Guild Search, MotD/Public/Officer/Guild Info, Favoriten-Editoren und Suche, Filter-Editoren, geerbt Guide/quest Ein scrollender Multiline-Editor hebt den sichtbaren Viewport hervor, wobei der Hintergrund vom Text ferngehalten wird./multiline Inputs, Slider numerische Editoren, der Carbonite Farbwähler R/G/B/HEX/alpha Felder und Carbonite Launcher Mover Grid/X/Y Native Social Felder erhalten die Dekoration nur, wenn sie im Besitz der Carbonite Ansicht sind.

FOCUS UND Rette
Unschärfen, deaktivieren, verstecken und gepoolte Wiederverwendung Wiederherstellen der tatsächlichen Resting/profile-Grenze, einschließlich Alpha. Durch das Ändern der Fokus- oder Rahmenfarbe werden keine Daten gespeichert. Bestehende Auswahl, Kopieren, Tippen und das Enter/Escape/OK/Cancel Verhalten jedes Feldes bleiben intakt. Gildennotizen erfordern weiterhin ihre bestehende explizite Speicheraktion. Es wird kein Input-Catching-Overlay oder Continuous Cursor Polling hinzugefügt.

VALIDIERUNG
Wechseln Sie den Fokus zwischen benachbarten Feldern, geben Sie Text ein und wählen Sie ihn aus, versuchen Sie dann Escape, close and reopen. Überprüfen Sie lange Guild Info und Lieblingstext während des Scrollens. Tatsächliche Caret-Animation und Zeigerverhalten erfordern eine Live-Client-Check; Offline-Widget-Tests überprüfen Lua Pfade und angeforderte C-Aufrufe.
