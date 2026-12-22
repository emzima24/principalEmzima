#!/usr/bin/env bash
set -e

APP_DIR="$HOME/Descargas/Vekland_Microtarea_QA_Web"
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
PORT=8000

if [ ! -d "$APP_DIR" ]; then
    echo "Error: no existe la carpeta $APP_DIR"
    exit 1
fi

if [ ! -d "$PROJECT_DIR" ]; then
    echo "Error: no existe la carpeta $PROJECT_DIR"
    exit 1
fi

# 1. Levantar el servidor en su propio grupo de procesos y cerrarlo al salir
setsid bash -c "cd '$APP_DIR' && exec python3 -m http.server '$PORT' --bind 127.0.0.1 >/tmp/vekland-8000.log 2>&1" &
SERVER_PID=$!

cleanup_server() {
    if kill -0 "$SERVER_PID" 2>/dev/null; then
        kill -TERM -- "-$SERVER_PID" 2>/dev/null || kill -TERM "$SERVER_PID" 2>/dev/null || true
        sleep 0.3
        kill -KILL -- "-$SERVER_PID" 2>/dev/null || kill -KILL "$SERVER_PID" 2>/dev/null || true
    fi
    # Dentro de cleanup_server, tras matar SERVER_PID:
    PIDS_ON_PORT=$(ss -ltnp 2>/dev/null | awk -v p=":$PORT" '$4 ~ p"$" { match($0, /pid=[0-9]+/, m); if (m[0] != "") { sub(/pid=/, "", m[0]); print m[0] } }' | sort -u)
    for pid in $PIDS_ON_PORT; do
        kill -TERM "$pid" 2>/dev/null || true
    done
}

trap cleanup_server EXIT INT TERM


# Esperar brevemente a que el servidor escuche
for _ in $(seq 1 20); do
    if ss -ltn 2>/dev/null | grep -q ":$PORT "; then
        break
    fi
    sleep 0.25
done

# 2. Ejecutar pytest en la carpeta del proyecto
cd "$PROJECT_DIR"
if [ -f "$PROJECT_DIR/.venv/bin/activate" ]; then
    # shellcheck disable=SC1091
    source "$PROJECT_DIR/.venv/bin/activate"
fi

pytest features/steps/test.py --html=reporte.html --self-contained-html

echo ""
echo "Pruebas finalizadas."
# echo "Ve a la ventana del servidor y presiona Ctrl+C para cerrarlo cuando termines."
