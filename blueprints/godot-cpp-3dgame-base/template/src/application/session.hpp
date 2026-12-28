#pragma once

#include "domain/run.hpp"

#include <algorithm>
#include <cstddef>

namespace playground::application {

class Session {
  public:
    explicit Session(std::size_t best) : best_(best) {}

    bool collect(std::size_t sample) {
        if (paused_ || !run_.collect(sample)) {
            return false;
        }
        best_ = std::max(best_, run_.score());
        return true;
    }

    void reset() {
        run_ = {};
        paused_ = false;
    }

    void toggle_pause() { paused_ = !paused_; }
    [[nodiscard]] bool paused() const { return paused_; }
    [[nodiscard]] bool complete() const { return run_.complete(); }
    [[nodiscard]] std::size_t score() const { return run_.score(); }
    [[nodiscard]] std::size_t best() const { return best_; }

  private:
    domain::Run run_;
    std::size_t best_;
    bool paused_ = false;
};

} // namespace playground::application
