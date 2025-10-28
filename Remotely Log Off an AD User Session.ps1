# ==========================================
# Script Name: AD User Logoff.ps1
# Purpose: Log off user 'YOURDOMAIN\YourLoginName' from all domain computers
# Report: D:\Report\YourLoginName_logoff_report.txt
# ==========================================

Import-Module ActiveDirectory

# Create report directory if not exists
$ReportFolder = "D:\Report"
if (!(Test-Path $ReportFolder)) {
    New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null
}

# Report file path
$ReportFile = "$ReportFolder\YourLoginName_logoff_report.txt"
"Logoff Report for user: YOURDOMAIN\YourLoginName" | Out-File -FilePath $ReportFile
"Generated on: $(Get-Date)" | Out-File -FilePath $ReportFile -Append
"======================================" | Out-File -FilePath $ReportFile -Append

# Get all enabled computers in the AD domain
$Computers = Get-ADComputer -Filter 'enabled -eq $true' -Server "YOURDOMAIN" | Select-Object -ExpandProperty Name

foreach ($Computer in $Computers) {
    try {
        # Get list of user sessions
        $Sessions = quser /server:$Computer 2>$null

        if ($Sessions) {
            foreach ($Session in $Sessions) {
                if ($Session -match "YourLoginName") {
                    # Extract Session ID (3rd column)
                    $SessionID = ($Session -split '\s+')[2]

                    # Log off user
                    logoff $SessionID /server:$Computer

                    # Write to report
                    "$Computer - YOURDOMAIN\YourLoginName logged off (Session ID: $SessionID)" | Out-File -FilePath $ReportFile -Append
                    Write-Host "Logged off YOURDOMAIN\YourLoginName from $Computer"
                }
            }
        }
    }
    catch {
        "$Computer - Error: $($_.Exception.Message)" | Out-File -FilePath $ReportFile -Append
    }
}

"======================================" | Out-File -FilePath $ReportFile -Append
"Completed on: $(Get-Date)" | Out-File -FilePath $ReportFile -Append

Write-Host "✅ Logoff process complete. Report saved to $ReportFile"
