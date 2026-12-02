#Unsolved :-(

$Source = Get-Content .\ex.txt
#$Source = Get-Content .\ex2.txt -Raw
#$Source = Get-Content .\I.txt


$TreeMap  = New-Object System.Collections.Generic.List[System.Object]
$Tracker = New-Object System.Collections.Generic.List[System.Object]
$Tracker2 = New-Object System.Collections.Generic.List[System.Object]

$Source | foreach { $TreeMap.add( $_.ToCharArray()  )  }

$Emmit = @(($TreeMap[0] -join '').indexof('S'))

$End = $TreeMap.Count-1

<#Didn't Scale
#for ($Step=1; $Step -le $TreeMap.count-1; $Step++) { 
for ($Step=1; $Step -le 100; $Step++) { 
  $Emmit = $Emmit | foreach {
    if ( $TreeMap[$Step][$_] -ne '^') { 
      $TreeMap[$Step][$_] = '|'
      @($_)
    } else {
      $Tracker.add( ([string]$step + ',' + $_)   )
      $TreeMap[$Step][$_-1] = '|'
      $TreeMap[$Step][$_+1] = '|'
      @(($_-1),($_+1))
    }
  }
}
#>

#$TreeMap | foreach {$_ -join ''}

$SplitCount = 0
$SplitCountUnique = 0

for ($Step = 1; $Step -lt $TreeMap.count; $Step++) {
   0..($TreeMap[$Step].count) | foreach {
    if ($TreeMap[$Step-1][$_] -in @('S','|')) {
      if ( $TreeMap[$Step][$_] -ne '^') { 
        #if ($TreeMap[$Step][$_] -eq '.') { $SplitCountUnique++ }
        $TreeMap[$Step][$_] = '|'
        $Tracker2.add(([string]$step + ',' + $_) )
      } else {
        $SplitCount++
        $Tracker.add( ([string]$step + ',' + $_)   )
        if ($TreeMap[$Step][$_-1] -eq '.') { $SplitCountUnique++ }
        $TreeMap[$Step][$_-1] = '|'
        $Tracker2.add(([string]$step + ',' + ($_-1)) )
        if ($TreeMap[$Step][$_+1] -eq '.') { $SplitCountUnique++ }
        $TreeMap[$Step][$_+1] = '|'
        $Tracker2.add(([string]$step + ',' + ($_+1)) )
      }
    }
  }
}

($Tracker | Select-Object -Unique).count

#$Test2 = (($Tracker2 | Select-Object -Property @{N='Min';E={($_ -split ',')[0]}},@{N='Max';E={($_ -split ',')[1]}}))
$Test2 = (($Tracker2 | Select-Object -Property @{N='Min';E={[long]($_ -split ',')[0]}},@{N='Max';E={[long]($_ -split ',')[1]}}))

#$Test3 = $Test2 | select-object -Property Min,Max -Unique | where {($_.min %2) -ne 0}
#$test3Out = for ($i=1; $i -lt $Test3.count; $i++) { $Test3[$i] | where {$_.max -notin $Test3[$i-1].max}  }
#$test3Out.Count

$global:AllPaths = New-Object System.Collections.Generic.List[System.Object]

function Test-ChildPath {
  param(
    $x,
    $y,
    $values,
    $Paths,
    $maxDepth = 4
  )

  $nextX = $x+1


  if ( @($values | where {$_.min -eq $($x+1) -and $_.max -eq $($y+1)}).count -gt 0  ) {
    #write-host $('Right - x: ' + $($x+1) + ', y: ' + $($y+1) )

    Test-ChildPath -x $($x+1) -y $($y+1) -values $Values -Paths $($Paths + ';' + $x + ',' + $y) 

  }
  if ( @($values | where {$_.min -eq $($x+1) -and $_.max -eq $($y-1)}).count -gt 0 ) {
    #write-host $('Left - x: ' + $($x+1) + ', y: ' + $($y-1) )

    Test-ChildPath -x $($x+1) -y ($y-1) -values $Values -Paths $($Paths + ';' + $x + ',' + $y) 

  }
  if ( @($values | where {$_.min -eq $($x+1) -and $_.max -eq $y}).count -gt 0 ) {
    #write-host $('Down - x: ' + $($x+1) + ', y: ' + $y )

    Test-ChildPath -x $($x+1) -y $y -values $Values -Paths $($Paths + ';' + $x + ',' + $y) 

  }
  
  if ($x -eq $maxDepth) {$global:CountPath++; $global:AllPaths.add($($Paths + ';' + $x + ',' + $y))}

}

$Global:CountPath = 0

$Start = $Test2[0]

Test-ChildPath -x $Start.min -y $Start.max -values $Test2 #-Paths $(@($Start.min;$Start.max) -join ',')

#Answer
#1550