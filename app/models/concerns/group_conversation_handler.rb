# Shared concern for group conversation management across WhatsApp channels (Baileys, etc.).
# Classes that include this must implement the abstract extractors:
#   extract_group_identifier, extract_group_source_id, extract_group_name
module GroupConversationHandler
  extend ActiveSupport::Concern

  private

  # Returns [contact_inbox, contact] for the group, creating records if needed.
  def find_or_create_group_contact
    source_id = extract_group_source_id
    identifier = extract_group_identifier
    name = extract_group_name.presence || source_id

    contact_inbox = ::ContactInboxWithContactBuilder.new(
      source_id: source_id,
      inbox: inbox,
      contact_attributes: {
        name: name,
        identifier: identifier,
        group_type: :group
      }
    ).perform

    [contact_inbox, contact_inbox.contact]
  end

  # Finds or opens an open/pending conversation for the given group contact_inbox.
  def find_or_create_group_conversation(group_contact_inbox)
    conversation = group_contact_inbox.conversations.where(status: %i[open pending]).order(created_at: :desc).first
    return conversation if conversation

    ::ConversationBuilder.new(
      attributes: {
        account_id: inbox.account_id,
        inbox_id: inbox.id,
        contact_id: group_contact_inbox.contact_id,
        contact_inbox_id: group_contact_inbox.id
      }
    ).perform
  end

  def add_group_member(group_contact, contact, role: :member)
    return if contact.blank?

    member = GroupMember.find_or_initialize_by(group_contact: group_contact, contact: contact)
    member.assign_attributes(role: role, is_active: true)
    member.save!
    member
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.warn "[GroupConversationHandler] add_group_member failed: #{e.message}"
    nil
  end

  def remove_group_member(group_contact, contact)
    return if contact.blank?

    GroupMember.find_by(group_contact: group_contact, contact: contact)&.update!(is_active: false)
  end

  def update_group_member_role(group_contact, contact, role)
    return if contact.blank?

    GroupMember.find_by(group_contact: group_contact, contact: contact)&.update!(role: role)
  end
end
