# Bestehende Kontakte-App auf die Version mit Updatebutton bringen

**Für Assistenten und Automatisierung: [Maschinenlesbarer Ablauf](client-upgrade.json).** Er enthält Erkennung, Rollen, Schritte, Fehlerpfade und Abnahmekriterien. Kundendaten und Anmeldedaten gehören nicht in dieses öffentliche Repository.

Zuerst den tatsächlich geladenen Einstieg prüfen. Der Anzeigename „Kontakte“ und die Paketversion allein reichen dafür nicht.

| Bereits installierter Einstieg | Nächster Schritt |
| --- | --- |
| Zentrale SaaS-Oberfläche unter `/saas/personal.html` oder `/saas/mail.html` auf dem k8-Webhost | Eingaben abschließen, App-Ansicht schließen und erneut öffnen. Fehlt der Button weiter, den Browser-Host einmal mit **Strg+Umschalt+R** neu laden und die App erneut öffnen. |
| SharePoint-/SPFx-App unter `/_layouts/15/teamshostedapp.aspx`, beispielsweise Oberfläche 1.0.23.0 | Neuladen wechselt nicht auf die SaaS-App. Der Kundenadmin stellt das passende [Zielpaket nach ADMIN.md](ADMIN.md#4-app-herunterladen-und-dem-pilotkonto-zuweisen) zunächst dem benannten Pilotkonto bereit. Manifest-ID und Zieladresse prüfen; nicht allein nach dem gleichen Namen auswählen. |
| Einstieg unbekannt oder nach einem erneuten Versuch weiterhin kein Button | Einstieg, Host, Versionsnummer und Fehler an den privaten Support geben. Keine Profile, Anmeldedaten oder bestehenden App-Rechte löschen. |

Ab Oberflächenversion **1.0.24.0** besitzt die SaaS-App den Button **Nach neuer Version suchen**. Er bestätigt den aktuellen Stand oder bietet **Jetzt aktualisieren** an. Letzteres lädt die gehostete App neu; offene Bearbeitungen müssen zuvor abgeschlossen werden. Der normale Kontaktbutton „Aktualisieren“ lädt nur Kontakte.

Die Paketversionen des Microsoft-365-ZIP und Outlook-XML können unverändert bleiben. Eine neue Oberflächenversion ist keine neue Paketversion. Der Updatebutton erneuert keine Einrichtungsskripte, Pakete oder Microsoft-Zustimmungen.

## Abnahme vor dem Abschalten der alten App

Outlook und Teams jeweils separat prüfen: richtige Organisation, Ziel-App, sichtbarer Updatebutton und erfolgreiche Versionsprüfung. Bei einem verfügbaren Update nach dem Neuladen erneut prüfen. Benötigte Fachfunktionen, bestehende Daten und Berechtigungen müssen ebenfalls geprüft werden. Dass beide Apps dieselben Exchange-Kontakte anzeigen, beweist noch keine Gleichheit erweiterter Kontaktakten oder anderer Ablagen.

Die alte SharePoint-App bleibt bis zur bestätigten Abnahme und geklärter Rückkehrmöglichkeit erhalten. Ihr späteres Entfernen ist eine eigene Entscheidung des Kundenadmins. Keine Geschäftsdaten während des Oberflächenwechsels löschen oder unaufgefordert kopieren.

**Prüfstand:** Der zentrale Versionskatalog und beide SaaS-Skriptdateien sind technisch geprüft; die Buttonzustände wurden isoliert im Browser getestet. Bei der anschließenden Prüfung der bestehenden lokalen Outlook-/Teams-Installation war noch die SPFx-App 1.0.23.0 geladen, ohne Button. Die vollständige Abnahme der neuen SaaS-App in einer angemeldeten Host-Sitzung und im Kundenmandanten bleibt offen.
