#include "godot/game.hpp"

#include <godot_cpp/classes/box_mesh.hpp>
#include <godot_cpp/classes/box_shape3d.hpp>
#include <godot_cpp/classes/camera3d.hpp>
#include <godot_cpp/classes/character_body3d.hpp>
#include <godot_cpp/classes/collision_shape3d.hpp>
#include <godot_cpp/classes/file_access.hpp>
#include <godot_cpp/classes/image.hpp>
#include <godot_cpp/classes/input.hpp>
#include <godot_cpp/classes/input_event_key.hpp>
#include <godot_cpp/classes/input_event_mouse_motion.hpp>
#include <godot_cpp/classes/label.hpp>
#include <godot_cpp/classes/mesh_instance3d.hpp>
#include <godot_cpp/classes/os.hpp>
#include <godot_cpp/classes/rendering_server.hpp>
#include <godot_cpp/classes/scene_tree.hpp>
#include <godot_cpp/classes/sphere_mesh.hpp>
#include <godot_cpp/classes/standard_material3d.hpp>
#include <godot_cpp/classes/static_body3d.hpp>
#include <godot_cpp/classes/viewport.hpp>
#include <godot_cpp/classes/viewport_texture.hpp>
#include <godot_cpp/core/memory.hpp>
#include <godot_cpp/variant/color.hpp>
#include <godot_cpp/variant/utility_functions.hpp>

#include <algorithm>
#include <array>
#include <cstdint>

