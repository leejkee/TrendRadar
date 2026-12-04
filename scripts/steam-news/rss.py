"""Serve the Steam China featured specials as an RSS snapshot."""

from datetime import datetime, timedelta, timezone
from decimal import Decimal
from email.utils import format_datetime
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import xml.etree.ElementTree as ET
from urllib.request import Request, urlopen


STEAM_API = "https://store.steampowered.com/api/featuredcategories?cc=cn&l=schinese"
STEAM_SPECIALS = "https://store.steampowered.com/search/?specials=1"
BEIJING = timezone(timedelta(hours=8))
TITLE = "本周 Steam 打折游戏（国区精选）"
EXCLUDED_APP_IDS = {2138330}  # Cyberpunk 2077: Phantom Liberty (DLC)


def add_fields(parent, fields):
    for name, value in fields.items():
        ET.SubElement(parent, name).text = value


def price(fen):
    return f"¥{Decimal(fen) / 100:.2f}"


def build_feed(deals, now):
    rss = ET.Element("rss", version="2.0")
    channel = ET.SubElement(rss, "channel")
    add_fields(channel, {
        "title": TITLE,
        "description": "Steam 国区精选特惠快照",
        "link": STEAM_SPECIALS,
    })
    for deal in deals:
        app_id = deal["id"]
        if (not deal["discounted"] or deal.get("type") != 0 or
                deal.get("currency") != "CNY" or app_id in EXCLUDED_APP_IDS):
            continue
        expires = datetime.fromtimestamp(deal["discount_expiration"], BEIJING)
        if expires <= now:
            continue
        link = f"https://store.steampowered.com/app/{app_id}/"
        item = ET.SubElement(channel, "item")
        add_fields(item, {
            "title": f'{deal["name"]} · {price(deal["final_price"])}（-{deal["discount_percent"]}%）',
            "link": link,
            "guid": link,
            "description": f'原价 {price(deal["original_price"])}，北京时间 {expires:%m-%d %H:%M} 截止。',
            "pubDate": format_datetime(now),
        })
    return ET.tostring(rss, encoding="utf-8", xml_declaration=True)


class SteamFeedHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/health":
            self.send_response(204)
            self.end_headers()
            return
        if self.path != "/steam.xml":
            self.send_error(404)
            return

        try:
            request = Request(STEAM_API, headers={"Accept": "application/json", "User-Agent": "TrendRadar Steam RSS"})
            with urlopen(request, timeout=10) as response:
                deals = json.load(response)["specials"]["items"]
            feed = build_feed(deals, datetime.now(BEIJING))
        except (OSError, KeyError, TypeError, ValueError) as error:
            self.log_error("Steam specials request failed: %s", error)
            self.send_error(502, "Steam specials unavailable")
            return

        self.send_response(200)
        self.send_header("Content-Type", "application/rss+xml; charset=utf-8")
        self.send_header("Content-Length", str(len(feed)))
        self.end_headers()
        self.wfile.write(feed)


if __name__ == "__main__":
    with ThreadingHTTPServer(("0.0.0.0", 8000), SteamFeedHandler) as server:
        server.serve_forever()
