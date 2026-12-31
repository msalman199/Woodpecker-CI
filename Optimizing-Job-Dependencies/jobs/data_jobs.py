#!/usr/bin/env python3
import os
import json
import time
import random
from datetime import datetime


class DataJobs:
    def __init__(self, data_dir: str = "data"):
        self.data_dir = data_dir
        os.makedirs(data_dir, exist_ok=True)

    def extract_raw_data(self):
        """Job 1: Extract raw data from source (no dependencies)."""
        print("Extracting raw data...")

        raw_data = {
            "customers": [
                {
                    "id": i,
                    "name": f"Customer_{i}",
                    "city": random.choice(["New York", "Chicago", "Houston", "Phoenix"]),
                }
                for i in range(1, 101)
            ],
            "orders": [
                {
                    "order_id": i,
                    "customer_id": random.randint(1, 100),
                    "amount": round(random.uniform(10, 1000), 2),
                    "order_date": f"2024-{random.randint(1, 12):02d}-01",
                }
                for i in range(1, 501)
            ],
        }

        raw_file = os.path.join(self.data_dir, "raw_data.json")
        with open(raw_file, "w") as f:
            json.dump(raw_data, f, indent=2)

        print(f"Raw data extracted and saved to {raw_file}")
        time.sleep(1)
        return {"status": "success", "records": len(raw_data["customers"]) + len(raw_data["orders"])}

    def validate_data(self):
        """Job 2: Validate extracted data. Depends on extract_raw_data."""
        print("Validating extracted data...")

        raw_file = os.path.join(self.data_dir, "raw_data.json")
        if not os.path.exists(raw_file):
            raise FileNotFoundError("raw_data.json not found; extraction must run first")

        with open(raw_file) as f:
            data = json.load(f)

        customer_ids = {c["id"] for c in data["customers"]}
        errors = [
            f"Order {o['order_id']} references missing customer {o['customer_id']}"
            for o in data["orders"]
            if o["customer_id"] not in customer_ids
        ]

        validation_results = {
            "customers_count": len(data["customers"]),
            "orders_count": len(data["orders"]),
            "validation_errors": errors,
        }

        validation_file = os.path.join(self.data_dir, "validation_results.json")
        with open(validation_file, "w") as f:
            json.dump(validation_results, f, indent=2)

        print(f"Validation complete. Found {len(errors)} errors")
        time.sleep(1)
        return validation_results

    def clean_data(self):
        """Job 3: Clean and transform data. Depends on validate_data."""
        print("Cleaning and transforming data...")

        raw_file = os.path.join(self.data_dir, "raw_data.json")
        validation_file = os.path.join(self.data_dir, "validation_results.json")

        with open(raw_file) as f:
            raw_data = json.load(f)
        with open(validation_file) as f:
            json.load(f)  # confirms validation ran before cleaning

        customer_ids = {c["id"] for c in raw_data["customers"]}
        cleaned_orders = []
        for order in raw_data["orders"]:
            if order["customer_id"] in customer_ids:
                order["year"] = int(order["order_date"].split("-")[0])
                order["month"] = int(order["order_date"].split("-")[1])
                cleaned_orders.append(order)

        cleaned_data = {"customers": raw_data["customers"], "orders": cleaned_orders}

        cleaned_file = os.path.join(self.data_dir, "cleaned_data.json")
        with open(cleaned_file, "w") as f:
            json.dump(cleaned_data, f, indent=2)

        print(f"Data cleaning complete. {len(cleaned_orders)} valid orders retained")
        time.sleep(1)
        return {"status": "success", "cleaned_orders": len(cleaned_orders)}

    def generate_customer_summary(self):
        """Job 4: Generate customer summary. Depends on clean_data."""
        print("Generating customer summary...")

        cleaned_file = os.path.join(self.data_dir, "cleaned_data.json")
        with open(cleaned_file) as f:
            data = json.load(f)

        summary = {}
        for customer in data["customers"]:
            cid = customer["id"]
            orders = [o for o in data["orders"] if o["customer_id"] == cid]
            total = sum(o["amount"] for o in orders)
            summary[cid] = {
                "name": customer["name"],
                "city": customer["city"],
                "total_orders": len(orders),
                "total_amount": round(total, 2),
                "avg_order_amount": round(total / len(orders), 2) if orders else 0,
            }

        summary_file = os.path.join(self.data_dir, "customer_summary.json")
        with open(summary_file, "w") as f:
            json.dump(summary, f, indent=2)

        print(f"Customer summary generated for {len(summary)} customers")
        time.sleep(1)
        return {"status": "success", "customers_processed": len(summary)}

    def generate_sales_report(self):
        """Job 5: Generate sales report. Depends on clean_data (runs parallel to Job 4)."""
        print("Generating sales report...")

        cleaned_file = os.path.join(self.data_dir, "cleaned_data.json")
        with open(cleaned_file) as f:
            data = json.load(f)

        sales_by_month: dict = {}
        for order in data["orders"]:
            key = f"{order['year']}-{order['month']:02d}"
            bucket = sales_by_month.setdefault(
                key, {"total_orders": 0, "total_amount": 0.0, "unique_customers": set()}
            )
            bucket["total_orders"] += 1
            bucket["total_amount"] += order["amount"]
            bucket["unique_customers"].add(order["customer_id"])

        for month, bucket in sales_by_month.items():
            bucket["unique_customers"] = len(bucket["unique_customers"])
            bucket["total_amount"] = round(bucket["total_amount"], 2)
            bucket["avg_order_amount"] = round(bucket["total_amount"] / bucket["total_orders"], 2)

        report_file = os.path.join(self.data_dir, "sales_report.json")
        with open(report_file, "w") as f:
            json.dump(sales_by_month, f, indent=2)

        print(f"Sales report generated for {len(sales_by_month)} months")
        time.sleep(1)
        return {"status": "success", "months_processed": len(sales_by_month)}

    def create_final_dashboard(self):
        """Job 6: Build final dashboard. Depends on both customer_summary and sales_report."""
        print("Creating final dashboard...")

        summary_file = os.path.join(self.data_dir, "customer_summary.json")
        report_file = os.path.join(self.data_dir, "sales_report.json")

        with open(summary_file) as f:
            customer_summary = json.load(f)
        with open(report_file) as f:
            sales_report = json.load(f)

        top_customers = sorted(
            [(cid, info["total_amount"]) for cid, info in customer_summary.items()],
            key=lambda pair: pair[1],
            reverse=True,
        )[:5]

        dashboard = {
            "generated_at": datetime.now().isoformat(),
            "total_customers": len(customer_summary),
            "total_months": len(sales_report),
            "top_customers": top_customers,
            "monthly_trends": dict(sorted(sales_report.items())),
        }

        dashboard_file = os.path.join(self.data_dir, "final_dashboard.json")
        with open(dashboard_file, "w") as f:
            json.dump(dashboard, f, indent=2)

        print(f"Final dashboard saved to {dashboard_file}")
        time.sleep(1)
        return {"status": "success", "dashboard_created": True}


if __name__ == "__main__":
    print("Data Jobs Module Loaded Successfully")
