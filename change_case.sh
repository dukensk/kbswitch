#!/bin/bash
# Скрипт для переключения регистра выделенного текста

text=$(wl-paste --primary 2>/dev/null || wl-paste 2>/dev/null)

if [ -z "$text" ]; then
    notify-send -i am-dialog-warning-symbolic "ШТОШ" "Не удалось скопировать текст (возможно, ничего и не выделено), а буфер обмена пуст."
    exit 1
fi

# Функции преобразования регистра (поддержка UTF-8 через awk)
to_upper() {
    printf "%s" "$1" | awk '{ print toupper($0); }'
}

to_lower() {
    printf "%s" "$1" | awk '{ print tolower($0); }'
}

swap_case() {
    printf "%s" "$1" | awk '{
        for (i = 1; i <= length($0); i++) {
            c = substr($0, i, 1)
            if (c ~ /[[:lower:]]/)
                printf "%s", toupper(c)
            else if (c ~ /[[:upper:]]/)
                printf "%s", tolower(c)
            else
                printf "%s", c
        }
        printf "\n"
    }'
}

converted=$(swap_case "$text")

printf "$converted" | wl-copy

if [ -z "$converted" ]; then
  notify-send -i am-dialog-warning-symbolic "УВЫ" "Что-то пошло не так, и раскладку изменить не удалось"
fi

notify-send -i config-language-symbolic "Регистр текста изменен" "Преобразованный текст скопирован в буфер обмена."