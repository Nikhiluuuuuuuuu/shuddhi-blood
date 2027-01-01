; Shuddhi Windows installer (NSIS, per-user, no admin rights required).
; Installs the desktop app, Start Menu + Desktop shortcuts, uninstaller.
; Build from dist/shuddhi-windows-x64.exe on any host with makensis:
;   cd packaging/windows && makensis -DVERSION=0.7.0 shuddhi.nsi
Unicode true
!include "MUI2.nsh"
!include "LogicLib.nsh"

!ifndef VERSION
  !define VERSION "0.7.0"
!endif
!define APPNAME "Shuddhi"
!define PUBLISHER "Shuddhi contributors"
!define EXE "Shuddhi.exe"

Name "${APPNAME} ${VERSION}"
OutFile "..\..\dist\Shuddhi-Setup-${VERSION}.exe"
InstallDir "$LOCALAPPDATA\Programs\Shuddhi"
InstallDirRegKey HKCU "Software\Shuddhi" "InstallDir"
RequestExecutionLevel user
SetCompressor /SOLID lzma
Icon "..\..\assets\shuddhi.ico"
UninstallIcon "..\..\assets\shuddhi.ico"

!define MUI_ABORTWARNING
!define MUI_ICON "..\..\assets\shuddhi.ico"
!define MUI_UNICON "..\..\assets\shuddhi.ico"
!define MUI_WELCOMEPAGE_TITLE "Welcome to Shuddhi ${VERSION}"
!define MUI_WELCOMEPAGE_TEXT "Shuddhi is a private link purifier: it removes tracking parameters, unwraps redirects and cleans links — locally, offline, in microseconds.$\r$\n$\r$\nThis installs the desktop app for your user account (no administrator rights needed), with Start Menu and Desktop shortcuts."
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\${EXE}"
!define MUI_FINISHPAGE_RUN_TEXT "Launch Shuddhi"
!define MUI_FINISHPAGE_LINK "GitHub repository"
!define MUI_FINISHPAGE_LINK_LOCATION "https://github.com/Nikhiluuuuuuuuu/shuddhi-blood"
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_LANGUAGE "English"

Section "Shuddhi (required)" SecMain
    SectionIn RO
    SetOutPath "$INSTDIR"
    File "/oname=${EXE}" "..\..\dist\shuddhi-windows-x64.exe"
    File "..\..\README.md"
    File "..\..\LICENSE"
    File "..\..\NOTICE.md"
    WriteUninstaller "$INSTDIR\uninstall.exe"

    CreateDirectory "$SMPROGRAMS\Shuddhi"
    CreateShortcut "$SMPROGRAMS\Shuddhi\Shuddhi.lnk" "$INSTDIR\${EXE}" "" "$INSTDIR\${EXE}" 0
    CreateShortcut "$SMPROGRAMS\Shuddhi\Uninstall Shuddhi.lnk" "$INSTDIR\uninstall.exe"

    WriteRegStr HKCU "Software\Shuddhi" "InstallDir" "$INSTDIR"
    WriteRegStr HKCU "Software\Shuddhi" "Version" "${VERSION}"

    ; Add/Remove Programs (per-user)
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Shuddhi" "DisplayName" "${APPNAME}"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Shuddhi" "DisplayVersion" "${VERSION}"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Shuddhi" "Publisher" "${PUBLISHER}"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Shuddhi" "InstallLocation" "$INSTDIR"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Shuddhi" "DisplayIcon" "$INSTDIR\${EXE},0"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Shuddhi" "UninstallString" '"$INSTDIR\uninstall.exe"'
    WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Shuddhi" "NoModify" 1
    WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Shuddhi" "NoRepair" 1

    ; App Paths so Win+R "shuddhi" launches the app
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\App Paths\shuddhi.exe" "" "$INSTDIR\${EXE}"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\App Paths\shuddhi.exe" "Path" "$INSTDIR"
SectionEnd

Section "Desktop shortcut" SecDesktop
    CreateShortcut "$DESKTOP\Shuddhi.lnk" "$INSTDIR\${EXE}" "" "$INSTDIR\${EXE}" 0
SectionEnd

Section "Uninstall"
    Delete "$INSTDIR\${EXE}"
    Delete "$INSTDIR\README.md"
    Delete "$INSTDIR\LICENSE"
    Delete "$INSTDIR\NOTICE.md"
    Delete "$INSTDIR\uninstall.exe"
    RMDir "$INSTDIR"
    Delete "$SMPROGRAMS\Shuddhi\Shuddhi.lnk"
    Delete "$SMPROGRAMS\Shuddhi\Uninstall Shuddhi.lnk"
    RMDir "$SMPROGRAMS\Shuddhi"
    Delete "$DESKTOP\Shuddhi.lnk"
    DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Shuddhi"
    DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\App Paths\shuddhi.exe"
    DeleteRegKey HKCU "Software\Shuddhi"
SectionEnd
