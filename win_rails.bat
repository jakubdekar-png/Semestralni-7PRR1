@echo off
rem Runs a command in the course Docker image (Windows cmd and PowerShell).
rem   win_rails.bat               start the application on http://localhost:3000
rem   win_rails.bat bin/rails c   run anything else
rem WINDIR tells the container that it runs on Windows (see bin/tailwind-watch).
set IMAGE=registry.gitlab.railsformers.com/osu/osu-rails-starter:2026.2

if "%~1"=="" goto server
docker run --rm -it -e WINDIR -v "%cd%":/app %IMAGE% %*
goto :eof

:server
docker run --rm -it -e WINDIR -p 3000:3000 -v "%cd%":/app %IMAGE%
