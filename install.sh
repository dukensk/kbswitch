#!/bin/bash

echo "Installing kbswitch..."

# Делаем файлы исполняемыми
chmod +x ~/opt/kbswitch/convert_layout.sh
chmod +x ~/opt/kbswitch/change_case.sh

# Создаем ссылку на файл в ~/.local/bin
ln -s ~/opt/kbswitch/convert_layout.sh ~/.local/bin/convert_layout.sh
ln -s ~/opt/kbswitch/change_case.sh ~/.local/bin/change_case.sh

echo "Installation complete!"
