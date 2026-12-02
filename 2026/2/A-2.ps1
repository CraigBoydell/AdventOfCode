#$Source = Get-Content .\ex.txt -Raw
#$Source = Get-Content .\ex2.txt -Raw
$Source = Get-Content .\ex4.txt -Raw
$Source = Get-Content .\ex5.txt -Raw
$Source = Get-Content .\ex6.txt -Raw
$Source = Get-Content .\I.txt -Raw

#$SourceSplit = $Source.split("`r`n")
$WayPoints = ('roygbv').tochararray()
$Optimum = ('rvbgyo').tochararray()

$Grouped = $Source.tochararray() | Group-Object

$ToProcess = $Optimum | foreach {
  $ToCheck = $_
  ($Grouped | where {$_.Name -eq $ToCheck}).group | where {$_ -ne $null}
}

#$ToProcess = $Source.ToCharArray()
$Current = $WayPoints[0]

Invoke-Expression ($($ToProcess | foreach { $CheckIndex = $WayPoints.indexOf($_); $ToAdd = $CheckIndex - $( $WayPoints.indexOf($Current)); if ($ToAdd -le 0) {$ToAdd + 6} else {$ToAdd}; $Current = $WayPoints[$CheckIndex]} ) -join '+')


#Answer
#5851