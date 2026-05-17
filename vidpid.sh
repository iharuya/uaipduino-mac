#!/bin/sh

for DEV_NAME in "32V003" "V-USB" "rv003usb" "ch32v003"; do
    IOREG_OUT=$(ioreg -n "$DEV_NAME" -r -d 1 -l 2>/dev/null)
    if [ -n "$IOREG_OUT" ]; then
        FOUND_NAME="$DEV_NAME"
        break
    fi
done

if [ -z "$IOREG_OUT" ]; then
    echo "Error: USB device not found in IOUSB registry. Please check if the device is plugged in and in programming/bootloader mode." >&2
    exit 1
fi

VENDOR_DEC=$(echo "$IOREG_OUT" | awk -F' = ' '/"idVendor"/ {print $2; exit}' | tr -d '[:space:]')
PRODUCT_DEC=$(echo "$IOREG_OUT" | awk -F' = ' '/"idProduct"/ {print $2; exit}' | tr -d '[:space:]')

if [ -z "$VENDOR_DEC" ] || [ -z "$PRODUCT_DEC" ]; then
    echo "Error: Failed to parse idVendor or idProduct from the V-USB device properties." >&2
    exit 1
fi

case "$VENDOR_DEC" in
    ''|*[!0-9]*)
        echo "Error: Parsed idVendor '$VENDOR_DEC' is not a valid decimal number." >&2
        exit 1
        ;;
esac

case "$PRODUCT_DEC" in
    ''|*[!0-9]*)
        echo "Error: Parsed idProduct '$PRODUCT_DEC' is not a valid decimal number." >&2
        exit 1
        ;;
esac

VENDOR_HEX=$(printf "%04x" "$VENDOR_DEC" 2>/dev/null)
PRODUCT_HEX=$(printf "%04x" "$PRODUCT_DEC" 2>/dev/null)

if [ -z "$VENDOR_HEX" ] || [ -z "$PRODUCT_HEX" ]; then
    echo "Error: Failed to convert decimal values to hexadecimal format." >&2
    exit 1
fi

echo "0x${VENDOR_HEX}${PRODUCT_HEX}"
