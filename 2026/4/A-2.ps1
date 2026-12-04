$Source = Get-Content .\ex2.txt -raw
$Source = Get-Content .\I.txt -raw

$SourceSplit = $Source.split("`r`n")

$SourceSplit = $SourceSplit -join ''

$Total = 0

$SourceSplit | foreach {

$inputString = $_
#$inputString

$indexedChars = for ($i = 0; $i -lt $inputString.Length; $i++) {
    [PSCustomObject]@{
        Index = $i
        Char  = $inputString[$i]
    }
}

$l = 0

do {
  $l++
  $groups = $indexedChars | Group-Object -Property { $_.Index % $l }
  #$groups | foreach { ($_.Group | where {$_.char -ne '?'} | select-object -ExpandProperty Char -Unique).count}
  $Test = $groups | foreach { ($_.Group | where {$_.char -ne '?'} | select-object -ExpandProperty Char -Unique).count}  | where {$_ -ne 0} | Select-Object -Unique
  #$Test

} until ($($Test -eq 1 -and $Test -is [int]) -or $Null -eq $Test )
$l
$Total = $Total + [int]$l
} | measure-object -sum

#Answer:
# 1709