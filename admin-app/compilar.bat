@echo off
rem Compila AdminSMMWE.exe con el compilador de C# que trae Windows (.NET Framework 4)
cd /d "%~dp0"
"%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe /win32icon:icono.ico /out:AdminSMMWE.exe /r:System.Windows.Forms.dll AdminSMMWE.cs
