$bytes = [System.IO.File]::ReadAllBytes("C:\Windows\System32\shell32.dll")
$pe = [BitConverter]::ToInt32($bytes, 0x3C)
$opt = $pe + 24
$magic = [BitConverter]::ToInt16($bytes, $opt)
$expRva = [BitConverter]::ToInt32($bytes, $opt + $(if($magic -eq 0x20B){112}else{96}))
$secCount = [BitConverter]::ToInt16($bytes, $pe + 6)
$secTable = $opt + [BitConverter]::ToInt16($bytes, $pe + 20)
function RvaToOffset($rva) {
    for ($i=0; $i -lt $secCount; $i++) {
        $s = $secTable + ($i * 40)
        $vAddr = [BitConverter]::ToInt32($bytes, $s + 12)
        $vSize = [BitConverter]::ToInt32($bytes, $s + 8)
        $rPtr  = [BitConverter]::ToInt32($bytes, $s + 20)
        if ($rva -ge $vAddr -and $rva -lt ($vAddr + $vSize)) { return $rva - $vAddr + $rPtr }
    }
}
$expOff = RvaToOffset $expRva
$numNames = [BitConverter]::ToInt32($bytes, $expOff + 24)
$namesOff = RvaToOffset ([BitConverter]::ToInt32($bytes, $expOff + 32))
0..($numNames-1) | ForEach-Object {
    $strOff = RvaToOffset ([BitConverter]::ToInt32($bytes, $namesOff + ($_ * 4)))
    $sb = New-Object System.Text.StringBuilder
    while ($bytes[$strOff] -ne 0) { [void]$sb.Append([char]$bytes[$strOff++]) }
    $fn = $sb.ToString()
    if ($fn -match "RunDLL|Options|About|Dialog|Wizard|Tray") { "rundll32.exe shell32.dll,$fn" }
}
