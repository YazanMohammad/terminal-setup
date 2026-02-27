@echo off
:: ═══════════════════════════════════════════════════════════
::  CMD Profile  —  loaded via AutoRun registry key
::  Installed to: %USERPROFILE%\Documents\cmd_profile.bat
::  Registry:     HKCU\Software\Microsoft\Command Processor\AutoRun
:: ═══════════════════════════════════════════════════════════

:: ─── Navigation ────────────────────────────────────────────
DOSKEY ..=cd ..
DOSKEY ...=cd ..\..
DOSKEY ....=cd ..\..\..
DOSKEY ~=cd /d %USERPROFILE%
DOSKEY home=cd /d %USERPROFILE%
DOSKEY docs=cd /d %USERPROFILE%\Documents
DOSKEY desktop=cd /d %USERPROFILE%\Desktop
DOSKEY downloads=cd /d %USERPROFILE%\Downloads
DOSKEY mkcd=md $1 $T cd $1

:: ─── Unix-like Commands ────────────────────────────────────
DOSKEY ls=dir /b $*
DOSKEY ll=dir /a $*
DOSKEY la=dir /a $*
DOSKEY cat=type $*
DOSKEY clear=cls
DOSKEY pwd=cd
DOSKEY which=where $*
DOSKEY cp=copy $*
DOSKEY mv=move $*
DOSKEY rm=del $*
DOSKEY touch=type nul > $*
DOSKEY grep=findstr $*
DOSKEY history=doskey /history
DOSKEY unzip=tar -xf $*

:: ─── Git Shortcuts ─────────────────────────────────────────
DOSKEY gs=git status
DOSKEY ga=git add . $*
DOSKEY gc=git commit -m $*
DOSKEY gp=git push
DOSKEY gpull=git pull
DOSKEY gd=git diff
DOSKEY glog=git log --oneline --graph --decorate -20
DOSKEY gbranch=git branch -a
DOSKEY gcl=git clone $*
DOSKEY gundo=git reset --soft HEAD~1
DOSKEY lazyg=git add . $T git commit -m $1 $T git push

:: ─── System Utilities ──────────────────────────────────────
DOSKEY pubip=curl -s https://ifconfig.me/ip
DOSKEY flushdns=ipconfig /flushdns
DOSKEY sysinfo=systeminfo
DOSKEY ports=netstat -ano $B findstr LISTENING
DOSKEY edit=notepad $*
DOSKEY code=code $*
DOSKEY e.=explorer .

:: ─── Prompt (ANSI: time in purple, path in blue, >>> in violet) ────
PROMPT $E[38;5;99m$T$H$H$H$H$H$H$E[0m $E[38;5;75m$P$E[0m$E[38;5;141m $G$G$G$E[0m$S
