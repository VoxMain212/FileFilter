#!/bin/bash
set -e

echo "🔧 Установка File Filter Service..."

# Переменные
SERVICE_NAME="file_filter"
INSTALL_DIR="/opt/file_filter"
CONFIG_DIR="/etc/file_filter"
LOG_DIR="/var/log/file_filter"
SERVICE_FILE="/etc/systemd/system/${SERVICE_NAME}.service"
USER="${SUDO_USER:-$USER}"

# Проверка root
if [ "$EUID" -ne 0 ]; then
    echo "❌ Запустите от root (sudo ./install.sh)"
    exit 1
fi

# Создание директорий
echo "📁 Создание директорий..."
mkdir -p "$INSTALL_DIR"
mkdir -p "$CONFIG_DIR"
mkdir -p "$LOG_DIR"

# Копирование файлов
echo "📦 Копирование файлов..."
cp file_filter.py "$INSTALL_DIR/"
cp file_filter.service "$SERVICE_FILE"

# Установка прав
echo "🔐 Установка прав..."
chown -R "$USER:$USER" "$INSTALL_DIR"
chown -R "$USER:$USER" "$CONFIG_DIR"
chown -R "$USER:$USER" "$LOG_DIR"
chmod +x "$INSTALL_DIR/file_filter.py"

# Обновление пользователя в service файле
echo "⚙️ Настройка сервиса..."
sed -i "s/your_username/$USER/g" "$SERVICE_FILE"
sed -i "s|/home/your_username|/home/$USER|g" "$SERVICE_FILE"

# Создание примера конфигурации
echo "📝 Создание конфигурации..."
python3 "$INSTALL_DIR/file_filter.py" --init-config

# Перезагрузка systemd
echo "🔄 Перезагрузка systemd..."
systemctl daemon-reload

# Включение и запуск сервиса
echo "🚀 Запуск сервиса..."
systemctl enable "$SERVICE_NAME"
systemctl start "$SERVICE_NAME"

# Статус
echo ""
echo "✅ Установка завершена!"
echo ""
echo "📊 Статус сервиса:"
systemctl status "$SERVICE_NAME" --no-pager
echo ""
echo "📋 Полезные команды:"
echo "   systemctl status $SERVICE_NAME     # Статус"
echo "   systemctl stop $SERVICE_NAME       # Остановить"
echo "   systemctl start $SERVICE_NAME      # Запустить"
echo "   systemctl restart $SERVICE_NAME    # Перезапустить"
echo "   journalctl -u $SERVICE_NAME -f     # Логи в реальном времени"
echo "   cat $CONFIG_DIR/config.json        # Конфигурация"
echo ""