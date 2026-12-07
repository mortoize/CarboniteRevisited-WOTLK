# Gespeicherte Daten, Updates und Wartung

AKTUALISIERTES VERFAHREN
1. Ausfahrt WoW 2. Kopieren Sie persönliche WTF/SavedVariables-Daten, wenn Sie einen Wiederherstellungspunkt wünschen. Ersetzen Sie den passenden Ordner Interface/AddOns durch den eigentlichen Addon-Ordner aus dem ZIP. Starten Sie den Client, überprüfen Sie die AddOns-Liste und verifizieren Sie die Version mit /mcr status. Vermeiden Sie es, AddOns/ElvUI_CarboniteRevisited/ElvUI_CarboniteRevisited versehentlich zu verschachteln.

Was wird vorgehalten?
Namen auf Kontoebene SavedVariables sind MCRLegacyData, MCRCombatOpts, MCRMapOpts und MCRGatherDB. Namen auf Zeichenebene sind MCRCharacterData und MCRPunkAttackers. Eine Datei kann mehrere Variablen enthalten; jeder Variablenname ist kein separater Dateiname. Aktive Punk-Beobachtungen sind kurzlebig; gerettete Angreifer bestehen fort. Manuelle Punk-Notizen sind getrennt von der Geschichte des Angreifers. Vergessen ausgewählter Angreifer ist kein allgemeines Zurücksetzen der Einstellungen.

Warum schließen Sie den Kunden?
Der Client speichert seinen In-Memory-Status beim Beenden und kann manuelle SavedVariables-Bearbeitungen überschreiben, die während der Ausführung vorgenommen wurden. Aktualisieren Sie Dateien und stellen Sie persönliche Daten mit dem geschlossenen Client wieder her. Führen Sie gewöhnliche Einstellungsänderungen über die Schnittstelle durch.

RESET UND RESTOR
Verwenden Sie Tools und Wartungs-Reset-Aktionen nur, wenn Sie deren Umfang verstehen. Für ein deplatziertes Fenster, überprüfen Sie zuerst die Sperre, Position, Größe und Skala. Das Löschen des gesamten WTF-Verzeichnisses ist keine normale Reparatur. Durch die Neuinstallation von älterem Code werden ältere persönliche Daten nicht automatisch wiederhergestellt; Verwenden Sie dafür Ihr Backup. Kombinieren Sie die alte volle Carbonite-Laufzeit nicht mit Revisited.

KENNZEICHENLAYOUTS UND ROLEUISYNC
Wählen Sie in Tools und Wartung ein realm.character im Quellzeichen aus und verwenden Sie dann das Fensterlayout importieren. Die Bestätigung lädt die UI neu. Die Layouts von Window/list/toolbar sind tiefkopiert; Quest-, Taxi-, Node-, Social- und Angreiferhistorie werden nicht übertragen. Die spätere Bewegung ändert das Layout des Quellzeichens nicht.

Für einen RUIS-Follower kann die nächste RUIS-Anwendung einen manuellen Carbonite-Import ersetzen. Erfassen Sie persistente Vorlagen für den konfigurierten gemeinsamen Quellcharakter und das Talent. Carbonite-Positionen und Carbonite Revisited-Einstellungen im COMMON-Modus verwenden die Common-Source-Vorlage. Fehlende Snapshots werden jetzt im Status aufgeführt und nicht als vollständige Wiederherstellung gemeldet. Punk-Flags, Limits, TTL, Warnungen und HUD-Dimensionen werden unterstützt; die tatsächliche Angreiferhistorie und persönliche Daten bleiben lokal.

Mortoize zu Khamadore Tank Beispiel: auf Mortoize Talent 1, entsperren Sie die Tank/DPS Vorlage in der RUIS-Übersicht. /ruis wa save all speichert explizit und veröffentlicht ALL WA Geometrie unter Beibehaltung der alten Root-Auswahl. Dies ist eine master-aktion, keine automatische erfassung; eine gesperrte vorlage blockiert sie. Dann speichert /ruis capture die verbleibenden Module, einschließlich Carbonite. Neu laden oder abmelden, um fortzubestehen. Auf Khamadore Tank, /ruis apply, gefolgt von Nachladen auf Anfrage. WA-Trigger, Skripte und Laderegeln sind unverändert. Für neue Importe mit geänderten UIDs verwenden Sie die separate /ruis wa-Wiederherstellung; die automatische Synchronisation behält das strikte UID-Matching bei.
