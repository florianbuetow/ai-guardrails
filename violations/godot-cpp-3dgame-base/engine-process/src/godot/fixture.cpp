#include <godot_cpp/classes/os.hpp>

namespace playground {

void launch() {
    godot::OS::get_singleton()->create_process("example", {});
}

} // namespace playground
