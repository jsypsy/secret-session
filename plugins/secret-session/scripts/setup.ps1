# claude-secret.ps1 을 PowerShell 7 / Windows PowerShell 5.1 프로필 폴더에 복사하고 프로필에서 불러오게 한다.
# 5.1 은 파이프 출력을 CP949 로 내보내 플러그인 쪽에서 한글이 깨지므로 UTF-8 로 고정
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$src = Join-Path $PSScriptRoot "claude-secret.ps1"
$docs = [Environment]::GetFolderPath("MyDocuments")
$utf8Bom = New-Object System.Text.UTF8Encoding $true
$code = [IO.File]::ReadAllText($src, [Text.Encoding]::UTF8)

foreach ($name in @("PowerShell", "WindowsPowerShell")) {
    $dir = Join-Path $docs $name
    New-Item -ItemType Directory -Force $dir | Out-Null

    # 5.1 은 BOM 없는 파일의 한글을 깨뜨리므로 BOM 을 붙여 저장
    [IO.File]::WriteAllText((Join-Path $dir "claude-secret.ps1"), $code, $utf8Bom)

    $profilePath = Join-Path $dir "Microsoft.PowerShell_profile.ps1"
    $current = Get-Content $profilePath -Raw -ErrorAction SilentlyContinue
    if (-not ($current -and $current.Contains("claude-secret.ps1"))) {
        Add-Content $profilePath "`r`n. `"`$PSScriptRoot\claude-secret.ps1`""
        Write-Output "[설치] $profilePath"
    } else {
        Write-Output "[갱신] $profilePath (이미 등록됨, 스크립트만 최신으로 교체)"
    }
}

Write-Output ""
Write-Output "완료. 터미널을 새로 열고 claude-secret 을 실행하세요."
Write-Output "스크립트 실행이 막혀 있다면 한 번만: Set-ExecutionPolicy -Scope CurrentUser RemoteSigned"
