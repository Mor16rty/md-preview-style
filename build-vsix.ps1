# Build a VSIX from this directory using only .NET + PowerShell (no vsce/npm needed).
# Output: dist\<name>-<version>.vsix
param([string]$OutDir = "$PSScriptRoot\dist")
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem

$pkgText = [System.IO.File]::ReadAllText("$PSScriptRoot\package.json", [System.Text.Encoding]::UTF8)
$pkg = $pkgText | ConvertFrom-Json
$name = $pkg.name
$version = $pkg.version
$publisher = $pkg.publisher
$desc = $pkg.description
$engine = $pkg.engines.vscode

$staging = Join-Path $env:TEMP "vsix-staging-$name-$version"
Remove-Item $staging -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Path "$staging\extension" -Force | Out-Null

$vsixmanifest = @"
<?xml version="1.0" encoding="utf-8"?>
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011">
  <Metadata>
    <Identity Language="en-US" Id="$name" Version="$version" Publisher="$publisher" />
    <DisplayName>$($pkg.displayName)</DisplayName>
    <Description xml:space="preserve">$desc</Description>
    <Categories>$($pkg.categories -join ',')</Categories>
    <Properties>
      <Property Id="Microsoft.VisualStudio.Code.Engine" Value="$engine" />
    </Properties>
  </Metadata>
  <Installation>
    <InstallationTarget Id="Microsoft.VisualStudio.Code" />
  </Installation>
  <Dependencies />
  <Assets>
    <Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true" />
    <Asset Type="Microsoft.VisualStudio.Services.Readme" Path="extension/README.md" Addressable="true" />
  </Assets>
</PackageManifest>
"@

$contentTypes = @"
<?xml version="1.0" encoding="utf-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension=".json" ContentType="application/json" />
  <Default Extension=".js" ContentType="application/javascript" />
  <Default Extension=".css" ContentType="text/css" />
  <Default Extension=".md" ContentType="text/markdown" />
  <Default Extension=".vsixmanifest" ContentType="text/xml" />
</Types>
"@

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText("$staging\extension.vsixmanifest", $vsixmanifest, $utf8NoBom)
[System.IO.File]::WriteAllText("$staging\[Content_Types].xml", $contentTypes, $utf8NoBom)

foreach ($f in @('package.json', 'extension.js', 'markdown-preview-comment.css', 'README.md')) {
    Copy-Item "$PSScriptRoot\$f" "$staging\extension\$f"
}

New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
$vsix = Join-Path $OutDir "$name-$version.vsix"
Remove-Item $vsix -Force -ErrorAction SilentlyContinue

$zip = [System.IO.Compression.ZipFile]::Open($vsix, 'Create')
try {
    [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, "$staging\[Content_Types].xml", '[Content_Types].xml') | Out-Null
    [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, "$staging\extension.vsixmanifest", 'extension.vsixmanifest') | Out-Null
    foreach ($f in @('package.json', 'extension.js', 'markdown-preview-comment.css', 'README.md')) {
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, "$staging\extension\$f", "extension/$f") | Out-Null
    }
} finally {
    $zip.Dispose()
}

Remove-Item $staging -Recurse -Force
Write-Output "Built: $vsix"
