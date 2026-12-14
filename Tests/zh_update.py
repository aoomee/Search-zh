#!/usr/bin/env python3
"""Check the localized build's update UI without downloading a release."""

import sys
import time

import split_view as sv

sv.use("zh-update-menu")


def main():
    t = sv.T()
    try:
        # An existing preference should never put this build back on auto-install.
        sv.setup(**{"update.install": True})
        sv.launch()
        # The startup check can still be in flight. Let it finish before
        # injecting a stage so its callback can't change the menu mid-test.
        deadline = time.monotonic() + 20
        while sv.cmd({"do": "update"})["checking"]:
            if time.monotonic() >= deadline:
                raise TimeoutError("startup update check did not finish")
            time.sleep(0.1)
        for state, title in [("none", "检查更新…"), ("waiting", "查看汉化版构建…")]:
            sv.cmd({"do": "update", "action": "stage", "to": state})
            time.sleep(0.5)
            menu = sv.cmd({"do": "menus"})["menus"]["Search"]
            t.ok(f"{state}: {title}", title in menu and "安装更新" not in menu, menu)
        found = sv.cmd({"do": "settings", "find": "自动更新"})["found"]
        t.ok("the former switch leads to localized builds",
             any(i["id"] == "updates.auto" and i["title"] == "汉化版更新" for i in found), found)
        # The bench supplies a dummy disk URL. Even this forced state must
        # leave the disk downloader idle.
        sv.cmd({"do": "update", "action": "stage", "to": "offered"})
        status = sv.cmd({"do": "update", "action": "disk"})
        t.ok("manual build declines the upstream disk",
             not status["disk"] and not status["fetchingDisk"], status)
    finally:
        sv.finish()
        t.done()
    sys.exit(1 if t.failed else 0)


if __name__ == "__main__":
    main()
