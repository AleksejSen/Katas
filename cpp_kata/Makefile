BUILD_DIR := katas/build
KATA := lab/kata

# ---- Kata lab -------------------------------------------------------------
# Usage: make <command> <id>, for example: make check 8  or  make check e8
#   make build 8   compile main.cpp of e8, show all errors
#   make run 8     compile and run main.cpp of e8
#   make run 0 broken.cpp   compile and run one file (e0 has no main.cpp)
LAB_CMDS := start task learn hint check solution reset path selftest

# The words after the command are IDs (and file names), not targets.
# Make them do nothing. "build" and "run" go to the lab only with an ID.
ifneq ($(filter $(firstword $(MAKECMDGOALS)),$(LAB_CMDS) build run),)
  IDS := $(wordlist 2,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS))
  ifneq ($(IDS),)
    $(eval $(IDS):;@:)
  endif
endif

$(LAB_CMDS):
	@$(KATA) $@ $(IDS)

# Show all lab exercises and their status
lab:
	@$(KATA) list

# ---- Demo programs --------------------------------------------------------

# Configure (once) and build all katas
# (with an ID: build the main.cpp of a lab exercise, for example: make build 8)
build:
ifneq ($(IDS),)
	@$(KATA) build $(IDS)
else
	cmake -S katas -B $(BUILD_DIR)
	cmake --build $(BUILD_DIR) -j
endif

# Build and run a specific kata (usage: make run NAME=kata_arg_parsing)
# (with an ID: build and run the main.cpp of a lab exercise: make run 8)
run:
ifneq ($(IDS),)
	@$(KATA) run $(IDS)
else
	@if [ -z "$(NAME)" ]; then \
		echo "Usage: make run NAME=kata_name"; \
		$(MAKE) --no-print-directory list; \
		exit 1; \
	fi
	@cmake -S katas -B $(BUILD_DIR) > /dev/null
	@cmake --build $(BUILD_DIR) --target $(NAME)
	@./$(BUILD_DIR)/$(NAME)
endif

# List all available katas
list:
	@echo "Available katas:"
	@ls katas/kata_*.cpp | xargs -n1 basename | sed 's/\.cpp$$//; s/^/  /'

# Clean katas
clean:
	rm -rf $(BUILD_DIR)

.PHONY: build run list clean lab $(LAB_CMDS)
