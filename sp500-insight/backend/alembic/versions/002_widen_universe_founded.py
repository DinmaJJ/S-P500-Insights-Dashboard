"""Widen universe.founded to 50 characters

Revision ID: 002
Revises: 001
Create Date: 2026-12-04
"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

revision: str = "002"
down_revision: Union[str, None] = "001"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.alter_column(
        "universe",
        "founded",
        type_=sa.String(length=50),
        existing_type=sa.String(length=20),
        existing_nullable=True,
    )


def downgrade() -> None:
    op.alter_column(
        "universe",
        "founded",
        type_=sa.String(length=20),
        existing_type=sa.String(length=50),
        existing_nullable=True,
    )