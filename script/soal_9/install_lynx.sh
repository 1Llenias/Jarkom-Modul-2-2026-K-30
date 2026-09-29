#!/bin/bash

echo "=========================================="
echo "      Instalasi Lynx Web Browser"
echo "=========================================="

echo "[1] Updating package list..."
apt update

echo "[2] Installing Lynx..."
apt install lynx -y

echo "[3] Checking Lynx installation..."

if command -v lynx >/dev/null 2>&1; then
    echo ""
    echo "Lynx berhasil diinstall!"
    echo "Versi:"
    lynx -version
else
    echo ""
    echo "ERROR: Lynx gagal diinstall!"
    exit 1
fi

echo ""
echo "=========================================="
echo "        Instalasi Berhasil"
echo "=========================================="
echo "Untuk mengakses web vault gunakan:"
echo ""
echo "lynx http://vault.K30.com"
echo ""
echo "Atau untuk menampilkan hasil sebagai text:"
echo ""
echo "lynx -dump http://vault.K30.com"