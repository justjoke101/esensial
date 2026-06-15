#!/bin/bash
VM2_IP="192.168.1.51"
VM2_USER="ham1"

echo "======================================================"
echo "   SISTEM MONITORING INFRASTRUKTUR WEB - SIJA XI Ganjil "
echo "======================================================"

# 1. Cek status HAProxy Lokal
if systemctl is-active --quiet haproxy; then
    echo -e "[OK] Service HAProxy Lokal berjalan dengan normal."
else
    echo -e "[CRITICAL] Service HAProxy Lokal MATI / ERROR!"
fi

# 2. Cek koneksi ke VM 2
if ping -c 2 -W 2 $VM2_IP > /dev/null; then
    echo -e "[OK] Jaringan ke VM 2 ($VM2_IP) terhubung dengan baik."
else
    echo -e "[CRITICAL] VM 2 ($VM2_IP) Tidak Dapat Dijangkau!"
fi

# 3. Remote cek container di VM 2 via SSH
echo "------------------------------------------------------"
echo "Memeriksa status container Docker di VM 2 via SSH..."
CONTAINER_CHECK=$(ssh -o ConnectTimeout=5 ${VM2_USER}@${VM2_IP} "sudo docker ps --format '{{.Names}}: {{.Status}}'")

if [ -z "$CONTAINER_CHECK" ]; then
    echo -e "[CRITICAL] Tidak ada container yang berjalan atau akses SSH ditolak!"
else
    echo "$CONTAINER_CHECK" | while read -r line; do
        if echo "$line" | grep -q "Up"; then
            echo -e "[OK] Container -> $line"
        else
            echo -e "[CRITICAL] Container bermasalah -> $line"
        fi
    done
fi
echo "======================================================"
