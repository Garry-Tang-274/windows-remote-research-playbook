# Read-only, current interactive Windows desktop. No administrator rights required.
[CmdletBinding()]
param()

if (-not ('CursorCheck.Native' -as [type])) {
    Add-Type -TypeDefinition @'
using System.Runtime.InteropServices;
namespace CursorCheck {
    [StructLayout(LayoutKind.Sequential)]
    public struct Rect {
        public int Left, Top, Right, Bottom;
    }
    public static class Native {
        [DllImport("user32.dll", SetLastError = true)]
        public static extern bool GetClipCursor(out Rect bounds);
        [DllImport("user32.dll")]
        public static extern int GetSystemMetrics(int index);
    }
}
'@
}

$bounds = New-Object CursorCheck.Rect
if (-not [CursorCheck.Native]::GetClipCursor([ref]$bounds)) {
    throw [ComponentModel.Win32Exception]::new([Runtime.InteropServices.Marshal]::GetLastWin32Error())
}

# SM_XVIRTUALSCREEN, SM_YVIRTUALSCREEN, SM_CXVIRTUALSCREEN, SM_CYVIRTUALSCREEN
$left = [CursorCheck.Native]::GetSystemMetrics(76)
$top = [CursorCheck.Native]::GetSystemMetrics(77)
$width = [CursorCheck.Native]::GetSystemMetrics(78)
$height = [CursorCheck.Native]::GetSystemMetrics(79)
if ($width -le 0 -or $height -le 0) { throw 'No virtual desktop bounds available.' }

[pscustomobject]@{
    Time = (Get-Date -Format 'HH:mm:ss.fff')
    VirtualDesktop = @($left, $top, ($left + $width), ($top + $height))
    ClipRectangle = @($bounds.Left, $bounds.Top, $bounds.Right, $bounds.Bottom)
    MatchesDesktop = ($bounds.Left -eq $left -and $bounds.Top -eq $top -and
        $bounds.Right -eq ($left + $width) -and $bounds.Bottom -eq ($top + $height))
}
