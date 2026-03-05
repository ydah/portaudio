# frozen_string_literal: true

require "portaudio"

RSpec.configure do |config|
  config.example_status_persistence_file_path = ".rspec_status"
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  config.before do
    allow(PortAudio::C::Functions).to receive(:Pa_GetErrorText) { |code| "PortAudio error #{code}" }
    allow(PortAudio::C::Functions).to receive(:Pa_GetLastHostErrorInfo).and_return(FFI::Pointer::NULL)
  end
end
