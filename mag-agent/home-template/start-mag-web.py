"""Start the kiss-web daemon of MAG Agent on MAG_WEB_PORT (default 8788).

Two things keep this daemon apart from the stock KISS Sorcar of the
same machine (the one in ~/.kiss):

* The port. kiss-web takes no port argument: its main() builds
  RemoteAccessServer with the default port 8787, which the stock daemon
  already uses. The server class is wrapped so that the port is ours,
  and the very same main() runs.
* The cron hand-over marker. On startup kiss-web records its home in
  the one marker ~/.kiss-web-home and, when the marker names another
  home, copies that home's scheduled jobs into its own. Two daemons on
  one machine would hand their jobs back and forth on every restart
  and each run both sets. This daemon keeps its own marker inside
  ~/.mag and reads no other.

Usage (from Git Bash, the app being installed in ~/.mag/mag):

    KISS_HOME=~/.mag ~/.mag/mag/.venv/Scripts/python ~/.mag/start-mag-web.py

KISS_HOME must point at ~/.mag: the daemon keeps its state there
(config.json, history.db, memories, skills, mcp.json).
"""

from __future__ import annotations

import os
import sys
from pathlib import Path

PORT = int(os.environ.get("MAG_WEB_PORT", "8788"))


def isolate_cron_handover() -> None:
    """Keep the cron hand-over marker of this daemon inside ~/.mag."""
    from kiss.agents.sorcar import cron_agent

    marker = cron_agent.machine_home() / "mag-web-home"

    def mag_marker() -> Path:
        """Return this daemon's own hand-over marker."""
        return marker

    cron_agent._daemon_home_marker = mag_marker


def main() -> None:
    """Run kiss-web's main() on PORT."""
    from kiss.server import web_server

    isolate_cron_handover()

    stock_server = web_server.RemoteAccessServer

    class MagServer(stock_server):  # type: ignore[misc, valid-type]
        """RemoteAccessServer that listens on PORT."""

        def __init__(self, *args, **kwargs):
            kwargs.setdefault("port", PORT)
            super().__init__(*args, **kwargs)

    web_server.RemoteAccessServer = MagServer
    web_server.main()


if __name__ == "__main__":
    sys.exit(main())
