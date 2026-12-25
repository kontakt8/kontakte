# Kontakte: SPFx im eigenen SharePoint

**Installation und Updates erfolgen ausschließlich aus diesem GitHub-Repository, auch bei funktion8 selbst.** Jede Organisation installiert dasselbe Paket in ihrem eigenen SharePoint-Online-Mandanten.

1. **[Seufert-Funk: alte Apps eindeutig erkennen und aufräumen](AUFRAEUMEN.md)** – genaue App-IDs, Verwaltungsportale und Schritte.
2. **[SPFx installieren oder aktualisieren: vollständige Adminanleitung](SPFX-ADMIN.md)**.
3. **[Paket 1.0.26.0 herunterladen](https://github.com/kontakt8/kontakte/releases/download/spfx-v1.0.26.0/firmenadressbuch.sppkg)** und [SHA-256 prüfen](spfx-install.json).

Die zusätzliche Azure-Oberfläche und die alten ZIP-/XML-Installationswege sind abgelöst. Die Oberfläche bleibt im eigenen SharePoint; die Kontakt-API wird weiterhin vom Anbieter betrieben. Sie benötigen keinen GitHub-Account und kein eigenes Azure-Abonnement. Lokale Windows-Adminrechte reichen für die Mandanteninstallation nicht.

**Prüfstatus:** 1.0.26.0 ist gebaut; 137 lokale Tests bestanden. Installation aus GitHub sowie Firmenkontakte und Updatebutton bei funktion8 in Outlook Web und Teams Web erfolgreich geprüft; [Prüfnachweis](spfx-validation.json). Keine bestätigte Installation oder Abnahme bei Seufert-Funk.

**Updates:** Der Button „Nach neuer Version suchen“ prüft GitHub und den eigenen SharePoint-Stand. Ein neueres Paket muss der jeweilige Kundenadmin im eigenen Mandanten bereitstellen. Bereits bereitgestellte Oberflächenupdates kann der Benutzer durch Neuladen übernehmen. Ein Update bei funktion8 aktualisiert keine Kundenmandanten.

**Maschinenlesbar:** [spfx-install.json](spfx-install.json) · [Umstieg und Bereinigung](client-upgrade.json) · [Hinweise für Assistenten](AGENTS.md).

Für Firmenkontakte gelten die Dienstfreigabe und Exchange-Berechtigungen der eigenen Organisation. Kontaktinhalte, Tokens und kundenbezogene Daten gehören nicht in öffentliche Issues. [Lizenz](LICENSE.md).
