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
        $ToReturn = $($ScreenValue + $Inputvalue)
        if ($ToReturn.length -le 4) {
            return $ToReturn
        } else {
            return $ScreenValue
        }
    }


}

function Push-MultiplyButton {
    param ([int64]$Inputvalue, [int64]$ScreenValue)

    <#
      When pressed, multiplies the displayed value by A.
      If the screen currently shows 0, pushing [*11] once would leave the value as 0;
      if the screen currently shows 123, pushing [*11] would change the value to 1353.
    #>

    $ToReturn = [string]$($ScreenValue * $Inputvalue)

    if ($ToReturn.length -le 4) {
            return $ToReturn
        } else {
            return $ScreenValue
        }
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

    $ToReturn = [Convert]::ToString($ScreenValue, 8)

    if ($ToReturn.length -le 4) {
        return $ToReturn
    } else {
        return $ScreenValue
    }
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


function New-PressButton {
    param (
        [string]$ScreenDisplay,
        [string]$Button
    )

    $Pushed = $false

    if ( $Button.contains('*') ) { $ScreenDisplay = Push-MultiplyButton -Inputvalue $Button.Replace('[','').replace(']','').replace('*','') -ScreenValue $ScreenDisplay; $Pushed = $true   }
    if ( $Button.contains('/') ) { $ScreenDisplay = Push-DivideButton -Inputvalue $Button.Replace('[','').replace(']','').replace('/','') -ScreenValue $ScreenDisplay; $Pushed = $true   }
    if ( $Button.contains('->') ) { $ScreenDisplay = Push-ReplaceButton -ValueToReplace $Button.Replace('[','').replace(']','').split('->')[0] -ReplaceValue $Button.Replace('[','').replace(']','').split('->')[1] -ScreenValue $ScreenDisplay; $Pushed = $true   }
    if ( $Button.contains('oct') ) { $ScreenDisplay = Push-Base8Button -ScreenValue $ScreenDisplay; $Pushed = $true   }
    if ( $Button.contains('bksp') ) { $ScreenDisplay = Push-BKSPButton -ScreenValue $ScreenDisplay; $Pushed = $true   }
    if ( $Pushed -ne $true  ) {$ScreenDisplay = Push-StandardButton -Inputvalue $Button.Replace('[','').replace(']','') -ScreenValue $ScreenDisplay}

    return $ScreenDisplay
}

$Found  = New-Object System.Collections.Generic.List[System.Object]
$Queue = New-Object System.Collections.Generic.List[System.Object]
$Times = New-Object System.Collections.Generic.List[System.Object]

$SourceSplit | foreach { $Queue.add( $(New-Object -typename PSCustomObject -Property @{ScreenDisplay = '0'; Button = $_}  ))  }



while ($queue.count -ne 0) {
  $QueueItem = $Queue[0]
  $Queue.Remove($QueueItem) | out-null

  #if ( $QueueItem -in $Found ) {
  #if (($Found | where {$_.ScreenDisplay -eq $Queueitem.ScreenDisplay -and $_.Button -eq $QueueItem.Button}).count -gt 0) {
  if ([bool]$Found.Where({ $_.ScreenDisplay -eq $QueueItem.ScreenDisplay -and $_.Button -eq $QueueItem.Button }, 'First').Count -gt 0) {
    continue
    'break out'
  }

  $ButtonPress = New-PressButton -ScreenDisplay $QueueItem.ScreenDisplay -Button $QueueItem.Button

  if ($ButtonPress.length -gt 4) { continue  }

  $Found.add( $QueueItem ) | out-null
  if ($Times.contains($ButtonPress) -eq $False) {$Times.add($ButtonPress) | out-null; [string]($Times | Measure-Object -Sum).sum + ',' + $Queue.count + ',' + $Found.count + ',' + $Times.count}

  $SourceSplit | foreach { 

    $NextButton = $_

    #if (($Found | where {$_.ScreenDisplay -eq $ButtonPress -and $_.Button -eq $NextButton }).count -gt 0) {
    if ([bool]$Found.Where({ $_.ScreenDisplay -eq $ButtonPress -and $_.Button -eq $NextButton }, 'First').Count -gt 0 -or [bool]$Queue.Where({ $_.ScreenDisplay -eq $ButtonPress -and $_.Button -eq $NextButton }, 'First').Count -gt 0) {
      #continue
      #'break out'
    } else {
      $Queue.add( $(New-Object -typename PSCustomObject -Property @{ScreenDisplay = $ButtonPress; Button = $NextButton}) ) | out-null
    }

  }
}

 ($Times | Group-Object | Measure-Object -Property Name -Sum).sum


#$PushAllButtons | Select-Object -Unique | foreach { [int64]$_  } | Measure-Object -sum
# Feels too slow, I don't know if I have picked the wrong method or if Powershell is slow for this kind of challenge
#Answer: 40676585
# 