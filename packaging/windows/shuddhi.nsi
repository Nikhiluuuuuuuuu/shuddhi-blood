; Shuddhi Windows installer (NSIS, per-user, no admin rights required).
; Builds from dist/shuddhi-windows-x64.exe on any host with makensis:
;   cd packaging/windows && makensis -DVERSION=0.6.1 shuddhi.nsi
Unicode true
!include "MUI2.nsh"
!include "LogicLib.nsh"

!ifndef VERSION
  !define VERSION "0.6.1"
!endif
!define APPNAME "Shuddhi"
!define PUBLISHER "Shuddhi contributors"
!define EXE "shuddhi.exe"

Name "${APPNAME} ${VERSION}"
OutFile "..\..\dist\Shuddhi-Setup-${VERSION}.exe"
InstallDir "$LOCALAPPDATA\Programs\Shuddhi"
InstallDirRegKey HKCU "Software\Shuddhi" "InstallDir"
RequestExecutionLevel user
SetCompressor /SOLID lzma

!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "Welcome to Shuddhi ${VERSION}"
!define MUI_WELCOMEPAGE_TEXT "Shuddhi removes tracking parameters, unwraps redirects and cleans links — locally, offline, in microseconds.$\r$\n$\r$\nThis installs the shuddhi command for your user account (no administrator rights needed), adds it to your PATH and creates a Start Menu shortcut that opens the interactive prompt."
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\${EXE}"
!define MUI_FINISHPAGE_RUN_TEXT "Open the Shuddhi interactive prompt"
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

    ; App Paths so Win+R "shuddhi" works
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\App Paths\shuddhi.exe" "" "$INSTDIR\${EXE}"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\App Paths\shuddhi.exe" "Path" "$INSTDIR"

    ; Append install dir to user PATH when missing
    ReadRegStr $0 HKCU "Environment" "Path"
    ${If} $0 == ""
        WriteRegExpandStr HKCU "Environment" "Path" "$INSTDIR"
    ${Else}
        StrCpy $2 $0
        StrCpy $3 0
        StrLen $4 $INSTDIR
        loop_path:
            StrCpy $5 $2 $4
            ${If} $5 == "$INSTDIR"
                StrCpy $3 1
            ${EndIf}
            StrCpy $6 $2 1
            ${If} $6 != ""
                StrCpy $2 $2 "" 1
                Goto loop_path
            ${EndIf}
        ${If} $3 == 0
            WriteRegExpandStr HKCU "Environment" "Path" "$0;$INSTDIR"
        ${EndIf}
    ${EndIf}
    SendMessage ${HWND_BROADCAST} ${WM_WININICHANGE} 0 "STR:Environment" /TIMEOUT=2000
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
