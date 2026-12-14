module Import
  # Suppresses notifications, automations, webhooks, bots, and other side-effects
  # during history import runs. The dashboard push survives when announce: true.
  module SilentWrite
    extend self

    THREAD_VAR = :import_silent_write_state

    def wrap(announce: false, archive: false)
      prev = Thread.current[THREAD_VAR]
      Thread.current[THREAD_VAR] = { active: true, announce: announce, archive: archive }
      yield
    ensure
      Thread.current[THREAD_VAR] = prev
    end

    def on?
      Thread.current[THREAD_VAR]&.fetch(:active, false) || false
    end

    def announce?
      Thread.current[THREAD_VAR]&.fetch(:announce, false) || false
    end

    def archive?
      Thread.current[THREAD_VAR]&.fetch(:archive, false) || false
    end
  end
end
