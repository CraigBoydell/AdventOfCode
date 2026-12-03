$Source = Get-Content .\ex.txt
#$Source = Get-Content .\ex2.txt
$Source = Get-Content .\ex3.txt
$Source = Get-Content .\ex4.txt
$Source = Get-Content .\ex5.txt
$Source = Get-Content .\ex6.txt
$Source = Get-Content .\ex7.txt
$Source = Get-Content .\I.txt

$map = [ordered]@{}

for ($i=0; $i -lt $Source.count; $i++) { $Map.add($i,$Source[$i].ToCharArray()) }

$maxX = $map[0].length
$maxY = $map.count

$Trees = 0..$($maxX-1) | foreach { $x = $_; 0..$($maxY-1) | foreach { $y = $_; if ( $map[$x][$y] -eq '#') {$($x,$y) -join ',' }  } }

#$Problems  = New-Object System.Collections.Generic.List[System.Object]

$Results = $Trees | foreach {
    test-square -startX $([int]$_.split(',')[0]) -startY $([int]$_.split(',')[1]) -maxX $maxX -maxY $maxY -AllTrees $Trees
}

$Results | Measure-Object -Sum

Function test-square {
    param(
        $startX,
        $startY,
        $maxX,
        $maxY,
        $AllTrees
    )

    $TotalSquares = 0

    $AllTrees = [System.Collections.Generic.HashSet[string]]::new([string[]]$AllTrees)

    1..$maxX | foreach {
        $d = $_

      $DiagToFindX = $startX + $d 
      $DiagToFindY = $startY + $d

      $SideTests  = New-Object System.Collections.Generic.List[System.Object]

    if ($StartX -ne $DiagToFindX -and $StartY -ne $DiagToFindY ){

      $DiagToFind = $($DiagToFindX,$DiagToFindY) -join ','
      #$DiagToFind
      #$SideTests.add($DiagToFind -in $AllTrees) | out-null
      $SideTests.add($AllTrees.contains($DiagToFind)) | out-null

      #if ($DiagToFind -in $AllTrees) {
      if ($AllTrees.contains($DiagToFind)) {
          $SideToFind1 = $($DiagToFindX,$startY) -join ','
          #$SideToFind1
          #$SideToFind1 -in $AllTrees
          #$SideTests.add($SideToFind1 -in $AllTrees) | out-null
          $SideTests.add($AllTrees.contains($SideToFind1)) | out-null
          $SideToFind2 = $($StartX,$DiagToFindY) -join ','
          #$SideToFind2
          #$SideToFind2 -in $AllTrees
          #$SideTests.add($SideToFind2 -in $AllTrees) | out-null
          $SideTests.add($AllTrees.contains($SideToFind2)) | out-null
      } else {

      }
      #$SideTests
      if ($SideTests -contains $False) {} else {$TotalSquares++}
    }
  }
  $TotalSquares
}

#Answer
#371