import random
from datetime import datetime, timedelta, timezone
import pandas as pd
from faker import Faker
import string
import json
import csv

import numpy as np

# ================================
# Accounts
# ================================

# -----------------------------
# Configuration
# -----------------------------

SEED = 42

random.seed(SEED)
Faker.seed(SEED)

NUM_ACCOUNTS = 400
START_MONTHS_AGO = 15
CHURN_RATE_RANGE = (0.15, 0.25)

PLANS = ["basic", "standard", "premium", "enterprise"]
PLAN_DISTRIBUTION = {
    "basic": 0.45,
    "standard": 0.33,
    "premium": 0.17,
    "enterprise": 0.05
}

BILLING_CYCLE_DISTRIBUTION = {
    "monthly": 0.75,
    "yearly": 0.25
}

# Seats purchased ranges by plan
SEATS_BY_PLAN = {
    "basic": (1, 5),
    "standard": (5, 20),
    "premium": (15, 75),
    "enterprise": (50, 300)
}

fake = Faker()

NOW = datetime(2026, 1, 28, tzinfo=timezone.utc)

# -----------------------------
# Helper functions
# -----------------------------

def weighted_choice(distribution: dict) -> str:
    """Selects a key based on weighted probabilities."""
    return random.choices(
        population=list(distribution.keys()),
        weights=list(distribution.values()),
        k=1
    )[0]

def generate_created_at():
    """
    Generates account creation dates over the last 15 months
    with higher density in the most recent 3–6 months.
    """
    buckets = [
        (0, 3, 0.45),    # last 3 months
        (3, 6, 0.30),    # 3–6 months ago
        (6, 15, 0.25)    # 6–15 months ago
    ]

    start_month, end_month, _ = random.choices(
        buckets,
        weights=[b[2] for b in buckets],
        k=1
    )[0]

    days_ago = random.randint(start_month * 30, end_month * 30)
    return NOW - timedelta(days=days_ago)

def generate_billing_cycle(plan: str) -> str:
    """
    Yearly billing is more common for premium and enterprise plans.
    """
    if plan in ["premium", "enterprise"]:
        return random.choices(
            ["monthly", "yearly"],
            weights=[0.55, 0.45],
            k=1
        )[0]
    return weighted_choice(BILLING_CYCLE_DISTRIBUTION)

# -----------------------------
# Account generation
# -----------------------------

accounts = []

num_churned_accounts = int(NUM_ACCOUNTS * random.uniform(*CHURN_RATE_RANGE))
churned_account_ids = set(random.sample(range(NUM_ACCOUNTS), num_churned_accounts))

for i in range(NUM_ACCOUNTS):
    account_id = f"ACC-{str(i + 1).zfill(5)}"
    plan = weighted_choice(PLAN_DISTRIBUTION)
    billing_cycle = generate_billing_cycle(plan)

    created_at = generate_created_at()
    seats_min, seats_max = SEATS_BY_PLAN[plan]
    seats_purchased = random.randint(seats_min, seats_max)

    # Billing period logic
    period_length_days = 365 if billing_cycle == "yearly" else 30

    latest_period_start = created_at + timedelta(
        days=random.randint(0, max(1, (NOW - created_at).days - period_length_days))
    )

    if i in churned_account_ids:
        account_status = "churned"
        latest_period_end = latest_period_start + timedelta(days=period_length_days)
    else:
        account_status = random.choices(
            ["active", "suspended"],
            weights=[0.95, 0.05],
            k=1
        )[0]
        latest_period_end = max(
            latest_period_start + timedelta(days=period_length_days),
            NOW
        )
    
        # Intentional data imperfections
    if random.random() < 0.03:
        billing_cycle = None

    if random.random() < 0.02:
        latest_period_start = None
        latest_period_end = None

    if random.random() < 0.02:
        seats_purchased = random.choice([0, seats_purchased * 2])

    accounts.append({
        "account_id": account_id,
        "account_name": fake.company(),
        "created_at": created_at,
        "account_status": account_status,
        "plan_name": plan,
        "seats_purchased": seats_purchased,
        "billing_cycle": billing_cycle,
        "latest_period_start": latest_period_start.date() if latest_period_start is not None else None,
        "latest_period_end": latest_period_end.date() if latest_period_end is not None else None
    })



