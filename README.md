# TP Docker PHP/Apache (DevOps, semaine 3)

Application PHP servie par Apache, livrée en deux versions d'image (1.0.0 et 1.1.0).

## Prérequis
Windows 10/11 64 bits, Docker Desktop (backend WSL 2), PowerShell.

## Lancement
```powershell
Copy-Item .env.example .env
docker build --pull --build-arg VERSION=1.0.0 -t mon-app-php:1.0.0 .
docker build --build-arg VERSION=1.1.0 -t mon-app-php:1.1.0 .
docker compose up -d --no-build
```

## Adresses
| URL | Rôle |
|---|---|
| http://localhost:8080/ | Page d'accueil |
| http://localhost:8080/info.php | Informations non sensibles |
| http://localhost:8080/health.php | État du service (JSON) |

## Différence entre les versions
La version est figée dans l'image par l'argument de build `VERSION`.
La 1.1.0 affiche en plus un encadré « Nouveauté 1.1.0 » sur l'accueil.

Voir [la procédure de déploiement](docs/procedure-deploiement.md) pour le diagnostic,
la mise à jour, le rollback et le nettoyage.
