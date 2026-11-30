# Hinweise für IT-Administratoren

## Einmalige Einrichtung in Microsoft Entra

Die Microsoft-365-App-Zuweisung, die Entra-Zustimmungen und die Produktfreigabe durch funktion8 sind eigenständige Schritte. Prüfen Sie vor jeder Änderung Ihren Zielmandanten. Die Application-IDs finden Sie unter `applications` in [install.json](install.json).

| Unternehmensanwendung | Delegierte Berechtigung | Zweck |
| --- | --- | --- |
| k8 Frontend | Microsoft Graph `OrgContact.Read.All` | Organisationskontakte anzeigen |
| k8 Frontend | k8 Kontakt-API `access_as_user` | Zugriff für die Microsoft-365-Sitzung prüfen |
| k8 Kontakt-API | Office 365 Exchange Online `Exchange.Manage` | Änderungen im Namen eines berechtigten Benutzers ausführen |

1. Öffnen Sie [Microsoft Entra → Unternehmensanwendungen](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/EnterpriseAppsMenuBlade/~/AllApps). Suchen Sie nach den **Application-IDs** aus der Installationsdatei. Anzeigenamen können abweichen.
2. Fehlt im Kundenmandanten ein Dienstprinzipal, kann ein Cloudanwendungsadministrator ihn anhand seiner Application-ID erstellen. Verwenden Sie eine vorhandene Microsoft Graph PowerShell-Sitzung im richtigen Mandanten. Microsoft dokumentiert `New-MgServicePrincipal -AppId <Application-ID>` unter den Voraussetzungen für eine [Unternehmensanwendung aus einer vorhandenen Registrierung](https://learn.microsoft.com/en-us/entra/identity/enterprise-apps/create-service-principal-cross-tenant).
3. Gehen Sie in der jeweiligen Unternehmensanwendung zu **Berechtigungen → Administratorzustimmung erteilen**. Prüfen Sie die angezeigten Berechtigungen gegen die Tabelle. Falls der Dialog eine deklarierte Berechtigung nicht anbietet, lassen Sie Ihren Entra-Administrator den fehlenden delegierten Grant gezielt per Graph erteilen und die Berechtigungen anschließend erneut auslesen. Vorhandene Grants werden dabei erhalten. [Admin-Zustimmung in Entra](https://learn.microsoft.com/en-us/entra/identity/enterprise-apps/grant-admin-consent) · [Delegierte Grants über Graph](https://learn.microsoft.com/en-us/graph/api/oauth2permissiongrant-post?view=graph-rest-1.0)
4. Für die reine Leseprüfung benötigt das zugewiesene Pilotkonto die Frontend-Zustimmungen. Lassen Sie dem Lesekonto die Standardzuweisung, falls Ihre Unternehmensanwendung eine Benutzerzuweisung verlangt. Richten Sie den Exchange-Grant und die Editorrechte erst für den Schreibpilot ein.

## Schreibrechte für ausgewählte Benutzer

Unter **Unternehmensanwendungen → k8 Kontakt-API → Benutzer und Gruppen** weisen Sie den vorgesehenen Benutzern die App-Rolle `GAL.Editor` zu. Eine Microsoft-365- oder globale Administratorrolle ist für den täglichen Betrieb nicht erforderlich. [Microsoft zur Zuweisung von App-Rollen](https://learn.microsoft.com/en-us/entra/identity/enterprise-apps/assign-user-or-group-access-portal)

Ein Exchange-Administrator mit `Role Management` richtet für dieselben Benutzer eine möglichst eng begrenzte Exchange-Rollengruppe ein. Er prüft den Zugriff auf `Get-MailContact`, `Get-Contact`, `New-MailContact`, `Set-Contact`, `Set-MailContact`, `Remove-MailContact` und das lesende `Get-AcceptedDomain`. Verwenden Sie dazu die Exchange-Rollen **Mail Recipients**, **Mail Recipient Creation** und **View-Only Configuration** als Elternrollen für entsprechend reduzierte Rollen. Begrenzen Sie den Schreibbereich auf externe Mailkontakte und prüfen Sie die erforderlichen Cmdlets und Parameter mit dem tatsächlichen Pilotkonto. [Exchange-Rollen und Cmdlets](https://learn.microsoft.com/en-us/exchange/permissions-exo/permissions-exo) · [Benutzerdefinierte Exchange-Rollengruppen](https://learn.microsoft.com/en-us/exchange/permissions-exo/role-groups)

## Prüfung und Fehlerbehebung

- **App fehlt** – Zuweisung und Host prüfen. Die persönliche App und das Aufgabenbereich-Add-in haben verschiedene App-IDs.
- **Mandant gesperrt** – Die bei funktion8 hinterlegte Entra-Mandanten-ID prüfen lassen. In Verwaltung8 müssen der Mandant und k8 aktiv sein. Zum Schreiben braucht das Produkt ein verfügbares Schreibkontingent.
- **Lesen klappt, Speichern scheitert** – App-Rolle am API-Dienstprinzipal, Exchange-Zustimmung und Exchange-Rollengruppe des tatsächlichen Benutzers prüfen. Der Testkontakt braucht eine externe Adresse außerhalb der in Exchange konfigurierten internen Domains.
- **Pilot beenden** – In **Integrierte Apps** zuerst die Pilotzuweisungen entfernen und bei Bedarf zuständige App-Administratoren die Grants und Rollenzuweisungen gezielt zurücknehmen lassen. funktion8 kann k8 für den Mandanten in Verwaltung8 sperren. Bereits in Exchange gespeicherte Kontakte werden durch die App-Deinstallation nicht gelöscht.

Die Produktionsdateien verweisen auf zentral gehostete HTTPS-Oberflächen. Prüfsummen, App-IDs und Versionsstände stehen in [install.json](install.json). Optionale k8-SharePoint-Erweiterungen, etwa der Kontaktverlauf, benötigen eine eigene Einrichtung. Die Standardinstallation für Kontakte und die Suche benötigt keine SharePoint-Site.
