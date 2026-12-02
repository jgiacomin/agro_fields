# AF-156 (02/12/2026): publica la página web pública y la app en Firebase Hosting.
#   https://agrofields.web.app       -> página pública (web_publica/index.html)
#   https://agrofields.web.app/app/  -> la app (la misma que corre en Chrome)
# Uso, desde la carpeta agro_fields:
#   powershell -ExecutionPolicy Bypass -File publicar_web.ps1
$ErrorActionPreference = "Stop"

Write-Host "1/3 Armando la app para la web..."
flutter build web --release --base-href /app/

Write-Host "2/3 Copiando la app a web_publica/app..."
if (Test-Path "web_publica/app") { Remove-Item "web_publica/app" -Recurse -Force }
Copy-Item "build/web" "web_publica/app" -Recurse

Write-Host "3/3 Subiendo a Firebase..."
firebase deploy --only hosting:agrofields

Write-Host "Listo: https://agrofields.web.app"
