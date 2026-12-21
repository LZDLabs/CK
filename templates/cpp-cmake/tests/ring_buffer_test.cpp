#include "lz/ring_buffer.hpp"

#include <iostream>
#include <stdexcept>

// Sem dependência externa. `assert` não serve: some com -DNDEBUG (Release).
static int failures = 0;
#define CHECK(cond) \
    do { if (!(cond)) { ++failures; std::cerr << __FILE__ << ':' << __LINE__ << ": " #cond "\n"; } } while (false)

int main() {
    lz::RingBuffer buffer(3);
    CHECK(buffer.capacity() == 3);
    CHECK(!buffer.pop().has_value());

    for (int i = 1; i <= 5; ++i) buffer.push(i);  // 1 e 2 são sobrescritos
    CHECK(buffer.size() == 3);
    CHECK(buffer.pop() == 3);
    buffer.push(6);
    CHECK(buffer.pop() == 4);
    CHECK(buffer.pop() == 5);
    CHECK(buffer.pop() == 6);
    CHECK(buffer.size() == 0);

    bool threw = false;
    try { lz::RingBuffer invalid(0); } catch (const std::invalid_argument&) { threw = true; }
    CHECK(threw);
    return failures == 0 ? 0 : 1;
}
