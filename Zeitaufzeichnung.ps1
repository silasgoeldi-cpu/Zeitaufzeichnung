$user  = $env:USERNAME
$heute = (Get-Date).Date

$anmeldungen = Get-WinEvent -FilterHashtable @{ LogName='Security'; Id=4624; StartTime=$heute } |
    Where-Object { $_.Properties[5].Value -eq $user -and $_.Properties[8].Value -in @(2,7,11) } |
    Select-Object -ExpandProperty TimeCreated | Sort-Object

$abmeldungen = Get-WinEvent -FilterHashtable @{ LogName='Security'; Id=@(4647,4634); StartTime=$heute } |
    Where-Object { $_.Properties[1].Value -eq $user } |
    Select-Object -ExpandProperty TimeCreated | Sort-Object

$start = $anmeldungen | Select-Object -First 1
$ende = $abmeldungen | Select-Object -Last 1
$dauer = if($ende) { $ende - $start } else { (Get-Date) - $start }



$ausgabe = @"

$($heute.ToString('dd.MM.yyyy'))
Anmeldung:   $($start.ToString('HH:mm:ss'))
Abmeldung:   $(if ($ende) { $ende.ToString('HH:mm:ss') } else { 'noch eingeloggt' })
Arbeitszeit: $([int]$dauer.TotalHours)h $($dauer.Minutes)min
"@

Write-Host $ausgabe

$ausgabe | Out-File -FilePath "C:\Users\Silas\AnAbmeldungskript\Arbeitszeit1.txt" -Append