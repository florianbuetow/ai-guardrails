# Source checks

Run these recipes from the project root. They return a failure if a required tool is missing.

| Recipe | Enforcement |
| --- | --- |
| `just code-format` | clang-format checks the C++ files under Source with the local style. Use `clang-format -i -style=file:guardrails/.clang-format <file>` to apply it. |
| `just code-lint` | Unreal Build Tool generates a fresh compilation database for the editor target. Every game translation unit needs an entry. clang-tidy checks project sources and headers. On macOS, the temporary database classifies installed engine headers as SDK headers so Homebrew LLVM can analyze the project independently of Apple's compiler. |
| `just code-analysis` | Unreal Build Tool runs its Clang static analyzer on the list of project translation units. Analyzer findings fail the gate even when the build tool exits successfully. |
| `just code-architecture` | CubeRuntime must be a runtime module. Source files must stay in that module. The check rejects direct editor module references in the build rules and known editor includes. A separate game build checks whether dependencies resolve outside the editor. |
| `just code-semgrep` | Local rules identify direct raw allocation, diagnostic suppression, synchronous loads, literal asset references, selected world searches in Tick, empty tick methods and process launches. |
| `just code-security` | Gitleaks scans a fresh copy of the project sources, configuration, tooling and documentation, including untracked files. |
| `just code-spell` | codespell checks the same project files. |
| `just code-shell` | ShellCheck and shfmt check project shell scripts, including the shell check itself. |

The source rules catch specific code patterns. Review reflected property lifetimes, object ownership, indirect dependencies, calls through wrappers and whether each frame update is necessary. Validate the map, assets, controls and packaged behavior with the engine gates in `just ci`.
