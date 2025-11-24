# Makefile - build all assembly modules and link into single executable
ASM = nasm
ASMFLAGS = -felf64 -g
LD = ld
OUT = assembly-http-server

SRCDIR = src
OBJDIR = build
SOURCES = $(wildcard $(SRCDIR)/*.asm)
OBJECTS = $(patsubst $(SRCDIR)/%.asm,$(OBJDIR)/%.o,$(SOURCES))

.PHONY: all clean

all: $(OUT)

$(OBJDIR)/%.o: $(SRCDIR)/%.asm | $(OBJDIR)
	$(ASM) $(ASMFLAGS) $< -o $@

$(OBJDIR):
	mkdir -p $(OBJDIR)

$(OUT): $(OBJECTS)
	$(LD) -o $@ $^

clean:
	rm -rf $(OBJDIR) $(OUT)
