# Demarre la base et charge database/value-2.sql si elle est encore vide.
# Peut etre relance sans risque : rien n'est efface ni insere en double.
#   powershell -ExecutionPolicy Bypass -File charger.ps1

$compose = Join-Path $PSScriptRoot '..\docker-compose.yml'
$sql = '/docker-entrypoint-initdb.d'   # dossier database/ vu depuis le conteneur

function Invoke-Psql {
    # -h 127.0.0.1 : ne repond qu'une fois l'initialisation de la base terminee
    docker compose -f $compose exec -T -e PGPASSWORD=Moodaligner db psql -h 127.0.0.1 -U Moodaligner -d Moodaligner -v ON_ERROR_STOP=1 @args
}

function Assert-Ok($message) {
    if ($LASTEXITCODE -ne 0) { Write-Host "ERREUR : $message" -ForegroundColor Red; exit 1 }
}

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host 'ERREUR : Docker est introuvable. Installe et lance Docker Desktop.' -ForegroundColor Red
    exit 1
}

docker compose -f $compose up -d
Assert-Ok 'impossible de demarrer les conteneurs (Docker Desktop est-il lance ?).'

Write-Host 'Attente de la base...'
for ($i = 0; $i -lt 60; $i++) {
    docker compose -f $compose exec -T db pg_isready -q -h 127.0.0.1 -U Moodaligner -d Moodaligner
    if ($LASTEXITCODE -eq 0) { break }
    Start-Sleep -Seconds 1
}
Assert-Ok 'la base ne repond pas. Voir : docker compose logs db'

$table = Invoke-Psql -tAc "SELECT to_regclass('emotion')"
Assert-Ok 'lecture de la base impossible.'
if (-not $table) {
    Invoke-Psql -q --single-transaction -f "$sql/init.sql"
    Assert-Ok 'init.sql a echoue.'
}

$nombre = Invoke-Psql -tAc 'SELECT count(*) FROM emotion'
Assert-Ok 'lecture de la table emotion impossible.'
if ([int]$nombre -eq 0) {
    Invoke-Psql -q --single-transaction -f "$sql/value-2.sql"
    Assert-Ok 'value-2.sql a echoue (rien n''a ete insere).'
}

Write-Host 'Contenu de la base :' -ForegroundColor Green
Invoke-Psql -c "SELECT 'emotion' AS type, count(*) FROM emotion UNION ALL SELECT type_contenu, count(*) FROM contenu GROUP BY type_contenu"
Write-Host 'Adminer : http://localhost:8081 (serveur db ; utilisateur, mot de passe et base : Moodaligner)'
