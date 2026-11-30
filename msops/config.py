"""Repository settings shared by the issue and board tools.

Override with environment variables (or .env) when you fork OpsBrain:
  OPSBRAIN_REPO   GitHub repository that holds the ops issues (owner/name)
  OPSBRAIN_OWNER  GitHub user or org that owns the project board
"""
from __future__ import annotations
import os

REPO = os.environ.get("OPSBRAIN_REPO", "firmankhairul/opsbrain")
OWNER = os.environ.get("OPSBRAIN_OWNER", REPO.split("/", 1)[0])
