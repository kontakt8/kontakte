# Seufert-Funk: alte Kontakte-Apps aufräumen

Diese Anleitung richtet sich an den Microsoft-365-Administrator von Seufert-Funk. Sie gilt auch für funktion8 und andere Kunden. Sie müssen die frühere Entwicklung nicht kennen. Prüfen Sie nur, welche der unten **eindeutig bezeichneten** Apps in Ihrer eigenen Organisation vorhanden sind. Eine nicht vorhandene App muss nicht entfernt werden.

**Ziel:** Es bleibt die Kontakte-SPFx-App im eigenen SharePoint. Die zusätzlich bereitgestellten Azure-Oberflächen werden entfernt. Eine alte SPFx-Version wird durch das neue GitHub-Paket ersetzt.

Die zusätzliche Anbieteroberfläche unter `/saas/` ist stillgelegt; ihre 38 statischen Dateien sind entfernt. Alte Links dorthin können deshalb „nicht gefunden“ anzeigen. Das ist kein Grund, diese alte App erneut zu installieren. Verwenden Sie nach der Bereinigung die SPFx-App im eigenen SharePoint.

## 1. Die Einträge unterscheiden

App-Namen allein reichen nicht; sie können mehrfach vorkommen. Vergleichen Sie die App-/Manifest-ID in den Details des Verwaltungsportals. Bei Graph-Abfragen ist die Manifest-ID `externalId`; die interne Katalog-ID `id` ist etwas anderes und wird nicht zwischen Mandanten kopiert.

| Eintrag | Eindeutige Identität | Was tun? |
| --- | --- | --- |
| Zusätzliche Azure-App, meist **k8 Kontakte** | Teams-/M365-Manifest-ID **`d281510c-5077-470b-a73f-961a82b32062`**; Startadresse endet auf `/saas/personal.html` | Aus Benutzerinstallation und Organisationskatalog entfernen, falls vorhanden. |
| Zusätzliches Outlook-Mail-Add-In, meist **k8 Kontakte** | Office-Add-In-ID **`48233aea-59de-4780-9024-c9d85af10678`**; Startadresse endet auf `/saas/mail.html` | Aus der zentralen Office-Add-In-Bereitstellung entfernen, falls vorhanden. Dies ist das rechte Zusatzfenster bei einer E-Mail. |
| Älteres separates Outlook-Mail-Add-In **funktion8 Kontakte/Firmenadressbuch** | Office-Add-In-ID **`cf04ae40-cc9c-42af-b390-13a8444ca878`**; älterer Einstieg `/outlook/taskpane` | Ebenfalls nach Schritt 3 entfernen, falls vorhanden. Dieser separate E-Mail-Aufgabenbereich ist nicht die SPFx-App. Bei funktion8 war zuletzt Version 1.1.9.0 installiert. |
| **Kontakte/Firmenadressbuch als SPFx** | SharePoint-Lösungs-ID **`89e91a9e-9dab-41bb-be87-d8b4fed73fe3`**; Komponenten-ID **`e0a27dbd-1352-45a5-aa40-8a4f4a53174a`** | Behalten und durch `firmenadressbuch.sppkg` aus GitHub aktualisieren. |
| Teams-/Outlook-Eintrag der SPFx-App | Manifest-ID **`74a38712-b342-4f96-8702-54c563656933`**; Startadresse im eigenen `*.sharepoint.com` | Behalten und mit dem SharePoint-Paket synchronisieren. |
| **GAL Desk funktion8**, die Kontakt-API | Entra-Anwendungs-ID **`90a1065f-11e3-455d-be51-b147bb3bc4d1`** | Behalten. Diese Anwendung wird auch für SPFx gebraucht. |

Die beiden alten Azure-Oberflächen beginnen mit `https://stgaldeskfunktion8api.z1.web.core.windows.net/saas/`. Entfernen Sie keine beliebige Microsoft-Kontakte-/Personen-App aufgrund eines ähnlichen Namens.

