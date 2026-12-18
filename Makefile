# Build ready-to-copy /ventoy directories, one per stick.
# Needs: grub-mkfont (grub-common) or grub2-mkfont (grub2-tools).
# Usage: make            -> all four sticks in build/
#        make server     -> only build/server/ventoy
#        make check      -> consistency of manifest, configs, themes, README
#        make clean

STICKS   := desktop server rescue exotic
FONT_TTF := fonts/JetBrainsMono-Regular.ttf
SIZES    := 16 26
GRUB_MKFONT ?= $(or $(shell command -v grub-mkfont),$(shell command -v grub2-mkfont),grub-mkfont)

desktop_ICONS := 56
rescue_ICONS  := 56
exotic_ICONS  := 56
server_ICONS  := 36

.PHONY: all check clean $(STICKS)
all: $(STICKS)

build/fonts/jbm-%.pf2: $(FONT_TTF)
	@mkdir -p $(@D)
	$(GRUB_MKFONT) -s $* -o $@ $< 2>/dev/null

$(STICKS): %: $(foreach s,$(SIZES),build/fonts/jbm-$(s).pf2)
	rm -rf build/$*
	mkdir -p build/$*/ventoy/theme/$*/icons build/$*/ventoy/theme/fonts
	cp sticks/$*/ventoy.json build/$*/ventoy/
	cp themes/$*/* build/$*/ventoy/theme/$*/
	cp icons/$($*_ICONS)/*.png build/$*/ventoy/theme/$*/icons/
	cp build/fonts/*.pf2 build/$*/ventoy/theme/fonts/
	@echo "-> build/$*/ventoy: copy this directory to the root of the Ventoy partition"

check:
	scripts/check.sh

clean:
	rm -rf build
