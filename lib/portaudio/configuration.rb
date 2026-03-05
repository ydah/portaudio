# frozen_string_literal: true

module PortAudio
  module Configuration
    class << self
      attr_reader :library_path
      attr_accessor :strict_warnings

      def library_path=(value)
        @library_path = value
        return unless defined?(PortAudio::C)

        PortAudio::C.reset_library!
      end
    end

    self.library_path = ENV["PORTAUDIO_LIBRARY_PATH"]
    self.strict_warnings = false
  end
end
