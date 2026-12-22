"""Take a screenshot of a page with headless Chromium and print any browser errors.

Installed to /usr/local/bin/page-screenshot by tools/preinstall/playwright.sh, which adds the #! line.
"""

import argparse
import re
import sys
from pathlib import Path

from playwright.sync_api import Error, sync_playwright

parser = argparse.ArgumentParser(
    prog="page-screenshot",
    description="Screenshot a page with headless Chromium. Exits 1 if the page can't be captured, 2 for bad arguments.",
)
parser.add_argument("page", help="file path or URL")
parser.add_argument("-o", "--output", default="screenshot.png", help="image to write (default: %(default)s)")
parser.add_argument("--width", type=int, default=1280, help="viewport width (default: %(default)s)")
parser.add_argument("--height", type=int, default=800, help="viewport height (default: %(default)s)")
parser.add_argument("--full-page", action="store_true", help="capture the whole page, not just the viewport")
parser.add_argument("--dark", action="store_true", help="use the dark colour scheme")
parser.add_argument("--click", metavar="SELECTOR", help="click the first match of this CSS selector before the shot")
args = parser.parse_args()

url = args.page
if not re.match(r"(https?|file|about|data):", url):
    path, _, fragment = url.partition("#")
    if not Path(path).is_file():
        parser.error(f"no such file: {path}")
    url = Path(path).resolve().as_uri() + (f"#{fragment}" if fragment else "")

problems = []


def on_console(message):
    if message.type == "error":
        problems.append(f"console error: {message.text} ({message.location.get('url', '')})")


try:
    with sync_playwright() as p:
        browser = p.chromium.launch()
        page = browser.new_page(
            viewport={"width": args.width, "height": args.height},
            color_scheme="dark" if args.dark else "light",
        )
        page.on("console", on_console)
        page.on("pageerror", lambda error: problems.append(f"uncaught error: {error}"))
        page.goto(url)
        if args.click:
            page.locator(args.click).first.click(timeout=5000)
        # let transitions and late scripts finish, then wait for any smooth scrolling to stop (3 seconds at most)
        page.wait_for_timeout(300)
        position = None
        for _ in range(30):
            previous, position = position, page.evaluate("[scrollX, scrollY]")
            if position == previous:
                break
            page.wait_for_timeout(100)
        page.screenshot(path=args.output, full_page=args.full_page)
        browser.close()
except Error as error:
    print(f"page-screenshot: {error}", file=sys.stderr)
    sys.exit(1)
finally:
    for problem in problems:
        print(problem, file=sys.stderr)

print(f"saved {args.output} ({len(problems)} browser errors)")
