$scripts = @(
    @{
        Nom         = "Chargement des données mysql en local"
        Description = "Création du fichier file.db contenant les données de la base mysql."
        Fichier     = ".\scripts\script_mysql.sql"
    },
    @{
        Nom         = "Export des données vers des fichiers parquet"
        Description = "Export des données de la base mysql vers des fichiers parquet dans le dossier parquet."
        Fichier     = ".\scripts\script_parquet.sql"
    },
    @{
        Nom         = "Mise à jour des comptes"
        Description = "Mise à jour des comptes des membres."
        Fichier     = ".\scripts\script_maj_compte.sql"
    },
    @{
        Nom         = "Import CSV vers MySQL"
        Description = "Intégration des données de membre.csv dans la base mysql."
        Fichier     = ".\scripts\script_import_csv_to_mysql.sql"
    }
)

Write-Host "--- Début du processus d'automatisation ---" -ForegroundColor Cyan

foreach ($item in $scripts) {
    Write-Host "`n[Exécution] : $($item.Nom)" -ForegroundColor Yellow
    Write-Host "Description : $($item.Description)" -ForegroundColor Gray
    
    if (Test-Path $item.Fichier) {
        $temps = Measure-Command {
            Get-Content $item.Fichier | .\duckdb.exe
        }
        Write-Host "Terminé en : $($temps.TotalSeconds) secondes" -ForegroundColor Green
    } else {
        Write-Host "ERREUR : Le fichier $($item.Fichier) est introuvable." -ForegroundColor Red
    }
    Pause
}

Write-Host "`n--- Tous les scripts ont été traités ---" -ForegroundColor Cyan