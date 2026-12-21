#include <charconv>
#include <cstdlib>
#include <iostream>
#include <string_view>

#include "lz/ring_buffer.hpp"

int main(int argc, char** argv) {
    std::size_t capacity = 4;
    if (argc > 1) {
        const std::string_view arg = argv[1];
        const auto [end, error] = std::from_chars(arg.data(), arg.data() + arg.size(), capacity);
        if (error != std::errc{} || end != arg.data() + arg.size() || capacity == 0 || capacity > 1024) {
            std::cerr << "uso: lzapp [capacidade entre 1 e 1024]\n";
            return EXIT_FAILURE;
        }
    }
    lz::RingBuffer buffer(capacity);
    for (int i = 0; i < 10; ++i) buffer.push(i);
    while (const auto value = buffer.pop()) std::cout << *value << ' ';
    std::cout << '\n';
}
