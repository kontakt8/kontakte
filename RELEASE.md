# k8-Release signieren und prüfen

Die Installations-ZIP enthält die beiden Microsoft-365-Importdateien unter [pakete](pakete/) und den signierten SHA-256-Dateikatalog k8-kontakte.cat. Die SBOM erfasst nur den Inhalt dieser ZIP. Die zentral betriebene k8-Webanwendung und ihr Backend sind separate Komponenten.

## Einmalige Einrichtung

- Das Repository kontakt8/kontakte braucht unveränderliche Releases und eine geschützte Umgebung namens k8-release. Diese Umgebung darf ausschließlich vom geschützten Branch main verwendet werden.
- Azure Artifact Signing braucht ein validiertes Public-Trust-Zertifikatsprofil. Die GitHub-Identität verwendet OIDC mit Aussteller https://token.actions.githubusercontent.com, Zielgruppe api://AzureADTokenExchange und Subjekt repo:kontakt8@359784591/kontakte@1467353324:environment:k8-release. Weise ihr die Rolle Artifact Signing Certificate Profile Signer direkt am vorgesehenen Profil zu.
- Hinterlege in der GitHub-Umgebung die Variablen K8_SIGNING_ENDPOINT, K8_SIGNING_ACCOUNT, K8_SIGNING_PROFILE, K8_SIGNING_AZURE_CLIENT_ID und K8_SIGNING_AZURE_TENANT_ID. K8_SIGNER_SUBJECT enthält den exakten Subject-Wert des validierten Signaturzertifikats. Der Workflow benötigt keinen dauerhaften Azure-Schlüssel.
- Starte [den Releaseworkflow](.github/workflows/release-k8.yml) auf main mit dem Tag, der zur Version des Teams-Pakets passt. Der Workflow prüft die Signatur und beide Attestierungen, erstellt einen Releaseentwurf und prüft vor der Veröffentlichung die Hashes der hochgeladenen Dateien.

## Installationspaket prüfen

Prüfe für das heruntergeladene Archiv das GitHub-Release und die CycloneDX-Attestierung. Ersetze den Beispieltag durch den verwendeten Release-Tag.

~~~powershell
gh release verify-asset v1.0.3 ./k8-kontakte-installation-v1.0.3.zip -R kontakt8/kontakte
gh attestation verify ./k8-kontakte-installation-v1.0.3.zip -R kontakt8/kontakte --predicate-type 'https://cyclonedx.org/bom'
~~~

Entpacke das Archiv. Führe für beide Importdateien im entpackten Ordner die Katalogprüfung aus und prüfe den zertifizierten Herausgeber.

~~~powershell
Test-FileCatalog -Path ./pakete -CatalogFilePath ./k8-kontakte.cat -Detailed
Get-AuthenticodeSignature -LiteralPath ./k8-kontakte.cat
~~~

Verwende anschließend die unveränderten Dateien für die [Microsoft-365-Installation](README.md).