# -----------------------------
# Final DataFrame
# -----------------------------

accounts_df = pd.DataFrame(accounts)






# ===============================
# Users
# ===============================

import math

# -----------------------------
# Configuration
# -----------------------------

# Total users target will be derived from accounts and seats
MIN_USERS_PER_ACCOUNT = 1

ROLE_DISTRIBUTION = {
    "admin": 0.15,
    "member": 0.85
}

USER_STATUS_DISTRIBUTION = {
    "active": 0.75,
    "invited": 0.15,
    "deactivated": 0.10
}

COUNTRIES = [
    "United States", "Canada", "United Kingdom", "Germany", "France",
    "Spain", "Brazil", "Mexico", "Argentina", "Chile",
    "India", "Australia", "Netherlands", "Sweden"
]

# -----------------------------
# Helper functions
# -----------------------------

def generate_user_created_at(account_created_at):
    """
    User creation date must be on or after account creation date.
    """
    days_since_account_creation = max(1, (NOW - account_created_at).days)
    days_offset = random.randint(0, days_since_account_creation)
    return account_created_at + timedelta(days=days_offset)

# -----------------------------
# User generation
# -----------------------------

users = []
user_counter = 1

for _, account in accounts_df.iterrows():
    account_id = account["account_id"]
    account_created_at = account["created_at"]
    seats_purchased = account["seats_purchased"]

    # Users should not exceed seats purchased.
    # Some accounts will underutilize seats.
    max_users_for_account = seats_purchased
    min_users_for_account = MIN_USERS_PER_ACCOUNT

    # Bias toward not fully using all seats, between 60%-100%
    target_users = random.randint(
        min_users_for_account,
        max(1, int(max_users_for_account * random.uniform(0.6, 1.0)))
    )

    # Ensure at least one admin per account
    admin_assigned = False

    for _ in range(target_users):
        user_id = f"USR-{str(user_counter).zfill(6)}"

        role = random.choices(
            population=list(ROLE_DISTRIBUTION.keys()),
            weights=list(ROLE_DISTRIBUTION.values()),
            k=1
        )[0]

        if not admin_assigned:
            role = "admin"
            admin_assigned = True

        user_status = random.choices(
            population=list(USER_STATUS_DISTRIBUTION.keys()),
            weights=list(USER_STATUS_DISTRIBUTION.values()),
            k=1
        )[0]

        created_at = generate_user_created_at(account_created_at)

        full_name = fake.name()
        email = f"{full_name.lower().replace(' ', '.')}@{fake.domain_name()}"

        # Intentional imperfections
        if random.random() < 0.03:
            email = None

        if random.random() < 0.02:
            country = None

        if random.random() < 0.02:
            created_at = NOW - timedelta(days=random.randint(0, 3))


        users.append({
            "user_id": user_id,
            "account_id": account_id,
            "full_name": full_name,
            "email": email,
            "country": random.choice(COUNTRIES),
            "role": role,
            "user_status": user_status,
            "created_at": created_at
        })

        user_counter += 1

# -----------------------------
# Final DataFrame
# -----------------------------

users_df = pd.DataFrame(users)


# ==============================
# Sessions
# ==============================

# -----------------------------
# Configuration
# -----------------------------
TARGET_SESSIONS_RANGE = (40_000, 80_000)

INCOMPLETE_SESSION_RATE = random.uniform(0.05, 0.15)

PLATFORMS = ["web", "desktop", "mobile"]

USER_ACTIVITY_DISTRIBUTION = {
    "inactive": (0.20, 0.30),   # 0–2 sessions
    "moderate": (0.50, 0.60),   # 5–20 sessions
    "heavy": (0.10, 0.15)       # 30–100 sessions
}

SESSIONS_PER_MONTH = {
    "inactive": (0, 2),
    "moderate": (5, 20),
    "heavy": (30, 100)
}

