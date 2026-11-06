CXX = clang++
EIGEN3_INCLUDE ?= /opt/homebrew/include/eigen3
CXXFLAGS = -std=c++20 -O2 -Wall -I$(EIGEN3_INCLUDE)
TECTONIC ?= $(HOME)/.local/bin/tectonic

SRCS = $(wildcard assignment*.cpp)
BUILD = build
PROGS = $(SRCS:%.cpp=$(BUILD)/%)
CACHE = $(BUILD)/.cache
RUN_TARGETS = $(SRCS:%.cpp=run-%)

.PHONY: all run plot report clean $(RUN_TARGETS)

all: $(PROGS)

$(BUILD)/%: %.cpp | $(BUILD)
	$(CXX) $(CXXFLAGS) $< -o $@

$(BUILD) $(CACHE):
	mkdir -p $@

run: $(SRCS:%.cpp=$(CACHE)/%.done)

$(CACHE)/%.done: $(BUILD)/% | $(CACHE)
	@mkdir -p data
	./$<
	touch $@

$(RUN_TARGETS): run-%: $(BUILD)/%
	@mkdir -p data
	./$<

plot:
	gnuplot main.gp

report:
	python3 report/results.py
	mkdir -p report/build
	cd report && "$(TECTONIC)" --untrusted --keep-logs --outdir build main.tex

clean:
	rm -rf $(BUILD) report/build
