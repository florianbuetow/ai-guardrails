#include "application/session.hpp"
#include "domain/run.hpp"

#include <gtest/gtest.h>

namespace {

using playground::application::Session;
using playground::domain::sample_count;

TEST(Session, ScoresEachSampleOnceAndDetectsCompletion) {
    Session session{0};
    EXPECT_FALSE(session.collect(sample_count));
    for (std::size_t sample = 0; sample < sample_count; ++sample) {
        EXPECT_FALSE(session.complete());
        EXPECT_TRUE(session.collect(sample));
        EXPECT_FALSE(session.collect(sample));
    }
    EXPECT_TRUE(session.complete());
    EXPECT_EQ(session.score(), sample_count);
    EXPECT_EQ(session.best(), sample_count);
}

TEST(Session, PauseBlocksCollectionAndRestartKeepsBest) {
    Session session{2};
    EXPECT_TRUE(session.collect(0));
    session.toggle_pause();
    EXPECT_FALSE(session.collect(1));
    session.reset();
    EXPECT_FALSE(session.paused());
    EXPECT_EQ(session.score(), 0U);
    EXPECT_EQ(session.best(), 2U);
    EXPECT_TRUE(session.collect(0));
}

} // namespace