EDGE_CASE_RATES = {
    "zero_duration": 0.02,
    "very_long_session": 0.01,
    "negative_duration": 0.01,
    "invalid_platform": 0.02,
    "late_event": 0.03,
    "duplicate_session": 0.02
}

INVALID_PLATFORMS = [None, "unknown", "smart_tv"]

def generate_id(prefix, length=10):
    return f"{prefix}_" + ''.join(
        random.choices(string.ascii_uppercase + string.digits, k=length)
    )




def sample_activity_level():
    levels = list(USER_ACTIVITY_DISTRIBUTION.keys())
    weights = [random.uniform(*USER_ACTIVITY_DISTRIBUTION[l]) for l in levels]
    return random.choices(levels, weights=weights, k=1)[0]


def session_duration_minutes():
    """
    Median ~20–40 min, long tail up to 8 hours
    """
    duration = np.random.lognormal(mean=3.4, sigma=1.0)
    return min(int(duration), 480)


def platform_weights(activity):
    if activity == "inactive":
        return [0.6, 0.25, 0.15]
    if activity == "moderate":
        return [0.4, 0.3, 0.3]
    return [0.25, 0.25, 0.5]

# -----------------------------
# Session generation
# -----------------------------

def generate_sessions(user_df):
    sessions = []
    total_sessions = 0
    target_sessions = random.randint(*TARGET_SESSIONS_RANGE)

   

    for _, user in user_df.iterrows():
        if total_sessions >= target_sessions:
            break

        # --- Business rules ---
        if user["user_status"] == "invited":
            continue

        if user["user_status"] == "•	deactivated":
            continue

        user_created_at = user["created_at"]

        session_end_limit = NOW

        if user_created_at >= session_end_limit:
            continue

        # --- Activity & volume ---
        activity = sample_activity_level()
        min_s, max_s = SESSIONS_PER_MONTH[activity]
        monthly_sessions = random.randint(min_s, max_s)

        months_active = max(
            1,
            int((session_end_limit - user_created_at).days / 30)
        )

        total_user_sessions = monthly_sessions * months_active

        platform_probs = platform_weights(activity)

        platform = (
            random.choice(INVALID_PLATFORMS)
            if random.random() < EDGE_CASE_RATES["invalid_platform"]
            else random.choices(PLATFORMS, platform_probs, k=1)[0]
        )

        for _ in range(total_user_sessions):
            if total_sessions >= target_sessions:
                break

            session_start = user_created_at + timedelta(
                days=random.randint(0, (session_end_limit - user_created_at).days),
                minutes=random.randint(0, 1440)
            )

            # Trend over time: more recent sessions slightly more likely
            if random.random() < 0.2:
                session_start = session_end_limit - timedelta(
                    days=random.randint(0, 10),
                    minutes=random.randint(0, 1440)
                )

            # --- Late arriving events ---
            if random.random() < EDGE_CASE_RATES["late_event"]:
                session_start = NOW - timedelta(days=random.randint(90, 180))

            if session_start > session_end_limit:
                continue

            duration_min = session_duration_minutes()

            # --- Edge cases on duration ---
            if random.random() < EDGE_CASE_RATES["zero_duration"]:
                duration_min = 0

            elif random.random() < EDGE_CASE_RATES["very_long_session"]:
                duration_min = random.randint(600, 1440)  # 10–24h

            is_complete = random.random() > INCOMPLETE_SESSION_RATE


            if not is_complete:
                session_end = None
            else:
                session_end = session_start + timedelta(minutes=duration_min)

                # Corrupted timestamps: end before start
                if random.random() < EDGE_CASE_RATES["negative_duration"]:
                    session_end = session_start - timedelta(minutes=random.randint(1, 10))



            sessions.append({
                "session_id": generate_id("SES"),
                "user_id": user["user_id"],
                "account_id": user["account_id"],
                "session_start_at": session_start,
                "session_end_at": session_end,
                "platform": platform
            })

            # --- Duplicate sessions ---
            if random.random() < EDGE_CASE_RATES["duplicate_session"]:
                sessions.append(sessions[-1].copy())
                total_sessions += 1

            total_sessions += 1

    return pd.DataFrame(sessions)
