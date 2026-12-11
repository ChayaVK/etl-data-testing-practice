"""The QAMadeEasy Bank nightly load (batch 42).

This file plays the role of the ETL job that the data engineering team built.
It reads the src_ tables and loads the warehouse tables dim_customer,
dim_account and fact_transaction.

On a project, testers check the data a job produces, not its code. So the job's
logic is packed below, and you test it the same way: with SQL against the
warehouse, following the mapping document in Part 3.

Run it from the practice folder with:  python bank/etl.py
"""
import base64, zlib

JOB = (
    "eNrdV1Fv2zYQfvevuOWFUqsKdrI2nVu3cGxl9erIha20DYpCoCUKUWNLLkWtCYL89x1JSaYcJ+iw"
    "vWxxkFDU8fjddx/v6HS9ybmA4vsqFezIgbzovPPmHgxw5G6ouHTjlGd0zaz6mS4L+d8KwyRdsTC0"
    "7VcwPjEWfMvTzJJOHCDf6ZrGjNHiJlzS7MqNl8TuRHmG5tWWLj5lLBLW+AQdRSXHVzjl4qjIuYXW"
    "JXfZNYtKwYqIpxthEUI64/nsAwTDk6kHk1PwPk8WwQLidB1GZSHyNeMI6iETGkV5mYkHLBIaiVBw"
    "mhU4SPPsVWc094aBVxmae4BVj8IrdgMTP/B+9+bwYT45G84v4L134UBjkca1gQNJuVqFklUIvM8B"
    "GqXiphrGVLAwT8JlysWlnusA/ElXaRwmPF9XZnpC5NVjWiAozlkmtpuscqQ+DqmobJZURJcGDHtP"
    "ZBU1YFWDh+OqDcyw9sZaG4qbTR3uEtmNtsEVgoqyqN7lG5YhapSIfv67UeymDyxxne0FZIRmQG/N"
    "yqUyIdXe8nEbBiKna81BxgExTNHNJUU1r34eO2rZ7kxnw7E3duBkGIzeof7JYffwxbPe4bNeD7q9"
    "freLv8SBXw87Sc5RLDEqKEP3mVYOiiZfQpqBcVQssvCm3igwc4KrUl4IJTxcTZth5aSlvNP57AwK"
    "HjViL2A2H6MKTi5Mn8R2E4ZR0dXKsvtICShxYxBJ5hYCz6tlw1Mg+HmKgJVBJI+4VHyaVP8LyHIB"
    "fp4xYKuCATn33/uzTz5R9soshsEAet3neg/lBqtEE+3EX3jzQBI7e+iIKgLqg7c3aMc4Z9sjZp4u"
    "I6fbdNrwcTg99xZgvXV2PjZxGrzmjxXVaLBInpXrJU2JSqOzTX63h1OSEwd6rWlTE0fHtv2/YyS6"
    "R8Xz/VS8aFHxsk2FSLOSdf7LvDzOyU/Lwww/OTg42GXgXtGXu7bIMGt4Xb6dqm4bJXt/zBhWVYv+"
    "uX9yq2vlHcZ2q8rl3bZSVV4K+KSuMFVbwXI6HAWTjx7B0O0Oz3/IuVapJHWxFK5uFljqXROsnpcK"
    "qMcaKVqpDiBHOu/RjRrrNoCBua04uculikQuWwby0kA3GlYBAv6YTfx2SBRmPnozuu6ghRGdTb3T"
    "YLsyuQ7lXgVwuZI38NS65mHoj2tQqs8NjFDRpSZSuBWVr98AGQ39kTedemOy7Qc1bbKZGe1AdStL"
    "qATLP5JIpIeuhUw/57JdOrqdSQS2bGEyPf266uNSeDOA37q93ss+yoLRK/WKXu1mcEdgsokrbk15"
    "62BaDL5FGVkSm13hxuNk6SISPbRH66bQbNJUEb2LeRPCbRTPxh3utZxr6DNejL3FCKaTs0kA8njr"
    "AhDfRydvHAMkq8xiC/mEJ4pBBw5t1S2RXNkuyfkC00SzWL1Vgxh+Me4X3WOiGy76UH45k825ytnV"
    "l+5X6Q7pVka62ERyukkmAtFpbN1h7MfL7r072mNVUWKyTUUMpCK6R8f9f3UD9Z0jX69TgRRveJrh"
    "94wflLPLvCxYX5Yb0W/pIakFMZqd+4H1xNZiuBV3xEyX5FCeAyHV/YWYWiEOMfSJT7uwydc7u/MX"
    "cX05HA=="
)

exec(zlib.decompress(base64.b64decode(JOB)).decode())
