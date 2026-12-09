#!/bin/zsh
# Lo ejecuta launchd una vez al día: actualiza el catálogo y mantiene programados los próximos 14 días.
# launchd arranca con un PATH mínimo; yt-dlp necesita ffmpeg (Homebrew)
export PATH="/usr/local/bin:/opt/homebrew/bin:$PATH"
export PYTHONUNBUFFERED=1  # que la bitácora muestre el avance aunque el proceso se corte
cd "$(dirname "$0")/.."
mkdir -p data/logs
{
  echo "=== $(date) ==="
  # YouTube cambia seguido y un yt-dlp viejo deja de poder descargar ("Requested format is not
  # available"): se actualiza antes de cada corrida. Si falla (sin internet), sigue con la versión actual.
  .venv/bin/python -m pip install -q -U "yt-dlp[default]" 2>&1 | grep -v -e "notice" -e "^$" \
    || true
  echo "yt-dlp $(.venv/bin/python -m yt_dlp --version)"
  ./ab programar --dias 14   # también actualiza el catálogo
  ./ab web-sync              # manda el calendario a la página web (si web.url está configurado)
  ./ab panel --sin-abrir
} >> "data/logs/$(date +%Y-%m).log" 2>&1
