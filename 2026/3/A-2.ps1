$Source = Get-Content .\ex.txt
#$Source = Get-Content .\ex2.txt
$Source = Get-Content .\ex3.txt
$Source = Get-Content .\ex4.txt
$Source = Get-Content .\ex5.txt
$Source = Get-Content .\ex6.txt
$Source = Get-Content .\ex7.txt
$Source = Get-Content .\ex8.txt
$Source = Get-Content .\ex9.txt
$Source = Get-Content .\ex10.txt
$Source = Get-Content .\ex11.txt
$Source = Get-Content .\I.txt

$map = [ordered]@{}

for ($i=0; $i -lt $Source.count; $i++) { $Map.add($i,$Source[$i].ToCharArray()) }

$maxX = $map[0].length
$maxY = $map.count

$Trees = 0..$($maxX-1) | foreach { $x = $_; 0..$($maxY-1) | foreach { $y = $_; if ( $map[$x][$y] -eq '#') {$($x,$y) -join ',' }  } }

#$Problems  = New-Object System.Collections.Generic.List[System.Object]

<#
$Results = $Trees | foreach {
    test-square -startX $([int]$_.split(',')[0]) -startY $([int]$_.split(',')[1]) -maxX $maxX -maxY $maxY -AllTrees $Trees
}
$Results | Measure-Object -Sum
#>

Get-AllSquaresCount -Coordinates $Trees -MaxX $maxX -MaxY $maxY

Function test-square {
    param(
        $startX,
        $startY,
        $maxX,
        $maxY,
        $AllTrees
    )

    $TotalSquares = 0

    1..$maxX | foreach {
        $d = $_

      $DiagToFindX = $startX + $d 
      $DiagToFindY = $startY + $d

      $SideTests  = New-Object System.Collections.Generic.List[System.Object]

    if ($StartX -ne $DiagToFindX -and $StartY -ne $DiagToFindY ){

      $DiagToFind = $($DiagToFindX,$DiagToFindY) -join ','
      #$DiagToFind
      $SideTests.add($DiagToFind -in $AllTrees) | out-null

      if ($DiagToFind -in $AllTrees) {
          $SideToFind1 = $($DiagToFindX,$startY) -join ','
          #$SideToFind1
          #$SideToFind1 -in $AllTrees
          $SideTests.add($SideToFind1 -in $AllTrees) | out-null
          $SideToFind2 = $($StartX,$DiagToFindY) -join ','
          #$SideToFind2
          #$SideToFind2 -in $AllTrees
          $SideTests.add($SideToFind2 -in $AllTrees) | out-null
      } else {

      }
      #$SideTests
      if ($SideTests -contains $False) {} else {$TotalSquares++}
    }
  }
  $TotalSquares
}

function Get-AllSquaresCount {
    param(
        [string[]]$Coordinates,
        [int]$MaxX = 4,
        [int]$MaxY = 4
    )

    $TreeSet = [System.Collections.Generic.HashSet[string]]::new([string[]]$Coordinates)
    $TotalSquares = 0

    foreach ($Coord in $TreeSet) {
        $Parts = $Coord -split ','
        $StartX = [int]$Parts[0]
        $StartY = [int]$Parts[1]

        # Bound 'right' and 'up'
        $MaxRight = $MaxX - $StartX
        $MaxUp    = $MaxY - $StartY

        if ($MaxRight -lt 1) { continue }

        for ($Right = 1; $Right -le $MaxRight; $Right++) {
            for ($Up = 0; $Up -le $MaxUp; $Up++) {
                
                # Calculate the other 3 corners
                $LeftX  = $StartX - $Up
                $LeftY  = $StartY + $Right
                $TopX   = $StartX + $Right - $Up
                $TopY   = $StartY + $Up + $Right

                # Skip immediately if any corner falls outside the 0..Max bounds
                if ($LeftX -lt 0 -or $LeftY -gt $MaxY -or $TopX -lt 0 -or $TopX -gt $MaxX -or $TopY -gt $MaxY) {
                    continue
                }

                $RightCorner = "$($StartX + $Right),$($StartY + $Up)"
                $LeftCorner  = "$LeftX,$LeftY"
                $TopCorner   = "$TopX,$TopY"

                # Check if all three corners exist in the HashSet
                if ($TreeSet.Contains($RightCorner) -and 
                    $TreeSet.Contains($LeftCorner) -and 
                    $TreeSet.Contains($TopCorner)) {
                    $TotalSquares++
                }
            }
        }
    }

    return $TotalSquares
}

#Answer
#1907