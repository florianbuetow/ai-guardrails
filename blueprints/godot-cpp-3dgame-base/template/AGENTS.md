# Development

- Use Just from the repository root. Start with `just init`. Run `just ci` before handoff. Fix failures at their source. Never suppress analysis or silently substitute missing values.
- Keep gameplay in src/domain and use cases in src/application. Application depends only on domain. Keep Godot classes, node lifetime, scene-tree interactions and entry-point registration in src/godot. Use the main thread for the live scene tree. Keep exceptions from crossing the extension ABI.
- Add new Godot classes to config/profile.json when needed. Reconfigure both builds after changing bindings. The editor uses template_debug. Exported release games use template_release.
- Keep scene, shader, UID and import metadata in Git. Ignore game/.godot, binaries and export credentials. Use res:// for shipped resources and user:// for writes.
- Add behavioral GoogleTests for pure C++ changes. Update the integration and pixel assertions when deliberately changing scene behavior. Test modes must never overwrite player data.
