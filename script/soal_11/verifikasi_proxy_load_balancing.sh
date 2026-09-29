#!/bin/bash

echo "=============================================="
echo "       REVERSE PROXY & LOAD BALANCING TEST"
echo "=============================================="
echo ""

# ==========================================
# KONFIGURASI
# ==========================================

PENNY_HOST="penny.K30.com"
ABBEY_HOST="abbey.K30.com"

PENNY_IP="192.226.3.2"
ABBEY_IP="192.226.2.2"

PENNY_BACKEND_1="192.226.1.4"
PENNY_BACKEND_2="192.226.1.5"

ABBEY_BACKEND_1="192.226.1.6"
ABBEY_BACKEND_2="192.226.1.7"

REQUESTS=20


# ==========================================
# CEK DEPENDENCY
# ==========================================

if ! command -v curl >/dev/null 2>&1; then
    echo "ERROR: curl belum terinstall."
    echo "Install dengan: apt install curl -y"
    exit 1
fi


# ==========================================
# FUNGSI
# ==========================================

test_proxy() {

    local NAME="$1"
    local HOST="$2"
    local GATEWAY_IP="$3"
    local BACKEND1="$4"
    local BACKEND2="$5"

    echo ""
    echo "=============================================="
    echo " TEST: $NAME"
    echo "=============================================="

    echo ""
    echo "[1] DNS"
    echo "----------------------------------------------"

    dig +short "$HOST"

    echo ""
    echo "Gateway yang diharapkan : $GATEWAY_IP"
    echo "Backend 1               : $BACKEND1"
    echo "Backend 2               : $BACKEND2"


    echo ""
    echo "[2] Reverse Proxy"
    echo "----------------------------------------------"

    RESPONSE=$(curl -s --max-time 5 "http://$HOST/backend/")

    if [ $? -eq 0 ]; then
        echo "STATUS : BERHASIL"
        echo ""
        echo "Response:"
        echo "$RESPONSE" | head -n 5
    else
        echo "STATUS : GAGAL"
        return
    fi


    echo ""
    echo "[3] Load Balancing"
    echo "----------------------------------------------"

    echo "Melakukan $REQUESTS request..."
    echo ""

    BACKEND1_COUNT=0
    BACKEND2_COUNT=0
    UNKNOWN_COUNT=0

    for i in $(seq 1 $REQUESTS); do

        RESPONSE=$(curl -s --max-time 5 "http://$HOST/backend/")

        if echo "$RESPONSE" | grep -qi "OBLADI"; then
            BACKEND1_COUNT=$((BACKEND1_COUNT + 1))
            echo "Request $i : OBLADI"

        elif echo "$RESPONSE" | grep -qi "DESMOND"; then
            BACKEND2_COUNT=$((BACKEND2_COUNT + 1))
            echo "Request $i : DESMOND"

        elif echo "$RESPONSE" | grep -qi "OBLADA"; then
            BACKEND1_COUNT=$((BACKEND1_COUNT + 1))
            echo "Request $i : OBLADA"

        elif echo "$RESPONSE" | grep -qi "MOLLY"; then
            BACKEND2_COUNT=$((BACKEND2_COUNT + 1))
            echo "Request $i : MOLLY"

        else
            UNKNOWN_COUNT=$((UNKNOWN_COUNT + 1))
            echo "Request $i : BACKEND TIDAK DIKENALI"
        fi

    done


    echo ""
    echo "----------------------------------------------"
    echo "HASIL LOAD BALANCING"
    echo "----------------------------------------------"

    echo "Backend 1 : $BACKEND1_COUNT request"
    echo "Backend 2 : $BACKEND2_COUNT request"
    echo "Unknown   : $UNKNOWN_COUNT request"


    if [ "$BACKEND1_COUNT" -gt 0 ] && [ "$BACKEND2_COUNT" -gt 0 ]; then
        echo ""
        echo "STATUS : LOAD BALANCING BERHASIL"
        echo "Kedua backend menerima request."
    elif [ "$BACKEND1_COUNT" -gt 0 ] || [ "$BACKEND2_COUNT" -gt 0 ]; then
        echo ""
        echo "STATUS : REVERSE PROXY BERHASIL"
        echo "Tetapi hanya satu backend yang terdeteksi."
    else
        echo ""
        echo "STATUS : LOAD BALANCING GAGAL"
    fi


    echo ""
    echo "[4] Host Header"
    echo "----------------------------------------------"

    echo "Request dikirim menggunakan:"
    echo "Host: $HOST"

    echo ""
    echo "Gunakan access log backend untuk memastikan"
    echo "Host diteruskan oleh reverse proxy."


    echo ""
    echo "[5] X-Real-IP"
    echo "----------------------------------------------"

    CLIENT_IP=$(hostname -I | awk '{print $1}')

    echo "Client hostname : $(hostname)"
    echo "Client IP       : $CLIENT_IP"
    echo ""
    echo "Backend seharusnya menerima:"
    echo "X-Real-IP: $CLIENT_IP"

}


# ==========================================
# TEST PENNY
# ==========================================

test_proxy \
    "PENNY → VAULT" \
    "$PENNY_HOST" \
    "$PENNY_IP" \
    "$PENNY_BACKEND_1" \
    "$PENNY_BACKEND_2"


# ==========================================
# TEST ABBEY
# ==========================================

test_proxy \
    "ABBEY → CORE" \
    "$ABBEY_HOST" \
    "$ABBEY_IP" \
    "$ABBEY_BACKEND_1" \
    "$ABBEY_BACKEND_2"


# ==========================================
# SELESAI
# ==========================================

echo ""
echo "=============================================="
echo "              TEST SELESAI"
echo "=============================================="