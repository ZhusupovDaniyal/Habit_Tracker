#!/bin/bash

# Pre-commit script для проверки качества кода
# Использование: ./scripts/pre_commit.sh

set -e  # Остановить выполнение при любой ошибке

echo "🔍 Запуск pre-commit проверок..."
echo ""

# 1. Форматирование кода
echo "📝 Форматирование кода..."
dart format .
if [ $? -eq 0 ]; then
    echo "✅ Форматирование завершено успешно"
else
    echo "❌ Ошибка форматирования"
    exit 1
fi
echo ""

# 2. Анализ кода
echo "🔍 Анализ кода..."
flutter analyze
if [ $? -eq 0 ]; then
    echo "✅ Анализ кода прошел успешно"
else
    echo "❌ Найдены проблемы в коде"
    exit 1
fi
echo ""

# 3. Запуск тестов
echo "🧪 Запуск тестов..."
flutter test
if [ $? -eq 0 ]; then
    echo "✅ Все тесты прошли успешно"
else
    echo "❌ Некоторые тесты не прошли"
    exit 1
fi
echo ""

echo "🎉 Все проверки прошли успешно! Код готов к коммиту."