"""The QAMadeEasy Bank nightly load, after the developers' fixes (Part 6).

It plays the role of the corrected ETL job: run it in place of etl.py, then
rerun your checks. Run etl.py again to bring back the original load.

Run it from the practice folder with:  python bank/etl_fixed.py
"""
import base64, zlib

JOB = (
    "eNrdVm1v2zYQ/u5fccgXSq0q2OnLirRe4djK6tWRA1tZGxSFQOsF0WJJLkmtMYL89x5JSaYcJ9iw"
    "T1sStCR1PD7Pc8c7ZvmmZAL493UmkpcOlLz30Vt4MMSRu6Hi2o0zVtA8sZo5XXH5vxWGabZOwtC2"
    "38Hk1NjwZ5kVlnTiAPlOcxonCeXbcEWLGzdeEbsXlQWa10e6OCuSSFiTU3QUVQw/4ZKLI14yC60r"
    "5ia3SVSJhEcs2wiLENKbLOYXEIxOZx5Mz8D7Ml0GS4izPIwqLso8YQjqMRMaRWVViEcsUhqJUDBa"
    "cBxkZfGuN154o8CrDc0zwGpG4U2yhakfeL95C7hYTM9Hiyv45F050FpkcWPgQFqt16FUFQLvS4BG"
    "mdjWw5iKJCzTcJUxca3XegB/0XUWhykr89pML4iynmYcQTGWFGJ3yLpE6eOQitpmRUV0bcCwDzCr"
    "pQGrHjzOqzEwaR3k2hiK7aahu0J1ox05LqioeP2t3CQFosYU0fN/ymI/fGCJ2+IgIIOaAb2zKrfK"
    "gNRny+mOBiKnudagYIAYZujmmmI2r/8+dsxluzebjybexIHTUTD+iPlPjvvHb14Mjl8MBtAfnPT7"
    "+EcceHXcS0uGyRJjBhXovtCZg0lTriArwLgqFll6M28cmDHBXRnjQiUe7qbtsHbSybyzxfwcOIva"
    "ZOcwX0wwC06vTJ/EdtMEWdH12rJPUBJQyY0k0sLlAu+rZcNzIPj7HAE3S8owQitLpT6yQh1aezm9"
    "9D/5888+UZZZKlnDcAiD/mt9inKAdaLlO/WX3iKQ0s4fu6RKgubqHaTtGDdtd8nM+2VEdRdQG/4Y"
    "zS69JVgfnL1fmzgtXvPHiho0WCbPq3xFM6IC6ezC3x8Qc/YKZ/3OZzM7Xv5i2/87ZaIHkrxGqn5Z"
    "IMiBufymI8XbrhQiK6qk91/W5WlNBoc1eZgeJv306OhoX4EH5V+e2hHDrOZNIXfqCm4U78OckVZd"
    "lf69f3Knq+Y9crtThfN+V7NqLxwp2j1W/uDyUWEWR9KUR+Hq9oDF3TVB6XUZ6WasEaGVqvlypOMb"
    "bdVYF34k4Hb4MJfJbBGlbBLIv4VotCgOAn6fT/0OdKAw99Gb0WeHHYzobOadBbud6W0oz+LA5E7W"
    "wlP72snInzSgVGcbGlTR5Wf1+ru8uPAWlnC17ja8/xXIeOSPvdnMm5BdI2jUk13M6AOqTVlCxVP+"
    "I/VElWguZLQZk33S0X1MArFl75JR0pWd3uxHay9pZItWOpopq4F31PqAqWFJAHYNDq9I03oeO6Pz"
    "DmgPaSuDPsV85+AxSlPjhfZerrUaGR8m3nIMs+n5NAB5ZfWljh+ik++JISpSFbGFosEzJZMDx7bq"
    "hKigbIXkcomxoEWsvkKy5omUWHlgiWquOgQ3X/vf5EYUVhnpUhHJ5TY2eKSOSuctYj9dNB+8tZ6q"
    "aRKTrkBRmeeZQK4blhX4nP9BWXJdVjw5kXdZnHQCkzaRGc8v/cB6Zuuo3Il7YuomKcqsEzKXvhIz"
    "aMQhRqLgbB82+XZv934CNSsNZw=="
)

exec(zlib.decompress(base64.b64decode(JOB)).decode())
