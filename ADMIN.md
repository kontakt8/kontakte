# k8 als Kundenadmin einrichten

Gehen Sie die Schritte von oben nach unten durch. Die Einrichtung beginnt mit **einem Pilotbenutzer**. Erst nach dem erfolgreichen Test weisen Sie die App weiteren Personen zu. Ihre Zugangsdaten geben Sie ausschließlich in Microsofts Anmeldedialogen ein.

Diese Anleitung beschreibt die öffentlich ausgelieferten Microsoft-365-Pakete und den am 24.12.2026 geprüften produktiven Exchange-Anwendungszugriff. **Schreibrechte bestehen aus drei Teilen:** funktion8 gibt den Mandanten frei; Ihr Admin berechtigt die k8-Anwendung für Exchange; der vorgesehene Mitarbeiter erhält `GAL.Editor`. Die App-Zuweisung in Teams/Outlook kommt zusätzlich dazu.

## Korrektur des Einrichtungsskripts

Die Mandantenpruefung verwendet die Mandanten-ID und das Administratorkonto aller verbundenen Exchange-Sitzungen; die nicht verlaesslich gelieferte Eigenschaft `ExternalDirectoryOrganizationId` wird nicht mehr vorausgesetzt. `New-MailContact` und `Remove-MailContact` werden aus `Mail Recipient Creation` abgeleitet.

Wenn Sie bereits eine aeltere Datei heruntergeladen haben, laden Sie das Skript mit Schritt 3.1 erneut und pruefen Sie die aktuelle Pruefsumme. Starten Sie danach in einem frischen PowerShell-7-Fenster wieder mit der Vorschau (Schritt 3.2). Bei abweichenden Bestandsrollen bleibt das Skript stehen; keine Rollen auf Verdacht loeschen.

## 1. Die drei Angaben bereitlegen

