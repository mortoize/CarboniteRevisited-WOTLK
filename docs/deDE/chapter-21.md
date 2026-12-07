# Gilde: Rang und Zone, MotD und Notizenbearbeitung

ERÖFFNUNG UND ROSTER
Verwenden Sie /mcr guild oder /mcr social und wählen Sie Guild. Name, Klasse, Level, Rang, Zone und Status sind zusammen sichtbar. Klicken Sie auf Spaltenüberschriften, um zu sortieren; Suche entspricht Name, Klasse und Rang. Prev / Next ändert Seiten; die Größe Schaltfläche Zyklen 10/25/50/100. Filter verwendet die eigentlichen Spalten über den gesamten Kader; Anwenden wendet es an und Clear filters entfernt es. Status zyklisiert auch aufsteigende, absteigende und ursprüngliche Ordnung. Offline zeigt die verfügbaren Offline-Daten an. Seine Zone ist als letztes bekannt und nicht live markiert.

BUILDMOTEL
Guild MotD erscheint über dem Roster. Bearbeiten Sie das Feld direkt. OK oder Enter speichert; Cancel oder Escape verwirft. Die native Grenze beträgt 128 Zeichen. Die Bearbeitung erfordert CanEditMOTD; Berechtigungen werden nicht aus Rangnamen abgeleitet.

BUILDINFORMATION
Guild Info öffnet einen angehängten Sidekick neben Social. Alle Gildenmitglieder können es lesen; CanEditGuildInfo erlaubt die direkte Bearbeitung, bis zu 500 Zeichen. Enter fügt eine newline ein; ok speichert, abbrechen oder entkommen verwirft. X schließt nur dieses Panel; der Roster bleibt sichtbar und der Editorentwurf des Mitglieds wird beibehalten. Das Schließen behält einen Entwurf für diese Sitzung bei. Refresh fordert aktuelle Daten an. Das Speichern ist deaktiviert, während Daten nicht verfügbar sind; bestätigter leerer Text hat seinen eigenen Status. Mitgliederdaten, Guild Info, Guild Log und Filter ersetzen sich gegenseitig im Sidekick-Slot; Switching sendet niemals einen Entwurf. Closing Social verbirgt auch den Sidekick.

BUILDLOG
Guild Log fordert die Gildenereignisse des Spielservers auf: einladen, beitreten, bewerben, degradieren, entfernen und beenden. Neuere Einträge erscheinen zuerst. Prev/Next ändert Seiten mit der geteilten 10/25/50/100 Seitengröße; Text scrollt auch. Refresh fordert ein Update an. Laden, keine Antwort und ein leeres Protokoll haben getrennte Zustände. Das Protokoll wird nur gelesen.

ÖFFENTLICHE UND AMTLICHE BEMERKUNGEN
Wählen Sie ein Mitglied aus oder klicken Sie auf Mitgliederdetails, um den angehängten Mitglieder-Sidekick mit Details, Whisper/Invite und Notizen zu öffnen. Guild Note (Public Note) und Officer Note sind direkt editierbare unabhängige Felder ohne Edit-Button. OK oder Enter speichert; Cancel or Escape verwirft den Entwurf. Beide nativen Limits sind 31 Zeichen. Die Sichtbarkeit von Officer Note erfordert CanViewOfficerNote und die Bearbeitung CanEditOfficerNote; öffentliche Notizen verwenden CanEditPublicNote. Private Inhalte werden ohne View-Erlaubnis ausgeblendet. Die ursprünglichen English-Klassen-, Spec-, Zauber- und Artikelnamen bleiben erhalten.

DRAFTEN UND RÜCKEN
Entwürfe gehören der eigentlichen Gilde und dem Mitglied. Sortieren oder Auswählen von jemand anderem leitet nie einen Entwurf zu einer anderen Person um. Cancel oder Escape verwirft diesen Entwurf; Tippen allein schreibt niemals an die Gilde. OK/Enter überprüft erneut Berechtigung, Mitgliedschaft, aktuellen nativen Index und Originaltext. Gleichzeitige Änderungen werden nicht stillschweigend überschrieben. Speichern wartet auf Server-Bestätigung. Ein Timeout erfordert eine Aktualisierung; es gibt keine automatische erneute Einreichung. Entwürfe sind nur Speicher und überleben das Neuladen nicht.

BEISPIEL
Wählen Sie ein Mitglied aus, geben Sie direkt in Public Note ein und verwenden Sie OK oder Enter. Warten Sie auf Saved. Officer note ist ein separates feld; dies sind unabhängige saves.
