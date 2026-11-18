@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo === Dang build ban web moi nhat (khoang 30 giay)...
rem Build ra thu muc rieng: chi thay ban dang chay khi build THANH CONG,
rem build loi (vd. Windows Smart App Control chan cong cu cua Flutter) thi van giu ban cu.
if exist build\web_new rmdir /s /q build\web_new
call flutter build web --no-tree-shake-icons --no-wasm-dry-run -o build\web_new
if errorlevel 1 (
  echo.
  echo Build loi - van dung ban build truoc do ^(neu co^).
  if not exist build\web\index.html (
    echo Chua co ban build nao de chay.
    pause
    exit /b 1
  )
) else (
  if exist build\web rmdir /s /q build\web
  move build\web_new build\web >nul
)
echo.
echo === App dang chay. Tren dien thoai (cung Wi-Fi) mo trinh duyet va vao:
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /c:"IPv4"') do for /f "tokens=*" %%b in ("%%a") do echo        http://%%b:8080
echo     Tren may tinh: http://localhost:8080
echo === Giu cua so nay mo trong luc dung app. Dong cua so de tat.
echo.
dart tool\serve.dart build\web 8080
pause