## 2. Alte zusätzliche Teams-/M365-App entfernen

1. Öffnen Sie [Microsoft 365 Admin Center](https://admin.microsoft.com/) → **Alle anzeigen → Einstellungen → Integrierte Apps** mit dem Administrator **Ihres Kundenmandanten**. Prüfen Sie oben rechts die Organisation.
2. Öffnen Sie den bisherigen k8-Kontakte-Eintrag. Bestätigen Sie die Manifest-ID `d281510c-5077-470b-a73f-961a82b32062`. Bei einer anderen ID nicht diesen Eintrag löschen.
3. Entfernen Sie die Bereitstellung dieser App über **App entfernen / Entfernen** und bestätigen Sie den betroffenen alten Eintrag. Das ist die App-Bereitstellung, keine Kontaktlöschung. Falls hier nur der Teams-Eintrag verwaltet wird, fahren Sie im Teams Admin Center fort.
4. Öffnen Sie [Teams Admin Center](https://admin.teams.microsoft.com/) → **Teams-Apps → Apps verwalten**. Suchen Sie k8 Kontakte, prüfen Sie dieselbe Manifest-ID und entfernen/löschen Sie die benutzerdefinierte App aus dem Organisationskatalog. Falls sie nach Schritt 3 bereits fehlt, ist nichts weiter zu löschen. Fehlt die Löschoption, prüfen Sie die erforderliche Adminrolle bzw. den Verwaltungsort der benutzerdefinierten App; löschen Sie nicht ersatzweise eine andere App.
5. Entfernen Sie einen noch vorhandenen Pin dieser alten App aus der betroffenen App-Einrichtungsrichtlinie, ohne andere App-Pins zu ändern.
6. Der Pilot öffnet **Teams → Apps → Ihre Apps verwalten** bzw. das Kontextmenü des alten App-Symbols und wählt für diesen alten Eintrag **Deinstallieren**. In Outlook unter **Apps → Apps verwalten/Ihre Apps** ebenfalls einen noch vorhandenen persönlich installierten alten Eintrag entfernen. Nach zentraler Entfernung kann der Eintrag zunächst noch sichtbar sein; den Host schließen und erneut öffnen.

**Meldung „vom Administrator vorinstalliert“ / `explicitly preinstalled by the tenant admin`:** Der normale Benutzer kann diese Zuweisung nicht selbst entfernen. Zuerst muss der Admin die zentrale Bereitstellung des exakt identifizierten Alt-Eintrags entfernen. Danach erneut prüfen; keine Berechtigungen erweitern und nicht die neue SPFx-App deinstallieren.

Nur ein Symbol zu lösen oder das App-Fenster zu schließen entfernt die zentrale Bereitstellung nicht. Es sind Organisationskatalog und betroffene Benutzeransichten zu prüfen.

## 3. Altes zusätzliches Outlook-Mail-Add-In entfernen

1. Öffnen Sie [Microsoft 365 Admin Center](https://admin.microsoft.com/) → **Einstellungen → Integrierte Apps**. Je nach Portal finden Sie ältere Office-Add-Ins über den Link **Add-Ins**.
2. Öffnen Sie das k8-Kontakte-Office-Add-In und prüfen Sie die ID `48233aea-59de-4780-9024-c9d85af10678`. Es stammt aus der früheren Datei `k8-kontakte-outlook.xml`. Prüfen Sie zusätzlich, ob der ältere separate Aufgabenbereich **funktion8 Kontakte/Firmenadressbuch**, ID `cf04ae40-cc9c-42af-b390-13a8444ca878`, vorhanden ist. Führen Sie die folgenden Schritte für jeden tatsächlich vorhandenen dieser beiden Alt-Einträge aus.
3. Wählen Sie für genau dieses Add-In **Entfernen** und bestätigen Sie die Entfernung der Bereitstellung.
4. Wurde es zusätzlich vom Benutzer selbst installiert, entfernt dieser es in Outlook über **Apps → Apps verwalten/Weitere Apps → Meine Add-Ins**. Die Bezeichnung hängt vom Outlook-Host ab. Entfernen Sie nur das Add-In mit der bestätigten ID.
5. Outlook schließen und erneut öffnen. Das alte Azure-Mail-Zusatzfenster soll nicht mehr angeboten werden. Die neue SPFx-App ist die eigenständige Kontakte-Ansicht und ersetzt nicht die Outlook-eigene Personenansicht.

Microsoft dokumentiert die [Verwaltung von Office-Add-Ins](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/manage-deployment-of-add-ins). Portaltexte können sich unterscheiden; die IDs oben bleiben das Entscheidungskriterium.

## 4. Alte lokale Downloads entsorgen

Löschen Sie nach der Identitätsprüfung die selbst heruntergeladenen Dateien **`k8-kontakte-microsoft365.zip`** und **`k8-kontakte-outlook.xml`**, sofern sie die oben genannten Alt-IDs enthalten. Verwenden Sie sie nicht erneut. Entfernen Sie selbst angelegte Lesezeichen/Verknüpfungen auf `/saas/personal.html` und `/saas/mail.html`. Der neue Einstieg ist ausschließlich [die SPFx-Anleitung](SPFX-ADMIN.md).

Bereits eingerichtete Exchange-Rollen, `GAL.Editor`, API-Zustimmungen und die API-Unternehmensanwendung nicht auf Verdacht löschen. Sie sind Dienstberechtigungen und werden teilweise weiterhin benötigt. Die Entra-Anwendung `44cb7bcc-4372-4178-8fb0-ff11c9f09cb1` gehörte zur früheren Oberflächenanmeldung und ist für die neue native SPFx-Anmeldung nicht nötig; eine Entfernung daraus erst nach Prüfung etwaiger weiterer nutzender Apps durch den Admin vornehmen. Es werden keine gemeinsam genutzten Entra-Anwendungen pauschal gelöscht.

## 5. SPFx über GitHub installieren bzw. aktualisieren

Fahren Sie mit [SPFX-ADMIN.md](SPFX-ADMIN.md) fort. Laden Sie das dort verlinkte Paket herunter, prüfen Sie die SHA-256-Prüfsumme und laden Sie es **in den eigenen SharePoint-App-Katalog**. Bei vorhandenem SPFx-Eintrag ersetzen Sie das Paket unter derselben Lösungs-ID. Eine vorherige Deinstallation wäre unnötig.

## 6. Ergebnis kontrollieren

- Die drei Alt-IDs aus Schritt 1 stehen nicht mehr als bereitgestellte Zusatz-Apps im Kundenmandanten. Falls sie nie installiert waren: intern „nicht vorhanden“ festhalten, nicht nachinstallieren.
- In Teams und Outlook gibt es für diese Bereitstellung nur noch den vorgesehenen Kontakte-SPFx-Einstieg mit Manifest-ID `74a38712-b342-4f96-8702-54c563656933`.
- SharePoint zeigt Version **1.0.26.0**; die Oberfläche öffnet aus dem eigenen SharePoint, lädt die erwarteten Kontakte und bietet **Nach neuer Version suchen**.
- Beide Hosts separat prüfen. „Deinstallation abgeschlossen“, „neu installiert“, „Kontakte geladen“ und „Updatecheck erfolgreich“ sind unterschiedliche Prüfschritte.

Bei einer nicht zuordenbaren App übermitteln Sie funktion8 privat **Name, App-ID, Portal und Fehlermeldung**. Veröffentlichen Sie keine Mandanteninformationen, Kontaktinhalte oder Tokens in einem öffentlichen GitHub-Issue. Diese Anleitung behauptet nicht, dass die Bereinigung im Seufert-Funk-Mandanten bereits durchgeführt oder geprüft wurde.
