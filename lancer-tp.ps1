# Execute tout le TP et s'arrete a chaque capture a faire.
# Usage : powershell -ExecutionPolicy Bypass -File .\lancer-tp.ps1 -DockerUser votre_identifiant
param([Parameter(Mandatory=$true)][string]$DockerUser)
Set-Location $PSScriptRoot

function Verifier { if ($LASTEXITCODE -ne 0) { Write-Host "ERREUR : voir le message ci-dessus." -ForegroundColor Red; exit 1 } }
function Capture($nom, $quoi) {
    Write-Host ""
    Write-Host "CAPTURE (Win+Maj+S) -> preuves\$nom : $quoi" -ForegroundColor Yellow
    Read-Host "Enregistrez l'image puis appuyez sur Entree"
}
function Attendre {
    for ($i = 0; $i -lt 30; $i++) {
        $id = docker compose ps -q web
        if ($id -and (docker inspect $id --format "{{.State.Health.Status}}") -eq "healthy") { return }
        Start-Sleep -Seconds 3
    }
    Write-Host "Le service n'est pas healthy : docker compose logs web" -ForegroundColor Red; exit 1
}
function Deployer($v) {
    $env:APP_VERSION = $v
    docker compose up -d --no-build; Verifier
    Attendre
    Clear-Host
    docker compose ps
    docker inspect (docker compose ps -q web) --format "{{.Config.Image}} | {{.Image}}"
    Invoke-RestMethod http://localhost:8080/health.php | Format-List
    Start-Process "http://localhost:8080"
}

Clear-Host
docker version; Verifier
Capture "01-docker-windows.png" "docker version (Client et Server)"

docker rm -f serveur_web serveur_php serveur_php_dev 2>$null
docker compose down 2>$null
if (-not (Test-Path .env)) { Copy-Item .env.example .env }

docker build --pull --build-arg VERSION=1.0.0 -t mon-app-php:1.0.0 .; Verifier
docker build --build-arg VERSION=1.1.0 -t mon-app-php:1.1.0 .; Verifier
Clear-Host
docker image ls mon-app-php
Capture "02-image-1-0.png" "la liste montrant 1.0.0 et 1.1.0"

Clear-Host
docker run --rm alpine:latest cat /etc/os-release; Verifier
docker run -d --name serveur_web -p 8080:80 nginx:alpine; Verifier
Start-Sleep -Seconds 3
Start-Process "http://localhost:8080"
Start-Sleep -Seconds 5
docker ps
docker logs --tail 5 serveur_web
Capture "06-cli-nginx.png" "docker ps et les logs"
docker rm -f serveur_web

Copy-Item index.php index.php.bak
$Projet = (Get-Location).Path
docker run -d --name serveur_php_dev -p 8080:80 --mount "type=bind,source=$Projet,target=/var/www/html" -e APP_VERSION=dev php:8.2-apache; Verifier
Start-Sleep -Seconds 3
Start-Process "http://localhost:8080"
Write-Host "Modifiez le titre <h1> dans index.php, enregistrez, actualisez le navigateur."
Capture "07-bind-mount.png" "le navigateur avec votre titre modifie"
Move-Item -Force index.php.bak index.php
docker rm -f serveur_php_dev

docker tag mon-app-php:1.0.0 "${DockerUser}/mon-app-php:1.0.0"
docker tag mon-app-php:1.1.0 "${DockerUser}/mon-app-php:1.1.0"
docker login --username $DockerUser; Verifier
docker push "${DockerUser}/mon-app-php:1.0.0"; Verifier
docker push "${DockerUser}/mon-app-php:1.1.0"; Verifier
docker logout
Start-Process "https://hub.docker.com/r/${DockerUser}/mon-app-php/tags"
Capture "04-registre.png" "les tags 1.0.0 et 1.1.0 avec la date"

Deployer "1.1.0"
Capture "03-version-1-1.png" "terminal + navigateur en 1.1.0"

Deployer "1.0.0"
Capture "05-rollback.png" "terminal + navigateur revenu en 1.0.0"

Remove-Item Env:APP_VERSION
docker compose down

$manquantes = "01-docker-windows","02-image-1-0","03-version-1-1","04-registre","05-rollback" | Where-Object { -not (Test-Path "preuves\$_.png") }
if ($manquantes) { Write-Host "Captures manquantes : $($manquantes -join ', '). Ajoutez-les puis compressez le dossier." -ForegroundColor Red; exit 1 }

$zip = Join-Path (Split-Path $PSScriptRoot -Parent) "S3_DOCKER_KONE_DOSSOHUE.zip"
$contenu = Get-ChildItem -Force | Where-Object { $_.Name -notin ".env", ".git", "index.php.bak" }
Compress-Archive -Path $contenu.FullName -DestinationPath $zip -Force
Write-Host "Archive prete : $zip" -ForegroundColor Green
