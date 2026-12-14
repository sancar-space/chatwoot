module Import
  # Applies post-import settlement to conversations created during a history run.
  # Callbacks are suppressed by SilentWrite during writes, so this corrects the
  # fields that callbacks normally maintain (timestamps, status).
  module HistorySettlement
    private

    def settle(archived, gap)
      all_messages = Array(archived) + Array(gap)
      return if all_messages.empty?

      conversations = all_messages.filter_map { |m|
        m.is_a?(Message) ? m.conversation : nil
      }.uniq(&:id)

      conversations.each do |conversation|
        last = conversation.messages.order(created_at: :desc).first
        next if last.blank?

        updates = { last_activity_at: last.created_at }
        conversation.update_columns(**updates)
      end
    end
  end
end
