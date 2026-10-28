// Kata: Filesystem Operations - Compact version
// Concepts: std::filesystem, file I/O, directory operations

#include <iostream>
#include <fstream>
#include <filesystem>
#include <vector>

namespace fs = std::filesystem;

int main() {
    // File operations
    fs::path test_file = "test.txt";
    
    // Write file
    std::ofstream out(test_file);
    out << "Hello, Filesystem!";
    out.close();
    
    // Read file
    std::ifstream in(test_file);
    std::string content((std::istreambuf_iterator<char>(in)), 
                        std::istreambuf_iterator<char>());
    in.close();
    
    std::cout << "Content: " << content << "\n";
    std::cout << "File size: " << fs::file_size(test_file) << " bytes\n";
    std::cout << "Exists: " << (fs::exists(test_file) ? "yes" : "no") << "\n";
    
    // Directory operations
    fs::path test_dir = "test_dir";
    fs::create_directories(test_dir / "subdir");
    
    // List files
    std::cout << "Files in directory:\n";
    for (const auto& entry : fs::directory_iterator(test_dir)) {
        std::cout << "  " << entry.path().filename() 
                  << (entry.is_directory() ? " [DIR]" : "") << "\n";
    }
    
    // Cleanup
    fs::remove_all(test_dir);
    fs::remove(test_file);
    
    return 0;
}