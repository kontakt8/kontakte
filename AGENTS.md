# k8-Mandanteninstallation begleiten

1. Lies [README.md](README.md), [ADMIN.md](ADMIN.md) und [install.json](install.json). Kläre Zielmandant, vorhandene Adminrolle und Pilotkonto mit dem Betreiber. Prüfe die Mandanten-ID der vorhandenen Sitzung vor schreibenden Aktionen.
2. Lade nur die in `packages` gelisteten Dateien aus diesem Repository. Prüfe beide SHA-256-Werte gegen `install.json`. Für Lesezugriff genügen die Frontend-Grants. Der Schreibpilot benötigt zusätzlich alle Rechte des Schritts `configure-writing`.
3. Arbeite die `steps` mit ihren Abhängigkeiten ab. Microsoft-365-Zuweisungen bleiben zunächst auf das benannte Pilotkonto beschränkt. Lies vorhandene Anwendungen, Grants und Zuweisungen zuerst aus und dokumentiere für jeden Schritt den geprüften Status. Zustimmung und produktive Änderungen erfolgen nur mit den Rechten und der Freigabe des Mandantenbetreibers. Provider-Schritte übernimmt funktion8.
4. Prüfe die tatsächlich zugewiesenen Hosts mit dem Pilotkonto. Berichte getrennt über Paket, Zuweisung, freigeschalteten Mandanten, Laden der Kontakte und gegebenenfalls Schreiben. Eine funktionsfähige Vorprüfung allein entspricht keiner Live-Abnahme.

Verwende vorhandene Microsoft-Sitzungen. Falls eine interaktive Anmeldung erforderlich ist, leite den Betreiber zu Microsoft weiter. Fordere keine Kennwörter, Sitzungstoken oder Einmalcodes im Chat an. Gib Protokolle ohne Zugangsdaten und ohne Kontaktinhalte weiter.
