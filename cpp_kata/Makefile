BUILD_DIR := katas/build

# Configure (once) and build all katas
build:
	cmake -S katas -B $(BUILD_DIR)
	cmake --build $(BUILD_DIR) -j

# Build and run a specific kata (usage: make run NAME=kata_arg_parsing)
run:
	@if [ -z "$(NAME)" ]; then \
		echo "Usage: make run NAME=kata_name"; \
		$(MAKE) --no-print-directory list; \
		exit 1; \
	fi
	@cmake -S katas -B $(BUILD_DIR) > /dev/null
	@cmake --build $(BUILD_DIR) --target $(NAME)
	@./$(BUILD_DIR)/$(NAME)

# List all available katas
list:
	@echo "Available katas:"
	@ls katas/kata_*.cpp | xargs -n1 basename | sed 's/\.cpp$$//; s/^/  /'

# Clean katas
clean:
	rm -rf $(BUILD_DIR)

.PHONY: build run list clean
