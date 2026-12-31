#*------v Function test-isRDPSession v------
function test-isRDPSession {
    <#
    .SYNOPSIS
    test-isRDPSession() - determine if powershell is running within an RDP session
    .NOTES
    Author: Todd Kadrie
    Website:	http://toddomation.com
    Twitter:	http://twitter.com/tostka
    CreatedDate : 2025-01-24
    FileName    : test-isRDPSession.ps1
    License     : MIT License
    Copyright   : (c) 2024 Todd Kadrie
    Github      : https://github.com/tostka/verb-Network
    Tags        : Powershell,RDP,TsClient
    REVISIONS   :
    * 1:02 PM 12/31/2026 revised: Obsolete - $env:SESSIONNAME doesn't work properly on Server 2025 24H2:
    # 9:49 AM 1/24/2025 rename test-Rdp -> test-isRDPSession, and alias the original name (orig name could be confused for testing is rdp server accessible); added min reqs for advfunc
    # 9:48 AM 9/25/2020 fixed to explicitly check for an RDP & clientname evari: wasn't properly firing on work box, $env:sessionname is blank, not 'Console' 
    # 3:45 PM 4/17/2020 added cbh
    # 10:45 AM 7/23/2014
    .DESCRIPTION
    test-isRDPSession() - determine if powershell is running within an RDP session
    
    ## Updated, via ClaudeAI:
    After testing each platform - W11 H23, H24, Server2025 H24, via:
    $sid=(Get-Process -Id $PID).SessionId; Add-Type -AssemblyName System.Windows.Forms; [pscustomobject]@{ Env=$env:SESSIONNAME; Registry=(Get-ItemProperty "HKCU:\Volatile Environment\$sid" -EA 0).SESSIONNAME; IsRemote=[Windows.Forms.SystemInformation]::TerminalServerSession; Parent=(Get-Process -Id (Get-CimInstance Win32_Process -Filter "ProcessId=$PID").ParentProcessId -EA 0).Name }

    >     That was the missing case: at a local console, IsRemote correctly returns False. TerminalServerSession has now been right on every machine we tried:
    >     Machine	Actual session	$env:SESSIONNAME	Registry	IsRemote
    >     Win11 24H2 (TINDERBOX)	RDP	Console (stale, wrong)	RDP-Tcp#0	True
    >     Server 2025	RDP	(empty)	RDP-Tcp#0	True
    >     Win11 23H2 (work)	local	Console	Console	False
    >     The environment variable was right on only one of the three. The registry value was right on all of them, so it's a reasonable source for the session name.
    >     We haven't tested Server 2016 or a console session on Server 2025. I'd expect both to work, because this is a long-standing Windows API, and you can check them whenever you're next on those boxes.
    >     You can replace the old check with this:
    > 
    >     PS> Add-Type -AssemblyName System.Windows.Forms; $bRDP = [System.Windows.Forms.SystemInformation]::TerminalServerSession
    > 
    
    ## Prior obsolete guidence:
    
    RDP sets 2 environment variables on remote connect:
    $env:sessionname: RDP-Tcp#[session#]
    $env:clientname: [connecting client computername]
    
    If both are set, you're in an RDP 
    
    Proviso: unless Explorer Folder Option "Launch folder windows in a separate process" is enabled, 
    applications launched from an additional Explorer window do not have these e-varis.

    Old approach:
    if ($env:SESSIONNAME -ne 'Console') { return $True; }; 
    -> win10 on my workbox doesn't have $env:SESSIONNAME -eq 'Console', evals false positive
    
    .INPUTS
    None. Does not accepted piped input.
    .OUTPUTS
    System.Boolean
    .EXAMPLE
    PS> if(test-isRDPSession){write-host "Running in RDP"} ; 
    Simple test for execution within an RDP seession.
    .LINK
    https://github.com/tostka/verb-network
    #>
    
    # better test is test match rgx on RDP-Tcp# string & $env:clientname populated 
    [CmdletBinding()]
    [alias("Test-RDP")]
    PARAM()
    #if(($env:sessionname -match 'RDP-Tcp#\d*') -AND ($env:clientname)){ return $True} ;
    TRY{Add-Type -AssemblyName System.Windows.Forms}CATCH{}; 
    $bRDP = [System.Windows.Forms.SystemInformation]::TerminalServerSession ; 
    $bRdp | write-output ; 
    #if($bRDP){write-host -foregroundcolor green "IS RDP Session" }else{ write-host -foregroundcolor yellow "NOT RDP Session"} ;
};
#*------^ END Function test-isRDPSession ^------
