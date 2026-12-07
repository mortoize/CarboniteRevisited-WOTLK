# Punk-Einstellungen Referenz und Beispiele

NACHWEIS UND WIEDERHALTUNG
Enable Detection ist der Master-Schalter und standardmäßig eingeschaltet. Wenn Sie es ausschalten, werden auch die Aufzeichnung und Warnungen der Angreifer gestoppt. Das Anzeigeerkennungsfenster steuert nur die separate Liste. Erkennung in Heiligtumsgebieten zu standardmäßig; es erlaubt Dalaran und andere Heiligtumsgebiete, kann aber nicht Dungeon, Raid-Instance, Schlachtfeld oder Arena Ausschluss außer Kraft setzen.

Maximale Anzahl der verfolgten Spieler: 1–50, standardmäßig 20. Dies begrenzt aktive Beobachtungen, nicht sichtbare Zeilen. Läuft nach Inaktivität ab: 10–180 Sekunden, Standard 60. Der Ablauf wird anhand der jüngsten Beobachtung gemessen und durch neue Beobachtungen aufgefrischt. Wenn die Kapazität erreicht ist, werden zuerst ältere Beobachtungen entfernt. Kapazitätstrimmen und die Abstandsordnung des HUD sind separate Regeln.

PRÄSENTATION
Sichtbare Zeilen: 1–30, mit einem Fallback von 5, wenn kein vorheriger Wert vorhanden ist. Fensterbreite: 100–400, Standard 160. Zeilenhöhe: 12–28, Standard 14. Dies sind Fenster-lokale Dimensionen; Fenster und UI-Skala beeinflussen auch die scheinbare Bildschirmgröße. Lange Namen können beschnitten werden, anstatt gewickelt zu werden. Die Erhöhung der Zeilenhöhe allein wählt keine größere Schriftart aus.

BEISPIEL: KLEINER WINDOW, MEHR AKTIVE NAME
Bei maximal getrackten Spielern = 20 und Sichtbaren Reihen = 5 können bis zu 20 aktive Beobachtungen verbleiben, während das HUD höchstens die ersten fünf zieht. Dies sind keine verlorenen Daten. Bei maximal verfolgten Spielern = 3 und sichtbaren Reihen = 10 können drei aktive Spieler zehn Reihen nicht füllen. Das Fenster verspricht keine zehn Platzhalterreihen.

BEISPIEL: READABLE LISTE
Draußen kämpfen, versuchen Breite 220 und Reihenhöhe 18, dann mehrere längere Namen inspizieren. Skalierung oder Schriftgröße danach anpassen. Deaktivieren Sie das Sperrfenster, ziehen Sie den Titelbereich und sperren Sie ihn erneut. Warten Sie während des Kampfes, bis der Kampf beendet ist: Sichere Zielzeilen können ihr Layout bis dahin beibehalten. Das Anwenden dieser Größenänderungen erfordert normalerweise kein Nachladen.
