@echo off
setlocal
set SERVER_INSTANCE=%1
set DB_NAME=%2
set DB_USER=%3
set DB_PASS=%4

if "%SERVER_INSTANCE%"=="" set SERVER_INSTANCE=103.191.208.118
if "%DB_NAME%"=="" set DB_NAME=Shariq

if "%DB_USER%"=="" (
    set AUTH_ARGS=-E
) else (
    set AUTH_ARGS=-U "%DB_USER%" -P "%DB_PASS%"
)

echo Deploying TravelManagement schema and data to %SERVER_INSTANCE% (DB: %DB_NAME%)...
sqlcmd -S "%SERVER_INSTANCE%" -d "%DB_NAME%" %AUTH_ARGS% -f 65001 -b -i "%~dp001_Schema.sql" || goto :error
sqlcmd -S "%SERVER_INSTANCE%" -d "%DB_NAME%" %AUTH_ARGS% -f 65001 -b -i "%~dp002_SeedData.sql" || goto :error
sqlcmd -S "%SERVER_INSTANCE%" -d "%DB_NAME%" %AUTH_ARGS% -f 65001 -b -i "%~dp003_SP_Auth_Master.sql" || goto :error
sqlcmd -S "%SERVER_INSTANCE%" -d "%DB_NAME%" %AUTH_ARGS% -f 65001 -b -i "%~dp004_SP_Bookings.sql" || goto :error
sqlcmd -S "%SERVER_INSTANCE%" -d "%DB_NAME%" %AUTH_ARGS% -f 65001 -b -i "%~dp005_SP_Finance_Reports.sql" || goto :error

echo.
echo Deployment to %DB_NAME% completed successfully!
exit /b 0

:error
echo.
echo Deployment failed with errorlevel %errorlevel%.
exit /b %errorlevel%
