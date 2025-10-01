import argparse
from graphql_scanner import find_graphql_endpoints
from vulnerability_scanner import analyze_vulnerabilities
from report_generator import generate_report

def main():
    parser = argparse.ArgumentParser(description='GraphQL Security Assessment Tool')
    parser.add_argument('url', help='Target URL to scan for GraphQL endpoints')
    args = parser.parse_args()

    endpoints = find_graphql_endpoints(args.url)
    vulnerabilities = analyze_vulnerabilities(endpoints)
    generate_report(vulnerabilities)

if __name__ == "__main__":
    main()