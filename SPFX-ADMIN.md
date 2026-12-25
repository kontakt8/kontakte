# Kontakte im eigenen SharePoint installieren oder aktualisieren

Diese Anleitung gilt gleichermaßen für funktion8 und Seufert-Funk. **Die Oberfläche läuft als SPFx-App im eigenen SharePoint-Online-Mandanten.** Jede Organisation installiert dasselbe GitHub-Paket selbst. Ein Update bei funktion8 aktualisiert keine Kundeninstallation.

**Aktueller Paketstand: 1.0.26.0.** Build und 137 lokale Tests sind bestanden. Die Installation aus dem GitHub-Download sowie das Laden der Firmenkontakte und der Updatecheck wurden bei funktion8 in Outlook Web und Teams Web erfolgreich geprüft. Das ist eine Pilotbereitstellung, keine bestätigte Kundenabnahme. Ein vollständiger neuer Schreibtest ist damit nicht behauptet. [Maschinenlesbarer Prüfnachweis](spfx-validation.json).

## 1. Organisation und Rechte prüfen

Öffnen Sie [Microsoft Entra](https://entra.microsoft.com/) mit dem Administrator **Ihrer eigenen Organisation**. Unter Entra ID → Übersicht finden Sie die Mandanten-ID. Notieren Sie intern diese ID, den Admin-Anmeldenamen und den Anmeldenamen eines Pilotbenutzers mit Exchange Online. Lokale Windows-Adminrechte reichen nicht.

Sie benötigen einen SharePoint-Administrator für den App-Katalog, einen globalen Administrator für die API-Zustimmungen und für die einmalige Exchange-Einrichtung die Exchange-Rolle Role Management. Bei zeitlich aktivierten Rollen zuerst die Rolle aktivieren. Verwenden Sie für den Alltag ein normales Pilotkonto.

Lassen Sie funktion8 über den vereinbarten privaten Kontaktweg bestätigen: eigener Mandant für k8 aktiviert, richtige Exchange-Organisationsbindung, verfügbares API-/Schreibkontingent und später die Freigabe des tatsächlichen SPFx-Anmeldeclients. Eine bereits bestätigte Mandantenfreigabe muss nicht neu beantragt werden.

## 2. Bisherige Zusatz-Apps entfernen

Führen Sie zuerst die [Aufräumanleitung für Seufert-Funk und andere Kunden](AUFRAEUMEN.md) aus. Sie enthält die eindeutigen IDs der überholten Azure-Apps. Eine bereits vorhandene **SPFx-App wird aktualisiert, nicht vorher deinstalliert**. Kontakte, SharePoint-Listen und die Kontakt-API bleiben bestehen.

## 3. Dienstrechte einmalig einrichten oder prüfen

Falls die Dienstrechte bereits erfolgreich eingerichtet wurden, müssen sie nicht gelöscht oder neu angelegt werden. Mit dem folgenden Skript können Sie den bestehenden Stand prüfen. Es erhält bestehende Rollen und bricht bei widersprüchlichen gleichnamigen Rollen ab.

Verwenden Sie PowerShell 7.4 oder neuer, ein frisches Fenster und diese Module:

```powershell
Install-Module Microsoft.Graph.Authentication -Scope CurrentUser -Repository PSGallery
Install-Module ExchangeOnlineManagement -MinimumVersion 3.11.1 -Scope CurrentUser -Repository PSGallery
```

Laden und prüfen Sie das öffentlich einsehbare Einrichtungsskript:

```powershell
$Arbeitsordner = Join-Path $env:USERPROFILE 'kontakt8-installation'
New-Item -ItemType Directory -Force -Path $Arbeitsordner | Out-Null
Set-Location $Arbeitsordner
$Quelle = 'https://raw.githubusercontent.com/kontakt8/kontakte/main'
$Katalog = Invoke-RestMethod "$Quelle/spfx-install.json"
Invoke-WebRequest "$Quelle/scripts/Initialize-K8SpfxCustomer.ps1" -OutFile './Initialize-K8SpfxCustomer.ps1'
if ((Get-FileHash './Initialize-K8SpfxCustomer.ps1' -Algorithm SHA256).Hash -ine $Katalog.setup.sha256) {
    throw 'Pruefsumme falsch. Nicht ausfuehren.'
}
Get-Content './Initialize-K8SpfxCustomer.ps1'
```

Prüfen Sie den Quelltext gemäß Ihren IT-Vorgaben. Falls Windows die geprüfte Datei blockiert, entsperren Sie ausschließlich diese Datei mit `Unblock-File './Initialize-K8SpfxCustomer.ps1'`. Ändern Sie keine globale Ausführungsrichtlinie.

```powershell
$Mandant = Read-Host 'Mandanten-ID der eigenen Organisation'
$Admin = Read-Host 'Anmeldename des eigenen globalen Administrators'
$Pilot = Read-Host 'Anmeldename des Pilotbenutzers'
./Initialize-K8SpfxCustomer.ps1 -TenantId $Mandant -AdminUpn $Admin -EditorUpn $Pilot
# Nur wenn Zielmandant und Vorschau stimmen:
./Initialize-K8SpfxCustomer.ps1 -TenantId $Mandant -AdminUpn $Admin -EditorUpn $Pilot -Apply
```

Melden Sie sich ausschließlich in Microsofts Dialogen mit dem angegebenen Kundenadmin an. Die Vorschau verändert keine k8-Zuweisung; eine Microsoft-Zustimmung für das Verwaltungswerkzeug ist ein eigener Anmeldeschritt. `-Apply` richtet die API-Unternehmensanwendung, `GAL.Editor` nur für den Pilot, `Exchange.ManageAsApp` und die begrenzten Exchange-Rollen ein. **GAL.Editor erlaubt im aktuellen Dienst auch Kontaktlöschungen.** Der Dienst erhält sieben Cmdlets mit einem auf `MailContact` beschränkten Empfänger-Schreibbereich. Bestehende zusätzliche Rechte werden nicht entfernt und können den effektiven Zugriff erweitern.

Das SPFx-Skript legt keine separate Azure-Oberflächenanwendung an. Es installiert kein SPFx-Paket, genehmigt keine SharePoint-API-Anfragen und weist keine Teams-App zu. Bewahren Sie seine Ergebnisdaten intern auf; Kontakte und Tokens gehören nicht in öffentliche Issues.

## 4. Genau das GitHub-Paket herunterladen

**[firmenadressbuch.sppkg – Version 1.0.26.0 herunterladen](https://github.com/kontakt8/kontakte/releases/download/spfx-v1.0.26.0/firmenadressbuch.sppkg)** · [Release](https://github.com/kontakt8/kontakte/releases/tag/spfx-v1.0.26.0) · [Version und SHA-256](spfx-install.json).

Auch funktion8 verwendet für die eigene Installation diesen Download. Kein lokaler Sonderbuild und keine manuell angepasste Kundendatei. Laden Sie die Datei mit dem folgenden Block im Arbeitsordner aus Schritt 3 herunter:

```powershell
$Katalog = Invoke-RestMethod 'https://raw.githubusercontent.com/kontakt8/kontakte/main/spfx-install.json'
Invoke-WebRequest $Katalog.package.downloadUrl -OutFile './firmenadressbuch.sppkg'
if ((Get-FileHash './firmenadressbuch.sppkg' -Algorithm SHA256).Hash -ine $Katalog.package.sha256) {
    throw 'Paketpruefsumme falsch. Nicht hochladen.'
}
$Katalog.release.version
```

Datei **nicht entpacken und nicht umbenennen**. Die Dateiendung muss `.sppkg` sein; eine gespeicherte GitHub-Webseite ist kein Installationspaket.

## 5. Im eigenen SharePoint bereitstellen

1. Öffnen Sie [SharePoint Admin Center](https://admin.microsoft.com/sharepoint). Prüfen Sie den Organisationsnamen.
2. Öffnen Sie **Weitere Funktionen → Apps → Öffnen → Apps verwalten**. Je nach Portal gelangen Sie direkt zu Apps verwalten. Verwenden Sie den **Mandanten-App-Katalog** Ihrer Organisation, nicht eine fremde SharePoint-Adresse. Ist kein App-Katalog vorhanden, richten Sie ihn als SharePoint-Admin zuerst ein.
3. Wählen Sie **Hochladen** und die geprüfte `firmenadressbuch.sppkg`.
4. Bei einer vorhandenen Firmenadressbuch-/Kontakte-SPFx-App bestätigen Sie das Ersetzen des Pakets. Die Lösungs-ID muss `89e91a9e-9dab-41bb-be87-d8b4fed73fe3` bleiben. Löschen Sie die vorhandene App nicht vorher.
5. Prüfen Sie Herausgeber, angezeigte API-Anforderungen und Version **1.0.26.0**. Bestätigen Sie Bereitstellen/Aktivieren. Das Paket unterstützt die mandantenweite Bereitstellung ohne Installation auf jeder einzelnen Site. Die spätere Benutzerzuweisung für Teams/Outlook erfolgt getrennt.
6. Öffnen Sie die Paketdetails erneut: Version **1.0.26.0**, gültiges Paket und bereitgestellt müssen bestätigt sein. Ein erfolgreicher Dateiupload allein reicht nicht.

## 6. API-Zugriff genehmigen und Dienstfreigabe bestätigen

Öffnen Sie im **SharePoint Admin Center → Erweitert → API-Zugriff**. Genehmigen Sie als globaler Administrator ausschließlich die folgenden zu diesem Paket gehörenden Anforderungen; lassen Sie fremde Anforderungen unverändert:

| Ressource | Delegierte Berechtigung | Zweck |
| --- | --- | --- |
| Microsoft Graph | `OrgContact.Read.All` | Firmenkontakte lesen |
| Microsoft Graph | `Contacts.Read` | Eigene Kontakte lesen |
| Microsoft Graph | `Contacts.ReadWrite` | Eigene Kontakte bearbeiten |
| GAL Desk funktion8 | `access_as_user` | Kontakt-API im Benutzerkontext aufrufen |

SPFx verwendet hierfür SharePoints gemeinsamen Erweiterungsclient. Diese Zustimmung ist nicht auf die Kontakte-App oder den Pilotbenutzer beschränkt; berücksichtigen Sie das bei der Freigabe weiterer SPFx-Lösungen. Die Kontakt-API prüft zusätzlich Mandant, freigegebenen Client, Benutzer und Rolle.

Falls `GAL Desk funktion8` fehlt: zuerst die API-Unternehmensanwendung mit Schritt 3 einrichten und danach Paketbereitstellung/API-Zugriff erneut prüfen. Keine ähnlich benannte Ressource auf Verdacht freigeben.

Lassen Sie funktion8 die **tatsächliche Anwendungs-ID des SharePoint-Erweiterungsclients** aus Ihrem Mandanten bestätigen und im bestehenden Kontakt-API-Vertrauenssatz ergänzen. Der Entra-Anzeigename lautet `SharePoint Online Web Client Extensibility`; die Anwendungs-ID ist nicht seine Objekt-ID. Der Kunde braucht dafür keine Zugangsdaten des Anbieters. Bestehende vertrauenswürdige Clients bleiben erhalten. Ohne diese serverseitige Freigabe kann die Oberfläche installiert sein, während der API-Zugriff abgewiesen wird.

Teilen Sie funktion8 dafür zusätzlich die **eigene SharePoint-Hauptadresse** mit, zum Beispiel `https://ihreorganisation.sharepoint.com` (aus dem eigenen Mandanten ablesen, nicht raten). Lassen Sie ausdrücklich bestätigen, dass auch dieser Browser-Ursprung für den Kontaktdienst freigegeben ist. Nur die Microsoft-Zustimmungen reichen für den API-Zugriff nicht.

**Anbieterseitige Prüfung für funktion8:** Den tatsächlichen Kunden-Ursprung sowohl in Azure-Functions-CORS als auch in der erlaubten Ursprungsliste des API-Dienstes berücksichtigen. Für den nativen SPFx-Zugriff muss die eigene Kunden-Mandanten-ID über die reguläre Mandantenkonfiguration auf die richtige Exchange-Organisation auflösbar sein; eine bloße Freischaltung des früheren SaaS-Einstiegs ersetzt diese Konfiguration nicht. Mandant, Rolle und Kontingent weiterhin serverseitig prüfen. Keine Wildcard-Freigabe anstelle des konkreten Kunden-Ursprungs setzen. Bei einer fehlenden Freigabe ist die Kundeninstallation noch nicht vollständig.

## 7. Teams und Outlook bereitstellen

1. Wählen Sie das bereitgestellte Paket im SharePoint-App-Katalog und **Mit Teams synchronisieren / Zu Teams hinzufügen**. Das Paket enthält das passende Teamsmanifest; SharePoint übernimmt den Mandantenbezug.
2. Öffnen Sie [Teams Admin Center](https://admin.teams.microsoft.com/) → **Teams-Apps → Apps verwalten**. Prüfen Sie Kontakte, Version **1.0.26** und die Manifest-ID `74a38712-b342-4f96-8702-54c563656933`.
3. Erlauben und installieren/zuweisen Sie die App zunächst nur für das benannte Pilotkonto. Je nach Verwaltungsmodell erfolgt die Benutzerzuweisung dort oder in [Microsoft 365 Admin Center → Einstellungen → Integrierte Apps](https://admin.microsoft.com/). Bestehende Benutzer/Gruppen nicht eigenmächtig erweitern.
4. Öffnen Sie als Pilot in Teams Web **Apps → Für Ihre Organisation erstellt → Kontakte** und fügen Sie die App hinzu. In Outlook Web öffnen Sie **Apps → Ihre Apps/Apps verwalten → Kontakte**. Die Verfügbarkeit in beiden Hosts muss separat geprüft werden. Verwenden Sie keinen funktion8-spezifischen Outlook-Hostlink: Katalog-IDs sind mandantenspezifisch.
5. Falls die App noch nicht erscheint, prüfen Sie zuerst Synchronisierung, Freigabe und Benutzerzuweisung. Nicht nochmals die alte Azure-ZIP oder das alte Outlook-XML hochladen.

Microsoft beschreibt [SPFx-Verteilung und das mitgelieferte Teamsmanifest](https://learn.microsoft.com/en-us/sharepoint/dev/spfx/deployment-spfx-teams-solutions) sowie die [Verwaltung integrierter Office-Apps](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/manage-deployment-of-add-ins).

## 8. Tatsächliche Abnahme im Kundenmandanten

Prüfen Sie **Teams Web und Outlook Web getrennt**, jeweils mit dem normalen Pilotkonto:

- Kontakte öffnet ohne „App wurde nicht gefunden“.
- Die Oberfläche wird aus `https://<eigener-mandant>.sharepoint.com/_layouts/15/teamshostedapp.aspx` geladen; die SPFx-Komponenten-ID ist `e0a27dbd-1352-45a5-aa40-8a4f4a53174a`. Die zusätzliche Azure-Oberfläche unter `/saas/` ist nicht das Ziel.
- Die sichtbare Oberflächenversion ist **1.0.26.0** und die erwarteten eigenen Firmenkontakte werden geladen. Es erscheint kein `Invalid audience`.
- **Nach neuer Version suchen** ist sichtbar und liefert ein erfolgreiches Prüfergebnis. Ein Netzwerkfehler zählt nicht als „aktuell“.
- Mit berechtigtem Pilotkonto genau einen erkennbaren synthetischen Testkontakt anlegen, speichern, erneut öffnen und anschließend wieder löschen. Keine echten Kontakte für den Löschtest verwenden.

Ein fertiger Build, eine Paketversion oder der Test im Anbieter-Mandanten ersetzt diese Kundenabnahme nicht. Melden Sie funktion8 bei Fehlern privat: betroffener Schritt, Mandanten-ID, Host, Zeitpunkt und Fehlertext. Keine Tokens, Kennwörter oder Kontaktinhalte veröffentlichen.

## 9. Spätere Updates

Der Button vergleicht den laufenden Stand, den in **Ihrem** SharePoint verfügbaren Stand und den veröffentlichten GitHub-Stand. Ist nur GitHub neuer, aktualisiert Ihr Admin nach Schritten 4–7 **Ihren** Mandanten. Ist dort bereits eine neuere Version bereitgestellt, kann der Benutzer die Oberfläche neu laden. Vorher offene Bearbeitungen speichern. Der Button hat keine Berechtigung, Pakete in anderen Mandanten zu installieren.

Für eine alte SPFx-Version ohne Button erledigt der Admin das erste Paketupdate direkt nach dieser Anleitung. Neuinstallation einer parallelen Azure-App ist dafür nicht erforderlich. [Maschinenlesbarer Ablauf](client-upgrade.json).

Die gemeinsame Oberfläche ist SharePoint-gehostet. Der Kontakt-API-Dienst läuft weiterhin beim Anbieter; die Grundfunktion verarbeitet Firmenkontakte in Exchange Online des eigenen Mandanten. Erweiterte Kontaktakten und Journalfunktionen benötigen ihre gesonderte Speicher-/Berechtigungseinrichtung und sind durch diese Grundinstallation nicht als geprüft bestätigt. Die frühere Anbieter-Adresssuchkonfiguration wird nicht in das Kundenpaket eingebettet.
