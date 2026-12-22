"""users and sessions"""
import sqlalchemy as sa
from alembic import op

revision = "0001"
down_revision = None


def ts(name, **kw):
    return sa.Column(name, sa.DateTime(timezone=True), **kw)


def upgrade():
    op.create_table(
        "users",
        sa.Column("id", sa.Uuid, primary_key=True),
        sa.Column("username", sa.String(32), nullable=False),
        sa.Column("password_hash", sa.String(255), nullable=False),
        ts("created_at", nullable=False, server_default=sa.func.now()),
        ts("deleted_at"),
    )
    op.create_index("uq_users_username", "users", [sa.text("lower(username)")], unique=True)
    op.create_table(
        "user_sessions",
        sa.Column("id", sa.Uuid, primary_key=True),
        sa.Column("user_id", sa.Uuid, sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True),
        sa.Column("refresh_token_hash", sa.String(64), nullable=False, unique=True),
        ts("created_at", nullable=False, server_default=sa.func.now()),
        ts("expires_at", nullable=False),
        ts("revoked_at"),
    )


def downgrade():
    op.drop_table("user_sessions")
    op.drop_table("users")