Öffnen Sie [Microsoft Entra](https://entra.microsoft.com/) mit dem Kundenadmin. Prüfen Sie oben rechts, dass Ihre eigene Organisation ausgewählt ist. Unter **Entra ID → Übersicht** kopieren Sie die **Mandanten-ID**. Diese besteht aus fünf Gruppen von Buchstaben/Ziffern, getrennt durch Bindestriche. Verwenden Sie nicht die Abonnement-ID aus Azure.

| Angabe | Woher? | Beispiel, durch eigene Angabe ersetzen |
| --- | --- | --- |
| Mandanten-ID | Entra ID → Übersicht → Mandanten-ID | `11111111-2222-3333-4444-555555555555` |
| Admin-Anmeldung | Ihr globales Microsoft-365-Administratorkonto | `admin@ihre-firma.de` |
| Pilot-Anmeldung | Aktiver interner Mitarbeiter mit Exchange Online | `kontaktpflege@ihre-firma.de` |

Die Pilot-Anmeldung ist der **Benutzerprinzipalname/Anmeldename** aus **Benutzer → Alle Benutzer → Benutzer auswählen**, nicht zwingend die Haupt-E-Mail-Adresse. Verwenden Sie für den Alltag vorzugsweise ein separates Konto ohne Administratorrolle.

Teilen Sie funktion8 Mandanten-ID und gewünschten Pilotbenutzer über Ihren vereinbarten privaten Kontaktweg mit. Lassen Sie die Freigabe für **k8**, ein verfügbares API-/Schreibkontingent und die passende Exchange-Organisationsbindung bestätigen. Falls dies bereits bestätigt ist, müssen Sie es nicht erneut beantragen. Ihre Microsoft-Zustimmungen ersetzen diese Anbieterfreigabe nicht.

**Ergebnis:** Sie kennen Zielmandant, Adminkonto und Pilotkonto; funktion8 hat die Anbieterfreigabe bestätigt.

## 2. PowerShell einmal vorbereiten

Verwenden Sie auf Ihrem Windows-Admin-PC **PowerShell 7.4 oder neuer**. Sie finden es im Startmenü als **PowerShell 7**. Falls es fehlt: [Microsofts Installationsanleitung](https://learn.microsoft.com/en-us/powershell/scripting/install/installing-powershell-on-windows). Windows PowerShell 5.1 ist für dieses Einrichtungsskript nicht vorgesehen.

Öffnen Sie ein neues PowerShell-7-Fenster und prüfen Sie die Version:

```powershell
$PSVersionTable.PSVersion
```

Installieren Sie einmalig die beiden Microsoft-Module für Ihr Benutzerkonto. Bestätigen Sie Rückfragen zur PowerShell Gallery nur, wenn als Quelle `PSGallery` angezeigt wird:

```powershell
Install-Module Microsoft.Graph.Authentication -Scope CurrentUser -Repository PSGallery
Install-Module ExchangeOnlineManagement -MinimumVersion 3.11.1 -Scope CurrentUser -Repository PSGallery
```

Verwenden Sie ein frisches Fenster ohne andere Exchange-Sitzungen. Falls Firmenrichtlinien die Modulinstallation oder Skriptausführung verbieten, lassen Sie genau diese Dateien von Ihrer IT freigeben. Ändern Sie dafür keine globale Ausführungsrichtlinie.

## 3. Die Rechte für einen Pilotbenutzer einrichten

### 3.1 Einrichtungsskript herunterladen und prüfen

Das [offen einsehbare Skript](scripts/Initialize-K8Customer.ps1) richtet die Rechte ein. Es installiert die Teams-/Outlook-Pakete nicht und bearbeitet oder löscht keine Kontakte. Es wird hier als PowerShell-Quelldatei bereitgestellt; es ist kein signierter Windows-Installer.

Führen Sie diesen Block in PowerShell aus. Er legt einen eigenen Arbeitsordner in Ihrem Benutzerverzeichnis an, lädt das Skript und prüft dessen Prüfsumme gegen den Installationskatalog:

```powershell
$Arbeitsordner = Join-Path $env:USERPROFILE 'k8-einrichtung'
New-Item -ItemType Directory -Force -Path $Arbeitsordner | Out-Null
Set-Location $Arbeitsordner
$Quelle = 'https://raw.githubusercontent.com/kontakt8/kontakte/main'
$Katalog = Invoke-RestMethod "$Quelle/install.json"
Invoke-WebRequest "$Quelle/scripts/Initialize-K8Customer.ps1" -OutFile './Initialize-K8Customer.ps1'
$Ist = (Get-FileHash './Initialize-K8Customer.ps1' -Algorithm SHA256).Hash
if ($Ist -ine $Katalog.setup.sha256) { throw 'Pruefsumme stimmt nicht. Datei nicht ausfuehren; erneut laden.' }
Get-Content './Initialize-K8Customer.ps1'
```

Prüfen Sie den angezeigten Quelltext beziehungsweise lassen Sie ihn gemäß Ihrer IT-Vorgaben prüfen. Das Skript meldet sich nur bei Microsoft Graph und Exchange Online an. Wenn Windows die zuvor geprüfte Datei wegen ihrer Herkunft blockiert, entsperren Sie ausschließlich diese Datei:

```powershell
Unblock-File './Initialize-K8Customer.ps1'
```

### 3.2 Drei Angaben eingeben und Vorschau starten

Die folgenden Abfragen warten jeweils auf Ihre Eingabe. Fügen Sie Ihre eigenen Angaben aus Schritt 1 ein:

```powershell
$Mandant = Read-Host 'Mandanten-ID Ihrer eigenen Organisation'
$Admin = Read-Host 'Anmeldename des Kundenadmins'
$Pilot = Read-Host 'Anmeldename des Pilotbenutzers'
./Initialize-K8Customer.ps1 -TenantId $Mandant -AdminUpn $Admin -EditorUpn $Pilot
```

Melden Sie sich in den Microsoft-Dialogen mit dem angegebenen **Kundenadmin** an. Graph und Exchange können getrennte Anmeldungen verlangen. Die Vorschau liest den Bestand, prüft beide Sitzungen auf die Mandanten-ID und zeigt den Plan. Sie verändert keine k8-Zuweisung. Die erstmalige Zustimmung zu den Leseberechtigungen des Microsoft-Graph-Verwaltungswerkzeugs ist ein eigener Microsoft-Anmeldeschritt.

**Erwartete letzte Meldung:** `VORSCHAU BEENDET. Keine k8-Zuweisung geaendert.` Bei einer Fehlermeldung zu Konto, Mandant, Rolle oder vorhandener Konfiguration zuerst [Schritt 7](#7-fehler-gezielt-beheben) verwenden. Fahren Sie nicht in einer anderen Organisation fort.

### 3.3 Einrichtung ausführen

Wenn Zielmandant und Pilot im Plan stimmen, wiederholen Sie den Aufruf mit `-Apply`:

```powershell
./Initialize-K8Customer.ps1 -TenantId $Mandant -AdminUpn $Admin -EditorUpn $Pilot -Apply
```

Microsoft fragt dabei gegebenenfalls nach zusätzlichen Verwaltungsberechtigungen für Microsoft Graph PowerShell. Diese benötigt der angemeldete Admin einmalig zum Einrichten von Unternehmensanwendungen, Zustimmungen und Rollenzuweisungen. Sie werden **nicht** der k8-Oberfläche oder dem Pilotbenutzer zugewiesen. Ihr Unternehmen kann die nicht mehr benötigte Zustimmung für das Verwaltungswerkzeug nach Abschluss nach eigener Richtlinie zurücknehmen.

Das Skript führt folgende Änderungen aus und liest sie anschließend zurück:

| Ziel | Änderung |
| --- | --- |
| k8 Frontend | Unternehmensanwendung bei Bedarf anlegen; `OrgContact.Read.All` und `access_as_user` für den konkreten Pilotbenutzer zustimmen. Vorhandene umfassendere Zustimmung wird genutzt; bestehende Scopes bleiben erhalten. |
| k8 Kontakt-API | Pilotbenutzer der App-Rolle `GAL.Editor` zuweisen. |
| k8 Kontakt-API → Exchange Online | Anwendungsberechtigung `Exchange.ManageAsApp` erteilen. Der Dienst arbeitet mit seiner Anwendungsidentität; der Mitarbeiter braucht keine Exchange-Adminrolle. |
| Exchange | Den Dienstprinzipal der k8-API in Ihrer Organisation registrieren und einer eigenen Rollengruppe mit sieben begrenzten Cmdlets zuweisen. Der Empfänger-Schreibbereich ist auf `MailContact` beschränkt. |

Die drei Exchange-Rollen heißen `k8-Kontakte-v1-Pflege`, `k8-Kontakte-v1-Anlegen` und `k8-Kontakte-v1-Domaenen`; die Rollengruppe heißt `k8-Kontakte-v1-Dienst`. Sie erhalten nur die benötigten Befehle und Parameter. Es werden keine Benutzer in **Organization Management** oder **Exchange Administrator** aufgenommen. Bereits vorhandene andere Anwendungsrechte und Rollen werden nicht entfernt; sie können den effektiven Zugriff der Anwendung zusätzlich erweitern und müssen bei einer bestehenden Installation separat geprüft werden.

**Achtung zur aktuellen Pilotrolle:** `GAL.Editor` erlaubt im öffentlich ausgelieferten API-Stand auch Löschungen. Sie ist keine Rolle „Bearbeiten ohne Löschen“. Vergeben Sie sie nur an entsprechend autorisierte Personen. Die neuere getrennte Rollenverwaltung aus dem Entwicklungsstand ist keine Voraussetzung dieser Anleitung.

**Erwartetes Ergebnis:** Eine Ausgabe mit `Kundenseitige Einrichtung zurueckgelesen; App-Schreibtest noch erforderlich`, Ihrer Mandanten-ID, dem Pilotkonto und `commands: 7`. Bewahren Sie `apiEnterpriseObjectId` und `exchangeOrganizationCandidates` intern auf. Übermitteln Sie funktion8 die passende primäre `*.onmicrosoft.com`-Organisationsdomäne, falls die Anbieterbindung noch bestätigt werden muss.

Das Skript erhält bestehende Zustimmungen und Benutzereinträge. Bei einer gleichnamigen abweichenden Exchange-Rolle oder Rollengruppe bricht es ab, statt fremde Konfiguration zu überschreiben. Ein Fehler kann nach bereits erledigten Teilschritten auftreten. Lesen Sie dann die Meldung und führen Sie zuerst erneut die Vorschau aus. Löschen Sie keine vorhandenen Rollen auf Verdacht.

## 4. App herunterladen und dem Pilotkonto zuweisen

### 4.1 Gewünschte Ansichten auswählen

| Ansicht | Download | Auswahl im Microsoft-365-Upload |
| --- | --- | --- |
| Persönliche App in Teams und unterstützten Outlook-Versionen | [k8-kontakte-microsoft365.zip](https://raw.githubusercontent.com/kontakt8/kontakte/main/pakete/k8-kontakte-microsoft365.zip) | **Teams-App** |
| Rechter Aufgabenbereich bei einer geöffneten E-Mail in Outlook | [k8-kontakte-outlook.xml](https://raw.githubusercontent.com/kontakt8/kontakte/main/pakete/k8-kontakte-outlook.xml) | **Office-Add-In** |

Für beide Ansichten laden Sie beide Dateien herunter. **ZIP nicht entpacken; XML nicht in ein ZIP umwandeln.** Versionen und Prüfsummen finden Sie in [install.json](install.json). Mit `Get-FileHash 'Pfad-zur-Datei' -Algorithm SHA256` können Sie einen Download prüfen.

### 4.2 Im eigenen Microsoft-365-Mandanten bereitstellen

1. Öffnen Sie [Microsoft 365 Admin Center](https://admin.microsoft.com/) mit dem Kundenadmin. Prüfen Sie erneut den Organisationsnamen.
2. Wählen Sie **Alle anzeigen → Einstellungen → Integrierte Apps → Benutzerdefinierte Apps hochladen**. Je nach Portalansicht ist „Alle anzeigen“ nicht nötig.
3. Wählen Sie den App-Typ aus der Tabelle und die zugehörige Datei. Prüfen Sie den Namen **k8 Kontakte** und Herausgeber **funktion8**.
4. Wählen Sie **Bestimmte Benutzer/Gruppen** und weisen Sie zunächst ausschließlich das in Schritt 3 verwendete Pilotkonto zu. Wählen Sie nicht „Gesamte Organisation“.
5. Prüfen und bestätigen Sie die vom Portal angezeigten Paketberechtigungen und schließen Sie die Bereitstellung ab. Falls ein Dialog zusätzliche, hier nicht beschriebene Verzeichnis- oder Exchange-Rechte verlangt, den genauen Wortlaut mit funktion8 prüfen.
6. Wiederholen Sie den Upload mit dem anderen App-Typ, wenn beide Ansichten gewünscht sind.
7. Öffnen Sie den App-Eintrag erneut und prüfen Sie unter **Benutzer/Zuweisungen**, dass das richtige Pilotkonto eingetragen und die App aktiviert ist.

Falls das ZIP in Ihrer Portalansicht nicht angeboten wird, können Sie die Teams-App über [Teams Admin Center](https://admin.teams.microsoft.com/) unter **Teams-Apps → Apps verwalten → Neue App hochladen** bereitstellen. Die Verfügbarkeit bleibt zunächst auf das Pilotkonto beschränkt; prüfen Sie je nach Mandantenumstellung die benutzerbezogene App-Verwaltung beziehungsweise die zugewiesene App-Berechtigungsrichtlinie. Das XML gehört weiterhin in **Integrierte Apps**. Eine Teams-Bereitstellung allein bestätigt die Outlook-Zuweisung nicht.

**Ergebnis:** Das Portal bestätigt die Bereitstellung und zeigt den Pilotbenutzer. Microsoft verteilt Änderungen zeitversetzt. Bei Office-Add-ins sind Wartezeiten bis 24–72 Stunden möglich; erneuter Upload beschleunigt das nicht. [Microsoft zur Bereitstellung](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/manage-deployment-of-add-ins)

## 5. Mit dem normalen Pilotkonto prüfen

Nutzen Sie ein Browserprofil, das mit dem **Pilotbenutzer** angemeldet ist. Bleiben Sie nicht versehentlich im Adminprofil. Verwenden Sie zunächst [Teams Web](https://teams.microsoft.com/) oder [Outlook Web](https://outlook.office.com/).

1. In Teams unter **Apps** nach **k8 Kontakte** suchen und öffnen. Bei Bedarf die App mit Rechtsklick anheften. Die persönliche App kann im unterstützten neuen Outlook unter **Weitere Apps** erscheinen. Für den rechten Aufgabenbereich eine E-Mail im zugewiesenen Postfach öffnen und **Apps → k8 Kontakte** wählen.
2. Prüfen Sie den angezeigten Organisationsnamen. Suchen Sie einen bereits bekannten externen Firmenkontakt. Interne Mitarbeiterpostfächer und persönliche Outlook-Kontakte sind andere Objekttypen.
3. Legen Sie einen eindeutig benannten Testkontakt an, beispielsweise `K8-Installationstest-2026-12-24`. Verwenden Sie eine von Ihrem Unternehmen kontrollierte externe Testadresse **außerhalb aller akzeptierten Domänen Ihres Mandanten**. Die App sendet dadurch keine E-Mail. Verwenden Sie keine echten Kundendaten für diesen Test.
4. Speichern Sie, laden Sie die Kontaktliste neu und öffnen Sie denselben Kontakt wieder. Eine Erfolgsmeldung allein genügt nicht. Bei verzögerter Exchange-Rücklesung warten und erneut laden; nicht mehrfach auf „Neu“ klicken.
5. Ändern Sie beispielsweise den Firmennamen in `K8-Test erfolgreich`, speichern Sie und prüfen Sie nach erneutem Öffnen den Wert.
6. Löschen Sie ausschließlich diesen selbst angelegten Testkontakt, bestätigen Sie den Löschdialog und prüfen Sie, dass er nach erneutem Laden nicht mehr gefunden wird.
7. Bestätigen Sie funktion8 über den privaten Kontaktweg: Zielmandant, Pilotkonto, verwendete Ansicht sowie Lesen, Anlegen, Ändern und Bereinigen erfolgreich oder den genauen fehlerhaften Schritt.

**Fertig ist die Einrichtung erst, wenn die Schritte im tatsächlichen Kundenmandanten erfolgreich waren.** Die Ausgabe des Skripts bestätigt die Kundenkonfiguration, keine Microsoft-365-Paketzuweisung, Anbieterfreigabe oder erfolgreiche Clientausführung.

## 6. Weitere Bearbeiter oder Zugriff entziehen

Für einen weiteren Bearbeiter öffnen Sie erneut PowerShell 7, gehen mit `Set-Location (Join-Path $env:USERPROFILE 'k8-einrichtung')` in den Arbeitsordner, setzen Mandant/Admin und geben den neuen Anmeldenamen ein:

```powershell
$Mandant = Read-Host 'Mandanten-ID Ihrer eigenen Organisation'
$Admin = Read-Host 'Anmeldename des Kundenadmins'
$Pilot = Read-Host 'Anmeldename des weiteren Bearbeiters'
./Initialize-K8Customer.ps1 -TenantId $Mandant -AdminUpn $Admin -EditorUpn $Pilot
./Initialize-K8Customer.ps1 -TenantId $Mandant -AdminUpn $Admin -EditorUpn $Pilot -Apply
```

Weisen Sie ihm anschließend auch die gewünschten Pakete unter **Integrierte Apps** zu und prüfen Sie die Nutzung mit seinem normalen Konto. Das Skript verwendet vorhandene k8-Rollen erneut und erhält andere Mitglieder. Reine Lesekonten benötigen keine `GAL.Editor`-Rolle; prüfen Sie die reine Lesefunktion separat. Die Anleitung automatisiert bewusst den vollständigen Bearbeiterpilot.

**Bearbeiterrecht entziehen:** In [Entra → Unternehmensanwendungen](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/EnterpriseAppsMenuBlade/~/AllApps) die k8-Kontakt-API anhand der App-ID `90a1065f-11e3-455d-be51-b147bb3bc4d1` suchen. Unter **Benutzer und Gruppen** die `GAL.Editor`-Zuweisung des betroffenen Benutzers entfernen. Bereits ausgestellte Tokens können bis zur Erneuerung weiter gelten. Bei sofortigem Sperrbedarf funktion8 um die zentrale k8-Sperre des Mandanten bitten; diese betrifft alle Nutzer des Mandanten. Den tatsächlichen Rechteentzug anschließend prüfen.

**Pilot vollständig beenden:** Zusätzlich die Paketzuweisungen für das Pilotkonto entfernen. Individuelle Pilotzustimmungen bei Bedarf über Ihre IT zurücknehmen. Entfernen Sie Exchange-Dienstrechte nur bei Beendigung des gesamten k8-Dienstes und nach Prüfung anderer Nutzer. Die Kontakte bleiben bei Deinstallation in Ihrem Exchange erhalten.

## 7. Fehler gezielt beheben

| Beobachtung | Konkreter nächster Schritt |
| --- | --- |
| „Falsche Microsoft-Graph-Anmeldung“ oder falsche Exchange-Sitzung | PowerShell-Fenster schließen, neues PowerShell 7 öffnen und den Aufruf mit dem Kundenadmin wiederholen. Organisation mit Schritt 1 vergleichen. |
| Fehler bei `New-ManagementRole`, `Get-ManagementRoleEntry` oder Rollenverwaltung | Kundenadmin benötigt in Exchange **Role Management**. In [Exchange Admin Center](https://admin.exchange.microsoft.com/) unter **Rollen → Administratorrollen** die eigene Zuständigkeit durch den berechtigten Exchange-Admin prüfen lassen. Eine globale Rolle kann nach Aktivierung eine neue Anmeldung benötigen. |
| Vorhandene k8-Rolle oder Schreibbereich weicht ab | Keine bestehenden Rollen löschen. Meldung und betroffenen Objektnamen an funktion8/IT geben. Das Skript verändert abweichende Bestandskonfiguration absichtlich nicht. |
| Skript nach einem Fehler teilweise eingerichtet | Vorschau erneut ausführen. Eine unvollständig angelegte Rolle wird als Abweichung erkannt; funktion8/IT prüft sie vor der Fortsetzung. Andere Kundenrollen bleiben erhalten. |
| `Exchange.ManageAsApp` oder `GAL.Editor` fehlt | App-IDs unten vergleichen. Nicht ähnliche Anwendungen auswählen. Den Fehler an funktion8 melden. |
| k8 erscheint nicht | Im eigenen Admin Center Pakettyp, Pilotzuweisung und Aktivierung prüfen; Client neu öffnen und Verteilung abwarten. XML und ZIP haben unterschiedliche App-IDs. |
| „Mandant oder Produkt nicht freigeschaltet“ | funktion8 prüft Mandanten-ID, aktiven Mandanten, k8-Freigabe und Kontingente. Eine Microsoft-Adminrolle behebt dies nicht. |
| Kontakte sichtbar, Bearbeiten fehlt oder API meldet 403 | `GAL.Editor` am **API-Dienstprinzipal** des Kundenmandanten prüfen, mit dem richtigen Pilotkonto erneut anmelden. Paketzuweisung allein vergibt diese Rolle nicht. |
| Exchange-Anwendungsberechtigung, Verbindung oder Cmdlets fehlen | Skriptausgabe, Exchange-Dienstprinzipal, sieben Rollenbefehle und `Exchange.ManageAsApp` prüfen. funktion8 prüft zusätzlich die Anwendungsidentität und primäre `*.onmicrosoft.com`-Organisationsbindung. Kein Benutzerkennwort und kein Kundenzertifikat an funktion8 senden. |
| Neue Kontaktadresse wird abgelehnt | Eine externe Testadresse außerhalb der akzeptierten eigenen Domänen wählen. Synchronisierte Kontakte können schreibgeschützt sein. |
| „Nutzungslimit erreicht“ | funktion8 prüft Tages-/Monatskontingente. Erneute Schreibversuche können ebenfalls Kontingent verbrauchen. |
| NVIDIA- oder anderer Unternehmens-Netzwerkfilter zeigt eine Sperrseite | Die angezeigte konkrete Zieladresse durch Ihre eigene IT prüfen lassen. Teams lädt die Weboberfläche ebenfalls über das Netzwerk. Die funktion8-Verwaltungsadresse ist keine Voraussetzung für die Kundeninstallation. |

## Technische Referenz und Prüfumfang

| Komponente | Application-/Manifest-ID |
| --- | --- |
| k8 Frontend | `44cb7bcc-4372-4178-8fb0-ff11c9f09cb1` |
| k8 Kontakt-API | `90a1065f-11e3-455d-be51-b147bb3bc4d1` |
| Microsoft-365-Paket, Version 1.0.3 | `d281510c-5077-470b-a73f-961a82b32062` |
| Outlook-XML, Version 1.0.1.0 | `48233aea-59de-4780-9024-c9d85af10678` |

Der aktuelle Cloud-Datenpfad nutzt **`Exchange.ManageAsApp` als Anwendungsberechtigung** und eine begrenzte Exchange-Rollengruppe der Anwendung. Die frühere Anweisung, dem Benutzer delegiertes `Exchange.Manage` und eine Exchange-Rollengruppe zu geben, ist für diesen Stand ersetzt. Die benötigten sieben Cmdlets sind `Get-MailContact`, `Get-Contact`, `New-MailContact`, `Set-Contact`, `Set-MailContact`, `Remove-MailContact` und `Get-AcceptedDomain`.

Grundlage des Abgleichs: produktives API-Deployment `fc9aa918-f27c-4c8f-8404-0507d6e47959`, am 24.12.2026 gelesen. Die neue Anleitung und das Einrichtungsskript wurden lokal geprüft. Eine vollständige Kundenabnahme einschließlich Microsoft-Dialogen, Exchange-Einrichtung und Schreiben im zweiten Mandanten steht noch aus. Bestehende Paketbytes und deren Prüfsummen bleiben unverändert. Neuere lokale Entwicklungsfunktionen sind hier nicht als produktiv vorausgesetzt.

Microsoft-Referenzen: [Graph-Zustimmungen gezielt verwalten](https://learn.microsoft.com/en-us/graph/permissions-grant-via-msgraph) · [App-Rollenzuweisung](https://learn.microsoft.com/en-us/graph/api/serviceprincipal-post-approleassignedto) · [Exchange-Anwendungszugriff mit eigener Rollengruppe](https://learn.microsoft.com/en-us/powershell/exchange/app-only-auth-powershell-v2) · [Exchange-Schreibbereich](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/new-managementscope) · [Exchange-Rolleneinträge begrenzen](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/set-managementroleentry)
