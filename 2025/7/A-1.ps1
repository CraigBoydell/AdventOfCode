$Source = Get-Content .\ex.txt
#$Source = Get-Content .\ex2.txt -Raw
$Source = Get-Content .\I.txt


$TreeMap  = New-Object System.Collections.Generic.List[System.Object]
$Tracker = New-Object System.Collections.Generic.List[System.Object]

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

for ($Step = 1; $Step -lt $TreeMap.count; $Step++) {
   0..($TreeMap[$Step].count) | foreach {
    if ($TreeMap[$Step-1][$_] -in @('S','|')) {
      if ( $TreeMap[$Step][$_] -ne '^') { 
        $TreeMap[$Step][$_] = '|'
      } else {
        $Tracker.add( ([string]$step + ',' + $_)   )
        $TreeMap[$Step][$_-1] = '|'
        $TreeMap[$Step][$_+1] = '|'
      }
    }
  }
}

($Tracker | Select-Object -Unique).count

#Answer
#1550