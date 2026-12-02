$Source = Get-Content .\ex.txt -Raw
#$Source = Get-Content .\ex2.txt -Raw
$Source = Get-Content .\ex3.txt -Raw
$Source = Get-Content .\I.txt -Raw

#$SourceSplit = $Source.split("`r`n")
$WayPoints = ('roygbv').tochararray()

$ToProcess = $Source.ToCharArray()
$Current = $WayPoints[0]

Invoke-Expression ($($ToProcess | foreach { $CheckIndex = $WayPoints.indexOf($_); $ToAdd = $CheckIndex - $( $WayPoints.indexOf($Current)); if ($ToAdd -le 0) {$ToAdd + 6} else {$ToAdd}; $Current = $WayPoints[$CheckIndex]} ) -join '+')


#Answer
#3527