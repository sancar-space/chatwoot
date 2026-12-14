module BaileysHelper
  CHANNEL_LOCK_ON_OUTGOING_MESSAGE_TIMEOUT = 130.seconds

  private

  def with_baileys_channel_lock_on_outgoing_message(channel_id, &block)
    lock_key = "baileys_channel_outgoing_message_lock:#{channel_id}"
    acquired = Redis::LockManager.new.with_lock(lock_key, CHANNEL_LOCK_ON_OUTGOING_MESSAGE_TIMEOUT, &block)
    # If the lock could not be acquired, run without the lock to avoid silently dropping the message.
    # Concurrent sends are rare and the provider is idempotent, so the risk is a duplicate rather than a lost message.
    yield unless acquired
  end
end
