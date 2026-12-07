$Source = Get-Content .\ex.txt -raw
$Source = Get-Content .\I.txt -raw

$SourceSplit = $Source.split(" ")



function Push-StandardButton {
    param ([string]$Inputvalue, [string]$ScreenValue)

    <#
      When pressed, appends A to the displayed value.
      (If the displayed value was 0, it is replaced with A instead.)
      So, if the screen currently shows 0, pushing [3] once would change the value to 3,
      and pushing it a second time would change the value to 33.
    #>

    if ($ScreenValue -eq "0") {
        return $Inputvalue
    } else {
        return $($ScreenValue + $Inputvalue)
    }


}

function Push-MultiplyButton {
    param ([int64]$Inputvalue, [int64]$ScreenValue)

    <#
      When pressed, multiplies the displayed value by A.
      If the screen currently shows 0, pushing [*11] once would leave the value as 0;
      if the screen currently shows 123, pushing [*11] would change the value to 1353.
    #>

    return [string]$($ScreenValue * $Inputvalue)
}

function Push-DivideButton {
    param ([int64]$Inputvalue, [int64]$ScreenValue)

    <#
      When pressed, divides the displayed value by A, rounded down.
      If the screen currently shows 118, pushing [/7] would change the value to 16;
      pushing [/7] again would change the value to 2.
    #>

    $num = $ScreenValue / $Inputvalue
    if ($num % 1 -eq 0.5) { $num -= 0.5 } else {$num = ([math]::Round(($ScreenValue / $Inputvalue),0))}

    return [string]$num
}

function Push-ReplaceButton {
  param ([string]$ValueToReplace,[string]$ReplaceValue, [string]$ScreenValue)

  <#>
    When pressed, replaces all instances of A in the displayed value with B.
    If the screen currently shows 101, pushing [1->8] would change the value to 808.
    If the screen currently shows 0, pushing [0->8] would change the value to 8.
  #>

  return $ScreenValue.Replace($ValueToReplace,$ReplaceValue)

}

function Push-Base8Button {
    param ([int64]$ScreenValue)

    <#
      When pressed, replaces the displayed value with the digits of its octal representation.
      If the screen currently shows 123, pushing [oct] would change the value to 173;
      pushing [oct] a second time would change the value to 255.
    #>

    [Convert]::ToString($ScreenValue, 8)
}

function Push-BKSPButton {
    param ([string]$ScreenValue)

    <#
      When pressed, removes the rightmost digit of the displayed value.
      If the displayed value only had one digit, the value becomes 0 instead.
      If the screen currently shows 26, pushing [bksp] would change the value to 2;
      pushing [bksp] a second time would change the value to 0, and pushing [bksp] again would leave the value as 0.
    #>

    $NewString = $ScreenValue.Substring(0,$ScreenValue.length-1)
    if ($NewString.Length -eq 0) {
        $NewString = "0"
    }
    return $NewString
}

$TestArr = $SourceSplit

$AllVariants = for ( $l1 =0; $l1 -lt $TestArr.length; $l1++  ) { for ( $l2 =0; $l2 -lt $TestArr.length; $l2++  ) {  for ( $l3 =0; $l3 -lt $TestArr.length; $l3++  ) { @($TestArr[$l1], $TestArr[$l2], $TestArr[$l3]) -join ';'  }   }  }


$PushAllButtons = $AllVariants | foreach {

#$ButtonsToPress = $AllVariants[0].split(';')
$ButtonsToPress = $_.split(';')

$ScreenDisplay = '0'

$ButtonsToPress | foreach {

    $Pushed = $false

    if ( $_.contains('*') ) { $ScreenDisplay = Push-MultiplyButton -Inputvalue $_.Replace('[','').replace(']','').replace('*','') -ScreenValue $ScreenDisplay; $Pushed = $true   }
    if ( $_.contains('/') ) { $ScreenDisplay = Push-DivideButton -Inputvalue $_.Replace('[','').replace(']','').replace('/','') -ScreenValue $ScreenDisplay; $Pushed = $true   }
    if ( $_.contains('->') ) { $ScreenDisplay = Push-ReplaceButton -ValueToReplace $_.Replace('[','').replace(']','').split('->')[0] -ReplaceValue $_.Replace('[','').replace(']','').split('->')[1] -ScreenValue $ScreenDisplay; $Pushed = $true   }
    if ( $_.contains('oct') ) { $ScreenDisplay = Push-Base8Button -ScreenValue $ScreenDisplay; $Pushed = $true   }
    if ( $_.contains('bksp') ) { $ScreenDisplay = Push-BKSPButton -ScreenValue $ScreenDisplay; $Pushed = $true   }
    if ( $Pushed -ne $true  ) {$ScreenDisplay = Push-StandardButton -Inputvalue $_.Replace('[','').replace(']','') -ScreenValue $ScreenDisplay}

}

$ScreenDisplay
}

$PushAllButtons | Select-Object -Unique | foreach { [int64]$_  } | Measure-Object -sum

#Answer:
# 23672