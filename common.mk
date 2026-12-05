# Override GNU Make's built-in g++ default while honoring user settings.
ifeq ($(origin CXX),default)
CXX := clang++
endif
CXX ?= clang++
EIGEN3_INCLUDE ?= /opt/homebrew/include/eigen3
CXXFLAGS = -std=c++20 -O2 -Wall -I$(EIGEN3_INCLUDE) $(CXXFLAGS_EXTRA)
TECTONIC ?= $(HOME)/.local/bin/tectonic

SRC_DIR = src
SRCS = $(wildcard $(SRC_DIR)/assignment*.cpp)
BUILD = build
PROGS = $(SRCS:$(SRC_DIR)/%.cpp=$(BUILD)/%)
CACHE = $(BUILD)/.cache
RUN_TARGETS = $(SRCS:$(SRC_DIR)/%.cpp=run-%)

.PHONY: all run plot report clean $(RUN_TARGETS)

all: $(PROGS)

$(BUILD)/%: $(SRC_DIR)/%.cpp | $(BUILD)
	$(CXX) $(CXXFLAGS) $< -o $@ $(LDLIBS)

$(BUILD) $(CACHE):
	mkdir -p $@

run: $(SRCS:$(SRC_DIR)/%.cpp=$(CACHE)/%.done)

$(CACHE)/%.done: $(BUILD)/% | $(CACHE)
	@mkdir -p data
	./$<
	touch $@

$(RUN_TARGETS): run-%: $(BUILD)/%
	@mkdir -p data
	./$<

plot:
	@mkdir -p figure
	gnuplot main.gp

report: $(REPORT_DEPS)
	mkdir -p report/build
	cd report && "$(TECTONIC)" --untrusted --keep-logs --outdir build main.tex

clean:
	rm -rf $(BUILD) report/build
