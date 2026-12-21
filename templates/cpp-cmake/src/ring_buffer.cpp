#include "lz/ring_buffer.hpp"

#include <stdexcept>

namespace lz {

RingBuffer::RingBuffer(std::size_t capacity) : data_(capacity) {
    if (capacity == 0) throw std::invalid_argument("RingBuffer: capacity must be > 0");
}

void RingBuffer::push(int value) {
    data_[(head_ + size_) % data_.size()] = value;
    if (size_ == data_.size()) {
        head_ = (head_ + 1) % data_.size();
    } else {
        ++size_;
    }
}

std::optional<int> RingBuffer::pop() {
    if (size_ == 0) return std::nullopt;
    const int value = data_[head_];
    head_ = (head_ + 1) % data_.size();
    --size_;
    return value;
}

}  // namespace lz
