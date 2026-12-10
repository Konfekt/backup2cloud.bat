@ECHO OFF
SETLOCAL

REM ----------- BEGIN CONFIGURATION -----

set FROM_FOLDER=%USERPROFILE%
set TO_FOLDER=REMOTE_USER@SERVER:REMOTE_PATH

set FILES_FILE=%FROM_FOLDER%\.config\backups\cloud\backup2cloud.files
set EXCLUDE_FILE=%FROM_FOLDER%\.config\backups\cloud\backup2cloud.exclude
set LOG_FILE=%FROM_FOLDER%\.cache\backups\backup2cloud.log

REM NOTE: --files-from disables --recursive in --archive, thus enable explicitly
SET RSYNC_BKP_ARGS=--recursive --archive --hard-links --modify-window=1 --delete --compress --partial --human-readable --info=progress2

REM Single quotes keep paths with spaces together in the --rsh command
call :DOS2UNIX "%USERPROFILE%" HOME_UNIX
SET SSH_ARGS=-F '%HOME_UNIX%/.ssh/config' -i '%HOME_UNIX%/.ssh/id_rsa' -o 'UserKnownHostsFile=%HOME_UNIX%/.ssh/known_hosts'

REM ----------- END CONFIGURATION -------

REM Change Filenames into Linux Format

call :DOS2UNIX "%FROM_FOLDER%" FROM_FOLDER_UNIX

call :DOS2UNIX "%FILES_FILE%" FILES_FILE_UNIX
call :DOS2UNIX "%EXCLUDE_FILE%" EXCLUDE_FILE_UNIX
call :DOS2UNIX "%LOG_FILE%" LOG_FILE_UNIX

REM rsync does not create the folder of its log file

for %%I in ("%LOG_FILE%") do if not exist "%%~dpI" md "%%~dpI"

REM Backup Local -> Cloud:

ECHO RSync running...
rsync %RSYNC_BKP_ARGS% --rsh "ssh %SSH_ARGS%" --log-file="%LOG_FILE_UNIX%" --files-from="%FILES_FILE_UNIX%" --exclude-from="%EXCLUDE_FILE_UNIX%" "%FROM_FOLDER_UNIX%" "%TO_FOLDER%"
SET RC=%ERRORLEVEL%

IF "%RC%"=="0" ECHO Done!
IF NOT "%RC%"=="0" ECHO rsync failed with exit code %RC%. See "%LOG_FILE%"

ENDLOCAL & EXIT /B %RC%

:DOS2UNIX
SET "DIR=%~1"
SET "DIR=%DIR:\=/%"
SET "%~2=/cygdrive/%DIR::=%"
goto :EOF
