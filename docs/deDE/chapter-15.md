# Fehlerbehebung durch Symptom

MODUL FEHLEN / ALTE VERSION GELADEN
Überprüfen Sie ElvUI und Revisited in der AddOns-Liste, den tatsächlichen Client-Installationspfad, die ZIP-Extraktionstiefe und /mcr status version. Durch das Aktualisieren eines anderen WoW-Ordners wird der von Ihnen gestartete Client nicht aktualisiert.

DUPLIKAT- ODER MISSIZIERTES MINIMAP
Überprüfen Sie den integrierten Modus und ob ein anderes Addon auch die native Minimap übernimmt. Eigentumsänderungen können eine Reinitialisierung erfordern/reload. Button Discovery kann nach dem Login verzögert werden. Ändern Sie das Minimap-Verhalten eines Addons auf einmal. Wenn die Karte Ihnen nicht folgt, überprüfen Sie den Follow-Modus separat; es handelt sich nicht um eine Größeneinstellung.

KEINE PUNKTE / LISTE DISAPPEARED
Überprüfen Sie zuerst den Hauptschalter, das Erkennungsfenster anzeigen, die Option Schutzgebiet und den Zustand Schlachtfeld/arena. Dann erhalten Sie eine neue Gegenfraktion Target/mouseover Beobachtung. TTL und Kapazität reduzieren absichtlich die aktive Liste. Die gespeicherte Angreiferhistorie bedeutet nicht, dass der Spieler derzeit beobachtbar ist.

FEHLENDE KLASSE ODER GRUNDLAGE
Klasse: Der Client hat die GUID nicht gelöst; das Addon erfindet sie nicht. Reichweite: Ein Kampflog-Name allein ist kein Einheiten-Token, und die Range Library kann nicht für jeden Spieler Daten bereitstellen. Eine feindliche Inspektion löst diese Fälle nicht. Die Neuordnung kann während des Kampfes warten, um die Konsistenz des angezeigten Namens /target zu erhalten.

KEINE RW- UND KEINEN SUND
Ist der Spieler tatsächlich in gespeicherten Angreifern? Gab es eine frische lokale Beobachtung? Ist die Warnung aktiviert, sind sowohl die persönliche als auch die fünfsekunden-globale Abklingzeit abgelaufen und ist der Bereich aktiviert? Überprüfen Sie auch die Client-Audioeinstellungen. Lokales rw erfordert keine raid-erlaubnis und sendet keine raid-chat-nachricht.

MISALIGNED ROWS / SIZE WIRD NICHT VERÄNDERN
Überprüfen Sie die Version und warten Sie, bis der Kampf endet. Ändern Sie einen Größenwert außerhalb des Kampfes und überprüfen Sie dann die erste Zeile mit dem Titelbereich. Melden Sie einen Screenshot mit vollem Fenster sowie Dimensionen und Maßstab. Die 0,3.7-Reparatur setzt die gespeicherte Fensterposition nicht zurück.

STUTTER- ODER LUA-ERROR
Beginnen Sie mit der ersten vollständigen Stack-Trace, Zeit, Situation und Version. Sagen Sie, ob es beim Login, Zonenübergang, im Kampf oder beim Öffnen von Einstellungen aufgetreten ist. Hunderte von Wiederholungen allein identifizieren die Ursache nicht. Ein SpecializedAbsorbs-Stack kann in der eingebetteten Bibliothek eines anderen Addons entstehen; bewahren Sie den Dateipfad auf.
