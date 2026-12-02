$Source = Get-Content .\ex.txt
#$Source = Get-Content .\ex2.txt -Raw
#$Source = Get-Content .\I.txt


$TreeMap  = New-Object System.Collections.Generic.List[System.Object]

Function Get-Distance {
  
  param (
    $a,
    $b
  )

  [int64]$x1, [int64]$y1, [int64]$z1 = $a -split ',' 
  [int64]$x2, [int64]$y2, [int64]$z2 = $b -split ',' 

  $([Math]::Sqrt(([math]::Pow(($x1 - $x2) ,2) + [math]::Pow(($y1 - $y2) ,2) + [math]::Pow(($z1 - $z2) ,2))))

}

$CBTest = for ($i = 0; $i -lt $Source.count; $i++) {
  #$Source[$i]
  $AllDistances = for ($y = 0; $y -lt $Source.count; $y++) {
    if ($y -ne $i) {
      New-Object -typeName PSCustomObject -Property @{PointsToCheck = $Source[$y]; Distance = $(get-distance -a $Source[$i] -b $Source[$y])}

    }
  }

  new-object -typeName PSCustomObject -Property @{Point=$Source[$i]; ClosestPoint = $($AllDistances | Sort-Object -Property Distance | Select-Object -first 1).PointsToCheck; Distance = $($AllDistances | Sort-Object -Property Distance | Select-Object -first 1).Distance}

}

$CBTest = $CBTest | Sort-Object -Property Distance

$Circuits = @{}
$TotalConnections = 10
$MaxCircuit=0
$ConnectionCount = 0
$CBTest2 | foreach { 
  $ToCheck = $_
  $CurrentCircuit = $Circuits.keys | where {$ToCheck.Closestpoint -in $Circuits[$_] -or $ToCheck.Point -in $Circuits[$_]}
  if ($CurrentCircuit -eq $null) { 
    $Circuits[$MaxCircuit] = New-Object System.Collections.Generic.List[System.Object]
    $Circuits[$MaxCircuit].add( $ToCheck.Point)
    $Circuits[$maxCircuit].add($ToCheck.ClosestPoint)
    $MaxCircuit++
    $ConnectionCount++
  } else {
    if ($ToCheck.Point -in $Circuits[$CurrentCircuit] -and $ToCheck.ClosestPoint -in $Circuits[$CurrentCircuit]) {
      #$ConnectionCount++
    } else {
      $ConnectionCount++
    }
    if ($ToCheck.ClosestPoint -notin $Circuits[$CurrentCircuit]) {
      $Circuits[$CurrentCircuit].add($ToCheck.ClosestPoint)
      #$ConnectionCount++
    }
    if ($ToCheck.Point -notin $Circuits[$CurrentCircuit]) {
      $Circuits[$CurrentCircuit].add($ToCheck.Point)
      #$ConnectionCount++
    }
  }
  if ($ConnectionCount -gt $TotalConnections) {break}
}

#Answer
#