# SPDX-License-Identifier: GPL-3.0-only
# Leonida Police | Viztay | 26-12-2026 | Windows PowerShell 5.1 x64
[CmdletBinding()]
param(
    [ValidateSet('Instalar','Actualizar','Comprobar','Desinstalar')][string]$Modo='Comprobar',
    [string]$Ruta=(Join-Path $env:LOCALAPPDATA 'VIctorySuspect\versions\v2.0.1')
)
$ErrorActionPreference='Stop'
Set-StrictMode -Version 2
if (![Environment]::Is64BitProcess) { throw 'Usa Windows de 64 bits y PowerShell x64.' }
$root=[IO.Path]::GetFullPath($Ruta.Trim().Trim('"')).TrimEnd('\')
$pluginDir=Join-Path $root 'plugins'
$homeLP=Join-Path $root 'LeonidaPolice'
$package=Join-Path $PSScriptRoot 'paquete'
$manifest=Join-Path $homeLP 'instalacion-suspect.json'
$plugin='LeonidaPolice.asi'
$configs=@('LeonidaPolice.ini','LeonidaPolice-station.ini')
$runtime=@('LeonidaPolice.dll','FlorinidaHud.renderer','LeonidaPolice-streets.ini',$plugin)
$files=$configs+$runtime
function Get-LpDest([string]$name){
    if($name -eq $plugin){return Join-Path $pluginDir $name}
    return Join-Path $homeLP $name
}
function Assert-PlainPath([string]$path){
    if(Test-Path -LiteralPath $path){
        $attr=[IO.File]::GetAttributes($path)
        if(($attr -band [IO.FileAttributes]::ReparsePoint) -ne 0){throw "Hay un enlace en el destino. Revisa $path"}
    }
}
function Get-LpHash([string]$path){
    return (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
}
function Test-LpRuntime {
    if(![IO.Directory]::Exists($root)){throw 'No se encuentra el motor v2.0.1. Revisa Biblioteca > Versiones en Suspect.'}
    foreach($d in @($root,$pluginDir,$homeLP,(Join-Path $root 'compat'))){Assert-PlainPath $d}
    foreach($p in @('larp-launcher.exe','vodka.exe','series-x.cmd','series-s.cmd')){
        if([IO.File]::Exists((Join-Path $root $p))){throw 'Se ha detectado otro port. Este paquete es solo para Suspect.'}
    }
    if($Modo -eq 'Desinstalar'){return}
    $logPath=Join-Path $root 'vise.log'
    Assert-PlainPath $logPath
    if(![IO.File]::Exists($logPath)){throw 'Falta vise.log. Activa VISE en Suspect, entra en modo historia y cierra el juego.'}
    $log=Get-Content -LiteralPath $logPath -Raw -Encoding UTF8
    if(!$log){throw 'vise.log está vacío. Inicia el juego una vez con VISE.'}
    $boot=[regex]::Matches($log,'(?im)vise_core bootstrap started; version=([^;]+); root=([^\r\n]+)')
    if(!$boot.Count){throw 'No se identifica la sesión de VISE.'}
    $last=$boot[$boot.Count-1]
    if($last.Groups[1].Value -ne '0.9.5' -or $last.Groups[2].Value.Trim().TrimEnd('\') -ne $root){throw 'El último registro pertenece a otra ruta o versión de VISE.'}
    $session=$log.Substring($last.Index)
    if($session -notmatch "(?im)matched target image:[^\r\n]*build='1\.0\.2\.1'[^\r\n]*image_size=184995840\s+coff_timestamp=0x6AF783D4\b"){throw 'Falta la confirmación del juego 1.0.2.1 en el registro.'}
    if($session -notmatch "plugins_dir='plugins'" -or $session -notmatch 'enable_plugin_watch=false'){throw 'Esta edición requiere plugins como carpeta activa y recarga automática de plugins desactivada.'}
    if($session -match 'LP-S\d\d:'){
        Write-Host 'Últimos mensajes de Leonida Police'
        $session -split '\r?\n' | Where-Object {$_ -match 'LP-S\d\d:'} | Select-Object -Last 6 | ForEach-Object {Write-Host $_}
    }else{Write-Host 'La última sesión no contiene mensajes LP-S del adaptador.'}
    if($session -match 'attached ViceHook compatibility bridge'){Write-Host 'ViceHook aparece conectado en el registro.'}
    else{Write-Host 'El registro no confirma la conexión de ViceHook.' -ForegroundColor Yellow}
    $core=Join-Path $root 'vise_core.dll'
    Assert-PlainPath $core
    if(![IO.File]::Exists($core) -or ![IO.Directory]::Exists($pluginDir)){throw 'No se encuentran vise_core.dll y plugins juntos. No se modificará el motor.'}
    Write-Host 'VISE 0.9.5 y perfil 1.0.2.1 reconocidos.'
}
function Assert-LpClosed {
    foreach($p in Get-Process){
        if($p.ProcessName -match '^(VIctory[-_ ]?Suspect|Suspect|larp($|-)|game_scarlett_master)'){throw "Cierra el juego y el launcher. Proceso activo $($p.ProcessName)"}
        try{$path=$p.Path}catch{continue}
        if($path -and $path.StartsWith(($root+'\'),[StringComparison]::OrdinalIgnoreCase)){throw "Cierra $($p.ProcessName) y vuelve a intentarlo."}
    }
}
function Get-LpBridge {
    $available=@()
    foreach($rel in @('ViceHook.dll','compat\ViceHook.dll','plugins\ViceHook.dll')){
        $full=Join-Path $root $rel
        Assert-PlainPath $full
        if([IO.File]::Exists($full)){$available+=$full}
        elseif([IO.File]::Exists($full+'.off') -or [IO.File]::Exists($full+'.disabled')){throw "Hay una copia de ViceHook desactivada en $rel. Revisa el launcher antes de continuar."}
    }
    foreach($dir in @('mods','mod','bin','bin\mods','bin\plugins','plugins','.')){
        $d=Join-Path $root $dir
        if(![IO.Directory]::Exists($d)){continue}
        Assert-PlainPath $d
        $old=@('LeonidaPolice.dll','Florinida FR.dll','Florinida FR.asi','TKFR.dll')
        if($dir -notin @('plugins','.')){$old+=@('ViceHook.dll','LeonidaPolice.asi')}
        foreach($other in $old){if([IO.File]::Exists((Join-Path $d $other))){throw "Hay otra copia de $other en $dir. Comprueba los mods activos."}}
    }
    if($available.Count -gt 1){throw 'Hay varios ViceHook en este motor. No se sustituirá ninguno.'}
    if($available.Count){return $available[0]}
}
# Comprobación estática preliminar. El adaptador valida las exportaciones al arrancar.
function Assert-LpBridge([string]$path){
    $bytes=[IO.File]::ReadAllBytes($path)
    if($bytes.Length -lt 256 -or $bytes.Length -gt 67108864){throw 'Tamaño de ViceHook no reconocido.'}
    $pe=[BitConverter]::ToInt32($bytes,60)
    if($pe -lt 0 -or $pe -gt ($bytes.Length-32) -or [BitConverter]::ToUInt16($bytes,0) -ne 0x5a4d -or [BitConverter]::ToUInt32($bytes,$pe) -ne 0x4550 -or [BitConverter]::ToUInt16($bytes,($pe+4)) -ne 0x8664){throw 'ViceHook no tiene formato Windows x64.'}
    $s=[Text.Encoding]::ASCII.GetString($bytes)
    foreach($name in 'vise_compat_vicehook_init','scriptWait','scriptRegister','getGameVersion','nativeInit','nativePush64','nativeCall','nativeExists'){
        if(!$s.Contains($name+[char]0)){throw "El puente de VISE no declara $name. Se conserva sin cambios."}
    }
}
function Save-LpBridge([string]$dest,[string]$folder){
    # Solo se utiliza por petición explícita. No se ejecuta el instalador externo.
    $assetName='VISE-Runner-Bundle-0.9.5-windows-x64.zip'
    $headers=@{'User-Agent'='LeonidaPolice-Viztay';'Accept'='application/vnd.github+json'}
    $url='https://api.github.com/repos/letilav0/VISE/releases/tags/v0.9.5'
    Write-Host 'Consultando el paquete oficial de VISE 0.9.5 en GitHub...'
    $meta=Invoke-RestMethod -Uri $url -Headers $headers -TimeoutSec 30
    $assets=@($meta.assets | Where-Object {$_.name -ceq $assetName})
    if($meta.tag_name -cne 'v0.9.5' -or $assets.Count -ne 1){throw 'No se encontró el paquete oficial 0.9.5.'}
    $asset=$assets[0]
    if(!($asset.PSObject.Properties.Name -contains 'digest') -or $asset.digest -notmatch '^sha256:[0-9a-f]{64}$'){throw 'GitHub no proporciona SHA-256. Se cancela la descarga.'}
    $zip=Join-Path $folder $assetName
    $download='https://github.com/letilav0/VISE/releases/download/v0.9.5/'+$assetName
    if($asset.browser_download_url -cne $download){throw 'La dirección del paquete no coincide con la publicación esperada.'}
    Invoke-WebRequest -UseBasicParsing -Uri $download -TimeoutSec 240 -OutFile $zip
    if((Get-LpHash $zip) -ne $asset.digest.Substring(7)){throw 'El SHA-256 del paquete VISE no coincide.'}
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive=[IO.Compression.ZipFile]::OpenRead($zip)
    try{
        $entries=@($archive.Entries | Where-Object {$_.Name -ieq 'ViceHook.dll'})
        if($entries.Count -ne 1 -or $entries[0].Length -gt 67108864){throw 'No hay un puente único verificable en el paquete.'}
        [IO.Compression.ZipFileExtensions]::ExtractToFile($entries[0],$dest,$false)
    }finally{$archive.Dispose()}
    Assert-LpBridge $dest
}
function Add-LpFile([string]$from,[string]$to,[bool]$replace){
    Assert-PlainPath $to
    $pending=$to+'.'+$token+'.pending'
    $backup=$to+'.'+$token+'.previous'
    $undo=[pscustomobject]@{Target=$to;Old=$backup;Replaced=$false}
    try{
        [IO.File]::Copy($from,$pending,$false)
        if((Get-LpHash $from) -ne (Get-LpHash $pending)){throw 'No coincide la copia preparada.'}
        if($replace -and [IO.File]::Exists($to)){
            [IO.File]::Replace($pending,$to,$backup)
            $undo.Replaced=$true
        }else{[IO.File]::Move($pending,$to)}
        $changes.Add($undo)
    }finally{if([IO.File]::Exists($pending)){[IO.File]::Delete($pending)}}
}
function Remove-LpFile([string]$path){
    if(![IO.File]::Exists($path)){return}
    Assert-PlainPath $path
    $backup=$path+'.'+$token+'.previous'
    [IO.File]::Move($path,$backup)
    $changes.Add([pscustomobject]@{Target=$path;Old=$backup;Replaced=$true})
}
function Start-LpSetup {
    Write-Host "Leonida Police  |  Viztay  |  $Modo" -ForegroundColor Cyan
    Write-Host "Motor de VIctory Suspect  $root"
    Test-LpRuntime
    if($Modo -ne 'Comprobar'){Assert-LpClosed}
    Assert-PlainPath $manifest
    $owned=[IO.File]::Exists($manifest)
    if($owned){
        $state=[IO.File]::ReadAllText($manifest) | ConvertFrom-Json
        if($state.product -ne 'LeonidaPolice-Suspect'){throw 'Registro de instalación no reconocido.'}
    }
    if($Modo -ne 'Desinstalar'){
        $bridge=Get-LpBridge
        if($bridge){Assert-LpBridge $bridge;Write-Host "Puente VISE presente  $bridge"}
        else{Write-Host 'No hay ViceHook.dll en las tres rutas de VISE.' -ForegroundColor Yellow}
    }
    if($Modo -eq 'Comprobar'){
        foreach($name in $files){
            $dest=Get-LpDest $name
            $status='Ausente'
            if([IO.File]::Exists($dest)){
                $status='Presente'
                if($owned -and $runtime -contains $name){
                    if((Get-LpHash $dest) -eq $state.hashes.$name){$status='Verificado'}else{$status='Distinto al instalado'}
                }
            }
            Write-Host "$name   $status"
        }
        Write-Host 'Comprobación de archivos terminada. La prueba en el juego es independiente.'
        return
    }
    if(!$owned -and $Modo -ne 'Instalar'){throw 'No se encontró una instalación gestionada en este motor.'}
    if($owned -and $Modo -eq 'Instalar'){throw 'Ya está instalado. Usa Actualizar.cmd.'}
    foreach($name in $files){
        $dest=Get-LpDest $name
        Assert-PlainPath $dest
        if([IO.Directory]::Exists($dest)){throw "Hay una carpeta donde se esperaba $name."}
        if($runtime -contains $name -and [IO.File]::Exists($dest)){
            if(!$owned -or (Get-LpHash $dest) -ne $state.hashes.$name){throw "Existe una copia ajena o modificada de $name. Consérvala y revisa la instalación."}
        }
    }
    if($Modo -eq 'Desinstalar'){
        if((Read-Host '¿Retirar el adaptador y la patrulla? Se conservan ajustes, MDT y ViceHook. [S/N]') -ine 'S'){return}
        foreach($name in (@($plugin)+$runtime[0..2])){Remove-LpFile (Get-LpDest $name)}
        Remove-LpFile $manifest
        Write-Host 'Mod retirado. Configuración, historial y puente compartido conservados.'
        return
    }
    $hashes=Get-Content -LiteralPath (Join-Path $package 'SHA256.json') -Raw | ConvertFrom-Json
    foreach($name in $files){
        $source=Join-Path $package $name
        if((Get-LpHash $source) -ne $hashes.$name){throw "El archivo $name no coincide. Extrae de nuevo el ZIP completo."}
    }
    if((Read-Host '¿Continuar con este motor? [S/N]') -ine 'S'){return}
    [void][IO.Directory]::CreateDirectory($temp)
    if(!$bridge){
        Write-Host 'La patrulla necesita el puente de VISE. Se descargará el ZIP oficial 0.9.5 de GitHub.'
        Write-Host 'Se verificará su SHA-256 y solo se añadirá compat\ViceHook.dll. No se reemplazará el motor.'
        if((Read-Host '¿Descargar y añadir el puente? [S/N]') -ine 'S'){Write-Host 'Cancelado. Sin cambios en Suspect.';return}
        $newBridge=Join-Path $temp 'ViceHook.dll'
        Save-LpBridge $newBridge $temp
    }
    Assert-LpClosed
    if(!$bridge){
        if((Get-LpBridge)){throw 'Ha cambiado la instalación de VISE. Repite la comprobación.'}
        $compat=Join-Path $root 'compat'
        Assert-PlainPath $compat
        [void][IO.Directory]::CreateDirectory($compat)
        Add-LpFile $newBridge (Join-Path $compat 'ViceHook.dll') $false
    }
    [void][IO.Directory]::CreateDirectory($homeLP)
    foreach($name in $files){
        $dest=Get-LpDest $name
        if($configs -contains $name -and [IO.File]::Exists($dest)){continue}
        Add-LpFile (Join-Path $package $name) $dest ($owned -and $runtime -contains $name)
    }
    $record=Join-Path $temp 'instalacion.json'
    [IO.File]::WriteAllText($record,(@{product='LeonidaPolice-Suspect';release='0.7.0-suspect.1';hashes=$hashes}|ConvertTo-Json -Depth 4))
    Add-LpFile $record $manifest $owned
    Write-Host 'Copia terminada. Abre el modo historia, cierra el móvil y pulsa T.' -ForegroundColor Green
}
$token=[Guid]::NewGuid().ToString('N')
$temp=Join-Path ([IO.Path]::GetTempPath()) ('LeonidaPolice-'+$token)
$changes=New-Object 'System.Collections.Generic.List[object]'
$mutex=[System.Threading.Mutex]::new($false,'Local\Viztay.LeonidaPolice.Suspect.Setup')
$locked=$false
$ok=$false
try{
    try{$locked=$mutex.WaitOne(0)}catch [Threading.AbandonedMutexException]{$locked=$true}
    if(!$locked){throw 'Ya se está ejecutando otra instalación.'}
    Start-LpSetup
    $ok=$true
}catch{
    Write-Host $_.Exception.Message -ForegroundColor Red
    for($i=$changes.Count-1;$i -ge 0;$i--){
        $entry=$changes[$i]
        try{
            if($entry.Replaced){
                if([IO.File]::Exists($entry.Target)){[IO.File]::Replace($entry.Old,$entry.Target,[System.Management.Automation.Language.NullString]::Value)}
                else{[IO.File]::Move($entry.Old,$entry.Target)}
            }else{[IO.File]::Delete($entry.Target)}
        }catch{Write-Warning "Revisa manualmente $($entry.Target) y $($entry.Old)."}
    }
}finally{
    if($ok){foreach($entry in $changes){if($entry.Replaced){Remove-Item -LiteralPath $entry.Old -ErrorAction SilentlyContinue}}}
    if([IO.Directory]::Exists($temp)){Remove-Item -LiteralPath $temp -Force -Recurse -ErrorAction SilentlyContinue}
    if($locked){$mutex.ReleaseMutex()}
    $mutex.Dispose()
}
if(!$ok){exit 1}
