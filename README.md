# portaudio

`portaudio` is a Ruby FFI binding for PortAudio V19.

It provides:

- Low-level C API mapping under `PortAudio::C`
- Low-level host API extension mappings under `PortAudio::C::HostAPI`
- High-level Ruby wrappers for devices, host APIs, callback streams, and blocking streams
- Error mapping from PortAudio error codes to Ruby exceptions

## Requirements

- Ruby `>= 3.1`
- `ffi >= 1.15`
- PortAudio shared library available on the system

### Install PortAudio runtime/development files

- macOS: `brew install portaudio`
- Ubuntu/Debian: `sudo apt-get install -y libportaudio2 portaudio19-dev`
- Windows (RubyInstaller2 UCRT): `ridk exec pacman -S mingw-w64-ucrt-x86_64-portaudio`
- Windows (RubyInstaller2 MINGW): `ridk exec pacman -S mingw-w64-x86_64-portaudio`
- Windows DLL lookup: make `libportaudio.dll`, `libportaudio-2.dll`, or `portaudio.dll` available on `PATH`, or set `PORTAUDIO_LIBRARY_PATH` to the DLL path

## Installation

```bash
bundle add portaudio
```

or:

```bash
gem install portaudio
```

## Optional library path override

If PortAudio is installed in a custom location, set:

```ruby
PortAudio::Configuration.library_path = "/custom/path/libportaudio.so"
```

Set this before the first PortAudio API call.

## Basic usage

### Initialize and terminate safely

```ruby
PortAudio.with_portaudio do
  puts "Initialized"
end
```

### List devices

```ruby
PortAudio.with_portaudio do
  PortAudio::Device.all.each do |device|
    puts "#{device.index}: #{device.name} in=#{device.max_input_channels} out=#{device.max_output_channels}"
  end
end
```

### Blocking output stream

```ruby
PortAudio.with_portaudio do
  output = PortAudio::Device.default_output

  stream = PortAudio::BlockingStream.new(
    output: { device: output.index, channels: 1, format: :float32 },
    sample_rate: output.default_sample_rate,
    frames_per_buffer: 256
  )

  stream.start
  samples = Array.new(256, 0.0)
  100.times { stream.write(samples) }
  stream.stop
  stream.close
end
```

### Callback stream

```ruby
PortAudio.with_portaudio do
  output = PortAudio::Device.default_output

  stream = PortAudio::Stream.new(
    output: { device: output.index, channels: 1, format: :float32 },
    sample_rate: output.default_sample_rate,
    frames_per_buffer: 128
  ) do |_in_ptr, out_ptr, frame_count, _time_info, _status, _user_data|
    out_ptr.put_array_of_float(0, Array.new(frame_count, 0.0))
    :paContinue
  end

  stream.start
  PortAudio::C::Functions.Pa_Sleep(200)
  stream.stop
  stream.close
end
```

## Error handling

All negative `PaError` codes are mapped to exceptions:

- `PortAudio::InvalidDeviceError`
- `PortAudio::FormatNotSupportedError`
- `PortAudio::HostApiError`
- `PortAudio::StreamError` subclasses

Use `PortAudio.check_error!(code)` if you call low-level APIs directly.

## Host API extensions

Platform-specific low-level extension modules are available under `PortAudio::C::HostAPI`:

- `ALSA`
- `ASIO`
- `CoreAudio`
- `DirectSound`
- `JACK`
- `PulseAudio`
- `WASAPI`
- `WDMKS`
- `WaveFormat`
- `WMME`

If the loaded PortAudio library does not provide a specific extension entry point, calling it raises `PortAudio::UnsupportedFunctionError`.

## Development

```bash
bundle install
bundle exec rspec
bundle exec rake
```

Integration specs are opt-in:

```bash
PORTAUDIO_RUN_INTEGRATION=1 bundle exec rspec spec/integration
```

## License

MIT
