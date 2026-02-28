Param(
    [string]$branch = "main",
    [string]$message = "chore(ci): add CI build workflows and keystore docs"
)

Write-Host "Staging changes..."
git add .

Write-Host "Committing..."
git commit -m $message
if ($LASTEXITCODE -ne 0) {
    Write-Host "Nothing to commit or commit failed." -ForegroundColor Yellow
}

Write-Host "Pushing to remote origin/$branch..."
git push origin $branch
if ($LASTEXITCODE -ne 0) {
    Write-Host "Push failed. Ensure you have remote set and authentication configured (SSH key or Git credential manager)." -ForegroundColor Red
    exit 1
}

Write-Host "Push successful." -ForegroundColor Green
