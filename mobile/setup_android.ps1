$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
flutter create --platforms=android --org com.parsagram --project-name parsagram .
if ($LASTEXITCODE -ne 0) { throw "flutter create failed" }
$path = Join-Path $PSScriptRoot "android\app\src\main\AndroidManifest.xml"
$xml = [System.IO.File]::ReadAllText($path)
if ($xml -notmatch "android\.permission\.INTERNET") {
    $line = '    <uses-permission android:name="android.permission.INTERNET"/>'
    $xml = ([regex]"<application").Replace($xml, "$line`r`n    <application", 1)
    [System.IO.File]::WriteAllText($path, $xml)
}
$xml = [System.IO.File]::ReadAllText($path)
if ($xml -notmatch "allowBackup") {
    [System.IO.File]::WriteAllText($path, $xml.Replace("<application", '<application android:allowBackup="false"'))
}
Select-String -Path $path -Pattern "android.permission.INTERNET"

$id = "com.parsagram.messenger"

# namespace and applicationId (Kotlin or Groovy Gradle file)
$gradle = Get-ChildItem "android\app\build.gradle*" | Select-Object -First 1
$text = [System.IO.File]::ReadAllText($gradle.FullName)
$pattern = '(?m)^(\s*(?:namespace|applicationId)\s*=?\s*)["''][^"'']*["'']'
if ([regex]::Matches($text, $pattern).Count -ne 2) { throw "Expected namespace and applicationId in $gradle" }
$text = [regex]::Replace($text, $pattern, ('${1}"' + $id + '"'))
[System.IO.File]::WriteAllText($gradle.FullName, $text)

# MainActivity must live in the same package as the namespace
$src = Join-Path $PSScriptRoot "android\app\src\main\kotlin"
$target = Join-Path $src "com\parsagram\messenger\MainActivity.kt"
$found = @(Get-ChildItem $src -Recurse -Filter MainActivity.kt)
if ($found.Count -ne 1) { throw "Expected exactly one MainActivity.kt" }
$code = [System.IO.File]::ReadAllText($found[0].FullName) -replace '(?m)^package [\w.]+', "package $id"
New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
[System.IO.File]::WriteAllText($target, $code)
if ($found[0].FullName -ne $target) { Remove-Item $found[0].FullName }
Write-Host "Application ID set to $id"
