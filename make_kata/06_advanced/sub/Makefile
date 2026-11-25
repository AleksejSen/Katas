# Sub-make for kata 06. Called with $(MAKE) -C sub from ../Makefile.
# It only prints what it received from the parent make.
.PHONY: show
show:
	@echo "  [sub] MAKELEVEL      = $(MAKELEVEL)   (0 = top-level make)"
	@echo "  [sub] EXPORTED       = '$(EXPORTED)'"
	@echo "  [sub] NOT_EXPORTED   = '$(NOT_EXPORTED)'"
	@echo "  [sub] FROM_CLI       = '$(FROM_CLI)'   (command-line vars are always passed on)"
	@echo "  [sub] MAKEFLAGS      = '$(MAKEFLAGS)'"
