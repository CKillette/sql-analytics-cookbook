"""Generate a small synthetic e-commerce dataset in SQLite.

All data is randomly generated (seeded, so it is reproducible).
No real customers, companies or transactions are involved.

Usage:  python data/generate_data.py   ->  creates ecommerce.db
"""
import random
import sqlite3
from datetime import date, timedelta
from pathlib import Path

SEED = 42
N_CUSTOMERS = 1500
START = date(2024, 1, 1)
END = date(2025, 12, 31)

REGIONS = ["Northeast", "South", "Midwest", "West"]
CHANNELS = ["organic", "paid_search", "email", "social", "referral"]
PRODUCTS = [
    ("Notebook", "Stationery", 6.50), ("Gel Pens (12)", "Stationery", 9.00),
    ("Desk Lamp", "Home Office", 34.00), ("Monitor Stand", "Home Office", 48.00),
    ("Ergo Mouse", "Electronics", 29.00), ("Keyboard", "Electronics", 69.00),
    ("USB-C Hub", "Electronics", 45.00), ("Webcam", "Electronics", 59.00),
    ("Planner", "Stationery", 18.00), ("Standing Mat", "Home Office", 55.00),
    ("Headphones", "Electronics", 99.00), ("Desk Organizer", "Home Office", 24.00),
]

# Product ids that tend to be bought together (built-in signal for query 09):
# Keyboard+Ergo Mouse, Monitor Stand+Desk Lamp, Webcam+Headphones, Notebook+Gel Pens
BUNDLES = [(6, 5), (4, 3), (8, 11), (1, 2)]


def main(db_path: str = "ecommerce.db") -> None:
    random.seed(SEED)
    path = Path(db_path)
    if path.exists():
        path.unlink()
    con = sqlite3.connect(path)
    con.executescript(Path(__file__).with_name("schema.sql").read_text())

    con.executemany(
        "INSERT INTO products VALUES (?,?,?,?)",
        [(i + 1, n, c, p) for i, (n, c, p) in enumerate(PRODUCTS)],
    )

    span = (END - START).days
    customers = []
    for cid in range(1, N_CUSTOMERS + 1):
        signup = START + timedelta(days=int(random.random() ** 1.3 * span))
        customers.append(
            (cid, signup.isoformat(), random.choice(REGIONS),
             random.choices(CHANNELS, weights=[35, 25, 15, 15, 10])[0])
        )
    con.executemany("INSERT INTO customers VALUES (?,?,?,?)", customers)

    order_id = 0
    orders, items = [], []
    for cid, signup_s, _region, channel in customers:
        signup = date.fromisoformat(signup_s)
        # email/referral customers repeat more often
        repeat_p = {"email": 0.55, "referral": 0.5}.get(channel, 0.38)
        n_orders = 1
        while random.random() < repeat_p and n_orders < 12:
            n_orders += 1
        d = signup + timedelta(days=random.randint(0, 10))
        for _ in range(n_orders):
            if d > END:
                break
            order_id += 1
            status = random.choices(
                ["completed", "returned", "cancelled"], weights=[90, 6, 4])[0]
            orders.append((order_id, cid, d.isoformat(), status))
            chosen = set(random.sample(range(1, len(PRODUCTS) + 1),
                                       k=random.choice([1, 1, 2, 2, 3])))
            if random.random() < 0.30:          # sometimes buy a natural bundle
                chosen.update(random.choice(BUNDLES))
            for pid in sorted(chosen):
                items.append((order_id, pid, random.choice([1, 1, 1, 2, 3])))
            d += timedelta(days=int(random.expovariate(1 / 45)) + 3)

    con.executemany("INSERT INTO orders VALUES (?,?,?,?)", orders)
    con.executemany("INSERT INTO order_items VALUES (?,?,?)", items)
    con.commit()
    print(f"Created {path}: {len(customers)} customers, "
          f"{len(orders)} orders, {len(items)} order lines")
    con.close()


if __name__ == "__main__":
    main()