# -----------------------------
# Final DataFrame
# -----------------------------


sessions_df = generate_sessions(users_df)



# ==============================
# Events
# ==============================

TARGET_EVENTS_RANGE = (120_000, 200_000)

SESSION_LINK_RATE = 0.70  # 70% linked to session

EVENTS_PER_SESSION_RANGE = (5, 15)

# Event sources distribution
EVENT_SOURCES = {
    "frontend": (0.45, 0.55),
    "backend": (0.15, 0.20),
    "desktop_app": (0.15, 0.20),
    "mobile_app": (0.05, 0.10),
    "system": (0.05, 0.05)
}

# Event names distribution
EVENT_NAMES = {
    "session_started": 0.15,
    "session_ended": 0.15,
    "feature_used": 0.30,
    "tracking_started": 0.075,
    "tracking_stopped": 0.075,
    "settings_updated": 0.10,
    "export_created": 0.10,
    "action_failed": 0.05
}

EVENT_DEFINITION = {
    "session_started": {
        "sources": ["frontend", "desktop_app", "mobile_app"],
        "properties": "none"
    },
    "session_ended": {
        "sources": ["frontend", "desktop_app", "mobile_app"],
        "properties": "none"
    },
    "feature_used": {
        "sources": ["frontend", "desktop_app", "mobile_app"],
        "properties": "required"
    },
    "tracking_started": {
        "sources": ["frontend", "desktop_app", "mobile_app"],
        "properties": "required"
    },
    "tracking_stopped": {
        "sources": ["frontend", "desktop_app", "mobile_app"],
        "properties": "optional"
    },
    "settings_updated": {
        "sources": ["frontend", "desktop_app"],
        "properties": "optional"
    },
    "export_created": {
        "sources": ["backend"],
        "properties": "required"
    },
    "action_failed": {
        "sources": ["frontend", "backend", "system"],
        "properties": "optional"
    }
}

EVENT_EDGE_CASES = {
    "missing_properties": 0.03,
    "missing_source": 0.02,
    "missing_timestamp": 0.005,
    "late_event": 0.04,
    "very_late_event": 0.01,
    "duplicate_event": 0.02,
    "invalid_source": 0.02
}

INVALID_SOURCES = ["unknown", "iot_device", None]

def generate_event_id():
    return "EVE_" + ''.join(
        random.choices(string.ascii_uppercase + string.digits, k=12)
    )


def weighted_choice(distribution_dict):
    return random.choices(
        list(distribution_dict.keys()),
        weights=list(distribution_dict.values()),
        k=1
    )[0]


def sample_event_source():
    weights = {k: random.uniform(*v) for k, v in EVENT_SOURCES.items()}
    return weighted_choice(weights)

def generate_event_source(event_name):
    return random.choice(EVENT_DEFINITION[event_name]["sources"])

def generate_event_properties(event_name):
    prop_rule = EVENT_DEFINITION[event_name]["properties"]

    # No properties
    if prop_rule == "none":
        return {}

    # Optional properties
    if prop_rule == "optional" and random.random() < 0.5:
        return {}

    # Required or optional-with-roll
    if event_name == "feature_used":
        return {
            "feature_name": random.choice(["reports", "dashboard", "exports"]),
            "action": random.choice(["open", "create", "edit"])
        }

    if event_name == "tracking_started":
        return {
            "manual": random.choice([True, False]),
            "source": random.choice(["desktop", "mobile", "frontend"])
        }

    if event_name == "tracking_stopped":
        return {
            "reason": random.choice(["user_action", "session_timeout"])
        }

    if event_name == "settings_updated":
        return {
            "setting_name": random.choice(["timezone", "notifications", "theme"])
        }

    if event_name == "export_created":
        return {
            "format": random.choice(["csv", "xlsx", "pdf"])
        }

    if event_name == "action_failed":
        return {
            "reason": random.choice(["timeout", "validation", "permission"]),
            "retry": random.choice([True, False])
        }

    return {}





