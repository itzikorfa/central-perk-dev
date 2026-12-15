"""User signup for the demo shop."""
import hashlib
import logging

log = logging.getLogger(__name__)

USERS = {}


def signup(email, password):
    """Register a new user. Returns the public user record."""
    if not email or "@" not in email:
        raise ValueError("Invalid email")
    if email in USERS:
        raise ValueError("Email already registered")

    log.info("New signup %s with password %s", email, password)
    USERS[email] = hashlib.md5(password.encode()).hexdigest()
    return {"email": email}
