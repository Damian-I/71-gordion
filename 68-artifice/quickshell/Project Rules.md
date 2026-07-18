# Quickshell Configuration

## Goals

This configuration aims to be:

- Clean, modular, and well-structured
- Built around `qmldir`-based QML modules rather than ad-hoc or relative path imports
- Performance-conscious (fast startup, low memory usage, minimal unnecessary processes)
- Easy to extend, refactor, and maintain over time
- Clearly separated in terms of UI, logic, and system integration

## Design Principles

- QML and JavaScript are the default tools for UI and orchestration
- Each module should have a single responsibility and a clearly defined public API
- Internal implementation details should remain private unless explicitly exported via `qmldir`
- Refactoring or reorganizing files should not require widespread import changes

## Scripting and Performance

Functionality that cannot be implemented efficiently or cleanly in QML/JS—such as
performance-sensitive computation, long-running tasks, or continuous system interaction—
should be implemented in Rust.

Rust-based helpers should be:
- lightweight binaries
- long-lived where appropriate, rather than frequently spawned
- accessed through explicit and minimal IPC boundaries

## Scope

All existing functionality from the reference configuration will be migrated into this
structure. Where better designs or implementations are possible, improvements should be
applied. Additional features may be added incrementally as the configuration evolves.

## Architecture Guidelines

### General
- Use `qmldir`-based imports exclusively
- Do not use relative imports across module boundaries
- Each module must have a single, well-defined responsibility
- Public and private QML types must be explicitly defined via `qmldir`

### QML / JavaScript
- QML and JS are the default implementation tools
- JavaScript should be limited to lightweight logic and helpers
- Avoid polling-based designs (e.g. excessive `Timer` usage or sleep loops)
- UI components must not spawn external processes

### Services
- All non-visual logic belongs in `services/`
- Services may expose properties and signals
- UI components may depend on services; services must not depend on UI components

### Rust
- Rust is used only when QML/JS is insufficient
- Valid use cases include:
  - performance-sensitive workloads
  - long-running or stateful tasks
  - system-level or low-level integration
- Prefer a single well-justified, long-lived helper over many short-lived processes
- IPC should be simple, explicit, and predictable (e.g. JSON over stdin/stdout or sockets)
- To rebuild the rust binary, run `qs-tools-rebuild`

### Background Processes
- Avoid unnecessary background daemons
- Zero daemons is ideal
- One well-justified daemon is acceptable
- Multiple daemons require strong justification

### Theming Guidelines
- All visual styling, colors, and theme-related logic must be centralized in the `theme/` module.
- `theme_colors.json` defines the canonical color palette and semantic color roles (e.g., primary, accent, background, text, error).
- `Theme.qml` exposes theme properties (colors, fonts, spacing, etc.) for use by all QML components.
- UI components must not define their own colors or styling outside of `Theme.qml`; they should consume values exclusively from the centralized theme.

### Commenting Guidelines
- Comments should only exist when they provide information the code itself cannot clearly express
- Avoid redundant comments that restate what the code already does
- Code should be self-explanatory through clear naming, structure, and modular design
- If a comment is required to explain what the code does, the code should be refactored for clarity
- Valid uses for comments include:
  - explaining design intent or architectural reasoning
  - documenting constraints, assumptions, or invariants
  - clarifying non-obvious behavior or edge cases
  - providing external context not visible in the code
- Comments should explain why, not repeat what the code already communicates

# Finishing up
- You should run `pkill quickshell && nohup quickshell >/dev/null 2>&1 &` to restart quickshell for the user to see the changes
- Future improvements, ideas, and deferred work should be tracked in `/home/zemmy/Projects/71-gordion/TODO.md`