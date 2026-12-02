$Source = Get-Content .\ex.txt -Raw
#$Source = Get-Content .\ex2.txt -Raw
$Source = Get-Content .\I.txt -Raw

$SourceSplit = $Source.split("`r`n")

invoke-expression $(($SourceSplit | Group-Object | sort-object -Property Count -Descending)[-1..-3].name -join '*')


#Answer
#80366627