#!/usr/bin/env python3
import requests
import json
import argparse

# GraphQL introspection query
INTROSPECTION_QUERY = """
query IntrospectionQuery {
  __schema {
    queryType { name }
    mutationType { name }
    subscriptionType { name }
    types {
      kind
      name
      fields {
        name
      }
    }
    directives {
      name
      locations
    }
  }
}
"""

def fetch_schema(url: str):
    try:
        response = requests.post(
            url,
            json={"query": INTROSPECTION_QUERY},
            headers={"Content-Type": "application/json"}
        )
        response.raise_for_status()
        data = response.json()
        if "errors" in data:
            print("❌ Introspection failed:", data["errors"])
            return
        print(json.dumps(data, indent=2))
    except requests.exceptions.RequestException as e:
        print("⚠️ Request failed:", e)

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="GraphQL Introspection Fetcher")
    parser.add_argument("--url", required=True, help="Target GraphQL endpoint")
    args = parser.parse_args()

    print(f"🔍 Fetching schema from: {args.url}")
    fetch_schema(args.url)

