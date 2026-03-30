param(
  [string]$Host = "localhost",
  [int]$Port = 5432,
  [string]$Database = "solixerp",
  [string]$User = "solixerp"
)

Write-Host "Apply core schema: backend/database/schema/core/001_solixerp_core.sql"
Write-Host "Example: psql -h $Host -p $Port -U $User -d $Database -f backend/database/schema/core/001_solixerp_core.sql"
