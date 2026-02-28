@echo off
setlocal enabledelayedexpansion
REM Point to Zulu JDK 21 before calling Firebase
set PATH=C:\Program Files\Zulu\zulu-21\bin;%PATH%
set JAVA_HOME=C:\Program Files\Zulu\zulu-21

REM Run firebase command with Zulu on PATH
%*
