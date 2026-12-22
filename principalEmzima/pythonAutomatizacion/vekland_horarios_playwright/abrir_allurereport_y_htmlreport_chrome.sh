#!/bin/bash

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
RESULTS="$PROJECT_DIR/reports/allure-results"
REPORTV2="$PROJECT_DIR/reports/allure-report"
REPORTV3="$PROJECT_DIR/reports/allure-report-v3"
REPORTV3All="$PROJECT_DIR/reports/allure-report-v3-all"
SINGLE_CONFIG="$PROJECT_DIR/allurerc.single.json"
HTML_REPORT="$PROJECT_DIR/reporte.html"
PORTV2=8080
PORTV3=8081
URLV2="http://127.0.0.1:$PORTV2"
URLV3="http://127.0.0.1:$PORTV3"

if [ -f "$HTML_REPORT" ]; then
    echo
    echo "===== ABRIENDO REPORTE HTML EN CHROME ====="
    google-chrome "file://$HTML_REPORT" >/dev/null 2>&1 &
else
    echo "Aviso: no se encontró $HTML_REPORT (se omite su apertura)."
fi

echo "===== GENERANDO REPORTE ALLURE 2 ====="
allure generate "$RESULTS" --clean -o "$REPORTV2" || exit 1

echo
echo "===== INICIANDO SERVIDOR LOCAL 2 ====="
if ! ss -ltn | grep -q ":$PORTV2 "; then
    nohup python3 -m http.server "$PORTV2" --directory "$REPORTV2" \
        > /tmp/allure-v2-chrome-server.log 2>&1 &
    sleep 2
fi

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
nvm use 20 >/dev/null

echo "===== GENERANDO REPORTE ALLURE 3 ====="
npx allure generate "$RESULTS" --clean|| exit 1
echo

echo "===== GENERANDO REPORTE ALLURE 3 AUTOCONTENIDO ====="
npx allure generate "$RESULTS" --clean --config "$SINGLE_CONFIG" || exit 1

echo

echo "===== INICIANDO SERVIDOR LOCAL 3 ====="
if ! ss -ltn | grep -q ":$PORTV3 "; then
    nohup python3 -m http.server "$PORTV3" --directory "$REPORTV3"\
        > /tmp/allure-v3-chrome-server.log 2>&1 &
    sleep 2
fi

echo
echo "===== ABRIENDO ALLURE EN CHROME ====="
google-chrome "$URLV2" >/dev/null 2>&1 &
google-chrome "$URLV3" >/dev/null 2>&1 &