<#
.SYNOPSIS
PowerShell runner for standalone skill repository llm-browser-computer-use-workflows.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/llm-browser-computer-use-workflows'
)

$ErrorActionPreference = 'Stop'
$SkillId = '199'
$SkillSlug = 'llm-browser-computer-use-workflows'
$RepoUrl = 'https://github.com/vbc-official/llm-browser-computer-use-workflows.git'

$RequiredInputs = @(
    @{ Field = 'Target Web Flow'; Detail = 'Starting URL, sequence of user goals, and success criteria.' },
    @{ Field = 'Auth & Safety Policy'; Detail = 'How sessions are authenticated and which actions require human confirmation.' },
    @{ Field = 'Runtime Environment'; Detail = 'Playwright / browser automation driver, viewport size, and network/origin allowlist.' },
    @{ Field = 'Failure & Retry Budget'; Detail = 'Max steps per task and screenshot/DOM trace retention for debugging.' }
)
$Checklist = @(
    'Origin-allowlisted Playwright/browser controller with CAPTCHA/payment pause gates.',
    'Compact accessibility-tree + screenshot state serializer.',
    'Post-action verification assertions and bounded retry logic.',
    'End-to-end trace log with final confirmation screenshot.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Reliable Browser Automation and Verification for Web Agents'
            Category = 'AI, LLM & Agent Engineering'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
