# claude-secret: ~/.claude 를 임시 폴더로 복사해 띄우고, 종료하면 통째로 지운다.
# 메모리/CLAUDE.md/스킬/MCP/플러그인은 읽어서 쓰지만, 세션 중 생긴 변화는 남지 않는다.

function claude-secret {
    $real = Join-Path $HOME ".claude"
    $prefix = "claude-incog-"

    # 창을 X 로 닫아 못 지운 이전 임시 폴더 정리 (주인 프로세스가 죽은 것만)
    $old = Get-ChildItem $env:TEMP -Directory -Filter "$prefix*" -ErrorAction SilentlyContinue
    foreach ($d in $old) {
        $pidFile = Join-Path $d.FullName ".owner-pid"
        $ownerPid = Get-Content $pidFile -ErrorAction SilentlyContinue
        if (-not ($ownerPid -and (Get-Process -Id $ownerPid -ErrorAction SilentlyContinue))) {
            Remove-Item $d.FullName -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    $tmp = Join-Path $env:TEMP ($prefix + [guid]::NewGuid().ToString("N").Substring(0, 8))
    New-Item -ItemType Directory $tmp | Out-Null
    Set-Content (Join-Path $tmp ".owner-pid") $PID

    # 기록/캐시성 폴더는 빼고 복사 (전체 경로로 지정해야 하위 동명 폴더가 안 빠진다)
    $skipNames = @(
        "projects", "file-history", "jobs", "uploads", "backups",
        "cache", "paste-cache", "sessions", "session-env", "shell-snapshots"
    )
    $skipDirs = foreach ($n in $skipNames) { Join-Path $real $n }
    $rcOpts = @("/E", "/NFL", "/NDL", "/NJH", "/NJS", "/NP")
    robocopy $real $tmp @rcOpts /XD @skipDirs /XF history.jsonl | Out-Null

    # 프로젝트별 memory 만 복사
    $projDirs = Get-ChildItem (Join-Path $real "projects") -Directory -ErrorAction SilentlyContinue
    foreach ($p in $projDirs) {
        $mem = Join-Path $p.FullName "memory"
        if (Test-Path $mem) {
            $dst = Join-Path $tmp "projects\$($p.Name)\memory"
            robocopy $mem $dst @rcOpts | Out-Null
        }
    }

    $realJson = Join-Path $HOME ".claude.json"
    if (Test-Path $realJson) { Copy-Item $realJson (Join-Path $tmp ".claude.json") }

    $realCred = Join-Path $real ".credentials.json"
    $tmpCred = Join-Path $tmp ".credentials.json"
    $credHash = (Get-FileHash $tmpCred -ErrorAction SilentlyContinue).Hash

    $prevDir = $env:CLAUDE_CONFIG_DIR
    $prevSkip = $env:CLAUDE_CODE_SKIP_PROMPT_HISTORY
    $env:CLAUDE_CONFIG_DIR = $tmp
    $env:CLAUDE_CODE_SKIP_PROMPT_HISTORY = "1"
    Write-Host "[incognito] 시크릿 세션 시작. 종료하면 기록이 모두 지워집니다." -ForegroundColor DarkGray
    try {
        claude @args
    }
    finally {
        $env:CLAUDE_CONFIG_DIR = $prevDir
        $env:CLAUDE_CODE_SKIP_PROMPT_HISTORY = $prevSkip

        # 세션 중 로그인 토큰이 갱신됐으면 원본에 반영 (원본 로그인 풀림 방지)
        $newHash = (Get-FileHash $tmpCred -ErrorAction SilentlyContinue).Hash
        if ($newHash -and $newHash -ne $credHash) { Copy-Item $tmpCred $realCred -Force }

        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "[incognito] 시크릿 세션 기록을 지웠습니다." -ForegroundColor DarkGray
    }
}

