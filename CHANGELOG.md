# Changelog

## [0.1.0] - 2026-03-05

### Added

- Full low-level PortAudio V19 API mapping (`PortAudio::C::Functions`) with lazy FFI binding
- PortAudio structs, enums, constants, and OS-specific host API extension modules
- Error hierarchy and PortAudio error-code to exception mapping
- Lifecycle management (`PortAudio.init`, `.terminate`, `.with_portaudio`)
- High-level wrappers: `Device`, `HostAPI`, `Stream`, `BlockingStream`, `Buffer`
- Stream parameter builder with sample-format helpers
- Unit and integration spec scaffolding
- Usage examples and multi-OS CI workflow
