# k8 Kontakte für Microsoft 365

## Gemeinsame Kontakte in Outlook und Teams einrichten

Mit k8 pflegt Ihr Unternehmen externe Kontakte zentral. Alle zugewiesenen Personen können sie in Outlook und Teams finden. Mitarbeitende mit Schreibrecht können Kontakte anlegen, ändern und löschen.

**Für den Start brauchen Sie** ein geschäftliches Microsoft-365-Konto mit Exchange Online, einen Microsoft-365-Administrator und ein Pilotkonto. Wenn Sie Ihre Microsoft-365-Umgebung von einem IT-Dienstleister betreuen lassen, schicken Sie ihm den Link zu dieser Anleitung.

**Ihre gemeinsamen Kontakte liegen in Exchange Online** in Ihrer Microsoft-365-Organisation. Teams ist eine zusätzliche Oberfläche. Die Installationspakete für Outlook und Teams auf dieser Seite benötigen für die Grundfunktionen keine SharePoint-Site.

Die erweiterte Kontaktakte speichert Eingaben wie Familie, Lebenslauf oder Bankverbindungen im privaten Azure-Speicher des k8-Dienstes, getrennt nach Mandant und Kontakt. Das separat eingerichtete Journal für Änderungen am Exchange-Kontakt liegt in einer geschützten SharePoint-Liste. Die Kontaktakte speichert im Bereich **Dokumente** Verweise auf Dateien. Die Dateien selbst liegen am verlinkten Ort.

| Aufgabe | Wer sie übernimmt |
| --- | --- |
| App für Outlook und Teams bereitstellen | Globaler Administrator im eigenen Microsoft-365-Mandanten |
| App-Zustimmung in Microsoft Entra erteilen und Bearbeiter zuweisen | Cloudanwendungsadministrator oder globaler Administrator |
| Rechte zum Bearbeiten externer Kontakte einrichten | Exchange-Administrator mit der Exchange-Rolle `Role Management` |
| k8 freischalten und Nutzungsgrenzen setzen | funktion8 in Verwaltung8 |
| Kontakte suchen und gegebenenfalls bearbeiten | Zugewiesene Mitarbeitende mit ihrem normalen Geschäftskonto |

## 1. Freischaltung anfragen

Öffnen Sie das [Microsoft Entra Admin Center](https://entra.microsoft.com/). Unter **Microsoft Entra ID → Übersicht** finden Sie die **Mandanten-ID**. Teilen Sie funktion8 diese ID und den Firmennamen über Ihren vereinbarten Kontaktweg mit. Die ID bezeichnet Ihre Microsoft-365-Organisation. Kennwörter und Zugangscodes bleiben bei Ihnen.

funktion8 bestätigt die Freischaltung für k8. Sie können parallel Ihre Microsoft-365-Installation vorbereiten.

## 2. Die App einmal für ein Pilotkonto bereitstellen

Laden Sie die gewünschte Datei im Originalformat herunter. Das ZIP bleibt gepackt.

| Wo soll k8 erscheinen? | Installationsdatei | Auswahl beim Upload |
| --- | --- | --- |
| Persönliche App in Teams und, sofern unterstützt, links in Outlook | [k8 Kontakte für Microsoft 365 – ZIP](https://raw.githubusercontent.com/kontakt8/kontakte/main/pakete/k8-kontakte-microsoft365.zip) | **Teams-App** |
| Rechts in Outlook beim Öffnen einer E-Mail | [k8 Kontakte für E-Mails – XML](https://raw.githubusercontent.com/kontakt8/kontakte/main/pakete/k8-kontakte-outlook.xml) | **Office-Add-In** |

1. Öffnen Sie das [Microsoft 365 Admin Center](https://admin.microsoft.com/) im **eigenen** Mandanten.
2. Wählen Sie **Einstellungen → Integrierte Apps → Benutzerdefinierte Apps hochladen**.
3. Wählen Sie den App-Typ aus der Tabelle, laden Sie die Datei hoch und weisen Sie sie zunächst einem Pilotkonto zu. Wiederholen Sie den Schritt, wenn Sie beide Ansichten bereitstellen möchten.
4. Erteilen Sie die App-Zustimmungen für Ihr Unternehmen. Die App-IDs, Berechtigungen und Schritte stehen in den [Hinweisen für IT-Administratoren](ADMIN.md). Für einen Lesepilot genügt die dort beschriebene Leseeinrichtung.

Microsoft kann einige Stunden brauchen, bis die App erscheint. Prüfen Sie den Zuweisungsstatus unter **Integrierte Apps** im selben Mandanten. [Microsoft zur Bereitstellung und Wartezeit](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/manage-deployment-of-add-ins)

## 3. Mit dem Pilotkonto prüfen

1. Öffnen Sie Teams und suchen Sie unter **Apps** nach **k8 Kontakte**. Im neuen Outlook finden Sie die persönliche App unter **Weitere Apps**, sobald die Zuweisung dort angekommen ist. Für die rechte Ansicht öffnen Sie eine E-Mail im zugewiesenen Postfach und wählen das Add-in im Menü der Nachricht.
2. Melden Sie sich mit dem zugewiesenen Geschäftskonto an. Prüfen Sie, ob der Organisationsname und die sichtbaren Kontakte zu Ihrem Unternehmen gehören. Mit einem reinen Lesekonto prüfen Sie die Suche.
3. Wenn Sie Schreiben eingerichtet haben, legen Sie mit dem vorgesehenen Bearbeiter einen eindeutigen Testkontakt an. Ändern Sie den Kontakt, prüfen Sie die Änderung und löschen Sie anschließend nur diesen Testkontakt.
4. Weisen Sie die App nach erfolgreichem Pilot weiteren Personen zu. Schreibrechte können Sie einzelnen Bearbeitern geben.

### Updates und Hilfe

Normale Updates kommen zentral und werden beim nächsten Öffnen geladen. Ändern sich das Microsoft-Paket oder seine Berechtigungen, erhalten Sie einen Hinweis zur nötigen Aktualisierung oder Zustimmung. Azure und die technische Bereitstellung betreibt funktion8. Auf den Geräten der Mitarbeitenden sind keine lokalen Dienste erforderlich.

Für die IT gibt es die [Details zu Rollen und Berechtigungen](ADMIN.md) und den [maschinenlesbaren Ablauf](install.json). Für Codex oder einen anderen Assistenten öffnen Sie [AGENTS.md](AGENTS.md). Geben Sie bei einer Störung an, welcher Installationsschritt betroffen ist, ob Teams oder Outlook verwendet wird und welchen Fehler die App anzeigt.

## Lizenz und Nutzungsbedingungen

Die Anleitung steht unter **CC BY 4.0**. Für die Installationsdateien gelten die k8-Nutzungsbedingungen für den jeweiligen Kundenmandanten. Die Rechte an der Marke k8 und am Logo bleiben vorbehalten. [Vollständige Lizenz und Nutzungsbedingungen](LICENSE.md)
