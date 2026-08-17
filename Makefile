# --- Environment Setup ---
# Point this to wherever you placed the OSS CAD Suite
OSS_CAD_DIR ?= /Applications/oss-cad-suite

# Tell GHDL where to find the standard VHDL libraries
export GHDL_PREFIX = $(OSS_CAD_DIR)/lib/ghdl

# --- Toolchain Paths ---
BIN_DIR = $(OSS_CAD_DIR)/bin
YOSYS = $(BIN_DIR)/yosys
NEXTPNR = $(BIN_DIR)/nextpnr-himbaechel
GOWIN_PACK = $(BIN_DIR)/gowin_pack
OPENFPGALOADER = $(BIN_DIR)/openFPGALoader

# --- Board Configuration (Tang Nano 9K) ---
BOARD = tangnano9k
FAMILY = GW1N-9C
DEVICE = GW1NR-LV9QN88PC6/I5

# --- Project Structure ---
TARGET_NAME = blink
BUILD_DIR = build/$(TARGET_NAME)

# Target output files
TARGET_JSON = $(BUILD_DIR)/$(TARGET_NAME).json
TARGET_PNR_JSON = $(BUILD_DIR)/$(TARGET_NAME).pnr.json
TARGET_FS = $(BUILD_DIR)/$(TARGET_NAME).fs

# --- Source Files ---
# Point to your VHDL and Constraints file
VHDL_SRC = src/blink.vhd
CST_SRC = src/tangnano9k.cst

# --- Build Rules ---
.PHONY: all clean flash

# Default target
all: $(TARGET_FS)

# 1. Synthesize VHDL into a JSON netlist using Yosys + GHDL Plugin
$(TARGET_JSON): $(VHDL_SRC)
	@mkdir -p $(dir $@)
	$(YOSYS) -m ghdl -p "ghdl $(VHDL_SRC) -e $(TARGET_NAME); synth_gowin -top $(TARGET_NAME) -json $@"

# 2. Place and Route the netlist to physical pins using NextPNR
$(TARGET_PNR_JSON): $(TARGET_JSON) $(CST_SRC)
	$(NEXTPNR) --json $< \
		--write $@ \
		--device $(DEVICE) \
		--vopt family=$(FAMILY) \
		--vopt cst=$(CST_SRC)

# 3. Pack the routed design into a flashable bitstream (.fs)
$(TARGET_FS): $(TARGET_PNR_JSON)
	$(GOWIN_PACK) -d $(FAMILY) -o $@ $<

# --- Utility Targets ---

# 4. Flash the bitstream to the FPGA's SRAM
flash: $(TARGET_FS)
	$(OPENFPGALOADER) -b $(BOARD) $<

# Wipe the build directory
clean:
	rm -rf build/
