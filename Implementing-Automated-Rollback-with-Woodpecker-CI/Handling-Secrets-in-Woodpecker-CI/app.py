#!/usr/bin/env python3
import os
import sys


def main():
    db_host = os.getenv("DB_HOST", "NOT_SET")
    db_user = os.getenv("DB_USER", "NOT_SET")
    db_password = os.getenv("DB_PASSWORD")
    api_key = os.getenv("API_KEY")

    print(f"Connecting to database at {db_host}")
    print(f"Using user: {db_user}")
    print("Password:", "[HIDDEN]" if db_password else "NOT_SET")
    print("API Key:", "[HIDDEN]" if api_key else "NOT_SET")
    print("Application started successfully!")
    return 0


if __name__ == "__main__":
    sys.exit(main())
