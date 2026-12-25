# k8 Kontakte für Microsoft 365

## Kontakte-App installieren und einen Bearbeiter einrichten

Mit dieser Anleitung stellt Ihr Microsoft-365-Admin k8 zunächst einem ausgewählten Mitarbeiter bereit. Dieser kann danach gemeinsame externe Kontakte suchen, anlegen und bearbeiten. **Die aktuell ausgelieferte Rolle `GAL.Editor` erlaubt auch das Löschen externer Kontakte.** Wählen Sie deshalb ein entsprechend berechtigtes Pilotkonto.

**Starten Sie hier: [Schritt-für-Schritt-Anleitung für den Admin](ADMIN.md).** Sie führt durch die Vorbereitung, die Microsoft-Berechtigungen, die Installation und den abschließenden Schreibtest. Vorkenntnisse zu den k8-App-IDs oder Exchange-Rollen sind dafür nicht erforderlich. Für die einmalige Rechtevergabe wird PowerShell verwendet; die Befehle stehen vollständig in der Anleitung.

### Das brauchen Sie

- Ein geschäftliches Microsoft-365-Konto mit Exchange Online für den Pilotbenutzer.
- Einen globalen Administrator **Ihrer eigenen Microsoft-365-Organisation**. Lokale Windows-Adminrechte reichen nicht. Bei zeitlich aktivierten Adminrollen diese zuerst aktivieren. Für die Exchange-Einrichtung braucht der Admin außerdem die Exchange-Rolle **Role Management**, üblicherweise über **Organization Management**.
- Die Mandanten-ID, die Anmeldeadresse des Admins und die Anmeldeadresse des Pilotbenutzers. Wie Sie diese finden, steht in [Schritt 1](ADMIN.md#1-die-drei-angaben-bereitlegen).
- Die Bestätigung von funktion8, dass Ihr Mandant und k8 freigeschaltet sind. Der Kunde braucht keinen Zugang zur funktion8-Mandantenverwaltung.

Die normale tägliche Nutzung erfolgt mit dem Geschäftskonto des Mitarbeiters. Dafür sind weder Microsoft-365-Adminrechte noch lokale Dienste auf seinem PC erforderlich.

### Ablauf

| Schritt | Aufgabe | Ergebnis |
| --- | --- | --- |
| 1 | [Mandant und Konten feststellen](ADMIN.md#1-die-drei-angaben-bereitlegen) | Die Einrichtung betrifft Ihre eigene Organisation. |
| 2 | [PowerShell vorbereiten](ADMIN.md#2-powershell-einmal-vorbereiten) | Die Microsoft-Verwaltungsmodule sind vorhanden. |
| 3 | [Rechte prüfen und einrichten](ADMIN.md#3-die-rechte-für-einen-pilotbenutzer-einrichten) | Pilotrolle, Zustimmung und begrenzte Exchange-Anwendungsrechte sind eingerichtet. |
| 4 | [App herunterladen und zuweisen](ADMIN.md#4-app-herunterladen-und-dem-pilotkonto-zuweisen) | Die App ist dem Pilotkonto in Teams und/oder Outlook zugewiesen. |
| 5 | [Lesen und Schreiben prüfen](ADMIN.md#5-mit-dem-normalen-pilotkonto-prüfen) | Ein eigener Testkontakt lässt sich speichern und wieder öffnen. |
| 6 | [Weitere Bearbeiter hinzufügen](ADMIN.md#6-weitere-bearbeiter-oder-zugriff-entziehen) | Nur benannte Mitarbeiter erhalten Zugriff. |

### Downloads

| Gewünschte Ansicht | Datei | App-Typ beim Hochladen |
| --- | --- | --- |
| Persönliche Kontakte-App in Teams und, sofern vom Host unterstützt, in Outlook | [Microsoft-365-Paket herunterladen](https://raw.githubusercontent.com/kontakt8/kontakte/main/pakete/k8-kontakte-microsoft365.zip) | **Teams-App**; ZIP gepackt lassen |
| Kontakte rechts neben einer geöffneten Outlook-E-Mail | [Outlook-Manifest herunterladen](https://raw.githubusercontent.com/kontakt8/kontakte/main/pakete/k8-kontakte-outlook.xml) | **Office-Add-In**; XML im Originalformat |
| Einmalige Einrichtung der Kundenrechte | [PowerShell-Einrichtungsskript](scripts/Initialize-K8Customer.ps1) | Auf dem Admin-PC ausführen; [Anleitung und Vorschau](ADMIN.md#3-die-rechte-für-einen-pilotbenutzer-einrichten) |

Sie benötigen keinen GitHub-Account, keine Einladung in dieses Repository und kein eigenes Azure-Abonnement. Die Paketversionen und SHA-256-Prüfsummen stehen in [install.json](install.json). Laden Sie die Dateien über die Downloadlinks herunter; speichern Sie keine GitHub-Webseite als ZIP oder XML.

### Wo liegen die Daten?

Die gemeinsamen externen Kontakte liegen in Exchange Online Ihrer Microsoft-365-Organisation. Für die hier beschriebene Kontakte-Grundfunktion benötigen Sie keine eigene SharePoint-Site. Der k8-Dienst stellt die Oberfläche und den Zugriff zentral bereit.

Die erweiterte Kontaktakte des derzeit öffentlich ausgelieferten Stands verwendet privaten Azure-Speicher des k8-Dienstes, getrennt nach Mandant und Kontakt. Ein optional eingerichtetes Änderungsjournal verwendet eine geschützte SharePoint-Liste. Dokumentverweise verweisen auf Dateien am jeweiligen Speicherort. Diese Erweiterungen sind nicht Bestandteil der folgenden Grundinstallation und brauchen eine gesonderte Vereinbarung und Einrichtung.

### Hilfe und Updates

Bei Problemen nutzen Sie die Tabelle [Fehler gezielt beheben](ADMIN.md#7-fehler-gezielt-beheben). Melden Sie funktion8 den betroffenen Schritt, Teams oder Outlook, Fehlertext, Zeitpunkt und Mandanten-ID über den vereinbarten privaten Kontaktweg. Kennwörter, Codes, Tokens und Kontaktinhalte gehören nicht in öffentliche GitHub-Issues.

Normale Oberflächenupdates kommen zentral beim nächsten Öffnen. Bei geänderten Microsoft-Paketen oder Berechtigungen informiert funktion8 über eine notwendige Aktualisierung. Eine erfolgreiche Einrichtung der Rechte ersetzt den Schreibtest im tatsächlichen Kundenmandanten nicht.

Die Anleitung steht unter CC BY 4.0. Für die Installationsdateien gelten die kundenspezifischen k8-Nutzungsbedingungen. [Lizenz und Nutzungsbedingungen](LICENSE.md) · [Technischer Installationsablauf](install.json) · [Hinweise für Assistenten](AGENTS.md)

**Bereits eine ältere Version ohne Updatebutton installiert?** [Umstieg zur aktuellen Oberfläche](UPGRADE.md) · [Maschinenlesbarer Ablauf mit Erkennung und Fehlerpfaden](client-upgrade.json). Eine SharePoint-/SPFx-App benötigt einen anderen Weg als eine bereits zentral gehostete SaaS-App.
