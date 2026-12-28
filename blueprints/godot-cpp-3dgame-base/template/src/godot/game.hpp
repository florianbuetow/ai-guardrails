#pragma once

#include "application/session.hpp"
#include "domain/run.hpp"

#include <godot_cpp/classes/input_event.hpp>
#include <godot_cpp/classes/node3d.hpp>
#include <godot_cpp/variant/vector3.hpp>

#include <array>
#include <cstddef>
#include <cstdint>

namespace godot {
class Camera3D;
class CharacterBody3D;
class Label;
} // namespace godot

namespace playground::adapter {

class Playground : public godot::Node3D {
    GDCLASS(Playground, godot::Node3D)

  public:
    void _ready() override;
    void _physics_process(double delta) override;
    void _process(double delta) override;
    void _input(const godot::Ref<godot::InputEvent> &event) override;

  protected:
    static void _bind_methods() {}

  private:
    enum class Mode : std::uint8_t { Play, Smoke, Render };

    void build_arena();
    void restart();
    void update_hud();
    void simulate(double delta, const godot::Vector3 &direction, bool jump);
    void smoke_step(double delta);
    void verify_frame();
    void finish_test(bool success, const char *description);
    void fail(const char *description);
    bool load_best();
    bool save_best() const;

    application::Session session_{0};
    std::array<godot::Node3D *, domain::sample_count> samples_{};
    godot::CharacterBody3D *player_ = nullptr;
    godot::Camera3D *camera_ = nullptr;
    godot::Label *score_ = nullptr;
    godot::Label *message_ = nullptr;
    Mode mode_ = Mode::Play;
    std::size_t tick_ = 0;
    bool jump_requested_ = false;
    bool smoke_airborne_ = false;
    bool stopped_ = false;
};

} // namespace playground::adapter
