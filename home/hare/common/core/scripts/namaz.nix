{pkgs, ...}: {
  home.packages = with pkgs; [
    (writers.writePython3Bin "namaz" {} ''
      """Prayer times for Menemen / Izmir.

      Primary source: Diyanet (namazvakitleri.diyanet.gov.tr, place id 17869).
      Fallback: Aladhan API using the Diyanet calculation method (id 13).

      Outputs a single JSON object on stdout with today's and tomorrow's times.
      """

      import datetime
      import html
      import json
      import pathlib
      import re
      import sys
      import time
      import urllib.parse
      import urllib.request

      PLACE_ID = 17869
      DIANET_URL = (
          "https://namazvakitleri.diyanet.gov.tr/tr-TR/"
          + str(PLACE_ID)
          + "/menemen-icin-namaz-vakti"
      )
      ALADHAN_URL = "https://api.aladhan.com/v1/timingsByCity"

      CACHE_FILE = pathlib.Path.home() / ".cache" / "qs-namaz.json"
      CACHE_TTL = 6 * 60 * 60  # seconds

      KEYS = ["imsak", "gunes", "ogle", "ikindi", "aksam", "yatsi"]

      LABELS = {
          "imsak": "İmsak",
          "gunes": "Güneş",
          "ogle": "Öğle",
          "ikindi": "İkindi",
          "aksam": "Akşam",
          "yatsi": "Yatsı",
      }

      HEADERS = {
          "User-Agent": (
              "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 "
              "(KHTML, like Gecko) Chrome/124.0 Safari/537.36"
          )
      }


      def http_get(url, params=None):
          if params:
              url = url + "?" + urllib.parse.urlencode(params)
          request = urllib.request.Request(url, headers=HEADERS)
          with urllib.request.urlopen(request, timeout=20) as response:
              return response.read().decode("utf-8", "replace")


      def parse_diyanet_rows(document):
          rows = []
          for match in re.finditer(r"<tr[^>]*>(.*?)</tr>", document, re.S):
              text = re.sub(r"<[^>]+>", " ", match.group(1))
              text = html.unescape(text)
              text = re.sub(r"\s+", " ", text).strip()
              times = re.findall(r"\b\d{1,2}:\d{2}\b", text)
              if len(times) < len(KEYS):
                  continue
              date_match = re.match(r"(\d{1,2}\s+\S+\s+\d{4})", text)
              rows.append(
                  {
                      "date": date_match.group(1) if date_match else "",
                      "times": dict(zip(KEYS, times[: len(KEYS)])),
                  }
              )
          return rows


      def fetch_diyanet():
          rows = parse_diyanet_rows(http_get(DIANET_URL))
          if len(rows) < 2:
              raise RuntimeError("could not parse Diyanet prayer table")
          return {
              "ok": True,
              "source": "diyanet",
              "place": "Menemen / Izmir",
              "days": rows[:2],
          }


      def aladhan_day(day):
          payload = json.loads(
              http_get(
                  ALADHAN_URL,
                  {
                      "city": "Menemen",
                      "country": "Turkey",
                      "method": 13,
                      "date": day.strftime("%d-%m-%Y"),
                  },
              )
          )
          timings = payload["data"]["timings"]
          return {
              "date": day.strftime("%d.%m.%Y"),
              "times": {
                  "imsak": timings["Fajr"],
                  "gunes": timings["Sunrise"],
                  "ogle": timings["Dhuhr"],
                  "ikindi": timings["Asr"],
                  "aksam": timings["Maghrib"],
                  "yatsi": timings["Isha"],
              },
          }


      def fetch_aladhan():
          today = datetime.date.today()
          return {
              "ok": True,
              "source": "aladhan",
              "place": "Menemen / Izmir",
              "days": [
                  aladhan_day(today),
                  aladhan_day(today + datetime.timedelta(days=1)),
              ],
          }


      def load_cache():
          try:
              with CACHE_FILE.open(encoding="utf-8") as handle:
                  return json.load(handle)
          except (OSError, ValueError):
              return None


      def cache_is_fresh(entry):
          if not isinstance(entry, dict):
              return False
          if entry.get("date") != datetime.date.today().isoformat():
              return False
          try:
              return time.time() - float(entry.get("fetched", 0)) < CACHE_TTL
          except (TypeError, ValueError):
              return False


      def save_cache(data):
          try:
              CACHE_FILE.parent.mkdir(parents=True, exist_ok=True)
              tmp = CACHE_FILE.with_suffix(".tmp")
              with tmp.open("w", encoding="utf-8") as handle:
                  json.dump(
                      {
                          "date": datetime.date.today().isoformat(),
                          "fetched": time.time(),
                          "data": data,
                      },
                      handle,
                      ensure_ascii=False,
                  )
              tmp.replace(CACHE_FILE)
          except OSError:
              pass


      def next_prayer(data):
          now = datetime.datetime.now()
          best = None

          for offset, day in enumerate(data.get("days", [])):
              times = day.get("times") or {}
              for key in KEYS:
                  value = times.get(key)
                  if not value:
                      continue

                  hour, minute = (int(part) for part in value.split(":"))
                  day_date = now.date() + datetime.timedelta(days=offset)
                  at = datetime.datetime.combine(
                      day_date, datetime.time(hour, minute)
                  )

                  if at > now and (best is None or at < best[1]):
                      best = (key, at, value)

          return best


      def format_waybar(data):
          best = next_prayer(data)
          if best is None:
              return "Namaz --:-- - --:--"

          key, at, value = best
          remaining = max(
              0, int((at - datetime.datetime.now()).total_seconds())
          )
          hours = remaining // 3600
          minutes = (remaining % 3600) // 60

          return "{} {} - {:02d}:{:02d}".format(
              LABELS.get(key, key), value, hours, minutes
          )


      def emit(data, waybar):
          if waybar:
              print(format_waybar(data))
          else:
              print(json.dumps(data, ensure_ascii=False))


      def main():
          waybar = "--waybar" in sys.argv[1:]
          cached = load_cache()
          if cache_is_fresh(cached):
              emit(cached["data"], waybar)
              return 0

          errors = []
          data = None
          for fetcher in (fetch_diyanet, fetch_aladhan):
              try:
                  data = fetcher()
                  break
              except Exception as exc:  # noqa: BLE001 - fall through to next source
                  errors.append(str(exc))

          if data is None:
              # Serve stale data rather than showing nothing.
              if isinstance(cached, dict) and isinstance(cached.get("data"), dict):
                  emit(cached["data"], waybar)
                  return 0
              if waybar:
                  print("Namaz --:-- - --:--")
              else:
                  error = "; ".join(errors) or "unknown error"
                  print(
                      json.dumps(
                          {"ok": False, "error": error},
                          ensure_ascii=False,
                      )
                  )
              return 1

          data["fetched"] = int(time.time())
          save_cache(data)
          emit(data, waybar)
          return 0


      if __name__ == "__main__":
          sys.exit(main())
    '')
  ];
}
