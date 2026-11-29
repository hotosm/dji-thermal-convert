#!/usr/bin/env bash
# Test with the sample photos from the DJI SDK's dataset/ folder.
# Run ./test.sh DATASET_DIR.
set -euo pipefail

dataset=$1
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0

check() {
    local description=$1
    shift
    if "$@"; then
        echo "ok   $description"
    else
        echo "FAIL $description"
        failures=$((failures + 1))
    fi
}

tag() { exiftool -s3 "-$1" "$2"; }
tif_count() { find "$1" -name '*.tif' | wc -l; }

dji-thermal-convert "$dataset/M3T" "$work/m3t" >/dev/null
first="$work/m3t/DJI_0001_R.tif"
check "M3T converts every image" [ "$(tif_count "$work/m3t")" -eq "$(find "$dataset/M3T" -iname '*.jpg' | wc -l)" ]
check "output is float32" [ "$(tag SampleFormat "$first")/$(tag BitsPerSample "$first")" = "Float/32" ]
# raw2tiff defaults to reversed bits, which Pillow (and so ODM) cannot read.
check "output uses normal bit order" [ "$(tag FillOrder "$first")" = "Normal" ]
check "output is tagged LWIR" [ "$(exiftool -config xmp.config -s3 -XMP-Camera:BandName "$first")" = "LWIR" ]
check "camera model is copied" [ "$(tag Model "$first")" = "$(tag Model "$dataset/M3T/DJI_0001_R.JPG")" ]
check "no temporary files are left" [ -z "$(find "$work/m3t" -type f ! -name '*.tif')" ]

check "distance above the M3T range is clamped" \
    dji-thermal-convert --distance 100 --humidity 80 --emissivity 0.95 \
    --ambient 25 --reflection 25 "$dataset/M3T" "$work/m3t-params"

# Add GPS and gimbal tags to a sample and give it a .jpeg extension.
mkdir "$work/gps"
gps_src="$work/gps/DJI_20260101060000_0001_T.jpeg"
cp "$dataset/M3T/DJI_0001_R.JPG" "$gps_src"
exiftool -q -overwrite_original -GPSLatitude=8.48 -GPSLatitudeRef=N \
    -GPSLongitude=13.23 -GPSLongitudeRef=W -XMP-drone-dji:GimbalPitchDegree=-90.0 "$gps_src"
dji-thermal-convert "$work/gps" "$work/gps-out" >/dev/null
gps_tif="$work/gps-out/DJI_20260101060000_0001_T.tif"
check "GPS is copied" [ "$(exiftool -s3 -n -GPSLongitude "$gps_tif")" = "-13.23" ]
check "DJI gimbal XMP is copied" [ "$(tag GimbalPitchDegree "$gps_tif")" = "-90.0" ]

dji-thermal-convert "$dataset/M30T" "$work/m30t" >/dev/null
check "M30T uses the raw size, not the JPEG size" \
    [ "$(tag ImageSize "$work/m30t/DJI_0001_R.tif")" = "640x512" ]

check "distance below the M3T range is clamped" \
    dji-thermal-convert --distance 0 "$dataset/M3T" "$work/m3t-low"

mkdir "$work/rerun"
cp "$dataset/M3T/DJI_0001_R.JPG" "$work/rerun/"
dji-thermal-convert "$work/rerun" "$work/rerun-out" >/dev/null
: >"$work/rerun/DJI_0001_R.JPG"
check "rerun with a broken source fails and leaves no stale TIFF" \
    bash -c '! dji-thermal-convert "$0" "$1" 2>/dev/null && [ ! -e "$1/DJI_0001_R.tif" ]' \
    "$work/rerun" "$work/rerun-out"

mkdir "$work/empty"
check "empty input fails" bash -c '! dji-thermal-convert "$0" "$1/out" 2>/dev/null' "$work/empty" "$work"
check "zero jobs is rejected" \
    bash -c '! dji-thermal-convert --jobs 0 "$0" "$1/out" 2>/dev/null' "$dataset/M3T" "$work"
check "non-numeric option is rejected" \
    bash -c '! dji-thermal-convert --ambient warm "$0" "$1/out" 2>/dev/null' "$dataset/M3T" "$work"

[ "$failures" -eq 0 ]
