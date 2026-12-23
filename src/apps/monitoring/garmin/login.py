# Signs in to Garmin with the account from Infisical and saves the login token.
import os
import sys

from garminconnect import Garmin


def ask_code():
    if not sys.stdin.isatty():
        sys.exit("Garmin wants a two-factor code. Run login.py, see the monitoring guide.")
    return input("Code from Garmin: ").strip()


garmin = Garmin(
    email=os.environ["GARMIN_CONNECT_USERNAME"],
    password=os.environ["GARMIN_CONNECT_PASSWORD"],
    prompt_mfa=ask_code,
)
try:
    garmin.login(os.path.expanduser("~/.garminconnect"))
except Exception as error:
    sys.exit(f"Garmin sign-in failed: {error}")
print("Signed in to Garmin. The first data arrives within a few minutes.")
