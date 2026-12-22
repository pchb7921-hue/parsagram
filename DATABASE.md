# Database
Migrated (0001): users, user_sessions. Later tables are a plan.
- Phase 2: user_profiles (1:1 users)
- Phase 3: chats, chat_members (unique chat+user), messages (index chat+created_at), message_receipts, message_reactions
- Phase 4: attachments
- Phase 5: groups, channels (each 1:1 chats), group_roles, channel_members
- Phase 6: contacts, blocked_users, notifications, reports

0002 adds users.email (unique) and user_profiles.
