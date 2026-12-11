# Builds Flipzar.apk with the Android SDK build tools (no Gradle needed).
$ErrorActionPreference = 'Stop'
$root   = $PSScriptRoot
$sdk    = "$env:LOCALAPPDATA\Android\Sdk"
$bt     = Get-ChildItem "$sdk\build-tools" | Sort-Object Name -Descending | Select-Object -First 1 -ExpandProperty FullName
$plat   = Get-ChildItem "$sdk\platforms"   | Sort-Object Name -Descending | Select-Object -First 1 -ExpandProperty FullName
$jar    = "$plat\android.jar"
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
$env:PATH = "$env:JAVA_HOME\bin;$env:PATH"
$out    = "$root\build"

function Invoke-Step($exe, [string[]]$argv) {
    & $exe @argv
    if ($LASTEXITCODE -ne 0) { throw "$exe failed ($LASTEXITCODE)" }
}

if (Test-Path $out) { Remove-Item $out -Recurse -Force }
New-Item -ItemType Directory -Force "$out\gen", "$out\classes", "$out\dex" | Out-Null

Write-Host "1/6 Kaynaklar derleniyor"
Invoke-Step "$bt\aapt2.exe" @('compile', '--dir', "$root\res", '-o', "$out\res.zip")

Write-Host "2/6 Paket iskeleti"
Invoke-Step "$bt\aapt2.exe" @('link', '-I', $jar, '--manifest', "$root\AndroidManifest.xml",
    '-R', "$out\res.zip", '-A', "$root\assets", '--java', "$out\gen",
    '--min-sdk-version', '27', '--target-sdk-version', '34',
    '--version-code', '3', '--version-name', '1.2', '--auto-add-overlay',
    '-o', "$out\base.apk")

Write-Host "3/6 Java derleniyor"
$srcs = Get-ChildItem "$root\src", "$out\gen" -Recurse -Filter *.java | ForEach-Object FullName
Invoke-Step javac (@('-source', '11', '-target', '11', '-nowarn', '-Xlint:-options', '-classpath', $jar, '-d', "$out\classes") + $srcs)

Write-Host "4/6 DEX"
$classes = Get-ChildItem "$out\classes" -Recurse -Filter *.class | ForEach-Object FullName
Invoke-Step "$bt\d8.bat" (@('--release', '--min-api', '27', '--lib', $jar, '--output', "$out\dex") + $classes)

Write-Host "5/6 Paketleme"
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::Open("$out\base.apk", 'Update')
[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, "$out\dex\classes.dex", 'classes.dex') | Out-Null
$zip.Dispose()
Invoke-Step "$bt\zipalign.exe" @('-f', '-p', '4', "$out\base.apk", "$out\aligned.apk")

Write-Host "6/6 Imzalama"
$ks = "$root\flipzar-debug.keystore"
if (-not (Test-Path $ks)) {
    Invoke-Step keytool @('-genkeypair', '-keystore', $ks, '-storepass', 'android', '-keypass', 'android',
        '-alias', 'flipzar', '-keyalg', 'RSA', '-keysize', '2048', '-validity', '10000',
        '-dname', 'CN=Flipzar Debug')
}
Invoke-Step "$bt\apksigner.bat" @('sign', '--ks', $ks, '--ks-pass', 'pass:android', '--ks-key-alias', 'flipzar',
    '--out', "$root\Flipzar.apk", "$out\aligned.apk")
Invoke-Step "$bt\apksigner.bat" @('verify', "$root\Flipzar.apk")
Write-Host "Hazir: $root\Flipzar.apk"


