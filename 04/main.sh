#!/bin/bash

# =============================================
# Генератор 5 дней Nginx логов (combined format)
# Формат: $remote_addr - $remote_user [$time_local] "$request" $status $body_bytes_sent "$http_referer" "$http_user_agent"
#
# HTTP-КОДЫ ОТВЕТА (что означают):
# 200 OK          — запрос успешен
# 201 Created     — ресурс создан (POST/PUT)
# 400 Bad Request — ошибка в запросе клиента
# 401 Unauthorized— нужна авторизация
# 403 Forbidden   — доступ запрещён
# 404 Not Found   — страница не найдена
# 500 Internal Server Error   — ошибка сервера
# 501 Not Implemented         — метод не поддерживается
# 502 Bad Gateway             — шлюз не отвечает
# 503 Service Unavailable     — сервер перегружен
# =============================================

methods=("GET" "POST" "PUT" "PATCH" "DELETE")
status_codes=(200 200 200 200 201 400 401 403 404 404 404 500 501 502 503)
urls=("/" "/index.html" "/api/v1/users" "/login" "/about" "/contact" "/static/js/app.js" "/images/logo.png" "/admin" "/search?q=test")
agents=(
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/129.0 Safari/537.36"
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 Safari/605.1.15"
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 Firefox/130.0"
    "Opera/9.80 (Windows NT 6.1; WOW64) Presto/2.12.388 Version/12.18"
    "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 Mobile/15E148 Safari/604.1"
    "Mozilla/5.0 (compatible; Googlebot/2.1; +http://www.google.com/bot.html)"
    "curl/7.68.0"
    "Wget/1.21.3"
)

random_ip() {
    printf "%d.%d.%d.%d" $((RANDOM%255+1)) $((RANDOM%255+1)) $((RANDOM%255+1)) $((RANDOM%255+1))
}

random_bytes() {
    echo $((RANDOM%49000+1000))
}

generate_day_log() {
    local day_offset=$1
    local logfile=$2

    local day=$(date -d "$day_offset days ago" '+%d/%b/%Y')
    local start_time=$(date -d "$day_offset days ago" '+%s')
    local end_time=$((start_time + 86399))

    local entries=$((RANDOM%901+100))
    local current_time=$start_time

    > "$logfile" 

    for ((i=0; i<entries; i++)); do

        current_time=$((start_time + (86399 * i / entries) + (RANDOM%60)))
        local time_local=$(date -d "@$current_time" '+%d/%b/%Y:%H:%M:%S %z')

        local ip=$(random_ip)
        local method=${methods[$RANDOM%${#methods[@]}]}
        local url=${urls[$RANDOM%${#urls[@]}]}
        local status=${status_codes[$RANDOM%${#status_codes[@]}]}
        local bytes=$(random_bytes)
        local agent=${agents[$RANDOM%${#agents[@]}]}


        if ((RANDOM%4 == 0)); then
            referer="-"
        else
            referer="https://example.com$(shuf -n1 -e "${urls[@]}")"
        fi


        printf '%s - - [%s] "%s %s HTTP/1.1" %d %d "%s" "%s"\n' \
            "$ip" "$time_local" "$method" "$url" "$status" "$bytes" "$referer" "$agent" >> "$logfile"
    done

    echo "Создан: $logfile ($entries записей, $day)"
}

echo "Генерация 5 дней Nginx логов..."

for i in {0..4}; do
    logfile="access_day_$((i+1)).log"
    generate_day_log $i "$logfile"
done

echo "Готово! Создано 5 файлов:"
ls -lh access_day_*.log