#pragma once
#include <cstddef>
#include <optional>
#include <vector>

namespace lz {

/// Fila circular de capacidade fixa: ao encher, sobrescreve o item mais antigo.
/// Não é thread-safe.
class RingBuffer {
public:
    /// @throws std::invalid_argument se `capacity` for zero.
    explicit RingBuffer(std::size_t capacity);

    void push(int value);
    [[nodiscard]] std::optional<int> pop();
    [[nodiscard]] std::size_t size() const noexcept { return size_; }
    [[nodiscard]] std::size_t capacity() const noexcept { return data_.size(); }

private:
    std::vector<int> data_;
    std::size_t head_ = 0;  // item mais antigo
    std::size_t size_ = 0;
};

}  // namespace lz
