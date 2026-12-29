# Development

Start with `just init`. Use `just doctor` for diagnosis and `just ci` before handoff. Run the full suite on each target host after changing the engine pin. Never suppress validation failures.

Keep runtime C++ in Source/CubeRuntime and editor-only asset creation in scripts/create_level.py. Manage UObject lifetimes through reflection. Keep tick work small and independent of frame rate. Extend CubeRuntime automation tests and the expected report set together. Keep smoke logic out of Shipping.

Edit Content/Maps/Cube in Unreal Editor. Keep native assets, external actors and Content/Cube.version in Git. Never overwrite authored assets during initialization or include caches in commits. When changing the starter scene, update both its one-time generator and its gameplay assertions.
