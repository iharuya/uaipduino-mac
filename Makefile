# ./ch32fun/ch32fun.mkを参考に、このMacだけで動く設定のみ抽出する
.PHONY: all clean flash

TARGET := main
PREFIX := riscv64-unknown-elf
CC := $(PREFIX)-gcc
OBJCOPY := $(PREFIX)-objcopy
CPP := $(PREFIX)-cpp

CFLAGS := -march=rv32ec -mabi=ilp32e -Os -flto -ffunction-sections -fdata-sections
CFLAGS += -DCH32V003 -Iexternal/ch32fun/ch32fun -I. -nostdlib

all: $(TARGET).bin

LDSCRIPT := generated_ch32v003.ld
$(LDSCRIPT): external/ch32fun/ch32fun/ch32fun.ld
	$(CPP) -P -DCH32V003 -DCH32V00x=1 -DTARGET_MCU_LD=0 -x c $< -o $@

LDFLAGS := -T $(LDSCRIPT) -Lexternal/ch32fun/misc -lgcc -Wl,--gc-sections

MINICHLINK := external/ch32fun/minichlink/minichlink

# Ensure minichlink is built
$(MINICHLINK):
	$(MAKE) -C external/ch32fun/minichlink all



$(TARGET).elf: main.c external/ch32fun/ch32fun/ch32fun.c $(LDSCRIPT)
	$(CC) -o $@ main.c external/ch32fun/ch32fun/ch32fun.c $(CFLAGS) $(LDFLAGS)

$(TARGET).bin: $(TARGET).elf
	$(OBJCOPY) -O binary $< $@

flash: $(TARGET).bin $(MINICHLINK)
	VIDPID=$$(./vidpid.sh) && sudo $(MINICHLINK) -c $$VIDPID -a -w $(TARGET).bin flash -b

clean:
	rm -f $(TARGET).elf $(TARGET).bin $(LDSCRIPT)
	$(MAKE) -C external/ch32fun/minichlink clean
