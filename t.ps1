# Add required Windows API types for simulating user input
Add-Type -TypeDefinition @"
    using System;
    using System.Runtime.InteropServices;
    
    public class UserActivity {
        [DllImport("user32.dll")]
        public static extern void mouse_event(uint dwFlags, uint dx, uint dy, uint dwData, int dwExtraInfo);
        
        [DllImport("user32.dll")]
        public static extern void keybd_event(byte bVk, byte bScan, uint dwFlags, int dwExtraInfo);
        
        public const uint MOUSEEVENTF_MOVE = 0x0001;
        public const byte VK_SCROLL = 0x91;
        public const uint KEYEVENTF_KEYUP = 0x0002;
    }
"@

# Write-Host "Teams Keep-Alive Script Started. Press Ctrl+C to stop."
# Write-Host "This script will keep your Teams status active by simulating minimal user activity."

while ($true) {
    # Check if Microsoft Teams is running
    $teamsProcess = Get-Process -Name 'ms-teams' -ErrorAction SilentlyContinue
    
    if ($teamsProcess) {
        Write-Host ("{0} - App is running (PID: {1}). ..." -f $(Get-Date -Format "HH:mm:ss"), $teamsProcess[0].Id)
        
        # Simulate user activity to prevent idle status
        # Use random variations to make activity appear more natural
        
        # Method 1: Random small mouse movement
        $moveX = Get-Random -Minimum -2 -Maximum 3  # Random movement between -2 and 2 pixels
        $moveY = Get-Random -Minimum -2 -Maximum 3
        [UserActivity]::mouse_event([UserActivity]::MOUSEEVENTF_MOVE, $moveX, $moveY, 0, 0)
        
        # Random delay between actions
        Start-Sleep -Milliseconds (Get-Random -Minimum 50 -Maximum 200)
        
        # Method 2: Occasionally use Scroll Lock, sometimes skip it
        $useScrollLock = Get-Random -Minimum 1 -Maximum 4  # 75% chance to use scroll lock
        if ($useScrollLock -le 3) {
            [UserActivity]::keybd_event([UserActivity]::VK_SCROLL, 0, 0, 0)
            Start-Sleep -Milliseconds (Get-Random -Minimum 30 -Maximum 100)
            [UserActivity]::keybd_event([UserActivity]::VK_SCROLL, 0, [UserActivity]::KEYEVENTF_KEYUP, 0)
        }
        
        # Write-Host ("{0} - Activity simulation completed." -f $(Get-Date -Format "HH:mm:ss"))
        
        # Wait for a random time between 2-5 minutes before next activity simulation
        # This makes the activity appear more natural and less predictable
        $randomWait = Get-Random -Minimum 120 -Maximum 300  # 2-5 minutes in seconds
        $waitMinutes = [math]::Round($randomWait / 60, 1)
        # Write-Host "Next activity simulation in $waitMinutes minutes..."
        Start-Sleep -Seconds $randomWait
    }
    else {
        # Random wait time when Teams is not running (15-45 seconds)
        $randomRetryWait = Get-Random -Minimum 15 -Maximum 46
        Write-Warning ("{0} - App is not running. Waiting $randomRetryWait seconds before retry..." -f $(Get-Date -Format "HH:mm:ss"))
        Start-Sleep -Seconds $randomRetryWait
    }
}