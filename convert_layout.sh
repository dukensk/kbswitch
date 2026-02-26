#!/bin/sh

# switch-layout-kde.sh — смена раскладки выделенного текста для KDE Wayland
# Зависимости: wl-clipboard, wtype, awk (обычно установлен), notify-send (опционально)


text=$(wl-paste --primary 2>/dev/null || wl-paste 2>/dev/null)

if [ -z "$text" ]; then
    notify-send -i am-dialog-warning-symbolic "ШТОШ" "Не удалось скопировать текст (возможно, ничего и не выделено), а буфер обмена пуст."
    exit 1
fi


# ----- Автоопределение раскладки (как в предыдущем ответе) -----
count_chars() {
    echo "$1" | awk '{
        c=0; l=0
        for(i=1;i<=length($0);i++) {
            s=substr($0,i,1)
            if(s~/[а-яА-ЯёЁ]/) c++
            else if(s~/[a-zA-Z]/) l++
        }
    } END {print c, l}'
}
read -r cyr lat <<EOF
$(count_chars "$text")
EOF

# ----- Таблицы преобразования -----
rus2eng='y@йцукенгшщзхъфывапролджэячсмитьбюёЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮЁ№@qwertyuiop[]asdfghjkl;'\''zxcvbnm,.`QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>~#@'
eng2rus='y@qwertyuiop[]asdfghjkl;'\''zxcvbnm,.`QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>~#@йцукенгшщзхъфывапролджэячсмитьбюёЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮЁ№@'

# ----- Направление -----
if [ "$cyr" -gt "$lat" ]; then
    converted=$(echo "$text" | sed "$rus2eng")
    qdbus6 org.kde.keyboard /Layouts org.kde.KeyboardLayouts.setLayout 0
elif [ "$lat" -gt "$cyr" ]; then
    converted=$(echo "$text" | sed "$eng2rus")
    qdbus6 org.kde.keyboard /Layouts org.kde.KeyboardLayouts.setLayout 1
else
    converted=$(echo "$text" | sed "$eng2rus")  # по умолчанию en → ru
    qdbus6 org.kde.keyboard /Layouts org.kde.KeyboardLayouts.setLayout 1
fi


printf "$converted" | wl-copy

if [ -z "$converted" ]; then
  notify-send -i config-language-symbolic "УВЫ" "Что-то пошло не так, и раскладку изменить не удалось"
fi

notify-send -i config-language-symbolic "Раскладка изменена" "Преобразованный текст скопирован в буфер обмена."