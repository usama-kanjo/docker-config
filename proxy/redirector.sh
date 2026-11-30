#!/bin/bash
# Squid URL Redirector Script
# Log dosyası (isteğe bağlı, hata ayıklama için)
LOG_FILE="/var/log/squid/redirector.log"

while read line; do
    # Gelen isteği logla (isteğe bağlı)
    echo "$(date): $line" >> $LOG_FILE 2>/dev/null
    
    # Domain kontrolü
    if echo "$line" | grep -q "jellyfin\.kanjo\.me"; then
        echo "302:http://192.168.1.58:8096/"
    elif echo "$line" | grep -q "pihole\.kanjo\.me"; then
        echo "302:http://192.168.1.58/"
    elif echo "$line" | grep -q "npm\.kanjo\.me"; then
        echo "302:http://192.168.1.58:81/"
    else
        # Yönlendirme yok
        echo ""
    fi
done
