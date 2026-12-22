"""email and profiles"""
import sqlalchemy as sa
from alembic import op

revision = "0002"
down_revision = "0001"


def upgrade():
    op.add_column("users", sa.Column("email", sa.String(254), nullable=False))
    op.create_unique_constraint("uq_users_email", "users", ["email"])
    op.create_table(
        "user_profiles",
        sa.Column("user_id", sa.Uuid, sa.ForeignKey("users.id", ondelete="CASCADE"), primary_key=True),
        sa.Column("display_name", sa.String(64), nullable=False),
    )


def downgrade():
    op.drop_table("user_profiles")
    op.drop_constraint("uq_users_email", "users")
    op.drop_column("users", "email")
