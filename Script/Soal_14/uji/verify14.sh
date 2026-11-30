#!/bin/sh
# ============================================================================
# verify14.sh - Verifikasi Soal 14 (jam kunjungan Pen-Pen).
# Jalankan di node masing-masing:  sh verify14.sh
#   - Unit-01 (Pilot): ping ke Pen-Pen harus BERHASIL hanya pada jam PILOT
#     (Senin-Jumat), di luar itu harus DITOLAK.
#   - Lilith (Staf)  : ping harus BERHASIL hanya pada jam STAF (setiap hari),
#     di luar itu harus DITOLAK.
#   - Spy (Dummy)    : ping harus SELALU DITOLAK.
#
# CARA PAKAI:
#   sh verify14.sh                          -> pakai jadwal resmi (default)
#   sh verify14.sh <pilot_start> <pilot_stop> <staf_start> <staf_stop>
#   contoh saat uji "cocok":   sh verify14.sh 09:00 10:00 16:00 17:00
#   (samakan dgn PILOT_START/PILOT_STOP/STAF_START/STAF_STOP di soal14.sh)
#
# Jam: jam komputer container = UTC; WIB = UTC + 7. Jam TIDAK diubah.
# ============================================================================

PP=192.228.3.194   # Pen-Pen

PILOT_START="${1:-08:00}"
PILOT_STOP="${2:-16:00}"
PILOT_DAYS="${3:-Mon,Tue,Wed,Thu,Fri}"
STAF_START="${4:-17:00}"
STAF_STOP="${5:-23:00}"

# --- jam sekarang ---
NOW_UTC=$(date -u +%H:%M)
h=$((10#$(date -u +%H))); m=$((10#$(date -u +%M)))
t=$((h*60 + m + 420)); t=$((t % 1440))
NOW_WIB=$(printf '%02d:%02d' $((t/60)) $((t%60)))
DOW=$(date -u +%u)   # 1=Senin .. 7=Minggu (jendela tak melewati tengah malam: hari WIB = hari UTC)
case $DOW in 1) D="Mon";; 2) D="Tue";; 3) D="Wed";; 4) D="Thu";; 5) D="Fri";; 6) D="Sat";; *) D="Sun";; esac

in_window() { # start stop -> 0 jika NOW_WIB di [start, stop]
  s=$((10#${1%%:*} * 60 + 10#${1##*:}))
  e=$((10#${2%%:*} * 60 + 10#${2##*:}))
  n=$((10#${NOW_WIB%%:*} * 60 + 10#${NOW_WIB##*:}))
  [ "$n" -ge "$s" ] && [ "$n" -le "$e" ]
}
day_ok() { case ",$PILOT_DAYS," in *",$D,"*) return 0;; *) return 1;; esac; }

echo "==> Verifikasi Soal 14 dari $(hostname -s) ke Pen-Pen $PP"
echo "    Sekarang UTC=$NOW_UTC | WIB=$NOW_WIB | hari=$D | jadwal: Pilot $PILOT_START-$PILOT_STOP ($PILOT_DAYS), Staf $STAF_START-$STAF_STOP"

# --- ping 2 paket ---
ping -c2 -W2 "$PP" >/dev/null 2>&1; RC=$?

# --- harapan sesuai grup ---
case "$(hostname -s)" in
  Unit-01)
    if in_window "$PILOT_START" "$PILOT_STOP" && day_ok; then HARUS=1; else HARUS=0; fi
    GRUP="Pilot" ;;
  Lilith)
    if in_window "$STAF_START" "$STAF_STOP"; then HARUS=1; else HARUS=0; fi
    GRUP="Staf Geofront" ;;
  Spy)     HARUS=0; GRUP="Terduga Dummy System (selalu ditolak)" ;;
  *) echo "Jalankan script ini di Unit-01, Lilith, atau Spy."; exit 1 ;;
esac

if [ "$RC" -eq 0 ]; then HASIL=1; R="BERHASIL"; else HASIL=0; R="DITOLAK"; fi

if [ "$HASIL" -eq "$HARUS" ]; then
  echo "[PASS] $GRUP: ping $R, sesuai jadwal"
  echo "=> Soal 14 ($(hostname -s)): PASS"
  exit 0
else
  echo "[FAIL] $GRUP: ping $R, TIDAK sesuai jadwal (harusnya $([ "$HARUS" = 1 ] && echo BERHASIL || echo DITOLAK))"
  echo "=> Soal 14 ($(hostname -s)): FAIL"
  exit 1
fi