namespace playground::adapter {
namespace {

using namespace godot;

constexpr float walk_speed = 6.0F;
constexpr float gravity = 22.0F;
constexpr float jump_speed = 7.3F;
constexpr Vector3 spawn{0, 1.3F, 10};
constexpr char save_path[] = "user://best-score.dat";
constexpr std::array<Vector3, domain::sample_count> sample_positions{
    Vector3{0, 1.1F, 5},   Vector3{-10, 1.1F, 0},   Vector3{11, 1.1F, 2},
    Vector3{0, 2.35F, -5}, Vector3{-11, 1.1F, -12}, Vector3{12, 1.1F, -13},
};

Ref<StandardMaterial3D> material(const Color &color, bool emissive) {
    Ref<StandardMaterial3D> result;
    result.instantiate();
    result->set_albedo(color);
    result->set_roughness(0.55F);
    result->set_feature(BaseMaterial3D::FEATURE_EMISSION, emissive);
    if (emissive) {
        result->set_emission(color);
        result->set_emission_energy_multiplier(1.3F);
    }
    return result;
}

void add_box(Node3D &parent, const Vector3 &position, const Ref<StandardMaterial3D> &surface,
             const Vector3 &size, bool solid) {
    Node3D *mount = &parent;
    if (solid) {
        auto *body = memnew(StaticBody3D);
        parent.add_child(body);
        body->set_position(position);
        auto *collision = memnew(CollisionShape3D);
        Ref<BoxShape3D> shape;
        shape.instantiate();
        shape->set_size(size);
        collision->set_shape(shape);
        body->add_child(collision);
        mount = body;
    }

    auto *instance = memnew(MeshInstance3D);
    mount->add_child(instance);
    if (!solid) {
        instance->set_position(position);
    }
    Ref<BoxMesh> mesh;
    mesh.instantiate();
    mesh->set_size(size);
    mesh->set_material(surface);
    instance->set_mesh(mesh);
}

void add_core(Node3D &parent, const Ref<StandardMaterial3D> &surface) {
    auto *core = memnew(MeshInstance3D);
    Ref<SphereMesh> mesh;
    mesh.instantiate();
    mesh->set_radius(0.25F);
    mesh->set_height(0.5F);
    mesh->set_radial_segments(8);
    mesh->set_rings(4);
    mesh->set_material(surface);
    core->set_mesh(mesh);
    parent.add_child(core);
}

} // namespace

void Playground::_ready() {
    for (const String &argument : OS::get_singleton()->get_cmdline_user_args()) {
        if (argument == "--smoke-test") {
            mode_ = Mode::Smoke;
        } else if (argument == "--render-test") {
            mode_ = Mode::Render;
        }
    }

    player_ = get_node<CharacterBody3D>("Player");
    camera_ = get_node<Camera3D>("Player/Camera");
    score_ = get_node<Label>("HUD/Score");
    message_ = get_node<Label>("HUD/Message");
    if (player_ == nullptr || camera_ == nullptr || score_ == nullptr || message_ == nullptr) {
        fail("The main scene is missing a required player or HUD node.");
        return;
    }
    if (mode_ == Mode::Play && !load_best()) {
        fail("Could not read the high score in user://best-score.dat.");
        return;
    }

    build_arena();
    restart();
    if (mode_ == Mode::Play) {
        Input::get_singleton()->set_mouse_mode(Input::MOUSE_MODE_CAPTURED);
    }
}

void Playground::build_arena() {
    const auto basalt = material(Color(0.095F, 0.21F, 0.27F), false);
    const auto slate = material(Color(0.27F, 0.43F, 0.51F), false);
    const auto teal = material(Color(0.10F, 0.78F, 0.74F), true);
    const auto amber = material(Color(1.0F, 0.58F, 0.21F), true);

    for (const float side : {-1.0F, 1.0F}) {
        add_box(*this, {side * 21, 0.7F, 0}, basalt, {0.6F, 1.4F, 43}, true);
        add_box(*this, {side * 21, 1.43F, 0}, teal, {0.13F, 0.06F, 42}, false);
        add_box(*this, {0, 0.7F, side * 21}, basalt, {43, 1.4F, 0.6F}, true);
        add_box(*this, {0, 1.43F, side * 21}, teal, {42, 0.06F, 0.13F}, false);
        add_box(*this, {side * 2.2F, 0.03F, 2}, teal, {0.09F, 0.06F, 24}, false);
        for (const float station : {-14.0F, -7.0F, 0.0F, 7.0F}) {
            const float height = 4.0F + (station + 14.0F) * 0.07F;
            add_box(*this, {side * 15, height * 0.5F, station}, basalt, {1.8F, height, 2.0F}, true);
            add_box(*this, {side * 15, height + 0.15F, station}, slate, {2.1F, 0.3F, 2.3F}, false);
            add_box(*this, {side * 14.07F, height * 0.57F, station}, teal,
                    {0.07F, height * 0.63F, 0.27F}, false);
        }

        add_box(*this, {side * 4.4F, 3.5F, -14}, basalt, {1.5F, 7, 2}, true);
        add_box(*this, {side * 3.61F, 3.5F, -14}, amber, {0.08F, 5.3F, 0.22F}, false);
        add_box(*this, {side * 7.5F, 0.4F, -3}, slate, {2.5F, 0.8F, 3.7F}, true);
        add_box(*this, {side * 7.5F, 0.82F, -3}, teal, {0.10F, 0.04F, 3.1F}, false);
    }
    add_box(*this, {0, 7.1F, -14}, slate, {10.5F, 1.1F, 2.2F}, true);
    add_box(*this, {0, 6.76F, -12.87F}, teal, {8.3F, 0.16F, 0.06F}, false);
    add_box(*this, {0, 0.42F, -5}, basalt, {3.8F, 0.84F, 3.8F}, true);
    add_box(*this, {0, 0.85F, -5}, slate, {3.5F, 0.03F, 3.5F}, false);

    for (std::size_t sample = 0; sample < samples_.size(); ++sample) {
        const Vector3 position = sample_positions.at(sample);
        auto *marker = memnew(Node3D);
        add_child(marker);
        marker->set_position(position);
        add_core(*marker, amber);
        add_box(*marker, {0, 0, 0}, amber, {0.83F, 0.05F, 0.05F}, false);
        add_box(*marker, {0, 0, 0}, amber, {0.05F, 0.05F, 0.83F}, false);
        add_box(*this, {position.x, position.y - 0.88F, position.z}, teal, {1.15F, 0.05F, 1.15F},
                false);
        samples_.at(sample) = marker;
    }
}

void Playground::restart() {
    session_.reset();
    player_->set_position(spawn);
    player_->set_rotation(Vector3{});
    player_->set_velocity(Vector3{});
    camera_->set_rotation(Vector3{});
    jump_requested_ = false;
    for (auto *sample : samples_) {
        sample->show();
    }
    update_hud();
}

void Playground::update_hud() {
    score_->set_text(String("SAMPLES  ") +
                     String::num_int64(static_cast<std::int64_t>(session_.score())) + " / " +
                     String::num_int64(static_cast<std::int64_t>(domain::sample_count)) +
                     "     BEST  " + String::num_int64(static_cast<std::int64_t>(session_.best())));
    if (session_.paused()) {
        message_->set_text("Paused  /  Esc to resume");
    } else if (session_.complete()) {
        message_->set_text("All samples recovered  /  R to start another run");
    } else {
        message_->set_text("");
    }
}

void Playground::_input(const Ref<InputEvent> &event) {
    if (stopped_ || mode_ != Mode::Play) {
        return;
    }
    const Ref<InputEventKey> key = event;
    if (key.is_valid() && key->is_pressed() && !key->is_echo()) {
        switch (key->get_physical_keycode()) {
        case KEY_ESCAPE:
            session_.toggle_pause();
            jump_requested_ = false;
            Input::get_singleton()->set_mouse_mode(session_.paused() ? Input::MOUSE_MODE_VISIBLE
                                                                     : Input::MOUSE_MODE_CAPTURED);
            update_hud();
            break;
        case KEY_R:
            restart();
            Input::get_singleton()->set_mouse_mode(Input::MOUSE_MODE_CAPTURED);
            break;
        case KEY_SPACE:
            jump_requested_ = !session_.paused();
            break;
        default:
            break;
        }
    }
    const Ref<InputEventMouseMotion> motion = event;
    if (motion.is_valid() && !session_.paused()) {
        constexpr float sensitivity = 0.0026F;
        const Vector2 relative = motion->get_relative();
        player_->rotate_y(-relative.x * sensitivity);
        Vector3 pitch = camera_->get_rotation();
        pitch.x = std::clamp(pitch.x - relative.y * sensitivity, -1.42F, 1.42F);
        camera_->set_rotation(pitch);
    }
}

void Playground::_physics_process(double delta) {
    if (stopped_ || session_.paused()) {
        return;
    }
    if (mode_ == Mode::Smoke) {
        smoke_step(delta);
        return;
    }
    if (mode_ != Mode::Play) {
        return;
    }

    const auto *input = Input::get_singleton();
    const float sideways = static_cast<float>(input->is_physical_key_pressed(KEY_D)) -
                           static_cast<float>(input->is_physical_key_pressed(KEY_A));
    const float forward = static_cast<float>(input->is_physical_key_pressed(KEY_S)) -
                          static_cast<float>(input->is_physical_key_pressed(KEY_W));
    const Vector3 direction =
        player_->get_transform().basis.xform(Vector3(sideways, 0, forward).normalized());
    simulate(delta, direction, jump_requested_);
    jump_requested_ = false;
}

void Playground::simulate(double delta, const Vector3 &direction, bool jump) {
    Vector3 velocity = player_->get_velocity();
    velocity.x = direction.x * walk_speed;
    velocity.z = direction.z * walk_speed;
    if (player_->is_on_floor()) {
        velocity.y = jump ? jump_speed : 0;
    } else {
        velocity.y -= gravity * static_cast<float>(delta);
    }
    player_->set_velocity(velocity);
    player_->move_and_slide();
    if (player_->get_position().y < -5.0F) {
        restart();
        return;
    }

    for (std::size_t index = 0; index < samples_.size(); ++index) {
        auto *sample = samples_.at(index);
        if (!sample->is_visible() ||
            player_->get_position().distance_squared_to(sample->get_position()) >= 0.84F) {
            continue;
        }
        const auto old_best = session_.best();
        if (session_.collect(index)) {
            sample->hide();
            update_hud();
            if (mode_ == Mode::Play && session_.best() > old_best && !save_best()) {
                fail("Could not write the high score in user://best-score.dat.");
                return;
            }
        }
    }
}

void Playground::_process(double delta) {
    if (stopped_ || session_.paused()) {
        return;
    }
    if (mode_ == Mode::Render && ++tick_ == 12) {
        verify_frame();
        return;
    }
    for (auto *sample : samples_) {
        sample->rotate_y(static_cast<float>(delta) * 1.35F);
    }
}

void Playground::smoke_step(double delta) {
    ++tick_;
    if (tick_ == 40 && !player_->is_on_floor()) {
        finish_test(false, "CharacterBody3D did not land on the arena floor.");
        return;
    }

    const Vector3 direction = tick_ > 85 ? Vector3(0, 0, -1) : Vector3{};
    simulate(delta, direction, tick_ == 41);
    if (tick_ > 41 && player_->get_position().y > 1.5F) {
        smoke_airborne_ = true;
    }
    if (tick_ == 180) {
        const bool passed = smoke_airborne_ && player_->is_on_floor() &&
                            player_->get_position().z < 4.9F && session_.score() == 1 &&
                            !samples_.front()->is_visible();
        finish_test(passed, "Physics movement, jumping or sample collection failed.");
    }
}

void Playground::verify_frame() {
    if (RenderingServer::get_singleton()->get_current_rendering_method() != "forward_plus") {
        finish_test(false, "Forward+ is required for the render test.");
        return;
    }

    const Ref<Image> image = get_viewport()->get_texture()->get_image();
    if (image.is_null() || image->is_empty()) {
        finish_test(false, "The viewport returned an empty image.");
        return;
    }

    std::size_t cool_pixels = 0;
    std::size_t bright_pixels = 0;
    Color darkest{1, 1, 1};
    Color brightest{0, 0, 0};
    for (int row = 10; row < 38; ++row) {
        for (int column = 2; column < 62; ++column) {
            const Color pixel =
                image->get_pixel(column * image->get_width() / 64, row * image->get_height() / 48);
            if (pixel.b > pixel.r + 0.07F) {
                ++cool_pixels;
            }
            if (pixel.g > 0.5F && pixel.r < pixel.g * 0.74F) {
                ++bright_pixels;
            }
            if (pixel.get_luminance() < darkest.get_luminance()) {
                darkest = pixel;
            }
            if (pixel.get_luminance() > brightest.get_luminance()) {
                brightest = pixel;
            }
        }
    }
    finish_test(cool_pixels > 100 && bright_pixels > 2 &&
                    brightest.get_luminance() - darkest.get_luminance() > 0.30F,
                "The viewport is missing the arena's contrasting surfaces and lights.");
}

void Playground::finish_test(bool success, const char *description) {
    if (!success) {
        fail(description);
        return;
    }
    stopped_ = true;
    UtilityFunctions::print(mode_ == Mode::Smoke ? "GODOT_SMOKE_OK" : "GODOT_RENDER_OK");
    get_tree()->quit(0);
}

void Playground::fail(const char *description) {
    stopped_ = true;
    UtilityFunctions::push_error(description);
    get_tree()->quit(1);
}

bool Playground::load_best() {
    if (!FileAccess::file_exists(save_path)) {
        return true;
    }
    const Ref<FileAccess> file = FileAccess::open(save_path, FileAccess::READ);
    if (file.is_null() || file->get_length() != 1) {
        return false;
    }
    const auto best = file->get_8();
    if (file->get_error() != OK || best > domain::sample_count) {
        return false;
    }
    session_ = application::Session{best};
    return true;
}

bool Playground::save_best() const {
    const Ref<FileAccess> file = FileAccess::open(save_path, FileAccess::WRITE);
    if (file.is_null()) {
        return false;
    }
    if (!file->store_8(static_cast<std::uint8_t>(session_.best()))) {
        return false;
    }
    file->flush();
    return file->get_error() == OK;
}

} // namespace playground::adapter
