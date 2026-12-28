# Godot C++ desktop starter

Generate a playable 3D collection game with a C++23 GDExtension, an editable Godot 4.8 scene and Forward+ rendering. The C++ domain and session logic run independently of the engine.

```sh
just create godot-cpp-3dgame-base my-game
cd my-game
just init
just run
just ci
```

See the [generated guide](template/README.md.template) for tools, controls, packaging and test requirements. The template pins the editor, export archive, bindings and GoogleTest with SHA-256. Initial downloads include the full 1.35 GB export archive. Use the same host OS as the intended export.

| Target | Native toolchain | Output |
| --- | --- | --- |
| macOS | Apple Clang and Xcode command line tools | Ad-hoc signed Universal 2 app |
| Linux x86-64 | Clang, LLVM, binutils | ELF executable, extension and pack |
| Windows x64 | MSVC, Windows SDK and Git Bash | Executable, console wrapper, DLL and pack |

Run `just test-godot-cpp-contracts` in the guardrails repository for a fast render and harness check. Run `just test-godot-cpp-3dgame-base` for clean generation, build, CI and violations. The desktop workflow runs full CI on Linux with software Vulkan and native headless gameplay and packaged game checks on Windows and macOS. Run `just test-render` on a Forward+ capable machine for native GPU verification.

In Godot 4.8 on Apple Silicon, first-time discovery of a GDExtension during headless import can crash at editor shutdown. The generated import command seeds a missing extension registry before launching Godot. It leaves existing registries alone. Run `just init` before opening the project.
