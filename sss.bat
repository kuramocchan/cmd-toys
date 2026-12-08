@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
color 0a

:: ESC文字(0x1B)の安全な取得
for /f %%a in ('forfiles /p "%~dp0." /m "%~nx0" /c "cmd /c echo 0x1B"') do set "ESC=%%a"

:: カーソル非表示
<nul set /p "=%ESC%[?25l"
cls

:: メイン処理（ラベル方式のループで安全に実行）
set /a n=0
set /a max=40

:main_loop
ping 127.0.0.1 -n 1 -w 150 >nul
call :draw_progress !n! !max! "データ同期処理中"

set /a n+=1
if !n! leq !max! goto main_loop

:: 完了画面の表示とカーソル再表示
call :draw_done "すべての同期が完了しました！"
<nul set /p "=%ESC%[?25h"
pause
exit /b


:: ==================================================
:: サブルーチン1: 進行状況の描画
:: ==================================================
:draw_progress
set /a cur=%~1
set /a tot=%~2
set "msg=%~3"

set "spin=-\|/"
set /a rem=(tot-cur+3)/4
set /a pct=(cur*100)/tot

set /a s_idx=cur %% 4
for %%i in (!s_idx!) do set "ch=!spin:~%%i,1!"

set /a d_idx=cur %% 3
if !d_idx!==0 set "dots=.  "
if !d_idx!==1 set "dots=.. "
if !d_idx!==2 set "dots=..."

set /a filled=(cur*20)/tot
set "bar="
for /L %%b in (1,1,20) do (
    if %%b leq !filled! (
        set "bar=!bar!█"
    ) else (
        set "bar=!bar!░"
    )
)

set "pad="
for /L %%s in (1,1,!filled!) do set "pad=!pad! "

set /a pose=cur %% 2
if !pose!==0 (
    set "aa1=!pad!  /\_/\"
    set "aa2=!pad! ( o.o )  ﾀｯﾀｯﾀ..."
    set "aa3=!pad!  ＞ω＜ "
) else (
    set "aa1=!pad!  /\_/\"
    set "aa2=!pad! ( ^^o^^ )  ｽﾀﾀﾀﾀ..."
    set "aa3=!pad!  /   \ "
)

title [!ch!] !msg! (!pct!%%) - 残り !rem! 秒

<nul set /p "=%ESC%[H"
echo ==================================================
echo   [!ch!] !msg!!dots! (残り !rem! 秒)   
echo ==================================================
echo.
echo !aa1!          
echo !aa2!          
echo !aa3!          
echo --------------------------------------------------
echo  進捗: [!bar!] !pct!%%   
echo ==================================================
exit /b


:: ==================================================
:: サブルーチン2: 完了画面の描画
:: ==================================================
:draw_done
set "done_msg=%~1"
title 完了しました！
<nul set /p "=%ESC%[H"
echo ==================================================
echo   [✓] !done_msg!          
echo ==================================================
echo.
echo                       /\_/\   ＜ ｺﾞｰﾙﾆｬ!     
echo                      ( *´ω` )                 
echo                       ＞ω＜                   
echo --------------------------------------------------
echo  進捗: [████████████████████] 100%%   
echo ==================================================
echo.
exit /b
