ifndef PS5_PAYLOAD_SDK
$(error PS5_PAYLOAD_SDK is undefined)
endif
include $(PS5_PAYLOAD_SDK)/toolchain/prospero.mk

PS5_HOST ?= ps5
PS5_PORT ?= 9021

hello.elf: hello.o
	$(CC) $< -o $@

hello.o: src/main.zig
	zig build-obj src/main.zig -target x86_64-freebsd -mcpu baseline \
	  -OReleaseSmall -fPIC -fno-stack-protector -fstrip -femit-bin=$@

test: hello.elf
	nc -w 1 $(PS5_HOST) $(PS5_PORT) < hello.elf