#!/bin/bash
set -e  # Зупинитися при помилці

echo "=========================================="
echo "Локальна збірка AppImage для Linux"
echo "=========================================="

# Кольори для виводу
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Перевірка версії
echo -e "${YELLOW}Перевірка версії...${NC}"
APP_VERSION=$(grep -oP 'APP_VERSION *= *"\K[0-9]+\.[0-9]+\.[0-9]+' SteamAchievementLocalizer.py)
if [ -z "$APP_VERSION" ]; then
    echo -e "${RED}Помилка: не вдалося знайти APP_VERSION у SteamAchievementLocalizer.py${NC}"
    exit 1
fi
echo -e "${GREEN}Версія додатку: $APP_VERSION${NC}"

# Збираємо у тимчасовій директорії, щоб зберегти попередні збірки у dist.
build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT
appdir="$build_dir/SteamAchievementLocalizer.AppDir"
mkdir -p "$appdir/usr/bin" "$appdir/usr/share/icons/hicolor/256x256/apps" "$appdir/usr/share/applications"

"${PYTHON:-python3}" -m PyInstaller --noconfirm --clean --onedir \
    --distpath "$appdir/usr/bin" --workpath "$build_dir/work" --specpath "$build_dir" \
    --add-data "$PWD/assets:assets" SteamAchievementLocalizer.py

# Keep Qt widget translations for the languages offered by the application.
qt_translations="$appdir/usr/bin/SteamAchievementLocalizer/_internal/PyQt6/Qt6/translations"
if [ -d "$qt_translations" ]; then
    find "$qt_translations" -type f -name '*.qm' \
        ! -name qtbase_uk.qm ! -name qtbase_pl.qm ! -name qtbase_zh_CN.qm -delete
fi

# Конвертація іконки
echo -e "${YELLOW}Конвертація іконки...${NC}"
if [ -f "assets/icon.ico" ]; then
    # Перевірка наявності ImageMagick
    if ! command -v convert &> /dev/null; then
        echo -e "${RED}Помилка: ImageMagick не встановлено. Встановіть: sudo dnf install ImageMagick${NC}"
        exit 1
    fi

    convert "assets/icon.ico[4]" "$appdir/steamachievementlocalizer.png"
    convert "assets/icon.ico[4]" "$appdir/usr/share/icons/hicolor/256x256/apps/steamachievementlocalizer.png"
    echo -e "${GREEN}Іконка сконвертована успішно${NC}"
else
    echo -e "${RED}Помилка: assets/icon.ico не знайдено${NC}"
    exit 1
fi

# Створення .desktop файлу
echo -e "${YELLOW}Створення .desktop файлу...${NC}"
cat > "$appdir/steamachievementlocalizer.desktop" << 'DESKTOP_EOF'
[Desktop Entry]
Type=Application
Name=Steam Achievement Localizer
GenericName=Achievement Localizer
Comment=Localize Steam achievement files
Exec=SteamAchievementLocalizer
Icon=steamachievementlocalizer
Categories=Utility;Game;
Terminal=false
StartupNotify=true
Keywords=steam;achievements;localization;translation;
X-AppImage-Version=$APP_VERSION
X-AppImage-Author=Pan Vena
X-AppImage-License=MIT
X-AppImage-URL=https://github.com/PanVena/SteamAchievementLocalizer
DESKTOP_EOF

# Замінити змінну версії
sed -i "s/\$APP_VERSION/$APP_VERSION/" "$appdir/steamachievementlocalizer.desktop"

cp "$appdir/steamachievementlocalizer.desktop" "$appdir/usr/share/applications/"
echo -e "${GREEN}.desktop файл створено${NC}"

# Створення AppRun скрипту
echo -e "${YELLOW}Створення AppRun скрипту...${NC}"
cat > "$appdir/AppRun" << 'APPRUN_EOF'
#!/bin/sh
appdir=$(dirname "$(readlink -f "$0")")
exec "$appdir/usr/bin/SteamAchievementLocalizer/SteamAchievementLocalizer" "$@"
APPRUN_EOF

chmod +x "$appdir/AppRun"
echo -e "${GREEN}AppRun створено${NC}"

# Завантаження appimagetool якщо потрібно
echo -e "${YELLOW}Перевірка appimagetool...${NC}"
if [ ! -f "appimagetool" ]; then
    echo -e "${YELLOW}Завантаження appimagetool...${NC}"
    wget -q https://github.com/AppImage/appimagetool/releases/download/1.9.1/appimagetool-x86_64.AppImage -O appimagetool
    chmod +x appimagetool
    echo -e "${GREEN}appimagetool завантажено${NC}"
else
    echo -e "${GREEN}appimagetool вже існує${NC}"
fi

# Створення AppImage
echo -e "${YELLOW}Створення AppImage...${NC}"
appimage_name="SteamAchievementLocalizer-linux64.AppImage"

# Спроба створити AppImage (з fallback для FUSE)
if ARCH=x86_64 ./appimagetool --comp zstd "$appdir" "$appimage_name" 2>/dev/null; then
    echo -e "${GREEN}AppImage створено (нативний режим)${NC}"
else
    echo -e "${YELLOW}Нативний режим не вдався, використовую --appimage-extract-and-run...${NC}"
    ARCH=x86_64 ./appimagetool --appimage-extract-and-run --comp zstd "$appdir" "$appimage_name"
    echo -e "${GREEN}AppImage створено (extract-and-run режим)${NC}"
fi

chmod +x "$appimage_name"

echo ""
echo -e "${GREEN}=========================================="
echo "Збірка завершена успішно!"
echo "==========================================${NC}"
echo -e "AppImage: ${YELLOW}$appimage_name${NC}"
echo -e "Версія: ${YELLOW}$APP_VERSION${NC}"
ls -lh "$appimage_name"
echo ""
echo -e "${GREEN}Запустіть AppImage командою:${NC}"
echo -e "${YELLOW}./$appimage_name${NC}"
