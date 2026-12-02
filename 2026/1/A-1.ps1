$Source = Get-Content .\ex.txt -Raw
#$Source = Get-Content .\ex2.txt -Raw
$Source = Get-Content .\I.txt -Raw

$SourceSplit = $Source.split("`r`n")

invoke-expression $(($SourceSplit | Group-Object | sort-object -Property Count)[-1..-3].name -join '*')


#Answer
#261880080