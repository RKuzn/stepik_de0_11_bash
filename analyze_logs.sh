#!/bin/bash

# Проверяем, передан ли аргумент
if [ -z "$1" ]; then
    echo "Пожалуйста, укажите файл с логами (например: ./analyze.sh access.log)."
    exit 1
fi

logfile="$1"

# Проверяем, что аргумент — существующий файл
if [ ! -f "$logfile" ]; then
    echo "Указанный путь не является файлом или файл не существует: $logfile"
    exit 1
fi

report_file="report.txt"

awk -v report_file="$report_file" '
    BEGIN {
        total_requests = 0
    }

    {
        # Общее количество запросов
        total_requests++

        # Уникальные IP
        ip = $1
        if (!(ip in ips)) {
            ips[ip] = 1
            unique_ips++
        }

        # Методы
        method = $6
        gsub(/"/, "", method)
        methods[method]++

        # URL
        url = $7
        urls[url]++
    }

    END {
        # Пишем отчет в файл
        # Заголовок
        print "Отчет о логе веб-сервера" > report_file
        print "==========================" >> report_file
        print "" >> report_file

        # Общее количество запросов
        print "Общее количество запросов: " total_requests >> report_file

        # Количество уникальных IP
        print "Количество уникальных IP-адресов: " (unique_ips + 0) >> report_file
        print "" >> report_file

        # Количество по методам
        print "Количество запросов по методам:" >> report_file
        for (m in methods) {
            print m " " methods[m] >> report_file
        }
        print "" >> report_file

        # Самый популярный URL
        max = 0
        popular = ""
        popular_count = 0
        for (u in urls) {
            if (urls[u] > max) {
                max = urls[u]
                popular = u
                popular_count = max
            }
        }
        print "Самый популярный URL: " popular_count " " popular >> report_file
    }
' "$logfile"

echo "Отчет сохранен в файл $report_file"
echo "Использованный лог-файл: $logfile"
