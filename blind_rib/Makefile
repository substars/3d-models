# Build the blind rib STLs with the OpenSCAD command line.
#   make            all three sizes plus the coupler and test piece
#   make 832        one size (also: 630, 1190)
#   make MAG_T=2    pockets for 10 x 2 mm magnets (default 3)
#   make clean      delete the generated STLs

OPENSCAD ?= $(shell command -v openscad 2>/dev/null || echo /Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD)
MAG_T ?= 3
SCAD := blind_rib.scad
SCAD_FLAGS = -D mag_t=$(MAG_T)

STL_630  := $(addprefix rib_630/rib_630_,end_a.stl end_b.stl middle.stl)
STL_832  := $(addprefix rib_832/rib_832_,end_a.stl end_b.stl middle.stl)
STL_1190 := $(addprefix rib_1190/rib_1190_,end_a.stl end_b.stl middle.stl center.stl)
STL_COMMON := rib_coupler.stl rib_test.stl

.PHONY: all 630 832 1190 common clean

all: 630 832 1190 common
630: $(STL_630) common
832: $(STL_832) common
1190: $(STL_1190) common
common: $(STL_COMMON)

rib_630/rib_630_%.stl: $(SCAD)
	@mkdir -p $(@D)
	"$(OPENSCAD)" -o $@ -D 'part="$*"' -D size=630 $(SCAD_FLAGS) $<

rib_832/rib_832_%.stl: $(SCAD)
	@mkdir -p $(@D)
	"$(OPENSCAD)" -o $@ -D 'part="$*"' -D size=832 $(SCAD_FLAGS) $<

rib_1190/rib_1190_%.stl: $(SCAD)
	@mkdir -p $(@D)
	"$(OPENSCAD)" -o $@ -D 'part="$*"' -D size=1190 $(SCAD_FLAGS) $<

rib_coupler.stl: $(SCAD)
	"$(OPENSCAD)" -o $@ -D 'part="coupler"' $(SCAD_FLAGS) $<

rib_test.stl: $(SCAD)
	"$(OPENSCAD)" -o $@ -D 'part="test"' $(SCAD_FLAGS) $<

clean:
	rm -f $(STL_630) $(STL_832) $(STL_1190) $(STL_COMMON)