def is_high_activity_time(ts):
    weekday = ts.weekday()  # 0=Mon
    hour = ts.hour
    return weekday < 4 and 9 <= hour <= 18

def generate_events(users_df, sessions_df):
    events = []
    total_events = 0
    target_events = random.randint(*TARGET_EVENTS_RANGE)

    sessions_by_user = sessions_df.groupby("user_id")

    active_users = users_df[users_df["user_status"] == "active"]

    while total_events < target_events:
        user = active_users.sample(1).iloc[0]

        user_sessions = (
            sessions_by_user.get_group(user.user_id)
            if user.user_id in sessions_by_user.groups
            else None
        )

        use_session = random.random() < SESSION_LINK_RATE and user_sessions is not None

        if use_session:
            session = user_sessions.sample(1).iloc[0]

            start = session.session_start_at
            end = session.session_end_at or (start + timedelta(hours=6))

            num_events = random.randint(*EVENTS_PER_SESSION_RANGE)

            for _ in range(num_events):
                if total_events >= target_events:
                    break

                ts = start + (end - start) * random.random()

                # Temporal bias
                if not is_high_activity_time(ts) and random.random() < 0.5:
                    continue

                event_name = weighted_choice(EVENT_NAMES)

                # Edge Cases
                # source
                source = generate_event_source(event_name)

                if random.random() < EVENT_EDGE_CASES["missing_source"]:
                    source = None
                elif random.random() < EVENT_EDGE_CASES["invalid_source"]:
                    source = random.choice(INVALID_SOURCES)

                # ingested_at
                ingested_at = ts + timedelta(seconds=random.randint(5, 300))

                if random.random() < EVENT_EDGE_CASES["late_event"]:
                    ingested_at = ts + timedelta(hours=random.randint(6, 72))

                elif random.random() < EVENT_EDGE_CASES["very_late_event"]:
                    ingested_at = ts + timedelta(days=random.randint(5, 30))

                # event timestamp
                if random.random() < EVENT_EDGE_CASES["missing_timestamp"]:
                    ts = None


                events.append({
                  "event_id": generate_event_id(),
                  "user_id": user.user_id,
                  "account_id": user.account_id,
                  "session_id": session.session_id,
                  "event_name": event_name,
                  "event_timestamp": ts,
                  "event_properties": json.dumps(generate_event_properties(event_name)),
                  "source": source,
                  "ingested_at": ingested_at
                })

                # duplicate events

                if random.random() < EVENT_EDGE_CASES["duplicate_event"]:
                    events.append(events[-1].copy())
                    total_events += 1

                total_events += 1

        else:
            # Event without session
            ts = user.created_at + timedelta(
                days=random.randint(0, 60),
                minutes=random.randint(0, 1440)
            )

            event_name = weighted_choice(EVENT_NAMES)

            events.append({
                "event_id": generate_event_id(),
                "user_id": user.user_id,
                "account_id": user.account_id,
                "session_id": None,
                "event_name": event_name,
                "event_timestamp": ts,
                "event_properties": json.dumps(generate_event_properties(event_name)),
                "source": sample_event_source(),
                "ingested_at": ts + timedelta(seconds=random.randint(10, 600))
            })

            total_events += 1

    return pd.DataFrame(events)


events_df = generate_events(users_df, sessions_df)



# ==============================
# Download Data
# ==============================

print(f"Generated {len(events_df)} event rows")
print(f"Generated {len(sessions_df)} session rows")
print(f"Generated {len(users_df)} user rows")
print(f"Generated {len(accounts_df)} account rows")

csv_params = {
    "sep": "|",
    "index": False,
    "quoting": csv.QUOTE_MINIMAL,
    "quotechar": '"'
}

events_df.to_csv("./data/events.csv", **csv_params)
sessions_df.to_csv("./data/sessions.csv", **csv_params)
users_df.to_csv("./data/users.csv", **csv_params)
accounts_df.to_csv("./data/accounts.csv", **csv_params)