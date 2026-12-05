CARGO ?= cargo
TECTONIC ?= $(HOME)/.local/bin/tectonic

BIN_SRCS = $(wildcard src/bin/assignment*.rs)
BINS = $(patsubst src/bin/%.rs,%,$(BIN_SRCS))
LIB_SRCS = $(filter-out src/bin/%,$(wildcard src/*.rs src/*/*.rs))
TARGET_DIR = target/release
CACHE = target/.cache
RUN_TARGETS = $(BINS:%=run-%)

.PHONY: all run plot report clean $(RUN_TARGETS)

all:
	$(CARGO) build --release

$(TARGET_DIR)/%: src/bin/%.rs $(LIB_SRCS) Cargo.toml
	$(CARGO) build --release --bin $*

$(CACHE):
	mkdir -p $@

run: $(BINS:%=$(CACHE)/%.done)

$(CACHE)/%.done: $(TARGET_DIR)/% | $(CACHE)
	@mkdir -p data
	./$<
	touch $@

$(RUN_TARGETS): run-%: $(TARGET_DIR)/%
	@mkdir -p data
	./$<

plot:
	@mkdir -p figure
	gnuplot main.gp

report: $(REPORT_DEPS)
	mkdir -p report/build
	cd report && "$(TECTONIC)" --untrusted --keep-logs --outdir build main.tex

clean:
	rm -rf target build report/build
