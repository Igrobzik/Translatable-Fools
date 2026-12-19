$ErrorActionPreference = "Stop"

# Keep Unicode version names (including the infinity symbol) readable in
# Windows PowerShell consoles.
try {
    $null = & "$env:WINDIR\System32\chcp.com" 65001
    [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
    $OutputEncoding = [Console]::OutputEncoding
}
catch { }

trap {
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Red
    Write-Host "UNHANDLED ERROR" -ForegroundColor Red
    Write-Host "============================================================" -ForegroundColor Red
    Write-Host ""
    Write-Host $_ -ForegroundColor Red
    Write-Host ""
    Read-Host "Press Enter to close"
    exit 1
}

# ============================================================
# Translatable Fools - build script
# ============================================================

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$BuildDir = Join-Path $Root "build"
$DepsDir = Join-Path $Root ".build-deps"

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$JavaJar = "https://libraries.minecraft.net/org/lwjgl/lwjgl/lwjgl/2.9.4-nightly-20150209/lwjgl-2.9.4-nightly-20150209.jar"
$JavaUtilJar = "https://libraries.minecraft.net/org/lwjgl/lwjgl/lwjgl_util/2.9.4-nightly-20150209/lwjgl_util-2.9.4-nightly-20150209.jar"

$LwjglJar = Join-Path $DepsDir "lwjgl-2.9.4-nightly-20150209.jar"
$LwjglUtilJar = Join-Path $DepsDir "lwjgl_util-2.9.4-nightly-20150209.jar"
$Lwjgl3JarUrl = "https://libraries.minecraft.net/org/lwjgl/lwjgl/3.2.1/lwjgl-3.2.1.jar"
$Lwjgl3Jar = Join-Path $DepsDir "lwjgl-3.2.1.jar"
$LwjglGlfwJarUrl = "https://libraries.minecraft.net/org/lwjgl/lwjgl-glfw/3.2.1/lwjgl-glfw-3.2.1.jar"
$LwjglGlfwJar = Join-Path $DepsDir "lwjgl-glfw-3.2.1.jar"

$CommonsLangJarUrl = "https://libraries.minecraft.net/org/apache/commons/commons-lang3/3.3.2/commons-lang3-3.3.2.jar"
$CommonsLangJar = Join-Path $DepsDir "commons-lang3-3.3.2.jar"

$GuavaJarUrl = "https://libraries.minecraft.net/com/google/guava/guava/17.0/guava-17.0.jar"
$GuavaJar = Join-Path $DepsDir "guava-17.0.jar"

$CommonsIoJarUrl = "https://libraries.minecraft.net/commons-io/commons-io/2.4/commons-io-2.4.jar"
$CommonsIoJar = Join-Path $DepsDir "commons-io-2.4.jar"

$Log4jApiJarUrl = "https://libraries.minecraft.net/org/apache/logging/log4j/log4j-api/2.0-beta9/log4j-api-2.0-beta9.jar"
$Log4jApiJar = Join-Path $DepsDir "log4j-api-2.0-beta9.jar"

$Log4jCoreJarUrl = "https://libraries.minecraft.net/org/apache/logging/log4j/log4j-core/2.0-beta9/log4j-core-2.0-beta9.jar"
$Log4jCoreJar = Join-Path $DepsDir "log4j-core-2.0-beta9.jar"

$BrigadierJarUrl = "https://libraries.minecraft.net/com/mojang/brigadier/1.0.17/brigadier-1.0.17.jar"
$BrigadierJar = Join-Path $DepsDir "brigadier-1.0.17.jar"

# Extra libraries required when compiling the decompiled 3D Shareware classes.
$GsonJarUrl = "https://repo1.maven.org/maven2/com/google/code/gson/gson/2.8.5/gson-2.8.5.jar"
$GsonJar = Join-Path $DepsDir "gson-2.8.5.jar"
$AuthlibJarUrl = "https://libraries.minecraft.net/com/mojang/authlib/1.5.25/authlib-1.5.25.jar"
$AuthlibJar = Join-Path $DepsDir "authlib-1.5.25.jar"
$DataFixerUpperJarUrl = "https://libraries.minecraft.net/com/mojang/datafixerupper/2.0.24/datafixerupper-2.0.24.jar"
$DataFixerUpperJar = Join-Path $DepsDir "datafixerupper-2.0.24.jar"
$Jsr305JarUrl = "https://libraries.minecraft.net/com/google/code/findbugs/jsr305/3.0.2/jsr305-3.0.2.jar"
$Jsr305Jar = Join-Path $DepsDir "jsr305-3.0.2.jar"

# 3D Shareware v1.34 dependencies
$NettyJarUrl = "https://libraries.minecraft.net/io/netty/netty-all/4.1.25.Final/netty-all-4.1.25.Final.jar"
$NettyJar = Join-Path $DepsDir "netty-all-4.1.25.Final.jar"

$BridgeJarUrl = "https://libraries.minecraft.net/com/mojang/javabridge/1.0.22/javabridge-1.0.22.jar"
$BridgeJar = Join-Path $DepsDir "javabridge-1.0.22.jar"

# 20w14infinite compile dependency (used by classes referenced from the client source).
$FastutilJarUrl = "https://libraries.minecraft.net/it/unimi/dsi/fastutil/8.2.1/fastutil-8.2.1.jar"
$FastutilJar = Join-Path $DepsDir "fastutil-8.2.1.jar"

# ASM is used only by the build process to patch dkx.class without
# recompiling the entire decompiled Minecraft client class.
$AsmJarUrl = "https://repo.maven.apache.org/maven2/org/ow2/asm/asm/9.7.1/asm-9.7.1.jar"
$AsmJar = Join-Path $DepsDir "asm-9.7.1.jar"


# ============================================================
# External language sources
# ============================================================

# 15w14a: language list from the InventivetalentDev assets repository
$15w14aLanguageListUrl = "https://raw.githubusercontent.com/InventivetalentDev/minecraft-assets/15w14a/assets/minecraft/lang/_list.json"
$15w14aLanguageBaseUrl = "https://raw.githubusercontent.com/InventivetalentDev/minecraft-assets/15w14a/assets/minecraft/lang"

# 1.RV-Pre1: languages are taken from the official Mojang asset index
$MojangVersionManifestUrl = "https://piston-meta.mojang.com/mc/game/version_manifest_v2.json"
$MojangResourcesBaseUrl = "https://resources.download.minecraft.net"

# ============================================================
# Version configuration
# ============================================================
#
# LanguageSourceType:
#   "InventiveTalent" - _list.json + raw files from GitHub
#   "MojangAssets"    - assetIndex from the official version JSON
#
# ApplyVanillaFixes:
#   $false -> skip Repair-VanillaSpecialTranslations (2.0 English-only fix)
#
# TextureDir / TextureJarPath:
#   Files from TextureDir are inserted into the JAR under TextureJarPath
#   (or copied to the output directory in .class mode).
# ============================================================

$Versions = @(

    @{
        DisplayName = "2.0 Blue"
        Id          = "2.0-blue"
        JarName     = "2.0-blue.jar"

        TranslationDir     = "2.0\lang"
        TranslationJarPath = "lang"

        HasLanguagesFile = $true
        ExternalLanguageSource = $false

        Sources = @(
            "2.0-blue-purple\bko.java"
            "2.0-blue-purple\bia.java"
        )

        Classes = @(
            "bko.class"
            "bia.class"
        )

        FontFixSource = "2.0-blue-purple\awz.java"
        FontFixClass  = "awz.class"

        Sha256 = "1A8ECA28EFA9B58F5546FD66A5B3BBBBF61F7F1ECB0730B29706217D8AAF0BD9"

        Url = "https://vault.omniarchive.uk/archive/java/client-april-fools/2.0-blue.jar"
    }

    @{
        DisplayName = "2.0 Purple"
        Id          = "2.0-purple"
        JarName     = "2.0-purple.jar"

        TranslationDir     = "2.0\lang"
        TranslationJarPath = "lang"

        HasLanguagesFile = $true
        ExternalLanguageSource = $false

        Sources = @(
            "2.0-blue-purple\bko.java"
            "2.0-blue-purple\bia.java"
        )

        Classes = @(
            "bko.class"
            "bia.class"
        )

        FontFixSource = "2.0-blue-purple\awz.java"
        FontFixClass  = "awz.class"

        Sha256 = "1184BA5E91D2742B89108428778F8590A61704339CF07B4ED84C84CF67D674E3"

        Url = "https://vault.omniarchive.uk/archive/java/client-april-fools/2.0-purple.jar"
    }

    @{
        DisplayName = "2.0 Red"
        Id          = "2.0-red"
        JarName     = "2.0-red.jar"

        TranslationDir     = "2.0\lang"
        TranslationJarPath = "lang"

        HasLanguagesFile = $true
        ExternalLanguageSource = $false

        Sources = @(
            "2.0-red\bkg.java"
        )

        Classes = @(
            "bkg.class"
        )

        FontFixSource = "2.0-red\awv.java"
        FontFixClass  = "awv.class"

        Sha256 = "333A54B6250138D837E17CB049633EFC0D55DE6EDFCCF131D55DEF3F0FCB10D3"

        Url = "https://vault.omniarchive.uk/archive/java/client-april-fools/2.0-red.jar"
    }

    @{
        DisplayName = "2.0 Preview"
        Id          = "2.0-preview"
        JarName     = "2.0-preview.jar"

        TranslationDir     = "2.0\lang"
        TranslationJarPath = "lang"

        HasLanguagesFile = $true
        ExternalLanguageSource = $false

        Sources = @(
            "2.0-preview\bma.java"
        )

        Classes = @(
            "bma.class"
        )

        FontFixSource = "2.0-preview\ayb.java"
        FontFixClass  = "ayb.class"

        Sha256 = "555D0F7A887964CA34676825AB76D0CBA69E52FDA9BACEA0FEBA7921EABD22CB"

        Url = "https://vault.omniarchive.uk/archive/java/client-april-fools/2.0-preview.jar"
    }

    @{
        DisplayName = "15w14a"
        Id          = "15w14a"
        JarName     = "15w14a.jar"

        TranslationDir     = "15w14a\lang"
        TranslationJarPath = "assets/minecraft/lang"

        HasLanguagesFile = $false
        ExternalLanguageSource = $true
        LanguageSourceType     = "InventiveTalent"

        ApplyVanillaFixes = $false

        Sources = @(
            "15w14a\aaa.java"
            "15w14a\axe.java"
            "15w14a\aye.java"
        )

        Classes = @(
            "aaa.class"
            "axe.class"
            "aye.class"
        )

        # Optional Unicode glyph-width fix for 15w14a
        FontFixSource = "15w14a\avq.java"
        FontFixClass  = "avq.class"

        Sha256 = "82F24F74D7649F0D0E82CC1AB31079C4D5996E6330A9F7B1CF91EEC9EC77522E"

        Url = "https://piston-data.mojang.com/v1/objects/1bea9340956b96f2b5452aa576e0cf460990efc6/client.jar"
    }

    @{
        DisplayName = "1.RV-Pre1"
        Id          = "1.RV-Pre1"
        JarName     = "1.RV-Pre1.jar"

        TranslationDir     = "1.RV-Pre1\lang"
        TranslationJarPath = "assets/minecraft/lang"

        HasLanguagesFile = $false

        # Languages come from the Mojang asset index.
        # Original languages -> patched and put into the JAR.
        # Custom languages   -> additional_languages_resourcepack.zip
        ExternalLanguageSource = $true
        LanguageSourceType     = "MojangAssets"
        MojangVersionId        = "1.RV-Pre1"

        ApplyVanillaFixes = $false

        # Sign textures inserted into the JAR
        TextureDir     = "1.RV-Pre1\textures"
        TextureJarPath = "assets/minecraft/textures"

        Sources = @(
            "1.RV-Pre1\bpq.java"
            "1.RV-Pre1\bvh.java"
        )

        Classes = @(
            "bpq.class"
            "bvh.class"
        )

        Sha1 = "3843FAE71DD283E68897EAD618255FA1DDCF4C8D"

        Url = "https://piston-data.mojang.com/v1/objects/3843fae71dd283e68897ead618255fa1ddcf4c8d/client.jar"
    }


    @{
        DisplayName = "3D Shareware v1.34"
        Id          = "3D-Shareware-v1.34"
        JarName     = "3D-Shareware-v1.34.jar"

        TranslationDir     = "3D Shareware v1.34\lang"
        TranslationJarPath = "assets/minecraft/lang"

        HasLanguagesFile       = $false
        ExternalLanguageSource = $true
        ProcessLanguages       = $true
        JsonLanguageProcessing = $true
        JsonLanguagesInResourcePack = $true
        LanguageSourceType     = "MojangAssets"
        MojangVersionId        = "3D Shareware v1.34"
        LanguageCacheDir       = "3D Shareware v1.34-lang"
        LanguageFileExtension  = ".json"
        LoadingTextureDir      = "3D Shareware v1.34\loading"
        HotbarTextureDir       = "3D Shareware v1.34\hotbar"
        BossModeTextureDir     = "3D Shareware v1.34\boss_mode"
        SplashDir              = "3D Shareware v1.34\splashes"

        ApplyVanillaFixes = $false

        Sources = @(
            "3D Shareware v1.34\bbr.java"
            "3D Shareware v1.34\bcu.java"
            "3D Shareware v1.34\cuw.java"
            "3D Shareware v1.34\cux.java"
            "3D Shareware v1.34\cvq.java"
            "3D Shareware v1.34\cyn.java"
            "3D Shareware v1.34\cyo.java"
            "3D Shareware v1.34\cys.java"
            "3D Shareware v1.34\cyu.java"
            "3D Shareware v1.34\cyv.java"
            "3D Shareware v1.34\cyw.java"
            "3D Shareware v1.34\dke.java"
            "3D Shareware v1.34\dux.java"
        )

        Classes = @(
            "bbr.class"
            "bcu.class"
            "cuw.class"
            "cux.class"
            "cvq.class"
            "cyn.class"
            "cyo.class"
            "cys.class"
            "cyu.class"
            "cyv.class"
            "cyw.class"
            "dke.class"
            "dux.class"
        )

        Sha1 = "44DB7D7BCD5A1BEE6F54F6A623F26A1B3D1E293F"

        Url = "https://piston-data.mojang.com/v1/objects/44db7d7bcd5a1bee6f54f6a623f26a1b3d1e293f/client.jar"
    }


    @{
        DisplayName = "20w14~"
        Id          = "20w14infinite"
        JarName     = "20w14infinite.jar"

        TranslationDir     = "20w14infinite\lang"
        TranslationJarPath = "assets/minecraft/lang"

        HasLanguagesFile       = $false
        ExternalLanguageSource = $true
        ProcessLanguages       = $true
        JsonLanguageProcessing = $true
        JsonLanguagesInResourcePack = $true
        LanguageSourceType     = "MojangAssets"
        MojangVersionId        = "20w14infinite"
        LanguageCacheDir       = "20w14infinite-lang"
        LanguageFileExtension  = ".json"
        FineItemTextureDir     = "20w14infinite\fine_item"
        ApplyVanillaFixes      = $false

        Sources = @(
            "20w14infinite\TranslatableFoolsBlockMessages.java"
            "20w14infinite\TranslatableFoolsItemNames.java"
            "20w14infinite\TranslatableFoolsFineItem.java"
            "20w14infinite\TranslatableFoolsSigns.java"
            "20w14infinite\TranslatableFoolsIsolationNames.java"
            "20w14infinite\TranslatableFoolsBooks.java"
            "20w14infinite\TranslatableFoolsOrdersBook.java"
        )

        # none is recompiled from Vineflower-decompiled Java.
        Classes = @(
            "dkx.class"
            "bin.class"
            "ebq.class"
            "ecy.class"
            "eff.class"
            "bkc.class"
            "dqo.class"
            "TranslatableFoolsBlockMessages.class"
            "TranslatableFoolsItemNames.class"
            "TranslatableFoolsFineItem.class"
            "TranslatableFoolsSigns.class"
            "TranslatableFoolsIsolationNames.class"
            "TranslatableFoolsBooks.class"
            "TranslatableFoolsOrdersBook.class"
        )

        Sha1 = "CC5CB23748614A6396FFB77427B4F11F4B6AE99B"

        Url = "https://piston-data.mojang.com/v1/objects/cc5cb23748614a6396ffb77427b4f11f4b6ae99b/client.jar"
    }

)

# ============================================================
# Version selection
# ============================================================

Write-Host ""
Write-Host "========================================"
Write-Host " Minecraft April Fools Builder"
Write-Host "========================================"
Write-Host ""

for ($i = 0; $i -lt $Versions.Count; $i++) {
    Write-Host "[$($i + 1)] $($Versions[$i].DisplayName)"
}

$AllOption = $Versions.Count + 1

Write-Host "[$AllOption] All versions"
Write-Host ""

$Selection = Read-Host "Select version(s)"

if ($Selection.Trim() -eq $AllOption.ToString()) {

    $SelectedVersions = $Versions

}
else {

    $Numbers = @(
        $Selection -split "," |
        ForEach-Object { $_.Trim() } |
        Where-Object { $_ -ne "" }
    )

    if ($Numbers.Count -eq 0) {
        throw "No version selected."
    }

    $SelectedVersions = @()

    foreach ($Number in $Numbers) {

        $Index = 0

        if (-not [int]::TryParse($Number, [ref]$Index)) {
            throw "Invalid version number: $Number"
        }

        if ($Index -lt 1 -or $Index -gt $Versions.Count) {
            throw "Invalid version number: $Number"
        }

        $SelectedVersions += $Versions[$Index - 1]
    }

    $SelectedVersions = @(
        $SelectedVersions |
        Group-Object Id |
        ForEach-Object { $_.Group[0] }
    )
}

Write-Host ""
Write-Host "Selected versions:"

foreach ($Version in $SelectedVersions) {
    Write-Host "  - $($Version.DisplayName)"
}

# ============================================================
# Optional Unicode glyph-width fix (Minecraft 2.0 / 15w14a)
# ============================================================

$HasFontFixVersion = @(
    $SelectedVersions |
    Where-Object {
        $_.ContainsKey("FontFixSource") -and
        -not [string]::IsNullOrWhiteSpace($_["FontFixSource"])
    }
).Count -gt 0

$UseFontFix = $false

if ($HasFontFixVersion) {

    Write-Host ""
    Write-Host "Optional Unicode font alignment fix:"
    Write-Host "MC-23952 - fixes wide Unicode glyph alignment."
    Write-Host ""
    Write-Host "This fix is only needed if you use a font texture pack."
    Write-Host "If you use English or the vanilla Minecraft font, you do NOT need this fix."
    Write-Host ""
    Write-Host "The fix will be included only for selected versions that support it:"
    Write-Host "  2.0 Blue/Purple  -> awz.class"
    Write-Host "  2.0 Red          -> awv.class"
    Write-Host "  2.0 Preview      -> ayb.class"
    Write-Host "  15w14a           -> avq.class"
    Write-Host ""

    $FontFixChoice = Read-Host "Apply the Unicode font alignment fix? [Y/N]"

    if ($FontFixChoice -match "^[Yy12]$") {

        $UseFontFix = $true
        Write-Host "Unicode font alignment fix: ENABLED"

    }
    else {

        $UseFontFix = $false
        Write-Host "Unicode font alignment fix: DISABLED"
    }
}

# ============================================================
# Output format selection
# ============================================================

Write-Host ""
Write-Host "Output format:"
Write-Host "[1] .class files"
Write-Host "[2] Modded .jar files (Replace Minecraft.jar)"
Write-Host "[3] Jar-mod .zip (Add to Minecraft.jar in Prism Launcher / MultiMC)"
Write-Host ""

$OutputChoice = Read-Host "Select output format"

if ($OutputChoice -eq "1") {

    $OutputFormat = "classes"

}
elseif ($OutputChoice -eq "2") {

    $OutputFormat = "jar"

}
elseif ($OutputChoice -eq "3") {

    $OutputFormat = "jarmod"

}
else {

    throw "Invalid output format."
}

Write-Host ""
Write-Host "Selected output format: $OutputFormat"

# ============================================================
# Find Java
# ============================================================


function Find-Java {

    $Candidates = @()

    if ($env:JAVA_HOME) {
        $Candidates += Join-Path $env:JAVA_HOME "bin\javac.exe"
    }

    $Command = Get-Command javac.exe -ErrorAction SilentlyContinue

    if ($Command) {
        $Candidates += $Command.Source
    }

    $Candidates += @(

        "D:\Program Files\Java\jdk-26.0.1\bin\javac.exe"
        "D:\Program Files\Java\jdk-25\bin\javac.exe"

        "C:\Program Files\Java\jdk-26.0.1\bin\javac.exe"
        "C:\Program Files\Java\jdk-26\bin\javac.exe"
        "C:\Program Files\Java\jdk-25\bin\javac.exe"
        "C:\Program Files\Java\jdk-24\bin\javac.exe"
        "C:\Program Files\Java\jdk-23\bin\javac.exe"
        "C:\Program Files\Java\jdk-22\bin\javac.exe"
        "C:\Program Files\Java\jdk-21\bin\javac.exe"
        "C:\Program Files\Java\jdk-17\bin\javac.exe"
        "C:\Program Files\Java\jdk-11\bin\javac.exe"

        "D:\Program Files\Java\jdk-26\bin\javac.exe"
        "D:\Program Files\Java\jdk-24\bin\javac.exe"
        "D:\Program Files\Java\jdk-23\bin\javac.exe"
        "D:\Program Files\Java\jdk-22\bin\javac.exe"
        "D:\Program Files\Java\jdk-21\bin\javac.exe"
        "D:\Program Files\Java\jdk-17\bin\javac.exe"
        "D:\Program Files\Java\jdk-11\bin\javac.exe"

    )

    foreach ($Candidate in $Candidates) {

        if (-not (Test-Path -LiteralPath $Candidate -PathType Leaf)) {
            continue
        }

        $CandidateDir = Split-Path $Candidate -Parent
        $JarTool = Join-Path $CandidateDir "jar.exe"

        if (Test-Path -LiteralPath $JarTool -PathType Leaf) {
            return $Candidate
        }
    }

    throw "A complete JDK with javac.exe and jar.exe was not found."
}

$Javac = Find-Java

$JavaBin = Split-Path $Javac -Parent
$JarTool = Join-Path $JavaBin "jar.exe"

Write-Host ""
Write-Host "Java compiler: $Javac"

& $Javac -version

if ($LASTEXITCODE -ne 0) {
    throw "Failed to run javac."
}

# ============================================================
# Prepare directories
# ============================================================

New-Item -ItemType Directory -Force -Path $BuildDir | Out-Null
New-Item -ItemType Directory -Force -Path $DepsDir | Out-Null

# ============================================================
# Download helper
# ============================================================

function Get-File {

    param(
        [string]$Url,
        [string]$Destination
    )

    if (Test-Path $Destination) {

        Write-Host "Already downloaded: $(Split-Path $Destination -Leaf)"
        return
    }

    Write-Host "Downloading: $Url"

    Invoke-WebRequest `
        -Uri $Url `
        -OutFile $Destination `
        -UseBasicParsing
}

# ============================================================
# Download libraries
# ============================================================

Get-File $JavaJar $LwjglJar
Get-File $JavaUtilJar $LwjglUtilJar
Get-File $CommonsLangJarUrl $CommonsLangJar
Get-File $GuavaJarUrl $GuavaJar
Get-File $CommonsIoJarUrl $CommonsIoJar
Get-File $Log4jApiJarUrl $Log4jApiJar
Get-File $Log4jCoreJarUrl $Log4jCoreJar
Get-File $BrigadierJarUrl $BrigadierJar
Write-Host "Gson download source: $GsonJarUrl"
Get-File $GsonJarUrl $GsonJar
Get-File $AuthlibJarUrl $AuthlibJar
Get-File $DataFixerUpperJarUrl $DataFixerUpperJar
Get-File $Jsr305JarUrl $Jsr305Jar
Get-File $Lwjgl3JarUrl $Lwjgl3Jar
Get-File $LwjglGlfwJarUrl $LwjglGlfwJar

# ============================================================
# Download languages: InventiveTalent source (15w14a)
# ============================================================

function Initialize-InventiveTalentLanguages {

    param(
        [hashtable]$Info,
        [string]$CacheDir
    )

    $ListTemp = Join-Path $DepsDir "$($Info["Id"])-lang-list.json"

    try {

        Write-Host ""
        Write-Host "Downloading $($Info["DisplayName"]) language list..."

        Invoke-WebRequest `
            -Uri $15w14aLanguageListUrl `
            -OutFile $ListTemp `
            -UseBasicParsing

        $LanguageList = Get-Content `
            -Path $ListTemp `
            -Raw `
            -Encoding UTF8 |
            ConvertFrom-Json

        if (-not $LanguageList.files) {
            throw "Language list does not contain any files."
        }

        $LanguageFiles = @(
            $LanguageList.files |
            Where-Object {
                $_ -like "*.lang"
            }
        )

        Write-Host "Languages found: $($LanguageFiles.Count)"

        foreach ($LanguageName in $LanguageFiles) {

            $Destination = Join-Path $CacheDir $LanguageName
            $Url = "$15w14aLanguageBaseUrl/$LanguageName"

            Get-File $Url $Destination
        }

    }
    finally {

        if (Test-Path $ListTemp) {
            Remove-Item $ListTemp -Force
        }
    }
}

# ============================================================
# Download languages: Mojang asset index source (1.RV-Pre1)
# ============================================================

function Initialize-MojangAssetLanguages {

    param(
        [hashtable]$Info,
        [string]$CacheDir
    )

    $VersionId = [string]$Info["MojangVersionId"]

    Write-Host ""
    Write-Host "Downloading Mojang version manifest..."

    $Manifest = Invoke-RestMethod `
        -Uri $MojangVersionManifestUrl `
        -UseBasicParsing

    $VersionEntry = @(
        $Manifest.versions |
        Where-Object { $_.id -eq $VersionId }
    ) | Select-Object -First 1

    if ($null -eq $VersionEntry) {
        throw "Version $VersionId was not found in the Mojang version manifest."
    }

    Write-Host "Downloading version JSON: $VersionId"

    $VersionJson = Invoke-RestMethod `
        -Uri $VersionEntry.url `
        -UseBasicParsing

    if (-not $VersionJson.assetIndex -or -not $VersionJson.assetIndex.url) {
        throw "Version JSON for $VersionId does not contain assetIndex."
    }

    Write-Host "Downloading asset index: $($VersionJson.assetIndex.id)"

    $AssetIndex = Invoke-RestMethod `
        -Uri $VersionJson.assetIndex.url `
        -UseBasicParsing

    $LanguageExtension = [string]$Info["LanguageFileExtension"]
    if ([string]::IsNullOrWhiteSpace($LanguageExtension)) {
        $LanguageExtension = ".lang"
    }
    $LanguagePattern = "minecraft/lang/*$LanguageExtension"

    $LanguageObjects = @(
        $AssetIndex.objects.PSObject.Properties |
        Where-Object {
            $_.Name -like $LanguagePattern
        }
    )

    if ($LanguageObjects.Count -eq 0) {
        throw "Asset index does not contain any minecraft/lang/*$LanguageExtension entries."
    }

    Write-Host "Languages found: $($LanguageObjects.Count)"

    foreach ($Property in $LanguageObjects) {

        $LanguageName = [System.IO.Path]::GetFileName($Property.Name)
        $Hash = [string]$Property.Value.hash
        $Prefix = $Hash.Substring(0, 2)

        $Destination = Join-Path $CacheDir $LanguageName
        $Url = "$MojangResourcesBaseUrl/$Prefix/$Hash"

        Get-File $Url $Destination
    }
}

function Copy-EnglishLanguageFromJarToCache {

    param(
        [string]$MinecraftJar,
        [hashtable]$Info
    )

    if (-not $Info["ExternalLanguageSource"] -or
        [string]::IsNullOrWhiteSpace([string]$script:ExternalLanguageCache)) {
        return
    }

    $LanguageRoot = ([string]$Info["TranslationJarPath"]).TrimEnd('/') + '/'
    $Archive = $null

    try {
        $Archive = [System.IO.Compression.ZipFile]::OpenRead($MinecraftJar)
        $EnglishEntry = $Archive.Entries | Where-Object {
            $_.FullName.StartsWith($LanguageRoot, [System.StringComparison]::OrdinalIgnoreCase) -and
            [System.IO.Path]::GetFileName($_.FullName) -match '^en_us\.(json|lang)$'
        } | Select-Object -First 1

        if (-not $EnglishEntry) {
            Write-Host "English language file en_us.json/en_us.lang not found in the original JAR."
            return
        }

        $Destination = Join-Path $script:ExternalLanguageCache ([System.IO.Path]::GetFileName($EnglishEntry.FullName))
        $InputStream = $null
        $OutputStream = $null
        try {
            $InputStream = $EnglishEntry.Open()
            $OutputStream = [System.IO.File]::Create($Destination)
            $InputStream.CopyTo($OutputStream)
        }
        finally {
            if ($OutputStream) { $OutputStream.Dispose() }
            if ($InputStream) { $InputStream.Dispose() }
        }

        Write-Host "Extracted English language from original JAR: $Destination"
    }
    finally {
        if ($Archive) { $Archive.Dispose() }
    }
}

function Initialize-ExternalLanguages {

    param(
        [hashtable]$Info
    )

    $CacheName = [string]$Info["LanguageCacheDir"]
    if ([string]::IsNullOrWhiteSpace($CacheName)) {
        $CacheName = "$($Info["Id"])-lang"
    }
    $CacheDir = Join-Path $DepsDir $CacheName

    New-Item `
        -ItemType Directory `
        -Force `
        -Path $CacheDir | Out-Null

    $script:ExternalLanguageCache = $CacheDir

    switch ($Info["LanguageSourceType"]) {

        "InventiveTalent" {
            Initialize-InventiveTalentLanguages $Info $CacheDir
        }

        "MojangAssets" {
            Initialize-MojangAssetLanguages $Info $CacheDir
        }

        default {
            throw "Unknown LanguageSourceType: $($Info["LanguageSourceType"])"
        }
    }

    Write-Host "$($Info["DisplayName"]) language files ready."
}

# ============================================================
# Language helper functions
# ============================================================

function Read-Utf8File {

    param(
        [string]$Path
    )

    return [System.IO.File]::ReadAllText(
        $Path,
        [System.Text.Encoding]::UTF8
    )
}

# ============================================================
# Word/key replacements from the single root config file
# ============================================================

function Remove-JsonComments {
    param([string]$JsonText)

    $Builder = New-Object System.Text.StringBuilder
    $InString = $false
    $Escaped = $false
    $LineComment = $false
    $BlockComment = $false
    $Index = 0

    while ($Index -lt $JsonText.Length) {
        $Char = $JsonText[$Index]
        $Next = if ($Index + 1 -lt $JsonText.Length) { $JsonText[$Index + 1] } else { [char]0 }

        if ($LineComment) {
            if ($Char -eq "`r" -or $Char -eq "`n") {
                $LineComment = $false
                [void]$Builder.Append($Char)
            }
            $Index++
            continue
        }
        if ($BlockComment) {
            if ($Char -eq '*' -and $Next -eq '/') {
                $BlockComment = $false
                $Index += 2
                continue
            }
            if ($Char -eq "`r" -or $Char -eq "`n") { [void]$Builder.Append($Char) }
            $Index++
            continue
        }
        if ($InString) {
            [void]$Builder.Append($Char)
            if ($Escaped) { $Escaped = $false }
            elseif ($Char -eq '\') { $Escaped = $true }
            elseif ($Char -eq '"') { $InString = $false }
            $Index++
            continue
        }

        if ($Char -eq '"') {
            $InString = $true
            [void]$Builder.Append($Char)
            $Index++
            continue
        }
        if ($Char -eq '/' -and $Next -eq '/') {
            $LineComment = $true
            $Index += 2
            continue
        }
        if ($Char -eq '/' -and $Next -eq '*') {
            $BlockComment = $true
            $Index += 2
            continue
        }
        [void]$Builder.Append($Char)
        $Index++
    }

    return $Builder.ToString()
}

function Initialize-WordReplacementConfig {
    $ConfigPath = Join-Path $Root 'word_replacements.json'
    $script:WordReplacementConfig = @{}

    if (-not (Test-Path -LiteralPath $ConfigPath -PathType Leaf)) {
        Write-Host 'Word replacements: word_replacements.json not found; replacements disabled.' -ForegroundColor Yellow
        return
    }

    try {
        $JsonText = Remove-JsonComments (Read-Utf8File $ConfigPath)
        $ConfigObject = $JsonText | ConvertFrom-Json -ErrorAction Stop
        foreach ($Property in $ConfigObject.PSObject.Properties) {
            if ($null -eq $Property.Value) { continue }
            $ProfileData = @{
                words = @{}
                keys = @{}
            }
            foreach ($Kind in @('words', 'keys')) {
                $SourceMap = $Property.Value.$Kind
                if ($null -eq $SourceMap) { continue }
                foreach ($Replacement in $SourceMap.PSObject.Properties) {
                    if ($Replacement.Name.Length -gt 0) {
                        $ProfileData[$Kind][$Replacement.Name] = [string]$Replacement.Value
                    }
                }
            }
            $script:WordReplacementConfig[$Property.Name.ToLowerInvariant()] = $ProfileData
        }
        Write-Host "Word replacements loaded: $($script:WordReplacementConfig.Count) language section(s) from word_replacements.json." -ForegroundColor Green
    }
    catch {
        $script:WordReplacementConfig = @{}
        throw "Could not read word_replacements.json: $($_.Exception.Message)"
    }
}

function Get-ConfiguredWordCase {
    param([string]$Original, [string]$Replacement)

    if ($Original -ceq $Original.ToLowerInvariant()) { return $Replacement.ToLowerInvariant() }
    if ($Original -ceq $Original.ToUpperInvariant()) { return $Replacement.ToUpperInvariant() }
    if ($Original.Length -gt 0 -and $Original.Substring(0,1) -ceq $Original.Substring(0,1).ToUpperInvariant() -and
        $Original.Substring(1) -ceq $Original.Substring(1).ToLowerInvariant()) {
        # Do not destroy intentional acronyms in the configured replacement
        # (for example, "Этосова плита" -> "ТНТ-плита").
        if ($Replacement -cne $Replacement.ToLowerInvariant()) { return $Replacement }
        if ($Replacement.Length -eq 0) { return $Replacement }
        if ($Replacement.Length -eq 1) { return $Replacement.ToUpperInvariant() }
        return $Replacement.Substring(0,1).ToUpperInvariant() + $Replacement.Substring(1).ToLowerInvariant()
    }

    # Preserve a strict alternating upper/lower pattern (e.g. МуУшРуМ).
    $Alternating = $true
    for ($i = 1; $i -lt $Original.Length; $i++) {
        $PrevUpper = [string]$Original[$i - 1] -ceq ([string]$Original[$i - 1]).ToUpperInvariant()
        $ThisUpper = [string]$Original[$i] -ceq ([string]$Original[$i]).ToUpperInvariant()
        if ($PrevUpper -eq $ThisUpper) { $Alternating = $false; break }
    }
    if ($Alternating -and $Original.Length -gt 1 -and $Replacement.Length -gt 0) {
        $Chars = New-Object System.Text.StringBuilder
        for ($i = 0; $i -lt $Replacement.Length; $i++) {
            $SourceIndex = $i % 2
            $SourceChar = [string]$Original[$SourceIndex]
            $TargetChar = [string]$Replacement[$i]
            if ($SourceChar -ceq $SourceChar.ToUpperInvariant()) { $TargetChar = $TargetChar.ToUpperInvariant() }
            else { $TargetChar = $TargetChar.ToLowerInvariant() }
            [void]$Chars.Append($TargetChar)
        }
        return $Chars.ToString()
    }

    # For irregular mixed case, leave the original unchanged.
    return $Original
}

function Invoke-ConfiguredWordValue {
    param([string]$Value, [hashtable]$WordMap)
    if ([string]::IsNullOrEmpty($Value) -or $null -eq $WordMap -or $WordMap.Count -eq 0) { return $Value }

    $Terms = @($WordMap.Keys | Sort-Object { $_.Length } -Descending)
    foreach ($Term in $Terms) {
        $Pattern = '(?<![\p{L}\p{N}_])' + [regex]::Escape([string]$Term) + '(?![\p{L}\p{N}_])'
        $Replacement = [string]$WordMap[$Term]
        # A MatchEvaluator runs outside the normal PowerShell function scope.
        # Capture the function's ScriptBlock explicitly so it remains callable
        # when the .NET regex engine invokes the delegate.
        $CaseFunction = ${function:Get-ConfiguredWordCase}
        $EvaluatorScript = {
            param($Match)
            return (& $CaseFunction $Match.Value $Replacement)
        }.GetNewClosure()
        $Evaluator = [System.Text.RegularExpressions.MatchEvaluator]$EvaluatorScript
        $Value = [regex]::Replace($Value, $Pattern, $Evaluator, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase -bor [System.Text.RegularExpressions.RegexOptions]::CultureInvariant)
    }
    return $Value
}

function Convert-ConfiguredLangContent {
    param(
        [string]$LanguageName,
        [string]$Content,
        [string]$KeySourceContent,
        [string]$WordSourceContent
    )

    $BaseName = [System.IO.Path]::GetFileNameWithoutExtension($LanguageName).ToLowerInvariant()
    if (-not $script:WordReplacementConfig.ContainsKey($BaseName)) { return $Content }
    $ProfileData = $script:WordReplacementConfig[$BaseName]
    # Key overrides are checked against the original language file in the JAR.
    $KeySourceText = [string]$KeySourceContent
    # Word replacements are eligible when the term exists either in the
    # original language file from the source JAR (including the cached JAR)
    # OR in the project's <version>/lang/<language> patch. The source JAR is
    # read-only; replacements are applied only to the content being written
    # into the newly built JAR/resource pack.
    $WordSourceText = ([string]$KeySourceContent) + "`r`n" + ([string]$WordSourceContent)
    $Lines = $Content -split "\r?\n"
    for ($i = 0; $i -lt $Lines.Length; $i++) {
        $Line = $Lines[$i]
        if ([string]::IsNullOrWhiteSpace($Line) -or $Line.TrimStart().StartsWith('#')) { continue }
        $Equals = $Line.IndexOf('=')
        if ($Equals -le 0) { continue }
        $Key = $Line.Substring(0, $Equals)
        $Value = $Line.Substring($Equals + 1)
        # Key overrides are allowed only for keys present in the original language file.
        $KeyPattern = '(?m)^' + [regex]::Escape($Key) + '='
        $WasKeyReplacement = $false
        if ($ProfileData['keys'].ContainsKey($Key) -and [regex]::IsMatch($KeySourceText, $KeyPattern)) {
            $Value = [string]$ProfileData['keys'][$Key]
            $WasKeyReplacement = $true
        }

        if (-not $WasKeyReplacement) {
            # A word must occur in either the original language entry from
            # the source JAR or this language's project lang patch.
            $AvailableWords = @{}
            foreach ($Term in $ProfileData['words'].Keys) {
                $WordPattern = '(?<![\p{L}\p{N}_])' + [regex]::Escape([string]$Term) + '(?![\p{L}\p{N}_])'
                if (-not [string]::IsNullOrEmpty($WordSourceText) -and [regex]::IsMatch($WordSourceText, $WordPattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)) {
                    $AvailableWords[$Term] = $ProfileData['words'][$Term]
                }
            }
            $Value = Invoke-ConfiguredWordValue $Value $AvailableWords
        }
        $Lines[$i] = $Key + '=' + $Value
    }
    return ($Lines -join "`r`n")
}

function Convert-ConfiguredJsonContent {
    param([string]$LanguageName, [string]$Content, [string]$SourceContent)

    $BaseName = [System.IO.Path]::GetFileNameWithoutExtension($LanguageName).ToLowerInvariant()
    if (-not $script:WordReplacementConfig.ContainsKey($BaseName)) { return $Content }
    $ProfileData = $script:WordReplacementConfig[$BaseName]
    $JsonObject = $Content | ConvertFrom-Json -ErrorAction Stop
    $SourceObject = $SourceContent | ConvertFrom-Json -ErrorAction Stop
    $SourceKeys = @{}
    foreach ($SourceProperty in $SourceObject.PSObject.Properties) { $SourceKeys[$SourceProperty.Name] = $true }
    $SourceValues = @($SourceObject.PSObject.Properties | Where-Object { $_.Value -is [string] } | ForEach-Object { [string]$_.Value }) -join "`n"
    $AvailableWords = @{}
    foreach ($Term in $ProfileData['words'].Keys) {
        $WordPattern = '(?<![\p{L}\p{N}_])' + [regex]::Escape([string]$Term) + '(?![\p{L}\p{N}_])'
        if ([regex]::IsMatch($SourceValues, $WordPattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)) {
            $AvailableWords[$Term] = $ProfileData['words'][$Term]
        }
    }
    foreach ($Property in $JsonObject.PSObject.Properties) {
        $Key = $Property.Name
        if ($ProfileData['keys'].ContainsKey($Key) -and $SourceKeys.ContainsKey($Key)) {
            $Property.Value = [string]$ProfileData['keys'][$Key]
        }
        elseif ($Property.Value -is [string]) {
            $Property.Value = Invoke-ConfiguredWordValue ([string]$Property.Value) $AvailableWords
        }
    }

    # Partial resource-pack JSON files may not yet contain a configured key.
    # Add it only when that key exists in the original language file.
    foreach ($ConfiguredKey in $ProfileData['keys'].Keys) {
        if ($SourceKeys.ContainsKey($ConfiguredKey) -and
            $null -eq $JsonObject.PSObject.Properties[$ConfiguredKey]) {
            $JsonObject | Add-Member -MemberType NoteProperty -Name $ConfiguredKey -Value ([string]$ProfileData['keys'][$ConfiguredKey])
        }
    }

    return ($JsonObject | ConvertTo-Json -Depth 100)
}

function Convert-LangToMap {

    param(
        [string]$Content
    )

    $Map = [ordered]@{}

    $Lines = $Content -split "\r?\n"

    foreach ($Line in $Lines) {

        if ([string]::IsNullOrWhiteSpace($Line)) {
            continue
        }

        if ($Line.StartsWith("#")) {
            continue
        }

        $Equals = $Line.IndexOf("=")

        if ($Equals -le 0) {
            continue
        }

        $Key = $Line.Substring(0, $Equals)
        $Value = $Line.Substring($Equals + 1)

        $Map[$Key] = $Value
    }

    return $Map
}

# Return only language entries whose values differ from the original source.
# Newly added keys from <version>\lang\ are retained as well.
function Get-ChangedLangContent {
    param([string]$OriginalContent, [string]$FinalContent)

    $OriginalMap = Convert-LangToMap $OriginalContent
    $FinalMap = Convert-LangToMap $FinalContent
    $ChangedLines = New-Object System.Collections.Generic.List[string]
    foreach ($Key in $FinalMap.Keys) {
        if (-not $OriginalMap.Contains($Key) -or
            [string]$OriginalMap[$Key] -cne [string]$FinalMap[$Key]) {
            $ChangedLines.Add("$Key=$($FinalMap[$Key])")
        }
    }
    return ($ChangedLines -join "`r`n")
}

# JSON equivalent of Get-ChangedLangContent. Only changed/new properties are emitted.
function Get-ChangedJsonContent {
    param([string]$OriginalContent, [string]$FinalContent)

    $OriginalObject = $OriginalContent | ConvertFrom-Json -ErrorAction Stop
    $FinalObject = $FinalContent | ConvertFrom-Json -ErrorAction Stop
    $Changed = [ordered]@{}
    foreach ($Property in $FinalObject.PSObject.Properties) {
        $OriginalProperty = $OriginalObject.PSObject.Properties[$Property.Name]
        if ($null -eq $OriginalProperty -or
            [string]$OriginalProperty.Value -cne [string]$Property.Value) {
            $Changed[$Property.Name] = $Property.Value
        }
    }
    return ($Changed | ConvertTo-Json -Depth 100)
}

# ============================================================
# Apply English overrides
#
# Values from <version>\lang\en_US.lang are applied to every
# language first.
# ============================================================

function Update-EnglishOverrides {

    param(
        [string]$ArchiveContent,
        [System.Collections.IDictionary]$EnglishOverrideMap
    )

    if (-not $EnglishOverrideMap -or $EnglishOverrideMap.Count -eq 0) {
        return $ArchiveContent
    }

    $Lines = $ArchiveContent -split "\r?\n"

    $Result = New-Object System.Collections.Generic.List[string]

    $UsedKeys = @{}

    foreach ($Line in $Lines) {

        $Equals = $Line.IndexOf("=")

        if ($Equals -gt 0) {

            $Key = $Line.Substring(0, $Equals)

            if ($EnglishOverrideMap.Contains($Key)) {

                $Result.Add(
                    "$Key=$($EnglishOverrideMap[$Key])"
                )

                $UsedKeys[$Key] = $true

                continue
            }
        }

        $Result.Add($Line)
    }

    foreach ($Key in $EnglishOverrideMap.Keys) {

        if (-not $UsedKeys.ContainsKey($Key)) {

            $Result.Add(
                "$Key=$($EnglishOverrideMap[$Key])"
            )
        }
    }

    return ($Result -join "`r`n")
}

# ============================================================
# Apply a translation patch
# ============================================================

function Update-LanguagePatch {

    param(
        [string]$ArchiveContent,
        [string]$PatchContent
    )

    $PatchMap = Convert-LangToMap $PatchContent

    $Lines = $ArchiveContent -split "\r?\n"

    $Result = New-Object System.Collections.Generic.List[string]

    $UsedKeys = @{}

    foreach ($Line in $Lines) {

        $Equals = $Line.IndexOf("=")

        if ($Equals -gt 0) {

            $Key = $Line.Substring(0, $Equals)

            if ($PatchMap.Contains($Key)) {

                $Result.Add(
                    "$Key=$($PatchMap[$Key])"
                )

                $UsedKeys[$Key] = $true

                continue
            }
        }

        $Result.Add($Line)
    }

    foreach ($Key in $PatchMap.Keys) {

        if (-not $UsedKeys.ContainsKey($Key)) {

            $Result.Add(
                "$Key=$($PatchMap[$Key])"
            )
        }
    }

    return ($Result -join "`r`n")
}

# ============================================================
# Fix special keys
# ============================================================

function Repair-VanillaSpecialTranslations {

    param(
        [string]$ArchiveContent
    )

    $Lines = $ArchiveContent -split "\r?\n"

    $Result = New-Object System.Collections.Generic.List[string]

    foreach ($Line in $Lines) {

        $Equals = $Line.IndexOf("=")

        if ($Equals -gt 0) {

            $Key = $Line.Substring(0, $Equals)

            if ($Key -eq "options.anaglyph") {

                $Result.Add(
                    "options.anaglyph=Super HD Graphics"
                )

                continue
            }

            if ($Key -eq "tile.dropper.name") {

                $Result.Add(
                    "tile.dropper.name=Flopper"
                )

                continue
            }
        }

        $Result.Add($Line)
    }

    return ($Result -join "`r`n")
}

# ============================================================
# Process one language file
# ============================================================

function Convert-LanguageContent {

    param(
        [string]$LanguageName,
        [string]$ArchiveContent
    )

    $FinalContent = $ArchiveContent
    $WordSourceContent = $null

    # --------------------------------------------------------
    # 1. Apply global English overrides
    # --------------------------------------------------------

    if ($script:EnglishOverrideMap -and
        $script:EnglishOverrideMap.Count -gt 0) {

        Write-Host "Applying English overrides: $LanguageName"

        $FinalContent = Update-EnglishOverrides `
            $FinalContent `
            $script:EnglishOverrideMap
    }

    # --------------------------------------------------------
    # 2. Apply language-specific patch
    # --------------------------------------------------------

    $CustomLanguagePath = Join-Path `
        $LangDir `
        $LanguageName

    if (Test-Path $CustomLanguagePath) {

        Write-Host "Patching language: $LanguageName"

        $PatchContent = Read-Utf8File `
            $CustomLanguagePath
        $WordSourceContent = $PatchContent

        $FinalContent = Update-LanguagePatch `
            $FinalContent `
            $PatchContent
    }

    # --------------------------------------------------------
    # 3. Special vanilla replacements (Minecraft 2.0 en_US.lang only)
    # --------------------------------------------------------

    if ($script:ApplyVanillaFixes -and $LanguageName -ieq 'en_US.lang') {

        Write-Host "Fixing special English translations: $LanguageName"

        $FinalContent = Repair-VanillaSpecialTranslations `
            $FinalContent
    }

    # 4. Apply configured word/key replacements for this language.
    # Keys are validated against the original JAR file; words are eligible
    # when present in either the original JAR file or the project lang patch.
    $FinalContent = Convert-ConfiguredLangContent `
        $LanguageName `
        $FinalContent `
        $ArchiveContent `
        $WordSourceContent

    return $FinalContent
}

# ============================================================
# Read language entry from JAR
# ============================================================

function Read-LanguageEntry {

    param(
        [System.IO.Compression.ZipArchiveEntry]$Entry
    )

    $InputStream = $null
    $Reader = $null

    try {

        $InputStream = $Entry.Open()

        $Reader = New-Object System.IO.StreamReader(
            $InputStream,
            [System.Text.Encoding]::UTF8,
            $true
        )

        return $Reader.ReadToEnd()

    }
    finally {

        if ($Reader) {
            $Reader.Dispose()
        }

        if ($InputStream) {
            $InputStream.Dispose()
        }
    }
}

# ============================================================
# Write text entry to ZIP
# ============================================================

function Add-TextEntry {

    param(
        [System.IO.Compression.ZipArchive]$Archive,
        [string]$EntryName,
        [string]$Content
    )

    $Bytes = [System.Text.Encoding]::UTF8.GetBytes($Content)

    $NewEntry = $Archive.CreateEntry(
        $EntryName,
        [System.IO.Compression.CompressionLevel]::Optimal
    )

    $OutputStream = $null

    try {

        $OutputStream = $NewEntry.Open()

        $OutputStream.Write(
            $Bytes,
            0,
            $Bytes.Length
        )

    }
    finally {

        if ($OutputStream) {
            $OutputStream.Dispose()
        }
    }
}

# ============================================================
# Write binary file entry to ZIP
# ============================================================

function Add-FileEntry {

    param(
        [System.IO.Compression.ZipArchive]$Archive,
        [string]$EntryName,
        [string]$FilePath
    )

    $NewEntry = $Archive.CreateEntry(
        $EntryName,
        [System.IO.Compression.CompressionLevel]::Optimal
    )

    $InputStream = $null
    $OutputStream = $null

    try {

        $InputStream = [System.IO.File]::OpenRead($FilePath)
        $OutputStream = $NewEntry.Open()

        $InputStream.CopyTo($OutputStream)

    }
    finally {

        if ($OutputStream) {
            $OutputStream.Dispose()
        }

        if ($InputStream) {
            $InputStream.Dispose()
        }
    }
}

# ============================================================
# JSON language helpers (3D Shareware v1.34)
# ============================================================

function Update-JsonLanguagePatch {
    param([string]$ArchiveContent, [string]$PatchContent)

    $BaseObject = $ArchiveContent | ConvertFrom-Json
    $PatchObject = $PatchContent | ConvertFrom-Json
    $Merged = [ordered]@{}

    if ($null -ne $BaseObject) {
        foreach ($Property in $BaseObject.PSObject.Properties) {
            $Merged[$Property.Name] = $Property.Value
        }
    }
    if ($null -ne $PatchObject) {
        foreach ($Property in $PatchObject.PSObject.Properties) {
            $Merged[$Property.Name] = $Property.Value
        }
    }
    return ($Merged | ConvertTo-Json -Depth 100)
}

function Convert-JsonLanguageContent {
    param([string]$LanguageName, [string]$ArchiveContent)

    $SourceContent = $ArchiveContent
    $FinalContent = $ArchiveContent
    $CustomLanguagePath = Join-Path $LangDir $LanguageName
    if (Test-Path $CustomLanguagePath) {
        Write-Host "Patching JSON language: $LanguageName"
        $FinalContent = Update-JsonLanguagePatch $FinalContent (Read-Utf8File $CustomLanguagePath)
    }
    return (Convert-ConfiguredJsonContent $LanguageName $FinalContent $SourceContent)
}

function New-MissingJsonLanguagesPack {
    param([hashtable]$Info, [string]$MinecraftJar, [string]$OutputDir)

    if (-not $Info["JsonLanguageProcessing"] -or $script:CustomJsonLanguageFiles.Count -eq 0) { return }

    $ExistingEntries = @{}
    $Archive = $null
    try {
        $Archive = [System.IO.Compression.ZipFile]::OpenRead($MinecraftJar)
        foreach ($Entry in $Archive.Entries) {
            $ExistingEntries[$Entry.FullName.ToLowerInvariant()] = $true
        }
    }
    finally { if ($Archive) { $Archive.Dispose() } }

    $MissingFiles = @($script:CustomJsonLanguageFiles | Where-Object {
        -not $ExistingEntries.ContainsKey(("$($Info["TranslationJarPath"])/$($_.Name)").ToLowerInvariant())
    })
    if ($MissingFiles.Count -eq 0) {
        Write-Host "All custom JSON languages already exist in the JAR."
        return
    }

    $ResourcePackPath = Join-Path $OutputDir "additional_languages_resourcepack.zip"
    if (Test-Path $ResourcePackPath) { Remove-Item $ResourcePackPath -Force }

    if ($Info["Id"] -eq "3D-Shareware-v1.34") {
        $PackMetaPath = Join-Path $LangDir "pack.mcmeta"
        if (-not (Test-Path -LiteralPath $PackMetaPath -PathType Leaf)) {
            throw "Resource pack pack.mcmeta was not found: $PackMetaPath"
        }
        $PackMeta = Read-Utf8File $PackMetaPath
    }
    else {
        $PackMeta = @'
{
  "pack": {
    "pack_format": 4,
    "description": "Additional languages"
  }
}
'@
    }
    $OutputArchive = $null
    try {
        $OutputArchive = [System.IO.Compression.ZipFile]::Open($ResourcePackPath, [System.IO.Compression.ZipArchiveMode]::Create)
        Add-TextEntry $OutputArchive "pack.mcmeta" $PackMeta
        foreach ($LanguageFile in $MissingFiles) {
            Write-Host "Adding missing language to resource pack: $($LanguageFile.Name)"
            $FinalContent = Update-JsonLanguagePatch "{}" (Read-Utf8File $LanguageFile.FullName)
            $SourceContent = "{}"
            if ($script:ExternalLanguageCache) {
                $SourceLanguagePath = Join-Path $script:ExternalLanguageCache $LanguageFile.Name
                if (Test-Path -LiteralPath $SourceLanguagePath -PathType Leaf) {
                    $SourceContent = Read-Utf8File $SourceLanguagePath
                }
            }
            $FinalContent = Convert-ConfiguredJsonContent $LanguageFile.Name $FinalContent $SourceContent
            Add-TextEntry $OutputArchive "$($Info["TranslationJarPath"])/$($LanguageFile.Name)" $FinalContent
        }
    }
    finally { if ($OutputArchive) { $OutputArchive.Dispose() } }

    Write-Host "Created: $ResourcePackPath"
    Write-Host "Additional JSON languages: $($MissingFiles.Count)"
}

function New-JsonLanguagesResourcePack {
    param([hashtable]$Info, [string]$OutputDir, [string]$MinecraftJar)

    if (-not $Info["JsonLanguagesInResourcePack"]) { return }

    $ResourcePackPath = Join-Path $OutputDir "translations_resourcepack.zip"
    if (Test-Path $ResourcePackPath) { Remove-Item $ResourcePackPath -Force }

    # The resource pack contains only translation entries explicitly supplied
    # by this project. Do not download or copy full Mojang language files.
    # en_us.json is intentionally excluded because it is patched inside the JAR.
    $PackMetaPath = Join-Path $LangDir "pack.mcmeta"
    if (-not (Test-Path -LiteralPath $PackMetaPath -PathType Leaf)) {
        throw "Resource pack pack.mcmeta was not found: $PackMetaPath"
    }
    $PackMeta = Read-Utf8File $PackMetaPath

    $LanguagePatches = @{}
    foreach ($File in $script:CustomJsonLanguageFiles) {
        if ($File.Name -ieq "en_us.json") { continue }

        $PatchObject = Read-Utf8File $File.FullName | ConvertFrom-Json
        if ($null -ne $PatchObject -and @($PatchObject.PSObject.Properties).Count -gt 0) {
            $PatchContent = $PatchObject | ConvertTo-Json -Depth 100
            $SourceContent = "{}"
            $SourceArchive = $null
            try {
                $SourceArchive = [System.IO.Compression.ZipFile]::OpenRead($MinecraftJar)
                $SourceEntryName = "$($Info["TranslationJarPath"])/$($File.Name)"
                $SourceEntry = $SourceArchive.Entries | Where-Object {
                    $_.FullName -ieq $SourceEntryName
                } | Select-Object -First 1
                if ($SourceEntry) {
                    $SourceContent = Read-LanguageEntry $SourceEntry
                }
            }
            finally {
                if ($SourceArchive) { $SourceArchive.Dispose() }
            }
            if ($SourceContent -eq "{}" -and $script:ExternalLanguageCache) {
                $SourceLanguagePath = Join-Path $script:ExternalLanguageCache $File.Name
                if (Test-Path -LiteralPath $SourceLanguagePath -PathType Leaf) {
                    $SourceContent = Read-Utf8File $SourceLanguagePath
                }
            }
            $LanguagePatches[$File.Name] = Convert-ConfiguredJsonContent $File.Name $PatchContent $SourceContent
        }
    }

    # Also emit configured replacements for language files already present in
    # the original JAR, even when the project has no separate patch file for them.
    foreach ($LanguageCode in $script:WordReplacementConfig.Keys) {
        $LanguageName = "$LanguageCode.json"
        $SourceContent = $null
        $SourceArchive = $null
        try {
            $SourceArchive = [System.IO.Compression.ZipFile]::OpenRead($MinecraftJar)
            $SourceEntryName = "$($Info["TranslationJarPath"])/$LanguageName"
            $SourceEntry = $SourceArchive.Entries | Where-Object {
                $_.FullName -ieq $SourceEntryName
            } | Select-Object -First 1
            if ($SourceEntry) { $SourceContent = Read-LanguageEntry $SourceEntry }
        }
        finally {
            if ($SourceArchive) { $SourceArchive.Dispose() }
        }
        if ([string]::IsNullOrWhiteSpace($SourceContent)) { continue }

        $ReplacedSource = Convert-ConfiguredJsonContent $LanguageName $SourceContent $SourceContent
        $SourceObject = $SourceContent | ConvertFrom-Json
        $ReplacedObject = $ReplacedSource | ConvertFrom-Json
        $PatchObject = [ordered]@{}
        if ($LanguagePatches.ContainsKey($LanguageName)) {
            $ExistingPatch = $LanguagePatches[$LanguageName] | ConvertFrom-Json
            foreach ($ExistingProperty in $ExistingPatch.PSObject.Properties) {
                $PatchObject[$ExistingProperty.Name] = $ExistingProperty.Value
            }
        }

        $LanguageConfig = $script:WordReplacementConfig[$LanguageCode]
        foreach ($ReplacedProperty in $ReplacedObject.PSObject.Properties) {
            $Key = $ReplacedProperty.Name
            $OriginalProperty = $SourceObject.PSObject.Properties[$Key]
            if ($null -eq $OriginalProperty) { continue }
            $Changed = ([string]$OriginalProperty.Value -cne [string]$ReplacedProperty.Value)
            if (-not $Changed) { continue }

            # Explicit key rules take priority over project patches. Word rules
            # fill only keys not already supplied by a project patch.
            if ($LanguageConfig['keys'].ContainsKey($Key) -or -not $PatchObject.Contains($Key)) {
                $PatchObject[$Key] = $ReplacedProperty.Value
            }
        }

        if ($PatchObject.Count -gt 0) {
            $LanguagePatches[$LanguageName] = $PatchObject | ConvertTo-Json -Depth 100
        }
    }

    $Archive = $null
    try {
        $Archive = [System.IO.Compression.ZipFile]::Open($ResourcePackPath, [System.IO.Compression.ZipArchiveMode]::Create)
        Add-TextEntry $Archive "pack.mcmeta" $PackMeta
        foreach ($Name in @($LanguagePatches.Keys | Sort-Object)) {
            Write-Host "Adding project translation entries to resource pack: $Name"
            Add-TextEntry $Archive "$($Info["TranslationJarPath"])/$Name" $LanguagePatches[$Name]
        }

    } finally { if ($Archive) { $Archive.Dispose() } }

    Write-Host "Created: $ResourcePackPath"
    Write-Host "Language files with project translation entries: $($LanguagePatches.Count)"
    Write-Host "Only entries from project translation files are included; en_us.json remains patched in the JAR."
}

function Export-JsonLanguages {
    param([hashtable]$Info, [string]$MinecraftJar, [string]$OutputDir)

    $OutputLangDir = Join-Path $OutputDir ($Info["TranslationJarPath"] -replace '/', '\')
    New-Item -ItemType Directory -Force -Path $OutputLangDir | Out-Null
    $LanguageContents = @{}

    # Start with all downloaded official languages, including languages
    # which are not embedded in the client JAR.
    if ($Info["ExternalLanguageSource"] -and $script:ExternalLanguageCache) {
        $LanguageExtension = [string]$Info["LanguageFileExtension"]
        if ([string]::IsNullOrWhiteSpace($LanguageExtension)) {
            $LanguageExtension = ".lang"
        }
        foreach ($LanguageFile in Get-ChildItem -Path $script:ExternalLanguageCache -Filter "*$LanguageExtension" -File) {
            $LanguageContents[$LanguageFile.Name] = Read-Utf8File $LanguageFile.FullName
        }
    }

    $Archive = $null
    try {
        $Archive = [System.IO.Compression.ZipFile]::OpenRead($MinecraftJar)
        foreach ($Entry in $Archive.Entries) {
            if ($Entry.FullName.StartsWith("$($Info["TranslationJarPath"])/", [System.StringComparison]::OrdinalIgnoreCase) -and
                $Entry.FullName.EndsWith(".json", [System.StringComparison]::OrdinalIgnoreCase)) {
                $LanguageName = [System.IO.Path]::GetFileName($Entry.FullName)
                if (-not $LanguageContents.ContainsKey($LanguageName)) {
                    $LanguageContents[$LanguageName] = Read-LanguageEntry $Entry
                }
            }
        }
    }
    finally { if ($Archive) { $Archive.Dispose() } }

    foreach ($LanguageName in @($LanguageContents.Keys | Sort-Object)) {
        $OriginalContent = [string]$LanguageContents[$LanguageName]
        $FinalContent = Convert-JsonLanguageContent $LanguageName $OriginalContent

        if ($LanguageName -ieq "en_us.json") {
            [System.IO.File]::WriteAllText((Join-Path $OutputLangDir $LanguageName), $FinalContent, [System.Text.Encoding]::UTF8)
            continue
        }

        # Для 20w14infinite и 3D Shareware все остальные языки идут только в translations_resourcepack.zip
        if ($Info["JsonLanguagesInResourcePack"]) {
            continue
        }

        $DeltaContent = Get-ChangedJsonContent $OriginalContent $FinalContent
        $DeltaObject = $DeltaContent | ConvertFrom-Json
        if (@($DeltaObject.PSObject.Properties).Count -eq 0) { continue }
        [System.IO.File]::WriteAllText((Join-Path $OutputLangDir $LanguageName), $DeltaContent, [System.Text.Encoding]::UTF8)
    }
    Write-Host "JSON language files prepared: $OutputLangDir"
    Write-Host "JSON language files exported: $($LanguageContents.Count)"
}

# ============================================================
# Texture helpers
#
# Returns an ordered map:  jar entry name -> full file path
# ============================================================

function Get-TextureEntries {

    param(
        [hashtable]$Info
    )

    $Result = [ordered]@{}

    if ($Info.ContainsKey("TextureDir")) {
        $TextureRoot = Join-Path $Root $Info["TextureDir"]

        if (-not (Test-Path $TextureRoot)) {
            Write-Host "Texture directory not found - skipping textures: $TextureRoot"
        }
        else {
            $TextureRoot = (Resolve-Path $TextureRoot).Path.TrimEnd('\', '/')
            $JarBase = ([string]$Info["TextureJarPath"]).Trim('/', '\')

            foreach ($File in Get-ChildItem -Path $TextureRoot -Recurse -File) {
                $Relative = $File.FullName.Substring($TextureRoot.Length).TrimStart('\', '/')
                $Relative = $Relative -replace '\\', '/'
                $Result["$JarBase/$Relative"] = $File.FullName
            }
        }
    }

    # 20w14infinite fine_item textures: copy PNG files only, preserving
    # subdirectories, into assets/minecraft/textures/item/.
    $FineItemTextureDir = [string]$Info["FineItemTextureDir"]
    if (-not [string]::IsNullOrWhiteSpace($FineItemTextureDir)) {
        $FineItemSourceDir = Join-Path $Root $FineItemTextureDir

        if (Test-Path -LiteralPath $FineItemSourceDir -PathType Container) {
            $FineItemRoot = (Resolve-Path -LiteralPath $FineItemSourceDir).Path.TrimEnd('\', '/')
            $FineItemFiles = @(
                Get-ChildItem -LiteralPath $FineItemRoot -File -Recurse |
                Where-Object { $_.Extension -ieq ".png" }
            )

            foreach ($File in $FineItemFiles) {
                $Relative = $File.FullName.Substring($FineItemRoot.Length).TrimStart('\', '/')
                $Relative = $Relative -replace '\\', '/'
                $Result["assets/minecraft/textures/item/$Relative"] = $File.FullName
            }

            Write-Host "Fine item PNG textures found: $($FineItemFiles.Count)"
        }
        else {
            Write-Host "Fine item texture directory not found - skipping: $FineItemSourceDir" -ForegroundColor Yellow
        }
    }

    # Localized ORDER files are copied from the ORDER subfolder into the JAR root,
    # beside the original ORDER.FRM and class files. Do not recurse into folders.
    if ($Info["Id"] -eq "3D-Shareware-v1.34") {
        $OrderRoot = Join-Path $Root "3D Shareware v1.34\ORDER"
        if (Test-Path -LiteralPath $OrderRoot -PathType Container) {
            foreach ($File in Get-ChildItem -LiteralPath $OrderRoot -File) {
                $Result[$File.Name] = $File.FullName
            }
        }
        else {
            Write-Host "ORDER directory not found - skipping ORDER files: $OrderRoot" -ForegroundColor Yellow
        }
    }

    # Version-specific localized loading screens belong in the JAR,
    # not in translations_resourcepack.zip.
    $LoadingTextureDir = [string]$Info["LoadingTextureDir"]
    if (-not [string]::IsNullOrWhiteSpace($LoadingTextureDir)) {
        $LoadingSourceDir = Join-Path $Root $LoadingTextureDir
        if (Test-Path -LiteralPath $LoadingSourceDir -PathType Container) {
            $LoadingRoot = (Resolve-Path -LiteralPath $LoadingSourceDir).Path.TrimEnd('\', '/')
            foreach ($File in Get-ChildItem -LiteralPath $LoadingRoot -File -Recurse) {
                $Relative = $File.FullName.Substring($LoadingRoot.Length).TrimStart('\', '/')
                $Relative = $Relative -replace '\\', '/'
                $Result["assets/minecraft/textures/gui/$Relative"] = $File.FullName
            }
        }
        else {
            Write-Host "Loading texture directory not found - skipping JAR textures: $LoadingSourceDir" -ForegroundColor Yellow
        }
    }

    # Localized hotbar textures belong in the JAR under
    # assets/minecraft/textures/gui/, alongside loading textures.
    $HotbarTextureDir = [string]$Info["HotbarTextureDir"]
    if (-not [string]::IsNullOrWhiteSpace($HotbarTextureDir)) {
        $HotbarSourceDir = Join-Path $Root $HotbarTextureDir

        if (Test-Path -LiteralPath $HotbarSourceDir -PathType Container) {
            $HotbarRoot = (Resolve-Path -LiteralPath $HotbarSourceDir).Path.TrimEnd('\', '/')
            $HotbarFiles = @(Get-ChildItem -LiteralPath $HotbarRoot -File -Recurse)

            foreach ($File in $HotbarFiles) {
                $Relative = $File.FullName.Substring($HotbarRoot.Length).TrimStart('\', '/')
                $Relative = $Relative -replace '\\', '/'
                $Result["assets/minecraft/textures/gui/$Relative"] = $File.FullName
            }

            Write-Host "Hotbar texture files found: $($HotbarFiles.Count)"
        }
        else {
            Write-Host "Hotbar texture directory not found - skipping JAR textures: $HotbarSourceDir" -ForegroundColor Yellow
        }
    }

    # Localized splash text files are inserted into the JAR under
    # assets/minecraft/texts/, where dux.class looks for them.
    $SplashDir = [string]$Info["SplashDir"]
    if (-not [string]::IsNullOrWhiteSpace($SplashDir)) {
        $SplashSourceDir = Join-Path $Root $SplashDir

        if (Test-Path -LiteralPath $SplashSourceDir -PathType Container) {
            $SplashRoot = (Resolve-Path -LiteralPath $SplashSourceDir).Path.TrimEnd('\', '/')
            $SplashFiles = @(Get-ChildItem -LiteralPath $SplashRoot -File -Recurse)

            foreach ($File in $SplashFiles) {
                $Relative = $File.FullName.Substring($SplashRoot.Length).TrimStart('\', '/')
                $Relative = $Relative -replace '\\', '/'
                $Result["assets/minecraft/texts/$Relative"] = $File.FullName
            }

            Write-Host "Splash text files found: $($SplashFiles.Count)"
        }
        else {
            Write-Host "Splash directory not found - skipping localized splashes: $SplashSourceDir" -ForegroundColor Yellow
        }
    }

    # Localized boss-mode textures
    $BossModeTextureDir = [string]$Info["BossModeTextureDir"]
    if (-not [string]::IsNullOrWhiteSpace($BossModeTextureDir)) {
        $BossModeSourceDir = Join-Path $Root $BossModeTextureDir

        if (Test-Path -LiteralPath $BossModeSourceDir -PathType Container) {
            $BossModeRoot = (Resolve-Path -LiteralPath $BossModeSourceDir).Path.TrimEnd('\', '/')
            $BossModeFiles = @(Get-ChildItem -LiteralPath $BossModeRoot -Recurse -File)

            foreach ($File in $BossModeFiles) {
                $Relative = $File.FullName.Substring($BossModeRoot.Length).TrimStart('\', '/')
                $Relative = $Relative -replace '\\', '/'
                $Result["assets/minecraft/textures/gui/$Relative"] = $File.FullName
            }

            Write-Host "Boss-mode texture files found: $($BossModeFiles.Count)"
        }
        else {
            Write-Host "Boss-mode texture directory not found: $BossModeSourceDir" -ForegroundColor Yellow
        }
    }
    return $Result
}

# ============================================================
# Create additional language resource pack
#
# Contains only custom languages which are NOT part of the
# original language set of the version.
# ============================================================

function New-AdditionalLanguagesPack {

    param(
        [hashtable]$Info,
        [string]$OutputDir
    )

    if (-not $Info["ExternalLanguageSource"]) {
        return
    }

    $PackMetaPath = Join-Path `
        $LangDir `
        "pack.mcmeta"

    if (-not (Test-Path $PackMetaPath)) {

        throw @"
Resource pack pack.mcmeta was not found:

$PackMetaPath

Create:
$($Info["TranslationDir"])\pack.mcmeta
"@
    }

    $ResourcePackPath = Join-Path `
        $OutputDir `
        "additional_languages_resourcepack.zip"

    if (Test-Path $ResourcePackPath) {
        Remove-Item $ResourcePackPath -Force
    }

    Write-Host ""
    Write-Host "Creating $($Info["DisplayName"]) additional language resource pack..."

    $OutputArchive = $null
    $AddedLanguages = 0

    try {

        $OutputArchive = [System.IO.Compression.ZipFile]::Open(
            $ResourcePackPath,
            [System.IO.Compression.ZipArchiveMode]::Create
        )

        # ----------------------------------------------------
        # Add pack.mcmeta
        # ----------------------------------------------------

        Write-Host "Adding resource-pack metadata: pack.mcmeta"

        Add-FileEntry `
            $OutputArchive `
            "pack.mcmeta" `
            $PackMetaPath

        # ----------------------------------------------------
        # Languages supplied by the original language set.
        # Everything in this cache belongs in the JAR.
        # ----------------------------------------------------

        $ExternalLanguages = @{}

        foreach ($LanguageFile in Get-ChildItem `
            -Path $script:ExternalLanguageCache `
            -Filter "*.lang" `
            -File) {

            $ExternalLanguages[$LanguageFile.Name] = $true
        }

        Write-Host "Original languages: $($ExternalLanguages.Count)"

        # ----------------------------------------------------
        # Add only custom languages which are NOT part of
        # the original language set.
        # ----------------------------------------------------

        foreach ($LanguageFile in $script:CustomLanguageFiles) {

            $LanguageName = $LanguageFile.Name

            if ($ExternalLanguages.ContainsKey($LanguageName)) {
                continue
            }

            Write-Host "Adding additional language: $LanguageName"

            $Content = Read-Utf8File `
                $LanguageFile.FullName

            $FinalContent = Convert-LanguageContent `
                $LanguageName `
                $Content

            Add-TextEntry `
                $OutputArchive `
                "assets/minecraft/lang/$LanguageName" `
                $FinalContent

            $AddedLanguages++
        }

        # Include only changed entries for languages supplied by the external
        # vanilla language set. This lets the pack override changed terminology
        # without copying every original translation into the built assets.
        foreach ($LanguageFile in Get-ChildItem `
            -Path $script:ExternalLanguageCache `
            -Filter "*.lang" `
            -File) {

            $LanguageName = $LanguageFile.Name
            $OriginalContent = Read-Utf8File $LanguageFile.FullName
            $FinalContent = Convert-LanguageContent $LanguageName $OriginalContent
            $DeltaContent = Get-ChangedLangContent $OriginalContent $FinalContent
            if ([string]::IsNullOrWhiteSpace($DeltaContent)) { continue }

            Write-Host "Adding changed language entries: $LanguageName"
            Add-TextEntry `
                $OutputArchive `
                "assets/minecraft/lang/$LanguageName" `
                $DeltaContent
            $AddedLanguages++
        }

    }
    finally {

        if ($OutputArchive) {
            $OutputArchive.Dispose()
        }
    }

    Write-Host ""
    Write-Host "Created: $ResourcePackPath"
    Write-Host "Additional languages: $AddedLanguages"
}

# ============================================================
# Export processed languages
# ============================================================

function Export-ProcessedLanguages {

    param(
        [hashtable]$Info,
        [string]$MinecraftJar,
        [string]$OutputDir,
        [bool]$HasLanguagesFile
    )

    if ($Info["ProcessLanguages"] -eq $false) {
        Write-Host "Language processing disabled for $($Info["DisplayName"])."
        return
    }

    # --------------------------------------------------------
    # Versions with an external language source install their
    # additional languages through the resource pack.
    # Do NOT create assets/minecraft/lang in the .class output.
    # --------------------------------------------------------

    if ($Info["ExternalLanguageSource"]) {
        Write-Host ""
        Write-Host "Languages are provided by additional_languages_resourcepack.zip."
        Write-Host "No language files will be exported to the .class output."
        return
    }

    $OutputLangDir = Join-Path `
        $OutputDir `
        $Info["TranslationJarPath"]

    if (Test-Path $OutputLangDir) {
        Remove-Item $OutputLangDir -Recurse -Force
    }

    New-Item `
        -ItemType Directory `
        -Force `
        -Path $OutputLangDir | Out-Null

    Write-Host ""
    Write-Host "Preparing language files for manual installation..."

    $SourceArchive = $null

    try {

        $SourceArchive = [System.IO.Compression.ZipFile]::OpenRead(
            $MinecraftJar
        )

        foreach ($Entry in $SourceArchive.Entries) {

            $EntryName = $Entry.FullName

            if (
                $EntryName.StartsWith(
                    "$($Info["TranslationJarPath"])/",
                    [System.StringComparison]::OrdinalIgnoreCase
                ) -and
                $EntryName.EndsWith(
                    ".lang",
                    [System.StringComparison]::OrdinalIgnoreCase
                )
            ) {

                $LanguageName = [System.IO.Path]::GetFileName(
                    $EntryName
                )

                $ArchiveContent = Read-LanguageEntry $Entry

                $FinalContent = Convert-LanguageContent `
                    $LanguageName `
                    $ArchiveContent

                # The manual-installation assets contain only changed entries:
                # configured replacements and keys introduced/changed by lang/.
                $DeltaContent = Get-ChangedLangContent $ArchiveContent $FinalContent
                if ([string]::IsNullOrWhiteSpace($DeltaContent)) { continue }

                $OutputLanguagePath = Join-Path `
                    $OutputLangDir `
                    $LanguageName

                [System.IO.File]::WriteAllText(
                    $OutputLanguagePath,
                    $DeltaContent,
                    [System.Text.Encoding]::UTF8
                )
            }
        }

        # ----------------------------------------------------
        # Add custom languages which do not exist in the JAR
        # ----------------------------------------------------

        foreach ($LanguageFile in $CustomLanguageFiles) {

            $LanguageName = $LanguageFile.Name

            $OutputLanguagePath = Join-Path `
                $OutputLangDir `
                $LanguageName

            if (Test-Path $OutputLanguagePath) {
                continue
            }

            Write-Host "Adding new language: $LanguageName"

            $Content = Read-Utf8File `
                $LanguageFile.FullName

            $FinalContent = Convert-LanguageContent `
                $LanguageName `
                $Content

            [System.IO.File]::WriteAllText(
                $OutputLanguagePath,
                $FinalContent,
                [System.Text.Encoding]::UTF8
            )
        }

        # ----------------------------------------------------
        # languages.txt - only for 2.0
        # ----------------------------------------------------

        if ($HasLanguagesFile) {

            if (Test-Path $LanguagesFile) {

                Write-Host "Adding custom: $($Info["TranslationJarPath"])/languages.txt"

                Copy-Item `
                    $LanguagesFile `
                    (Join-Path $OutputLangDir "languages.txt") `
                    -Force
            }
        }

    }
    finally {

        if ($SourceArchive) {
            $SourceArchive.Dispose()
        }
    }

    Write-Host "Language files prepared: $OutputLangDir"
}

# ============================================================
# Export textures for .class output
# ============================================================

function Export-Textures {

    param(
        [System.Collections.IDictionary]$TextureEntries,
        [string]$OutputDir
    )

    if (-not $TextureEntries -or $TextureEntries.Count -eq 0) {
        return
    }

    Write-Host ""
    Write-Host "Copying textures for manual installation..."

    foreach ($EntryName in $TextureEntries.Keys) {

        $Destination = Join-Path `
            $OutputDir `
            ($EntryName -replace '/', '\')

        $DestinationDir = Split-Path $Destination -Parent

        New-Item `
            -ItemType Directory `
            -Force `
            -Path $DestinationDir | Out-Null

        Copy-Item `
            $TextureEntries[$EntryName] `
            $Destination `
            -Force

        Write-Host "Texture: $EntryName"
    }
}

# ============================================================
# Patch 15w14a's original avq.class without recompiling it.
# This avoids requiring ICU4J, which avq.java imports.
# ============================================================

function Update-15w14aFontFixClass {
    param(
        [string]$MinecraftJar,
        [string]$OutputClass
    )

    $Archive = $null
    $InputStream = $null

    try {
        $Archive = [System.IO.Compression.ZipFile]::OpenRead($MinecraftJar)
        $Entry = $Archive.GetEntry("avq.class")

        if ($null -eq $Entry) {
            throw "Original avq.class was not found in $MinecraftJar"
        }

        $InputStream = $Entry.Open()
        $Memory = New-Object System.IO.MemoryStream
        try {
            $InputStream.CopyTo($Memory)
            [byte[]]$Bytes = $Memory.ToArray()
        }
        finally {
            $Memory.Dispose()
        }
    }
    finally {
        if ($InputStream) { $InputStream.Dispose() }
        if ($Archive) { $Archive.Dispose() }
    }

    # Exact bytecode sequence in avq.a(char), including surrounding
    # instructions. Keep code length and branch offsets unchanged.
    [byte[]]$Pattern = @(
        0x15, 0x04, 0x10, 0x07, 0xA4, 0x00, 0x09,
        0x10, 0x0F, 0x36, 0x04, 0x03, 0x3E,
        0x84, 0x04, 0x01, 0x15, 0x04, 0x1D, 0x64,
        0x05, 0x6C, 0x04, 0x60, 0xAC
    )

    # Pop the two comparison operands, jump over the obsolete
    # wide-glyph adjustment, and NOP the remaining bytes.
    [byte[]]$Replacement = @(
        0x58, 0xA7, 0x00, 0x08, 0x00, 0x00, 0x00, 0x00, 0x00
    )

    $MatchIndex = -1
    $MatchCount = 0

    for ($i = 0; $i -le ($Bytes.Length - $Pattern.Length); $i++) {
        $LanguageMatches = $true
        for ($j = 0; $j -lt $Pattern.Length; $j++) {
            if ($Bytes[$i + $j] -ne $Pattern[$j]) {
                $LanguageMatches = $false
                break
            }
        }

        if ($LanguageMatches) {
            $MatchIndex = $i
            $MatchCount++
        }
    }

    if ($MatchCount -ne 1) {
        throw "Could not safely patch avq.class: expected one exact bytecode match, found $MatchCount. No class was modified."
    }

    [Array]::Copy($Replacement, 0, $Bytes, ($MatchIndex + 4), $Replacement.Length)

    [System.IO.File]::WriteAllBytes($OutputClass, $Bytes)
    Write-Host "Applied MC-23952 bytecode patch to original avq.class."
}

# ============================================================
# Build one version
# ============================================================

function New-Version {

    param(
        [hashtable]$Info
    )

    $script:CurrentVersionId = $Info["Id"]

    $script:LangDir = Join-Path `
        $Root `
        $Info["TranslationDir"]

    $script:LanguagesFile = Join-Path `
        $LangDir `
        "languages.txt"

    # Reset per-version state.
    $script:EnglishOverrideMap = @{}
    $script:ExternalLanguageCache = $null
    $script:CustomJsonLanguageFiles = @()
    $script:ApplyVanillaFixes = ($Info["ApplyVanillaFixes"] -ne $false)

    if ($Info["ProcessLanguages"] -ne $false -and -not (Test-Path $LangDir)) {

        throw @"
Translation directory not found:

$LangDir

Create:

$($Info["TranslationDir"])\
"@
    }

    if ($Info["HasLanguagesFile"]) {

        if (Test-Path $LanguagesFile) {

            Write-Host "languages.txt found: $LanguagesFile"

        }
        else {

            Write-Host "languages.txt not found - it will not be copied."
        }
    }

    # --------------------------------------------------------
    # External language source (15w14a, 1.RV-Pre1)
    # --------------------------------------------------------

    if ($Info["ExternalLanguageSource"]) {

        if ($Info["JsonLanguagesInResourcePack"]) {
            # These versions need no downloaded vanilla language bundle:
            # en_us.json is extracted from the original JAR below, while the
            # resource pack is built only from this project's translation files.
            $CacheName = [string]$Info["LanguageCacheDir"]
            if ([string]::IsNullOrWhiteSpace($CacheName)) { $CacheName = "$($Info["Id"])-lang" }
            $script:ExternalLanguageCache = Join-Path $DepsDir $CacheName
            New-Item -ItemType Directory -Force -Path $script:ExternalLanguageCache | Out-Null
            Write-Host "Skipping Mojang language downloads; only en_us.json will be extracted from the original JAR."
        }
        else {
            Initialize-ExternalLanguages $Info
        }
    }

    # --------------------------------------------------------
    # Find custom language patches
    # --------------------------------------------------------

    if ($Info["ProcessLanguages"] -eq $false) {
        $script:CustomLanguageFiles = @()
    }
    else {
        $script:CustomLanguageFiles = @(
            Get-ChildItem `
                -Path $LangDir `
                -Filter "*.lang" `
                -File
        )
    }

    if ($Info["JsonLanguageProcessing"]) {
        $script:CustomJsonLanguageFiles = @(Get-ChildItem -Path $LangDir -Filter "*.json" -File)
    }
    else {
        $script:CustomJsonLanguageFiles = @()
    }

    # --------------------------------------------------------
    # Read en_US.lang as a GLOBAL English override
    # --------------------------------------------------------

    if ($Info["ExternalLanguageSource"]) {

        $EnglishOverridePath = Join-Path `
            $LangDir `
            "en_US.lang"

        if (Test-Path $EnglishOverridePath) {

            Write-Host ""
            Write-Host "Loading global English overrides:"
            Write-Host "  $EnglishOverridePath"

            $EnglishOverrideContent = Read-Utf8File `
                $EnglishOverridePath

            $script:EnglishOverrideMap = Convert-LangToMap `
                $EnglishOverrideContent

            Write-Host "English override keys: $($script:EnglishOverrideMap.Count)"

        }
        else {

            Write-Host ""
            Write-Host "No custom en_US.lang found."
            Write-Host "Global English overrides are disabled."
        }
    }

    Write-Host ""
    Write-Host "Translation directory: $($Info["TranslationDir"])"
    Write-Host "Translation patches found:"

    if ($CustomLanguageFiles.Count -eq 0) {

        Write-Host "  None"

    }
    else {

        foreach ($LanguageFile in $CustomLanguageFiles) {
            Write-Host "  $($LanguageFile.Name)"
        }
    }

    # --------------------------------------------------------
    # Textures
    # --------------------------------------------------------

    $TextureEntries = Get-TextureEntries $Info

    Write-Host ""
    Write-Host "Textures found: $($TextureEntries.Count)"

    # 20w14infinite requires both language-specific fine_item textures.
    # Fail early instead of silently building a JAR that falls back to English.
    if ($Info["Id"] -eq "20w14infinite") {
        $RequiredFineItemTextures = @(
            "assets/minecraft/textures/item/fine_item_ru_ru.png"
            "assets/minecraft/textures/item/fine_item_en_us.png"
        )

        foreach ($RequiredTexture in $RequiredFineItemTextures) {
            if (-not $TextureEntries.Contains($RequiredTexture)) {
                throw "Required 20w14infinite fine_item texture is missing: $RequiredTexture. Check FineItemTextureDir and the PNG filenames."
            }
        }

        Write-Host "Both localized fine_item textures are present."
    }

    foreach ($TextureName in $TextureEntries.Keys) {
        Write-Host "  $TextureName"
    }

    Write-Host ""
    Write-Host "============================================================"
    Write-Host "Building $($Info["DisplayName"])"
    Write-Host "============================================================"

    $JarName = [string]$Info["JarName"]

    $MinecraftJar = Join-Path `
        $DepsDir `
        $JarName

    Write-Host "Minecraft JAR: $MinecraftJar"

    Get-File `
        ([string]$Info["Url"]) `
        $MinecraftJar

    # ========================================================
    # Verify Minecraft JAR
    # ========================================================

    if ($Info.ContainsKey("Sha1")) {
        $Hash = (Get-FileHash $MinecraftJar -Algorithm SHA1).Hash
        if ($Hash.ToUpper() -ne $Info["Sha1"].ToUpper()) {
            Remove-Item $MinecraftJar -Force
            throw @"
SHA-1 mismatch for $($Info["DisplayName"])!
Expected:
$($Info["Sha1"])
Got:
$Hash
The downloaded file was deleted.
"@
        }
        Write-Host "SHA-1 OK."
    }
    else {
        $Hash = (Get-FileHash $MinecraftJar -Algorithm SHA256).Hash
        if ($Hash.ToUpper() -ne $Info["Sha256"].ToUpper()) {
            Remove-Item $MinecraftJar -Force
            throw @"
SHA-256 mismatch for $($Info["DisplayName"])!
Expected:
$($Info["Sha256"])
Got:
$Hash
The downloaded file was deleted.
"@
        }
        Write-Host "SHA-256 OK."
    }

    # Keep the game's own en_us language file in the per-version language cache.
    # en_us is often omitted from Mojang's downloadable asset index.
    Copy-EnglishLanguageFromJarToCache $MinecraftJar $Info

    # ========================================================
    # Prepare output directory
    # ========================================================

    $OutputDir = Join-Path `
        $BuildDir `
        $Info["Id"]

    if (Test-Path $OutputDir) {
        Remove-Item $OutputDir -Recurse -Force
    }

    New-Item `
        -ItemType Directory `
        -Force `
        -Path $OutputDir | Out-Null

    # ========================================================
    # Prepare additional language resource pack
    #
    # This is created for BOTH output modes.
    # ========================================================

    if ($Info["JsonLanguagesInResourcePack"]) {
        New-JsonLanguagesResourcePack $Info $OutputDir $MinecraftJar
    }
    elseif ($Info["ExternalLanguageSource"] -and -not $Info["JsonLanguageProcessing"]) {
        New-AdditionalLanguagesPack `
            $Info `
            $OutputDir
    }


    # ========================================================
    # Prepare source/class lists
    # ========================================================

    $SourcesToCompile = @(
        $Info["Sources"]
    )

    $ClassesToReplace = @(
        $Info["Classes"]
    )

    if ($Info["Id"] -eq "3D-Shareware-v1.34") {
        $SourcesToCompile += "3D Shareware v1.34\CuxCompileFixes.java"
        $ClassesToReplace += "CuxCompileFixes.class"
    }

    if ($UseFontFix -and $Info["FontFixSource"]) {

        $ClassesToReplace += $Info["FontFixClass"]

        if ($Info["Id"] -eq "15w14a") {
            Write-Host ""
            Write-Host "Font centering fix enabled:"
            Write-Host "  Source: original avq.class (bytecode patch)"
            Write-Host "  Class:  avq.class"
            Write-Host "  Note: avq.java is not recompiled, so ICU4J is not required."
        }
        else {
            $SourcesToCompile += $Info["FontFixSource"]

            Write-Host ""
            Write-Host "Font centering fix enabled:"
            Write-Host "  Source: $($Info["FontFixSource"])"
            Write-Host "  Class:  $($Info["FontFixClass"])"
        }
    }

    $SourcesToCompile = @(
        $SourcesToCompile |
        Select-Object -Unique
    )

    $ClassesToReplace = @(
        $ClassesToReplace |
        Select-Object -Unique
    )

    # ========================================================
    # Compile sources
    # ========================================================

    $Classpath = @(
        $MinecraftJar
        $LwjglJar
        $LwjglUtilJar
        $CommonsLangJar
        $GuavaJar
        $CommonsIoJar
        $Log4jApiJar
        $Log4jCoreJar
        $BrigadierJar
        $GsonJar
        $AuthlibJar
        $DataFixerUpperJar
        $Jsr305Jar
        $Lwjgl3Jar
        $LwjglGlfwJar
    ) -join [System.IO.Path]::PathSeparator

    if ($Info["Id"] -eq "20w14infinite") {

        Get-File $FastutilJarUrl $FastutilJar
        Get-File $NettyJarUrl $NettyJar
        Get-File $BridgeJarUrl $BridgeJar
        Get-File $AsmJarUrl $AsmJar

        $Classpath += [System.IO.Path]::PathSeparator + $FastutilJar
        $Classpath += [System.IO.Path]::PathSeparator + $NettyJar
        $Classpath += [System.IO.Path]::PathSeparator + $BridgeJar
    }

    if ($Info["Id"] -eq "3D-Shareware-v1.34") {

        Get-File $NettyJarUrl $NettyJar
        Get-File $BridgeJarUrl $BridgeJar

        foreach ($Dependency in @($NettyJar, $BridgeJar)) {

            if (-not (Test-Path -LiteralPath $Dependency)) {
                throw "Required 3D Shareware dependency not found: $Dependency"
            }

            $Classpath += [System.IO.Path]::PathSeparator + $Dependency
        }
    }



    $SourcePaths = @()
    foreach ($SourceRelative in $SourcesToCompile) {
        $Source = Join-Path $Root $SourceRelative
        if (-not (Test-Path $Source)) {
            throw "Source file not found: $Source"
        }
        Write-Host "Source: $SourceRelative"
        $SourcePaths += $Source
    }
    Write-Host ""
    Write-Host "Compiling all selected sources together..."
    & $Javac `
        --release 8 `
        -classpath $Classpath `
        -d $OutputDir `
        $SourcePaths
    if ($LASTEXITCODE -ne 0) {
        throw "Compilation failed."
    }

    if ($Info["Id"] -eq "20w14infinite") {
        $FineItemHelperClass = Join-Path $OutputDir "TranslatableFoolsFineItem.class"
        if (-not (Test-Path -LiteralPath $FineItemHelperClass -PathType Leaf)) {
            throw "Fine-item helper class was not compiled: $FineItemHelperClass"
        }
    }

    # 20w14infinite: patch the original client tick method instead of
    # recompiling the huge decompiled dkx.java (which Vineflower cannot
    # reliably round-trip into compilable Java).
    if ($Info["Id"] -eq "20w14infinite") {

        $PatcherSource = Join-Path $Root "20w14infinite\Patch20w14Client.java"
        if (-not (Test-Path -LiteralPath $PatcherSource -PathType Leaf)) {
            throw "Bytecode patcher source not found: $PatcherSource"
        }

        $PatcherOutputDir = Join-Path $OutputDir "_patcher"
        New-Item -ItemType Directory -Force -Path $PatcherOutputDir | Out-Null

        try {
            Write-Host "Compiling 20w14infinite bytecode patcher..."
            & $Javac `
                --release 8 `
                -classpath $AsmJar `
                -d $PatcherOutputDir `
                $PatcherSource

            if ($LASTEXITCODE -ne 0) {
                throw "Failed to compile the 20w14infinite bytecode patcher."
            }

            $PatchedClientClass = Join-Path $OutputDir "dkx.class"
            Write-Host "Patching original dkx.class (method p()V)..."
            $PatcherClasspath = $PatcherOutputDir + [System.IO.Path]::PathSeparator + $AsmJar
            & (Join-Path $JavaBin "java.exe") `
                -classpath $PatcherClasspath `
                Patch20w14Client `
                $MinecraftJar `
                $PatchedClientClass

            if ($LASTEXITCODE -ne 0) {
                throw "Failed to patch original dkx.class."
            }

            if (-not (Test-Path -LiteralPath $PatchedClientClass -PathType Leaf)) {
                throw "Bytecode patcher did not create $PatchedClientClass"
            }


            # Patch ItemStack.r() so its parsed custom display.Name component
            # passes through the client-only TranslatableFoolsItemNames hook.
            # This starts from the original bin.class, not decompiled Java.
            $ItemNamesPatcherSource = Join-Path $Root "20w14infinite\Patch20w14ItemNames.java"
            if (-not (Test-Path -LiteralPath $ItemNamesPatcherSource -PathType Leaf)) {
                throw "Item-name bytecode patcher source not found: $ItemNamesPatcherSource"
            }

            Write-Host "Compiling 20w14infinite item-name bytecode patcher..."
            & $Javac `
                --release 8 `
                -classpath $AsmJar `
                -d $PatcherOutputDir `
                $ItemNamesPatcherSource

            if ($LASTEXITCODE -ne 0) {
                throw "Failed to compile the 20w14infinite item-name bytecode patcher."
            }

            $PatchedItemStackClass = Join-Path $OutputDir "bin.class"
            Write-Host "Patching original bin.class (method r()Lml;)..."
            & (Join-Path $JavaBin "java.exe") `
                -classpath $PatcherClasspath `
                Patch20w14ItemNames `
                $MinecraftJar `
                $PatchedItemStackClass

            if ($LASTEXITCODE -ne 0) {
                throw "Failed to patch original bin.class."
            }

            if (-not (Test-Path -LiteralPath $PatchedItemStackClass -PathType Leaf)) {
                throw "Item-name bytecode patcher did not create $PatchedItemStackClass"
            }



            # Patch ebq.c(String): resolve the fine_item texture
            # according to the active language, without changing
            # the global texture atlas path resolver.
            $FineItemPatcherSource = Join-Path $Root "20w14infinite\Patch20w14FineItemTexture.java"
            if (-not (Test-Path -LiteralPath $FineItemPatcherSource -PathType Leaf)) {
                throw "Fine-item bytecode patcher source not found: $FineItemPatcherSource"
            }

            Write-Host "Compiling fine-item bytecode patcher..."
            & $Javac `
                --release 8 `
                -classpath $AsmJar `
                -d $PatcherOutputDir `
                $FineItemPatcherSource

            if ($LASTEXITCODE -ne 0) {
                throw "Failed to compile the fine-item bytecode patcher."
            }

            $PatchedModelClass = Join-Path $OutputDir "ebq.class"
            Write-Host "Patching original ebq.class (method c(String):ema)..."

            & (Join-Path $JavaBin "java.exe") `
                -classpath $PatcherClasspath `
                Patch20w14FineItemTexture `
                $MinecraftJar `
                $PatchedModelClass

            if ($LASTEXITCODE -ne 0) {
                throw "Failed to patch original ebq.class."
            }

            if (-not (Test-Path -LiteralPath $PatchedModelClass -PathType Leaf)) {
                throw "Fine-item patcher did not create $PatchedModelClass"
            }


            # Patch the client sign renderer; sign NBT remains untouched.
            $SignsPatcherSource = Join-Path $Root "20w14infinite\Patch20w14Signs.java"
            if (-not (Test-Path -LiteralPath $SignsPatcherSource -PathType Leaf)) {
                throw "Sign bytecode patcher source not found: $SignsPatcherSource"
            }

            Write-Host "Compiling sign bytecode patcher..."
            & $Javac `
                --release 8 `
                -classpath $AsmJar `
                -d $PatcherOutputDir `
                $SignsPatcherSource

            if ($LASTEXITCODE -ne 0) {
                throw "Failed to compile the sign bytecode patcher."
            }



            $PatchedSignRendererClass = Join-Path $OutputDir "ecy.class"
            Write-Host "Patching original ecy.class (client sign renderer)..."

            & (Join-Path $JavaBin "java.exe") `
                -classpath $PatcherClasspath `
                Patch20w14Signs `
                $MinecraftJar `
                $PatchedSignRendererClass

            if ($LASTEXITCODE -ne 0) {
                throw "Failed to patch original ecy.class."
            }

            if (-not (Test-Path -LiteralPath $PatchedSignRendererClass -PathType Leaf)) {
                throw "Sign patcher did not create $PatchedSignRendererClass"
            }

            $BooksPatcherSource = Join-Path $Root "20w14infinite\Patch20w14Books.java"
            if (-not (Test-Path -LiteralPath $BooksPatcherSource -PathType Leaf)) {
                throw "Book bytecode patcher source not found: $BooksPatcherSource"
            }

            Write-Host "Compiling book bytecode patcher..."
            & $Javac `
                --release 8 `
                -classpath $AsmJar `
                -d $PatcherOutputDir `
                $BooksPatcherSource

            if ($LASTEXITCODE -ne 0) {
                throw "Failed to compile the book bytecode patcher."
            }

            Write-Host "Patching bkc.class and dqo.class (written book localization)..."
            & (Join-Path $JavaBin "java.exe") `
                -classpath $PatcherClasspath `
                Patch20w14Books `
                $MinecraftJar `
                $OutputDir

            if ($LASTEXITCODE -ne 0) {
                throw "Failed to patch written book classes."
            }



            # Patch eff.a(entity,...): substitute names only at the client-side
            # entity-name rendering call. Entity NBT and server data stay intact.
            $IsolationNamesPatcherSource = Join-Path $Root "20w14infinite\Patch20w14IsolationNames.java"

            if (-not (Test-Path -LiteralPath $IsolationNamesPatcherSource -PathType Leaf)) {
                throw "Isolation entity-name patcher source not found: $IsolationNamesPatcherSource"
            }

            Write-Host "Compiling client-side isolation entity-name patcher..."

            & $Javac `
                --release 8 `
                -classpath $AsmJar `
                -d $PatcherOutputDir `
                $IsolationNamesPatcherSource

            if ($LASTEXITCODE -ne 0) {
                throw "Failed to compile the isolation entity-name patcher."
            }

            $PatcherClasspath = $PatcherOutputDir + [System.IO.Path]::PathSeparator + $AsmJar
            $PatchedEntityRendererClass = Join-Path $OutputDir "eff.class"

            Write-Host "Patching original eff.class (client entity-name rendering)..."

            & (Join-Path $JavaBin "java.exe") `
                -classpath $PatcherClasspath `
                Patch20w14IsolationNames `
                $MinecraftJar `
                $PatchedEntityRendererClass

            if ($LASTEXITCODE -ne 0) {
                throw "Failed to patch client-side entity-name rendering."
            }

            if (-not (Test-Path -LiteralPath $PatchedEntityRendererClass -PathType Leaf)) {
                throw "Isolation entity-name patcher did not create $PatchedEntityRendererClass"
            }


        }
        finally {
            # The patcher is a build-time utility; its classes must not remain
            # beside the final modded JAR or be included in the output folder.
            if (Test-Path -LiteralPath $PatcherOutputDir -PathType Container) {
                Remove-Item -LiteralPath $PatcherOutputDir -Recurse -Force
                Write-Host "Removed temporary bytecode patcher directory."
            }
        }
    }

    foreach ($ClassName in $ClassesToReplace) {

        # 15w14a avq.class is created later by the bytecode patch,
        # not by javac.
        if ($UseFontFix -and
            $Info["Id"] -eq "15w14a" -and
            $ClassName -eq "avq.class") {
            continue
        }

        $ClassOutput = Join-Path $OutputDir $ClassName
        if (-not (Test-Path $ClassOutput)) {
            throw "Compilation finished but $ClassOutput was not created."
        }
        Write-Host "Created: $ClassOutput"
    }

    # ========================================================
    # Apply 15w14a font fix to the original class bytecode
    # ========================================================

    if ($UseFontFix -and $Info["Id"] -eq "15w14a") {
        $PatchedFontClass = Join-Path $OutputDir "avq.class"
        Update-15w14aFontFixClass $MinecraftJar $PatchedFontClass
    }

    # ========================================================
    # Export processed languages + textures for .class files
    # ========================================================

    if ($OutputFormat -eq "classes") {

        if ($Info["JsonLanguageProcessing"]) {
            Export-JsonLanguages $Info $MinecraftJar $OutputDir
        }
        else {
            Export-ProcessedLanguages `
                $Info `
                $MinecraftJar `
                $OutputDir `
                $Info["HasLanguagesFile"]
        }

        Export-Textures `
            $TextureEntries `
            $OutputDir
    }


    # ========================================================
    # Create jar-mod ZIP (for Prism Launcher / MultiMC)
    # ========================================================

    if ($OutputFormat -eq "jarmod") {

        if ($Info["JsonLanguageProcessing"]) {
            Export-JsonLanguages $Info $MinecraftJar $OutputDir
        }
        else {
            Export-ProcessedLanguages `
                $Info `
                $MinecraftJar `
                $OutputDir `
                $Info["HasLanguagesFile"]
        }

        Export-Textures `
            $TextureEntries `
            $OutputDir

        $JarModPath = Join-Path $OutputDir "$($Info["Id"])-jarmod.zip"
        if (Test-Path -LiteralPath $JarModPath) {
            Remove-Item -LiteralPath $JarModPath -Force
        }

        Write-Host ""
        Write-Host "Creating jar-mod archive..."

        $ModArchive = $null
        try {
            $ModArchive = [System.IO.Compression.ZipFile]::Open(
                $JarModPath,
                [System.IO.Compression.ZipArchiveMode]::Create
            )

            foreach ($File in Get-ChildItem -Path $OutputDir -Recurse -File) {
                if ($File.FullName -eq $JarModPath) { continue }
                if ($File.Name -eq "translations_resourcepack.zip" -or
                    $File.Name -eq "additional_languages_resourcepack.zip") {
                    continue
                }

                $RelativePath = $File.FullName.Substring($OutputDir.Length).TrimStart('\', '/') -replace '\\', '/'
                Add-FileEntry $ModArchive $RelativePath $File.FullName
            }
        }
        finally {
            if ($ModArchive) {
                $ModArchive.Dispose()
            }
        }

        # Удаляем распакованные классы и папки, оставляя только готовые ZIP-архивы
        foreach ($Item in Get-ChildItem -Path $OutputDir) {
            if ($Item.Name -eq "$($Info["Id"])-jarmod.zip" -or
                $Item.Name -eq "translations_resourcepack.zip" -or
                $Item.Name -eq "additional_languages_resourcepack.zip") {
                continue
            }
            Remove-Item -LiteralPath $Item.FullName -Recurse -Force
        }

        Write-Host "Created: $JarModPath"
    }


    # ========================================================
    # Create modded JAR
    # ========================================================

    if ($OutputFormat -eq "jar") {

        # javac may generate extra top-level class files for anonymous or
        # inner classes (for example, bvh$1.class). Include all generated
        # class files in the JAR, not only the explicitly listed classes.
        $CompiledClassFiles = @(
            Get-ChildItem -Path $OutputDir -Filter "*.class" -File |
            Sort-Object Name
        )
        if ($CompiledClassFiles.Count -eq 0) {
            throw "No compiled .class files were found in $OutputDir"
        }
        $CompiledClassNames = @{}
        foreach ($CompiledClassFile in $CompiledClassFiles) {
            $CompiledClassNames[$CompiledClassFile.Name] = $true
        }

        $ModdedJar = Join-Path `
            $OutputDir `
            "$($Info["Id"])-moded.jar"

        $TempJar = Join-Path `
            $OutputDir `
            "$($Info["Id"])-moded-temp.jar"

        Write-Host ""
        Write-Host "Creating modded .jar without extracting..."

        foreach ($ClassName in $ClassesToReplace) {

            $CompiledClass = Join-Path `
                $OutputDir `
                $ClassName

            if (-not (Test-Path $CompiledClass)) {
                throw "Compiled class not found: $ClassName"
            }
        }

        if (Test-Path $TempJar) {
            Remove-Item $TempJar -Force
        }

        if (Test-Path $ModdedJar) {
            Remove-Item $ModdedJar -Force
        }

        $ArchiveLanguages = @{}

        $SourceArchive = $null
        $OutputArchive = $null

        try {

            $SourceArchive = [System.IO.Compression.ZipFile]::OpenRead(
                $MinecraftJar
            )

            $OutputArchive = [System.IO.Compression.ZipFile]::Open(
                $TempJar,
                [System.IO.Compression.ZipArchiveMode]::Create
            )

            # =================================================
            # Copy original JAR entries
            # =================================================

            foreach ($Entry in $SourceArchive.Entries) {

                $EntryName = $Entry.FullName

                # -------------------------------------------------
                # Completely remove META-INF
                # -------------------------------------------------

                if (
                    $EntryName -eq "META-INF" -or
                    $EntryName -eq "META-INF/" -or
                    $EntryName.StartsWith(
                        "META-INF/",
                        [System.StringComparison]::OrdinalIgnoreCase
                    )
                ) {

                    Write-Host "Removed: $EntryName"
                    continue
                }

                # -------------------------------------------------
                # Skip every class generated by javac, including
                # anonymous/inner classes such as bvh$1.class.
                # -------------------------------------------------
                if ($CompiledClassNames.ContainsKey($EntryName)) {
                    Write-Host "Replacing: $EntryName"
                    continue
                }

                # -------------------------------------------------
                # Skip original files which are replaced by our
                # own textures (they are added below).
                # -------------------------------------------------
                if ($TextureEntries.Contains($EntryName)) {
                    Write-Host "Replacing texture: $EntryName"
                    continue
                }

                # -------------------------------------------------
                # Language files
                #
                # Only language files which already exist in the
                # original JAR are processed here.
                #
                # Additional languages are NOT added here for
                # versions with an external language source.
                # -------------------------------------------------

                if (
                    $Info["JsonLanguageProcessing"] -and
                    $EntryName.StartsWith(
                        "$($Info["TranslationJarPath"])/",
                        [System.StringComparison]::OrdinalIgnoreCase
                    ) -and
                    $EntryName.EndsWith(
                        ".json",
                        [System.StringComparison]::OrdinalIgnoreCase
                    )
                ) {
                    $LanguageName = [System.IO.Path]::GetFileName($EntryName)
                    $ArchiveLanguages[$LanguageName] = $true
                    $ArchiveContent = Read-LanguageEntry $Entry

                    # The .build-deps JAR is read-only. This output archive is
                    # the built JAR, so write the processed original language
                    # file back into it for every language, not only en_us.
                    $FinalContent = Convert-JsonLanguageContent $LanguageName $ArchiveContent
                    Add-TextEntry $OutputArchive $EntryName $FinalContent
                    continue
                }

                if (
                    $Info["ProcessLanguages"] -ne $false -and
                    $EntryName.StartsWith(
                        "$($Info["TranslationJarPath"])/",
                        [System.StringComparison]::OrdinalIgnoreCase
                    ) -and
                    $EntryName.EndsWith(
                        ".lang",
                        [System.StringComparison]::OrdinalIgnoreCase
                    )
                ) {

                    $LanguageName = [System.IO.Path]::GetFileName(
                        $EntryName
                    )

                    $ArchiveLanguages[$LanguageName] = $true

                    $ArchiveContent = Read-LanguageEntry $Entry

                    # Keep the original JAR entry as the source. The downloaded
                    # language cache is used only for languages absent from the JAR.

                    $FinalContent = Convert-LanguageContent `
                        $LanguageName `
                        $ArchiveContent

                    Add-TextEntry `
                        $OutputArchive `
                        $EntryName `
                        $FinalContent

                    continue
                }

                # -------------------------------------------------
                # Normal file
                # -------------------------------------------------

                $NewEntry = $OutputArchive.CreateEntry(
                    $EntryName,
                    [System.IO.Compression.CompressionLevel]::Optimal
                )

                if ($Entry.Length -gt 0) {

                    $InputStream = $null
                    $OutputStream = $null

                    try {

                        $InputStream = $Entry.Open()
                        $OutputStream = $NewEntry.Open()

                        $InputStream.CopyTo($OutputStream)

                    }
                    finally {

                        if ($OutputStream) {
                            $OutputStream.Dispose()
                        }

                        if ($InputStream) {
                            $InputStream.Dispose()
                        }
                    }
                }
            }

            # =================================================
            # Add original languages from the external source
            #
            # These are the normal languages of the version and
            # belong in the JAR.
            # =================================================

            if ($Info["ExternalLanguageSource"] -and -not $Info["JsonLanguagesInResourcePack"]) {

                $LanguageExtension = [string]$Info["LanguageFileExtension"]
                if ([string]::IsNullOrWhiteSpace($LanguageExtension)) {
                    $LanguageExtension = ".lang"
                }

                foreach ($LanguageFile in Get-ChildItem `
                    -Path $script:ExternalLanguageCache `
                    -Filter "*$LanguageExtension" `
                    -File) {

                    $LanguageName = $LanguageFile.Name

                    # Already written from the original JAR entry.
                    if ($ArchiveLanguages.ContainsKey($LanguageName)) {
                        continue
                    }

                    Write-Host "Adding $($Info["DisplayName"]) language to JAR: $LanguageName"

                    $Content = Read-Utf8File $LanguageFile.FullName
                    if ($Info["JsonLanguageProcessing"]) {
                        $FinalContent = Convert-JsonLanguageContent $LanguageName $Content
                    }
                    else {
                        $FinalContent = Convert-LanguageContent $LanguageName $Content
                    }

                    Add-TextEntry `
                        $OutputArchive `
                        "$($Info["TranslationJarPath"])/$LanguageName" `
                        $FinalContent

                    $ArchiveLanguages[$LanguageName] = $true
                }
            }

            # =================================================
            # Add custom languages which don't exist yet
            #
            # Versions with an external language source are
            # EXCLUDED here: their additional languages belong
            # in additional_languages_resourcepack.zip.
            # =================================================

            if (-not $Info["ExternalLanguageSource"]) {

                foreach ($LanguageFile in $CustomLanguageFiles) {

                    $LanguageName = $LanguageFile.Name

                    if ($ArchiveLanguages.ContainsKey($LanguageName)) {
                        continue
                    }

                    Write-Host "Adding new language: $LanguageName"

                    $Content = Read-Utf8File `
                        $LanguageFile.FullName

                    $FinalContent = Convert-LanguageContent `
                        $LanguageName `
                        $Content

                    Add-TextEntry `
                        $OutputArchive `
                        "$($Info["TranslationJarPath"])/$LanguageName" `
                        $FinalContent

                    $ArchiveLanguages[$LanguageName] = $true
                }
            }

            # =================================================
            # Replace languages.txt
            #
            # ONLY FOR 2.0
            # =================================================

            if ($Info["HasLanguagesFile"]) {

                if (Test-Path $LanguagesFile) {

                    Write-Host "Adding custom: $($Info["TranslationJarPath"])/languages.txt"

                    $LanguagesContent = Read-Utf8File `
                        $LanguagesFile

                    Add-TextEntry `
                        $OutputArchive `
                        "$($Info["TranslationJarPath"])/languages.txt" `
                        $LanguagesContent
                }
                else {

                    Write-Host "languages.txt not found - skipping"
                }
            }

            # =================================================
            # Add textures (sign textures etc.)
            # =================================================

            foreach ($TextureName in $TextureEntries.Keys) {

                Write-Host "Adding texture to JAR: $TextureName"

                Add-FileEntry `
                    $OutputArchive `
                    $TextureName `
                    $TextureEntries[$TextureName]
            }

            # =================================================
            # Add modified classes
            # =================================================

            foreach ($CompiledClassFile in $CompiledClassFiles) {
                $ClassName = $CompiledClassFile.Name
                $CompiledClass = $CompiledClassFile.FullName
                Write-Host "Adding modified class: $ClassName"
                $NewEntry = $OutputArchive.CreateEntry(
                    $ClassName,
                    [System.IO.Compression.CompressionLevel]::Optimal
                )
                $InputStream = $null
                $OutputStream = $null
                try {
                    $InputStream = [System.IO.File]::OpenRead($CompiledClass)
                    $OutputStream = $NewEntry.Open()
                    $InputStream.CopyTo($OutputStream)
                }
                finally {
                    if ($OutputStream) { $OutputStream.Dispose() }
                    if ($InputStream) { $InputStream.Dispose() }
                }
            }
        }
        finally {

            if ($OutputArchive) {
                $OutputArchive.Dispose()
            }

            if ($SourceArchive) {
                $SourceArchive.Dispose()
            }
        }

        # ========================================================
        # Move temporary JAR to final location
        # ========================================================

        Move-Item `
            $TempJar `
            $ModdedJar `
            -Force

        # ========================================================
        # Remove all compiled .class files after adding them to the JAR.
        # Keep the final JAR and any additional resource-pack ZIP.
        # ========================================================

        foreach ($CompiledClassFile in $CompiledClassFiles) {
            if (Test-Path $CompiledClassFile.FullName) {
                Remove-Item $CompiledClassFile.FullName -Force
            }
        }

        Write-Host "Created: $ModdedJar"
    }
}

# ============================================================
# Build selected versions
# ============================================================

try {

    Initialize-WordReplacementConfig

    foreach ($Version in $SelectedVersions) {
        New-Version $Version
    }

    # ========================================================
    # Build successful
    # ========================================================

    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Green
    Write-Host "BUILD SUCCESSFUL" -ForegroundColor Green
    Write-Host "============================================================" -ForegroundColor Green
    Write-Host ""

    Write-Host "Output:"

    foreach ($Version in $SelectedVersions) {

        if ($OutputFormat -eq "jar") {

            Write-Host "  build\$($Version.Id)\$($Version.Id)-moded.jar"

        }
        elseif ($OutputFormat -eq "jarmod") {

            Write-Host "  build\$($Version.Id)\$($Version.Id)-jarmod.zip"

        }
        else {

            Write-Host "  build\$($Version.Id)\"
        }

        if ($Version["JsonLanguagesInResourcePack"]) {
            Write-Host "  build\$($Version.Id)\translations_resourcepack.zip"
        }
        elseif ($Version["ExternalLanguageSource"]) {
            Write-Host "  build\$($Version.Id)\additional_languages_resourcepack.zip"
        }
    }

    # ========================================================
    # Clean build cache
    # ========================================================

    Write-Host ""

    $CleanCache = Read-Host "Clean build cache (.build-deps)? [Y/N]"

    if ($CleanCache -match "^[Yy12]$") {

        if (Test-Path $DepsDir) {

            Remove-Item $DepsDir -Recurse -Force

            Write-Host "Build cache removed."

        }
        else {

            Write-Host "Build cache is already empty."
        }
    }
    else {

        Write-Host "Build cache kept."
    }

}
catch {

    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Red
    Write-Host "BUILD FAILED" -ForegroundColor Red
    Write-Host "============================================================" -ForegroundColor Red
    Write-Host ""
    Write-Host $_.Exception.Message -ForegroundColor Red
}
finally {

    Write-Host ""
    Write-Host "============================================================"
    Write-Host "SCRIPT FINISHED"
    Write-Host "============================================================"
    Write-Host ""

    Read-Host "Press Enter to close"
}
