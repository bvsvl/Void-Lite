<# ::
@echo off
setlocal EnableDelayedExpansion

:: Keybinds (FORZADOS)
set "KEY_TOGGLE=Z"
set "KEY_HIDE=Home"

title Void Lite

:run
endlocal & powershell -ExecutionPolicy Bypass -NoLogo -NoProfile -Command ^
"$_ = $input; Invoke-Expression ( '$input = $_; $_ = \"\"; $args = @( \"Void\", \"Z\", \"Home\" );' + [String]::Join([char]10, (Get-Content \"%~f0\")) )"
exit /b
#>

$namespace = Get-Random
$class = Get-Random

$code = @"
using System;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Forms;

namespace n$namespace
{
    public class c$class
    {
        [DllImport(""user32.dll"")]
        static extern short GetAsyncKeyState(int vKey);

        [DllImport(""user32.dll"")]
        static extern IntPtr GetForegroundWindow();

        [DllImport(""user32.dll"")]
        static extern IntPtr FindWindow(string lpClassName, string lpWindowName);

        [DllImport(""user32.dll"")]
        static extern IntPtr SendMessage(IntPtr hWnd, uint wMsg, UIntPtr wParam, IntPtr lParam);

        [DllImport(""kernel32.dll"")]
        static extern IntPtr GetConsoleWindow();

        [DllImport(""user32.dll"")]
        static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

        [DllImport(""user32.dll"")]
        static extern bool GetCursorPos(out POINT lpPoint);

        [StructLayout(LayoutKind.Sequential)]
        public struct POINT
        {
            public int X;
            public int Y;
        }

        static bool Enabled = true;
        static bool WindowVisible = true;

        static int KEY_TOGGLE;
        static int KEY_HIDE;

        static IntPtr ConsoleWindow;
        static int StatusRow;
        static long lastClickTime = 0;

        static void Banner()
        {
            Console.Clear();
            Console.WriteLine(""\x1b[38;5;135m"");
            Console.WriteLine(""  _    __      _     __   __    _ __     "");
            Console.WriteLine("" | |  / /___  (_)___/ /  / /   (_) /____ "");
            Console.WriteLine("" | | / / __ \\/ / __  /  / /   / / __/ _ \\"");
            Console.WriteLine("" | |/ / /_/ / / /_/ /  / /___/ / /_/  __/"");
            Console.WriteLine("" |___/\\____/_/\\__,_/  /_____/_/\\__/\\___/ "");
            Console.WriteLine(""\x1b[0m"");
        }

        static int GetKey(string k)
        {
            return (int)Enum.Parse(typeof(ConsoleKey), k, true);
        }

        static void DrawStatus()
        {
            Console.SetCursorPosition(0, StatusRow);
            Console.WriteLine(""Status: "" + (Enabled ? ""\x1b[92mEnabled \x1b[0m"" : ""\x1b[91mDisabled\x1b[0m""));
        }

        static void Init(string toggle, string hide)
        {
            ConsoleWindow = GetConsoleWindow();
            Banner();

            KEY_TOGGLE = GetKey(toggle);
            KEY_HIDE   = GetKey(hide);

            Console.WriteLine(""Keybinds:"");
            Console.WriteLine(""  - Toggle Clicker: Z"");
            Console.WriteLine(""  - Hide / Show Window: Home"");
            Console.WriteLine();
            Console.WriteLine(""CPS: 12 (MAX)"");
            Console.WriteLine();

            StatusRow = Console.CursorTop;
            DrawStatus();
        }

        static void CheckBinds()
        {
            if ((GetAsyncKeyState(KEY_TOGGLE) & 0x8000) != 0)
            {
                Enabled = !Enabled;
                DrawStatus();
                Thread.Sleep(300);
            }

            if ((GetAsyncKeyState(KEY_HIDE) & 0x8000) != 0)
            {
                WindowVisible = !WindowVisible;
                ShowWindow(ConsoleWindow, WindowVisible ? 5 : 0);
                Thread.Sleep(300);
            }
        }

        static void RunClicker()
        {
            const int CPS = 12;
            const int delay = 1000 / CPS; // 83 ms

            IntPtr fg, mc;
            POINT pos;

            while (true)
            {
                CheckBinds();

                fg = GetForegroundWindow();
                mc = FindWindow(""LWJGL"", null);

                if (Enabled && (GetAsyncKeyState(1) & 0x8000) != 0 && fg == mc)
                {
                    long now = DateTimeOffset.Now.ToUnixTimeMilliseconds();

                    if (now - lastClickTime >= delay)
                    {
                        GetCursorPos(out pos);
                        SendMessage(fg, 0x0201, (UIntPtr)1, MAKELPARAM(pos.X, pos.Y));
                        Thread.Sleep(8);
                        SendMessage(fg, 0x0202, UIntPtr.Zero, MAKELPARAM(pos.X, pos.Y));
                        lastClickTime = now;
                    }
                }
                Thread.Sleep(1);
            }
        }

        public static IntPtr MAKELPARAM(int x, int y)
        {
            return (IntPtr)((y << 16) | (x & 0xFFFF));
        }

        public static void Main()
        {
            string raw = ""$args"";
            string[] args = raw.Split(' ');

            Init(args[1], args[2]);
            RunClicker();
        }
    }
}
"@

Add-Type -ReferencedAssemblies "System.Windows.Forms" -TypeDefinition $code -Language CSharp
iex "[n$namespace.c$class]::Main()"
