// Kata: Argument Parsing with CLI11
// Concepts: Modern C++ argument parsing, type-safe options, automatic help generation
// Library: CLI11 - Header-only, cross-platform, feature-rich

#include <CLI/CLI.hpp>
#include <iostream>
#include <string>
#include <vector>

int main(int argc, char* argv[]) {
    std::cout << "=== Argument Parsing with CLI11 ===\n\n";

    // Structure to hold parsed arguments
    // CLI11 can parse directly into struct members
    struct Config {
        bool verbose = false;           // Flag option (true/false)
        std::string output_file;        // String option
        int count = 0;                  // Integer option
        std::vector<std::string> files; // Positional arguments (can be multiple)
    } config;

    // Create CLI11 application object
    // The description is shown in the auto-generated help message
    CLI::App app{"Demo program showing CLI11 argument parsing"};

    // Add options to the parser
    // add_flag: Creates a boolean flag. When -v or --verbose is present, verbose becomes true
    app.add_flag("-v,--verbose", config.verbose, "Enable verbose output");

    // add_option: Creates an option that takes a value
    // Both short (-o) and long (--output) forms are supported
    app.add_option("-o,--output", config.output_file, "Output file path");

    // add_option with type: CLI11 automatically converts string to int
    app.add_option("-c,--count", config.count, "Number of iterations");

    // Positional arguments: These don't use dashes and are parsed after options
    // The name "files" is used in help messages
    app.add_option("files", config.files, "Input files (positional)")
        ->expected(0, 10); // Allow 0 to 10 files (optional)

    // Parse command line arguments
    // CLI11 automatically handles:
    // - --help (prints help and exits)
    // - Type conversion and validation
    // - Required option checking
    // - Error messages
    try {
        app.parse(argc, argv);
    } catch (const CLI::ParseError& e) {
        // ParseError is thrown for:
        // - Unknown options
        // - Missing required arguments
        // - Invalid type conversions
        // CLI11 prints the error message automatically
        return app.exit(e);
    }

    // Display parsed results
    std::cout << "Parsed arguments:\n";
    std::cout << "  Verbose: " << (config.verbose ? "enabled" : "disabled") << "\n";
    std::cout << "  Output file: " << (config.output_file.empty() ? "(not set)" : config.output_file) << "\n";
    std::cout << "  Count: " << config.count << "\n";
    std::cout << "  Input files: ";
    if (config.files.empty()) {
        std::cout << "(none)";
    } else {
        for (const auto& file : config.files) {
            std::cout << file << " ";
        }
    }
    std::cout << "\n";

    // CLI11 key features:
    // 1. Type-safe parsing - automatic conversion to correct types
    // 2. Automatic help generation - just run with --help
    // 3. Cross-platform - works on Windows, Linux, macOS
    // 4. Rich features - subcommands, option groups, validators, etc.
    // 5. Header-only - easy to integrate into projects
    // 6. Modern C++ interface - clean, intuitive API

    return 0;
}