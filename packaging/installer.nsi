Unicode true
Target amd64-unicode
!include "MUI2.nsh"
!define TITLE "La Part du silence"
!define KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\Sorne"
Name "${TITLE}"
OutFile "dist/v11/La-Part-du-silence-1.1.0-Windows-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\${TITLE}"
RequestExecutionLevel user
SetCompressor /SOLID zlib
!define MUI_ICON "dist/stage/sorne.ico"
!define MUI_UNICON "dist/stage/sorne.ico"
VIProductVersion "1.1.0.0"
VIAddVersionKey "ProductName" "${TITLE}"
VIAddVersionKey "ProductVersion" "1.1.0"
VIAddVersionKey "FileVersion" "1.1.0.0"
VIAddVersionKey "FileDescription" "Installation de ${TITLE}"
VIAddVersionKey "LegalCopyright" "La Part du silence"
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "French"
Section "Jeu"
 SetShellVarContext current
 SetOutPath "$INSTDIR"
 File /r "dist/stage/Windows/*"
 WriteUninstaller "$INSTDIR\Uninstall.exe"
 CreateShortcut "$SMPROGRAMS\${TITLE}.lnk" "$INSTDIR\Sorne.exe"
 CreateShortcut "$DESKTOP\${TITLE}.lnk" "$INSTDIR\Sorne.exe"
 WriteRegStr HKCU "${KEY}" "DisplayName" "${TITLE}"
 WriteRegStr HKCU "${KEY}" "DisplayVersion" "1.1.0"
 WriteRegStr HKCU "${KEY}" "DisplayIcon" "$INSTDIR\Sorne.exe"
 WriteRegStr HKCU "${KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
 WriteRegStr HKCU "${KEY}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
SectionEnd
Section "Uninstall"
 SetShellVarContext current
 Delete "$SMPROGRAMS\${TITLE}.lnk"
 Delete "$DESKTOP\${TITLE}.lnk"
 Delete "$INSTDIR\Sorne.exe"
 Delete "$INSTDIR\Sorne.pck"
 Delete "$INSTDIR\CREDITS.md"
 Delete "$INSTDIR\README.txt"
 !include "dist/stage/remove-licenses.nsh"
 RMDir "$INSTDIR\licenses"
 Delete "$INSTDIR\Uninstall.exe"
 RMDir "$INSTDIR"
 DeleteRegKey HKCU "${KEY}"
SectionEnd
