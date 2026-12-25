# Alte Version ohne Updatebutton aktualisieren

Der Administrator lädt [das SPFx-Paket 1.0.26.0](https://github.com/kontakt8/kontakte/releases/download/spfx-v1.0.26.0/firmenadressbuch.sppkg) von GitHub, prüft [SHA-256](spfx-install.json) und ersetzt die vorhandene Lösung im **eigenen** SharePoint-App-Katalog. Danach API-Anforderungen genehmigen, mit Teams synchronisieren und Pilotzuweisung prüfen. Die komplette Reihenfolge steht in [SPFX-ADMIN.md](SPFX-ADMIN.md).

Zusätzliche Azure-Apps werden nach [AUFRAEUMEN.md](AUFRAEUMEN.md) entfernt. Die bestehende SPFx-Lösung wird unter derselben ID aktualisiert. Kein Wechsel auf eine Azure-Oberfläche. Kontakte und Geschäftsdaten werden nicht gelöscht.

Auch funktion8 installiert ausschließlich den GitHub-Download. Jeder Mandant muss separat aktualisiert werden. Der neue Button kann fehlende Administratorrechte oder eine nicht aktualisierte Kundeninstallation nicht ersetzen. [Maschinenlesbarer Ablauf](client-upgrade.json).
