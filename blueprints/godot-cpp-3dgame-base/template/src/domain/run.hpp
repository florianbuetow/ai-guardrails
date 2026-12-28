#pragma once

#include <bitset>
#include <cstddef>

namespace playground::domain {

inline constexpr std::size_t sample_count = 6;

class Run {
  public:
    bool collect(std::size_t sample) {
        if (sample >= sample_count || collected_.test(sample)) {
            return false;
        }
        collected_.set(sample);
        return true;
    }

    [[nodiscard]] std::size_t score() const { return collected_.count(); }
    [[nodiscard]] bool complete() const { return collected_.all(); }

  private:
    std::bitset<sample_count> collected_;
};

} // namespace playground::domain
